local userInputService = game:GetService("UserInputService")

local creator = require("../modules/creator")
local getIcon = require("../modules/getIcon")
local searchIndex = require("../modules/searchIndex")
local vindex = require("../modules/vindex")
local bindScrollbar = require("../modules/scrollbar")
local text = require("./text")
local createDialog = require("./dialog")
local createBackgroundBlur = require("../modules/backgroundBlur")
local createVisibilityFade = require("../modules/visibilityFade")

local new = creator.new
local addSignal = creator.addSignal

local keys = {}
for _, key in Enum.KeyCode:GetEnumItems() do
    keys[key.Name:lower()] = key
end

return function(window)
    local search = { entries = {}, rows = { connections = {} }, opened = false }

    search.root = new("Frame", {
        Name = "SearchOverlay",
        Size = UDim2.fromScale(1, 1),
        Visible = false,
        ClipsDescendants = true,
        ZIndex = 12,
        Parent = window.surface,
    })

    local backdropCorner = new("UICorner", { CornerRadius = window.corner.CornerRadius })
    local backdropBlur = createBackgroundBlur(window, "Light", nil, { Color = "search.backdropBlurColor" })

    local backdrop = new("TextButton", {
        Name = "Backdrop",
        Text = "",
        Size = UDim2.fromScale(1, 1),
        Active = true,
        Selectable = false,
        Parent = search.root,
        themeTag = { BackgroundColor3 = "search.backdrop", BackgroundTransparency = "search.backdropTransparency" },
    }, { backdropCorner, backdropBlur.instance })
    local layoutScale = new("UIScale")
    local panelHolder = new("Frame", {
        Name = "SearchPanelHolder",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        ZIndex = 2,
        Parent = search.root,
    }, { layoutScale })
    local motionScale = new("UIScale", { Scale = 0.96 })
    local blur = createBackgroundBlur(window, "Medium", "search.transparency")

    search.panel = new("TextButton", {
        Name = "CommandSearch",
        BackgroundTransparency = 0,
        Text = "",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromScale(1, 1),
        Selectable = false,
        Parent = panelHolder,
        themeTag = {
            BackgroundColor3 = "surface.search",
        },
    }, {
        motionScale,
        blur.instance,
        new("UICorner", { CornerRadius = UDim.new(0, 16) }),
        new("UIShadow", {
            BlurRadius = UDim.new(0, 24),
            Offset = UDim2.fromOffset(0, 8),
            Spread = UDim2.fromOffset(4, 3),
            ZIndex = -1,
            themeTag = { Color = "search.shadow", Transparency = "search.shadowTransparency" },
        }),
        new("UIStroke", { themeTag = { Color = "color.stroke", Transparency = "search.strokeTransparency" } }),
    })

    local content = new("Frame", {
        Size = UDim2.fromScale(1, 1),
        Parent = search.panel,
    }, {
        new("UIPadding", {
            PaddingLeft = UDim.new(0, 12),
            PaddingRight = UDim.new(0, 12),
            PaddingTop = UDim.new(0, 12),
            PaddingBottom = UDim.new(0, 12),
        }),
        new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 10) }),
    })

    local queryBar = new("Frame", {
        Name = "QueryBar",
        LayoutOrder = 1,
        Size = UDim2.new(1, 0, 0, 38),
        Parent = content,
        themeTag = { BackgroundColor3 = "search.query", BackgroundTransparency = "search.queryTransparency" },
    }, {
        new("UICorner", { CornerRadius = UDim.new(0, 8) }),
        new("UIPadding", { PaddingLeft = UDim.new(0, 11), PaddingRight = UDim.new(0, 11) }),
        new("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            SortOrder = Enum.SortOrder.LayoutOrder,
            Padding = UDim.new(0, 9),
        }),
    })

    getIcon("search", 18, {
        LayoutOrder = 1,
        Parent = queryBar,
        themeTag = { ImageColor3 = "color.muted" },
    })

    local editor = new("Frame", {
        LayoutOrder = 2,
        Size = UDim2.fromScale(0, 1),
        ClipsDescendants = true,
        Parent = queryBar,
    }, { new("UIFlexItem", { FlexMode = Enum.UIFlexMode.Fill }) })

    search.input = new("TextBox", {
        Name = "SearchInput",
        ZIndex = 2,
        Text = "",
        PlaceholderText = "Search by name or flag",
        TextSize = 16,
        TextXAlignment = Enum.TextXAlignment.Left,
        Size = UDim2.fromScale(1, 1),
        ClipsDescendants = true,
        Parent = editor,
        themeTag = {
            BackgroundTransparency = "search.hiddenTransparency",
            TextColor3 = "color.text",
            PlaceholderColor3 = "color.muted",
        },
    })

    local ghost = new("TextLabel", {
        Name = "Ghost",
        ZIndex = 1,
        Size = search.input.Size,
        Text = "",
        FontFace = search.input.FontFace,
        TextSize = search.input.TextSize,
        TextXAlignment = search.input.TextXAlignment,
        TextYAlignment = search.input.TextYAlignment,
        TextTransparency = 0.35,
        ClipsDescendants = true,
        Parent = editor,
        themeTag = { TextColor3 = "search.ghost" },
    })

    local function updateGhost()
        local input = search.input
        local command = search.command
        local suffix = ""
        local selected = search.entries[search.selected]

        if command and command.verb == "set" and command.value then
            if selected and selected.suggestion then
                suffix = searchIndex.complete(search.entries, search.selected, selected.prefix)
            end
        elseif command and not command.error and command.raw == "" then
            if selected and search.selected <= search.historyCount then
                suffix = vindex.quote(selected.flag)
            end
        elseif not command or not command.error then
            local query = command and command.raw or input.Text
            suffix = searchIndex.complete(search.entries, search.selected, query, command and vindex.quote)
        end

        -- Draw the full suggestion behind the editable text with the same font and bounds.
        ghost.Visible = window.ghostText
            and suffix ~= ""
            and input.TextFits
            and input.TextBounds.X < input.AbsoluteSize.X
        ghost.Text = ghost.Visible and input.Text .. suffix or ""
    end

    search.list = new("ScrollingFrame", {
        Name = "SearchResults",
        LayoutOrder = 2,
        Size = UDim2.fromScale(1, 0),
        CanvasSize = UDim2.fromOffset(0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        Active = true,
        Parent = content,
        themeTag = { ScrollBarImageColor3 = "color.muted" },
    }, {
        new("UIFlexItem", { FlexMode = Enum.UIFlexMode.Fill }),
        new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 4) }),
    })

    bindScrollbar(search.list)

    local function updateBackdropBlur(amount)
        if backdropBlur.instance then
            local transparency = window:getTheme()["search.backdropBlurTransparency"]
            backdropBlur.instance.Transparency = transparency + (1 - transparency) * amount
            backdropBlur:setVisible(amount < 1)
        end
    end

    local backdropFade = createVisibilityFade(window, backdrop, updateBackdropBlur)
    local fade = createVisibilityFade(window, panelHolder, function(amount)
        motionScale.Scale = 1 - amount * 0.04
    end)

    search.dialog = createDialog(window, search, panelHolder, fade)

    local function setInput(value)
        search.input.Text = value
        search.input.CursorPosition = (utf8.len(value) or #value) + 1
    end

    local function fill(value)
        value = vindex.clean(value)
        search.input.Text = value
        search.input:CaptureFocus()
        setInput(value)
    end

    local function complete(value, tab)
        -- Restore the text after Roblox dispatches the native keystroke.
        value = vindex.clean(value)
        search.tabCompletion = tab and value or nil
        search.input:ReleaseFocus()
        setInput(value)
        task.defer(function()
            if search.opened and not search.dialog.active and not window.destroyed then
                fill(value)
            end
        end)
    end

    local function submit(input)
        searchIndex.submit(window, input, keys, function(ok, message, _, line, silent)
            if not ok or not silent then
                window:notify({ title = ok and "Vindex" or "Vindex error", text = message, duration = 3 })
            end

            if ok then
                search:setOpen(false)
            elseif search.opened then
                fill(line)
            end
        end)
    end

    local function choose(option, tab, clicked)
        if not search.opened or search.dialog.active then
            return
        end

        local input, run = searchIndex.pick(window.library, window, search.input.Text, option, tab, clicked)

        if input then
            if run then
                submit(input)
            else
                complete(input, tab)
            end
        elseif
            not tab
            and not search.command
            and option
            and not option.verb
            and window:jumpToOption(option.storageKey or option.flag)
        then
            searchIndex.used(window, option)
            searchIndex.record(window.library, option.storageKey or option.flag)
            window.library:_notifySearchHistoryChanged(option)
            window.preferencesChanged:Fire()
            search:setOpen(false)
        elseif not tab and not clicked then
            fill(search.input.Text)
        end
    end

    local function addResult(option, order)
        local slot = new("Frame", {
            LayoutOrder = order,
            Size = UDim2.new(1, 0, 0, option.suggestion and not option.description and 30 or 48),
            Parent = search.list,
        }, { new("UIPadding", { PaddingRight = UDim.new(0, 4) }) })
        local row = new("TextButton", {
            Name = option.verb and "Command" or "Result",
            Text = "",
            Size = UDim2.fromScale(1, 1),
            Parent = slot,
            themeTag = { BackgroundColor3 = option.verb and "search.command" or "search.highlight" },
        }, {
            new("UICorner", { CornerRadius = UDim.new(0, 7) }),
            new("UIPadding", { PaddingLeft = UDim.new(0, 9), PaddingTop = UDim.new(0, 4) }),
            new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder }),
        })

        local singleName = option.verb or option.target or option.suggestion
        local label = text(row, {
            text = singleName and option.flag or option.name .. "  ·  " .. option.flag,
            color = option.verb and "search.commandText" or "color.text",
            textSize = 14,
            order = 1,
        })

        label.TextWrapped = false
        label.TextTruncate = Enum.TextTruncate.AtEnd

        if not option.suggestion or option.description then
            local path = text(row, {
                text = option.description
                    or (option.target and "Restore window " .. option.flag)
                    or "Found in " .. searchIndex.path(option),
                color = (option.verb or option.suggestion) and "search.commandDescription" or "color.muted",
                textSize = 12,
                order = 2,
            })

            path.TextWrapped = false
            path.TextTruncate = Enum.TextTruncate.AtEnd
        end

        addSignal(search.rows, row.Activated, function()
            choose(option, false, true)
        end)

        addSignal(search.rows, row.MouseEnter, function()
            search:setSelected(table.find(search.entries, option))
        end)

        table.insert(search.entries, option)
        table.insert(search.buttons, row)
    end

    function search:setSelected(index)
        if not index or #self.entries == 0 then
            updateGhost()
            return
        end

        self.selected = math.clamp(index, 1, #self.entries)
        updateGhost()
        local theme = window:getTheme()

        for i, row in self.buttons do
            local transparency = i == self.selected and theme["search.highlightTransparency"]
                or theme["search.hiddenTransparency"]
            fade:setTransparency(row, "BackgroundTransparency", transparency)
        end
    end

    local function scrollToSelected()
        local row = search.selected and search.buttons[search.selected]
        if row then
            local delta = row.AbsolutePosition.Y - search.list.AbsolutePosition.Y
            local height = search.list.AbsoluteWindowSize.Y
            local extra = delta < 0 and delta or math.max(0, delta + row.AbsoluteSize.Y - height)

            search.list.CanvasPosition += Vector2.new(0, extra)
        end
    end

    function search:applyTheme()
        self.dialog:applyTheme()
        self:setSelected(self.selected)
        updateBackdropBlur(backdropFade.amount.Value)
    end

    function search:refresh()
        if not self.opened or self.dialog.active then
            return
        end

        local command = window.vindexCommands and vindex.parse(self.input.Text)
        if command and vindex.actions[command.verb] and not command.error then
            command = nil
        end

        self.command = command
        local history, results, groupName, hint =
            searchIndex.groups(window.library, window, self.input.Text, command, keys)

        local function selectInitial(rebuilt)
            local initial = 1
            if groupName == "value" and command.value == "" then
                for i, option in results do
                    if option.current then
                        initial = i
                        break
                    end
                end
            end

            self:setSelected(initial)
            if groupName ~= "value" or not results[initial] then
                return
            end

            if not rebuilt then
                scrollToSelected()
                return
            end

            -- The first row is already visible after a rebuild resets the canvas.
            if initial > 1 then
                local row = self.buttons[initial]
                task.delay(0, function()
                    if self.opened and self.buttons[self.selected] == row then
                        scrollToSelected()
                    end
                end)
            end
        end

        -- Keep the existing rows and their connections when only the query changed.
        local function matches(options, offset)
            for index, option in options do
                local existing = self.entries[offset + index]
                if
                    existing ~= option
                    and not (existing.verb and existing.verb == option.verb)
                    and not (existing.target and option.target and existing.flag == option.flag)
                    and not (
                        existing.suggestion
                        and option.suggestion
                        and existing.flag == option.flag
                        and existing.description == option.description
                        and existing.current == option.current
                    )
                then
                    return false
                end
            end

            return true
        end

        if
            hint == (self.hint and self.hint.Text)
            and self.groupName == groupName
            and self.historyCount == #history
            and #self.entries == #history + #results
            and matches(history, 0)
            and matches(results, #history)
        then
            for i, option in results do
                if option.suggestion then
                    self.entries[i].prefix = option.prefix
                end
            end

            selectInitial()
            return
        end

        self.groupName, self.historyCount = groupName, #history
        creator.disconnect(self.rows)

        for _, item in self.list:GetChildren() do
            if item:IsA("GuiObject") then
                item:Destroy()
            end
        end

        self.entries, self.buttons = {}, {}
        self.selected = nil
        self.list.CanvasPosition = Vector2.zero
        local order = 0

        local function group(title, options)
            if #options == 0 then
                return
            end

            order += 1
            text(self.list, { text = title, textSize = 12, color = "color.muted", order = order })

            for _, option in options do
                order += 1
                addResult(option, order)
            end
        end

        self.hint = nil
        if hint then
            self.hint = text(self.list, { text = hint, textSize = 14, color = "color.muted" })
        elseif #history + #results == 0 then
            text(self.list, { text = "No matching controls", textSize = 14, color = "color.muted" })
        end

        group("recent", history)
        group(groupName, results)

        creator.setTheme(self.list, window:getTheme())
        selectInitial(true)

        if fade.active then
            fade:capture()
        end
    end

    function search:resize(size, scale)
        size, scale = size or window.card.AbsoluteSize, scale or 1
        self.size, self.scale = size, scale
        layoutScale.Scale = scale
        local width = math.clamp(size.X / scale - 24, 1, 520)
        local height = math.clamp(size.Y / scale - 32, 1, 390)

        panelHolder.Size = UDim2.fromOffset(width, height)
        self.dialog:resize(width, height)
    end

    -- Keep the backdrop visible while a new panel starts its own entrance.
    function search:show(panel)
        if window.closing then
            return false
        end

        if not window.visible or not window.gui.Enabled then
            window:setVisibility(true)
            if not window.visible or not window.gui.Enabled or window.destroyed then
                return false
            end
        end

        if window.keyCapture then
            window.keyCapture:cancelCapture()
        end

        self.tabCompletion = nil
        self.opened = true
        self.input:ReleaseFocus()
        fade:cancel()
        fade:reset()
        fade.amount.Value = 1
        self.panel.Visible = panel == self.panel
        self.dialog.panel.Visible = panel == self.dialog.panel
        panel.Interactable = true
        motionScale.Parent = panel

        if blur.instance then
            blur.instance.Parent = panel
            blur.transparencyToken = panel == self.panel and "search.transparency" or "dialog.transparency"
            blur:update()
        end

        self:resize(self.size, self.scale)
        if panel == self.panel then
            self.input.Text = ""
            self:refresh()
            task.defer(function()
                if self.opened and not self.dialog.active and not window.destroyed then
                    self.input:CaptureFocus()
                end
            end)
        end

        if not self.root.Visible or backdropFade.amount.Value > 0 then
            backdropFade:capture()
            backdropFade:play(true, nil, function()
                backdropFade:reset()
            end)
        end

        fade:capture()
        self.root.Visible = true
        fade:play(true, blur, function()
            fade:reset()
        end)

        return true
    end

    function search:setOpen(open)
        if window.destroyed or open == self.opened then
            return
        end

        if open then
            self:show(self.panel)
            return
        end

        if self.dialog.active then
            self.dialog:answer(false)
            return
        end

        self.tabCompletion = nil
        self.opened = false
        self.input:ReleaseFocus()
        local panel = self.dialog.panel.Visible and self.dialog.panel or self.panel
        panel.Interactable = false
        backdropFade:capture()
        backdropFade:play(false, nil, function()
            backdropFade:reset()
        end)

        fade:capture()
        return fade:play(false, blur, function()
            self.root.Visible = false
            self.dialog.panel.Visible = false
            self.panel.Visible = true
            fade:reset()
        end)
    end

    local function autocomplete()
        local selected = search.entries[search.selected]
        if search.command or (selected and selected.verb) then
            choose(selected, true)
        elseif ghost.Visible then
            complete(ghost.Text, true)
        end
    end

    function search:handleKey(key)
        if key == Enum.KeyCode.Escape then
            self:setOpen(false)
        elseif key == Enum.KeyCode.Tab or key == Enum.KeyCode.Right then
            local input = self.input
            if not input:IsFocused() or vindex.query(input.Text) == "" then
                return
            end

            if key == Enum.KeyCode.Right and input.CursorPosition ~= (utf8.len(input.Text) or #input.Text) + 1 then
                return
            end

            autocomplete()
        elseif key == Enum.KeyCode.Down or key == Enum.KeyCode.Up then
            local direction = key == Enum.KeyCode.Down and 1 or -1

            self:setSelected((self.selected or 1) + direction)
            scrollToSelected()
        end
    end

    function search:destroy()
        self.opened = false
        self.dialog:destroy()
        creator.disconnect(self.rows)
        backdropFade:cancel()
        fade:cancel()
        backdropFade:reset()
        fade:reset()
    end

    addSignal(window, window.corner:GetPropertyChangedSignal("CornerRadius"), function()
        backdropCorner.CornerRadius = window.corner.CornerRadius
    end)

    addSignal(window, userInputService.InputEnded, function(input)
        if input.KeyCode == Enum.KeyCode.Tab then
            search.tabCompletion = nil
        end
    end)

    addSignal(window, userInputService.InputBegan, function(input)
        local kind = input.UserInputType
        if kind == Enum.UserInputType.Keyboard and input.KeyCode ~= Enum.KeyCode.Tab then
            search.tabCompletion = nil
        end

        if not search.opened or (kind ~= Enum.UserInputType.MouseButton1 and kind ~= Enum.UserInputType.Touch) then
            return
        end

        local panel = search.dialog.active and search.dialog.panel or search.panel
        local position = panel.AbsolutePosition
        local size = panel.AbsoluteSize
        local x, y = input.Position.X - position.X, input.Position.Y - position.Y

        if x < 0 or y < 0 or x >= size.X or y >= size.Y then
            search:setOpen(false)
        end
    end)

    addSignal(window, search.input:GetPropertyChangedSignal("TextBounds"), updateGhost)
    addSignal(window, search.input:GetPropertyChangedSignal("AbsoluteSize"), updateGhost)
    addSignal(window, search.input:GetPropertyChangedSignal("Text"), function()
        local value = search.input.Text
        local cleaned = vindex.clean(value)
        local expected = search.tabCompletion

        if expected and value:sub(1, #expected) == expected and value:sub(#expected + 1):match("^%s+$") then
            cleaned = expected
        end

        if cleaned ~= value then
            setInput(cleaned)
        end

        search:refresh()
    end)

    addSignal(window, search.input.FocusLost, function(enterPressed)
        if not search.opened or search.dialog.active or not enterPressed then
            return
        end

        -- A whitespace-only edit shows the empty list without opening its first control.
        if search.input.Text ~= "" and vindex.query(search.input.Text) == "" then
            return
        end

        choose(search.entries[search.selected], false)
    end)

    return search
end
