local httpService = game:GetService("HttpService")

local saveManager = {}
saveManager.__index = saveManager

local function fileStorage(path)
    assert(
        type(readfile) == "function" and type(writefile) == "function" and type(isfile) == "function",
        "SaveManager requires file storage or read and write callbacks"
    )

    local function read()
        if isfile(path) then
            return readfile(path)
        end
    end

    local function write(payload)
        return writefile(path, payload)
    end

    return read, write
end

local function finite(value)
    return type(value) == "number" and math.abs(value) < math.huge
end

local function encodeTheme(theme)
    local encoded = {}
    for token, value in theme do
        if typeof(value) == "Color3" then
            encoded[token] = { value.R, value.G, value.B }
        else
            encoded[token] = value
        end
    end

    return encoded
end

local function decodeTheme(encoded)
    local theme = {}
    for token, value in encoded do
        if type(value) == "table" then
            local r, g, b = value[1], value[2], value[3]
            if finite(r) and finite(g) and finite(b) and math.min(r, g, b) >= 0 and math.max(r, g, b) <= 1 then
                theme[token] = Color3.new(r, g, b)
            end
        else
            theme[token] = value
        end
    end

    return theme
end

local function encodeOption(option)
    local value = option.value
    local kind = typeof(value)

    if kind == "EnumItem" and value.EnumType == Enum.KeyCode then
        return value.Name
    elseif kind == "Color3" then
        return "#" .. value:ToHex()
    elseif option.multi and kind == "table" then
        local labels = {}
        for _, index in value do
            table.insert(labels, option.options[index])
        end

        return labels
    elseif kind == "boolean" or kind == "string" or finite(value) then
        return value
    end
end

local function acceptsValue(option, value)
    local kind = typeof(option.value)
    if kind == "Color3" or kind == "EnumItem" then
        return type(value) == "string"
    elseif option.multi then
        return type(value) == "table"
    elseif kind == "number" then
        return finite(value)
    end

    return kind == type(value)
end

function saveManager.new(library, config)
    config = config or {}
    local read, write = config.read, config.write

    if read == nil and write == nil then
        local path = config.file
            or ("VineUI-%s-%s.json"):format(game.PlaceId, game:GetService("Players").LocalPlayer.UserId)
        read, write = fileStorage(path)
    end

    assert(type(read) == "function" and type(write) == "function", "Provide both read and write callbacks")
    local self = setmetatable({
        library = library,
        window = config.window,
        read = read,
        write = write,
        debounce = config.debounce or 0.5,
    }, saveManager)

    self.disconnect = library:onOptionChanged(function(_, option)
        if self:includes(option) then
            self:queueSave()
        end
    end)

    if self.window then
        self.preferences = self.window.preferencesChanged.Event:Connect(function()
            self:queueSave()
        end)

        self.disconnectDestroy = self.window:onDestroy(function()
            if self.pending and not self.saving and not self.loading then
                local ok, reason = self:save()
                if not ok then
                    warn(("[VineUI saveManager] %s"):format(tostring(reason)))
                end
            end

            self:destroy()
        end)
    elseif library.onSearchHistoryChanged then
        self.disconnectHistory = library:onSearchHistoryChanged(function(option)
            if self:includes(option) then
                self:queueSave()
            end
        end)
    end

    return self
end

function saveManager:includes(option)
    return option and option.save ~= false and (not self.window or self.window == option.window)
end

function saveManager:snapshot()
    local values = {}
    for flag, option in self.library.options do
        if self:includes(option) then
            values[flag] = encodeOption(option)
        end
    end

    -- Keep session-only deletions in later snapshots, including pending saves.
    for flag, option in self.library.deletedOptions or {} do
        if self:includes(option) and not self.library.options[flag] then
            local saved = self.savedValues and self.savedValues[flag]
            if saved == nil then
                saved = encodeOption(option)
            end

            values[flag] = saved
        end
    end

    return values
end

function saveManager:windowState()
    local window = self.window
    local viewport = window.gui.AbsoluteSize
    local state = {
        theme = window.themeName,
        customTheme = window.customTheme and encodeTheme(window.customTheme),
        blur = window.blurEnabled,
        tab = window.selectedTab,
        resizable = window.resizable,
        snap = window.snapEdge,
        history = self:historySnapshot(),
    }

    if viewport.X > 0 and viewport.Y > 0 then
        state.offset = { window.dragOffset.X / viewport.X, window.dragOffset.Y / viewport.Y }
        if window.resizedSize then
            state.size = { window.resizedSize.X / viewport.X, window.resizedSize.Y / viewport.Y }
        elseif window.requestedSize then
            local size = window.requestedSize
            state.size = { size.X.Scale, size.Y.Scale, size.X.Offset, size.Y.Offset }
        end
    end

    return state
end

function saveManager:historySnapshot()
    local history = {}
    for _, flag in self.library.searchHistory or {} do
        local option = self.library.options[flag] or (self.library.deletedOptions and self.library.deletedOptions[flag])
        if self:includes(option) then
            table.insert(history, flag)
        end
    end

    return history
