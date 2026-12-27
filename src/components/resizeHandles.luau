local userInputService = game:GetService("UserInputService")

local creator = require(script.Parent.Parent.modules.creator)
local resizeLayout = require(script.Parent.Parent.modules.resizeLayout)
local tween = require(script.Parent.Parent.modules.tween)

local new = creator.new
local addSignal = creator.addSignal
local inputTypes = Enum.UserInputType
local edge = 10
local corner = 18

local handles = {
    { "Top", 0, -1, UDim2.fromOffset(corner, 0), UDim2.new(1, -corner * 2, 0, edge) },
    { "Bottom", 0, 1, UDim2.new(0, corner, 1, -edge), UDim2.new(1, -corner * 2, 0, edge) },
    { "Left", -1, 0, UDim2.fromOffset(0, corner), UDim2.new(0, edge, 1, -corner * 2) },
    { "Right", 1, 0, UDim2.new(1, -edge, 0, corner), UDim2.new(0, edge, 1, -corner * 2) },
    { "TopLeft", -1, -1, UDim2.fromOffset(0, 0), UDim2.fromOffset(corner, corner) },
    { "TopRight", 1, -1, UDim2.new(1, -corner, 0, 0), UDim2.fromOffset(corner, corner) },
    { "BottomLeft", -1, 1, UDim2.new(0, 0, 1, -corner), UDim2.fromOffset(corner, corner) },
    { "BottomRight", 1, 1, UDim2.new(1, -corner, 1, -corner), UDim2.fromOffset(corner, corner) },
}

return function(window, parent)
    local controller = {}
    local targets = {}
    local enabled = true
    local active
    local hovered
    local highlighted

    local function setTransparency(target, transparency)
        if target.animation then
            target.animation:Cancel()
        end

        local fade = creator.activeFades[target.root]
        if fade then
            fade:setTransparency(target.root, "BackgroundTransparency", transparency)
        else
            target.animation = tween.play(target.root, { BackgroundTransparency = transparency }, "hover")
        end
    end

    local function highlight()
        local target = active and active.handle or hovered
        if highlighted and highlighted ~= target then
            setTransparency(highlighted, 1)
        end

        highlighted = target
        if highlighted then
            local theme = window:getTheme()
            setTransparency(
                highlighted,
                active and theme["resize.pressTransparency"] or theme["resize.hoverTransparency"]
            )
        end
    end

    function controller:stop()
        active = nil
        window.isResizing = false
        highlight()
    end

    local function clearInteraction()
        hovered = nil
        controller:stop()
    end

    function controller:setEnabled(value)
        enabled = value == true
        if not enabled then
            clearInteraction()
        end

        for _, target in targets do
            target.Visible = enabled
        end
    end

    function controller:containsPointer(pointer)
        if not enabled then
            return false
        end

        for _, target in targets do
            local offset = pointer - target.AbsolutePosition
            local size = target.AbsoluteSize

            if offset.X >= 0 and offset.Y >= 0 and offset.X < size.X and offset.Y < size.Y then
                return true
            end
        end

        return false
    end

    local function makeHandle(spec)
        local name, x, y, position, size = table.unpack(spec)
        local target = {
            direction = Vector2.new(x, y),
            root = new("Frame", {
                Name = "Resize" .. name,
                Position = position,
                Size = size,
                ZIndex = 3,
                Active = true,
                Parent = parent,
                themeTag = { BackgroundColor3 = "color.accent" },
            }, {
                new("UICorner", { CornerRadius = UDim.new(0, edge / 2) }),
            }),
        }

        table.insert(targets, target.root)
        addSignal(window, target.root.MouseEnter, function()
            hovered = target
            highlight()
        end)

        addSignal(window, target.root.MouseLeave, function()
            if hovered == target then
                hovered = nil
                highlight()
            end
        end)

        addSignal(window, target.root.InputBegan, function(input)
            local kind = input.UserInputType
            if
                not enabled
                or active
                or window.isDragging
                or window.search.root.Visible
                or not window.visible
                or not window.gui.Enabled
                or (kind ~= inputTypes.MouseButton1 and kind ~= inputTypes.Touch)
            then
                return
            end

            if window.snapAnimation and window.snapAnimation.PlaybackState == Enum.PlaybackState.Playing then
                if window.IsSnapped then
                    return
                end

                window:stopBoundsAnimation()
            end

            active = {
                handle = target,
                input = input,
                pointer = Vector2.new(input.Position.X, input.Position.Y),
                position = parent.AbsolutePosition - window.gui.AbsolutePosition,
                size = parent.AbsoluteSize,
            }

            window.isResizing = true
            highlight()
        end)
    end

    for _, spec in handles do
        makeHandle(spec)
    end

    addSignal(window, userInputService.InputChanged, function(input)
        if not active then
            return
        end

        local mouse = active.input.UserInputType == inputTypes.MouseButton1
        if (mouse and input.UserInputType ~= inputTypes.MouseMovement) or (not mouse and input ~= active.input) then
            return
        end

        local pointer = Vector2.new(input.Position.X, input.Position.Y)
        local position, size = resizeLayout.getBounds(
            active.position,
            active.size,
            active.handle.direction,
            pointer - active.pointer,
            window.gui.AbsoluteSize
        )

        if position == (active.lastPosition or active.position) and size == (active.lastSize or active.size) then
            return
        end

        active.lastPosition = position
        active.lastSize = size
        window:setResizedBounds(position, size)
    end)

    addSignal(window, userInputService.InputEnded, function(input)
        if
            active
            and (
                input == active.input
                or (
                    active.input.UserInputType == inputTypes.MouseButton1
                    and input.UserInputType == inputTypes.MouseButton1
                )
            )
        then
            controller:stop()
        end
    end)

    addSignal(window, userInputService.WindowFocusReleased, clearInteraction)
    addSignal(window, window.gui:GetPropertyChangedSignal("Enabled"), function()
        if not window.gui.Enabled then
            clearInteraction()
        end
    end)

    return controller
end
