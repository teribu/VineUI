local creator = require("../modules/creator")
local getIcon = require("../modules/getIcon")
local interaction = require("../modules/interaction")
local tween = require("../modules/tween")

local new = creator.new
local addSignal = creator.addSignal
local inputTypes = Enum.UserInputType

local styles = {
    theme = { background = "color.accent", text = "color.text", idle = 1, hover = 0.92, themedHover = true },
    primary = { background = "color.accent", text = "color.onAccent", idle = 0, hover = 0.13 },
    outline = {
        background = "color.accent",
        themedHover = true,
        text = "color.text",
        idle = 1,
        hover = 0.8,
        stroke = true,
    },
    link = { background = "color.accent", themedHover = true, text = "color.text", idle = 1, hover = 0.8 },
}

return function(owner, parent, config)
    local style = styles[config.style or "link"]
    local button = new("TextButton", {
        Name = config.name or config.text,
        Parent = parent,
        Text = config.text or "",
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
        new("UICorner", { CornerRadius = config.cornerRadius or UDim.new(1, 0) }),
    })

    if config.icon or config.image then
        local properties = {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5),
            Parent = button,
            themeTag = { ImageColor3 = style.text },
        }

        local icon = getIcon(config.icon, 20, properties)
        if icon and button.Text ~= "" then
            button.TextTruncate = Enum.TextTruncate.AtEnd
            new("UIPadding", {
                PaddingLeft = UDim.new(0, 32),
                PaddingRight = UDim.new(0, 8),
                Parent = button,
            })
            icon.Position = UDim2.new(0, -14, 0.5, 0)
        elseif not icon and config.image then
            properties.Name = "Icon"
            properties.Image = config.image
            properties.Size = UDim2.fromOffset(20, 20)
            new("ImageLabel", properties)
        end
    end

    local stroke
    if style.stroke then
        stroke = new("UIStroke", {
            Parent = button,
            ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
            Thickness = 1,
            Transparency = 0.32,
            themeTag = { Color = "color.focusRing" },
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
        local hover = theme and theme["button.hoverTransparency"] or style.hover
        local press = theme and theme["button.pressTransparency"] or style.hover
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