end

function saveManager:restoreHistory(saved)
    local history = self.library.searchHistory
    if not history then
        return
    end

    local options = self.library.options
    local windows = {}

    for index = #history, 1, -1 do
        local option = options[history[index]]
        if self:includes(option) then
            windows[option.window] = true
            table.remove(history, index)
        end
    end

    for index = math.min(#saved, 10), 1, -1 do
        local flag = saved[index]
        local option = type(flag) == "string" and options[flag]

        if self:includes(option) and not table.find(history, flag) then
            windows[option.window] = true
            table.insert(history, 1, flag)
        end
    end

    while #history > 10 do
        local option = options[table.remove(history)]
        if option then
            windows[option.window] = true
        end
    end

    for window in windows do
        window.search:refresh()
    end
end

function saveManager:restoreWindow(state)
    local window = self.window
    if type(state.theme) == "string" then
        window:setTheme(state.theme)
    end

    if type(state.customTheme) == "table" then
        window:setTheme(decodeTheme(state.customTheme))
    end

    if type(state.blur) == "boolean" and window.setBlur then
        window:setBlur(state.blur)
    end

    if type(state.resizable) == "boolean" then
        window:setResizable(state.resizable)
    end

    local size = state.size
    if type(size) == "table" and finite(size[1]) and finite(size[2]) then
        if finite(size[3]) and finite(size[4]) then
            window:setSize(UDim2.new(size[1], size[3], size[2], size[4]))
        elseif size[1] > 0 and size[2] > 0 then
            window:setSize(UDim2.fromScale(math.min(1, size[1]), math.min(1, size[2])))
        end
    end

    local offset = state.offset
    if type(offset) == "table" and finite(offset[1]) and finite(offset[2]) then
        local viewport = window.gui.AbsoluteSize
        window.dragOffset =
            Vector2.new(math.clamp(offset[1], -1, 1) * viewport.X, math.clamp(offset[2], -1, 1) * viewport.Y)
        window:updateLayout()
    end

    if type(state.snap) == "string" then
        window:snapToEdge(state.snap)
    end

    if type(state.tab) == "string" then
        window:showTab(state.tab)
    end

    if type(state.history) == "table" then
        self:restoreHistory(state.history)
    end
end

function saveManager:save()
    if self.destroyed then
        return false, "Save manager is destroyed"
    end

    if self.saving or self.loading then
        self:queueSave()
        return false, "Storage operation in progress"
    end

    if self.pending then
        task.cancel(self.pending)
        self.pending = nil
    end

    local snapshot
    local ok, payload = pcall(function()
        snapshot = self:snapshot()
        local data = { version = 2, options = snapshot }

        if self.window then
            data.window = self:windowState()
        else
            data.history = self:historySnapshot()
        end

        return httpService:JSONEncode(data)
    end)

    if not ok then
        return false, payload
    end

    self.saving = true
    local called, accepted, reason = pcall(self.write, payload)
    self.saving = false

    if not called then
        return false, accepted
    end

    if accepted == false then
        return false, reason or "Storage declined the write"
    end

    self.savedValues = snapshot
    return true
end

function saveManager:queueSave()
    if self.destroyed or self.loading then
        return
    end

    if self.pending then
        task.cancel(self.pending)
    end

    self.pending = task.delay(self.debounce, function()
        self.pending = nil
        if self.saving then
            self:queueSave()
            return
        end

        local ok, reason = self:save()
        if not ok then
            warn(("[VineUI saveManager] %s"):format(tostring(reason)))
        end
    end)
end

function saveManager:load()
    if self.destroyed or self.loading or self.saving then
        return false, "Save manager is unavailable"
    end

    self.loading = true
    local applied, reason = pcall(function()
        local payload = self.read()
        if payload == nil or self.destroyed then
            return
        end

        assert(type(payload) == "string", "Storage must return a JSON string or nil")
        local data = httpService:JSONDecode(payload)
        assert(type(data) == "table", "Invalid saved options")
        local values = data

        if type(data.version) == "number" and type(data.options) == "table" then
            assert(data.version == 2, "Unsupported save version")
            values = data.options
        end

        self.savedValues = values
        for flag, value in values do
            local option = self.library.options[flag]
            if self:includes(option) and acceptsValue(option, value) then
                option:setValue(value, true)
            end
        end

        if self.window and values ~= data and type(data.window) == "table" then
            self:restoreWindow(data.window)
        elseif not self.window and values ~= data and type(data.history) == "table" then
            self:restoreHistory(data.history)
        end
    end)

    self.loading = false
    return applied, reason
end

function saveManager:destroy()
    if not self.destroyed then
        self.destroyed = true
        if self.pending then
            task.cancel(self.pending)
            self.pending = nil
        end

        self.disconnect()
        if self.preferences then
            self.preferences:Disconnect()
            self.disconnectDestroy()
        elseif self.disconnectHistory then
            self.disconnectHistory()
        end
    end
end

return saveManager
