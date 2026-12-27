local userInputService = game:GetService("UserInputService")

local creator = require(script.Parent.Parent.modules.creator)
local interaction = require(script.Parent.Parent.modules.interaction)
local tween = require(script.Parent.Parent.modules.tween)

local new = creator.new
local addSignal = creator.addSignal
local inputTypes = Enum.UserInputType
local dragThreshold = 5
local grabberThreshold = 4
local doubleClickTime = 0.34
local doubleClickDistance = 18

return function(window, parent, height)
    local grip = new("Frame", {
        Name = "Grip",
        Size = UDim2.fromOffset(42, 4),
        BackgroundTransparency = 0.28,
        themeTag = { BackgroundColor3 = "color.muted" },
    }, { new("UICorner", { CornerRadius = UDim.new(1, 0) }) })
    local grabber = new("Frame", {
        Name = "GrabberHitbox",
        Active = true,
        Size = UDim2.new(0, 60, 1, 0),
    }, {
        new("UIListLayout", {
            HorizontalAlignment = Enum.HorizontalAlignment.Center,
            VerticalAlignment = Enum.VerticalAlignment.Center,
        }),
        grip,
    })

    local handle = new("Frame", {
        Name = "DragHandle",
        LayoutOrder = 0,
        Size = UDim2.new(1, 0, 0, height),
        Active = true,
        Parent = parent,
    }, {
        new("UIListLayout", {
            HorizontalAlignment = Enum.HorizontalAlignment.Center,
            VerticalAlignment = Enum.VerticalAlignment.Center,
        }),
        grabber,
    })

    local activeInput
    local lastPosition
    local pressPosition
    local pressedGrabber = false
    local grab
    local moved = false
    local previousTap
    local hovered = false
    local gripTween

    local function updateGrip()
        if gripTween then
            gripTween:Cancel()
        end

        gripTween = tween.play(grip, {
            BackgroundTransparency = activeInput and 0 or (hovered and 0.05 or 0.28),
        }, "hover")
    end

    local function stop()
        activeInput = nil
        window.isDragging = false
        lastPosition = nil
        pressPosition = nil
        pressedGrabber = false
        grab = nil
        moved = false
        window:showSnapPreview(nil)
        updateGrip()
    end

    function window.cancelDrag()
        previousTap = nil
        stop()
    end

    local function contains(target, pointer)
        local localPosition = pointer - target.AbsolutePosition
        local size = target.AbsoluteSize
        return localPosition.X >= 0 and localPosition.X < size.X and localPosition.Y >= 0 and localPosition.Y < size.Y
    end

    interaction.bindHover(window, grabber, function(active)
        hovered = active
        updateGrip()
    end)

    local function begin(input)
        local inputType = input.UserInputType
        if
            activeInput
            or window.isResizing
            or window.search.root.Visible
            or not window.visible
            or not window.gui.Enabled
            or (inputType ~= inputTypes.MouseButton1 and inputType ~= inputTypes.Touch)
        then
            return
        end

        if window.snapAnimation and window.snapAnimation.PlaybackState == Enum.PlaybackState.Playing then
            return
        end

        local pointer = Vector2.new(input.Position.X, input.Position.Y)
        if not contains(handle, pointer) or window.resizeController:containsPointer(pointer) then
            return
        end

        activeInput = input
        window.isDragging = true
        lastPosition = pointer
        pressPosition = pointer
        pressedGrabber = contains(grabber, pointer)
        local location = lastPosition - handle.AbsolutePosition
        local size = handle.AbsoluteSize

        grab = Vector2.new(
            math.clamp(location.X / math.max(1, size.X), 0, 1),
            math.clamp(location.Y / math.max(1, size.Y), 0, 1)
        )

        updateGrip()
    end

    addSignal(window, handle.InputBegan, begin)
    addSignal(window, grabber.InputBegan, begin)
    addSignal(window, userInputService.InputChanged, function(input)
        if not activeInput then
            return
        end

        local draggingMouse = activeInput.UserInputType == inputTypes.MouseButton1
        if
            (draggingMouse and input.UserInputType ~= inputTypes.MouseMovement)
            or (not draggingMouse and input ~= activeInput)
        then
            return
        end

        local position = Vector2.new(input.Position.X, input.Position.Y)
        lastPosition = position
        local threshold = pressedGrabber and grabberThreshold or dragThreshold

        if not moved and (position - pressPosition).Magnitude < threshold then
            return
        end

        moved = true
        previousTap = nil
        window:showSnapPreview(position, grab)
    end)

    addSignal(window, userInputService.InputEnded, function(input)
        if
            activeInput
            and (
                input == activeInput
                or (
                    activeInput.UserInputType == inputTypes.MouseButton1
                    and input.UserInputType == inputTypes.MouseButton1
                )
            )
        then
            if input.UserInputState ~= Enum.UserInputState.Cancel and window.visible and window.gui.Enabled then
                if moved then
                    window:dropAtPointer(lastPosition, grab)
                elseif pressedGrabber then
                    previousTap = nil
                    if contains(grabber, lastPosition) then
                        window.search:setOpen(true)
                    end
                elseif contains(handle, lastPosition) then
                    local now = os.clock()
                    local kind = activeInput.UserInputType

                    if
                        previousTap
                        and previousTap.kind == kind
                        and now - previousTap.time <= doubleClickTime
                        and (lastPosition - previousTap.position).Magnitude <= doubleClickDistance
                    then
                        previousTap = nil
                        window:toggleMaximize()
                    else
                        previousTap = { time = now, kind = kind, position = lastPosition }
                    end
                end
            else
                previousTap = nil
            end

            stop()
        end
    end)

    addSignal(window, userInputService.WindowFocusReleased, function()
        hovered = false
        window.cancelDrag()
    end)

    addSignal(window, window.gui:GetPropertyChangedSignal("Enabled"), function()
        if not window.gui.Enabled then
            hovered = false
            window.cancelDrag()
        end
    end)

    return handle
end
