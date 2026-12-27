local creator = require(script.Parent.creator)
local tween = require(script.Parent.tween)

local propertiesByClass = {
    TextLabel = { "TextTransparency", "TextStrokeTransparency" },
    TextButton = { "TextTransparency", "TextStrokeTransparency" },
    TextBox = { "TextTransparency", "TextStrokeTransparency" },
    ImageLabel = { "ImageTransparency" },
    ImageButton = { "ImageTransparency" },
    ScrollingFrame = { "ScrollBarImageTransparency" },
    UIStroke = { "Transparency" },
    UIShadow = { "Transparency" },
}

return function(owner, root, onChanged, excluded)
    local fade = { active = false, amount = creator.new("NumberValue", { Value = 1, Parent = root }) }
    local originals = {}
    local activeBlur

    local function apply(object, properties)
        local amount = fade.amount.Value
        for property, original in properties do
            object[property] = original + (1 - original) * amount
        end
    end

    local function captureProperties(object)
        local properties = {}
        if object:IsA("GuiObject") then
            properties.BackgroundTransparency = object.BackgroundTransparency
        end

        for _, property in propertiesByClass[object.ClassName] or {} do
            properties[property] = object[property]
        end

        return properties
    end

    function fade:capture()
        self.active = true
        local current = {}

        local function visit(object)
            if object == excluded then
                return
            end

            local properties = originals[object] or captureProperties(object)
            if next(properties) then
                current[object] = properties
                creator.activeFades[object] = fade
                apply(object, properties)
            end

            for _, child in object:GetChildren() do
                visit(child)
            end
        end

        visit(root)
        for object in originals do
            if not current[object] and creator.activeFades[object] == fade then
                creator.activeFades[object] = nil
            end
        end

        originals = current
    end

    function fade:setTransparency(object, property, value)
        if self.active then
            local properties = originals[object] or captureProperties(object)
            originals[object] = properties
            creator.activeFades[object] = fade
            properties[property] = value
            apply(object, properties)
        else
            object[property] = value
        end
    end

    function fade:reset()
        self.active = false
        for object, properties in originals do
            if creator.activeFades[object] == fade then
                creator.activeFades[object] = nil
            end

            if object.Parent then
                for property, value in properties do
                    object[property] = value
                end
            end
        end

        table.clear(originals)
    end

    function fade:cancel()
        local motion = self.animation
        self.animation = nil
        activeBlur = nil

        if motion then
            motion:Cancel()
        end
    end

    function fade:play(visible, blur, onComplete)
        self:cancel()
        activeBlur = blur

        if blur.instance then
            blur.instance.Transparency = self.amount.Value
            if visible then
                blur:setVisible(true)
            end
        end

        local motion = tween.play(self.amount, { Value = visible and 0 or 1 }, visible and "show" or "hide")
        self.animation = motion
        motion.Completed:Once(function(state)
            if state ~= Enum.PlaybackState.Completed or self.animation ~= motion then
                return
            end

            self.animation = nil
            activeBlur = nil

            if blur.instance then
                blur.instance.Transparency = self.amount.Value
                blur:setVisible(visible)
            end

            onComplete()
        end)

        return motion
    end

    creator.addSignal(owner, fade.amount:GetPropertyChangedSignal("Value"), function()
        if activeBlur and activeBlur.instance then
            activeBlur.instance.Transparency = fade.amount.Value
        end

        for object, properties in originals do
            if object.Parent then
                apply(object, properties)
            end
        end

        if onChanged then
            onChanged(fade.amount.Value)
        end
    end)

    return fade
end
