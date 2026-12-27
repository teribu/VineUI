local field = require(script.Parent.Parent.components.field)
local rangeSlider = require(script.Parent.Parent.components.rangeSlider)

return function(owner, parent, config)
    local frame = field(parent, {
        name = config.name,
        order = config.order,
        title = config.title or config.name or "Slider",
        description = config.description,
        accessoryWidth = config.input == false and 72 or 131,
        body = true,
    })

    local slider = rangeSlider(owner, frame.body, frame.accessory, config)
    slider.root = frame.root
    return slider
end
