-- This file was @auto-generated using @teribu's Luau Bundler v1.2.0.
-- Don't try to edit this file, that's stupid.

--[[
VineUI folder tree:
Folder: components
src\components\button
src\components\dragHandle
src\components\dropdownControl
src\components\field
src\components\header
src\components\keySystem
src\components\notification
src\components\rangeSlider
src\components\resizeHandles
src\components\search
src\components\snapPreview
src\components\splash
src\components\splashLayout
src\components\statusBar
src\components\switch
src\components\tab
src\components\text
src\components\textInput
src\components\window
Folder: elements
src\elements\barChart
src\elements\button
src\elements\card
src\elements\colorPicker
src\elements\columns
src\elements\dataTable
src\elements\divider
src\elements\dropdown
src\elements\init
src\elements\input
src\elements\keybind
src\elements\label
src\elements\metric
src\elements\paragraph
src\elements\slider
src\elements\toggle
src\init
Folder: modules
src\modules\backgroundBlur
src\modules\controlMetrics
src\modules\creator
src\modules\defaultProperties
src\modules\interaction
src\modules\presets
src\modules\resizeLayout
src\modules\scrollbar
src\modules\searchIndex
src\modules\snapLayout
src\modules\tween
src\modules\visibilityFade
Folder: themes
src\themes\dark
src\themes\init
src\themes\light
]]

local Modules = {}
local VineUI = Instance.new("ModuleScript")
VineUI.Name = "VineUI"

-- Folder: components
local v20 = Instance.new("Folder", VineUI)
v20.Name = "components"

-- src\components\button
local v1 = Instance.new('ModuleScript', v20)
v1.Name = "button"

Modules[v1] = function(script, require)
    local creator = require(script.Parent.Parent.modules.creator)
    local interaction = require(script.Parent.Parent.modules.interaction)
    local tween = require(script.Parent.Parent.modules.tween)
    
    local new = creator.new
    local addSignal = creator.addSignal
    local inputTypes = Enum.UserInputType
    
    local styles = {
        theme = { background = "color.accent", text = "color.text", idle = 1, hover = 0.92, themedHover = true },
        primary = { background = "color.accent", text = "color.onAccent", idle = 0, hover = 0.13 },
        outline = {
            background = "color.accent",
            themedHover = true,
            text = "color.text",
            idle = 1,
            hover = 0.8,
            stroke = true,
        },
        link = { background = "color.accent", themedHover = true, text = "color.text", idle = 1, hover = 0.8 },
    }
    
    return function(owner, parent, config)
        local style = styles[config.style or "link"]
        local button = new("TextButton", {
            Name = config.name or config.text,
            Parent = parent,
            Text = config.text,
            Size = config.size,
            LayoutOrder = config.order or 0,
            BackgroundTransparency = style.idle,
            TextSize = config.textSize or 15,
            Selectable = true,
            themeTag = {
                BackgroundColor3 = style.background,
                TextColor3 = style.text,
            },
        }, {
            new("UICorner", { CornerRadius = config.cornerRadius or UDim.new(1, 0) }),
        })
    
        if config.image then
            new("ImageLabel", {
                Name = "Icon",
                Image = config.image,
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.fromScale(0.5, 0.5),
                Size = UDim2.fromOffset(20, 20),
                Parent = button,
                themeTag = { ImageColor3 = style.text },
            })
        end
    
        local stroke
        if style.stroke then
            stroke = new("UIStroke", {
                Parent = button,
                ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                Thickness = 1,
                Transparency = 0.32,
                themeTag = { Color = "color.focusRing" },
            })
        end
    
        if config.flash ~= false then
            interaction.bindFlash(owner, button)
        end
    
        if config.hover == false then
            addSignal(owner, button.Activated, config.activate)
            return button
        end
    
        local highlighted = false
        local pressedInput
        local buttonTween, strokeTween
    
        local function update()
            if buttonTween then
                buttonTween:Cancel()
                if strokeTween then
                    strokeTween:Cancel()
                end
            end
    
            local preset = pressedInput and "press" or "hover"
            local theme = style.themedHover and owner.getTheme and owner:getTheme()
            local hover = theme and theme["button.hoverTransparency"] or style.hover
            local press = theme and theme["button.pressTransparency"] or style.hover
            local transparency = pressedInput and press or (highlighted and hover or style.idle)
    
            buttonTween = tween.play(button, { BackgroundTransparency = transparency }, preset)
            if stroke then
                strokeTween = tween.play(stroke, {
                    Transparency = highlighted and 0.16 or 0.32,
                }, preset)
            end
        end
    
        interaction.bindHover(owner, button, function(active)
            highlighted = active
            update()
        end)
    
        addSignal(owner, button.InputBegan, function(input)
            if
                not pressedInput
                and (input.UserInputType == inputTypes.MouseButton1 or input.UserInputType == inputTypes.Touch)
            then
                pressedInput = input
                update()
            end
        end)
    
        addSignal(owner, button.InputEnded, function(input)
            if
                pressedInput
                and (
                    input == pressedInput
                    or (
                        pressedInput.UserInputType == inputTypes.MouseButton1
                        and input.UserInputType == inputTypes.MouseButton1
                    )
                )
            then
                pressedInput = nil
                update()
            end
        end)
    
        addSignal(owner, button.MouseLeave, function()
            if pressedInput and pressedInput.UserInputType == inputTypes.MouseButton1 then
                pressedInput = nil
                update()
            end
        end)
    
        addSignal(owner, button.Activated, config.activate)
    
        return button
    end
end

-- src\components\dragHandle
local v2 = Instance.new('ModuleScript', v20)
v2.Name = "dragHandle"

Modules[v2] = function(script, require)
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
end

-- src\components\dropdownControl
local v3 = Instance.new('ModuleScript', v20)
v3.Name = "dropdownControl"

Modules[v3] = function(script, require)
    local creator = require(script.Parent.Parent.modules.creator)
    local button = require(script.Parent.button)
    local metrics = require(script.Parent.Parent.modules.controlMetrics)
    local tween = require(script.Parent.Parent.modules.tween)
    
    local new = creator.new
    
    return function(owner, accessory, body, config)
        local dropdown = { options = config.options or {}, open = false, multi = config.multi == true }
        local indicators = {}
        local rowHeight, rowGap = 30, 4
        local dotSize, dotGap = 5, 6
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
    
        local function updateSelection(animate)
            local label = dropdown.options[dropdown.value]
            if dropdown.multi then
                local labels = {}
                for index, indicator in indicators do
                    local selected = table.find(dropdown.value, index) ~= nil
                    if selected ~= indicator.selected then
                        indicator.selected = selected
                        if indicator.motion then
                            indicator.motion:Cancel()
                        end
    
                        local size = selected and UDim2.fromOffset(dotSize, dotSize) or UDim2.fromOffset(0, 0)
                        if animate then
                            indicator.dot.Visible = true
                            local motion = tween.play(indicator.dot, { Size = size }, "hover")
                            indicator.motion = motion
    
                            if not selected then
                                motion.Completed:Once(function(state)
                                    if state == Enum.PlaybackState.Completed and indicator.motion == motion then
                                        indicator.dot.Visible = false
                                    end
                                end)
                            end
                        else
                            indicator.dot.Visible = selected
                            indicator.dot.Size = size
                        end
                    end
    
                    if selected then
                        table.insert(labels, dropdown.options[index])
                    end
                end
    
                label = #labels > 0 and table.concat(labels, ", ") or nil
            end
    
            dropdown.trigger.Text = (label or "Select an option") .. (dropdown.open and "  ▲" or "  ▼")
        end
    
        function dropdown:setOpen(open)
            open = open == true and #self.options > 0
            if self.open == open then
                updateSelection()
                return
            end
    
            self.open = open
            updateSelection()
    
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
    
        local function setMultiple(values, notify)
            if type(values) ~= "table" then
                return false
            end
    
            local selected = {}
            for _, value in ipairs(values) do
                local index = type(value) == "string" and table.find(dropdown.options, value) or value
                if dropdown.options[index] then
                    selected[index] = true
                end
            end
    
            local indices, labels = {}, {}
            for index, label in ipairs(dropdown.options) do
                if selected[index] then
                    table.insert(indices, index)
                    table.insert(labels, label)
                end
            end
    
            if next(values) and #indices == 0 then
                return false
            end
    
            local changed = not dropdown.value or #indices ~= #dropdown.value
            if not changed then
                for i, index in indices do
                    if dropdown.value[i] ~= index then
                        changed = true
                        break
                    end
                end
            end
    
            if changed then
                dropdown.value = table.freeze(indices)
                updateSelection(notify ~= false)
    
                if notify ~= false and config.changed then
                    config.changed(table.clone(indices), labels)
                end
            end
    
            return true
        end
    
        function dropdown:setValue(index, notify)
            if self.multi then
                return setMultiple(index, notify)
            end
    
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
    
        local function selectOption(index)
            if not dropdown.multi then
                dropdown:setValue(index)
                return
            end
    
            local values = table.clone(dropdown.value)
            local existing = table.find(values, index)
    
            if existing then
                table.remove(values, existing)
            else
                table.insert(values, index)
            end
    
            dropdown:setValue(values)
        end
    
        dropdown.trigger.TextTruncate = Enum.TextTruncate.AtEnd
        for index, option in dropdown.options do
            local row = button(owner, dropdown.list, {
                name = option,
                text = dropdown.multi and "" or option,
                flash = false,
                order = index,
                size = UDim2.new(1, 0, 0, rowHeight),
                textSize = config.textSize or metrics.textSize,
                activate = function()
                    selectOption(index)
                end,
            })
    
            if dropdown.multi then
                new("UIListLayout", {
                    FillDirection = Enum.FillDirection.Horizontal,
                    HorizontalAlignment = Enum.HorizontalAlignment.Center,
                    VerticalAlignment = Enum.VerticalAlignment.Center,
                    SortOrder = Enum.SortOrder.LayoutOrder,
                    Padding = UDim.new(0, dotGap),
                    Parent = row,
                })
    
                new("TextLabel", {
                    Name = "OptionLabel",
                    LayoutOrder = 2,
                    Text = option,
                    TextSize = row.TextSize,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                    AutomaticSize = Enum.AutomaticSize.X,
                    Size = UDim2.fromOffset(0, rowHeight),
                    Parent = row,
                    themeTag = { TextColor3 = "color.text" },
                }, {
                    new(
                        "UISizeConstraint",
                        { MaxSize = Vector2.new(math.max(1, width - dotSize - dotGap - 16), rowHeight) }
                    ),
                })
    
                indicators[index] = {
                    selected = false,
                    dot = new("Frame", {
                        Name = "SelectionDot",
                        LayoutOrder = 1,
                        Visible = false,
                        Size = UDim2.fromOffset(0, 0),
                        BackgroundTransparency = 0,
                        Parent = row,
                        themeTag = { BackgroundColor3 = "color.accent" },
                    }, { new("UICorner", { CornerRadius = UDim.new(1, 0) }) }),
                }
            end
        end
    
        if dropdown.multi then
            if not dropdown:setValue(config.value or {}, false) then
                dropdown:setValue({}, false)
            end
        elseif not dropdown:setValue(config.value or 1, false) then
            dropdown:setOpen(false)
        end
    
        return dropdown
    end
end

-- src\components\field
local v4 = Instance.new('ModuleScript', v20)
v4.Name = "field"

