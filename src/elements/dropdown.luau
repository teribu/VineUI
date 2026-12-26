local field = require(script.Parent.Parent.components.field)
local dropdownControl = require(script.Parent.Parent.components.dropdownControl)
local metrics = require(script.Parent.Parent.modules.controlMetrics)

return function(owner, parent, config)
    local frame = field(parent, {
        name = config.name,
        order = config.order,
        title = config.title,
        description = config.description,
        accessoryWidth = config.width or metrics.width,
        accessoryHeight = metrics.height,
        body = true,
        bodyAlignment = Enum.HorizontalAlignment.Right,
    })

    local dropdown = dropdownControl(owner, frame.accessory, frame.body, config)
    dropdown.root = frame.root
    return dropdown
end
