local userInputService = game:GetService("UserInputService")
local textService = game:GetService("TextService")

local creator = require(script.Parent.Parent.modules.creator)
local tween = require(script.Parent.Parent.modules.tween)
local text = require(script.Parent.text)
local createBackgroundBlur = require(script.Parent.Parent.modules.backgroundBlur)
local createVisibilityFade = require(script.Parent.Parent.modules.visibilityFade)

local new = creator.new
local addSignal = creator.addSignal
local maximum = 5
local defaultWidth = 330
local collapsedHeight = 48
local cornerRadius = UDim.new(0, 11)
local expandedGap = 12
local stackStep = 8
local stackInset = 11
local padding = 12
local textGap = 2
local closeSpace = 34

return function(window, parent, settings)
    settings = settings or {}
    local maxWidth = settings.width or defaultWidth
    local minHeight = settings.minHeight or collapsedHeight
    local stack = {
        entries = {},
        closing = {},
        expanded = false,
        width = maxWidth,
        windowVisible = parent ~= nil or window.visible,
    }

    local order = 0
    local layoutQueued = false
    local destroyed = false

    stack.scale = new("UIScale")
    stack.root = new("Frame", {
        Name = "Notifications",
        AnchorPoint = Vector2.new(1, 1),
        Position = UDim2.new(1, -30, 1, -30),
        Size = UDim2.fromOffset(maxWidth, 0),
        Visible = false,
        ZIndex = window.card.ZIndex,
        Parent = parent or window.gui,
    }, { stack.scale })

    local function place(entry, position, size)
        if entry.targetPosition == position and entry.targetSize == size then
            return
        end

        local placed = entry.targetSize ~= nil
        entry.targetPosition, entry.targetSize = position, size

        if entry.motion then
            entry.motion:Cancel()
        end

        if not placed then
            entry.slot.Position = position
            entry.slot.Size = size
            return
        end

        entry.motion = tween.play(entry.slot, { Position = position, Size = size }, "notification")
    end

    local function setDetails(entry, visible)
        if entry.detailsVisible == visible then
            return
        end

        local first = entry.detailsVisible == nil
        entry.detailsVisible = visible
        entry.closeButton.Active = visible
        entry.closeButton.Selectable = visible

        if entry.detailMotion then
            entry.detailMotion:Cancel()
        end

        local transparency = visible and 0 or 1
        if first then
            entry.detail.Value = transparency
        else
            entry.detailMotion = tween.play(entry.detail, { Value = transparency }, "hover")
        end
    end

    function stack:layout()
        local count = #self.entries
        local top = 0
        local frontHeight = count > 0 and self.entries[count].contentHeight or collapsedHeight
        local nextBottom = 0
        local stackReveal = 0

        for index = count, 1, -1 do
            local entry = self.entries[index]
            local depth = count - index
            local showContent = self.expanded or depth == 0
            local height = showContent and entry.contentHeight or collapsedHeight
            local inset = self.expanded and 0 or math.min(depth * stackInset, self.width * 0.1 * depth)
            local bottom = nextBottom

            if not self.expanded and depth > 0 then
                stackReveal += stackStep - depth + 1
                bottom = frontHeight - height + stackReveal
            end

            setDetails(entry, showContent)
            place(entry, UDim2.new(1, -inset, 1, -bottom), UDim2.fromOffset(self.width - inset * 2, height))
            top = math.max(top, bottom + height)
            nextBottom += height + expandedGap
        end

        self.root.Size = UDim2.fromOffset(self.width, math.max(1, top))
        self.root.Visible = count > 0 or next(self.closing) ~= nil
    end

    local function queueLayout()
        if layoutQueued then
            return
        end

        layoutQueued = true
        task.defer(function()
            layoutQueued = false
            if not destroyed then
                stack:layout()
            end
        end)
    end

    local function textHeight(label, width)
        local params = new("GetTextBoundsParams", {
            Font = label.FontFace,
            Size = label.TextSize,
            Text = label.Text,
            Width = width,
        })

        local ok, bounds = pcall(textService.GetTextBoundsAsync, textService, params)
        params:Destroy()

        if ok then
            return math.ceil(bounds.Y) + 1
        end

        return math.max(label.TextSize, math.ceil(label.TextBounds.Y / stack.scale.Scale))
    end

    local function measure(entry)
        entry.measurement = (entry.measurement or 0) + 1
        local measurement = entry.measurement
        local width = math.max(1, stack.width - padding - closeSpace)

        task.spawn(function()
            local titleHeight = textHeight(entry.title, width)
            local messageHeight = entry.message and textHeight(entry.message, width) or 0

            if entry.closed or measurement ~= entry.measurement then
                return
            end

            local height = titleHeight + 2 * padding
            entry.title.Size = UDim2.new(1, 0, 0, titleHeight)

            if entry.message then
                entry.message.Size = UDim2.new(1, 0, 0, messageHeight)
                height += textGap + messageHeight
            end

            entry.contentHeight = math.max(minHeight, height)
            entry.copy.Size = UDim2.fromOffset(width, entry.contentHeight)
            queueLayout()
        end)
    end

    function stack:resize(scale)
        local viewport = window.gui.AbsoluteSize
        if viewport.X <= 0 or viewport.Y <= 0 then
            return
        end

        self.scale.Scale = scale
        local width = math.clamp((viewport.X - 60) / scale, 1, maxWidth)

        if width ~= self.width then
            self.width = width
            for _, entry in self.entries do
                measure(entry)
            end
        end

        self:layout()
    end

    local function finish(entry)
        if stack.closing[entry] then
            stack.closing[entry] = nil
            creator.disconnect(entry)

            if entry.detailMotion then
                entry.detailMotion:Cancel()
            end

            entry.slot:Destroy()
            if #stack.entries == 0 and not next(stack.closing) then
                stack.root.Visible = false
            end
        end
    end

    local function stopTimer(entry)
        if entry.timer then
            task.cancel(entry.timer)
            entry.timer = nil
        end
    end

    local function present(entry, visible, onComplete)
        entry.fade:capture()
        entry.fade:play(visible, entry.blur, function()
            if visible then
                entry.fade:reset()
            end

            if onComplete then
                onComplete()
            end
        end)
    end

    function stack:setWindowVisible(visible)
        if visible == self.windowVisible then
            return
        end

        self.windowVisible = visible
        if not visible and self.expanded then
            self.expanded = false
            self:layout()
        end

        for _, entry in self.entries do
            entry.root.Interactable = visible
            present(entry, visible)
        end
    end

    local function close(entry)
        if entry.closed then
            return
        end

        entry.closed = true
        stopTimer(entry)
        table.remove(stack.entries, table.find(stack.entries, entry))
        stack.closing[entry] = true

        if #stack.entries == 0 then
            stack.expanded = false
        end

        if entry.motion then
            entry.motion:Cancel()
            entry.motion = nil
        end

        entry.root.Interactable = false
        entry.closeButton.Active = false
        entry.closeButton.Selectable = false
        queueLayout()
        present(entry, false, function()
            finish(entry)
        end)
    end

    function stack:push(config)
        config = config or {}
        order += 1
        local entry = { connections = {}, contentHeight = minHeight }
        entry.blur = createBackgroundBlur(window, "Heavy", "notification.transparency")
        entry.border = new("UIStroke", { Transparency = 0.42, themeTag = { Color = "color.focusRing" } })
        entry.shadow = new("UIShadow", {
            BlurRadius = UDim.new(0, 16),
            Offset = UDim2.fromOffset(0, 6),
            ZIndex = -1,
            Transparency = 0.8,
            themeTag = { Color = "color.shadow" },
        })

        entry.slot = new("Frame", {
            Name = "NotificationSlot",
            AnchorPoint = Vector2.new(1, 1),
            ZIndex = order,
            Parent = self.root,
        })

        entry.root = new("Frame", {
            Name = "Notification",
            AnchorPoint = Vector2.new(1, 1),
            Position = UDim2.new(1, 0, 1, 18),
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 0,
            Interactable = self.windowVisible,
            ClipsDescendants = true,
            Parent = entry.slot,
            themeTag = {
                BackgroundColor3 = "surface.notification",
            },
        }, {
            entry.blur.instance,
            entry.border,
            entry.shadow,
            new("UICorner", { CornerRadius = cornerRadius }),
        })

        if window.notificationImage and window.notificationImage ~= "" then
            new("ImageLabel", {
                Name = "NotificationImage",
                Size = UDim2.fromScale(1, 1),
                ZIndex = 0,
                Image = window.notificationImage,
                ImageTransparency = 0.84,
                ScaleType = Enum.ScaleType.Crop,
                Parent = entry.root,
            }, { new("UICorner", { CornerRadius = cornerRadius }) })
        end

        entry.layout = new("UIListLayout", {
            SortOrder = Enum.SortOrder.LayoutOrder,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            Padding = UDim.new(0, textGap),
        })

        entry.copy = new("Frame", {
            AnchorPoint = Vector2.new(0, 0.5),
            Position = UDim2.new(0, padding, 0.5, 0),
            Size = UDim2.fromOffset(math.max(1, self.width - padding - closeSpace), minHeight),
            Parent = entry.root,
        }, { entry.layout })

        entry.title = text(entry.copy, {
            text = tostring(config.title or "notification"),
            textSize = 18,
            weight = Enum.FontWeight.Medium,
            order = 1,
        })

        if config.text and config.text ~= "" then
            entry.message = text(entry.copy, {
                text = tostring(config.text),
                textSize = 18,
                color = "color.muted",
                order = 2,
            })
        end

        entry.closeButton = new("TextButton", {
            Name = "Dismiss",
            Text = "×",
            TextSize = 19,
            AnchorPoint = Vector2.new(1, 0),
            Position = UDim2.new(1, -6, 0, 5),
            Size = UDim2.fromOffset(26, 26),
            Parent = entry.root,
            themeTag = { TextColor3 = "color.muted" },
        })

        function entry:close()
            close(self)
        end

        addSignal(entry, entry.closeButton.Activated, function()
            entry:close()
        end)

        local function watchText(label)
            label.AutomaticSize = Enum.AutomaticSize.None
            addSignal(entry, label:GetPropertyChangedSignal("Text"), function()
                if not entry.closed then
                    measure(entry)
                end
            end)
        end

        watchText(entry.title)
        if entry.message then
            watchText(entry.message)
        end

        measure(entry)

        entry.fade = createVisibilityFade(entry, entry.root, function(amount)
            entry.root.Position = UDim2.new(1, 0, 1, 18 * amount)
        end)

        entry.detail = new("NumberValue", { Value = 0, Parent = entry.root })
        addSignal(entry, entry.detail:GetPropertyChangedSignal("Value"), function()
            local transparency = entry.detail.Value
            entry.fade:setTransparency(entry.title, "TextTransparency", transparency)

            if entry.message then
                entry.fade:setTransparency(entry.message, "TextTransparency", transparency)
            end

            entry.fade:setTransparency(entry.closeButton, "TextTransparency", transparency)
        end)

        entry.blur:update()
        creator.setTheme(entry.root, window:getTheme())
        table.insert(self.entries, entry)

        if #self.entries > maximum then
            self.entries[1]:close()
        end

        self:layout()

        if self.windowVisible then
            present(entry, true)
        else
            entry.fade:capture()
        end

        local duration = config.duration == nil and 4.5 or config.duration
        if type(duration) == "number" and duration > 0 then
            entry.timer = task.delay(duration, function()
                entry.timer = nil
                entry:close()
            end)
        end

        return entry
    end

    function stack:clear()
        for _, entry in table.clone(self.entries) do
            entry:close()
        end
    end

    function stack:destroy()
        destroyed = true
        local function dispose(entry)
            entry.closed = true
            stopTimer(entry)
            creator.disconnect(entry)

            if entry.motion then
                entry.motion:Cancel()
            end

            entry.fade:cancel()

            if entry.detailMotion then
                entry.detailMotion:Cancel()
            end
        end

        for _, entry in self.entries do
            dispose(entry)
        end

        for entry in self.closing do
            dispose(entry)
        end

        table.clear(self.entries)
        table.clear(self.closing)
    end

    local function setExpanded(expanded)
        if stack.expanded ~= expanded then
            stack.expanded = expanded
            stack:layout()
        end
    end

    addSignal(window, userInputService.InputChanged, function(input)
        if
            input.UserInputType ~= Enum.UserInputType.MouseMovement
            or not stack.windowVisible
            or #stack.entries == 0
        then
            return
        end

        local cursor = Vector2.new(input.Position.X, input.Position.Y) - stack.root.AbsolutePosition
        local size = stack.root.AbsoluteSize
        local margin = stack.expanded and 8 or 0

        setExpanded(
            cursor.X >= -margin and cursor.X <= size.X + margin and cursor.Y >= -margin and cursor.Y <= size.Y + margin
        )
    end)

    addSignal(window, userInputService.WindowFocusReleased, function()
        setExpanded(false)
    end)

    return stack
end