Modules[v4] = function(script, require)
    local creator = require(script.Parent.Parent.modules.creator)
    local text = require(script.Parent.text)
    
    local new = creator.new
    
    return function(parent, config)
        local field = {}
        local padding = config.plain and 0 or 12
    
        field.root = new(config.clickable and "TextButton" or "Frame", {
            Name = config.name and (config.name .. "Field") or "Field",
            Parent = parent,
            Text = config.clickable and "" or nil,
            LayoutOrder = config.order or 0,
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = config.plain and 1 or 0,
            themeTag = {
                BackgroundColor3 = "color.layer",
                BackgroundTransparency = not config.plain and "field.transparency" or nil,
            },
        }, {
            new("UICorner", { CornerRadius = UDim.new(0, 10) }),
            new("UIPadding", {
                PaddingLeft = UDim.new(0, padding),
                PaddingRight = UDim.new(0, padding),
                PaddingTop = UDim.new(0, config.plain and 2 or 11),
                PaddingBottom = UDim.new(0, config.plain and 5 or 11),
            }),
            new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 5) }),
        })
    
        local width = config.accessoryWidth or 0
        local height = config.accessoryHeight or 32
    
        if config.title or config.description or width > 0 then
            local row = new("Frame", {
                Name = "Heading",
                LayoutOrder = 1,
                Size = UDim2.new(1, 0, 0, width > 0 and height or 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                Parent = field.root,
            }, {
                new("UIListLayout", {
                    FillDirection = Enum.FillDirection.Horizontal,
                    VerticalAlignment = Enum.VerticalAlignment.Center,
                    HorizontalAlignment = Enum.HorizontalAlignment.Right,
                    SortOrder = Enum.SortOrder.LayoutOrder,
                    Padding = UDim.new(0, width > 0 and 10 or 0),
                }),
            })
    
            local copy
            if config.title or config.description then
                copy = new("Frame", {
                    Name = "Copy",
                    LayoutOrder = 1,
                    Size = UDim2.new(1, width > 0 and -width - 10 or 0, 0, 0),
                    AutomaticSize = Enum.AutomaticSize.Y,
                    Parent = row,
                }, {
                    new("UIListLayout", {
                        SortOrder = Enum.SortOrder.LayoutOrder,
                        Padding = UDim.new(0, 1),
                    }),
                })
    
                if config.title then
                    field.title = text(copy, {
                        name = "Title",
                        text = config.title,
                        textSize = config.titleSize or 16,
                        weight = config.titleWeight,
                        color = config.color,
                        lineHeight = config.lineHeight,
                        order = 1,
                    })
                end
    
                if config.description then
                    field.description = text(copy, {
                        name = "Description",
                        text = config.description,
                        textSize = 16,
                        color = "color.muted",
                        order = 2,
                    })
                end
            end
    
            if width > 0 then
                field.accessory = new("Frame", {
                    Name = "Accessory",
                    LayoutOrder = 2,
                    Size = UDim2.fromOffset(width, height),
                    Parent = row,
                }, {
                    new("UIListLayout", {
                        FillDirection = Enum.FillDirection.Horizontal,
                        HorizontalAlignment = Enum.HorizontalAlignment.Right,
                        VerticalAlignment = Enum.VerticalAlignment.Center,
                        Padding = UDim.new(0, config.accessoryGap or 6),
                        SortOrder = Enum.SortOrder.LayoutOrder,
                    }),
                })
            end
    
            if copy and field.accessory then
                local layout = row:FindFirstChildOfClass("UIListLayout")
                local function update()
                    local accessoryWidth = field.accessory.AbsoluteSize.X
                    local rowWidth = row.AbsoluteSize.X
    
                    if accessoryWidth <= 0 or rowWidth <= 0 then
                        return
                    end
    
                    local stack = rowWidth < accessoryWidth * (1 + 110 / width)
                    layout.FillDirection = stack and Enum.FillDirection.Vertical or Enum.FillDirection.Horizontal
                    copy.Size = UDim2.new(1, stack and 0 or -width - 10, 0, 0)
                end
    
                row:GetPropertyChangedSignal("AbsoluteSize"):Connect(update)
                field.accessory:GetPropertyChangedSignal("AbsoluteSize"):Connect(update)
                update()
            end
        end
    
        if config.body then
            field.body = new("Frame", {
                Name = "ControlBody",
                LayoutOrder = 2,
                Size = UDim2.new(1, 0, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                Parent = field.root,
            }, {
                new("UIListLayout", {
                    SortOrder = Enum.SortOrder.LayoutOrder,
                    HorizontalAlignment = config.bodyAlignment or Enum.HorizontalAlignment.Left,
                }),
            })
        end
    
        return field
    end
end

-- src\components\header
local v5 = Instance.new('ModuleScript', v20)
v5.Name = "header"

Modules[v5] = function(script, require)
    local creator = require(script.Parent.Parent.modules.creator)
    local interaction = require(script.Parent.Parent.modules.interaction)
    local bindScrollbar = require(script.Parent.Parent.modules.scrollbar)
    local tween = require(script.Parent.Parent.modules.tween)
    
    local new = creator.new
    local addSignal = creator.addSignal
    
    local tabWidth = 118
    local tabHeight = 34
    local tabGap = 6
    local tabBottomPadding = 4
    local indicatorWidth = 20
    local indicatorHeight = 2
    
    return function(window, parent, fade)
        local header = { items = {}, ids = {}, order = 0 }
        header.padding = new("UIPadding", {
            PaddingLeft = UDim.new(0, 24),
            PaddingRight = UDim.new(0, 24),
        })
    
        header.root = new("Frame", {
            Name = "Header",
            ClipsDescendants = true,
            LayoutOrder = 1,
            Size = UDim2.new(1, 0, 0, 40),
            Parent = parent,
        }, { header.padding })
        header.strip = new("ScrollingFrame", {
            Name = "Tabs",
            ClipsDescendants = false,
            Active = true,
            AutomaticCanvasSize = Enum.AutomaticSize.None,
            CanvasSize = UDim2.fromOffset(0, 0),
            ScrollingDirection = Enum.ScrollingDirection.X,
            ScrollBarThickness = 2,
            Size = UDim2.fromScale(1, 1),
            Parent = header.root,
            themeTag = { ScrollBarImageColor3 = "color.stroke" },
        })
    
        bindScrollbar(header.strip)
    
        local tabList = new("Frame", {
            Name = "TabList",
            ClipsDescendants = false,
            Size = UDim2.fromScale(1, 1),
            Parent = header.strip,
        }, {
            new("UIListLayout", {
                FillDirection = Enum.FillDirection.Horizontal,
                VerticalAlignment = Enum.VerticalAlignment.Center,
                Padding = UDim.new(0, tabGap),
                SortOrder = Enum.SortOrder.LayoutOrder,
            }),
        })
    
        header.indicator = new("Frame", {
            Name = "Indicator",
            AnchorPoint = Vector2.new(0.5, 1),
            Size = UDim2.fromOffset(indicatorWidth, indicatorHeight),
            BackgroundTransparency = 0,
            Visible = false,
            ZIndex = 2,
            Parent = header.strip,
            themeTag = { BackgroundColor3 = "color.focusRing" },
        }, { new("UICorner", { CornerRadius = UDim.new(1, 0) }) })
        local indicator = header.indicator
        local indicatorSlide
        local indicatorWidthTween
        local shrinkTask
    
        local function cancelIndicator()
            if shrinkTask then
                task.cancel(shrinkTask)
                shrinkTask = nil
            end
    
            if indicatorSlide then
                indicatorSlide:Cancel()
                indicatorSlide = nil
            end
    
            if indicatorWidthTween then
                indicatorWidthTween:Cancel()
                indicatorWidthTween = nil
            end
        end
    
        local function indicatorPosition(x)
            return UDim2.new(0, x, 0.5, tabHeight / 2 - tabBottomPadding)
        end
    
        local function moveIndicator(animate)
            cancelIndicator()
            local index = header.selected and table.find(header.ids, header.selected)
    
            if not index then
                indicator.Visible = false
                return
            end
    
            local destination = tabWidth / 2 + (index - 1) * (tabWidth + tabGap)
            local start = indicator.Position.X.Offset
    
            if not animate or not indicator.Visible or fade.active or math.abs(destination - start) < 1 then
                indicator.Position = indicatorPosition(destination)
                indicator.Size = UDim2.fromOffset(indicatorWidth, indicatorHeight)
                indicator.Visible = true
                return
            end
    
            local stretch = math.clamp(math.abs(destination - start) * 0.25, 14, 36)
            indicatorSlide = tween.play(indicator, { Position = indicatorPosition(destination) }, "tabGlide")
            indicatorWidthTween = tween.play(indicator, {
                Size = UDim2.fromOffset(indicatorWidth + stretch, indicatorHeight),
            }, "tabStretch")
    
            shrinkTask = task.delay(0.13, function()
                shrinkTask = nil
                indicatorWidthTween:Cancel()
                indicatorWidthTween = tween.play(indicator, {
                    Size = UDim2.fromOffset(indicatorWidth, indicatorHeight),
                }, "tabShrink")
            end)
        end
    
        local function resizeTabList()
            local width = math.max(0, #header.ids * (tabWidth + tabGap) - tabGap)
            header.strip.CanvasSize = UDim2.fromOffset(width, 0)
        end
    
        local function paint(item, theme, selected, preset)
            if item.colorTween then
                item.colorTween:Cancel()
            end
    
            local textTransparency = selected and 0 or (item.hovered and 0.12 or 0.3)
            local background = not selected and item.hovered and Color3.new(1, 1, 1) or theme["color.layer"]
            local transparency = selected and theme["card.transparency"]
                or (item.hovered and theme["tab.hoverTransparency"] or 1)
    
            if preset and not fade.active then
                item.colorTween = tween.play(item.button, {
                    TextColor3 = theme["color.text"],
                    TextTransparency = textTransparency,
                    BackgroundColor3 = background,
                    BackgroundTransparency = transparency,
                }, preset)
            else
                item.button.TextColor3 = theme["color.text"]
                fade:setTransparency(item.button, "TextTransparency", textTransparency)
                item.button.BackgroundColor3 = background
                fade:setTransparency(item.button, "BackgroundTransparency", transparency)
            end
        end
    
        function header:add(id, title)
            self.order += 1
            local button = new("TextButton", {
                Name = id,
                Text = title,
                TextSize = 17,
                TextTruncate = Enum.TextTruncate.AtEnd,
                Size = UDim2.fromOffset(tabWidth, tabHeight),
                LayoutOrder = self.order,
                Selectable = true,
                Parent = tabList,
            }, {
                new("UICorner", { CornerRadius = UDim.new(0, 9) }),
                new("UIPadding", {
                    PaddingLeft = UDim.new(0, 8),
                    PaddingRight = UDim.new(0, 8),
                    PaddingBottom = UDim.new(0, tabBottomPadding),
                }),
            })
    
            local hoverStroke = new("UIStroke", {
                ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                Thickness = 1,
                Transparency = 1,
                Parent = button,
                themeTag = { Color = "color.accent" },
            })
    
            local item = { button = button, connections = {} }
            self.items[id] = item
            table.insert(self.ids, id)
            resizeTabList()
            interaction.bindHover(item, button, function(active)
                item.hovered = active
                tween.play(hoverStroke, { Transparency = active and 0.72 or 1 }, "hover")
    
                if self.theme then
                    paint(item, self.theme, self.selected == id, "hover")
                end
            end)
    
            interaction.bindFlash(item, button)
            creator.setTheme(button, window:getTheme())
            addSignal(item, button.Activated, function()
                window:showTab(id)
            end)
    
            return button
        end
    
        function header:remove(id)
            local item = self.items[id]
            if item then
                creator.disconnect(item)
                item.button:Destroy()
                self.items[id] = nil
                table.remove(self.ids, table.find(self.ids, id))
                resizeTabList()
                moveIndicator(false)
            end
        end
    
        function header:update(theme, selected)
            local selectionChanged = self.selected ~= selected
            local changed = self.theme ~= nil and (selectionChanged or self.theme ~= theme)
    
            self.theme, self.selected = theme, selected
            for id, item in self.items do
                paint(item, theme, id == selected, changed and "theme")
            end
    
            if selectionChanged then
                moveIndicator(true)
            end
        end
    
        function header:disconnect()
            cancelIndicator()
            for _, item in self.items do
                creator.disconnect(item)
            end
        end
    
        return header
    end
end

-- src\components\keySystem
local v6 = Instance.new('ModuleScript', v20)
v6.Name = "keySystem"

Modules[v6] = function(script, require)
    local creator = require(script.Parent.Parent.modules.creator)
    local createSplashLayout = require(script.Parent.splashLayout)
    local textInput = require(script.Parent.textInput)
    local button = require(script.Parent.button)
    
    local new = creator.new
    local buttonSize = 36
    local gap = 8
    
    return function(parent, config, library, onAccepted)
        local theme = creator.resolveTheme(library.themes[config.theme] or library.themes[library.themes.default])
        local owner = { connections = {} }
    
        function owner:getTheme()
            return theme
        end
    
        local placeholder = config.placeholder or "Enter Key"
        local busy = false
        local resetTask
        local screen, input
    
        local function cancelReset()
            if resetTask then
                task.cancel(resetTask)
                resetTask = nil
            end
        end
    
        local function showFeedback(message)
            cancelReset()
            input.Text = ""
            input.PlaceholderText = message
            resetTask = task.delay(1, function()
                resetTask = nil
                if screen.Parent then
                    input.PlaceholderText = placeholder
                end
            end)
        end
    
        local function submit()
            if busy or not screen.Parent then
                return
            end
    
            local key = input.Text:match("^%s*(.-)%s*$")
            input.Text = ""
    
            if key == "" then
                return
            end
    
            cancelReset()
            busy = true
            input.TextEditable = false
            local ok, accepted = library:safeCallback("keySystem.check", config.check, key)
    
            if not screen.Parent then
                return
            end
    
            if ok and accepted == true then
                input.Text = ""
                input.PlaceholderText = "Authenticated!"
                task.wait(1)
    
                if screen.Parent then
                    screen:Destroy()
                    onAccepted()
                end
    
                return
            end
    
            busy = false
            input.TextEditable = true
            showFeedback("Invalid Key")
        end
    
        local function copy()
            if busy or not screen.Parent then
                return
            end
    
            if config.onCopy then
                busy = true
                local ok, copied = library:safeCallback("keySystem.onCopy", config.onCopy, input.Text)
                busy = false
    
                if screen.Parent and ok and copied ~= false then
                    showFeedback("Link copied")
                end
            elseif input.Text ~= "" then
                input:CaptureFocus()
                input.CursorPosition = #input.Text + 1
                input.SelectionStart = 1
            end
        end
    
        screen, input = createSplashLayout(parent, library, {
            name = "VineUIKeySystem",
            title = config.title,
            theme = theme,
            displayOrder = config.displayOrder or 21,
            splashImage = config.splashImage,
        }, function(content, font)
            local row = new("Frame", {
                Name = "KeyControls",
                AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.fromScale(1, 0.5),
                Size = UDim2.new(0.46, 0, 0, buttonSize),
                Parent = content,
            }, {
                new("UIListLayout", {
                    FillDirection = Enum.FillDirection.Horizontal,
                    SortOrder = Enum.SortOrder.LayoutOrder,
                    Padding = UDim.new(0, gap),
                }),
            })
    
            local field = textInput(row, {
                owner = owner,
                name = "KeyInput",
                font = font,
                paddingBottom = 4,
                placeholder = placeholder,
                size = UDim2.new(1, -2 * (buttonSize + gap), 1, 0),
            })
    
            button(owner, row, {
                name = "Copy",
                text = "",
                image = "rbxassetid://10709812159",
                size = UDim2.fromOffset(buttonSize, buttonSize),
                cornerRadius = UDim.new(0, 10),
                order = 1,
                style = "outline",
                activate = copy,
            })
    
            button(owner, row, {
                name = "Submit",
                text = "",
                image = "rbxassetid://10709768347",
                size = UDim2.fromOffset(buttonSize, buttonSize),
                cornerRadius = UDim.new(0, 10),
                order = 2,
                style = "primary",
                activate = submit,
            })
    
            return field
        end)
    
        creator.addSignal(owner, input.FocusLost, function(enterPressed)
            if enterPressed then
                task.defer(submit)
            end
        end)
    
        screen.Destroying:Connect(function()
            cancelReset()
            creator.disconnect(owner)
        end)
    
        return screen
    end
end

-- src\components\notification
local v7 = Instance.new('ModuleScript', v20)
v7.Name = "notification"

Modules[v7] = function(script, require)
    local userInputService = game:GetService("UserInputService")
    local textService = game:GetService("TextService")
    
    local creator = require(script.Parent.Parent.modules.creator)
    local tween = require(script.Parent.Parent.modules.tween)
    local text = require(script.Parent.text)
    local createBackgroundBlur = require(script.Parent.Parent.modules.backgroundBlur)
    local createVisibilityFade = require(script.Parent.Parent.modules.visibilityFade)
    
    local new = creator.new
    local addSignal = creator.addSignal
    local maximum = 5
    local defaultWidth = 330
    local collapsedHeight = 48
    local cornerRadius = UDim.new(0, 11)
    local expandedGap = 12
    local stackStep = 8
    local stackInset = 11
    local padding = 12
    local textGap = 2
    local closeSpace = 34
    
    return function(window, parent, settings)
        settings = settings or {}
        local maxWidth = settings.width or defaultWidth
        local minHeight = settings.minHeight or collapsedHeight
        local stack = {
            entries = {},
            closing = {},
            expanded = false,
            width = maxWidth,
            windowVisible = parent ~= nil or window.visible,
        }
    
        local order = 0
        local layoutQueued = false
        local destroyed = false
    
        stack.scale = new("UIScale")
        stack.root = new("Frame", {
            Name = "Notifications",
            AnchorPoint = Vector2.new(1, 1),
            Position = UDim2.new(1, -30, 1, -30),
            Size = UDim2.fromOffset(maxWidth, 0),
            Visible = false,
            ZIndex = window.card.ZIndex,
            Parent = parent or window.gui,
        }, { stack.scale })
    
        local function place(entry, position, size)
            if entry.targetPosition == position and entry.targetSize == size then
                return
            end
    
            local placed = entry.targetSize ~= nil
            entry.targetPosition, entry.targetSize = position, size
    
            if entry.motion then
                entry.motion:Cancel()
            end
    
            if not placed then
                entry.slot.Position = position
                entry.slot.Size = size
                return
            end
    
            entry.motion = tween.play(entry.slot, { Position = position, Size = size }, "notification")
        end
    
        local function setDetails(entry, visible)
            if entry.detailsVisible == visible then
                return
            end
    
            local first = entry.detailsVisible == nil
            entry.detailsVisible = visible
            entry.closeButton.Active = visible
            entry.closeButton.Selectable = visible
    
            if entry.detailMotion then
                entry.detailMotion:Cancel()
            end
    
            local transparency = visible and 0 or 1
            if first then
                entry.detail.Value = transparency
            else
                entry.detailMotion = tween.play(entry.detail, { Value = transparency }, "hover")
            end
        end
    
        function stack:layout()
            local count = #self.entries
            local top = 0
            local frontHeight = count > 0 and self.entries[count].contentHeight or collapsedHeight
            local nextBottom = 0
            local stackReveal = 0
    
            for index = count, 1, -1 do
                local entry = self.entries[index]
                local depth = count - index
                local showContent = self.expanded or depth == 0
                local height = showContent and entry.contentHeight or collapsedHeight
                local inset = self.expanded and 0 or math.min(depth * stackInset, self.width * 0.1 * depth)
                local bottom = nextBottom
    
                if not self.expanded and depth > 0 then
                    stackReveal += stackStep - depth + 1
                    bottom = frontHeight - height + stackReveal
                end
    
                setDetails(entry, showContent)
                place(entry, UDim2.new(1, -inset, 1, -bottom), UDim2.fromOffset(self.width - inset * 2, height))
                top = math.max(top, bottom + height)
                nextBottom += height + expandedGap
            end
    
            self.root.Size = UDim2.fromOffset(self.width, math.max(1, top))
            self.root.Visible = count > 0 or next(self.closing) ~= nil
        end
    
        local function queueLayout()
            if layoutQueued then
                return
            end
    
            layoutQueued = true
            task.defer(function()
                layoutQueued = false
                if not destroyed then
                    stack:layout()
                end
            end)
        end
    
        local function textHeight(label, width)
            local params = new("GetTextBoundsParams", {
                Font = label.FontFace,
                Size = label.TextSize,
                Text = label.Text,
                Width = width,
            })
    
            local ok, bounds = pcall(textService.GetTextBoundsAsync, textService, params)
            params:Destroy()
    
            if ok then
                return math.ceil(bounds.Y) + 1
            end
    
            return math.max(label.TextSize, math.ceil(label.TextBounds.Y / stack.scale.Scale))
        end
    
        local function measure(entry)
            entry.measurement = (entry.measurement or 0) + 1
            local measurement = entry.measurement
            local width = math.max(1, stack.width - padding - closeSpace)
    
            task.spawn(function()
                local titleHeight = textHeight(entry.title, width)
                local messageHeight = entry.message and textHeight(entry.message, width) or 0
    
                if entry.closed or measurement ~= entry.measurement then
                    return
                end
    
                local height = titleHeight + 2 * padding
                entry.title.Size = UDim2.new(1, 0, 0, titleHeight)
    
                if entry.message then
                    entry.message.Size = UDim2.new(1, 0, 0, messageHeight)
                    height += textGap + messageHeight
                end
    
                entry.contentHeight = math.max(minHeight, height)
                entry.copy.Size = UDim2.fromOffset(width, entry.contentHeight)
                queueLayout()
            end)
        end
    
        function stack:resize(scale)
            local viewport = window.gui.AbsoluteSize
            if viewport.X <= 0 or viewport.Y <= 0 then
                return
            end
    
            self.scale.Scale = scale
            local width = math.clamp((viewport.X - 60) / scale, 1, maxWidth)
    
            if width ~= self.width then
                self.width = width
                for _, entry in self.entries do
                    measure(entry)
                end
            end
    
            self:layout()
        end
    
        local function finish(entry)
            if stack.closing[entry] then
                stack.closing[entry] = nil
                creator.disconnect(entry)
    
                if entry.detailMotion then
                    entry.detailMotion:Cancel()
                end
    
                entry.slot:Destroy()
                if #stack.entries == 0 and not next(stack.closing) then
                    stack.root.Visible = false
                end
            end
        end
    
        local function stopTimer(entry)
            if entry.timer then
                task.cancel(entry.timer)
                entry.timer = nil
            end
        end
    
        local function present(entry, visible, onComplete)
            entry.fade:capture()
            entry.fade:play(visible, entry.blur, function()
                if visible then
                    entry.fade:reset()
                end
    
                if onComplete then
                    onComplete()
                end
            end)
        end
    
        function stack:setWindowVisible(visible)
            if visible == self.windowVisible then
                return
            end
    
            self.windowVisible = visible
            if not visible and self.expanded then
                self.expanded = false
                self:layout()
            end
    
            for _, entry in self.entries do
                entry.root.Interactable = visible
                present(entry, visible)
            end
        end
    
        local function close(entry)
            if entry.closed then
                return
            end
    
            entry.closed = true
            stopTimer(entry)
            table.remove(stack.entries, table.find(stack.entries, entry))
            stack.closing[entry] = true
    
            if #stack.entries == 0 then
                stack.expanded = false
            end
    
            if entry.motion then
                entry.motion:Cancel()
                entry.motion = nil
            end
    
            entry.root.Interactable = false
            entry.closeButton.Active = false
            entry.closeButton.Selectable = false
            queueLayout()
            present(entry, false, function()
                finish(entry)
            end)
        end
    
        function stack:push(config)
            config = config or {}
            order += 1
            local entry = { connections = {}, contentHeight = minHeight }
            entry.blur = createBackgroundBlur(window, "Heavy", "notification.transparency")
            entry.border = new("UIStroke", { Transparency = 0.42, themeTag = { Color = "color.focusRing" } })
            entry.shadow = new("UIShadow", {
                BlurRadius = UDim.new(0, 16),
                Offset = UDim2.fromOffset(0, 6),
                ZIndex = -1,
                Transparency = 0.8,
                themeTag = { Color = "color.shadow" },
            })
    
            entry.slot = new("Frame", {
                Name = "NotificationSlot",
                AnchorPoint = Vector2.new(1, 1),
                ZIndex = order,
                Parent = self.root,
            })
    
            entry.root = new("Frame", {
                Name = "Notification",
                AnchorPoint = Vector2.new(1, 1),
                Position = UDim2.new(1, 0, 1, 18),
                Size = UDim2.fromScale(1, 1),
                BackgroundTransparency = 0,
                Interactable = self.windowVisible,
                ClipsDescendants = true,
                Parent = entry.slot,
                themeTag = {
                    BackgroundColor3 = "surface.notification",
                },
            }, {
                entry.blur.instance,
                entry.border,
                entry.shadow,
                new("UICorner", { CornerRadius = cornerRadius }),
            })
    
            if window.notificationImage and window.notificationImage ~= "" then
                new("ImageLabel", {
                    Name = "NotificationImage",
                    Size = UDim2.fromScale(1, 1),
                    ZIndex = 0,
                    Image = window.notificationImage,
                    ImageTransparency = 0.84,
                    ScaleType = Enum.ScaleType.Crop,
                    Parent = entry.root,
                }, { new("UICorner", { CornerRadius = cornerRadius }) })
            end
    
            entry.layout = new("UIListLayout", {
                SortOrder = Enum.SortOrder.LayoutOrder,
                VerticalAlignment = Enum.VerticalAlignment.Center,
                Padding = UDim.new(0, textGap),
            })
    
            entry.copy = new("Frame", {
                AnchorPoint = Vector2.new(0, 0.5),
                Position = UDim2.new(0, padding, 0.5, 0),
                Size = UDim2.fromOffset(math.max(1, self.width - padding - closeSpace), minHeight),
                Parent = entry.root,
            }, { entry.layout })
    
            entry.title = text(entry.copy, {
                text = tostring(config.title or "notification"),
                textSize = 18,
                weight = Enum.FontWeight.Medium,
                order = 1,
            })
    
            if config.text and config.text ~= "" then
                entry.message = text(entry.copy, {
                    text = tostring(config.text),
                    textSize = 18,
                    color = "color.muted",
                    order = 2,
                })
            end
    
            entry.closeButton = new("TextButton", {
                Name = "Dismiss",
                Text = "×",
                TextSize = 19,
                AnchorPoint = Vector2.new(1, 0),
                Position = UDim2.new(1, -6, 0, 5),
                Size = UDim2.fromOffset(26, 26),
                Parent = entry.root,
                themeTag = { TextColor3 = "color.muted" },
            })
    
            function entry:close()
                close(self)
            end
    
            addSignal(entry, entry.closeButton.Activated, function()
                entry:close()
            end)
    
            local function watchText(label)
                label.AutomaticSize = Enum.AutomaticSize.None
                addSignal(entry, label:GetPropertyChangedSignal("Text"), function()
                    if not entry.closed then
                        measure(entry)
                    end
                end)
            end
    
            watchText(entry.title)
            if entry.message then
                watchText(entry.message)
            end
    
            measure(entry)
    
            entry.fade = createVisibilityFade(entry, entry.root, function(amount)
                entry.root.Position = UDim2.new(1, 0, 1, 18 * amount)
            end)
    
            entry.detail = new("NumberValue", { Value = 0, Parent = entry.root })
            addSignal(entry, entry.detail:GetPropertyChangedSignal("Value"), function()
                local transparency = entry.detail.Value
                entry.fade:setTransparency(entry.title, "TextTransparency", transparency)
    
                if entry.message then
                    entry.fade:setTransparency(entry.message, "TextTransparency", transparency)
                end
    
                entry.fade:setTransparency(entry.closeButton, "TextTransparency", transparency)
            end)
    
            entry.blur:update()
            creator.setTheme(entry.root, window:getTheme())
            table.insert(self.entries, entry)
    
            if #self.entries > maximum then
                self.entries[1]:close()
            end
    
            self:layout()
    
            if self.windowVisible then
                present(entry, true)
            else
                entry.fade:capture()
            end
    
            local duration = config.duration == nil and 4.5 or config.duration
            if type(duration) == "number" and duration > 0 then
                entry.timer = task.delay(duration, function()
                    entry.timer = nil
                    entry:close()
                end)
            end
    
            return entry
        end
    
        function stack:clear()
            for _, entry in table.clone(self.entries) do
                entry:close()
            end
        end
    
        function stack:destroy()
            destroyed = true
            local function dispose(entry)
                entry.closed = true
                stopTimer(entry)
                creator.disconnect(entry)
    
                if entry.motion then
                    entry.motion:Cancel()
                end
    
                entry.fade:cancel()
    
                if entry.detailMotion then
                    entry.detailMotion:Cancel()
                end
            end
    
            for _, entry in self.entries do
                dispose(entry)
            end
    
            for entry in self.closing do
                dispose(entry)
            end
    
            table.clear(self.entries)
            table.clear(self.closing)
        end
    
        local function setExpanded(expanded)
            if stack.expanded ~= expanded then
                stack.expanded = expanded
                stack:layout()
            end
        end
    
        addSignal(window, userInputService.InputChanged, function(input)
            if
                input.UserInputType ~= Enum.UserInputType.MouseMovement
                or not stack.windowVisible
                or #stack.entries == 0
            then
                return
            end
    
            local cursor = Vector2.new(input.Position.X, input.Position.Y) - stack.root.AbsolutePosition
            local size = stack.root.AbsoluteSize
            local margin = stack.expanded and 8 or 0
    
            setExpanded(
                cursor.X >= -margin and cursor.X <= size.X + margin and cursor.Y >= -margin and cursor.Y <= size.Y + margin
            )
        end)
    
        addSignal(window, userInputService.WindowFocusReleased, function()
            setExpanded(false)
        end)
    
        return stack
    end
end

-- src\components\rangeSlider
local v8 = Instance.new('ModuleScript', v20)
v8.Name = "rangeSlider"

Modules[v8] = function(script, require)
    local userInputService = game:GetService("UserInputService")
    
    local creator = require(script.Parent.Parent.modules.creator)
    local interaction = require(script.Parent.Parent.modules.interaction)
    local tween = require(script.Parent.Parent.modules.tween)
    local button = require(script.Parent.button)
    local textInput = require(script.Parent.textInput)
    
    local new = creator.new
    local addSignal = creator.addSignal
    local inputTypes = Enum.UserInputType
    
    return function(owner, body, accessory, config)
        local slider = {}
        local interactive = config.input ~= false
        local minimum = config.min or 0
        local maximum = config.max or 100
        local step = config.step or 1
    
        assert(maximum > minimum and step > 0, "Invalid slider range")
    
        slider.track = new(interactive and "TextButton" or "Frame", {
            Name = "Track",
            Text = interactive and "" or nil,
            Selectable = interactive,
            Size = UDim2.new(1, 0, 0, 24),
            BackgroundTransparency = 1,
            Parent = body,
        }, {
            new("UIPadding", {
                PaddingLeft = UDim.new(0, 7),
                PaddingRight = UDim.new(0, 7),
            }),
            new("UIListLayout", { VerticalAlignment = Enum.VerticalAlignment.Center }),
        })
    
        local rail = new("Frame", {
            Name = "Rail",
            Size = UDim2.new(1, 0, 0, 5),
            BackgroundTransparency = 0.3,
            Parent = slider.track,
            themeTag = { BackgroundColor3 = "color.stroke" },
        }, { new("UICorner", { CornerRadius = UDim.new(1, 0) }) })
        local fill = new("Frame", {
            Name = "Fill",
            BackgroundTransparency = 0,
            Parent = rail,
            themeTag = { BackgroundColor3 = "color.accent" },
        }, { new("UICorner", { CornerRadius = UDim.new(1, 0) }) })
        local thumb = new("Frame", {
            Name = "SliderThumb",
            Visible = interactive,
            Size = UDim2.fromOffset(13, 13),
            AnchorPoint = Vector2.new(0.5, 0.5),
            BackgroundTransparency = 0,
            ZIndex = 2,
            Parent = rail,
            themeTag = { BackgroundColor3 = "color.accent" },
        }, { new("UICorner", { CornerRadius = UDim.new(1, 0) }) })
    
        local readout = {
            name = "Readout",
            value = "",
            order = 2,
            size = UDim2.fromOffset(63, 28),
            textSize = 14,
            textXAlignment = Enum.TextXAlignment.Center,
            owner = owner,
        }
    
        if interactive then
            slider.readout = textInput(accessory, readout)
        else
            slider.readout = new("TextLabel", {
                Name = "Readout",
                Size = UDim2.fromOffset(72, 28),
                TextSize = 14,
                TextXAlignment = Enum.TextXAlignment.Right,
                Parent = accessory,
                themeTag = { TextColor3 = "color.muted" },
            })
        end
    
        local fillTween, thumbTween
        function slider:setValue(value, notify)
            value = tonumber(value)
            if not value or value ~= value then
                return false
            end
    
            local bounded = math.clamp(value, minimum, maximum)
            local snapped = minimum + math.round((bounded - minimum) / step) * step
    
            value = bounded == maximum and maximum or math.clamp(snapped, minimum, maximum)
            local first = self.value == nil
            local changed = self.value ~= value
    
            self.value = value
            local fraction = (value - minimum) / (maximum - minimum)
            self.readout.Text = interactive and string.format("%g", value) or string.format("%g%%", fraction * 100)
            local fillSize = UDim2.fromScale(fraction, 1)
            local thumbPosition = UDim2.fromScale(fraction, 0.5)
    
            if first then
                fill.Size = fillSize
                thumb.Position = thumbPosition
            elseif changed then
                if fillTween then
                    fillTween:Cancel()
                    if thumbTween then
                        thumbTween:Cancel()
                    end
                end
    
                fillTween = tween.play(fill, { Size = fillSize }, "resize")
                if interactive then
                    thumbTween = tween.play(thumb, { Position = thumbPosition }, "resize")
                end
            end
    
            if changed and notify ~= false and config.changed then
                config.changed(value)
            end
    
            return true
        end
    
        if not slider:setValue(config.value or minimum, false) then
            slider:setValue(minimum, false)
        end
    
        if not interactive then
            return slider
        end
    
        addSignal(owner, slider.readout.Focused, function()
            slider.readout.CursorPosition = #slider.readout.Text + 1
            slider.readout.SelectionStart = 1
        end)
    
        addSignal(owner, slider.readout.FocusLost, function()
            if not slider:setValue(slider.readout.Text) then
                slider.readout.Text = string.format("%g", slider.value)
            end
        end)
    
        local function stepButton(name, text, order, direction)
            button(owner, accessory, {
                name = name,
                text = text,
                order = order,
                style = "outline",
                size = UDim2.fromOffset(28, 28),
                activate = function()
                    slider:setValue(slider.value + direction * step)
                end,
            })
        end
    
        stepButton("Decrease", "-", 1, -1)
        stepButton("Increase", "+", 3, 1)
    
        local drag
        local hovered = false
        local railTween
    
        local function updateRail()
            if railTween then
                railTween:Cancel()
            end
    
            railTween = tween.play(rail, {
                BackgroundTransparency = drag and 0 or (hovered and 0.12 or 0.3),
            }, "hover")
        end
    
        local function stopDrag()
            if drag then
                drag = nil
                updateRail()
            end
        end
    
        interaction.bindHover(owner, slider.track, function(active)
            hovered = active
            updateRail()
        end)
    
        local function setFromPosition(x)
            local width = rail.AbsoluteSize.X
            if width > 0 then
                local fraction = (x - rail.AbsolutePosition.X) / width
                slider:setValue(minimum + math.clamp(fraction, 0, 1) * (maximum - minimum))
            end
        end
    
        addSignal(owner, slider.track.InputBegan, function(input)
            if not drag and (input.UserInputType == inputTypes.MouseButton1 or input.UserInputType == inputTypes.Touch) then
                drag = input
                updateRail()
                setFromPosition(input.Position.X)
            end
        end)
    
        addSignal(owner, userInputService.InputChanged, function(input)
            if
                drag
                and (
                    input == drag
                    or (drag.UserInputType == inputTypes.MouseButton1 and input.UserInputType == inputTypes.MouseMovement)
                )
            then
                setFromPosition(input.Position.X)
            end
        end)
    
        addSignal(owner, userInputService.InputEnded, function(input)
            if
                drag
                and (
                    input == drag
                    or (drag.UserInputType == inputTypes.MouseButton1 and input.UserInputType == inputTypes.MouseButton1)
                )
            then
                stopDrag()
            end
        end)
    
        addSignal(owner, userInputService.WindowFocusReleased, stopDrag)
    
        return slider
    end
end

-- src\components\resizeHandles
local v9 = Instance.new('ModuleScript', v20)
v9.Name = "resizeHandles"

Modules[v9] = function(script, require)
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
end

-- src\components\search
local v10 = Instance.new('ModuleScript', v20)
v10.Name = "search"

Modules[v10] = function(script, require)
    local userInputService = game:GetService("UserInputService")
    
    local creator = require(script.Parent.Parent.modules.creator)
    local searchIndex = require(script.Parent.Parent.modules.searchIndex)
    local bindScrollbar = require(script.Parent.Parent.modules.scrollbar)
    local text = require(script.Parent.text)
    local tween = require(script.Parent.Parent.modules.tween)
    local createBackgroundBlur = require(script.Parent.Parent.modules.backgroundBlur)
    local createVisibilityFade = require(script.Parent.Parent.modules.visibilityFade)
    
    local new = creator.new
    local addSignal = creator.addSignal
    
    return function(window)
        local search = { entries = {}, rows = { connections = {} }, opened = false }
        search.root = new("Frame", {
            Name = "SearchOverlay",
            Size = UDim2.fromScale(1, 1),
            Visible = false,
            ClipsDescendants = true,
            ZIndex = 12,
            Parent = window.surface,
        })
    
        local backdropCorner = new("UICorner", { CornerRadius = window.corner.CornerRadius })
        local backdropBlur = createBackgroundBlur(window, "Light", nil, { Color = "search.backdropBlurColor" })
    
        new("TextButton", {
            Name = "Backdrop",
            Text = "",
            Size = UDim2.fromScale(1, 1),
            Active = true,
            Selectable = false,
            Parent = search.root,
            themeTag = { BackgroundColor3 = "search.backdrop", BackgroundTransparency = "search.backdropTransparency" },
        }, { backdropCorner, backdropBlur.instance })
        local layoutScale = new("UIScale")
        local panelHolder = new("Frame", {
            Name = "SearchPanelHolder",
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5),
            ZIndex = 2,
            Parent = search.root,
        }, { layoutScale })
        local motionScale = new("UIScale", { Scale = 0.96 })
        local blur = createBackgroundBlur(window, "Medium", "search.transparency")
    
        search.panel = new("TextButton", {
            Name = "CommandSearch",
            BackgroundTransparency = 0,
            Text = "",
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromScale(1, 1),
            Selectable = false,
            Parent = panelHolder,
            themeTag = {
                BackgroundColor3 = "surface.search",
            },
        }, {
            motionScale,
            blur.instance,
            new("UICorner", { CornerRadius = UDim.new(0, 16) }),
            new("UIShadow", {
                BlurRadius = UDim.new(0, 24),
                Offset = UDim2.fromOffset(0, 8),
                Spread = UDim2.fromOffset(4, 3),
                ZIndex = -1,
                themeTag = { Color = "search.shadow", Transparency = "search.shadowTransparency" },
            }),
            new("UIStroke", { themeTag = { Color = "color.stroke", Transparency = "search.strokeTransparency" } }),
        })
    
        local queryBar = new("Frame", {
            Name = "QueryBar",
            Position = UDim2.fromOffset(12, 12),
            Size = UDim2.new(1, -24, 0, 40),
            Parent = search.panel,
            themeTag = { BackgroundColor3 = "search.query", BackgroundTransparency = "search.queryTransparency" },
        }, { new("UICorner", { CornerRadius = UDim.new(0, 8) }) })
        new("Frame", {
            Position = UDim2.new(0, 13, 0.5, -7),
            Size = UDim2.fromOffset(12, 12),
            Parent = queryBar,
        }, {
            new("UICorner", { CornerRadius = UDim.new(1, 0) }),
            new("UIStroke", { Thickness = 1.5, themeTag = { Color = "color.muted" } }),
        })
    
        new("Frame", {
            Position = UDim2.new(0, 23, 0.5, 3),
            Size = UDim2.fromOffset(6, 2),
            Rotation = 45,
            Parent = queryBar,
            themeTag = { BackgroundColor3 = "color.muted", BackgroundTransparency = "search.opaqueTransparency" },
        })
    
        search.input = new("TextBox", {
            Name = "SearchInput",
            Text = "",
            PlaceholderText = "Search by name or flag",
            TextSize = 16,
            TextXAlignment = Enum.TextXAlignment.Left,
            Position = UDim2.fromOffset(38, 0),
            Size = UDim2.new(1, -49, 1, 0),
            Parent = queryBar,
            themeTag = {
                BackgroundTransparency = "search.hiddenTransparency",
                TextColor3 = "color.text",
                PlaceholderColor3 = "color.muted",
            },
        })
    
        search.list = new("ScrollingFrame", {
            Name = "SearchResults",
            Position = UDim2.fromOffset(12, 60),
            Size = UDim2.new(1, -24, 1, -72),
            CanvasSize = UDim2.fromOffset(0, 0),
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            Active = true,
            Parent = search.panel,
            themeTag = { ScrollBarImageColor3 = "color.muted" },
        }, {
            new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 4) }),
        })
    
        bindScrollbar(search.list)
        local fade = createVisibilityFade(window, search.root, function(amount)
            blur:setVisible(amount < 1)
    
            motionScale.Scale = 1 - amount * 0.04
        end)
    
        local animation, blurAnimation
    
        local function cancelAnimations()
            if animation then
                animation:Cancel()
                animation = nil
            end
    
            if blurAnimation then
                blurAnimation:Cancel()
                blurAnimation = nil
            end
        end
    
        local function choose(option)
            if search.opened and window:jumpToOption(option.flag) then
                searchIndex.record(window.library, option.flag)
                window.library:_notifySearchHistoryChanged(option)
                window.preferencesChanged:Fire()
                search:setOpen(false)
            end
        end
    
        local function addResult(option, order)
            local row = new("TextButton", {
                Name = "Result",
                Text = "",
                LayoutOrder = order,
                Size = UDim2.new(1, -4, 0, 48),
                Parent = search.list,
                themeTag = { BackgroundColor3 = "search.highlight" },
            }, {
                new("UICorner", { CornerRadius = UDim.new(0, 7) }),
                new("UIPadding", { PaddingLeft = UDim.new(0, 9), PaddingTop = UDim.new(0, 4) }),
                new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder }),
            })
    
            local label = text(row, { text = option.name .. "  \u{00B7}  " .. option.flag, textSize = 14, order = 1 })
            local path = text(
                row,
                { text = "Found in " .. searchIndex.path(option), textSize = 12, color = "color.muted", order = 2 }
            )
            label.TextWrapped = false
            path.TextWrapped = false
            label.TextTruncate = Enum.TextTruncate.AtEnd
            path.TextTruncate = Enum.TextTruncate.AtEnd
            addSignal(search.rows, row.Activated, function()
                choose(option)
            end)
    
            addSignal(search.rows, row.MouseEnter, function()
                search:setSelected(table.find(search.entries, option))
            end)
    
            table.insert(search.entries, option)
            table.insert(search.buttons, row)
        end
    
        function search:setSelected(index)
            if not index or #self.entries == 0 then
                return
            end
    
            self.selected = math.clamp(index, 1, #self.entries)
            local theme = window:getTheme()
    
            for i, row in self.buttons do
                local transparency = i == self.selected and theme["search.highlightTransparency"]
                    or theme["search.hiddenTransparency"]
                fade:setTransparency(row, "BackgroundTransparency", transparency)
            end
        end
    
        function search:applyTheme(theme)
            self:setSelected(self.selected)
            if backdropBlur.instance and not blurAnimation then
                backdropBlur.instance.Transparency = self.opened and theme["search.backdropBlurTransparency"]
                    or theme["search.hiddenTransparency"]
            end
        end
    
        function search:refresh()
            if not self.opened then
                return
            end
    
            creator.disconnect(self.rows)
            for _, item in self.list:GetChildren() do
                if item:IsA("GuiObject") then
                    item:Destroy()
                end
            end
    
            self.entries, self.buttons = {}, {}
            self.selected = nil
            self.list.CanvasPosition = Vector2.zero
            local history, results = searchIndex.getResults(window.library, window, self.input.Text)
            local order = 0
    
            local function group(title, options)
                if #options == 0 then
                    return
                end
    
                order += 1
                text(self.list, { text = title, textSize = 12, color = "color.muted", order = order })
    
                for _, option in options do
                    order += 1
                    addResult(option, order)
                end
            end
    
            group("recent", history)
            group(self.input.Text:match("%S") and "results" or "suggested", results)
    
            if #self.entries == 0 then
                text(self.list, { text = "No matching controls", textSize = 14, color = "color.muted" })
            end
    
            creator.setTheme(self.list, window:getTheme())
            self:setSelected(1)
    
            if animation then
                fade:capture()
            end
        end
    
        function search:resize(size, scale)
            layoutScale.Scale = scale
            panelHolder.Size =
                UDim2.fromOffset(math.clamp(size.X / scale - 24, 1, 520), math.clamp(size.Y / scale - 32, 1, 390))
        end
    
        function search:setOpen(open)
            if window.destroyed or open == self.opened then
                return
            end
    
            self.opened = open
            if open and window.keyCapture then
                window.keyCapture:cancelCapture()
            end
    
            cancelAnimations()
    
            self.panel.Interactable = open
            if open then
                self.input.Text = ""
                self:refresh()
                task.defer(function()
                    if self.opened and not window.destroyed then
                        self.input:CaptureFocus()
                    end
                end)
            else
                self.input:ReleaseFocus()
            end
    
            fade:capture()
            self.root.Visible = true
            local preset = open and "show" or "hide"
    
            if backdropBlur.instance then
                local theme = window:getTheme()
                local transparency = open and theme["search.backdropBlurTransparency"] or theme["search.hiddenTransparency"]
    
                if open then
                    backdropBlur:setVisible(true)
                end
    
                local blurMotion = tween.play(backdropBlur.instance, { Transparency = transparency }, preset)
                blurAnimation = blurMotion
                blurMotion.Completed:Once(function(state)
                    if state == Enum.PlaybackState.Completed and blurAnimation == blurMotion then
                        blurAnimation = nil
                        if self.opened then
                            backdropBlur.instance.Transparency = window:getTheme()["search.backdropBlurTransparency"]
                        else
                            backdropBlur:setVisible(false)
                        end
                    end
                end)
            end
    
            local motion = tween.play(fade.amount, { Value = open and 0 or 1 }, preset)
            animation = motion
            motion.Completed:Once(function(state)
                if state == Enum.PlaybackState.Completed and animation == motion then
                    animation = nil
                    self.root.Visible = self.opened
                    fade:reset()
                end
            end)
        end
    
        function search:handleKey(key)
            if key == Enum.KeyCode.Escape then
                self:setOpen(false)
            elseif key == Enum.KeyCode.Down or key == Enum.KeyCode.Up then
                local direction = key == Enum.KeyCode.Down and 1 or -1
                self:setSelected((self.selected or 1) + direction)
                local row = self.selected and self.buttons[self.selected]
    
                if row then
                    local delta = row.AbsolutePosition.Y - self.list.AbsolutePosition.Y
                    local height = self.list.AbsoluteWindowSize.Y
                    local extra = delta < 0 and delta or math.max(0, delta + row.AbsoluteSize.Y - height)
    
                    self.list.CanvasPosition += Vector2.new(0, extra)
                end
            end
        end
    
        function search:destroy()
            self.opened = false
            creator.disconnect(self.rows)
            cancelAnimations()
        end
    
        addSignal(window, window.corner:GetPropertyChangedSignal("CornerRadius"), function()
            backdropCorner.CornerRadius = window.corner.CornerRadius
        end)
    
        addSignal(window, userInputService.InputBegan, function(input)
            local kind = input.UserInputType
            if not search.opened or (kind ~= Enum.UserInputType.MouseButton1 and kind ~= Enum.UserInputType.Touch) then
                return
            end
    
            local position = search.panel.AbsolutePosition
            local size = search.panel.AbsoluteSize
            local x, y = input.Position.X - position.X, input.Position.Y - position.Y
    
            if x < 0 or y < 0 or x >= size.X or y >= size.Y then
                search:setOpen(false)
            end
        end)
    
        addSignal(window, search.input:GetPropertyChangedSignal("Text"), function()
            search:refresh()
        end)
    
        addSignal(window, search.input.FocusLost, function(enterPressed)
            if search.opened and enterPressed and search.selected then
                choose(search.entries[search.selected])
            end
        end)
    
        return search
    end
end

-- src\components\snapPreview
local v11 = Instance.new('ModuleScript', v20)
v11.Name = "snapPreview"

Modules[v11] = function(script, require)
    local creator = require(script.Parent.Parent.modules.creator)
    local snapLayout = require(script.Parent.Parent.modules.snapLayout)
    local tween = require(script.Parent.Parent.modules.tween)
    
    local new = creator.new
    local addSignal = creator.addSignal
    
    return function(window)
        local preview = {}
        local corner = new("UICorner", { CornerRadius = window.corner.CornerRadius })
        local outline = new("UIStroke", {
            ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
            Thickness = 1,
            Transparency = 0.5,
            themeTag = { Color = "snap.preview" },
        })
    
        preview.root = new("Frame", {
            Name = "SnapPreview",
            BackgroundTransparency = 0.85,
            Visible = false,
            Active = false,
            ZIndex = window.card.ZIndex + 1,
            Parent = window.gui,
            themeTag = { BackgroundColor3 = "snap.preview" },
        }, {
            corner,
            outline,
        })
    
        addSignal(window, window.corner:GetPropertyChangedSignal("CornerRadius"), function()
            corner.CornerRadius = window.corner.CornerRadius
        end)
    
        local frameTween
        local outlineTween
        local lastPointer = Vector2.zero
    
        function preview:setTarget(edge, pointer, floating)
            if pointer then
                lastPointer = pointer
            end
    
            local mode = edge or (floating and "floating")
            if mode == self.mode then
                if floating then
                    self.root.Position = floating.position
                    self.root.Size = floating.size
                end
    
                return
            end
    
            self.mode = mode
            if frameTween then
                frameTween:Cancel()
            end
    
            if outlineTween then
                outlineTween:Cancel()
            end
    
            local pointerPosition = UDim2.fromOffset(lastPointer.X, lastPointer.Y)
            local region = snapLayout.getRegion(edge)
    
            if not region and not floating then
                local fade = tween.play(self.root, {
                    Position = pointerPosition,
                    Size = UDim2.fromOffset(0, 0),
                    BackgroundTransparency = 1,
                }, "snap")
                frameTween = fade
                outlineTween = tween.play(outline, { Transparency = 1 }, "snap")
                fade.Completed:Once(function(state)
                    if state == Enum.PlaybackState.Completed and frameTween == fade and not self.mode then
                        self.root.Visible = false
                        self.root.BackgroundTransparency = 0.85
                        outline.Transparency = 0.5
                    end
                end)
    
                return
            end
    
            self.root.BackgroundTransparency = 0.85
            outline.Transparency = 0.5
            self.root.Visible = true
            outlineTween = nil
    
            if floating then
                self.root.Position = floating.position
                self.root.Size = floating.size
                frameTween = nil
            else
                self.root.Position = pointerPosition
                self.root.Size = UDim2.fromOffset(0, 0)
                frameTween = tween.play(self.root, { Position = region.position, Size = region.size }, "snap")
            end
        end
    
        return preview
    end
end

-- src\components\splash
local v12 = Instance.new('ModuleScript', v20)
v12.Name = "splash"

Modules[v12] = function(script, require)
    local creator = require(script.Parent.Parent.modules.creator)
    local createSplashLayout = require(script.Parent.splashLayout)
    
    local new = creator.new
    
    return function(window, parent, config, onFinished)
        local steps = config.loadSteps
        local screen, status = createSplashLayout(parent, window.library, {
            window = window,
            name = "VineUISplash",
            title = config.title,
            theme = window:getTheme(),
            displayOrder = window.gui.DisplayOrder + 1,
            splashImage = window.splashImage,
        }, function(content, font)
            return new("TextLabel", {
                Name = "LoadingStatus",
                AnchorPoint = Vector2.new(1, 0),
                Position = UDim2.fromScale(1, 0),
                Size = UDim2.fromScale(0.46, 1),
                FontFace = font,
                Text = "",
                themeTag = { TextColor3 = "color.text" },
                TextSize = 19,
                TextWrapped = true,
                TextXAlignment = Enum.TextXAlignment.Right,
                Parent = content,
            })
        end)
    
        local currentStep
        local dots = { ".", "..", "...", ".." }
    
        task.spawn(function()
            local index = 1
            while screen.Parent do
                if currentStep then
                    status.Text = currentStep .. dots[index]
                    index = index % #dots + 1
                else
                    index = 1
                end
    
                task.wait(0.25)
            end
        end)
    
        task.defer(function()
            local success = true
            for index, step in ipairs(steps) do
                if not screen.Parent then
                    return
                end
    
                local label = tostring(step[1] or ""):gsub("%s+$", ""):gsub("%.+$", "")
                currentStep = index < #steps and label or nil
                status.Text = currentStep and (label .. ".") or label
    
                if step[2] ~= nil then
                    local ok, result = window.library:safeCallback("loadSteps[" .. index .. "]", step[2])
                    if not screen.Parent then
                        return
                    end
    
                    if not ok or result == false then
                        currentStep = nil
                        status.Text = "Loading failed"
                        success = false
                        break
                    end
                end
            end
    
            task.wait(1)
            if screen.Parent then
                screen:Destroy()
                onFinished(success)
            end
        end)
    
        return screen
    end
end

-- src\components\splashLayout
local v13 = Instance.new('ModuleScript', v20)
v13.Name = "splashLayout"

Modules[v13] = function(script, require)
    local creator = require(script.Parent.Parent.modules.creator)
    local createBackgroundBlur = require(script.Parent.Parent.modules.backgroundBlur)
    
    local new = creator.new
    local width, height = 800, 180
    local radius = UDim.new(0, 20)
    local font = Font.new("rbxasset://fonts/families/Michroma.json")
    
    return function(parent, library, config, buildContent)
        local screen = new("ScreenGui", {
            Name = config.name,
            DisplayOrder = config.displayOrder,
            ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets,
        })
    
        local wrapper = new("Frame", {
            Name = "SplashWrapper",
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromOffset(width, height),
            Parent = screen,
            themeTag = { BackgroundColor3 = "surface.splash" },
        })
    
        local image = if config.splashImage == nil then "rbxassetid://77365083344324" else config.splashImage or ""
        local background = new("ImageLabel", {
            Name = "Background",
            Image = image,
            Size = UDim2.fromScale(1, 1),
            ZIndex = 0,
            Parent = wrapper,
        }, { new("UICorner", { CornerRadius = radius }) })
    
        local scale = new("UIScale")
        local blur = createBackgroundBlur(config.window, "Heavy", image == "" and "surface.transparency" or nil)
        local transparent = image ~= "" or (not config.window and blur.instance)
    
        blur:setVisible(true)
    
        local card = new("Frame", {
            Name = "Splash",
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromOffset(width, height),
            Parent = background,
            themeTag = {
                BackgroundColor3 = "surface.splash",
                BackgroundTransparency = transparent and "surface.transparency" or 0,
            },
        }, {
            new("UICorner", { CornerRadius = radius }),
            blur.instance,
            new("UIStroke", { Transparency = 0.85 }),
            scale,
            new("UIShadow", {
                BlurRadius = UDim.new(0, 20),
                Inset = true,
                Transparency = 0.85,
            }),
        })
    
        local content = new("Frame", {
            Name = "Content",
            Size = UDim2.fromScale(1, 1),
            Parent = card,
        }, {
            new("UIPadding", {
                PaddingLeft = UDim.new(0, 30),
                PaddingRight = UDim.new(0, 30),
                PaddingTop = UDim.new(0, 30),
                PaddingBottom = UDim.new(0, 30),
            }),
        })
    
        new("TextLabel", {
            Name = "Edition",
            Size = UDim2.fromScale(0.52, 1),
            FontFace = font,
            LineHeight = 0.8,
            RichText = true,
            Text = config.title or ("<b>VineUI %s</b>\nFree Edition"):format(library.version),
            themeTag = { TextColor3 = "color.text" },
            TextSize = 35,
            TextTransparency = 0.2,
            TextWrapped = true,
            Parent = content,
        })
    
        local control = buildContent(content, font)
    
        local function resize()
            local viewport = screen.AbsoluteSize
            if viewport.X > 0 and viewport.Y > 0 then
                local factor = math.min(1, viewport.X * 0.94 / width, viewport.Y * 0.88 / height)
                wrapper.Size = UDim2.fromOffset(width * factor, height * factor)
                scale.Scale = factor
            end
        end
    
        blur:update()
        creator.setTheme(screen, config.theme)
        screen.Parent = parent
        screen:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize)
        resize()
    
        return screen, control
    end
