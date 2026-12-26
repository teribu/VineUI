local creator = require(script.Parent.Parent.modules.creator)

local new = creator.new

return function(window, parent, config)
    local weights = config.weights or { 1, 1 }
    local gap = config.gap or 10
    local total = 0

    for _, weight in weights do
        assert(type(weight) == "number" and weight > 0, "Column weights must be positive numbers")
        total += weight
    end

    assert(total > 0, "At least one column is required")
    local layout = new("UIListLayout", {
        SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, gap),
    })

    local root = new("Frame", {
        Name = config.name or "Columns",
        LayoutOrder = config.order,
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        Parent = parent,
    }, { layout })

    local columns = {}
    for index in weights do
        columns[index] = new("Frame", {
            Name = "Column" .. index,
            LayoutOrder = index,
            Size = UDim2.fromScale(1, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            Parent = root,
        }, {
            new("UIListLayout", {
                SortOrder = Enum.SortOrder.LayoutOrder,
                Padding = UDim.new(0, gap),
            }),
        })
    end

    local stacked
    local function update()
        local width = root.AbsoluteSize.X / math.max(window.scale.Scale, 0.01)
        local minWidth = config.minWidth or 156
        local useStack = false

        for _, weight in weights do
            if (width - gap * (#weights - 1)) * weight / total < minWidth then
                useStack = true
                break
            end
        end

        if stacked == useStack then
            return
        end

        stacked = useStack
        layout.FillDirection = stacked and Enum.FillDirection.Vertical or Enum.FillDirection.Horizontal

        for index, frame in columns do
            local fraction = weights[index] / total
            frame.Size = stacked and UDim2.fromScale(1, 0)
                or UDim2.new(fraction, -math.round(gap * (#weights - 1) * fraction), 0, 0)
        end
    end

    creator.addSignal(config.owner, root:GetPropertyChangedSignal("AbsoluteSize"), update)
    creator.addSignal(config.owner, window.scale:GetPropertyChangedSignal("Scale"), update)
    update()
    return columns
end
