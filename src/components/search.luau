local userInputService = game:GetService("UserInputService")

local creator = require(script.Parent.Parent.modules.creator)
local searchIndex = require(script.Parent.Parent.modules.searchIndex)
local text = require(script.Parent.text)
local tween = require(script.Parent.Parent.modules.tween)
local createVisibilityFade = require(script.Parent.Parent.modules.visibilityFade)

local new = creator.new
local addSignal = creator.addSignal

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
    new("TextButton", {
        Name = "Backdrop",
        Text = "",
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = Color3.new(0, 0, 0),
        BackgroundTransparency = 0.75,
        Active = true,
        Selectable = false,
        Parent = search.root,
        themeTag = { BackgroundTransparency = "searchBackdropTransparency" },
    }, { backdropCorner })
    local layoutScale = new("UIScale")
    local panelHolder = new("Frame", {
        Name = "SearchPanelHolder",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        ZIndex = 2,
        Parent = search.root,
    }, { layoutScale })
    local motionScale = new("UIScale", { Scale = 0.96 })
    search.panel = new("TextButton", {
        Name = "CommandSearch",
        Text = "",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 0,
        Selectable = false,
        Parent = panelHolder,
        themeTag = { BackgroundColor3 = "searchSurface", BackgroundTransparency = "searchTransparency" },
    }, {
        motionScale,
        new("UICorner", { CornerRadius = UDim.new(0, 16) }),
        new("UIShadow", {
            BlurRadius = UDim.new(0, 24),
            Offset = UDim2.fromOffset(0, 8),
            Spread = UDim2.fromOffset(4, 3),
            ZIndex = -1,
            Transparency = 0.8,
            themeTag = { Color = "shadow" },
        }),
        new("UIStroke", { Transparency = 0.2, themeTag = { Color = "stroke" } }),
    })

    local queryBar = new("Frame", {
        Name = "QueryBar",
        Position = UDim2.fromOffset(12, 12),
        Size = UDim2.new(1, -24, 0, 40),
        BackgroundTransparency = 0.9,
        Parent = search.panel,
        themeTag = { BackgroundColor3 = "searchHighlight" },
    }, { new("UICorner", { CornerRadius = UDim.new(0, 8) }) })
    new("Frame", {
        Position = UDim2.new(0, 13, 0.5, -7),
        Size = UDim2.fromOffset(12, 12),
        Parent = queryBar,
    }, {
        new("UICorner", { CornerRadius = UDim.new(1, 0) }),
        new("UIStroke", { Thickness = 1.5, themeTag = { Color = "muted" } }),
    })

    new("Frame", {
        Position = UDim2.new(0, 23, 0.5, 3),
        Size = UDim2.fromOffset(6, 2),
        Rotation = 45,
        BackgroundTransparency = 0,
        Parent = queryBar,
        themeTag = { BackgroundColor3 = "muted" },
    })

    search.input = new("TextBox", {
        Name = "SearchInput",
        Text = "",
        PlaceholderText = "Search by name or flag",
        TextSize = 16,
        TextXAlignment = Enum.TextXAlignment.Left,
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(38, 0),
        Size = UDim2.new(1, -49, 1, 0),
        Parent = queryBar,
        themeTag = { TextColor3 = "text", PlaceholderColor3 = "muted" },
    })

    search.list = new("ScrollingFrame", {
        Name = "SearchResults",
        Position = UDim2.fromOffset(12, 60),
        Size = UDim2.new(1, -24, 1, -72),
        CanvasSize = UDim2.fromOffset(0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        Active = true,
        Parent = search.panel,
        themeTag = { ScrollBarImageColor3 = "muted" },
    }, {
        new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 4) }),
    })

    local fade = createVisibilityFade(window, search.root, function(amount)
        motionScale.Scale = 1 - amount * 0.04
    end)

    local animation

    local function choose(option)
        if search.opened and window:jumpToOption(option.flag) then
            searchIndex.record(window.library, option.flag)
            search:setOpen(false)
        end
    end

    local function addResult(option, order)
        local row = new("TextButton", {
            Name = "Result",
            Text = "",
            LayoutOrder = order,
            Size = UDim2.new(1, -4, 0, 48),
            Parent = search.list,
            themeTag = { BackgroundColor3 = "searchHighlight" },
        }, {
            new("UICorner", { CornerRadius = UDim.new(0, 7) }),
            new("UIPadding", { PaddingLeft = UDim.new(0, 9), PaddingTop = UDim.new(0, 4) }),
            new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder }),
        })

        local label = text(row, { text = option.name .. "  ·  " .. option.flag, textSize = 14, order = 1 })
        local path =
            text(row, { text = "Found in " .. searchIndex.path(option), textSize = 12, color = "muted", order = 2 })
        label.TextWrapped = false
        path.TextWrapped = false
        label.TextTruncate = Enum.TextTruncate.AtEnd
        path.TextTruncate = Enum.TextTruncate.AtEnd
        addSignal(search.rows, row.Activated, function()
            choose(option)
        end)

        addSignal(search.rows, row.MouseEnter, function()
            search:setSelected(table.find(search.entries, option))
        end)

        table.insert(search.entries, option)
        table.insert(search.buttons, row)
    end

    function search:setSelected(index)
        if not index or #self.entries == 0 then
            return
        end

        self.selected = math.clamp(index, 1, #self.entries)
        for i, row in self.buttons do
            fade:setTransparency(row, "BackgroundTransparency", i == self.selected and 0.9 or 1)
        end
    end

    function search:refresh()
        if not self.opened then
            return
        end

        creator.disconnect(self.rows)
        for _, item in self.list:GetChildren() do
            if item:IsA("GuiObject") then
                item:Destroy()
            end
        end

        self.entries, self.buttons = {}, {}
        self.selected = nil
        self.list.CanvasPosition = Vector2.zero
        local history, results = searchIndex.getResults(window.library, window, self.input.Text)
        local order = 0

        local function group(title, options)
            if #options == 0 then
                return
            end

            order += 1
            text(self.list, { text = title, textSize = 12, color = "muted", order = order })

            for _, option in options do
                order += 1
                addResult(option, order)
            end
        end

        group("recent", history)
        group(self.input.Text:match("%S") and "results" or "suggested", results)

        if #self.entries == 0 then
            text(self.list, { text = "No matching controls", textSize = 14, color = "muted" })
        end

        creator.setTheme(self.list, window:getTheme())
        self:setSelected(1)

        if animation then
            fade:capture()
        end
    end

    function search:resize(size, scale)
        layoutScale.Scale = scale
        panelHolder.Size =
            UDim2.fromOffset(math.clamp(size.X / scale - 24, 1, 520), math.clamp(size.Y / scale - 32, 1, 390))
    end

    function search:setOpen(open)
        if open == self.opened then
            return
        end

        self.opened = open
        if animation then
            animation:Cancel()
            animation = nil
        end

        self.panel.Interactable = open
        if open then
            self.input.Text = ""
            self:refresh()
            task.defer(function()
                if self.opened and not window.destroyed then
                    self.input:CaptureFocus()
                end
            end)
        else
            self.input:ReleaseFocus()
        end

        fade:capture()
        self.root.Visible = true
        local motion = tween.play(fade.amount, { Value = open and 0 or 1 }, open and "show" or "hide")
        animation = motion
        motion.Completed:Once(function(state)
            if state == Enum.PlaybackState.Completed and animation == motion then
                animation = nil
                self.root.Visible = self.opened
                fade:reset()
            end
        end)
    end

    function search:handleKey(key)
        if key == Enum.KeyCode.Escape then
            self:setOpen(false)
        elseif key == Enum.KeyCode.Down or key == Enum.KeyCode.Up then
            local direction = key == Enum.KeyCode.Down and 1 or -1
            self:setSelected((self.selected or 1) + direction)
            local row = self.selected and self.buttons[self.selected]

            if row then
                local delta = row.AbsolutePosition.Y - self.list.AbsolutePosition.Y
                local height = self.list.AbsoluteWindowSize.Y
                local extra = delta < 0 and delta or math.max(0, delta + row.AbsoluteSize.Y - height)

                self.list.CanvasPosition += Vector2.new(0, extra)
            end
        end
    end

    function search:destroy()
        self.opened = false
        creator.disconnect(self.rows)

        if animation then
            animation:Cancel()
        end
    end

    addSignal(window, window.corner:GetPropertyChangedSignal("CornerRadius"), function()
        backdropCorner.CornerRadius = window.corner.CornerRadius
    end)

    addSignal(window, userInputService.InputBegan, function(input)
        local kind = input.UserInputType
        if not search.opened or (kind ~= Enum.UserInputType.MouseButton1 and kind ~= Enum.UserInputType.Touch) then
            return
        end

        local position = search.panel.AbsolutePosition
        local size = search.panel.AbsoluteSize
        local x, y = input.Position.X - position.X, input.Position.Y - position.Y

        if x < 0 or y < 0 or x >= size.X or y >= size.Y then
            search:setOpen(false)
        end
    end)

    addSignal(window, search.input:GetPropertyChangedSignal("Text"), function()
        search:refresh()
    end)

    addSignal(window, search.input.FocusLost, function(enterPressed)
        if search.opened and enterPressed and search.selected then
            choose(search.entries[search.selected])
        end
    end)

    return search
end