end

-- src\components\statusBar
local v14 = Instance.new('ModuleScript', v20)
v14.Name = "statusBar"

Modules[v14] = function(script, require)
    local creator = require(script.Parent.Parent.modules.creator)
    local button = require(script.Parent.button)
    
    local new = creator.new
    
    local states = {
        running = Color3.fromHex("2AC36B"),
        idle = Color3.fromHex("E9B542"),
        error = Color3.fromHex("F0545F"),
    }
    
    local snapNames = {
        top = "maximized",
        left = "left half",
        right = "right half",
        topLeft = "top left",
        topRight = "top right",
        bottomLeft = "bottom left",
        bottomRight = "bottom right",
    }
    
    local function circle(size, position, color, parent)
        return new("Frame", {
            Size = UDim2.fromOffset(size, size),
            Position = position,
            AnchorPoint = Vector2.new(0.5, 0.5),
            BackgroundTransparency = 0,
            Parent = parent,
            themeTag = { BackgroundColor3 = color },
        }, { new("UICorner", { CornerRadius = UDim.new(1, 0) }) })
    end
    
    return function(window, parent, height)
        local statusBar = {}
        statusBar.padding = new("UIPadding", {
            PaddingBottom = UDim.new(0, 5),
            PaddingLeft = UDim.new(0, 26),
            PaddingRight = UDim.new(0, 26),
        })
    
        statusBar.root = new("Frame", {
            Name = "StatusBar",
            LayoutOrder = 3,
            Size = UDim2.new(1, 0, 0, height),
            Parent = parent,
        }, {
            statusBar.padding,
        })
    
        local row = new("Frame", {
            Name = "StatusItems",
            Size = UDim2.fromScale(1, 1),
            Parent = statusBar.root,
        }, {
            new("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 6) }),
            new("UIListLayout", {
                FillDirection = Enum.FillDirection.Horizontal,
                VerticalAlignment = Enum.VerticalAlignment.Center,
                SortOrder = Enum.SortOrder.LayoutOrder,
                Padding = UDim.new(0, 8),
            }),
        })
    
        local function field(name, width, order, color)
            return new("TextLabel", {
                Name = name,
                LayoutOrder = order,
                Size = UDim2.fromOffset(width, 24),
                TextSize = 14,
                TextTruncate = Enum.TextTruncate.AtEnd,
                Parent = row,
                themeTag = { TextColor3 = color or "color.muted" },
            })
        end
    
        statusBar.dot = new("Frame", {
            Name = "StatusDot",
            LayoutOrder = 1,
            Size = UDim2.fromOffset(7, 7),
            BackgroundTransparency = 0,
            Parent = row,
            BackgroundColor3 = states.idle,
        }, { new("UICorner", { CornerRadius = UDim.new(1, 0) }) })
        statusBar.message = field("Status", 0, 2, "color.text")
        new("UIFlexItem", { FlexMode = Enum.UIFlexMode.Grow, Parent = statusBar.message })
        statusBar.mode = field("WindowMode", 88, 3)
        statusBar.dimensions = field("Dimensions", 90, 4)
        statusBar.scale = field("ContentScale", 48, 5)
    
        statusBar.theme = button(window, row, {
            name = "SwitchTheme",
            text = "",
            size = UDim2.fromOffset(28, 24),
            order = 6,
            style = "theme",
            activate = function()
                window:setTheme(window.themeName == "dark" and "light" or "dark")
            end,
        })
    
        new("UIListLayout", {
            HorizontalAlignment = Enum.HorizontalAlignment.Center,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            Parent = statusBar.theme,
        })
    
        statusBar.sun = new("Frame", {
            Name = "SunIcon",
            Size = UDim2.fromOffset(16, 16),
            Parent = statusBar.theme,
        })
    
        circle(6, UDim2.fromScale(0.5, 0.5), "color.glyph", statusBar.sun)
        for ray = 0, 7 do
            local angle = ray * math.pi / 4
            new("Frame", {
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.fromOffset(8 + math.round(math.sin(angle) * 5.5), 8 - math.round(math.cos(angle) * 5.5)),
                Size = UDim2.fromOffset(1, 3),
                Rotation = ray * 45,
                BackgroundTransparency = 0,
                Parent = statusBar.sun,
                themeTag = { BackgroundColor3 = "color.glyph" },
            }, { new("UICorner", { CornerRadius = UDim.new(1, 0) }) })
        end
    
        statusBar.moon = new("Frame", {
            Name = "MoonIcon",
            Size = UDim2.fromOffset(16, 16),
            Parent = statusBar.theme,
        })
    
        for row = 0, 21 do
            local y = 3 + (row + 0.5) / 2
            local outer = math.sqrt(math.max(0, 5.5 ^ 2 - (y - 8.5) ^ 2))
            local left, right = 7.5 - outer, 7.5 + outer
            local cut = 5.4 ^ 2 - (y - 6) ^ 2
    
            if cut > 0 then
                right = math.min(right, 10 - math.sqrt(cut))
            end
    
            if right > left then
                new("Frame", {
                    Position = UDim2.fromScale(left / 16, (y - 0.25) / 16),
                    Size = UDim2.fromScale((right - left) / 16, 0.5 / 16),
                    BackgroundTransparency = 0,
                    Parent = statusBar.moon,
                    themeTag = { BackgroundColor3 = "color.glyph" },
                })
            end
        end
    
        local function updateMessage()
            local text = statusBar.messageText or ""
            if statusBar.state == "error" and statusBar.failedAction ~= "" then
                local separator = text ~= "" and " - " or ""
                text = text .. separator .. "failed to " .. statusBar.failedAction
            end
    
            statusBar.message.Text = text
        end
    
        function statusBar:setMessage(message)
            self.messageText = message
            updateMessage()
        end
    
        function statusBar:setState(state, failedAction)
            local color = states[state]
            if not color then
                return false
            end
    
            self.state = state
            self.failedAction = state == "error" and tostring(failedAction or "") or ""
            self.dot.BackgroundColor3 = color
            updateMessage()
            return true
        end
    
        function statusBar:setMode(edge)
            self.mode.Text = snapNames[edge] or "floating"
        end
    
        function statusBar:setSize(size, scale)
            self.dimensions.Text = ("%d × %d"):format(math.round(size.X), math.round(size.Y))
            self.scale.Text = ("%d%%"):format(math.round(scale * 100))
        end
    
        function statusBar:setTheme(name)
            self.sun.Visible = name == "light"
            self.moon.Visible = name == "dark"
        end
    
        statusBar:setState("idle")
        statusBar:setMessage("")
        statusBar:setMode(nil)
        return statusBar
    end
end

-- src\components\switch
local v15 = Instance.new('ModuleScript', v20)
v15.Name = "switch"

Modules[v15] = function(script, require)
    local creator = require(script.Parent.Parent.modules.creator)
    local tween = require(script.Parent.Parent.modules.tween)
    
    local new = creator.new
    
    return function(parent, config)
        local switch = {}
        local width = 48
        local height = 26
        local radius = new("UICorner", { CornerRadius = UDim.new(1, 0) })
    
        switch.root = new("Frame", {
            Name = config.name or "Toggle",
            Parent = parent,
            Size = UDim2.fromOffset(width, height),
            BackgroundTransparency = 0,
            themeTag = { BackgroundColor3 = "switch.off" },
        }, { radius })
        local fill = new("Frame", {
            Name = "OnTrack",
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            Parent = switch.root,
            themeTag = { BackgroundColor3 = "color.accent" },
        }, { new("UICorner", { CornerRadius = UDim.new(1, 0) }) })
        local thumb = new("Frame", {
            Name = "SwitchThumb",
            Size = UDim2.fromOffset(20, 20),
            AnchorPoint = Vector2.new(0.5, 0.5),
            BackgroundTransparency = 0,
            ZIndex = 2,
            Parent = switch.root,
            themeTag = { BackgroundColor3 = "switch.thumb" },
        }, { new("UICorner", { CornerRadius = UDim.new(1, 0) }) })
    
        local fillTween, thumbTween, hoverTween
        local pressed = false
    
        local function thumbSize()
            return UDim2.fromOffset(pressed and 24 or 20, 20)
        end
    
        function switch:setPressed(active)
            pressed = active
            if thumbTween and thumbTween.PlaybackState == Enum.PlaybackState.Playing then
                return
            end
    
            if hoverTween then
                hoverTween:Cancel()
            end
    
            hoverTween = tween.play(thumb, { Size = thumbSize() }, "hover")
        end
    
        function switch:setValue(value, notify)
            value = value == true
            if self.value == value then
                return
            end
    
            local first = self.value == nil
            self.value = value
            local position = UDim2.new(0, value and width - 13 or 13, 0.5, 0)
            local transparency = value and 0 or 1
    
            if first then
                thumb.Position = position
                fill.BackgroundTransparency = transparency
            else
                if fillTween then
                    fillTween:Cancel()
                    thumbTween:Cancel()
                end
    
                fillTween = tween.play(fill, { BackgroundTransparency = transparency }, "toggleColor")
                if hoverTween then
                    hoverTween:Cancel()
                end
    
                local stretch = tween.play(thumb, {
                    Position = thumb.Position:Lerp(position, 0.45),
                    Size = UDim2.fromOffset(26, 20),
                }, "toggleStretch")
                thumbTween = stretch
                stretch.Completed:Once(function(state)
                    if state ~= Enum.PlaybackState.Completed or thumbTween ~= stretch or not thumb.Parent then
                        return
                    end
    
                    local size = thumbSize()
                    local settle = tween.play(thumb, { Position = position, Size = size }, "toggleSettle")
    
                    thumbTween = settle
                    settle.Completed:Once(function(result)
                        if
                            result == Enum.PlaybackState.Completed
                            and thumbTween == settle
                            and thumb.Parent
                            and size ~= thumbSize()
                        then
                            self:setPressed(pressed)
                        end
                    end)
                end)
            end
    
            if notify ~= false and config.changed then
                config.changed(value)
            end
        end
    
        switch:setValue(config.value, false)
        return switch
    end
end

-- src\components\tab
local v16 = Instance.new('ModuleScript', v20)
v16.Name = "tab"

Modules[v16] = function(script, require)
    local creator = require(script.Parent.Parent.modules.creator)
    local elements = require(script.Parent.Parent.elements)
    local bindScrollbar = require(script.Parent.Parent.modules.scrollbar)
    local tween = require(script.Parent.Parent.modules.tween)
    local createVisibilityFade = require(script.Parent.Parent.modules.visibilityFade)
    
    local new = creator.new
    
    local function controls(window, owner, parent, logicalParent)
        local container = { root = parent, order = 0, parent = logicalParent }
    
        local function orderedConfig(self, config)
            self.order += 1
            local values = table.clone(config or {})
            values.order = self.order
            values.owner = owner
            local context = tostring(values.flag or values.title or values.name or values.text or "control")
    
            for _, name in { "onClick", "onChange", "onPress" } do
                local callback = values[name]
                if type(callback) == "function" then
                    values[name] = function(...)
                        window.library:safeCallback(context .. "." .. name, callback, ...)
                    end
                end
            end
    
            return values
        end
    
        local function options(self, flag, config)
            if type(flag) == "table" then
                config = flag
                flag = config.flag
            end
    
            if flag ~= nil then
                assert(type(flag) == "string" and flag:match("%S"), "Option flag must be a non-empty string")
                assert(not window.library.options[flag], "Duplicate option flag: " .. flag)
            end
    
            return orderedConfig(self, config), flag
        end
    
        local function register(self, flag, config, element)
            if element.value == nil then
                flag = nil
            end
    
            element.flag = flag
            element.save = config.save ~= false
            element.name = tostring(config.title or config.name or config.text or flag or element.root.Name)
            element.parent = self
            element.tab = owner.tab
            element.window = window
    
            if flag then
                owner.flags[flag] = element
                window.library.options[flag] = element
                local setValue = element.setValue
    
                function element:setValue(value, notify)
                    local previous = self.value
                    local result = table.pack(setValue(self, value, notify))
    
                    if notify ~= false and self.value ~= previous and window.library.options[flag] == self then
                        window.library:_notifyOptionChanged(flag, self)
                    end
    
                    return table.unpack(result, 1, result.n)
                end
    
                window.search:refresh()
            end
        end
    
        local function style(root)
            creator.setTheme(root, window:getTheme())
        end
    
        function container:addSection(config)
            config = orderedConfig(self, config)
            local card = elements.card(parent, config)
            local section = controls(window, owner, card, self)
    
            section.title = config.title or config.name
            if config.title then
                section:addLabel({
                    text = config.title,
                    textSize = 18,
                    weight = config.titleWeight or Enum.FontWeight.Medium,
                })
            end
    
            style(card)
            return section
        end
    
        function container:addLabel(config)
            config = orderedConfig(self, config)
            local label = elements.label(parent, config)
            style(label.root)
            return label.label
        end
    
        function container:addDivider(config)
            local divider = elements.divider(parent, orderedConfig(self, config))
            style(divider)
            return divider
        end
    
        function container:addParagraph(config)
            local paragraph = elements.paragraph(parent, orderedConfig(self, config))
            style(paragraph.root)
            return paragraph
        end
    
        function container:addButton(config, legacyConfig)
            if type(config) == "string" then
                config = legacyConfig
            end
    
            config = orderedConfig(self, config)
            config.style = config.style or "outline"
            config.activate = config.onClick or function() end
            local button = elements.button(owner, parent, config)
            style(button.root)
            return button.button
        end
    
        function container:addColumns(config)
            config = orderedConfig(self, config)
            local columns = elements.columns(window, parent, config)
            local result = {}
    
            for index, column in columns do
                result[index] = controls(window, owner, column, self)
            end
    
            return table.unpack(result)
        end
    
        function container:addMetric(config)
            local element = elements.metric(parent, orderedConfig(self, config))
            style(element.root)
            return element
        end
    
        function container:addBarChart(config)
            local element = elements.barChart(window, parent, orderedConfig(self, config))
            style(element.root)
            return element
        end
    
        function container:addDataTable(config)
            local element = elements.dataTable(window, parent, orderedConfig(self, config))
            style(element.root)
            return element
        end
    
        function container:addToggle(flag, config)
            config, flag = options(self, flag, config)
            config.changed = config.onChange
            local toggle = elements.toggle(owner, parent, config)
            style(toggle.root)
            register(self, flag, config, toggle)
            return toggle
        end
    
        function container:addSlider(flag, config)
            config, flag = options(self, flag, config)
            if config.input == false and config.save == nil then
                config.save = false
            end
    
            config.changed = config.onChange
            local slider = elements.slider(owner, parent, config)
            style(slider.root)
            register(self, flag, config, slider)
            return slider
        end
    
        function container:addKeybind(flag, config)
            config, flag = options(self, flag, config)
            local keybind = elements.keybind(window, owner, parent, config)
            style(keybind.root)
            register(self, flag, config, keybind)
            return keybind
        end
    
        function container:addColorPicker(flag, config)
            config, flag = options(self, flag, config)
            local picker = elements.colorPicker(owner, parent, config)
            style(picker.root)
            register(self, flag, config, picker)
            return picker
        end
    
        function container:addDropdown(flag, config)
            config, flag = options(self, flag, config)
            config.options = config.options or {}
            config.changed = config.onChange
            local dropdown = elements.dropdown(owner, parent, config)
            style(dropdown.root)
            register(self, flag, config, dropdown)
            return dropdown
        end
    
        function container:addInputBox(flag, config)
            config, flag = options(self, flag, config)
            local control = elements.inputBox(parent, config)
            style(control.root)
            register(self, flag, config, control)
            return control
        end
    
        return container
    end
    
    return function(window, parent, id, title)
        local owner = {
            connections = {},
            flags = {},
            getTheme = function()
                return window:getTheme()
            end,
        }
    
        local root = new("ScrollingFrame", {
            Name = id,
            Visible = false,
            Active = true,
            Interactable = false,
            Size = UDim2.fromScale(1, 1),
            CanvasSize = UDim2.fromOffset(0, 0),
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            ClipsDescendants = false,
            Parent = parent,
            themeTag = { ScrollBarImageColor3 = "color.muted" },
        }, {
            new("UIPadding", {
                PaddingLeft = UDim.new(0, 24),
                PaddingRight = UDim.new(0, 24),
                PaddingBottom = UDim.new(0, 16),
            }),
            new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 10) }),
        })
    
        bindScrollbar(root)
        local tab = controls(window, owner, root)
        owner.tab = tab
        tab.flags = owner.flags
        tab.keybinds = {}
        tab.id = id
        tab.title = title
        tab.connections = owner.connections
    
        local fade = createVisibilityFade(tab, root)
        local pageTween
    
        function tab:cancelPageTransition()
            if pageTween then
                local motion = pageTween
                pageTween = nil
                motion:Cancel()
            end
        end
    
        function tab:setPageVisible(visible, animate)
            if not pageTween and root.Visible == visible then
                return
            end
    
            self:cancelPageTransition()
            root.Interactable = visible
            root.ZIndex = visible and 2 or 1
            local target = visible and 0 or 1
    
            if not animate then
                root.Visible = visible
                fade:reset()
                fade.amount.Value = target
                return
            end
    
            fade:capture()
            root.Visible = true
            local motion = tween.play(fade.amount, { Value = target }, visible and "pageIn" or "pageOut")
            pageTween = motion
            motion.Completed:Once(function(state)
                if state == Enum.PlaybackState.Completed and pageTween == motion then
                    pageTween = nil
                    root.Visible = visible
                    fade:reset()
                end
            end)
        end
    
        return tab
    end
