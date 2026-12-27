local creator = require(script.Parent.Parent.modules.creator)

return function(parent, config)
    return creator.new("TextLabel", {
        Name = config.name or "Label",
        LayoutOrder = config.order or 0,
        Parent = parent,
        Text = config.text,
        TextSize = config.textSize or 19,
        FontFace = config.weight and Font.new("rbxassetid://11702779409", config.weight) or nil,
        TextWrapped = true,
        TextYAlignment = Enum.TextYAlignment.Top,
        LineHeight = config.lineHeight or 1,
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        themeTag = { TextColor3 = config.color or "color.text" },
    })
end
