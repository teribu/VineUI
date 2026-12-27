local field = require(script.Parent.Parent.components.field)

return function(parent, config)
    local paragraph = field(parent, {
        name = config.name or "Paragraph",
        order = config.order,
        title = config.title or config.name,
        titleWeight = Enum.FontWeight.Medium,
        description = config.text or config.description or "",
        plain = true,
    })

    function paragraph:setText(text)
        self.description.Text = text
    end

    return paragraph
end