end

-- src\components\text
local v17 = Instance.new('ModuleScript', v20)
v17.Name = "text"

Modules[v17] = function(script, require)
    local creator = require(script.Parent.Parent.modules.creator)
    
    return function(parent, config)
        return creator.new("TextLabel", {
            Name = config.name or "Label",
            LayoutOrder = config.order or 0,
            Parent = parent,
            Text = config.text,
            TextSize = config.textSize or 19,
            FontFace = config.weight and Font.new("rbxassetid://11702779409", config.weight) or nil,
            TextWrapped = true,
            TextYAlignment = Enum.TextYAlignment.Top,
            LineHeight = config.lineHeight or 1,
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            themeTag = { TextColor3 = config.color or "color.text" },
        })
    end
end

-- src\components\textInput
local v18 = Instance.new('ModuleScript', v20)
v18.Name = "textInput"

Modules[v18] = function(script, require)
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
end

-- src\components\window
local v19 = Instance.new('ModuleScript', v20)
v19.Name = "window"

Modules[v19] = function(script, require)
    local runService = game:GetService("RunService")
    local userInputService = game:GetService("UserInputService")
    
    local creator = require(script.Parent.Parent.modules.creator)
    local themes = require(script.Parent.Parent.themes)
    local snapLayout = require(script.Parent.Parent.modules.snapLayout)
    local tween = require(script.Parent.Parent.modules.tween)
    local createDragHandle = require(script.Parent.dragHandle)
    local createHeader = require(script.Parent.header)
    local createTab = require(script.Parent.tab)
    local createResizeHandles = require(script.Parent.resizeHandles)
    local createSnapPreview = require(script.Parent.snapPreview)
    local createStatusBar = require(script.Parent.statusBar)
    local createNotifications = require(script.Parent.notification)
    local createSearch = require(script.Parent.search)
    local createSplash = require(script.Parent.splash)
    local createBackgroundBlur = require(script.Parent.Parent.modules.backgroundBlur)
    local createVisibilityFade = require(script.Parent.Parent.modules.visibilityFade)
    
    local new = creator.new
    local addSignal = creator.addSignal
    
    local dragHandleHeight = 28
    local statusBarHeight = 60
    local defaultCoverage = 0.6
    local desktopSize = Vector2.new(860, 480 + dragHandleHeight + statusBarHeight)
    
    return function(parent, config, library)
        local splashScreen = config.splashScreen
        if splashScreen == nil and config.loadSteps ~= nil then
            splashScreen = { loadSteps = config.loadSteps }
        end
    
        if splashScreen ~= nil then
            assert(type(splashScreen) == "table", "splashScreen must be a table")
            assert(splashScreen.title == nil or type(splashScreen.title) == "string", "splashScreen.title must be a string")
            assert(
                type(splashScreen.loadSteps) == "table",
                "splashScreen.loadSteps must be an array of { label, callback } steps"
            )
    
            for _, step in ipairs(splashScreen.loadSteps) do
                assert(
                    type(step) == "table" and type(step[1]) == "string" and (step[2] == nil or type(step[2]) == "function"),
                    "Invalid VineUI load step"
                )
            end
        end
    
        local window = {
            connections = {},
            library = library,
            searchKey = config.searchKey == nil and Enum.KeyCode.Space or config.searchKey,
            searchModifier = config.searchModifier == nil and Enum.KeyCode.LeftControl or config.searchModifier,
            tabs = {},
            tabOrder = {},
            themeName = themes.default,
            blurEnabled = config.blur ~= false,
            blurEffects = {},
            dragOffset = Vector2.zero,
            requestedSize = config.size,
            splashImage = config.splashImage,
            notificationImage = config.notificationImage,
            IsSnapped = false,
            destroyed = false,
            visible = false,
        }
    
        window.gui = new("ScreenGui", {
            Name = "VineUI",
            DisplayOrder = config.displayOrder or 20,
            Enabled = false,
            ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets,
        })
    
        window.themeChanged = new("BindableEvent", { Name = "ThemeChanged", Parent = window.gui })
        window.preferencesChanged = new("BindableEvent", { Name = "PreferencesChanged", Parent = window.gui })
        window.scale = new("UIScale")
        local motionScale = new("UIScale", { Scale = 0.965 })
        window.corner = new("UICorner", { CornerRadius = UDim.new(0, 23) })
        window.card = new("Frame", {
            Name = "Card",
            ZIndex = 2,
            AnchorPoint = Vector2.zero,
            Position = UDim2.new(0.5, -desktopSize.X / 2, 0.5, -desktopSize.Y / 2),
            Size = UDim2.fromOffset(desktopSize.X, desktopSize.Y),
            Parent = window.gui,
        })
    
        local blur = createBackgroundBlur(window, "Heavy", "surface.transparency")
        window.surface = new("Frame", {
            Name = "CardSurface",
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 0,
            Parent = window.card,
            themeTag = {
                BackgroundColor3 = "surface.window",
            },
        }, {
            motionScale,
            blur.instance,
            window.corner,
            new("UIStroke", { Thickness = 1, Transparency = 0.38, themeTag = { Color = "color.stroke" } }),
            new("UIShadow", {
                BlurRadius = UDim.new(0, 20),
                Inset = true,
                themeTag = { Enabled = "surface.insetEnabled", Transparency = "surface.insetTransparency" },
            }),
            new("UIShadow", {
                BlurRadius = UDim.new(0, 32),
                Offset = UDim2.fromOffset(0, 14),
                Spread = UDim2.fromOffset(8, 6),
                ZIndex = -1,
                Transparency = 0.8,
                themeTag = { Color = "color.shadow" },
            }),
        })
    
        window.search = createSearch(window)
        local fade = createVisibilityFade(window, window.surface, function(amount)
            motionScale.Scale = 1 - amount * 0.035
        end, window.search.root)
        local startupGui
        local destroyCallbacks = {}
        local hintGui, hintStack, restoreHint
    
        window.snapPreview = createSnapPreview(window)
        window.content = new("Frame", {
            Name = "Content",
            Size = UDim2.fromScale(1, 1),
            Parent = window.surface,
        }, {
            window.scale,
            new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder }),
        })
    
        window.dragHandle = createDragHandle(window, window.content, dragHandleHeight)
        window.header = createHeader(window, window.content, fade)
        window.body = new("Frame", {
            Name = "Body",
            LayoutOrder = 2,
            Size = UDim2.new(1, 0, 0, 0),
            ClipsDescendants = true,
            Parent = window.content,
        }, {
            new("UIPadding", { PaddingTop = UDim.new(0, 10) }),
            new("UIFlexItem", { FlexMode = Enum.UIFlexMode.Fill }),
        })
    
        window.statusBar = createStatusBar(window, window.content, statusBarHeight)
        window.resizeController = createResizeHandles(window, window.surface)
        window.notifications = createNotifications(window)
    
        local function measure(size, viewport)
            return Vector2.new(size.X.Scale * viewport.X + size.X.Offset, size.Y.Scale * viewport.Y + size.Y.Offset)
        end
    
        local function getDefaultSize(viewport)
            local scale = viewport.Y > viewport.X and viewport.Y * defaultCoverage / desktopSize.Y
                or viewport.X * defaultCoverage / desktopSize.X
            return desktopSize * scale
        end
    
        local function getContentLayout(size)
            return math.min(size.X / desktopSize.X, size.Y / desktopSize.Y)
        end
    
        local function updateContent(size)
            if size.X <= 0 or size.Y <= 0 then
                return
            end
    
            local scale = getContentLayout(size)
    
            window.scale.Scale = scale
            window.content.Size = UDim2.fromScale(1 / scale, 1 / scale)
            window.search:resize(size, scale)
            window.notifications:resize(scale)
    
            if hintStack then
                hintStack:resize(scale)
            end
    
            window.statusBar:setSize(size, scale)
            window.statusBar:setMode(window.snapEdge)
        end
    
        local function clampFloatingPosition(position, size, viewport, gripHeight)
            local visibleWidth = math.min(96, size.X, viewport.X)
            return Vector2.new(
                math.clamp(position.X, visibleWidth - size.X, viewport.X - visibleWidth),
                math.clamp(position.Y, 0, math.max(0, viewport.Y - math.ceil(gripHeight)))
            )
        end
    
        function window:stopBoundsAnimation()
            if self.snapAnimation then
                self.snapAnimation:Cancel()
                self.snapAnimation = nil
            end
        end
    
        local function setBounds(position, size, animated)
            window:stopBoundsAnimation()
            if animated then
                window.snapAnimation = tween.play(window.card, { Position = position, Size = size }, "resize")
            else
                window.card.Position = position
                window.card.Size = size
                updateContent(measure(size, window.gui.AbsoluteSize))
            end
        end
    
        function window:updateLayout(animated)
            local viewport = self.gui.AbsoluteSize
            if viewport.X <= 0 or viewport.Y <= 0 then
                return
            end
    
            if self.IsSnapped then
                local region = snapLayout.getRegion(self.snapEdge)
                setBounds(region.position, region.size, animated)
                return
            end
    
            local frameSize
            if self.resizedSize then
                frameSize =
                    UDim2.fromOffset(math.min(self.resizedSize.X, viewport.X), math.min(self.resizedSize.Y, viewport.Y))
            else
                local size = self.requestedSize and measure(self.requestedSize, viewport) or getDefaultSize(viewport)
                local width, height = math.max(1, size.X), math.max(1, size.Y)
                local fit = math.min(1, viewport.X / width, viewport.Y / height)
    
                frameSize = UDim2.fromOffset(math.max(1, math.round(width * fit)), math.max(1, math.round(height * fit)))
            end
    
            local size = measure(frameSize, viewport)
            local desired = viewport / 2 + self.dragOffset - size / 2
            local position = Vector2.new(
                math.clamp(desired.X, 0, math.max(0, viewport.X - size.X)),
                math.clamp(desired.Y, 0, math.max(0, viewport.Y - size.Y))
            )
    
            local framePosition = UDim2.fromOffset(math.round(position.X), math.round(position.Y))
            self.dragOffset = position + size / 2 - viewport / 2
            setBounds(framePosition, frameSize, animated)
        end
    
        function window:setResizedBounds(position, size)
            self.IsSnapped = false
            self.snapEdge = nil
            self.preMaximize = nil
            self.resizedSize = size
            self.dragOffset = position + size / 2 - self.gui.AbsoluteSize / 2
            self.statusBar:setMode(nil)
            setBounds(UDim2.fromOffset(position.X, position.Y), UDim2.fromOffset(size.X, size.Y), true)
            self.preferencesChanged:Fire()
        end
    
        function window:setSize(size)
            if self.destroyed or (size ~= nil and typeof(size) ~= "UDim2") then
                return false
            end
    
            self.resizeController:stop()
            self.IsSnapped = false
            self.snapEdge = nil
            self.preMaximize = nil
            self.resizedSize = nil
            self.requestedSize = size
            self.statusBar:setMode(nil)
            self:updateLayout(true)
            self.preferencesChanged:Fire()
            return true
        end
    
        function window:setResizable(enabled)
            if not self.destroyed then
                self.resizable = enabled == true
                self.resizeController:setEnabled(self.resizable)
                self.preferencesChanged:Fire()
            end
        end
    
        function window:getSnapEdge(position)
            local pointer = position - self.gui.AbsolutePosition
            return snapLayout.getEdge(pointer, self.gui.AbsoluteSize)
        end
    
        function window:getFloatingRegion(pointer, grab)
            local viewport = self.gui.AbsoluteSize
            if viewport.X <= 0 or viewport.Y <= 0 then
                return nil
            end
    
            local restoredSize = self.preMaximize and self.preMaximize.size or self.PreSnapSize
            local frameSize = self.IsSnapped and restoredSize or self.card.Size
            local size = measure(frameSize, viewport)
    
            if self.IsSnapped then
                local fit = math.min(1, math.max(1, viewport.X - 16) / size.X, math.max(1, viewport.Y - 16) / size.Y)
                if fit < 1 then
                    frameSize =
                        UDim2.fromOffset(math.max(1, math.floor(size.X * fit)), math.max(1, math.floor(size.Y * fit)))
                    size = measure(frameSize, viewport)
                end
            end
    
            local gripHeight = dragHandleHeight * getContentLayout(size)
            local gripOffset = Vector2.new(size.X * grab.X, gripHeight * grab.Y)
            local position = clampFloatingPosition(pointer - gripOffset, size, viewport, gripHeight)
            return { position = UDim2.fromOffset(position.X, position.Y), size = frameSize }
        end
    
        function window:getDragSnapEdge(position)
            local edge = self:getSnapEdge(position)
            if self.snapEdge == "top" and edge == "top" then
                return nil
            end
    
            return edge
        end
    
        function window:showSnapPreview(position, grab)
            self.snapPointer = position
            self.snapGrab = grab
    
            if not position then
                self.snapPreview:setTarget(nil)
                return
            end
    
            local pointer = position - self.gui.AbsolutePosition
            local edge = self:getDragSnapEdge(position)
            local floating = not edge and self:getFloatingRegion(pointer, grab) or nil
    
            self.snapPreview:setTarget(edge, pointer, floating)
        end
    
        function window:snapToEdge(edge)
            local region = snapLayout.getRegion(edge)
            if not region then
                return false
            end
    
            if edge == "top" and self.snapEdge ~= "top" then
                self.preMaximize = {
                    size = self.card.Size,
                    position = self.card.Position,
                    edge = self.snapEdge,
                }
            elseif edge ~= "top" then
                self.preMaximize = nil
            end
    
            if not self.IsSnapped then
                self.PreSnapSize = self.card.Size
                self.PreSnapPosition = self.card.Position
            end
    
            self.IsSnapped = true
            self.snapEdge = edge
            self.statusBar:setMode(edge)
            setBounds(region.position, region.size, true)
            self.preferencesChanged:Fire()
            return true
        end
    
        function window:snapToPointer(position)
            return self:snapToEdge(self:getSnapEdge(position))
        end
    
        function window:toggleMaximize()
            if self.snapEdge ~= "top" then
                return self:snapToEdge("top")
            end
    
            local previous = self.preMaximize
            if not previous then
                return false
            end
    
            self.preMaximize = nil
            self.snapEdge = previous.edge
            self.IsSnapped = previous.edge ~= nil
    
            local viewport = self.gui.AbsoluteSize
            if not self.IsSnapped then
                self.dragOffset = measure(previous.position, viewport) + measure(previous.size, viewport) / 2 - viewport / 2
            end
    
            self.statusBar:setMode(self.snapEdge)
            setBounds(previous.position, previous.size, true)
            self.preferencesChanged:Fire()
            return true
        end
    
        function window:dropAtPointer(position, grab)
            if self:snapToEdge(self:getDragSnapEdge(position)) then
                return
            end
    
            local floating = self:getFloatingRegion(position - self.gui.AbsolutePosition, grab)
            if not floating then
                return
            end
    
            local previous = self.preMaximize
            self.IsSnapped = false
            self.snapEdge = nil
            self.preMaximize = nil
            local viewport = self.gui.AbsoluteSize
            local size = measure(floating.size, viewport)
    
            if previous and previous.edge then
                self.resizedSize = size
            end
    
            self.dragOffset = measure(floating.position, viewport) + size / 2 - viewport / 2
            self.statusBar:setMode(nil)
            setBounds(floating.position, floating.size, true)
            self.preferencesChanged:Fire()
        end
    
        function window:getTheme()
            if not self.activeTheme then
                self.activeTheme = creator.resolveTheme(themes[self.themeName])
            end
    
            return self.activeTheme
        end
    
        function window:onThemeChanged(callback)
            return addSignal(self, self.themeChanged.Event, function(...)
                library:safeCallback("window.onThemeChanged", callback, ...)
            end)
        end
    
        function window:onDestroy(callback)
            assert(type(callback) == "function", "Expected a destroy callback")
            destroyCallbacks[callback] = true
            return function()
                destroyCallbacks[callback] = nil
            end
        end
    
        local function updateBlur()
            for effect in window.blurEffects do
                effect:update()
            end
        end
    
        function window:setBlur(enabled)
            if self.destroyed or type(enabled) ~= "boolean" then
                return false
            end
    
            if self.blurEnabled ~= enabled then
                self.blurEnabled = enabled
                updateBlur()
                self.preferencesChanged:Fire()
            end
    
            return true
        end
    
        function window:setTheme(value)
            if self.destroyed then
                return false
            end
    
            local changed = false
            if type(value) == "table" then
                local current = self:getTheme()
                local merged = table.clone(current)
    
                for key, override in value do
                    local original = current[key]
                    if type(override) == "string" then
                        override = creator.get(merged, override)
                    end
    
                    if original == nil or typeof(override) ~= typeof(original) or override == original then
                        continue
                    end
    
                    if type(override) == "number" and not (override >= 0 and override <= 1) then
                        continue
                    end
    
                    merged[key] = override
                    changed = true
                end
    
                if changed then
                    self.activeTheme = merged
                    self.customTheme = merged
                end
            elseif value == "dark" or value == "light" then
                changed = self.themeName ~= value or self.customTheme ~= nil
                self.themeName = value
                self.customTheme = nil
                self.activeTheme = creator.resolveTheme(themes[value])
            else
                return false
            end
    
            local theme = self:getTheme()
            updateBlur()
            creator.setTheme(self.gui, theme, changed and self.themeApplied)
            self.search:applyTheme(theme)
    
            if startupGui then
                creator.setTheme(startupGui, theme, changed)
            end
    
            if hintGui then
                creator.setTheme(hintGui, theme, changed and self.themeApplied)
            end
    
            self.themeApplied = true
            self.header:update(theme, self.selectedTab)
            self.statusBar:setTheme(self.themeName)
    
            if changed then
                self.themeChanged:Fire(self.themeName, theme)
                self.preferencesChanged:Fire()
            end
    
            return true
        end
    
        function window:setStatus(message, state, failedAction)
            if self.destroyed then
                return false
            end
    
            if state and not self.statusBar:setState(state, failedAction) then
                return false
            end
    
            self.statusBar:setMessage(tostring(message or ""))
            return true
        end
    
        function window:setStatusState(state, failedAction)
            if self.destroyed then
                return false
            end
    
            return self.statusBar:setState(state, failedAction)
        end
    
        local function unregisterOptions(tab)
            for flag, option in tab.flags do
                if library.options[flag] == option then
                    library.options[flag] = nil
                end
            end
    
            table.clear(tab.flags)
        end
    
        function window:setSearchShortcut(key, modifier)
            self.searchKey = key
            self.searchModifier = modifier
        end
    
        function window:toggleSearch()
            if not self.destroyed and self.visible and self.gui.Enabled then
                self.search:setOpen(not self.search.opened)
            end
        end
    
        local searchHighlight
    
        function window:jumpToOption(flag)
            local option = library.options[flag]
            if self.destroyed or not option or option.window ~= self or not self:showTab(option.tab.id) then
                return false
            end
    
            task.defer(function()
                runService.Heartbeat:Wait()
                if
                    self.destroyed
                    or library.options[flag] ~= option
                    or not option.root.Parent
                    or self.selectedTab ~= option.tab.id
                then
                    return
                end
    
                local page = option.tab.root
                local scale = math.max(self.scale.Scale, 0.01)
                local relative = (option.root.AbsolutePosition.Y - page.AbsolutePosition.Y) / scale
                local remaining = math.max(0, page.AbsoluteCanvasSize.Y - page.AbsoluteWindowSize.Y)
    
                page.CanvasPosition =
                    Vector2.new(page.CanvasPosition.X, math.clamp(page.CanvasPosition.Y + relative - 6, 0, remaining))
                if searchHighlight and searchHighlight.Parent then
                    searchHighlight:Destroy()
                end
    
                local flash = new("UIStroke", {
                    Name = "SearchHighlight",
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    Color = self:getTheme()["color.accent"],
                    Thickness = 2,
                    Parent = option.root,
                })
    
                searchHighlight = flash
                tween.play(flash, { Transparency = 1 }, "searchHighlight").Completed:Once(function(state)
                    if state ~= Enum.PlaybackState.Completed or not flash.Parent then
                        return
                    end
    
                    task.delay(0.4, function()
                        if not flash.Parent then
                            return
                        end
    
                        if self.selectedTab ~= option.tab.id then
                            flash:Destroy()
                            return
                        end
    
                        flash.Transparency = 0
                        tween.play(flash, { Transparency = 1 }, "searchHighlight").Completed:Once(function()
                            if flash.Parent then
                                flash:Destroy()
                            end
    
                            if searchHighlight == flash then
                                searchHighlight = nil
                            end
                        end)
                    end)
                end)
            end)
    
            return true
        end
    
        function window:addTab(config)
            assert(not self.destroyed, "Cannot add a tab to a destroyed window")
            local id = config.id
            assert(type(id) == "string" and id ~= "", "Tab id must be a non-empty string")
            assert(not self.tabs[id], ("Tab id %q is already in use"):format(id))
    
            local title = config.title or id
            local tab = createTab(self, self.body, id, title)
    
            self.tabs[id] = tab
            table.insert(self.tabOrder, id)
            self.header:add(id, title)
            creator.setTheme(tab.root, self:getTheme())
    
            if self.selectedTab then
                self.header:update(self:getTheme(), self.selectedTab)
            else
                self:showTab(id)
            end
    
            function tab:show()
                return window:showTab(id)
            end
    
            function tab:destroy()
                if window.tabs[id] == self then
                    return window:removeTab(id)
                end
    
                return false
            end
    
            return tab
        end
    
        function window:showTab(id)
            local tab = self.tabs[id]
            if self.destroyed or not tab then
                return false
            end
    
            if self.selectedTab == id then
                return true
            end
    
            local animate = self.visible and self.gui.Enabled and not fade.active
            local previous = self.tabs[self.selectedTab]
    
            if self.keyCapture then
                self.keyCapture:cancelCapture()
            end
    
            if previous then
                previous:setPageVisible(false, animate)
            end
    
            self.selectedTab = id
            tab:setPageVisible(true, animate)
            self.header:update(self:getTheme(), id)
            self.preferencesChanged:Fire()
            return true
        end
    
        function window:removeTab(id)
            local tab = self.tabs[id]
            if self.destroyed or not tab then
                return false
            end
    
            if self.keyCapture and self.keyCapture.tab == tab then
                self.keyCapture:cancelCapture()
            end
    
            tab:cancelPageTransition()
            creator.disconnect(tab)
            unregisterOptions(tab)
            tab.root:Destroy()
            self.header:remove(id)
            self.tabs[id] = nil
            self.search:refresh()
    
            local index = table.find(self.tabOrder, id)
            table.remove(self.tabOrder, index)
    
            if self.selectedTab == id then
                self.selectedTab = nil
                local nextTab = self.tabOrder[index] or self.tabOrder[index - 1]
    
                if nextTab then
                    self:showTab(nextTab)
                else
                    self.header:update(self:getTheme(), nil)
                end
            end
    
            return true
        end
    
        function window:notify(config)
            if not self.destroyed then
                return self.notifications:push(config)
            end
        end
    
        function window:clearNotifications()
            if not self.destroyed then
                self.notifications:clear()
            end
        end
    
        local function showRestoreHint()
            local key = config.minimizeKey
            if not key then
                return
            end
    
            if not hintStack then
                hintGui = new("ScreenGui", {
                    Name = "VineUIRestoreHint",
                    DisplayOrder = window.gui.DisplayOrder + 1,
                    ScreenInsets = window.gui.ScreenInsets,
                    Parent = parent,
                })
    
                hintStack = createNotifications(window, hintGui, { width = 242, minHeight = 58 })
                hintStack:resize(window.scale.Scale)
            end
    
            if restoreHint then
                restoreHint:close()
            end
    
            local names = {
                LeftControl = "Left Ctrl",
                RightControl = "Right Ctrl",
                LeftShift = "Left Shift",
                RightShift = "Right Shift",
            }
    
            restoreHint = hintStack:push({
                title = "VineUI hidden",
                text = ("Press %s to reopen."):format(names[key.Name] or key.Name),
                duration = 3.5,
            })
        end
    
        function window:setVisibility(visible)
            visible = visible == true
            if
                self.destroyed
                or (visible and (self.loading or self.loadFailed))
                or (self.visible == visible and (not visible or self.gui.Enabled))
            then
                return
            end
    
            self.visible = visible
    
            if not visible then
                if self.keyCapture then
                    self.keyCapture:cancelCapture()
                end
    
                self.search:setOpen(false)
                self.resizeController:stop()
                self.cancelDrag()
            end
    
            for id, tab in self.tabs do
                tab:setPageVisible(id == self.selectedTab, false)
            end
    
            self.notifications:setWindowVisible(visible)
            if not visible then
                showRestoreHint()
            elseif restoreHint then
                restoreHint:close()
                restoreHint = nil
            end
    
            self.surface.Interactable = visible
            self.header:update(self:getTheme(), self.selectedTab)
            fade:capture()
    
            if visible then
                self.gui.Enabled = true
            end
    
            local motion = fade:play(visible, blur, function()
                if not self.visible then
                    self.gui.Enabled = false
                end
    
                fade:reset()
            end)
    
            if visible then
                task.defer(function()
                    if not self.destroyed and fade.animation == motion then
                        fade:capture()
                    end
                end)
            end
        end
    
        local function release()
            if window.destroyed then
                return
            end
    
            window.destroyed = true
            for callback in table.clone(destroyCallbacks) do
                library:safeCallback("window.onDestroy", callback)
            end
    
            table.clear(destroyCallbacks)
            if startupGui then
                startupGui:Destroy()
                startupGui = nil
            end
    
            if window.snapAnimation then
                window.snapAnimation:Cancel()
            end
    
            fade:cancel()
    
            table.clear(window.blurEffects)
            creator.disconnect(window)
            window.header:disconnect()
            window.notifications:destroy()
    
            if hintStack then
                hintStack:destroy()
                hintGui:Destroy()
            end
    
            window.search:destroy()
            for _, tab in window.tabs do
                tab:cancelPageTransition()
                creator.disconnect(tab)
                unregisterOptions(tab)
            end
    
            table.clear(window.tabs)
            table.clear(window.tabOrder)
        end
    
        function window:destroy()
            if not self.destroyed then
                release()
                self.gui:Destroy()
            end
        end
    
        addSignal(window, window.gui.Destroying, release)
        addSignal(window, window.card:GetPropertyChangedSignal("AbsoluteSize"), function()
            updateContent(window.card.AbsoluteSize)
        end)
    
        addSignal(window, window.gui:GetPropertyChangedSignal("AbsoluteSize"), function()
            if window.isResizing then
                window.resizeController:stop()
            end
    
            window:updateLayout()
            if window.snapPointer then
                window:showSnapPreview(window.snapPointer, window.snapGrab)
            end
        end)
    
        local keyCodes = Enum.KeyCode
        local pendingMinimize = false
    
        local function isSearchModifier(key)
            local modifier = window.searchModifier
            if modifier == keyCodes.LeftControl or modifier == keyCodes.RightControl then
                return key == keyCodes.LeftControl or key == keyCodes.RightControl
            end
    
            return modifier == key
        end
    
        local function isModifierDown()
            local modifier = window.searchModifier
            if not modifier then
                return true
            end
    
            if modifier == keyCodes.LeftControl or modifier == keyCodes.RightControl then
                return userInputService:IsKeyDown(keyCodes.LeftControl) or userInputService:IsKeyDown(keyCodes.RightControl)
            end
    
            return userInputService:IsKeyDown(modifier)
        end
    
        addSignal(window, userInputService.InputBegan, function(input, processed)
            local key = input.KeyCode
            if window.keyCapture and input.UserInputType == Enum.UserInputType.Keyboard then
                pendingMinimize = false
                if key == keyCodes.Escape then
                    window.keyCapture:cancelCapture()
                elseif key ~= keyCodes.None then
                    window.keyCapture:setValue(key == keyCodes.Backspace and keyCodes.None or key)
                end
    
                return
            end
    
            if
                window.searchKey
                and key == window.searchKey
                and window.visible
                and window.gui.Enabled
                and isModifierDown()
                and (not processed or (window.search.opened and window.searchModifier))
            then
                pendingMinimize = false
                window:toggleSearch()
                return
            end
    
            if window.search.opened and (key == keyCodes.Escape or key == keyCodes.Up or key == keyCodes.Down) then
                window.search:handleKey(key)
                return
            end
    
            if config.minimizeKey and not processed and key == config.minimizeKey then
                if isSearchModifier(key) then
                    pendingMinimize = true
                else
                    window:setVisibility(not window.visible or not window.gui.Enabled)
                end
    
                return
            end
    
            if
                processed
                or key == keyCodes.None
                or not window.visible
                or not window.gui.Enabled
                or window.search.opened
                or userInputService:GetFocusedTextBox()
            then
                return
            end
    
            for _, tab in window.tabs do
                for _, bind in tab.keybinds do
                    if bind.value == key and bind.onPress then
                        bind.onPress(key)
                    end
                end
            end
        end)
    
        addSignal(window, userInputService.InputEnded, function(input)
            if pendingMinimize and input.KeyCode == config.minimizeKey then
                pendingMinimize = false
                window:setVisibility(not window.visible or not window.gui.Enabled)
            end
        end)
    
        addSignal(window, userInputService.WindowFocusReleased, function()
            pendingMinimize = false
            if window.keyCapture then
                window.keyCapture:cancelCapture()
            end
        end)
    
        addSignal(window, window.gui:GetPropertyChangedSignal("Enabled"), function()
            if not window.gui.Enabled and window.keyCapture then
                window.keyCapture:cancelCapture()
            end
    
            if not window.gui.Enabled and window.search.opened then
                window.search:setOpen(false)
            end
        end)
    
        if not window:setTheme(config.theme) then
            window:setTheme(themes.default)
        end
    
        window:setStatus(config.status or "", config.statusState or "idle")
        window:setResizable(config.resizableWindow ~= false)
    
        if config.defaultTab ~= false then
            window.home = window:addTab({ id = "home", title = config.title or "vineui" })
        end
    
        window.gui.Parent = parent
        window:updateLayout()
    
        if splashScreen and #splashScreen.loadSteps > 0 then
            window.loading = true
            startupGui = createSplash(window, parent, splashScreen, function(success)
                startupGui = nil
                window.loading = false
                window.loadFailed = not success
    
                if success then
                    window:setVisibility(true)
                end
            end)
        else
            window:setVisibility(true)
        end
    
        return window
    end
