local creator = require("../modules/creator")
local text = require("./text")

local new = creator.new

return function(parent, config)
    local field = {}
    local padding = config.plain and 0 or 12

    field.root = new(config.clickable and "TextButton" or "Frame", {
        Name = config.name and (config.name .. "Field") or "Field",
        Parent = parent,
        Text = config.clickable and "" or nil,
        LayoutOrder = config.order or 0,
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = config.plain and 1 or 0,
        themeTag = {
            BackgroundColor3 = "color.layer",
            BackgroundTransparency = not config.plain and "field.transparency" or nil,
        },
    }, {
        new("UICorner", { CornerRadius = UDim.new(0, 10) }),
        new("UIPadding", {
            PaddingLeft = UDim.new(0, padding),
            PaddingRight = UDim.new(0, padding),
            PaddingTop = UDim.new(0, config.plain and 2 or 11),
            PaddingBottom = UDim.new(0, config.plain and 5 or 11),
        }),
        new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 5) }),
    })

    local width = config.accessoryWidth or 0
    local height = config.accessoryHeight or 32

    if config.title or config.description or width > 0 then
        local row = new("Frame", {
            Name = "Heading",
            LayoutOrder = 1,
            Size = UDim2.new(1, 0, 0, width > 0 and height or 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            Parent = field.root,
        }, {
            new("UIListLayout", {
                FillDirection = Enum.FillDirection.Horizontal,
                VerticalAlignment = Enum.VerticalAlignment.Center,
                HorizontalAlignment = Enum.HorizontalAlignment.Right,
                SortOrder = Enum.SortOrder.LayoutOrder,
                Padding = UDim.new(0, width > 0 and 10 or 0),
            }),
        })

        local copy
        if config.title or config.description then
            copy = new("Frame", {
                Name = "Copy",
                LayoutOrder = 1,
                Size = UDim2.new(1, width > 0 and -width - 10 or 0, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                Parent = row,
            }, {
                new("UIListLayout", {
                    SortOrder = Enum.SortOrder.LayoutOrder,
                    Padding = UDim.new(0, 1),
                }),
            })

            if config.title then
                field.title = text(copy, {
                    name = "Title",
                    text = config.title,
                    textSize = config.titleSize or 16,
                    weight = config.titleWeight,
                    color = config.color,
                    lineHeight = config.lineHeight,
                    order = 1,
                })
            end

            if config.description then
                field.description = text(copy, {
                    name = "Description",
                    text = config.description,
                    textSize = 16,
                    order = 2,
                })

                field.description:SetAttribute("VineUITheme_TextTransparency", "text.descriptionTransparency")
            end
        end

        if width > 0 then
            field.accessory = new("Frame", {
                Name = "Accessory",
                LayoutOrder = 2,
                Size = UDim2.fromOffset(width, height),
                Parent = row,
            }, {
                new("UIListLayout", {
                    FillDirection = Enum.FillDirection.Horizontal,
                    HorizontalAlignment = Enum.HorizontalAlignment.Right,
                    VerticalAlignment = Enum.VerticalAlignment.Center,
                    Padding = UDim.new(0, config.accessoryGap or 6),
                    SortOrder = Enum.SortOrder.LayoutOrder,
                }),
            })
        end

        if copy and field.accessory then
            local layout = row:FindFirstChildOfClass("UIListLayout")
            local function update()
                local accessoryWidth = field.accessory.AbsoluteSize.X
                local rowWidth = row.AbsoluteSize.X

                if accessoryWidth <= 0 or rowWidth <= 0 then
                    return
                end

                local stack = rowWidth < accessoryWidth * (1 + 110 / width)
                layout.FillDirection = stack and Enum.FillDirection.Vertical or Enum.FillDirection.Horizontal
                copy.Size = UDim2.new(1, stack and 0 or -width - 10, 0, 0)
            end

            row:GetPropertyChangedSignal("AbsoluteSize"):Connect(update)
            field.accessory:GetPropertyChangedSignal("AbsoluteSize"):Connect(update)
            update()
        end
    end

    if config.body then
        field.body = new("Frame", {
            Name = "ControlBody",
            LayoutOrder = 2,
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            Parent = field.root,
        }, {
            new("UIListLayout", {
                SortOrder = Enum.SortOrder.LayoutOrder,
                HorizontalAlignment = config.bodyAlignment or Enum.HorizontalAlignment.Left,
            }),
        })
    end

    return field
end
