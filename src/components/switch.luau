local creator = require(script.Parent.Parent.modules.creator)
local tween = require(script.Parent.Parent.modules.tween)

local new = creator.new

return function(parent, config)
    local switch = {}
    local width = 48
    local height = 26
    local radius = new("UICorner", { CornerRadius = UDim.new(1, 0) })

    switch.root = new("Frame", {
        Name = config.name or "Toggle",
        Parent = parent,
        Size = UDim2.fromOffset(width, height),
        BackgroundTransparency = 0,
        themeTag = { BackgroundColor3 = "switch.off" },
    }, { radius })
    local fill = new("Frame", {
        Name = "OnTrack",
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        Parent = switch.root,
        themeTag = { BackgroundColor3 = "color.accent" },
    }, { new("UICorner", { CornerRadius = UDim.new(1, 0) }) })
    local thumb = new("Frame", {
        Name = "SwitchThumb",
        Size = UDim2.fromOffset(20, 20),
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundTransparency = 0,
        ZIndex = 2,
        Parent = switch.root,
        themeTag = { BackgroundColor3 = "switch.thumb" },
    }, { new("UICorner", { CornerRadius = UDim.new(1, 0) }) })

    local fillTween, thumbTween, hoverTween
    local pressed = false

    local function thumbSize()
        return UDim2.fromOffset(pressed and 24 or 20, 20)
    end

    function switch:setPressed(active)
        pressed = active
        if thumbTween and thumbTween.PlaybackState == Enum.PlaybackState.Playing then
            return
        end

        if hoverTween then
            hoverTween:Cancel()
        end

        hoverTween = tween.play(thumb, { Size = thumbSize() }, "hover")
    end

    function switch:setValue(value, notify)
        value = value == true
        if self.value == value then
            return
        end

        local first = self.value == nil
        self.value = value
        local position = UDim2.new(0, value and width - 13 or 13, 0.5, 0)
        local transparency = value and 0 or 1

        if first then
            thumb.Position = position
            fill.BackgroundTransparency = transparency
        else
            if fillTween then
                fillTween:Cancel()
                thumbTween:Cancel()
            end

            fillTween = tween.play(fill, { BackgroundTransparency = transparency }, "toggleColor")
            if hoverTween then
                hoverTween:Cancel()
            end

            local stretch = tween.play(thumb, {
                Position = thumb.Position:Lerp(position, 0.45),
                Size = UDim2.fromOffset(26, 20),
            }, "toggleStretch")
            thumbTween = stretch
            stretch.Completed:Once(function(state)
                if state ~= Enum.PlaybackState.Completed or thumbTween ~= stretch or not thumb.Parent then
                    return
                end

                local size = thumbSize()
                local settle = tween.play(thumb, { Position = position, Size = size }, "toggleSettle")

                thumbTween = settle
                settle.Completed:Once(function(result)
                    if
                        result == Enum.PlaybackState.Completed
                        and thumbTween == settle
                        and thumb.Parent
                        and size ~= thumbSize()
                    then
                        self:setPressed(pressed)
                    end
                end)
            end)
        end

        if notify ~= false and config.changed then
            config.changed(value)
        end
    end

    switch:setValue(config.value, false)
    return switch
end
