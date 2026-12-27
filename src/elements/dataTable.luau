local creator = require(script.Parent.Parent.modules.creator)
local card = require(script.Parent.card)
local text = require(script.Parent.Parent.components.text)

local new = creator.new

return function(window, parent, config)
    local columns = config.columns or {}
    local columnTotal = 0

    for _, column in columns do
        local weight = column.weight or 1
        assert(weight > 0, "Table column weights must be positive")
        columnTotal += weight
    end

    local root = card(parent, config)
    if config.title then
        text(root, { text = config.title, textSize = 18, weight = Enum.FontWeight.SemiBold, order = 1 })
    end

    local body = new("Frame", {
        Name = "Rows",
        LayoutOrder = 2,
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        Parent = root,
    }, { new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 3) }) })

    local function addRow(values, order, heading)
        local row = new("Frame", {
            Name = heading and "Header" or "Row",
            LayoutOrder = order,
            Size = UDim2.new(1, 0, 0, 32),
            BackgroundTransparency = heading and 1 or 0,
            Parent = body,
            themeTag = {
                BackgroundColor3 = "color.layer",
                BackgroundTransparency = not heading and "field.transparency" or nil,
            },
        }, { new("UICorner", { CornerRadius = UDim.new(0, 6) }) })
        local x = 0

        for index, column in columns do
            local fraction = (column.weight or 1) / columnTotal
            new("TextLabel", {
                Text = tostring((heading and column.title or values[index]) or ""),
                TextSize = heading and 12 or 14,
                TextTruncate = Enum.TextTruncate.AtEnd,
                TextXAlignment = column.align or Enum.TextXAlignment.Left,
                Position = UDim2.new(x, 7, 0, 0),
                Size = UDim2.new(fraction, -14, 1, 0),
                Parent = row,
                themeTag = { TextColor3 = heading and "color.muted" or "color.text" },
            })

            x += fraction
        end

        creator.setTheme(row, window:getTheme())
        return row
    end

    addRow({}, 0, true)
    local rows = {}
    local dataTable = { root = root }

    function dataTable:setRows(values)
        for _, row in rows do
            row:Destroy()
        end

        table.clear(rows)
        for index, cells in values do
            rows[index] = addRow(cells, index, false)
        end
    end

    dataTable:setRows(config.rows or {})
    return dataTable
end
