local httpService = game:GetService("HttpService")

local saveManager = {}
saveManager.__index = saveManager

function saveManager.new(library, config)
    assert(
        type(config.read) == "function" and type(config.write) == "function",
        "Provide read and write callbacks to saveManager.new"
    )

    local self = setmetatable({
        library = library,
        window = config.window,
        read = config.read,
        write = config.write,
        debounce = config.debounce or 0.5,
    }, saveManager)
    self.disconnect = library:onOptionChanged(function(_, option)
        if not self.loading and (not self.window or self.window == option.window) then
            self:queueSave()
        end
    end)

    return self
end

function saveManager:snapshot()
    local values = {}
    for flag, option in self.library.options do
        if not self.window or self.window == option.window then
            local kind = type(option.value)
            if kind == "boolean" or kind == "string" or kind == "number" then
                values[flag] = option.value
            end
        end
    end

    return values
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

    local ok, payload = pcall(httpService.JSONEncode, httpService, self:snapshot())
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

    return true
end

function saveManager:queueSave()
    if self.destroyed then
        return
    end

    if self.pending then
        task.cancel(self.pending)
    end

    self.pending = task.delay(self.debounce, function()
        self.pending = nil
        if self.saving or self.loading then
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

    local read, payload = pcall(self.read)
    if not read then
        return false, payload
    end

    if payload == nil then
        return true
    end

    if type(payload) ~= "string" then
        return false, "Storage must return a JSON string or nil"
    end

    local decoded, values = pcall(httpService.JSONDecode, httpService, payload)
    if not decoded or type(values) ~= "table" then
        return false, "Invalid saved options"
    end

    self.loading = true
    local applied, reason = pcall(function()
        for flag, value in values do
            local option = self.library.options[flag]
            if option and (not self.window or self.window == option.window) and type(value) == type(option.value) then
                option:setValue(value)
            end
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
    end
end

return saveManager
