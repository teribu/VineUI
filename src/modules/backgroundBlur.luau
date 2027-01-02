local creator = require("./creator")

return function(window, strength, transparencyToken, themeTag)
    local success, instance = pcall(function()
        return creator.new("UIBlur", {
            Strength = Enum.UIBlurStrength[strength],
            Color = Color3.fromRGB(255, 255, 255),
            Transparency = 0,
            Enabled = false,
            themeTag = themeTag,
        })
    end)

    local effect = { instance = success and instance or nil, visible = false, transparencyToken = transparencyToken }

    function effect:setVisible(visible)
        self.visible = visible
        if self.instance then
            self.instance.Enabled = visible and (not window or window.blurEnabled)
        end
    end

    function effect:update()
        if not self.instance or not self.instance.Parent then
            return
        end

        self:setVisible(self.visible)
        if window and self.transparencyToken then
            local surface = self.instance.Parent
            local transparency = window.blurEnabled and creator.get(window:getTheme(), self.transparencyToken) or 0
            local fade = creator.activeFades[surface]

            if fade then
                fade:setTransparency(surface, "BackgroundTransparency", transparency)
            else
                surface.BackgroundTransparency = transparency
            end
        end
    end

    if success and window then
        window.blurEffects[effect] = true
        instance.Destroying:Once(function()
            window.blurEffects[effect] = nil
        end)
    end

    return effect
end
