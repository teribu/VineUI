local userInputService = game:GetService("UserInputService")

local creator = require(script.Parent.Parent.modules.creator)
local field = require(script.Parent.Parent.components.field)
local button = require(script.Parent.Parent.components.button)
local textInput = require(script.Parent.Parent.components.textInput)
local tween = require(script.Parent.Parent.modules.tween)
local metrics = require(script.Parent.Parent.modules.controlMetrics)

local new = creator.new
local addSignal = creator.addSignal
local white = Color3.new(1, 1, 1)
local buttonSize = metrics.height
local accessoryGap = 8
local paletteHeight = 110
local stripHeight = 16
local gap = 5
local rainbow = {}

for index = 0, 6 do
    local hue = index / 6
    table.insert(rainbow, ColorSequenceKeypoint.new(hue, Color3.fromHSV(hue, 1, 1)))
end

return function(owner, parent, config)
    local width = math.max(config.width or metrics.width, buttonSize + accessoryGap + 72)
    local frame = field(parent, {
        name = config.name,
        order = config.order,
        title = config.title or config.name or "Color picker",
        description = config.description,
        accessoryWidth = width,
        accessoryHeight = buttonSize,
        accessoryGap = accessoryGap,
        body = true,
        bodyAlignment = Enum.HorizontalAlignment.Right,
    })

    local picker = { root = frame.root, open = false }
    local drag, area
    local hue, saturation, brightness = 0, 0, 1

    frame.body.Visible = false
    local viewport = new("Frame", {
        Name = "ColorViewport",
        Size = UDim2.fromOffset(width, 0),
        ClipsDescendants = true,
        Parent = frame.body,
    }, {
        new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, gap) }),
    })

    local animation
    function picker:setOpen(open)
        if self.open == open then
            return
        end

        self.open = open
        drag = nil

        if animation then
            animation:Cancel()
        end

        frame.body.Visible = true
        viewport.Interactable = open
        local height = open and paletteHeight + gap + stripHeight or 0
        local motion = tween.play(viewport, { Size = UDim2.fromOffset(width, height) }, "resize")

        animation = motion
        if not open then
            motion.Completed:Once(function(state)
                if state == Enum.PlaybackState.Completed and animation == motion and not self.open then
                    frame.body.Visible = false
                end
            end)
        end
    end

    picker.input = textInput(frame.accessory, {
        owner = owner,
        name = "Hex",
        order = 1,
        size = UDim2.fromOffset(width - buttonSize - accessoryGap, buttonSize),
        textSize = metrics.textSize,
    })

    picker.button = button(owner, frame.accessory, {
        name = "Color",
        text = "",
        order = 2,
        size = UDim2.fromOffset(buttonSize, buttonSize),
        cornerRadius = UDim.new(0, 10),
        style = "outline",
        activate = function()
            picker:setOpen(not picker.open)
        end,
    })

    local swatch = new("Frame", {
        Name = "Swatch",
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 0,
        Parent = picker.button,
    }, { new("UICorner", { CornerRadius = UDim.new(0, 10) }) })

    local function makeArea(name, order, height, gradient)
        local target = new("Frame", {
            Name = name,
            LayoutOrder = order,
            Active = true,
            Size = UDim2.fromOffset(width, height),
            BackgroundTransparency = 0,
            BackgroundColor3 = white,
            Parent = viewport,
        }, { gradient, new("UICorner", { CornerRadius = UDim.new(0, 6) }) })

        local marker = new("Frame", {
            Name = "Marker",
            AnchorPoint = Vector2.new(0.5, 0.5),
            Size = UDim2.fromOffset(10, 10),
            ZIndex = 3,
            Parent = target,
        }, {
            new("UICorner", { CornerRadius = UDim.new(1, 0) }),
            new("UIStroke", { Thickness = 2, Color = white }),
        })

        return target, marker
    end

    local gradient = new("UIGradient")
    local palette, point = makeArea("SaturationValue", 1, paletteHeight, gradient)

    new("Frame", {
        Name = "Shade",
        BackgroundColor3 = Color3.new(0, 0, 0),
        BackgroundTransparency = 0,
        Size = UDim2.fromScale(1, 1),
        Parent = palette,
    }, {
        new("UICorner", { CornerRadius = UDim.new(0, 6) }),
        new("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(1, 0) }),
    })

    local strip, cursor = makeArea("Hue", 2, stripHeight, new("UIGradient", { Color = ColorSequence.new(rainbow) }))

    local function update(color, notify)
        local changed = picker.value ~= color
        picker.value = color
        swatch.BackgroundColor3 = color
        gradient.Color = ColorSequence.new(white, Color3.fromHSV(hue, 1, 1))
        point.Position = UDim2.fromScale(saturation, 1 - brightness)
        cursor.Position = UDim2.fromScale(hue, 0.5)
        picker.input.Text = "#" .. color:ToHex():upper()

        if changed and notify ~= false and config.onChange then
            config.onChange(color)
        end
    end

    function picker:setValue(value, notify)
        if type(value) == "string" then
            local hex = value:match("^#?(%x%x%x%x%x%x)$")
            if not hex then
                return false
            end

            value = Color3.fromHex(hex)
        end

        if typeof(value) ~= "Color3" then
            return false
        end

        if not drag then
            local h, s, v = value:ToHSV()
            hue = s > 0 and h or hue
            saturation, brightness = s, v
        end

        update(value, notify)
        return true
    end

    addSignal(owner, picker.input.FocusLost, function()
        if not picker:setValue(picker.input.Text) then
            picker.input.Text = "#" .. picker.value:ToHex():upper()
        end
    end)

    local function move(position)
        local size = area.AbsoluteSize
        if size.X <= 0 or size.Y <= 0 then
            return
        end

        local x = math.clamp((position.X - area.AbsolutePosition.X) / size.X, 0, 1)
        if area == strip then
            hue = x
        else
            saturation = x
            brightness = 1 - math.clamp((position.Y - area.AbsolutePosition.Y) / size.Y, 0, 1)
        end

        picker:setValue(Color3.fromHSV(hue, saturation, brightness))
    end

    for _, target in { palette, strip } do
        addSignal(owner, target.InputBegan, function(input)
            local kind = input.UserInputType
            if
                picker.open
                and not drag
                and (kind == Enum.UserInputType.MouseButton1 or kind == Enum.UserInputType.Touch)
            then
                drag, area = input, target
                move(input.Position)
            end
        end)
    end

    addSignal(owner, userInputService.InputChanged, function(input)
        if
            drag
            and (
                input == drag
                or (
                    drag.UserInputType == Enum.UserInputType.MouseButton1
                    and input.UserInputType == Enum.UserInputType.MouseMovement
                )
            )
        then
            move(input.Position)
        end
    end)

    addSignal(owner, userInputService.InputEnded, function(input)
        if
            drag
            and (
                input == drag
                or (drag.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == drag.UserInputType)
            )
        then
            drag = nil
        end
    end)

    addSignal(owner, userInputService.WindowFocusReleased, function()
        drag = nil
    end)

    if not picker:setValue(config.value or white, false) then
        picker:setValue(white, false)
    end

    return picker
end
