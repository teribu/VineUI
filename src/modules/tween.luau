local tweenService = game:GetService("TweenService")
local presets = require(script.Parent.presets)

local tween = {}

function tween.play(target, properties, preset)
    local animation = tweenService:Create(target, presets[preset], properties)
    animation:Play()
    return animation
end

return tween
