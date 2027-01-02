local creator = require("../modules/creator")
local getIcon = require("../modules/getIcon")
local button = require("./button")
local metrics = require("../modules/controlMetrics")
local tween = require("../modules/tween")

local new = creator.new

return function(owner, accessory, body, config)
    local dropdown = { options = config.options or {}, open = false, multi = config.multi == true }
    local indicators = {}
    local rowHeight, rowGap = 30, 4
    local dotSize, dotGap = 5, 6
    local animation

    body.Visible = false
    local width = config.width or metrics.width
    dropdown.trigger = button(owner, accessory, {
        name = "Selection",
        text = "",
        order = 1,
        size = UDim2.fromOffset(width, metrics.height),
        textSize = config.textSize or metrics.textSize,
        style = "outline",
        activate = function()
            dropdown:setOpen(not dropdown.open)
        end,
    })

    local iconSize, gap = 12, 6
    local leftPadding = 0.05
    new("UIPadding", {
        PaddingLeft = UDim.new(leftPadding, 0),
        Parent = dropdown.trigger,
    })
    new("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal,
        HorizontalAlignment = Enum.HorizontalAlignment.Center,
        VerticalAlignment = Enum.VerticalAlignment.Center,
        SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, gap),
        Parent = dropdown.trigger,
    })
    getIcon("chevron-down", iconSize, {
        LayoutOrder = 2,
        Parent = dropdown.trigger,
        themeTag = { ImageColor3 = "color.text" },
    })
    local selectionLabel = new("TextLabel", {
        Name = "SelectionLabel",
        LayoutOrder = 1,
        AutomaticSize = Enum.AutomaticSize.X,
        Size = UDim2.fromOffset(0, metrics.height),
        TextSize = dropdown.trigger.TextSize,
        TextXAlignment = Enum.TextXAlignment.Center,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Parent = dropdown.trigger,
        themeTag = { TextColor3 = "color.text" },
    }, {
        new("UISizeConstraint", {
            MaxSize = Vector2.new(math.max(1, width * (1 - leftPadding) - iconSize - gap), metrics.height),
        }),
    })

    local viewport = new("Frame", {
        Name = "OptionsViewport",
        Parent = body,
        Size = UDim2.fromOffset(width, 0),
        ClipsDescendants = true,
    })

    dropdown.list = new("Frame", {
        Name = "Options",
        LayoutOrder = 2,
        Parent = viewport,
        Size = UDim2.fromOffset(width, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        Visible = false,
    }, {
        new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, rowGap) }),
    })

    local function updateSelection(animate)
        local label = dropdown.options[dropdown.value]
        if dropdown.multi then
            local labels = {}
            for index, indicator in indicators do
                local selected = table.find(dropdown.value, index) ~= nil
                if selected ~= indicator.selected then
                    indicator.selected = selected
                    if indicator.motion then
                        indicator.motion:Cancel()
                    end

                    local size = selected and UDim2.fromOffset(dotSize, dotSize) or UDim2.fromOffset(0, 0)
                    if animate then
                        indicator.dot.Visible = true
                        local motion = tween.play(indicator.dot, { Size = size }, "hover")
                        indicator.motion = motion

                        if not selected then
                            motion.Completed:Once(function(state)
                                if state == Enum.PlaybackState.Completed and indicator.motion == motion then
                                    indicator.dot.Visible = false
                                end
                            end)
                        end
                    else
                        indicator.dot.Visible = selected
                        indicator.dot.Size = size
                    end
                end

                if selected then
                    table.insert(labels, dropdown.options[index])
                end
            end

            label = #labels > 0 and table.concat(labels, ", ") or nil
        end

        selectionLabel.Text = label or "Select an option"
    end

    function dropdown:setOpen(open)
        open = open == true and #self.options > 0
        if self.open == open then
            updateSelection()
            return
        end

        self.open = open
        updateSelection()

        if animation then
            animation:Cancel()
        end

        if open then
            body.Visible = true
            self.list.Visible = true
        end

        local height = open and (#self.options * (rowHeight + rowGap) - rowGap) or 0
        local motion = tween.play(viewport, { Size = UDim2.fromOffset(width, height) }, "resize")

        animation = motion
        if not open then
            motion.Completed:Once(function(state)
                if state == Enum.PlaybackState.Completed and animation == motion and not self.open then
                    body.Visible = false
                    self.list.Visible = false
                end
            end)
        end
    end

    local function setMultiple(values, notify)
        if type(values) ~= "table" then
            return false
        end

        local selected = {}
        for _, value in ipairs(values) do
            local index = type(value) == "string" and table.find(dropdown.options, value) or value
            if dropdown.options[index] then
                selected[index] = true
            end
        end

        local indices, labels = {}, {}
        for index, label in ipairs(dropdown.options) do
            if selected[index] then
                table.insert(indices, index)
                table.insert(labels, label)
            end
        end

        if next(values) and #indices == 0 then
            return false
        end

        local changed = not dropdown.value or #indices ~= #dropdown.value
        if not changed then
            for i, index in indices do
                if dropdown.value[i] ~= index then
                    changed = true
                    break
                end
            end
        end

        if changed then
            dropdown.value = table.freeze(indices)
            updateSelection(notify ~= false)

            if notify ~= false and config.changed then
                config.changed(table.clone(indices), labels)
            end
        end

        return true
    end

    function dropdown:setValue(index, notify)
        if self.multi then
            return setMultiple(index, notify)
        end

        if not self.options[index] then
            return false
        end

        local changed = self.value ~= index
        self.value = index
        self:setOpen(false)

        if changed and notify ~= false and config.changed then
            config.changed(index, self.options[index])
        end

        return true
    end

    local function selectOption(index)
        if not dropdown.multi then
            dropdown:setValue(index)
            return
        end

        local values = table.clone(dropdown.value)
        local existing = table.find(values, index)

        if existing then
            table.remove(values, existing)
        else
            table.insert(values, index)
        end

        dropdown:setValue(values)
    end

    for index, option in dropdown.options do
        local row = button(owner, dropdown.list, {
            name = option,
            text = dropdown.multi and "" or option,
            flash = false,
            order = index,
            size = UDim2.new(1, 0, 0, rowHeight),
            textSize = config.textSize or metrics.textSize,
            activate = function()
                selectOption(index)
            end,
        })

        if dropdown.multi then
            new("UIListLayout", {
                FillDirection = Enum.FillDirection.Horizontal,
                HorizontalAlignment = Enum.HorizontalAlignment.Center,
                VerticalAlignment = Enum.VerticalAlignment.Center,
                SortOrder = Enum.SortOrder.LayoutOrder,
                Padding = UDim.new(0, dotGap),
                Parent = row,
            })

            new("TextLabel", {
                Name = "OptionLabel",
                LayoutOrder = 2,
                Text = option,
                TextSize = row.TextSize,
                TextTruncate = Enum.TextTruncate.AtEnd,
                AutomaticSize = Enum.AutomaticSize.X,
                Size = UDim2.fromOffset(0, rowHeight),
                Parent = row,
                themeTag = { TextColor3 = "color.text" },
            }, {
                new(
                    "UISizeConstraint",
                    { MaxSize = Vector2.new(math.max(1, width - dotSize - dotGap - 16), rowHeight) }
                ),
            })

            indicators[index] = {
                selected = false,
                dot = new("Frame", {
                    Name = "SelectionDot",
                    LayoutOrder = 1,
                    Visible = false,
                    Size = UDim2.fromOffset(0, 0),
                    BackgroundTransparency = 0,
                    Parent = row,
                    themeTag = { BackgroundColor3 = "color.accent" },
                }, { new("UICorner", { CornerRadius = UDim.new(1, 0) }) }),
            }
        end
    end

    if dropdown.multi then
        if not dropdown:setValue(config.value or {}, false) then
            dropdown:setValue({}, false)
        end
    elseif not dropdown:setValue(config.value or 1, false) then
        dropdown:setOpen(false)
    end

    return dropdown
end