end

-- Folder: elements
local v37 = Instance.new("ModuleScript", VineUI)
v37.Name = "elements"

-- src\elements\barChart
local v21 = Instance.new('ModuleScript', v37)
v21.Name = "barChart"

Modules[v21] = function(script, require)
    local creator = require(script.Parent.Parent.modules.creator)
    local card = require(script.Parent.card)
    local text = require(script.Parent.Parent.components.text)
    
    local new = creator.new
    
    return function(window, parent, config)
        local root = card(parent, config)
    
        if config.title then
            text(root, { text = config.title, textSize = 18, weight = Enum.FontWeight.SemiBold, order = 1 })
        end
    
        if config.description then
            text(root, { text = config.description, textSize = 13, color = "color.muted", order = 2 })
        end
    
        local plotHeight = config.height or 136
        local chartPadding = 22
        local plot = new("Frame", {
            Name = "Plot",
            Size = UDim2.new(1, 0, 0, plotHeight),
            LayoutOrder = 3,
            Parent = root,
        })
    
        local baseline = new("Frame", {
            Name = "Grid",
            Size = UDim2.new(1, 0, 1, -chartPadding),
            Parent = plot,
        })
    
        for index = 0, 3 do
            new("Frame", {
                Size = UDim2.new(1, 0, 0, 1),
                Position = UDim2.fromScale(0, index / 3),
                BackgroundTransparency = 0.3,
                Parent = baseline,
                themeTag = { BackgroundColor3 = "color.stroke" },
            })
        end
    
        local chart = { root = root }
        local marks = {}
    
        function chart:setPoints(points)
            for _, mark in marks do
                mark:Destroy()
            end
    
            table.clear(marks)
    
            local maximum = config.max or 0
            if config.max == nil then
                for _, point in points do
                    maximum = math.max(maximum, point.value)
                end
            end
    
            maximum = math.max(1, maximum)
            local count = #points
    
            for index, point in points do
                local mark = new("Frame", {
                    Name = "Bar" .. index,
                    Position = UDim2.fromScale((index - 1) / count, 0),
                    Size = UDim2.fromScale(1 / count, 1),
                    Parent = plot,
                })
    
                local height = (plotHeight - chartPadding) * math.clamp(point.value / maximum, 0, 1)
    
                new("Frame", {
                    Name = "Value",
                    AnchorPoint = Vector2.new(0.5, 1),
                    Position = UDim2.new(0.5, 0, 1, -chartPadding),
                    Size = UDim2.new(0.62, 0, 0, math.round(height)),
                    Visible = point.value > 0,
                    BackgroundTransparency = point.highlight and 0.08 or 0.58,
                    Parent = mark,
                    themeTag = { BackgroundColor3 = "color.accent" },
                }, {
                    new("UICorner", { CornerRadius = UDim.new(0, 4) }),
                    new("UISizeConstraint", { MaxSize = Vector2.new(48, 1000) }),
                })
    
                new("TextLabel", {
                    Name = "Tick",
                    Text = tostring(point.label or ""),
                    TextSize = 11,
                    TextXAlignment = Enum.TextXAlignment.Center,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                    Position = UDim2.new(0, 0, 1, -17),
                    Size = UDim2.new(1, 0, 0, 17),
                    Parent = mark,
                    themeTag = { TextColor3 = "color.muted" },
                })
    
                table.insert(marks, mark)
                creator.setTheme(mark, window:getTheme())
            end
        end
    
        chart:setPoints(config.points or {})
        return chart
    end
