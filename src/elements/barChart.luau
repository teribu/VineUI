local creator = require(script.Parent.Parent.modules.creator)
local card = require(script.Parent.card)
local text = require(script.Parent.Parent.components.text)

local new = creator.new

return function(window, parent, config)
    local root = card(parent, config)

    if config.title then
        text(root, { text = config.title, textSize = 18, weight = Enum.FontWeight.SemiBold, order = 1 })
    end

    if config.description then
        text(root, { text = config.description, textSize = 13, color = "color.muted", order = 2 })
    end

    local plotHeight = config.height or 136
    local chartPadding = 22
    local plot = new("Frame", {
        Name = "Plot",
        Size = UDim2.new(1, 0, 0, plotHeight),
        LayoutOrder = 3,
        Parent = root,
    })

    local baseline = new("Frame", {
        Name = "Grid",
        Size = UDim2.new(1, 0, 1, -chartPadding),
        Parent = plot,
    })

    for index = 0, 3 do
        new("Frame", {
            Size = UDim2.new(1, 0, 0, 1),
            Position = UDim2.fromScale(0, index / 3),
            BackgroundTransparency = 0.3,
            Parent = baseline,
            themeTag = { BackgroundColor3 = "color.stroke" },
        })
    end

    local chart = { root = root }
    local marks = {}

    function chart:setPoints(points)
        for _, mark in marks do
            mark:Destroy()
        end

        table.clear(marks)

        local maximum = config.max or 0
        if config.max == nil then
            for _, point in points do
                maximum = math.max(maximum, point.value)
            end
        end

        maximum = math.max(1, maximum)
        local count = #points

        for index, point in points do
            local mark = new("Frame", {
                Name = "Bar" .. index,
                Position = UDim2.fromScale((index - 1) / count, 0),
                Size = UDim2.fromScale(1 / count, 1),
                Parent = plot,
            })

            local height = (plotHeight - chartPadding) * math.clamp(point.value / maximum, 0, 1)

            new("Frame", {
                Name = "Value",
                AnchorPoint = Vector2.new(0.5, 1),
                Position = UDim2.new(0.5, 0, 1, -chartPadding),
                Size = UDim2.new(0.62, 0, 0, math.round(height)),
                Visible = point.value > 0,
                BackgroundTransparency = point.highlight and 0.08 or 0.58,
                Parent = mark,
                themeTag = { BackgroundColor3 = "color.accent" },
            }, {
                new("UICorner", { CornerRadius = UDim.new(0, 4) }),
                new("UISizeConstraint", { MaxSize = Vector2.new(48, 1000) }),
            })

            new("TextLabel", {
                Name = "Tick",
                Text = tostring(point.label or ""),
                TextSize = 11,
                TextXAlignment = Enum.TextXAlignment.Center,
                TextTruncate = Enum.TextTruncate.AtEnd,
                Position = UDim2.new(0, 0, 1, -17),
                Size = UDim2.new(1, 0, 0, 17),
                Parent = mark,
                themeTag = { TextColor3 = "color.muted" },
            })

            table.insert(marks, mark)
            creator.setTheme(mark, window:getTheme())
        end
    end

    chart:setPoints(config.points or {})
    return chart
end
