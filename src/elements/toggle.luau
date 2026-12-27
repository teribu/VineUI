local userInputService = game:GetService("UserInputService")

local creator = require(script.Parent.Parent.modules.creator)
local interaction = require(script.Parent.Parent.modules.interaction)
local tween = require(script.Parent.Parent.modules.tween)
local field = require(script.Parent.Parent.components.field)
local switch = require(script.Parent.Parent.components.switch)

return function(owner, parent, config)
    local frame = field(parent, {
        name = config.name,
        order = config.order,
        title = config.title or config.name or "Toggle",
        description = config.description,
        accessoryWidth = 48,
        clickable = true,
    })

    local control = switch(frame.accessory, config)
    control.root = frame.root
    control.button = frame.root
    local outline = creator.new("UIStroke", {
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        Transparency = 1,
        Thickness = 1,
        Parent = frame.root,
        themeTag = { Color = "color.accent" },
    })

    interaction.bindHover(owner, frame.root, function(active)
        tween.play(outline, { Transparency = active and 0.72 or 1 }, "hover")
    end)

    local pressedInput
    local function release()
        if pressedInput then
            pressedInput = nil
            control:setPressed(false)
        end
    end

    creator.addSignal(owner, frame.root.InputBegan, function(input)
        local kind = input.UserInputType
        if not pressedInput and (kind == Enum.UserInputType.MouseButton1 or kind == Enum.UserInputType.Touch) then
            pressedInput = input
            control:setPressed(true)
        end
    end)

    creator.addSignal(owner, userInputService.InputEnded, function(input)
        if
            pressedInput
            and (
                input == pressedInput
                or (
                    pressedInput.UserInputType == Enum.UserInputType.MouseButton1
                    and input.UserInputType == Enum.UserInputType.MouseButton1
                )
            )
        then
            release()
        end
    end)

    creator.addSignal(owner, userInputService.WindowFocusReleased, release)
    interaction.bindFlash(owner, frame.root)
    creator.addSignal(owner, frame.root.Activated, function()
        control:setValue(not control.value)
    end)

    return control
end
