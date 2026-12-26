local creator = require(script.Parent.Parent.modules.creator)
local field = require(script.Parent.Parent.components.field)
local textInput = require(script.Parent.Parent.components.textInput)
local metrics = require(script.Parent.Parent.modules.controlMetrics)

return function(parent, config)
    local width = config.width or metrics.width
    local frame = field(parent, {
        name = config.name,
        order = config.order,
        title = config.title,
        description = config.description,
        accessoryWidth = width,
        accessoryHeight = metrics.height,
    })

    local options = table.clone(config)
    options.size = UDim2.fromOffset(width, metrics.height)
    options.textSize = config.textSize or metrics.textSize
    local entry = textInput(frame.accessory, options)
    local control = { root = frame.root, instance = entry, value = entry.Text }

    function control:setValue(value, notify)
        value = tostring(value)
        local changed = value ~= self.value
        self.value = value
        entry.Text = value

        if changed and notify ~= false and config.onChange then
            config.onChange(value)
        end
    end

    creator.addSignal(config.owner, entry.FocusLost, function()
        control:setValue(entry.Text)
    end)

    return control
end
