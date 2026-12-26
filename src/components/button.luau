local creator = require(script.Parent.Parent.modules.creator)
local interaction = require(script.Parent.Parent.modules.interaction)
local tween = require(script.Parent.Parent.modules.tween)

local new = creator.new
local addSignal = creator.addSignal
local inputTypes = Enum.UserInputType

local styles = {
    theme = { background = "accent", text = "text", idle = 1, hover = 0.92, themedHover = true },
    primary = { background = "accent", text = "onAccent", idle = 0, hover = 0.13 },
    outline = { background = "accent", themedHover = true, text = "text", idle = 1, hover = 0.8, stroke = true },
    link = { background = "accent", themedHover = true, text = "text", idle = 1, hover = 0.8 },
}

return function(owner, parent, config)
    local style = styles[config.style or "link"]
    local button = new("TextButton", {
        Name = config.name or config.text,
        Parent = parent,
        Text = config.text,
        Size = config.size,
        LayoutOrder = config.order or 0,
        BackgroundTransparency = style.idle,
        TextSize = config.textSize or 15,
        Selectable = true,
        themeTag = {
            BackgroundColor3 = style.background,
            TextColor3 = style.text,
        },
    }, {
        new("UICorner", { CornerRadius = UDim.new(1, 0) }),
    })

    local stroke
    if style.stroke then
        stroke = new("UIStroke", {
            Parent = button,
            ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
            Thickness = 1,
            Transparency = 0.32,
            themeTag = { Color = "focusRing" },
        })
    end

    if config.flash ~= false then
        interaction.bindFlash(owner, button)
    end

    if config.hover == false then
        addSignal(owner, button.Activated, config.activate)
        return button
    end

    local highlighted = false
    local pressedInput
    local buttonTween, strokeTween

    local function update()
        if buttonTween then
            buttonTween:Cancel()
            if strokeTween then
                strokeTween:Cancel()
            end
        end

        local preset = pressedInput and "press" or "hover"
        local theme = style.themedHover and owner.getTheme and owner:getTheme()
        local hover = theme and theme.buttonHoverTransparency or style.hover
        local press = theme and theme.buttonPressTransparency or style.hover
        local transparency = pressedInput and press or (highlighted and hover or style.idle)

        buttonTween = tween.play(button, { BackgroundTransparency = transparency }, preset)
        if stroke then
            strokeTween = tween.play(stroke, {
                Transparency = highlighted and 0.16 or 0.32,
            }, preset)
        end
    end

    interaction.bindHover(owner, button, function(active)
        highlighted = active
        update()
    end)

    addSignal(owner, button.InputBegan, function(input)
        if
            not pressedInput
            and (input.UserInputType == inputTypes.MouseButton1 or input.UserInputType == inputTypes.Touch)
        then
            pressedInput = input
            update()
        end
    end)

    addSignal(owner, button.InputEnded, function(input)
        if
            pressedInput
            and (
                input == pressedInput
                or (
                    pressedInput.UserInputType == inputTypes.MouseButton1
                    and input.UserInputType == inputTypes.MouseButton1
                )
            )
        then
            pressedInput = nil
            update()
        end
    end)

    addSignal(owner, button.MouseLeave, function()
        if pressedInput and pressedInput.UserInputType == inputTypes.MouseButton1 then
            pressedInput = nil
            update()
        end
    end)

    addSignal(owner, button.Activated, config.activate)

    return button
end
