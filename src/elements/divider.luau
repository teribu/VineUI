local creator = require(script.Parent.Parent.modules.creator)

return function(parent, config)
    return creator.new("Frame", {
        Name = config.name or "Divider",
        LayoutOrder = config.order,
        Size = UDim2.new(1, 0, 0, 1),
        Parent = parent,
        themeTag = { BackgroundColor3 = "color.stroke" },
    })
end
