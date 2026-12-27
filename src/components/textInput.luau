local creator = require(script.Parent.Parent.modules.creator)
local interaction = require(script.Parent.Parent.modules.interaction)
local tween = require(script.Parent.Parent.modules.tween)

local new = creator.new

return function(parent, config)
    local ring = new("UIStroke", {
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        Transparency = 0.72,
        Thickness = 1,
        themeTag = { Color = "color.focusRing" },
    })

    local field = new("TextBox", {
        Name = config.name or "Input",
        Parent = parent,
        LayoutOrder = config.order or 0,
        Text = config.value or "",
        PlaceholderText = config.placeholder or "",
        FontFace = config.font,
        TextSize = config.textSize or 19,
        TextXAlignment = config.textXAlignment or Enum.TextXAlignment.Left,
        Size = config.size or UDim2.fromOffset(config.width or 245, 36),
        themeTag = {
            BackgroundColor3 = "color.layer",
            BackgroundTransparency = "input.transparency",
            TextColor3 = "color.text",
            PlaceholderColor3 = "color.muted",
        },
    }, {
        new("UICorner", { CornerRadius = UDim.new(0, 10) }),
        new("UIPadding", {
            PaddingLeft = UDim.new(0, 8),
            PaddingRight = UDim.new(0, 8),
            PaddingBottom = UDim.new(0, config.paddingBottom or 0),
        }),
        ring,
    })

    if config.owner then
        local hovered = false
        local focused = false
        local animation

        local function update()
            if animation then
                animation:Cancel()
            end

            animation = tween.play(ring, {
                Transparency = focused and 0 or (hovered and 0.25 or 0.72),
                Thickness = focused and 2 or 1,
            }, "hover")
        end

        interaction.bindHover(config.owner, field, function(active)
            hovered = active
            update()
        end)

        creator.addSignal(config.owner, field.Focused, function()
            focused = true
            update()
        end)

        creator.addSignal(config.owner, field.FocusLost, function()
            focused = false
            update()
        end)
    end

    return field
end
