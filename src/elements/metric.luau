local card = require(script.Parent.card)
local text = require(script.Parent.Parent.components.text)

return function(parent, config)
    local root = card(parent, config)
    text(root, { text = config.title or "", textSize = 14, color = "color.muted", order = 1 })
    local number = text(root, {
        text = "",
        textSize = config.textSize or 29,
        order = 2,
        weight = Enum.FontWeight.SemiBold,
    })

    local detail = text(root, { text = "", textSize = 13, color = "color.muted", order = 3 })
    local metric = { root = root }

    function metric:setText(value, caption)
        number.Text = tostring(value or "")
        detail.Text = caption or ""
        detail.Visible = detail.Text ~= ""
    end

    metric:setText(config.text, config.detail)
    return metric
end
