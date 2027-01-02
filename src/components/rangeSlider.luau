local userInputService = game:GetService("UserInputService")

local creator = require("../modules/creator")
local interaction = require("../modules/interaction")
local tween = require("../modules/tween")
local button = require("./button")
local textInput = require("./textInput")

local new = creator.new
local addSignal = creator.addSignal
local inputTypes = Enum.UserInputType

return function(owner, body, accessory, config)
    local interactive = config.input ~= false
    local minimum = config.min or 0
    local maximum = config.max or 100
    local step = config.step or 1

    local slider = { min = minimum, max = maximum, step = step }

    assert(maximum > minimum and step > 0, "Invalid slider range")

    slider.track = new(interactive and "TextButton" or "Frame", {
        Name = "Track",
        Text = interactive and "" or nil,
        Selectable = interactive,
        Size = UDim2.new(1, 0, 0, 24),
        BackgroundTransparency = 1,
        Parent = body,
    }, {
        new("UIPadding", {
            PaddingLeft = UDim.new(0, 7),
            PaddingRight = UDim.new(0, 7),
        }),
        new("UIListLayout", { VerticalAlignment = Enum.VerticalAlignment.Center }),
    })

    local rail = new("Frame", {
        Name = "Rail",
        Size = UDim2.new(1, 0, 0, 5),
        Parent = slider.track,
        themeTag = { BackgroundColor3 = "slider.track", BackgroundTransparency = "slider.trackTransparency" },
    }, { new("UICorner", { CornerRadius = UDim.new(1, 0) }) })
    local fill = new("Frame", {
        Name = "Fill",
        BackgroundTransparency = 0,
        Parent = rail,
        themeTag = { BackgroundColor3 = "color.accent" },
    }, { new("UICorner", { CornerRadius = UDim.new(1, 0) }) })
    local thumb = new("Frame", {
        Name = "SliderThumb",
        Visible = interactive,
        Size = UDim2.fromOffset(13, 13),
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundTransparency = 0,
        ZIndex = 2,
        Parent = rail,
        themeTag = { BackgroundColor3 = "color.accent" },
    }, { new("UICorner", { CornerRadius = UDim.new(1, 0) }) })

    local readout = {
        name = "Readout",
        value = "",
        order = 2,
        size = UDim2.fromOffset(63, 28),
        textSize = 14,
        textXAlignment = Enum.TextXAlignment.Center,
        owner = owner,
    }

    if interactive then
        slider.readout = textInput(accessory, readout)
    else
        slider.readout = new("TextLabel", {
            Name = "Readout",
            Size = UDim2.fromOffset(72, 28),
            TextSize = 14,
            TextXAlignment = Enum.TextXAlignment.Right,
            Parent = accessory,
            themeTag = { TextColor3 = "color.muted" },
        })
    end

    local fillTween, thumbTween
    function slider:setValue(value, notify)
        value = tonumber(value)
        if not value or value ~= value then
            return false
        end

        local bounded = math.clamp(value, minimum, maximum)
        local snapped = minimum + math.round((bounded - minimum) / step) * step

        value = bounded == maximum and maximum or math.clamp(snapped, minimum, maximum)
        local first = self.value == nil
        local changed = self.value ~= value

        self.value = value
        local fraction = (value - minimum) / (maximum - minimum)
        self.readout.Text = interactive and string.format("%g", value) or string.format("%g%%", fraction * 100)
        local fillSize = UDim2.fromScale(fraction, 1)
        local thumbPosition = UDim2.fromScale(fraction, 0.5)

        if first then
            fill.Size = fillSize
            thumb.Position = thumbPosition
        elseif changed then
            if fillTween then
                fillTween:Cancel()
                if thumbTween then
                    thumbTween:Cancel()
                end
            end

            fillTween = tween.play(fill, { Size = fillSize }, "resize")
            if interactive then
                thumbTween = tween.play(thumb, { Position = thumbPosition }, "resize")
            end
        end

        if changed and notify ~= false and config.changed then
            config.changed(value)
        end

        return true
    end

    if not slider:setValue(config.value or minimum, false) then
        slider:setValue(minimum, false)
    end

    if not interactive then
        return slider
    end

    addSignal(owner, slider.readout.Focused, function()
        slider.readout.CursorPosition = #slider.readout.Text + 1
        slider.readout.SelectionStart = 1
    end)

    addSignal(owner, slider.readout.FocusLost, function()
        if not slider:setValue(slider.readout.Text) then
            slider.readout.Text = string.format("%g", slider.value)
        end
    end)

    local function stepButton(name, icon, order, direction)
        button(owner, accessory, {
            name = name,
            text = "",
            icon = icon,
            order = order,
            style = "outline",
            size = UDim2.fromOffset(28, 28),
            activate = function()
                slider:setValue(slider.value + direction * step)
            end,
        })
    end

    stepButton("Decrease", "minus", 1, -1)
    stepButton("Increase", "plus", 3, 1)

    local drag
    local hovered = false
    local railTween

    local function updateRail()
        if railTween then
            railTween:Cancel()
        end

        local idle = owner:getTheme()["slider.trackTransparency"]
        local reduction = drag and 0.16 or (hovered and 0.08 or 0)
        local transparency = math.clamp(idle - reduction, 0, 1)

        railTween = tween.play(rail, { BackgroundTransparency = transparency }, "hover")
    end

    local function stopDrag()
        if drag then
            drag = nil
            updateRail()
        end
    end

    interaction.bindHover(owner, slider.track, function(active)
        hovered = active
        updateRail()
    end)

    local function setFromPosition(x)
        local width = rail.AbsoluteSize.X
        if width > 0 then
            local fraction = (x - rail.AbsolutePosition.X) / width
            slider:setValue(minimum + math.clamp(fraction, 0, 1) * (maximum - minimum))
        end
    end

    addSignal(owner, slider.track.InputBegan, function(input)
        if not drag and (input.UserInputType == inputTypes.MouseButton1 or input.UserInputType == inputTypes.Touch) then
            drag = input
            updateRail()
            setFromPosition(input.Position.X)
        end
    end)

    addSignal(owner, userInputService.InputChanged, function(input)
        if
            drag
            and (
                input == drag
                or (drag.UserInputType == inputTypes.MouseButton1 and input.UserInputType == inputTypes.MouseMovement)
            )
        then
            setFromPosition(input.Position.X)
        end
    end)

    addSignal(owner, userInputService.InputEnded, function(input)
        if
            drag
            and (
                input == drag
                or (drag.UserInputType == inputTypes.MouseButton1 and input.UserInputType == inputTypes.MouseButton1)
            )
        then
            stopDrag()
        end
    end)

    addSignal(owner, userInputService.WindowFocusReleased, stopDrag)

    return slider
end
