local creator = require(script.Parent.creator)
local tween = require(script.Parent.tween)

local idleTime = 1

return function(frame)
    local transparency = creator.new("NumberValue", { Value = frame.ScrollBarImageTransparency, Parent = frame })
    local motion, timer, hideAt

    transparency:GetPropertyChangedSignal("Value"):Connect(function()
        local fade = creator.activeFades[frame]
        if fade then
            fade:setTransparency(frame, "ScrollBarImageTransparency", transparency.Value)
        else
            frame.ScrollBarImageTransparency = transparency.Value
        end
    end)

    local function animate(target, preset)
        if motion then
            motion:Cancel()
        end

        motion = tween.play(transparency, { Value = target }, preset)
    end

    local function hide()
        local remaining = hideAt - os.clock()
        if remaining > 0 then
            timer = task.delay(remaining, hide)
            return
        end

        timer = nil
        animate(1, "hide")
    end

    local function reveal()
        hideAt = os.clock() + idleTime
        if not timer then
            animate(0.5, "hover")
            timer = task.delay(idleTime, hide)
        end
    end

    frame.MouseEnter:Connect(reveal)
    frame.MouseMoved:Connect(reveal)
    frame.MouseWheelForward:Connect(reveal)
    frame.MouseWheelBackward:Connect(reveal)
    frame.Destroying:Connect(function()
        if timer then
            task.cancel(timer)
        end

        if motion then
            motion:Cancel()
        end
    end)
end
