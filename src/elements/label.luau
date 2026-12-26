local field = require(script.Parent.Parent.components.field)

return function(parent, config)
    local frame = field(parent, {
        name = config.name,
        order = config.order,
        title = config.text or config.title or "",
        description = config.description,
        titleSize = config.textSize or 19,
        titleWeight = config.weight,
        color = config.color,
        lineHeight = config.lineHeight,
        plain = true,
    })

    return { root = frame.root, label = frame.title }
end
