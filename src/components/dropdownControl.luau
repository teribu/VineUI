local creator = require(script.Parent.Parent.modules.creator)
local button = require(script.Parent.button)
local metrics = require(script.Parent.Parent.modules.controlMetrics)
local tween = require(script.Parent.Parent.modules.tween)

local new = creator.new

return function(owner, accessory, body, config)
    local dropdown = { options = config.options or {}, open = false }
    local rowHeight, rowGap = 30, 4
    local animation

    body.Visible = false
    local width = config.width or metrics.width
    dropdown.trigger = button(owner, accessory, {
        name = "Selection",
        text = "",
        order = 1,
        size = UDim2.fromOffset(width, metrics.height),
        textSize = config.textSize or metrics.textSize,
        style = "outline",
        activate = function()
            dropdown:setOpen(not dropdown.open)
        end,
    })

    local viewport = new("Frame", {
        Name = "OptionsViewport",
        Parent = body,
        Size = UDim2.fromOffset(width, 0),
        ClipsDescendants = true,
    })

    dropdown.list = new("Frame", {
        Name = "Options",
        LayoutOrder = 2,
        Parent = viewport,
        Size = UDim2.fromOffset(width, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        Visible = false,
    }, {
        new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, rowGap) }),
    })

    function dropdown:setOpen(open)
        local option = self.options[self.value]
        open = open == true and #self.options > 0
        self.trigger.Text = (option or "Select an option") .. (open and "  ▲" or "  ▼")

        if self.open == open then
            return
        end

        self.open = open
        if animation then
            animation:Cancel()
        end

        if open then
            body.Visible = true
            self.list.Visible = true
        end

        local height = open and (#self.options * (rowHeight + rowGap) - rowGap) or 0
        local motion = tween.play(viewport, { Size = UDim2.fromOffset(width, height) }, "resize")

        animation = motion
        if not open then
            motion.Completed:Once(function(state)
                if state == Enum.PlaybackState.Completed and animation == motion and not self.open then
                    body.Visible = false
                    self.list.Visible = false
                end
            end)
        end
    end

    function dropdown:setValue(index, notify)
        if not self.options[index] then
            return false
        end

        local changed = self.value ~= index
        self.value = index
        self:setOpen(false)

        if changed and notify ~= false and config.changed then
            config.changed(index, self.options[index])
        end

        return true
    end

    for index, option in dropdown.options do
        button(owner, dropdown.list, {
            text = option,
            flash = false,
            order = index,
            size = UDim2.new(1, 0, 0, rowHeight),
            textSize = config.textSize or metrics.textSize,
            activate = function()
                dropdown:setValue(index)
            end,
        })
    end

    if not dropdown:setValue(config.value or 1, false) then
        dropdown:setOpen(false)
    end

    return dropdown
end
