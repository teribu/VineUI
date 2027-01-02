local creator = require("../modules/creator")
local getIcon = require("../modules/getIcon")
local interaction = require("../modules/interaction")
local bindScrollbar = require("../modules/scrollbar")
local tween = require("../modules/tween")

local new = creator.new
local addSignal = creator.addSignal

local tabHeight = 33
local indicatorBottomOffset = -7
local tabGap = 6
local contentGap = 6
local tabBottomPadding = 3
local indicatorWidth = 20
local indicatorHeight = 2

return function(window, parent, fade)
    local header = { items = {}, order = 0 }
    header.padding = new("UIPadding", {
        PaddingLeft = UDim.new(0, 24),
        PaddingRight = UDim.new(0, 24),
    })

    header.root = new("Frame", {
        Name = "Header",
        ClipsDescendants = true,
        LayoutOrder = 1,
        Size = UDim2.new(1, 0, 0, 40),
        Parent = parent,
    }, { header.padding })
    header.strip = new("ScrollingFrame", {
        Name = "Tabs",
        ClipsDescendants = false,
        Active = true,
        AutomaticCanvasSize = Enum.AutomaticSize.X,
        CanvasSize = UDim2.fromOffset(0, 0),
        ScrollingDirection = Enum.ScrollingDirection.X,
        ScrollBarThickness = 2,
        Size = UDim2.fromScale(1, 1),
        Parent = header.root,
        themeTag = { ScrollBarImageColor3 = "color.stroke" },
    })

    bindScrollbar(header.strip)

    local tabList = new("Frame", {
        Name = "TabList",
        ClipsDescendants = false,
        AutomaticSize = Enum.AutomaticSize.X,
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.fromScale(0, 0.5),
        Size = UDim2.fromOffset(0, tabHeight),
        Parent = header.strip,
    }, {
        new("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            Padding = UDim.new(0, tabGap),
            SortOrder = Enum.SortOrder.LayoutOrder,
        }),
    })

    header.indicator = new("Frame", {
        Name = "Indicator",
        AnchorPoint = Vector2.new(0.5, 1),
        Size = UDim2.fromOffset(indicatorWidth, indicatorHeight),
        BackgroundTransparency = 0,
        Visible = false,
        ZIndex = 2,
        Parent = header.strip,
        themeTag = { BackgroundColor3 = "color.focusRing" },
    }, { new("UICorner", { CornerRadius = UDim.new(1, 0) }) })
    local indicator = header.indicator
    local indicatorSlide
    local indicatorWidthTween
    local shrinkTask

    local function cancelIndicator()
        if shrinkTask then
            task.cancel(shrinkTask)
            shrinkTask = nil
        end

        if indicatorSlide then
            indicatorSlide:Cancel()
            indicatorSlide = nil
        end

        if indicatorWidthTween then
            indicatorWidthTween:Cancel()
            indicatorWidthTween = nil
        end
    end

    local function indicatorPosition(x)
        return UDim2.new(0, x, 1, indicatorBottomOffset)
    end

    local indicatorTarget
    local function moveIndicator(animate)
        local item = header.items[header.selected]
        if not item then
            cancelIndicator()
            indicatorTarget = nil
            indicator.Visible = false
            return
        end

        local button = item.button
        local scale = button.AbsoluteSize.Y / tabHeight
        if scale <= 0 then
            return
        end

        local center = button.AbsolutePosition.X - tabList.AbsolutePosition.X + button.AbsoluteSize.X / 2
        local destination = math.round(center / scale)
        if destination == indicatorTarget then
            return
        end

        cancelIndicator()
        indicatorTarget = destination
        local start = indicator.Position.X.Offset

        if not animate or not indicator.Visible or fade.active or math.abs(destination - start) < 1 then
            indicator.Position = indicatorPosition(destination)
            indicator.Size = UDim2.fromOffset(indicatorWidth, indicatorHeight)
            indicator.Visible = true
            return
        end

        local stretch = math.clamp(math.abs(destination - start) * 0.25, 14, 36)
        indicatorSlide = tween.play(indicator, { Position = indicatorPosition(destination) }, "tabGlide")
        indicatorWidthTween = tween.play(indicator, {
            Size = UDim2.fromOffset(indicatorWidth + stretch, indicatorHeight),
        }, "tabStretch")

        shrinkTask = task.delay(0.13, function()
            shrinkTask = nil
            indicatorWidthTween:Cancel()
            indicatorWidthTween = tween.play(indicator, {
                Size = UDim2.fromOffset(indicatorWidth, indicatorHeight),
            }, "tabShrink")
        end)
    end

    local function paint(item, theme, selected, preset)
        if item.colorTween then
            item.colorTween:Cancel()
        end
        if item.titleTween then
            item.titleTween:Cancel()
        end
        if item.iconTween then
            item.iconTween:Cancel()
        end

        local textTransparency = selected and 0 or (item.hovered and 0.12 or 0.3)
        local background = not selected and item.hovered and Color3.new(1, 1, 1) or theme["color.layer"]
        local transparency = selected and theme["card.transparency"]
            or (item.hovered and theme["tab.hoverTransparency"] or 1)

        if preset and not fade.active then
            item.colorTween = tween.play(item.button, {
                BackgroundColor3 = background,
                BackgroundTransparency = transparency,
            }, preset)
            item.titleTween = tween.play(item.title, {
                TextColor3 = theme["color.text"],
                TextTransparency = textTransparency,
            }, preset)
            if item.icon then
                item.iconTween = tween.play(item.icon, {
                    ImageColor3 = theme["color.text"],
                    ImageTransparency = textTransparency,
                }, preset)
            end
        else
            if item.icon then
                item.icon.ImageColor3 = theme["color.text"]
                fade:setTransparency(item.icon, "ImageTransparency", textTransparency)
            end
            item.title.TextColor3 = theme["color.text"]
            fade:setTransparency(item.title, "TextTransparency", textTransparency)
            item.button.BackgroundColor3 = background
            fade:setTransparency(item.button, "BackgroundTransparency", transparency)
        end
    end

    function header:add(id, title, iconName)
        self.order += 1
        local button = new("TextButton", {
            Name = id,
            Text = "",
            AutomaticSize = Enum.AutomaticSize.X,
            Size = UDim2.fromOffset(0, tabHeight),
            LayoutOrder = self.order,
            Selectable = true,
            Parent = tabList,
        }, {
            new("UICorner", { CornerRadius = UDim.new(0, 9) }),
            new("UIPadding", {
                PaddingLeft = UDim.new(0, 8),
                PaddingRight = UDim.new(0, 11),
                PaddingBottom = UDim.new(0, tabBottomPadding),
            }),
            new("UIListLayout", {
                FillDirection = Enum.FillDirection.Horizontal,
                HorizontalAlignment = Enum.HorizontalAlignment.Center,
                VerticalAlignment = Enum.VerticalAlignment.Center,
                SortOrder = Enum.SortOrder.LayoutOrder,
                Padding = UDim.new(0, contentGap),
            }),
        })

        local icon = getIcon(iconName, 16, { LayoutOrder = 1, Parent = button })
        local label = new("TextLabel", {
            Name = "Title",
            Text = title,
            TextSize = 17,
            TextTruncate = Enum.TextTruncate.AtEnd,
            TextXAlignment = Enum.TextXAlignment.Center,
            TextYAlignment = Enum.TextYAlignment.Center,
            AutomaticSize = Enum.AutomaticSize.X,
            Size = UDim2.fromScale(0, 1),
            LayoutOrder = 2,
            Parent = button,
        })

        local hoverStroke = new("UIStroke", {
            ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
            Thickness = 1,
            Transparency = 1,
            Parent = button,
            themeTag = { Color = "color.accent" },
        })

        local item = { button = button, title = label, icon = icon, connections = {} }
        self.items[id] = item

        local function updatePosition()
            if self.selected == id then
                moveIndicator(false)
            end
        end

        addSignal(item, button:GetPropertyChangedSignal("AbsoluteSize"), updatePosition)
        addSignal(item, button:GetPropertyChangedSignal("AbsolutePosition"), updatePosition)
        interaction.bindHover(item, button, function(active)
            item.hovered = active
            tween.play(hoverStroke, { Transparency = active and 0.72 or 1 }, "hover")

            if self.theme then
                paint(item, self.theme, self.selected == id, "hover")
            end
        end)

        interaction.bindFlash(item, button)
        creator.setTheme(button, window:getTheme())
        addSignal(item, button.Activated, function()
            window:showTab(id)
        end)

        return button
    end

    function header:remove(id)
        local item = self.items[id]
        if item then
            creator.disconnect(item)
            item.button:Destroy()
            self.items[id] = nil
            moveIndicator(false)
        end
    end

    function header:update(theme, selected)
        local selectionChanged = self.selected ~= selected
        local changed = self.theme ~= nil and (selectionChanged or self.theme ~= theme)

        self.theme, self.selected = theme, selected
        for id, item in self.items do
            paint(item, theme, id == selected, changed and "theme")
        end

        if selectionChanged then
            moveIndicator(true)
        end
    end

    function header:disconnect()
        cancelIndicator()
        for _, item in self.items do
            creator.disconnect(item)
        end
    end

    return header
end