end

-- src\elements\button
local v22 = Instance.new('ModuleScript', v37)
v22.Name = "button"

Modules[v22] = function(script, require)
    local field = require(script.Parent.Parent.components.field)
    local button = require(script.Parent.Parent.components.button)
    local metrics = require(script.Parent.Parent.modules.controlMetrics)
    
    return function(owner, parent, config)
        local size = config.size
        local width = config.width or (size and size.X.Offset > 0 and size.X.Offset) or metrics.width
        local height = (size and size.Y.Offset > 0 and size.Y.Offset) or metrics.height
    
        if config.standalone then
            config.size = UDim2.fromOffset(width, height)
            local control = button(owner, parent, config)
            return { root = control, button = control }
        end
    
        local frame = field(parent, {
            name = config.name,
            order = config.order,
            title = config.title,
            description = config.description,
            accessoryWidth = width,
            accessoryHeight = height,
        })
    
        local options = table.clone(config)
        options.size = UDim2.fromOffset(width, height)
        options.textSize = config.textSize or metrics.textSize
    
        local control = button(owner, frame.accessory, options)
        return { root = frame.root, button = control }
    end
end

-- src\elements\card
local v23 = Instance.new('ModuleScript', v37)
v23.Name = "card"

Modules[v23] = function(script, require)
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
end

