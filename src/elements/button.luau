local field = require(script.Parent.Parent.components.field)
local button = require(script.Parent.Parent.components.button)
local metrics = require(script.Parent.Parent.modules.controlMetrics)

return function(owner, parent, config)
    local size = config.size
    local width = config.width or (size and size.X.Offset > 0 and size.X.Offset) or metrics.width
    local height = (size and size.Y.Offset > 0 and size.Y.Offset) or metrics.height

    if config.standalone then
        config.size = UDim2.fromOffset(width, height)
        local control = button(owner, parent, config)
        return { root = control, button = control }
    end

    local frame = field(parent, {
        name = config.name,
        order = config.order,
        title = config.title,
        description = config.description,
        accessoryWidth = width,
        accessoryHeight = height,
    })

    local options = table.clone(config)
    options.size = UDim2.fromOffset(width, height)
    options.textSize = config.textSize or metrics.textSize

    local control = button(owner, frame.accessory, options)
    return { root = frame.root, button = control }
end
