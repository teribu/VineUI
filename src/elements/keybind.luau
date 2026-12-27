local field = require(script.Parent.Parent.components.field)
local button = require(script.Parent.Parent.components.button)
local metrics = require(script.Parent.Parent.modules.controlMetrics)

local keys = {}
for _, key in Enum.KeyCode:GetEnumItems() do
    keys[key.Name] = key
end

return function(window, owner, parent, config)
    local width = config.width or metrics.width
    local frame = field(parent, {
        name = config.name,
        order = config.order,
        title = config.title or config.name or "Keybind",
        description = config.description,
        accessoryWidth = width,
        accessoryHeight = metrics.height,
    })

    local control = { root = frame.root, onPress = config.onPress }
    local function refresh()
        control.button.Text = control.value == Enum.KeyCode.None and "Unbound" or control.value.Name
    end

    function control:cancelCapture()
        if window.keyCapture == self then
            window.keyCapture = nil
            refresh()
        end
    end

    function control:setValue(value, notify)
        if type(value) == "string" then
            value = keys[value]
        end

        if typeof(value) ~= "EnumItem" or value.EnumType ~= Enum.KeyCode then
            return false
        end

        self:cancelCapture()
        local changed = self.value ~= value
        self.value = value
        refresh()

        if changed and notify ~= false and config.onChange then
            config.onChange(value)
        end

        return true
    end

    control.button = button(owner, frame.accessory, {
        name = "Keybind",
        text = "",
        size = UDim2.fromOffset(width, metrics.height),
        style = "outline",
        activate = function()
            if window.keyCapture then
                local previous = window.keyCapture
                previous:cancelCapture()

                if previous == control then
                    return
                end
            end

            window.keyCapture = control
            control.button.Text = "Press a key..."
        end,
    })

    if not control:setValue(config.value or Enum.KeyCode.None, false) then
        control:setValue(Enum.KeyCode.None, false)
    end

    table.insert(owner.tab.keybinds, control)
    return control
end
