local creator = require(script.Parent.Parent.modules.creator)
local interaction = require(script.Parent.Parent.modules.interaction)
local tween = require(script.Parent.Parent.modules.tween)

local new = creator.new

return function(parent, config)
    local padding = config.padding or 15
    local stroke = new("UIStroke", {
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        Thickness = 1,
        Transparency = 1,
        themeTag = { Color = "color.focusRing" },
    })

    local card = new("Frame", {
        Name = config.name or "Card",
        Parent = parent,
        LayoutOrder = config.order or 0,
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 0,
        themeTag = {
            BackgroundColor3 = config.tone or "color.layer",
            BackgroundTransparency = not config.plain and "card.transparency" or nil,
        },
    }, {
        new("UICorner", { CornerRadius = UDim.new(0, 12) }),
        stroke,
        new("UIShadow", {
            BlurRadius = UDim.new(0, 9),
            Offset = UDim2.fromOffset(0, 3),
            ZIndex = -1,
            Transparency = 0.8,
            themeTag = { Color = "color.shadow", Transparency = "card.shadowTransparency" },
        }),
        new("UIPadding", {
            PaddingTop = UDim.new(0, padding),
            PaddingBottom = UDim.new(0, padding),
            PaddingLeft = UDim.new(0, padding),
            PaddingRight = UDim.new(0, padding),
        }),
        new("UIListLayout", {
            SortOrder = Enum.SortOrder.LayoutOrder,
            Padding = UDim.new(0, 6),
        }),
    })

    if config.plain then
        stroke:Destroy()
        card:FindFirstChildOfClass("UIShadow"):Destroy()
        card.BackgroundTransparency = 1
    elseif config.owner then
        local animation
        interaction.bindHover(config.owner, card, function(active)
            if animation then
                animation:Cancel()
            end

            animation = tween.play(stroke, { Transparency = active and 0.58 or 1 }, "hover")
        end)
    end

    return card
end