-- src\elements\colorPicker
local v24 = Instance.new('ModuleScript', v37)
v24.Name = "colorPicker"

Modules[v24] = function(script, require)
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
end

-- src\elements\columns
local v25 = Instance.new('ModuleScript', v37)
v25.Name = "columns"

Modules[v25] = function(script, require)
    local creator = require(script.Parent.Parent.modules.creator)
    
    local new = creator.new
    
    return function(window, parent, config)
        local weights = config.weights or { 1, 1 }
        local gap = config.gap or 10
        local total = 0
    
        for _, weight in weights do
            assert(type(weight) == "number" and weight > 0, "Column weights must be positive numbers")
            total += weight
        end
    
        assert(total > 0, "At least one column is required")
        local layout = new("UIListLayout", {
            SortOrder = Enum.SortOrder.LayoutOrder,
            Padding = UDim.new(0, gap),
        })
    
        local root = new("Frame", {
            Name = config.name or "Columns",
            LayoutOrder = config.order,
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            Parent = parent,
        }, { layout })
    
        local columns = {}
        for index in weights do
            columns[index] = new("Frame", {
                Name = "Column" .. index,
                LayoutOrder = index,
                Size = UDim2.fromScale(1, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                Parent = root,
            }, {
                new("UIListLayout", {
                    SortOrder = Enum.SortOrder.LayoutOrder,
                    Padding = UDim.new(0, gap),
                }),
            })
        end
    
        local stacked
        local function update()
            local width = root.AbsoluteSize.X / math.max(window.scale.Scale, 0.01)
            local minWidth = config.minWidth or 156
            local useStack = false
    
            for _, weight in weights do
                if (width - gap * (#weights - 1)) * weight / total < minWidth then
                    useStack = true
                    break
                end
            end
    
            if stacked == useStack then
                return
            end
    
            stacked = useStack
            layout.FillDirection = stacked and Enum.FillDirection.Vertical or Enum.FillDirection.Horizontal
    
            for index, frame in columns do
                local fraction = weights[index] / total
                frame.Size = stacked and UDim2.fromScale(1, 0)
                    or UDim2.new(fraction, -math.round(gap * (#weights - 1) * fraction), 0, 0)
            end
        end
    
        creator.addSignal(config.owner, root:GetPropertyChangedSignal("AbsoluteSize"), update)
        creator.addSignal(config.owner, window.scale:GetPropertyChangedSignal("Scale"), update)
        update()
        return columns
    end
end

-- src\elements\dataTable
local v26 = Instance.new('ModuleScript', v37)
v26.Name = "dataTable"

Modules[v26] = function(script, require)
    local creator = require(script.Parent.Parent.modules.creator)
    local card = require(script.Parent.card)
    local text = require(script.Parent.Parent.components.text)
    
    local new = creator.new
    
    return function(window, parent, config)
        local columns = config.columns or {}
        local columnTotal = 0
    
        for _, column in columns do
            local weight = column.weight or 1
            assert(weight > 0, "Table column weights must be positive")
            columnTotal += weight
        end
    
        local root = card(parent, config)
        if config.title then
            text(root, { text = config.title, textSize = 18, weight = Enum.FontWeight.SemiBold, order = 1 })
        end
    
        local body = new("Frame", {
            Name = "Rows",
            LayoutOrder = 2,
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            Parent = root,
        }, { new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 3) }) })
    
        local function addRow(values, order, heading)
            local row = new("Frame", {
                Name = heading and "Header" or "Row",
                LayoutOrder = order,
                Size = UDim2.new(1, 0, 0, 32),
                BackgroundTransparency = heading and 1 or 0,
                Parent = body,
                themeTag = {
                    BackgroundColor3 = "color.layer",
                    BackgroundTransparency = not heading and "field.transparency" or nil,
                },
            }, { new("UICorner", { CornerRadius = UDim.new(0, 6) }) })
            local x = 0
    
            for index, column in columns do
                local fraction = (column.weight or 1) / columnTotal
                new("TextLabel", {
                    Text = tostring((heading and column.title or values[index]) or ""),
                    TextSize = heading and 12 or 14,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                    TextXAlignment = column.align or Enum.TextXAlignment.Left,
                    Position = UDim2.new(x, 7, 0, 0),
                    Size = UDim2.new(fraction, -14, 1, 0),
                    Parent = row,
                    themeTag = { TextColor3 = heading and "color.muted" or "color.text" },
                })
    
                x += fraction
            end
    
            creator.setTheme(row, window:getTheme())
            return row
        end
    
        addRow({}, 0, true)
        local rows = {}
        local dataTable = { root = root }
    
        function dataTable:setRows(values)
            for _, row in rows do
                row:Destroy()
            end
    
            table.clear(rows)
            for index, cells in values do
                rows[index] = addRow(cells, index, false)
            end
        end
    
        dataTable:setRows(config.rows or {})
        return dataTable
    end
end

-- src\elements\divider
local v27 = Instance.new('ModuleScript', v37)
v27.Name = "divider"

Modules[v27] = function(script, require)
    local creator = require(script.Parent.Parent.modules.creator)
    
    return function(parent, config)
        return creator.new("Frame", {
            Name = config.name or "Divider",
            LayoutOrder = config.order,
            Size = UDim2.new(1, 0, 0, 1),
            Parent = parent,
            themeTag = { BackgroundColor3 = "color.stroke" },
        })
    end
end

-- src\elements\dropdown
local v28 = Instance.new('ModuleScript', v37)
v28.Name = "dropdown"

Modules[v28] = function(script, require)
    local field = require(script.Parent.Parent.components.field)
    local dropdownControl = require(script.Parent.Parent.components.dropdownControl)
    local metrics = require(script.Parent.Parent.modules.controlMetrics)
    
    return function(owner, parent, config)
        local frame = field(parent, {
            name = config.name,
            order = config.order,
            title = config.title,
            description = config.description,
            accessoryWidth = config.width or metrics.width,
            accessoryHeight = metrics.height,
            body = true,
            bodyAlignment = Enum.HorizontalAlignment.Right,
        })
    
        local dropdown = dropdownControl(owner, frame.accessory, frame.body, config)
        dropdown.root = frame.root
        return dropdown
    end
end

-- src\elements\init

Modules[v37] = function(script, require)
    local inputBox = require(script.input)
    
    return {
        barChart = require(script.barChart),
        columns = require(script.columns),
        dataTable = require(script.dataTable),
        metric = require(script.metric),
        button = require(script.button),
        card = require(script.card),
        colorPicker = require(script.colorPicker),
        divider = require(script.divider),
        dropdown = require(script.dropdown),
        input = inputBox,
        inputBox = inputBox,
        keybind = require(script.keybind),
        label = require(script.label),
        paragraph = require(script.paragraph),
        slider = require(script.slider),
        toggle = require(script.toggle),
    }
end

-- src\elements\input
local v30 = Instance.new('ModuleScript', v37)
v30.Name = "input"

Modules[v30] = function(script, require)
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
end

-- src\elements\keybind
local v31 = Instance.new('ModuleScript', v37)
v31.Name = "keybind"

Modules[v31] = function(script, require)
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
end

-- src\elements\label
local v32 = Instance.new('ModuleScript', v37)
v32.Name = "label"

Modules[v32] = function(script, require)
    local field = require(script.Parent.Parent.components.field)
    
    return function(parent, config)
        local frame = field(parent, {
            name = config.name,
            order = config.order,
            title = config.text or config.title or "",
            description = config.description,
            titleSize = config.textSize or 19,
            titleWeight = config.weight,
            color = config.color,
            lineHeight = config.lineHeight,
            plain = true,
        })
    
        return { root = frame.root, label = frame.title }
    end
end

-- src\elements\metric
local v33 = Instance.new('ModuleScript', v37)
v33.Name = "metric"

Modules[v33] = function(script, require)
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
end

-- src\elements\paragraph
local v34 = Instance.new('ModuleScript', v37)
v34.Name = "paragraph"

Modules[v34] = function(script, require)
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
end

-- src\elements\slider
local v35 = Instance.new('ModuleScript', v37)
v35.Name = "slider"

Modules[v35] = function(script, require)
    local field = require(script.Parent.Parent.components.field)
    local rangeSlider = require(script.Parent.Parent.components.rangeSlider)
    
    return function(owner, parent, config)
        local frame = field(parent, {
            name = config.name,
            order = config.order,
            title = config.title or config.name or "Slider",
            description = config.description,
            accessoryWidth = config.input == false and 72 or 131,
            body = true,
        })
    
        local slider = rangeSlider(owner, frame.body, frame.accessory, config)
        slider.root = frame.root
        return slider
    end
end

-- src\elements\toggle
local v36 = Instance.new('ModuleScript', v37)
v36.Name = "toggle"

Modules[v36] = function(script, require)
    local userInputService = game:GetService("UserInputService")
    
    local creator = require(script.Parent.Parent.modules.creator)
    local interaction = require(script.Parent.Parent.modules.interaction)
    local tween = require(script.Parent.Parent.modules.tween)
    local field = require(script.Parent.Parent.components.field)
    local switch = require(script.Parent.Parent.components.switch)
    
    return function(owner, parent, config)
        local frame = field(parent, {
            name = config.name,
            order = config.order,
            title = config.title or config.name or "Toggle",
            description = config.description,
            accessoryWidth = 48,
            clickable = true,
        })
    
        local control = switch(frame.accessory, config)
        control.root = frame.root
        control.button = frame.root
        local outline = creator.new("UIStroke", {
            ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
            Transparency = 1,
            Thickness = 1,
            Parent = frame.root,
            themeTag = { Color = "color.accent" },
        })
    
        interaction.bindHover(owner, frame.root, function(active)
            tween.play(outline, { Transparency = active and 0.72 or 1 }, "hover")
        end)
    
        local pressedInput
        local function release()
            if pressedInput then
                pressedInput = nil
                control:setPressed(false)
            end
        end
    
        creator.addSignal(owner, frame.root.InputBegan, function(input)
            local kind = input.UserInputType
            if not pressedInput and (kind == Enum.UserInputType.MouseButton1 or kind == Enum.UserInputType.Touch) then
                pressedInput = input
                control:setPressed(true)
            end
        end)
    
        creator.addSignal(owner, userInputService.InputEnded, function(input)
            if
                pressedInput
                and (
                    input == pressedInput
                    or (
                        pressedInput.UserInputType == Enum.UserInputType.MouseButton1
                        and input.UserInputType == Enum.UserInputType.MouseButton1
                    )
                )
            then
                release()
            end
        end)
    
        creator.addSignal(owner, userInputService.WindowFocusReleased, release)
        interaction.bindFlash(owner, frame.root)
        creator.addSignal(owner, frame.root.Activated, function()
            control:setValue(not control.value)
        end)
    
        return control
    end
end

-- src\init

Modules[VineUI] = function(script, require)
    local players = game:GetService("Players")
    local createWindow = require(script.components.window)
    local createKeySystem = require(script.components.keySystem)
    
    local VineUI = { version = "v0.2.0", options = {}, searchHistory = {}, errors = {}, themes = require(script.themes) }
    
    function VineUI:safeCallback(context, callback, ...)
        local results = table.pack(pcall(callback, ...))
        if not results[1] then
            local message = tostring(results[2])
            if #self.errors >= 50 then
                table.remove(self.errors, 1)
            end
    
            table.insert(self.errors, { context = context, message = message, time = os.time() })
            warn(("[VineUI] %s: %s"):format(context, message))
            return false, message
        end
    
        return true, table.unpack(results, 2, results.n)
    end
    
    local optionListeners, historyListeners = {}, {}
    
    local function subscribe(listeners, callback)
        assert(type(callback) == "function", "Expected a change callback")
        local subscription = {}
        listeners[subscription] = callback
        return function()
            listeners[subscription] = nil
        end
    end
    
    function VineUI:onOptionChanged(callback)
        return subscribe(optionListeners, callback)
    end
    
    function VineUI:onSearchHistoryChanged(callback)
        return subscribe(historyListeners, callback)
    end
    
    local function notify(listeners, context, ...)
        for subscription, callback in table.clone(listeners) do
            if listeners[subscription] then
                VineUI:safeCallback(context, callback, ...)
            end
        end
    end
    
    function VineUI:_notifySearchHistoryChanged(option)
        notify(historyListeners, "onSearchHistoryChanged", option)
    end
    
    function VineUI:_notifyOptionChanged(flag, option)
        notify(optionListeners, "onOptionChanged", flag, option)
    end
    
    local pendingKeySystem
    
    local function getParent(config)
        local player = players.LocalPlayer
        assert(config.parent or player, "VineUI requires a PlayerGui on the client")
        return config.parent or player:WaitForChild("PlayerGui")
    end
    
    function VineUI:createKeySystem(config)
        assert(type(config) == "table", "Expected a key system configuration")
        assert(type(config.check) == "function", "keySystem.check must be a function")
        assert(type(config.callback) == "function", "keySystem.callback must be a function")
        assert(config.onCopy == nil or type(config.onCopy) == "function", "keySystem.onCopy must be a function")
        assert(config.title == nil or type(config.title) == "string", "keySystem.title must be a string")
        assert(config.placeholder == nil or type(config.placeholder) == "string", "keySystem.placeholder must be a string")
    
        local parent = getParent(config)
        assert(not pendingKeySystem or not pendingKeySystem.Parent, "A key system is already open")
        pendingKeySystem = createKeySystem(parent, config, self, function()
            pendingKeySystem = nil
            self:safeCallback("keySystem.callback", config.callback)
        end)
    
        return pendingKeySystem
    end
    
    function VineUI.new(config)
        config = config or {}
        assert(config.keySystem == nil, "Use VineUI:createKeySystem() before creating a window")
        local parent = getParent(config)
        assert(not pendingKeySystem, "Complete the key check before creating a window")
        return createWindow(parent, config, VineUI)
    end
    
    function VineUI:createWindow(config)
        return VineUI.new(config)
    end
    
    return VineUI
end

-- Folder: modules
local v51 = Instance.new("Folder", VineUI)
v51.Name = "modules"

-- src\modules\backgroundBlur
local v39 = Instance.new('ModuleScript', v51)
v39.Name = "backgroundBlur"

Modules[v39] = function(script, require)
    local creator = require(script.Parent.creator)
    
    return function(window, strength, transparencyToken, themeTag)
        local success, instance = pcall(function()
            return creator.new("UIBlur", {
                Strength = Enum.UIBlurStrength[strength],
                Color = Color3.fromRGB(255, 255, 255),
                Transparency = 0,
                Enabled = false,
                themeTag = themeTag,
            })
        end)
    
        local effect = { instance = success and instance or nil, visible = false }
    
        function effect:setVisible(visible)
            self.visible = visible
            if self.instance then
                self.instance.Enabled = visible and (not window or window.blurEnabled)
            end
        end
    
        function effect:update()
            if not self.instance or not self.instance.Parent then
                return
            end
    
            self:setVisible(self.visible)
            if window and transparencyToken then
                local surface = self.instance.Parent
                local transparency = window.blurEnabled and creator.get(window:getTheme(), transparencyToken) or 0
                local fade = creator.activeFades[surface]
                if fade then
                    fade:setTransparency(surface, "BackgroundTransparency", transparency)
                else
                    surface.BackgroundTransparency = transparency
                end
            end
        end
    
        if success and window then
            window.blurEffects[effect] = true
            instance.Destroying:Once(function()
                window.blurEffects[effect] = nil
            end)
        end
    
        return effect
    end
end

-- src\modules\controlMetrics
local v40 = Instance.new('ModuleScript', v51)
v40.Name = "controlMetrics"

Modules[v40] = function(script, require)
    return {
        width = 184,
        height = 30,
        textSize = 15,
    }
end

-- src\modules\creator
local v41 = Instance.new('ModuleScript', v51)
v41.Name = "creator"

Modules[v41] = function(script, require)
    local defaults = require(script.Parent.defaultProperties)
    local tween = require(script.Parent.tween)
    
    local creator = { activeFades = setmetatable({}, { __mode = "kv" }) }
    local themePrefix = "VineUITheme_"
    local maxAliasDepth = 16
    
    -- Themes are flat tables keyed "group.name" ("surface.splash", "color.accent"), like
    -- Zed themes and VS Code colorCustomizations. A string value that is the key of another
    -- entry in the same theme is replaced by that entry's value, so entries can alias each
    -- other ("search.highlight" = "color.accent"). Any other string is kept as is.
    function creator.get(theme, key)
        local value = theme[key]
        for _ = 1, maxAliasDepth do
            if type(value) ~= "string" then
                break
            end
    
            local target = theme[value]
            if target == nil then
                break
            end
    
            value = target
        end
    
        return value
    end
    
    function creator.resolveTheme(theme)
        local resolved = {}
        for key in theme do
            resolved[key] = creator.get(theme, key)
        end
    
        return resolved
    end
    
    function creator.new(className, properties, children)
        local object = Instance.new(className)
        for key, value in defaults[className] or {} do
            object[key] = value
        end
    
        for key, value in properties or {} do
            if key ~= "Parent" and key ~= "themeTag" then
                object[key] = value
            end
        end
    
        for _, child in children or {} do
            child.Parent = object
        end
    
        if properties then
            for property, token in properties.themeTag or {} do
                if type(token) == "string" then
                    object:SetAttribute(themePrefix .. property, token)
                else
                    object[property] = token
                end
            end
    
            object.Parent = properties.Parent
        end
    
        return object
    end
    
    function creator.setTheme(root, theme, animated)
        local function apply(object)
            local colors
            for key, token in object:GetAttributes() do
                if key:sub(1, #themePrefix) == themePrefix then
                    local value = creator.get(theme, token)
                    if value ~= nil then
                        local property = key:sub(#themePrefix + 1)
                        if animated and typeof(value) == "Color3" then
                            colors = colors or {}
                            colors[property] = value
                        else
                            local fade = creator.activeFades[object]
                            if fade and type(value) == "number" and property:match("Transparency$") then
                                fade:setTransparency(object, property, value)
                            else
                                object[property] = value
                            end
                        end
                    end
                end
            end
    
            if colors then
                tween.play(object, colors, "theme")
            end
        end
    
        apply(root)
        for _, object in root:GetDescendants() do
            apply(object)
        end
    end
    
    function creator.addSignal(owner, signal, callback)
        local connection = signal:Connect(callback)
        table.insert(owner.connections, connection)
        return connection
    end
    
    function creator.disconnect(owner)
        for _, connection in owner.connections do
            connection:Disconnect()
        end
    
        table.clear(owner.connections)
    end
    
    return creator
end

-- src\modules\defaultProperties
local v42 = Instance.new('ModuleScript', v51)
v42.Name = "defaultProperties"

Modules[v42] = function(script, require)
    local font = Font.new("rbxassetid://11702779409")
    
    return {
        ScreenGui = { ResetOnSpawn = false, IgnoreGuiInset = true, ZIndexBehavior = Enum.ZIndexBehavior.Sibling },
        Frame = { BackgroundTransparency = 1, BorderSizePixel = 0 },
        ScrollingFrame = {
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ScrollBarThickness = 3,
            ScrollBarImageTransparency = 1,
            ScrollingDirection = Enum.ScrollingDirection.Y,
        },
        TextLabel = {
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            FontFace = font,
            TextXAlignment = Enum.TextXAlignment.Left,
        },
        TextButton = {
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            AutoButtonColor = false,
            FontFace = font,
        },
        TextBox = {
            BorderSizePixel = 0,
            ClearTextOnFocus = false,
            FontFace = font,
        },
        ImageLabel = { BackgroundTransparency = 1, BorderSizePixel = 0 },
    }
end

-- src\modules\interaction
local v43 = Instance.new('ModuleScript', v51)
v43.Name = "interaction"

Modules[v43] = function(script, require)
    local creator = require(script.Parent.creator)
    local tween = require(script.Parent.tween)
    
    local interaction = {}
    
    function interaction.bindHover(owner, target, update)
        local hovered = false
        local selected = false
        local active = false
    
        local function refresh()
            local nextActive = hovered or selected
            if nextActive ~= active then
                active = nextActive
                update(active)
            end
        end
    
        creator.addSignal(owner, target.MouseEnter, function()
            hovered = true
            refresh()
        end)
    
        creator.addSignal(owner, target.MouseLeave, function()
            hovered = false
            refresh()
        end)
    
        creator.addSignal(owner, target.SelectionGained, function()
            selected = true
            refresh()
        end)
    
        creator.addSignal(owner, target.SelectionLost, function()
            selected = false
            refresh()
        end)
    end
    
    function interaction.bindFlash(owner, button)
        local flash = creator.new("UIStroke", {
            Name = "ClickFlash",
            ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
            Thickness = 1.5,
            Transparency = 1,
            Parent = button,
            themeTag = { Color = "color.accent" },
        })
    
        local motion
        creator.addSignal(owner, button.Activated, function()
            if motion then
                motion:Cancel()
            end
    
            flash.Transparency = 0.18
            motion = tween.play(flash, { Transparency = 1 }, "clickFlash")
        end)
    end
    
    return interaction
end

-- src\modules\presets
local v44 = Instance.new('ModuleScript', v51)
v44.Name = "presets"

Modules[v44] = function(script, require)
    return {
        hover = TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
        toggleStretch = TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
        toggleSettle = TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
        toggleColor = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
        clickFlash = TweenInfo.new(0.4, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
        press = TweenInfo.new(0.09, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
        show = TweenInfo.new(0.24, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
        hide = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut),
        resize = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
        tabGlide = TweenInfo.new(0.27, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out),
        tabStretch = TweenInfo.new(0.4, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
        tabShrink = TweenInfo.new(0.1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
        pageIn = TweenInfo.new(0.24, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
        pageOut = TweenInfo.new(0.18, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
        theme = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
        notification = TweenInfo.new(0.27, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
        searchHighlight = TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
        snap = TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
    }
end

-- src\modules\resizeLayout
local v45 = Instance.new('ModuleScript', v51)
v45.Name = "resizeLayout"

Modules[v45] = function(script, require)
    local resizeLayout = {}
    
    local function resizeAxis(first, last, delta, direction, minimum, length, grip)
        if direction < 0 then
            local latest = math.min(last - minimum, math.max(first, length - grip))
            first = math.clamp(first + delta, math.min(first, 0, latest), latest)
        elseif direction > 0 then
            local earliest = first + minimum
            last = math.clamp(last + delta, earliest, math.max(last, length, earliest))
        end
    
        return first, last
    end
    
    function resizeLayout.getBounds(position, size, direction, delta, viewport)
        local minWidth = math.min(360, size.X, math.max(1, viewport.X * 0.8))
        local minHeight = math.min(300, size.Y, math.max(1, viewport.Y * 0.75))
        local left, right = resizeAxis(position.X, position.X + size.X, delta.X, direction.X, minWidth, viewport.X, 96)
        local top, bottom = resizeAxis(position.Y, position.Y + size.Y, delta.Y, direction.Y, minHeight, viewport.Y, 28)
    
        left, right = math.round(left), math.round(right)
        top, bottom = math.round(top), math.round(bottom)
        return Vector2.new(left, top), Vector2.new(math.max(1, right - left), math.max(1, bottom - top))
    end
    
    return resizeLayout
end

-- src\modules\scrollbar
local v46 = Instance.new('ModuleScript', v51)
v46.Name = "scrollbar"

Modules[v46] = function(script, require)
    local creator = require(script.Parent.creator)
    local tween = require(script.Parent.tween)
    
    local idleTime = 1
    
    return function(frame)
        local transparency = creator.new("NumberValue", { Value = frame.ScrollBarImageTransparency, Parent = frame })
        local motion, timer, hideAt
    
        transparency:GetPropertyChangedSignal("Value"):Connect(function()
            local fade = creator.activeFades[frame]
            if fade then
                fade:setTransparency(frame, "ScrollBarImageTransparency", transparency.Value)
            else
                frame.ScrollBarImageTransparency = transparency.Value
            end
        end)
    
        local function animate(target, preset)
            if motion then
                motion:Cancel()
            end
    
            motion = tween.play(transparency, { Value = target }, preset)
        end
    
        local function hide()
            local remaining = hideAt - os.clock()
            if remaining > 0 then
                timer = task.delay(remaining, hide)
                return
            end
    
            timer = nil
            animate(1, "hide")
        end
    
        local function reveal()
            hideAt = os.clock() + idleTime
            if not timer then
                animate(0.5, "hover")
                timer = task.delay(idleTime, hide)
            end
        end
    
        frame.MouseEnter:Connect(reveal)
        frame.MouseMoved:Connect(reveal)
        frame.MouseWheelForward:Connect(reveal)
        frame.MouseWheelBackward:Connect(reveal)
        frame.Destroying:Connect(function()
            if timer then
                task.cancel(timer)
            end
    
            if motion then
                motion:Cancel()
            end
        end)
    end
end

-- src\modules\searchIndex
local v47 = Instance.new('ModuleScript', v51)
v47.Name = "searchIndex"

Modules[v47] = function(script, require)
    local searchIndex = {}
    
    function searchIndex.path(option)
        local parts = {}
        local parent = option.parent
    
        while parent do
            if parent.title and parent.title ~= "" then
                table.insert(parts, 1, parent.title)
            end
    
            parent = parent.parent
        end
    
        return table.concat(parts, "/")
    end
    
    local function score(option, query)
        local title, flag = option.name:lower(), option.flag:lower()
        if title == query or flag == query then
            return 0
        end
    
        if title:sub(1, #query) == query or flag:sub(1, #query) == query then
            return 1
        end
    
        for word in query:gmatch("%S+") do
            if not (title:find(word, 1, true) or flag:find(word, 1, true)) then
                return nil
            end
        end
    
        return 2
    end
    
    function searchIndex.getResults(library, window, input)
        local query = input:lower():match("^%s*(.-)%s*$")
        local history, matches, seen = {}, {}, {}
    
        if query == "" then
            for _, flag in library.searchHistory do
                local option = library.options[flag]
                if option and option.window == window and not seen[flag] then
                    table.insert(history, option)
                    seen[flag] = true
                end
            end
        end
    
        for flag, option in library.options do
            if option.window == window and not seen[flag] then
                local rank = query == "" and 0 or score(option, query)
                if rank then
                    table.insert(matches, { option = option, rank = rank })
                end
            end
        end
    
        table.sort(matches, function(a, b)
            if a.rank ~= b.rank then
                return a.rank < b.rank
            end
    
            local left, right = a.option.name:lower(), b.option.name:lower()
            return left < right or (left == right and a.option.flag < b.option.flag)
        end)
    
        local results = {}
        local limit = query == "" and 6 or 20
    
        for index = 1, math.min(limit, #matches) do
            results[index] = matches[index].option
        end
    
        return history, results
    end
    
    function searchIndex.record(library, flag)
        local history = library.searchHistory
        local existing = table.find(history, flag)
    
        if existing then
            table.remove(history, existing)
        end
    
        table.insert(history, 1, flag)
        if #history > 10 then
            table.remove(history)
        end
    end
    
    return searchIndex
end

-- src\modules\snapLayout
local v48 = Instance.new('ModuleScript', v51)
v48.Name = "snapLayout"

Modules[v48] = function(script, require)
    local snapLayout = {}
    
    local edgeThreshold = 20
    local cornerThreshold = 60
    
    local function region(x, y, width, height)
        return {
            position = UDim2.fromScale(x, y),
            size = UDim2.fromScale(width, height),
        }
    end
    
    local regions = {
        top = region(0, 0, 1, 1),
        left = region(0, 0, 0.5, 1),
        right = region(0.5, 0, 0.5, 1),
        topLeft = region(0, 0, 0.5, 0.5),
        topRight = region(0.5, 0, 0.5, 0.5),
        bottomLeft = region(0, 0.5, 0.5, 0.5),
        bottomRight = region(0.5, 0.5, 0.5, 0.5),
    }
    
    function snapLayout.getEdge(pointer, viewport)
        local x, y = pointer.X, pointer.Y
        if viewport.X <= 0 or viewport.Y <= 0 or x < 0 or y < 0 or x > viewport.X or y > viewport.Y then
            return nil
        end
    
        local fromRight = viewport.X - x
        local fromBottom = viewport.Y - y
        local cornerWidth = math.min(cornerThreshold, viewport.X / 2)
        local cornerHeight = math.min(cornerThreshold, viewport.Y / 2)
    
        if x <= cornerWidth then
            if y <= cornerHeight then
                return "topLeft"
            elseif fromBottom <= cornerHeight then
                return "bottomLeft"
            end
        elseif fromRight <= cornerWidth then
            if y <= cornerHeight then
                return "topRight"
            elseif fromBottom <= cornerHeight then
                return "bottomRight"
            end
        end
    
        if y <= edgeThreshold then
            return "top"
        elseif x <= edgeThreshold then
            return "left"
        elseif fromRight <= edgeThreshold then
            return "right"
        end
    
        return nil
    end
    
    function snapLayout.getRegion(edge)
        return regions[edge]
    end
    
    return snapLayout
end

-- src\modules\tween
local v49 = Instance.new('ModuleScript', v51)
v49.Name = "tween"

Modules[v49] = function(script, require)
    local tweenService = game:GetService("TweenService")
    local presets = require(script.Parent.presets)
    
    local tween = {}
    
    function tween.play(target, properties, preset)
        local animation = tweenService:Create(target, presets[preset], properties)
        animation:Play()
        return animation
    end
    
    return tween
end

-- src\modules\visibilityFade
local v50 = Instance.new('ModuleScript', v51)
v50.Name = "visibilityFade"

Modules[v50] = function(script, require)
    local creator = require(script.Parent.creator)
    local tween = require(script.Parent.tween)
    
    local propertiesByClass = {
        TextLabel = { "TextTransparency", "TextStrokeTransparency" },
        TextButton = { "TextTransparency", "TextStrokeTransparency" },
        TextBox = { "TextTransparency", "TextStrokeTransparency" },
        ImageLabel = { "ImageTransparency" },
        ImageButton = { "ImageTransparency" },
        ScrollingFrame = { "ScrollBarImageTransparency" },
        UIStroke = { "Transparency" },
        UIShadow = { "Transparency" },
    }
    
    return function(owner, root, onChanged, excluded)
        local fade = { active = false, amount = creator.new("NumberValue", { Value = 1, Parent = root }) }
        local originals = {}
        local activeBlur
    
        local function apply(object, properties)
            local amount = fade.amount.Value
            for property, original in properties do
                object[property] = original + (1 - original) * amount
            end
        end
    
        local function captureProperties(object)
            local properties = {}
            if object:IsA("GuiObject") then
                properties.BackgroundTransparency = object.BackgroundTransparency
            end
    
            for _, property in propertiesByClass[object.ClassName] or {} do
                properties[property] = object[property]
            end
    
            return properties
        end
    
        function fade:capture()
            self.active = true
            local current = {}
    
            local function visit(object)
                if object == excluded then
                    return
                end
    
                local properties = originals[object] or captureProperties(object)
                if next(properties) then
                    current[object] = properties
                    creator.activeFades[object] = fade
                    apply(object, properties)
                end
    
                for _, child in object:GetChildren() do
                    visit(child)
                end
            end
    
            visit(root)
            for object in originals do
                if not current[object] and creator.activeFades[object] == fade then
                    creator.activeFades[object] = nil
                end
            end
    
            originals = current
        end
    
        function fade:setTransparency(object, property, value)
            if self.active then
                local properties = originals[object] or captureProperties(object)
                originals[object] = properties
                creator.activeFades[object] = fade
                properties[property] = value
                apply(object, properties)
            else
                object[property] = value
            end
        end
    
        function fade:reset()
            self.active = false
            for object, properties in originals do
                if creator.activeFades[object] == fade then
                    creator.activeFades[object] = nil
                end
    
                if object.Parent then
                    for property, value in properties do
                        object[property] = value
                    end
                end
            end
    
            table.clear(originals)
        end
    
        function fade:cancel()
            local motion = self.animation
            self.animation = nil
            activeBlur = nil
    
            if motion then
                motion:Cancel()
            end
        end
    
        function fade:play(visible, blur, onComplete)
            self:cancel()
            activeBlur = blur
    
            if blur.instance then
                blur.instance.Transparency = self.amount.Value
                if visible then
                    blur:setVisible(true)
                end
            end
    
            local motion = tween.play(self.amount, { Value = visible and 0 or 1 }, visible and "show" or "hide")
            self.animation = motion
            motion.Completed:Once(function(state)
                if state ~= Enum.PlaybackState.Completed or self.animation ~= motion then
                    return
                end
    
                self.animation = nil
                activeBlur = nil
    
                if blur.instance then
                    blur.instance.Transparency = self.amount.Value
                    blur:setVisible(visible)
                end
    
                onComplete()
            end)
    
            return motion
        end
    
        creator.addSignal(owner, fade.amount:GetPropertyChangedSignal("Value"), function()
            if activeBlur and activeBlur.instance then
                activeBlur.instance.Transparency = fade.amount.Value
            end
    
            for object, properties in originals do
                if object.Parent then
                    apply(object, properties)
                end
            end
    
            if onChanged then
                onChanged(fade.amount.Value)
            end
        end)
    
        return fade
    end
end

-- Folder: themes
local v55 = Instance.new("ModuleScript", VineUI)
v55.Name = "themes"

-- src\themes\dark
local v52 = Instance.new('ModuleScript', v55)
v52.Name = "dark"

Modules[v52] = function(script, require)
    return {
        ["color.text"] = Color3.fromRGB(250, 249, 245),
        ["color.muted"] = Color3.fromHex("BFC7DD"),
        ["color.accent"] = Color3.fromHex("7C83FD"),
        ["color.onAccent"] = Color3.fromHex("101226"),
        ["color.focusRing"] = "color.accent",
        ["color.stroke"] = Color3.fromHex("666077"),
        ["color.glyph"] = Color3.fromHex("D4D7FF"),
        ["color.shadow"] = Color3.fromRGB(8, 6, 25),
        ["color.layer"] = Color3.fromHex("FFFFFF"),
    
        ["surface.window"] = Color3.fromHex("171923"),
        ["surface.splash"] = Color3.fromHex("171923"),
        ["surface.panel"] = Color3.fromHex("222637"),
        ["surface.card"] = Color3.fromHex("25293A"),
        ["surface.field"] = Color3.fromHex("30364A"),
        ["surface.hero"] = Color3.fromHex("292D4A"),
        ["surface.notification"] = Color3.fromRGB(22, 24, 34),
        ["surface.search"] = Color3.fromRGB(22, 24, 34),
        ["surface.transparency"] = 0.2,
        ["surface.insetEnabled"] = false,
        ["surface.insetTransparency"] = 0.9,
    
        ["notification.transparency"] = 0.2,
    
        ["input.transparency"] = 0.95,
    
        ["card.transparency"] = 0.94,
        ["card.shadowTransparency"] = 0.98,
    
        ["field.transparency"] = 0.96,
    
        ["tab.hoverTransparency"] = 0.97,
    
        ["button.hoverTransparency"] = 0.93,
        ["button.pressTransparency"] = 0.88,
    
        ["resize.hoverTransparency"] = 0.9,
        ["resize.pressTransparency"] = 0.85,
    
        ["chart.fill"] = Color3.fromHex("505880"),
    
        ["switch.off"] = Color3.fromRGB(97, 81, 112),
        ["switch.thumb"] = Color3.fromHex("FFFFFF"),
    
        ["status.running"] = Color3.fromHex("2AC36B"),
    
        ["search.backdrop"] = Color3.fromRGB(0, 0, 0),
        ["search.backdropTransparency"] = 0.8,
        ["search.backdropBlurColor"] = Color3.fromRGB(255, 255, 255),
        ["search.backdropBlurTransparency"] = 0.7,
        ["search.transparency"] = 0.35,
        ["search.shadow"] = "color.shadow",
        ["search.shadowTransparency"] = 0.75,
        ["search.strokeTransparency"] = 0.2,
        ["search.query"] = "color.accent",
        ["search.queryTransparency"] = 0.8,
        ["search.highlight"] = "color.accent",
        ["search.highlightTransparency"] = 0.8,
        ["search.opaqueTransparency"] = 0,
        ["search.hiddenTransparency"] = 1,
    
        ["snap.preview"] = Color3.new(1, 1, 1),
    }
end

-- src\themes\init

Modules[v55] = function(script, require)
    return {
        default = "light",
        dark = require(script.dark),
        light = require(script.light),
    }
end

-- src\themes\light
local v54 = Instance.new('ModuleScript', v55)
v54.Name = "light"

Modules[v54] = function(script, require)
    return {
        ["color.text"] = Color3.fromHex("1A2040"),
        ["color.muted"] = Color3.fromHex("515C82"),
        ["color.accent"] = Color3.fromHex("7C83FD"),
        ["color.onAccent"] = Color3.fromHex("101226"),
        ["color.focusRing"] = Color3.fromHex("6259AD"),
        ["color.stroke"] = Color3.fromHex("B9AFCF"),
        ["color.glyph"] = Color3.fromHex("454DA5"),
        ["color.shadow"] = Color3.fromHex("273367"),
        ["color.layer"] = Color3.fromHex("FFFFFF"),
    
        ["surface.window"] = Color3.fromRGB(232, 233, 239),
        ["surface.splash"] = Color3.fromRGB(248, 249, 255),
        ["surface.panel"] = Color3.fromHex("E8EBF7"),
        ["surface.card"] = Color3.fromHex("E5E9F6"),
        ["surface.field"] = Color3.fromHex("F9FAFF"),
        ["surface.hero"] = Color3.fromHex("E5E5FA"),
        ["surface.notification"] = Color3.fromRGB(247, 248, 255),
        ["surface.search"] = Color3.fromRGB(248, 249, 255),
        ["surface.transparency"] = 0.2,
        ["surface.insetEnabled"] = true,
        ["surface.insetTransparency"] = 0.9,
    
        ["notification.transparency"] = 0.2,
    
        ["input.transparency"] = 0.58,
    
        ["card.transparency"] = 0.65,
        ["card.shadowTransparency"] = 0.96,
    
        ["field.transparency"] = 0.72,
    
        ["tab.hoverTransparency"] = 0.82,
    
        ["button.hoverTransparency"] = 0.94,
        ["button.pressTransparency"] = 0.89,
    
        ["resize.hoverTransparency"] = 0.9,
        ["resize.pressTransparency"] = 0.85,
    
        ["chart.fill"] = Color3.fromHex("C5C8F3"),
    
        ["switch.off"] = Color3.fromHex("CFD4E6"),
        ["switch.thumb"] = Color3.fromHex("FFFFFF"),
    
        ["status.running"] = Color3.fromHex("2AC36B"),
    
        ["search.backdrop"] = Color3.fromRGB(0, 0, 0),
        ["search.backdropTransparency"] = 0.8,
        ["search.backdropBlurColor"] = Color3.fromRGB(255, 255, 255),
        ["search.backdropBlurTransparency"] = 0.7,
        ["search.transparency"] = 0.35,
        ["search.shadow"] = Color3.fromRGB(127, 127, 127),
        ["search.shadowTransparency"] = 0.75,
        ["search.strokeTransparency"] = 0.2,
        ["search.query"] = Color3.fromRGB(253, 253, 253),
        ["search.queryTransparency"] = 0.5,
        ["search.highlight"] = Color3.fromRGB(253, 253, 253),
        ["search.highlightTransparency"] = 0.5,
        ["search.opaqueTransparency"] = 0,
        ["search.hiddenTransparency"] = 1,
    
        ["snap.preview"] = Color3.new(0, 0, 0),
    }
end

local Cache = {}
local Loading = {}
local OldRequire = require

function Require(target)
    if Modules[target] ~= nil then
        if Cache[target] == Loading then
            error("Circular require detected: " .. target:GetFullName())
        end

        if Cache[target] ~= nil then
            return Cache[target]
        end

        Cache[target] = Loading

        local factory = Modules[target]
        local result = factory(target, Require)

        if result == nil then
            error("ModuleScript '" .. target:GetFullName() .. "' did not return exactly one value", 2)
        end

        Cache[target] = result

        return result
    end

    return OldRequire(target)
end

return Require(VineUI)
