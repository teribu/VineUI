-- This file was @auto-generated using @teribu's Luau Bundler v1.3.0.
-- Don't try to edit this file, that's stupid.

--[[
VineUI folder tree:
Folder: components
src\components\button
src\components\dialog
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
src\modules\getIcon
src\modules\interaction
src\modules\lucideIcons
src\modules\presets
src\modules\resizeLayout
src\modules\scrollbar
src\modules\searchIndex
src\modules\snapLayout
src\modules\tween
src\modules\vindex
src\modules\visibilityFade
Folder: themes
src\themes\dark
src\themes\init
src\themes\light
]]

local Modules = {}
local Links = {}
local VineUI = Instance.new("ModuleScript")
VineUI.Name = "VineUI"

-- Folder: components
local v21 = Instance.new("Folder", VineUI)
v21.Name = "components"

-- src\components\button
local v1 = Instance.new('ModuleScript', v21)
v1.Name = "button"
Links["@self/components/button"] = v1

Modules[v1] = function(script, require)
    local creator = require("@self/modules/creator")
    local getIcon = require("@self/modules/getIcon")
    local interaction = require("@self/modules/interaction")
    local tween = require("@self/modules/tween")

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
            Text = config.text or "",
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

        if config.icon or config.image then
            local properties = {
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.fromScale(0.5, 0.5),
                Parent = button,
                themeTag = { ImageColor3 = style.text },
            }

            local icon = getIcon(config.icon, 20, properties)
            if icon and button.Text ~= "" then
                button.TextTruncate = Enum.TextTruncate.AtEnd
                new("UIPadding", {
                    PaddingLeft = UDim.new(0, 32),
                    PaddingRight = UDim.new(0, 8),
                    Parent = button,
                })
                icon.Position = UDim2.new(0, -14, 0.5, 0)
            elseif not icon and config.image then
                properties.Name = "Icon"
                properties.Image = config.image
                properties.Size = UDim2.fromOffset(20, 20)
                new("ImageLabel", properties)
            end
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

-- src\components\dialog
local v2 = Instance.new('ModuleScript', v21)
v2.Name = "dialog"
Links["@self/components/dialog"] = v2

Modules[v2] = function(script, require)
    local userInputService = game:GetService("UserInputService")

    local createVisibilityFade = require("@self/modules/visibilityFade")
    local creator = require("@self/modules/creator")
    local getIcon = require("@self/modules/getIcon")
    local interaction = require("@self/modules/interaction")
    local tween = require("@self/modules/tween")
    local vindex = require("@self/modules/vindex")
    local text = require("@self/components/text")

    local new = creator.new
    local addSignal = creator.addSignal
    local padding = 20
    local gap = 12
    local buttonHeight = 38
    local inputTypes = Enum.UserInputType

    return function(window, search, holder, fade)
        local dialog = { connections = {}, active = false }
        local ignoreReturn = {}
        local config, remember, checked, accept
        local width, maxHeight
        local updateButtons = {}
        local fillMotion

        dialog.panel = new("Frame", {
            Name = "Dialog",
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5),
            BackgroundTransparency = 0,
            Active = true,
            Visible = false,
            Parent = holder,
            themeTag = { BackgroundColor3 = "dialog.surface" },
        }, {
            new("UIPadding", {
                PaddingLeft = UDim.new(0, padding),
                PaddingRight = UDim.new(0, padding),
                PaddingTop = UDim.new(0, padding),
                PaddingBottom = UDim.new(0, padding),
            }),
            new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, gap) }),
            new("UICorner", { CornerRadius = UDim.new(0, 16) }),
            new("UIStroke", { themeTag = { Color = "dialog.stroke", Transparency = "dialog.strokeTransparency" } }),
        })

        local layout = new("UIListLayout", {
            SortOrder = Enum.SortOrder.LayoutOrder,
            Padding = UDim.new(0, gap),
        })

        local body = new("Frame", {
            Name = "Content",
            LayoutOrder = 1,
            ClipsDescendants = false,
            Parent = dialog.panel,
        }, { layout })
        local scroll = new("ScrollingFrame", {
            Name = "ContentScroll",
            LayoutOrder = 1,
            CanvasSize = UDim2.fromOffset(0, 0),
            ScrollBarImageTransparency = 0.2,
            Active = true,
            themeTag = { ScrollBarImageColor3 = "color.muted" },
        })

        local title = text(body, { name = "Title", text = "", textSize = 20, weight = Enum.FontWeight.SemiBold, order = 1 })
        local description = text(body, { name = "Description", text = "", textSize = 15, color = "color.muted", order = 2 })
        local checkbox = new("TextButton", {
            Name = "Remember",
            Text = "",
            LayoutOrder = 3,
            Size = UDim2.new(1, 0, 0, 30),
            BackgroundTransparency = 1,
            Selectable = false,
            Parent = body,
        }, {
            new("UIPadding", { PaddingLeft = UDim.new(0, 4), PaddingRight = UDim.new(0, 4) }),
            new("UIListLayout", {
                FillDirection = Enum.FillDirection.Horizontal,
                VerticalAlignment = Enum.VerticalAlignment.Center,
                SortOrder = Enum.SortOrder.LayoutOrder,
                Padding = UDim.new(0, 9),
            }),
        })

        local border = new("UIStroke", { Thickness = 1, themeTag = { Color = "dialog.checkboxStroke" } })
        local box = new("Frame", {
            Name = "Box",
            LayoutOrder = 1,
            Size = UDim2.fromOffset(18, 18),
            Parent = checkbox,
            themeTag = { BackgroundColor3 = "dialog.checkbox", BackgroundTransparency = "dialog.checkboxTransparency" },
        }, { new("UICorner", { CornerRadius = UDim.new(0, 5) }), border })
        local check = getIcon("check", 16, {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5),
            ImageTransparency = 1,
            Parent = box,
            themeTag = { ImageColor3 = "dialog.check" },
        })

        local label = text(checkbox, { text = "Don't ask again", textSize = 15, order = 2 })
        label.Size = UDim2.fromScale(0, 0)
        new("UIFlexItem", { FlexMode = Enum.UIFlexMode.Fill, Parent = label })

        -- The panel fade owns the final transparency, including during a rapid toggle.
        local motionScale = new("UIScale", { Scale = 0.965, Parent = check })
        local checkFade = createVisibilityFade(dialog, check, function(amount)
            motionScale.Scale = 1 - amount * 0.035
            fade:setTransparency(check, "ImageTransparency", amount)
        end)

        local fill = new("NumberValue", { Value = 1, Parent = box })
        addSignal(dialog, fill:GetPropertyChangedSignal("Value"), function()
            fade:setTransparency(box, "BackgroundTransparency", fill.Value)
        end)

        local function updateBox(animate)
            local color = checked and "dialog.checkboxChecked" or "dialog.checkbox"
            local transparency = color .. "Transparency"
            local theme = window:getTheme()
            local target = creator.get(theme, transparency)

            if fillMotion then
                fillMotion:Cancel()
                fillMotion = nil
            end

            box:SetAttribute("VineUITheme_BackgroundColor3", color)
            box:SetAttribute("VineUITheme_BackgroundTransparency", transparency)
            border:SetAttribute("VineUITheme_Color", checked and "dialog.checkboxChecked" or "dialog.checkboxStroke")
            creator.setTheme(box, theme, animate)

            if animate then
                fade:setTransparency(box, "BackgroundTransparency", fill.Value)
                fillMotion = tween.play(fill, { Value = target }, checked and "show" or "hide")
            else
                fill.Value = target
            end
        end

        function dialog:applyTheme()
            if self.active then
                updateBox(false)
                for _, update in updateButtons do
                    update(false)
                end
            end
        end

        local function setChecked(value, animate)
            checked = value
            updateBox(animate)

            if animate then
                checkFade:play(value, nil, function() end)
            else
                checkFade:cancel()
                checkFade.amount.Value = value and 0 or 1
            end
        end

        addSignal(dialog, checkbox.Activated, function()
            if dialog.active then
                setChecked(not checked, true)
            end
        end)

        local actions = new("Frame", {
            Name = "Actions",
            LayoutOrder = 2,
            Size = UDim2.new(1, 0, 0, buttonHeight),
            Parent = dialog.panel,
        }, {
            new("UIListLayout", {
                FillDirection = Enum.FillDirection.Horizontal,
                SortOrder = Enum.SortOrder.LayoutOrder,
                HorizontalFlex = Enum.UIFlexAlignment.Fill,
                Padding = UDim.new(0, gap),
            }),
        })

        local function actionButton(accepts)
            local button = new("TextButton", {
                Name = accepts and "Yes" or "No",
                LayoutOrder = accepts and 1 or 2,
                Size = UDim2.fromScale(0, 1),
                TextScaled = true,
                TextWrapped = true,
                BackgroundTransparency = 0,
                Selectable = false,
                Parent = actions,
            }, {
                new("UICorner", { CornerRadius = UDim.new(0, 8) }),
                new("UITextSizeConstraint", { MaxTextSize = 16 }),
                new("UIPadding", { PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 6) }),
            })

            local highlighted = false
            local pressedInput, motion
            local amount = new("NumberValue", { Parent = button })

            addSignal(dialog, amount:GetPropertyChangedSignal("Value"), function()
                fade:setTransparency(button, "BackgroundTransparency", amount.Value)
            end)

            local function update(animate, reset)
                if reset then
                    pressedInput = nil
                    highlighted = false
                end

                if motion then
                    motion:Cancel()
                    motion = nil
                end

                local base = accepts == accept and "dialog.focus" or "dialog.button"
                local state = pressedInput and "Press" or highlighted and "Hover" or ""
                local target = creator.get(window:getTheme(), base .. state .. "Transparency")

                if animate then
                    motion = tween.play(amount, { Value = target }, pressedInput and "press" or "hover")
                else
                    amount.Value = target
                    fade:setTransparency(button, "BackgroundTransparency", target)
                end
            end

            updateButtons[button] = update
            interaction.bindHover(dialog, button, function(active)
                highlighted = active
                if dialog.active then
                    update(true)
                end
            end)

            addSignal(dialog, button.InputBegan, function(input)
                if
                    dialog.active
                    and not pressedInput
                    and (input.UserInputType == inputTypes.MouseButton1 or input.UserInputType == inputTypes.Touch)
                then
                    pressedInput = input
                    update(true)
                end
            end)

            local function endPress(input)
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

                    if dialog.active then
                        update(true)
                    end
                end
            end

            addSignal(dialog, button.InputEnded, endPress)
            -- A touch can end outside the button without a local InputEnded.
            addSignal(dialog, userInputService.InputEnded, endPress)
            addSignal(dialog, button.MouseLeave, function()
                if pressedInput and pressedInput.UserInputType == inputTypes.MouseButton1 then
                    pressedInput = nil
                    if dialog.active then
                        update(true)
                    end
                end
            end)

            -- Like Button, let Activated validate the release for mouse and touch.
            addSignal(dialog, button.Activated, function()
                dialog:answer(accepts)
            end)

            return button
        end

        local yes, no = actionButton(true), actionButton(false)
        local function focus(value, reset)
            accept = value
            for _, button in { yes, no } do
                local focused = (button == yes) == value
                button:SetAttribute("VineUITheme_BackgroundColor3", focused and "dialog.focus" or "dialog.button")
                button:SetAttribute("VineUITheme_TextColor3", focused and "dialog.focusText" or "dialog.buttonText")
                creator.setTheme(button, window:getTheme())
                updateButtons[button](false, reset)
            end
        end

        local function updateHeight()
            if not width then
                return
            end

            -- The button and the layout share the window scale and the entrance animation.
            local scale = yes.AbsoluteSize.Y / buttonHeight
            local contentHeight = scale > 0 and math.ceil(layout.AbsoluteContentSize.Y / scale) or 0
            local fixedHeight = padding * 2 + gap + buttonHeight
            local bodyHeight = math.min(math.max(contentHeight, 28), math.max(1, maxHeight - fixedHeight))

            if contentHeight > bodyHeight then
                scroll.Size = UDim2.new(1, 0, 0, bodyHeight)
                scroll.CanvasSize = UDim2.fromOffset(0, contentHeight)

                if body.Parent ~= scroll then
                    scroll.Parent = dialog.panel
                    body.Parent = scroll
                    creator.setTheme(scroll, window:getTheme())

                    if fade.active then
                        fade:capture()
                    end
                end
            elseif body.Parent == scroll then
                body.Parent = dialog.panel
                scroll.Parent = nil
                scroll.CanvasPosition = Vector2.zero
            end

            body.Size = UDim2.new(1, 0, 0, math.max(contentHeight, bodyHeight))
            dialog.panel.Size = UDim2.fromOffset(width, bodyHeight + fixedHeight)
        end

        function dialog:resize(availableWidth, availableHeight)
            width, maxHeight = math.min(availableWidth, 440), availableHeight
            updateHeight()
        end

        addSignal(dialog, layout:GetPropertyChangedSignal("AbsoluteContentSize"), updateHeight)
        addSignal(dialog, yes:GetPropertyChangedSignal("AbsoluteSize"), updateHeight)

        addSignal(dialog, userInputService.InputEnded, function(input)
            ignoreReturn[input.KeyCode] = nil
        end)

        addSignal(dialog, userInputService.WindowFocused, function()
            for key in ignoreReturn do
                if not userInputService:IsKeyDown(key) then
                    ignoreReturn[key] = nil
                end
            end
        end)

        function dialog:open(options)
            if
                self.active
                or window.closing
                or window.destroyed
                or window.loading
                or window.loadFailed
                or type(options) ~= "table"
            then
                return false
            end

            local flag = options.rememberFlag
            local option

            if type(flag) == "string" then
                option = vindex.resolve(window.library.options, window, flag)
            end

            if flag ~= nil and (not option or option.vindexKind ~= "toggle") then
                return false
            end

            -- FocusLost can open the dialog before InputBegan arrives for the same press.
            table.clear(ignoreReturn)
            for _, key in { Enum.KeyCode.Return, Enum.KeyCode.KeypadEnter } do
                if userInputService:IsKeyDown(key) then
                    ignoreReturn[key] = true
                end
            end

            config, remember = options, option
            self.active = true
            title.Text = options.title or "Confirm"
            description.Text = options.description or ""
            description.Visible = description.Text ~= ""
            no.Text = options.noText or "No"
            yes.Text = options.yesText or "Yes"
            checkbox.Visible = option ~= nil
            scroll.CanvasPosition = Vector2.zero
            setChecked(false, false)
            focus(true, true)

            if not search:show(self.panel) then
                self.active = false
                table.clear(ignoreReturn)
                config, remember = nil, nil
                return false
            end

            return true
        end

        function dialog:answer(accepted)
            if not self.active or window.destroyed then
                return
            end

            local options, option = config, remember
            self.active = false
            table.clear(ignoreReturn)
            config, remember = nil, nil
            local closing = search:setOpen(false)

            if accepted and checked and option and window.library.options[option.storageKey or option.flag] == option then
                option:setValue(true, true)
            end

            local callback = if accepted then options.onYes else options.onNo
            if callback and not window.destroyed then
                -- Let the exit finish before a callback such as Vindex close destroys the window.
                closing.Completed:Once(function()
                    if not window.destroyed then
                        window.library:safeCallback("window.dialog", callback)
                    end
                end)
            end
        end

        function dialog:handleKey(key)
            if key == Enum.KeyCode.Escape then
                self:answer(false)
            elseif key == Enum.KeyCode.Return or key == Enum.KeyCode.KeypadEnter then
                if not next(ignoreReturn) then
                    self:answer(accept)
                end
            elseif
                key == Enum.KeyCode.Tab
                or key == Enum.KeyCode.Left
                or key == Enum.KeyCode.Right
                or key == Enum.KeyCode.Up
                or key == Enum.KeyCode.Down
            then
                focus(not accept)
            end
        end

        function dialog:destroy()
            self.active = false
            table.clear(ignoreReturn)
            config, remember = nil, nil
            creator.disconnect(self)

            checkFade:cancel()
            if fillMotion then
                fillMotion:Cancel()
            end

            scroll:Destroy()
        end

        return dialog
    end
end

-- src\components\dragHandle
local v3 = Instance.new('ModuleScript', v21)
v3.Name = "dragHandle"
Links["@self/components/dragHandle"] = v3

Modules[v3] = function(script, require)
    local userInputService = game:GetService("UserInputService")

    local creator = require("@self/modules/creator")
    local interaction = require("@self/modules/interaction")
    local tween = require("@self/modules/tween")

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
local v4 = Instance.new('ModuleScript', v21)
v4.Name = "dropdownControl"
Links["@self/components/dropdownControl"] = v4

Modules[v4] = function(script, require)
    local creator = require("@self/modules/creator")
    local getIcon = require("@self/modules/getIcon")
    local button = require("@self/components/button")
    local metrics = require("@self/modules/controlMetrics")
    local tween = require("@self/modules/tween")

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

        local iconSize, gap = 12, 6
        local leftPadding = 0.05
        new("UIPadding", {
            PaddingLeft = UDim.new(leftPadding, 0),
            Parent = dropdown.trigger,
        })
        new("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            HorizontalAlignment = Enum.HorizontalAlignment.Center,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            SortOrder = Enum.SortOrder.LayoutOrder,
            Padding = UDim.new(0, gap),
            Parent = dropdown.trigger,
        })
        getIcon("chevron-down", iconSize, {
            LayoutOrder = 2,
            Parent = dropdown.trigger,
            themeTag = { ImageColor3 = "color.text" },
        })
        local selectionLabel = new("TextLabel", {
            Name = "SelectionLabel",
            LayoutOrder = 1,
            AutomaticSize = Enum.AutomaticSize.X,
            Size = UDim2.fromOffset(0, metrics.height),
            TextSize = dropdown.trigger.TextSize,
            TextXAlignment = Enum.TextXAlignment.Center,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Parent = dropdown.trigger,
            themeTag = { TextColor3 = "color.text" },
        }, {
            new("UISizeConstraint", {
                MaxSize = Vector2.new(math.max(1, width * (1 - leftPadding) - iconSize - gap), metrics.height),
            }),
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

            selectionLabel.Text = label or "Select an option"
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
local v5 = Instance.new('ModuleScript', v21)
v5.Name = "field"
Links["@self/components/field"] = v5

Modules[v5] = function(script, require)
    local creator = require("@self/modules/creator")
    local text = require("@self/components/text")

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
                        order = 2,
                    })

                    field.description:SetAttribute("VineUITheme_TextTransparency", "text.descriptionTransparency")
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
local v6 = Instance.new('ModuleScript', v21)
v6.Name = "header"
Links["@self/components/header"] = v6

Modules[v6] = function(script, require)
    local creator = require("@self/modules/creator")
    local getIcon = require("@self/modules/getIcon")
    local interaction = require("@self/modules/interaction")
    local bindScrollbar = require("@self/modules/scrollbar")
    local tween = require("@self/modules/tween")

    local new = creator.new
    local addSignal = creator.addSignal

    local tabHeight = 33
    local indicatorBottomOffset = -7
    local tabGap = 6
    local contentGap = 6
    local tabBottomPadding = 3
    local indicatorWidth = 20
    local indicatorHeight = 2

    return function(window, parent, fade)
        local header = { items = {}, order = 0 }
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
            AutomaticCanvasSize = Enum.AutomaticSize.X,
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
            AutomaticSize = Enum.AutomaticSize.X,
            AnchorPoint = Vector2.new(0, 0.5),
            Position = UDim2.fromScale(0, 0.5),
            Size = UDim2.fromOffset(0, tabHeight),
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
            return UDim2.new(0, x, 1, indicatorBottomOffset)
        end

        local indicatorTarget
        local function moveIndicator(animate)
            local item = header.items[header.selected]
            if not item then
                cancelIndicator()
                indicatorTarget = nil
                indicator.Visible = false
                return
            end

            local button = item.button
            local scale = button.AbsoluteSize.Y / tabHeight
            if scale <= 0 then
                return
            end

            local center = button.AbsolutePosition.X - tabList.AbsolutePosition.X + button.AbsoluteSize.X / 2
            local destination = math.round(center / scale)
            if destination == indicatorTarget then
                return
            end

            cancelIndicator()
            indicatorTarget = destination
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

        local function paint(item, theme, selected, preset)
            if item.colorTween then
                item.colorTween:Cancel()
            end
            if item.titleTween then
                item.titleTween:Cancel()
            end
            if item.iconTween then
                item.iconTween:Cancel()
            end

            local textTransparency = selected and 0 or (item.hovered and 0.12 or 0.3)
            local background = not selected and item.hovered and Color3.new(1, 1, 1) or theme["color.layer"]
            local transparency = selected and theme["card.transparency"]
                or (item.hovered and theme["tab.hoverTransparency"] or 1)

            if preset and not fade.active then
                item.colorTween = tween.play(item.button, {
                    BackgroundColor3 = background,
                    BackgroundTransparency = transparency,
                }, preset)
                item.titleTween = tween.play(item.title, {
                    TextColor3 = theme["color.text"],
                    TextTransparency = textTransparency,
                }, preset)
                if item.icon then
                    item.iconTween = tween.play(item.icon, {
                        ImageColor3 = theme["color.text"],
                        ImageTransparency = textTransparency,
                    }, preset)
                end
            else
                if item.icon then
                    item.icon.ImageColor3 = theme["color.text"]
                    fade:setTransparency(item.icon, "ImageTransparency", textTransparency)
                end
                item.title.TextColor3 = theme["color.text"]
                fade:setTransparency(item.title, "TextTransparency", textTransparency)
                item.button.BackgroundColor3 = background
                fade:setTransparency(item.button, "BackgroundTransparency", transparency)
            end
        end

        function header:add(id, title, iconName)
            self.order += 1
            local button = new("TextButton", {
                Name = id,
                Text = "",
                AutomaticSize = Enum.AutomaticSize.X,
                Size = UDim2.fromOffset(0, tabHeight),
                LayoutOrder = self.order,
                Selectable = true,
                Parent = tabList,
            }, {
                new("UICorner", { CornerRadius = UDim.new(0, 9) }),
                new("UIPadding", {
                    PaddingLeft = UDim.new(0, 8),
                    PaddingRight = UDim.new(0, 11),
                    PaddingBottom = UDim.new(0, tabBottomPadding),
                }),
                new("UIListLayout", {
                    FillDirection = Enum.FillDirection.Horizontal,
                    HorizontalAlignment = Enum.HorizontalAlignment.Center,
                    VerticalAlignment = Enum.VerticalAlignment.Center,
                    SortOrder = Enum.SortOrder.LayoutOrder,
                    Padding = UDim.new(0, contentGap),
                }),
            })

            local icon = getIcon(iconName, 16, { LayoutOrder = 1, Parent = button })
            local label = new("TextLabel", {
                Name = "Title",
                Text = title,
                TextSize = 17,
                TextTruncate = Enum.TextTruncate.AtEnd,
                TextXAlignment = Enum.TextXAlignment.Center,
                TextYAlignment = Enum.TextYAlignment.Center,
                AutomaticSize = Enum.AutomaticSize.X,
                Size = UDim2.fromScale(0, 1),
                LayoutOrder = 2,
                Parent = button,
            })

            local hoverStroke = new("UIStroke", {
                ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                Thickness = 1,
                Transparency = 1,
                Parent = button,
                themeTag = { Color = "color.accent" },
            })

            local item = { button = button, title = label, icon = icon, connections = {} }
            self.items[id] = item

            local function updatePosition()
                if self.selected == id then
                    moveIndicator(false)
                end
            end

            addSignal(item, button:GetPropertyChangedSignal("AbsoluteSize"), updatePosition)
            addSignal(item, button:GetPropertyChangedSignal("AbsolutePosition"), updatePosition)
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
local v7 = Instance.new('ModuleScript', v21)
v7.Name = "keySystem"
Links["@self/components/keySystem"] = v7

Modules[v7] = function(script, require)
    local creator = require("@self/modules/creator")
    local createSplashLayout = require("@self/components/splashLayout")
    local textInput = require("@self/components/textInput")
    local button = require("@self/components/button")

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
                icon = "copy",
                size = UDim2.fromOffset(buttonSize, buttonSize),
                cornerRadius = UDim.new(0, 10),
                order = 1,
                style = "outline",
                activate = copy,
            })

            button(owner, row, {
                name = "Submit",
                text = "",
                icon = "arrow-right",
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
local v8 = Instance.new('ModuleScript', v21)
v8.Name = "notification"
Links["@self/components/notification"] = v8

Modules[v8] = function(script, require)
    local userInputService = game:GetService("UserInputService")
    local textService = game:GetService("TextService")

    local creator = require("@self/modules/creator")
    local getIcon = require("@self/modules/getIcon")
    local tween = require("@self/modules/tween")
    local text = require("@self/components/text")
    local createBackgroundBlur = require("@self/modules/backgroundBlur")
    local createVisibilityFade = require("@self/modules/visibilityFade")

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

    return function(window, parent)
        local stack = {
            connections = {},
            blurEffects = {},
            blurEnabled = window.blurEnabled,
            notificationImage = window.notificationImage,
            entries = {},
            closing = {},
            expanded = false,
            width = defaultWidth,
        }

        local order = 0
        local layoutQueued = false
        local destroyed = false

        stack.gui = new("ScreenGui", {
            Name = "VineUINotifications",
            DisplayOrder = window.gui.DisplayOrder + 1,
            ScreenInsets = window.gui.ScreenInsets,
            ResetOnSpawn = window.gui.ResetOnSpawn,
            Parent = parent,
        })

        stack.scale = new("UIScale")
        stack.root = new("Frame", {
            Name = "Notifications",
            AnchorPoint = Vector2.new(1, 1),
            Position = UDim2.new(1, -30, 1, -30),
            Size = UDim2.fromOffset(defaultWidth, 0),
            Visible = false,
            ZIndex = window.card.ZIndex,
            Parent = stack.gui,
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

                entry.contentHeight = math.max(collapsedHeight, height)
                entry.copy.Size = UDim2.fromOffset(width, entry.contentHeight)
                queueLayout()
            end)
        end

        function stack:getTheme()
            return self.theme
        end

        function stack:applyTheme(theme, blurEnabled, animated)
            self.theme = table.clone(theme)
            self.blurEnabled = blurEnabled

            for effect in self.blurEffects do
                effect:update()
            end

            creator.setTheme(self.gui, self.theme, animated)
        end

        function stack:resize(scale)
            self.scale.Scale = scale
            local viewport = self.gui.AbsoluteSize

            if viewport.X <= 0 or viewport.Y <= 0 then
                return
            end

            local width = math.clamp((viewport.X - 60) / scale, 1, defaultWidth)

            if width ~= self.width then
                self.width = width
                for _, entry in self.entries do
                    measure(entry)
                end
            end

            self:layout()
        end

        local function destroyIfEmpty()
            if #stack.entries == 0 and not next(stack.closing) then
                if stack.detached then
                    stack:destroy()
                else
                    stack.root.Visible = false
                end
            end
        end

        function stack:detach()
            self.detached = true
            destroyIfEmpty()
        end

        local function finish(entry)
            if stack.closing[entry] then
                stack.closing[entry] = nil
                creator.disconnect(entry)

                if entry.detailMotion then
                    entry.detailMotion:Cancel()
                end

                entry.slot:Destroy()
                destroyIfEmpty()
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
            local entry = { connections = {}, contentHeight = collapsedHeight }
            entry.blur = createBackgroundBlur(self, "Heavy", "notification.transparency")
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

            if self.notificationImage and self.notificationImage ~= "" then
                new("ImageLabel", {
                    Name = "NotificationImage",
                    Size = UDim2.fromScale(1, 1),
                    ZIndex = 0,
                    Image = self.notificationImage,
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
                Size = UDim2.fromOffset(math.max(1, self.width - padding - closeSpace), collapsedHeight),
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
                Text = "",
                AnchorPoint = Vector2.new(1, 0),
                Position = UDim2.new(1, -6, 0, 5),
                Size = UDim2.fromOffset(26, 26),
                Parent = entry.root,
            }, {
                getIcon("x", 16, {
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    Position = UDim2.fromScale(0.5, 0.5),
                    themeTag = { ImageColor3 = "color.muted" },
                }),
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
            creator.setTheme(entry.root, self:getTheme())
            table.insert(self.entries, entry)

            if #self.entries > maximum then
                self.entries[1]:close()
            end

            self:layout()

            present(entry, true)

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
            if destroyed then
                return
            end

            destroyed = true
            creator.disconnect(self)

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
            self.gui:Destroy()
        end

        local function setExpanded(expanded)
            if stack.expanded ~= expanded then
                stack.expanded = expanded
                stack:layout()
            end
        end

        addSignal(stack, userInputService.InputChanged, function(input)
            if input.UserInputType ~= Enum.UserInputType.MouseMovement or #stack.entries == 0 then
                return
            end

            local cursor = Vector2.new(input.Position.X, input.Position.Y) - stack.root.AbsolutePosition
            local size = stack.root.AbsoluteSize
            local margin = stack.expanded and 8 or 0

            setExpanded(
                cursor.X >= -margin and cursor.X <= size.X + margin and cursor.Y >= -margin and cursor.Y <= size.Y + margin
            )
        end)

        addSignal(stack, userInputService.WindowFocusReleased, function()
            setExpanded(false)
        end)

        addSignal(stack, stack.gui:GetPropertyChangedSignal("AbsoluteSize"), function()
            stack:resize(stack.scale.Scale)
        end)

        return stack
    end
end

-- src\components\rangeSlider
local v9 = Instance.new('ModuleScript', v21)
v9.Name = "rangeSlider"
Links["@self/components/rangeSlider"] = v9

Modules[v9] = function(script, require)
    local userInputService = game:GetService("UserInputService")

    local creator = require("@self/modules/creator")
    local interaction = require("@self/modules/interaction")
    local tween = require("@self/modules/tween")
    local button = require("@self/components/button")
    local textInput = require("@self/components/textInput")

    local new = creator.new
    local addSignal = creator.addSignal
    local inputTypes = Enum.UserInputType

    return function(owner, body, accessory, config)
        local interactive = config.input ~= false
        local minimum = config.min or 0
        local maximum = config.max or 100
        local step = config.step or 1

        local slider = { min = minimum, max = maximum, step = step }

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
            Parent = slider.track,
            themeTag = { BackgroundColor3 = "slider.track", BackgroundTransparency = "slider.trackTransparency" },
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

        local function stepButton(name, icon, order, direction)
            button(owner, accessory, {
                name = name,
                text = "",
                icon = icon,
                order = order,
                style = "outline",
                size = UDim2.fromOffset(28, 28),
                activate = function()
                    slider:setValue(slider.value + direction * step)
                end,
            })
        end

        stepButton("Decrease", "minus", 1, -1)
        stepButton("Increase", "plus", 3, 1)

        local drag
        local hovered = false
        local railTween

        local function updateRail()
            if railTween then
                railTween:Cancel()
            end

            local idle = owner:getTheme()["slider.trackTransparency"]
            local reduction = drag and 0.16 or (hovered and 0.08 or 0)
            local transparency = math.clamp(idle - reduction, 0, 1)

            railTween = tween.play(rail, { BackgroundTransparency = transparency }, "hover")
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
local v10 = Instance.new('ModuleScript', v21)
v10.Name = "resizeHandles"
Links["@self/components/resizeHandles"] = v10

Modules[v10] = function(script, require)
    local userInputService = game:GetService("UserInputService")

    local creator = require("@self/modules/creator")
    local resizeLayout = require("@self/modules/resizeLayout")
    local tween = require("@self/modules/tween")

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
local v11 = Instance.new('ModuleScript', v21)
v11.Name = "search"
Links["@self/components/search"] = v11

Modules[v11] = function(script, require)
    local userInputService = game:GetService("UserInputService")

    local creator = require("@self/modules/creator")
    local getIcon = require("@self/modules/getIcon")
    local searchIndex = require("@self/modules/searchIndex")
    local vindex = require("@self/modules/vindex")
    local bindScrollbar = require("@self/modules/scrollbar")
    local text = require("@self/components/text")
    local createDialog = require("@self/components/dialog")
    local createBackgroundBlur = require("@self/modules/backgroundBlur")
    local createVisibilityFade = require("@self/modules/visibilityFade")

    local new = creator.new
    local addSignal = creator.addSignal

    local keys = {}
    for _, key in Enum.KeyCode:GetEnumItems() do
        keys[key.Name:lower()] = key
    end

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

        local backdrop = new("TextButton", {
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

        local content = new("Frame", {
            Size = UDim2.fromScale(1, 1),
            Parent = search.panel,
        }, {
            new("UIPadding", {
                PaddingLeft = UDim.new(0, 12),
                PaddingRight = UDim.new(0, 12),
                PaddingTop = UDim.new(0, 12),
                PaddingBottom = UDim.new(0, 12),
            }),
            new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 10) }),
        })

        local queryBar = new("Frame", {
            Name = "QueryBar",
            LayoutOrder = 1,
            Size = UDim2.new(1, 0, 0, 38),
            Parent = content,
            themeTag = { BackgroundColor3 = "search.query", BackgroundTransparency = "search.queryTransparency" },
        }, {
            new("UICorner", { CornerRadius = UDim.new(0, 8) }),
            new("UIPadding", { PaddingLeft = UDim.new(0, 11), PaddingRight = UDim.new(0, 11) }),
            new("UIListLayout", {
                FillDirection = Enum.FillDirection.Horizontal,
                VerticalAlignment = Enum.VerticalAlignment.Center,
                SortOrder = Enum.SortOrder.LayoutOrder,
                Padding = UDim.new(0, 9),
            }),
        })

        getIcon("search", 18, {
            LayoutOrder = 1,
            Parent = queryBar,
            themeTag = { ImageColor3 = "color.muted" },
        })

        local editor = new("Frame", {
            LayoutOrder = 2,
            Size = UDim2.fromScale(0, 1),
            ClipsDescendants = true,
            Parent = queryBar,
        }, { new("UIFlexItem", { FlexMode = Enum.UIFlexMode.Fill }) })

        search.input = new("TextBox", {
            Name = "SearchInput",
            ZIndex = 2,
            Text = "",
            PlaceholderText = "Search by name or flag",
            TextSize = 16,
            TextXAlignment = Enum.TextXAlignment.Left,
            Size = UDim2.fromScale(1, 1),
            ClipsDescendants = true,
            Parent = editor,
            themeTag = {
                BackgroundTransparency = "search.hiddenTransparency",
                TextColor3 = "color.text",
                PlaceholderColor3 = "color.muted",
            },
        })

        local ghost = new("TextLabel", {
            Name = "Ghost",
            ZIndex = 1,
            Size = search.input.Size,
            Text = "",
            FontFace = search.input.FontFace,
            TextSize = search.input.TextSize,
            TextXAlignment = search.input.TextXAlignment,
            TextYAlignment = search.input.TextYAlignment,
            TextTransparency = 0.35,
            ClipsDescendants = true,
            Parent = editor,
            themeTag = { TextColor3 = "search.ghost" },
        })

        local function updateGhost()
            local input = search.input
            local command = search.command
            local suffix = ""
            local selected = search.entries[search.selected]

            if command and command.verb == "set" and command.value then
                if selected and selected.suggestion then
                    suffix = searchIndex.complete(search.entries, search.selected, selected.prefix)
                end
            elseif command and not command.error and command.raw == "" then
                if selected and search.selected <= search.historyCount then
                    suffix = vindex.quote(selected.flag)
                end
            elseif not command or not command.error then
                local query = command and command.raw or input.Text
                suffix = searchIndex.complete(search.entries, search.selected, query, command and vindex.quote)
            end

            -- Draw the full suggestion behind the editable text with the same font and bounds.
            ghost.Visible = window.ghostText
                and suffix ~= ""
                and input.TextFits
                and input.TextBounds.X < input.AbsoluteSize.X
            ghost.Text = ghost.Visible and input.Text .. suffix or ""
        end

        search.list = new("ScrollingFrame", {
            Name = "SearchResults",
            LayoutOrder = 2,
            Size = UDim2.fromScale(1, 0),
            CanvasSize = UDim2.fromOffset(0, 0),
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            Active = true,
            Parent = content,
            themeTag = { ScrollBarImageColor3 = "color.muted" },
        }, {
            new("UIFlexItem", { FlexMode = Enum.UIFlexMode.Fill }),
            new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 4) }),
        })

        bindScrollbar(search.list)

        local function updateBackdropBlur(amount)
            if backdropBlur.instance then
                local transparency = window:getTheme()["search.backdropBlurTransparency"]
                backdropBlur.instance.Transparency = transparency + (1 - transparency) * amount
                backdropBlur:setVisible(amount < 1)
            end
        end

        local backdropFade = createVisibilityFade(window, backdrop, updateBackdropBlur)
        local fade = createVisibilityFade(window, panelHolder, function(amount)
            motionScale.Scale = 1 - amount * 0.04
        end)

        search.dialog = createDialog(window, search, panelHolder, fade)

        local function setInput(value)
            search.input.Text = value
            search.input.CursorPosition = (utf8.len(value) or #value) + 1
        end

        local function fill(value)
            value = vindex.clean(value)
            search.input.Text = value
            search.input:CaptureFocus()
            setInput(value)
        end

        local function complete(value, tab)
            -- Restore the text after Roblox dispatches the native keystroke.
            value = vindex.clean(value)
            search.tabCompletion = tab and value or nil
            search.input:ReleaseFocus()
            setInput(value)
            task.defer(function()
                if search.opened and not search.dialog.active and not window.destroyed then
                    fill(value)
                end
            end)
        end

        local function submit(input)
            searchIndex.submit(window, input, keys, function(ok, message, _, line, silent)
                if not ok or not silent then
                    window:notify({ title = ok and "Vindex" or "Vindex error", text = message, duration = 3 })
                end

                if ok then
                    search:setOpen(false)
                elseif search.opened then
                    fill(line)
                end
            end)
        end

        local function choose(option, tab, clicked)
            if not search.opened or search.dialog.active then
                return
            end

            local input, run = searchIndex.pick(window.library, window, search.input.Text, option, tab, clicked)

            if input then
                if run then
                    submit(input)
                else
                    complete(input, tab)
                end
            elseif
                not tab
                and not search.command
                and option
                and not option.verb
                and window:jumpToOption(option.storageKey or option.flag)
            then
                searchIndex.used(window, option)
                searchIndex.record(window.library, option.storageKey or option.flag)
                window.library:_notifySearchHistoryChanged(option)
                window.preferencesChanged:Fire()
                search:setOpen(false)
            elseif not tab and not clicked then
                fill(search.input.Text)
            end
        end

        local function addResult(option, order)
            local slot = new("Frame", {
                LayoutOrder = order,
                Size = UDim2.new(1, 0, 0, option.suggestion and not option.description and 30 or 48),
                Parent = search.list,
            }, { new("UIPadding", { PaddingRight = UDim.new(0, 4) }) })
            local row = new("TextButton", {
                Name = option.verb and "Command" or "Result",
                Text = "",
                Size = UDim2.fromScale(1, 1),
                Parent = slot,
                themeTag = { BackgroundColor3 = option.verb and "search.command" or "search.highlight" },
            }, {
                new("UICorner", { CornerRadius = UDim.new(0, 7) }),
                new("UIPadding", { PaddingLeft = UDim.new(0, 9), PaddingTop = UDim.new(0, 4) }),
                new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder }),
            })

            local singleName = option.verb or option.target or option.suggestion
            local label = text(row, {
                text = singleName and option.flag or option.name .. "  ·  " .. option.flag,
                color = option.verb and "search.commandText" or "color.text",
                textSize = 14,
                order = 1,
            })

            label.TextWrapped = false
            label.TextTruncate = Enum.TextTruncate.AtEnd

            if not option.suggestion or option.description then
                local path = text(row, {
                    text = option.description
                        or (option.target and "Restore window " .. option.flag)
                        or "Found in " .. searchIndex.path(option),
                    color = (option.verb or option.suggestion) and "search.commandDescription" or "color.muted",
                    textSize = 12,
                    order = 2,
                })

                path.TextWrapped = false
                path.TextTruncate = Enum.TextTruncate.AtEnd
            end

            addSignal(search.rows, row.Activated, function()
                choose(option, false, true)
            end)

            addSignal(search.rows, row.MouseEnter, function()
                search:setSelected(table.find(search.entries, option))
            end)

            table.insert(search.entries, option)
            table.insert(search.buttons, row)
        end

        function search:setSelected(index)
            if not index or #self.entries == 0 then
                updateGhost()
                return
            end

            self.selected = math.clamp(index, 1, #self.entries)
            updateGhost()
            local theme = window:getTheme()

            for i, row in self.buttons do
                local transparency = i == self.selected and theme["search.highlightTransparency"]
                    or theme["search.hiddenTransparency"]
                fade:setTransparency(row, "BackgroundTransparency", transparency)
            end
        end

        local function scrollToSelected()
            local row = search.selected and search.buttons[search.selected]
            if row then
                local delta = row.AbsolutePosition.Y - search.list.AbsolutePosition.Y
                local height = search.list.AbsoluteWindowSize.Y
                local extra = delta < 0 and delta or math.max(0, delta + row.AbsoluteSize.Y - height)

                search.list.CanvasPosition += Vector2.new(0, extra)
            end
        end

        function search:applyTheme()
            self.dialog:applyTheme()
            self:setSelected(self.selected)
            updateBackdropBlur(backdropFade.amount.Value)
        end

        function search:refresh()
            if not self.opened or self.dialog.active then
                return
            end

            local command = window.vindexCommands and vindex.parse(self.input.Text)
            if command and vindex.actions[command.verb] and not command.error then
                command = nil
            end

            self.command = command
            local history, results, groupName, hint =
                searchIndex.groups(window.library, window, self.input.Text, command, keys)

            local function selectInitial(rebuilt)
                local initial = 1
                if groupName == "value" and command.value == "" then
                    for i, option in results do
                        if option.current then
                            initial = i
                            break
                        end
                    end
                end

                self:setSelected(initial)
                if groupName ~= "value" or not results[initial] then
                    return
                end

                if not rebuilt then
                    scrollToSelected()
                    return
                end

                -- The first row is already visible after a rebuild resets the canvas.
                if initial > 1 then
                    local row = self.buttons[initial]
                    task.delay(0, function()
                        if self.opened and self.buttons[self.selected] == row then
                            scrollToSelected()
                        end
                    end)
                end
            end

            -- Keep the existing rows and their connections when only the query changed.
            local function matches(options, offset)
                for index, option in options do
                    local existing = self.entries[offset + index]
                    if
                        existing ~= option
                        and not (existing.verb and existing.verb == option.verb)
                        and not (existing.target and option.target and existing.flag == option.flag)
                        and not (
                            existing.suggestion
                            and option.suggestion
                            and existing.flag == option.flag
                            and existing.description == option.description
                            and existing.current == option.current
                        )
                    then
                        return false
                    end
                end

                return true
            end

            if
                hint == (self.hint and self.hint.Text)
                and self.groupName == groupName
                and self.historyCount == #history
                and #self.entries == #history + #results
                and matches(history, 0)
                and matches(results, #history)
            then
                for i, option in results do
                    if option.suggestion then
                        self.entries[i].prefix = option.prefix
                    end
                end

                selectInitial()
                return
            end

            self.groupName, self.historyCount = groupName, #history
            creator.disconnect(self.rows)

            for _, item in self.list:GetChildren() do
                if item:IsA("GuiObject") then
                    item:Destroy()
                end
            end

            self.entries, self.buttons = {}, {}
            self.selected = nil
            self.list.CanvasPosition = Vector2.zero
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

            self.hint = nil
            if hint then
                self.hint = text(self.list, { text = hint, textSize = 14, color = "color.muted" })
            elseif #history + #results == 0 then
                text(self.list, { text = "No matching controls", textSize = 14, color = "color.muted" })
            end

            group("recent", history)
            group(groupName, results)

            creator.setTheme(self.list, window:getTheme())
            selectInitial(true)

            if fade.active then
                fade:capture()
            end
        end

        function search:resize(size, scale)
            size, scale = size or window.card.AbsoluteSize, scale or 1
            self.size, self.scale = size, scale
            layoutScale.Scale = scale
            local width = math.clamp(size.X / scale - 24, 1, 520)
            local height = math.clamp(size.Y / scale - 32, 1, 390)

            panelHolder.Size = UDim2.fromOffset(width, height)
            self.dialog:resize(width, height)
        end

        -- Keep the backdrop visible while a new panel starts its own entrance.
        function search:show(panel)
            if window.closing then
                return false
            end

            if not window.visible or not window.gui.Enabled then
                window:setVisibility(true)
                if not window.visible or not window.gui.Enabled or window.destroyed then
                    return false
                end
            end

            if window.keyCapture then
                window.keyCapture:cancelCapture()
            end

            self.tabCompletion = nil
            self.opened = true
            self.input:ReleaseFocus()
            fade:cancel()
            fade:reset()
            fade.amount.Value = 1
            self.panel.Visible = panel == self.panel
            self.dialog.panel.Visible = panel == self.dialog.panel
            panel.Interactable = true
            motionScale.Parent = panel

            if blur.instance then
                blur.instance.Parent = panel
                blur.transparencyToken = panel == self.panel and "search.transparency" or "dialog.transparency"
                blur:update()
            end

            self:resize(self.size, self.scale)
            if panel == self.panel then
                self.input.Text = ""
                self:refresh()
                task.defer(function()
                    if self.opened and not self.dialog.active and not window.destroyed then
                        self.input:CaptureFocus()
                    end
                end)
            end

            if not self.root.Visible or backdropFade.amount.Value > 0 then
                backdropFade:capture()
                backdropFade:play(true, nil, function()
                    backdropFade:reset()
                end)
            end

            fade:capture()
            self.root.Visible = true
            fade:play(true, blur, function()
                fade:reset()
            end)

            return true
        end

        function search:setOpen(open)
            if window.destroyed or open == self.opened then
                return
            end

            if open then
                self:show(self.panel)
                return
            end

            if self.dialog.active then
                self.dialog:answer(false)
                return
            end

            self.tabCompletion = nil
            self.opened = false
            self.input:ReleaseFocus()
            local panel = self.dialog.panel.Visible and self.dialog.panel or self.panel
            panel.Interactable = false
            backdropFade:capture()
            backdropFade:play(false, nil, function()
                backdropFade:reset()
            end)

            fade:capture()
            return fade:play(false, blur, function()
                self.root.Visible = false
                self.dialog.panel.Visible = false
                self.panel.Visible = true
                fade:reset()
            end)
        end

        local function autocomplete()
            local selected = search.entries[search.selected]
            if search.command or (selected and selected.verb) then
                choose(selected, true)
            elseif ghost.Visible then
                complete(ghost.Text, true)
            end
        end

        function search:handleKey(key)
            if key == Enum.KeyCode.Escape then
                self:setOpen(false)
            elseif key == Enum.KeyCode.Tab or key == Enum.KeyCode.Right then
                local input = self.input
                if not input:IsFocused() or vindex.query(input.Text) == "" then
                    return
                end

                if key == Enum.KeyCode.Right and input.CursorPosition ~= (utf8.len(input.Text) or #input.Text) + 1 then
                    return
                end

                autocomplete()
            elseif key == Enum.KeyCode.Down or key == Enum.KeyCode.Up then
                local direction = key == Enum.KeyCode.Down and 1 or -1

                self:setSelected((self.selected or 1) + direction)
                scrollToSelected()
            end
        end

        function search:destroy()
            self.opened = false
            self.dialog:destroy()
            creator.disconnect(self.rows)
            backdropFade:cancel()
            fade:cancel()
            backdropFade:reset()
            fade:reset()
        end

        addSignal(window, window.corner:GetPropertyChangedSignal("CornerRadius"), function()
            backdropCorner.CornerRadius = window.corner.CornerRadius
        end)

        addSignal(window, userInputService.InputEnded, function(input)
            if input.KeyCode == Enum.KeyCode.Tab then
                search.tabCompletion = nil
            end
        end)

        addSignal(window, userInputService.InputBegan, function(input)
            local kind = input.UserInputType
            if kind == Enum.UserInputType.Keyboard and input.KeyCode ~= Enum.KeyCode.Tab then
                search.tabCompletion = nil
            end

            if not search.opened or (kind ~= Enum.UserInputType.MouseButton1 and kind ~= Enum.UserInputType.Touch) then
                return
            end

            local panel = search.dialog.active and search.dialog.panel or search.panel
            local position = panel.AbsolutePosition
            local size = panel.AbsoluteSize
            local x, y = input.Position.X - position.X, input.Position.Y - position.Y

            if x < 0 or y < 0 or x >= size.X or y >= size.Y then
                search:setOpen(false)
            end
        end)

        addSignal(window, search.input:GetPropertyChangedSignal("TextBounds"), updateGhost)
        addSignal(window, search.input:GetPropertyChangedSignal("AbsoluteSize"), updateGhost)
        addSignal(window, search.input:GetPropertyChangedSignal("Text"), function()
            local value = search.input.Text
            local cleaned = vindex.clean(value)
            local expected = search.tabCompletion

            if expected and value:sub(1, #expected) == expected and value:sub(#expected + 1):match("^%s+$") then
                cleaned = expected
            end

            if cleaned ~= value then
                setInput(cleaned)
            end

            search:refresh()
        end)

        addSignal(window, search.input.FocusLost, function(enterPressed)
            if not search.opened or search.dialog.active or not enterPressed then
                return
            end

            -- A whitespace-only edit shows the empty list without opening its first control.
            if search.input.Text ~= "" and vindex.query(search.input.Text) == "" then
                return
            end

            choose(search.entries[search.selected], false)
        end)

        return search
    end
end

-- src\components\snapPreview
local v12 = Instance.new('ModuleScript', v21)
v12.Name = "snapPreview"
Links["@self/components/snapPreview"] = v12

Modules[v12] = function(script, require)
    local creator = require("@self/modules/creator")
    local snapLayout = require("@self/modules/snapLayout")
    local tween = require("@self/modules/tween")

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
local v13 = Instance.new('ModuleScript', v21)
v13.Name = "splash"
Links["@self/components/splash"] = v13

Modules[v13] = function(script, require)
    local creator = require("@self/modules/creator")
    local createSplashLayout = require("@self/components/splashLayout")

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
local v14 = Instance.new('ModuleScript', v21)
v14.Name = "splashLayout"
Links["@self/components/splashLayout"] = v14

Modules[v14] = function(script, require)
    local creator = require("@self/modules/creator")
    local createBackgroundBlur = require("@self/modules/backgroundBlur")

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
local v15 = Instance.new('ModuleScript', v21)
v15.Name = "statusBar"
Links["@self/components/statusBar"] = v15

Modules[v15] = function(script, require)
    local creator = require("@self/modules/creator")
    local getIcon = require("@self/modules/getIcon")
    local button = require("@self/components/button")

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

        statusBar.sun = getIcon("sun", 16, {
            Name = "SunIcon",
            Parent = statusBar.theme,
            themeTag = { ImageColor3 = "color.glyph" },
        })
        statusBar.moon = getIcon("moon", 16, {
            Name = "MoonIcon",
            Parent = statusBar.theme,
            themeTag = { ImageColor3 = "color.glyph" },
        })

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
local v16 = Instance.new('ModuleScript', v21)
v16.Name = "switch"
Links["@self/components/switch"] = v16

Modules[v16] = function(script, require)
    local creator = require("@self/modules/creator")
    local tween = require("@self/modules/tween")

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
            themeTag = { BackgroundColor3 = "switch.off", BackgroundTransparency = "toggle.offTransparency" },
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
local v17 = Instance.new('ModuleScript', v21)
v17.Name = "tab"
Links["@self/components/tab"] = v17

Modules[v17] = function(script, require)
    local creator = require("@self/modules/creator")
    local elements = require("@self/elements")
    local bindScrollbar = require("@self/modules/scrollbar")
    local createBackgroundBlur = require("@self/modules/backgroundBlur")
    local createVisibilityFade = require("@self/modules/visibilityFade")

    local vindex = require("@self/modules/vindex")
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

        local function options(self, flag, config, isToggle)
            if type(flag) == "table" then
                config = flag
                flag = config.flag
            end

            if flag ~= nil then
                assert(type(flag) == "string" and flag:match("%S"), "Option flag must be a non-empty string")
                local valid, reason = vindex.validateFlag(flag)

                if not valid then
                    error(reason, 0)
                end

                local confirmation = window.confirmFlags[flag]
                assert(
                    (isToggle and confirmation and not confirmation.tab)
                        or (not window.library.options[flag] and not confirmation),
                    "Duplicate option flag: " .. flag
                )
            end

            local values = orderedConfig(self, config)
            if flag then
                values.owner = { connections = {}, tab = owner.tab, getTheme = owner.getTheme }
            end

            return values, flag
        end

        local function register(self, flag, config, element, kind)
            if element.value == nil then
                if flag then
                    for _, connection in config.owner.connections do
                        table.insert(owner.connections, connection)
                    end
                end

                flag = nil
            end

            element.flag = flag
            element.save = config.save ~= false
            element.name = tostring(config.title or config.name or config.text or flag or element.root.Name)
            element.parent = self
            element.tab = owner.tab
            element.window = window

            if flag then
                element.vindexKind = kind
                element.defaultValue = vindex.copy(element.value)
                element.signalOwner = config.owner
                window.library.deletedOptions[flag] = nil
                local reserved = flag:lower()

                if (reserved == "size" or reserved == "position") and not window.reservedWarnings[reserved] then
                    window.reservedWarnings[reserved] = true
                    warn("[VineUI] reset " .. reserved .. " targets the window. Use set to change this flag.")
                end

                local confirmation = window.confirmFlags[flag]
                local key = confirmation and confirmation.storageKey or flag

                owner.flags[key] = element
                window.library.options[key] = element
                local setValue = element.setValue

                function element:setValue(value, notify)
                    local previous = self.value
                    local result = table.pack(setValue(self, value, notify))

                    if notify ~= false and self.value ~= previous and window.library.options[key] == self then
                        window.library:_notifyOptionChanged(key, self)
                    end

                    return table.unpack(result, 1, result.n)
                end

                if confirmation then
                    vindex.registerConfirmation(window, flag, element)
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
            config, flag = options(self, flag, config, true)
            local confirmation = flag and window.confirmFlags[flag]

            if confirmation then
                config.value = confirmation.value
            end

            config.changed = config.onChange
            local toggle = elements.toggle(config.owner, parent, config)
            style(toggle.root)
            register(self, flag, config, toggle, "toggle")
            return toggle
        end

        function container:addSlider(flag, config)
            config, flag = options(self, flag, config)
            if config.input == false and config.save == nil then
                config.save = false
            end

            config.changed = config.onChange
            local slider = elements.slider(config.owner, parent, config)
            style(slider.root)
            register(self, flag, config, slider, "slider")
            return slider
        end

        function container:addKeybind(flag, config)
            config, flag = options(self, flag, config)
            local keybind = elements.keybind(window, config.owner, parent, config)
            style(keybind.root)
            register(self, flag, config, keybind, "keybind")
            return keybind
        end

        function container:addColorPicker(flag, config)
            config, flag = options(self, flag, config)
            local picker = elements.colorPicker(config.owner, parent, config)
            style(picker.root)
            register(self, flag, config, picker, "colorPicker")
            return picker
        end

        function container:addDropdown(flag, config)
            config, flag = options(self, flag, config)
            config.options = config.options or {}
            config.changed = config.onChange
            local dropdown = elements.dropdown(config.owner, parent, config)
            style(dropdown.root)
            register(self, flag, config, dropdown, "dropdown")
            return dropdown
        end

        function container:addInputBox(flag, config)
            config, flag = options(self, flag, config)
            local control = elements.inputBox(parent, config)
            style(control.root)
            register(self, flag, config, control, "input")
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

        local entranceScale = 1.03
        local motionScale = new("UIScale", { Scale = entranceScale })
        local page = new("Frame", {
            Name = id .. "Page",
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromScale(1, 1),
            Parent = parent,
        }, { motionScale })

        local root = new("ScrollingFrame", {
            Name = id,
            Visible = false,
            Active = true,
            Interactable = false,
            Size = UDim2.fromScale(1, 1),
            CanvasSize = UDim2.fromOffset(0, 0),
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            ClipsDescendants = false,
            Parent = page,
            themeTag = { ScrollBarImageColor3 = "color.muted" },
        }, {
            new("UIPadding", {
                PaddingLeft = UDim.new(0, 24),
                PaddingRight = UDim.new(0, 24),
                PaddingBottom = UDim.new(0, 16),
            }),
            new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 10) }),
        })

        local blur = createBackgroundBlur(window, "Light")
        if blur.instance then
            new("Frame", {
                Name = "DepthBlur",
                Size = UDim2.fromScale(1, 1),
                Interactable = false,
                ZIndex = 2,
                Parent = page,
            }, { blur.instance })
        end

        bindScrollbar(root)
        local tab = controls(window, owner, root)
        owner.tab = tab
        tab.flags = owner.flags
        tab.keybinds = {}
        tab.id = id
        tab.title = title
        tab.connections = owner.connections

        tab.page = page
        tab.motionScale = motionScale

        local startAmount, targetAmount = 1, 1
        local startScale, targetScale = entranceScale, entranceScale

        local function updateMotion(amount)
            -- Continue from the current scale when a switch reverses mid-transition.
            local distance = targetAmount - startAmount
            local progress = distance == 0 and 1 or (amount - startAmount) / distance

            motionScale.Scale = startScale + (targetScale - startScale) * progress
            if blur.instance then
                -- Clear the overlay before the outgoing page disappears.
                local intensity = math.min(amount, (1 - progress) * 4)
                blur.instance.Transparency = 1 - 0.45 * intensity
            end
        end

        local fade = createVisibilityFade(tab, root, updateMotion)

        function tab:isTransitioning()
            return fade.animation ~= nil
        end

        function tab:cancelPageTransition()
            fade:cancel()
            fade:reset()
            blur:setVisible(false)
        end

        function tab:setPageVisible(visible, animate)
            if not fade.animation and root.Visible == visible then
                return
            end

            root.Interactable = visible
            page.ZIndex = visible and 2 or 1
            startAmount, startScale = fade.amount.Value, motionScale.Scale
            targetAmount = visible and 0 or 1
            targetScale = visible and 1 or 0.96

            if not animate then
                self:cancelPageTransition()
                root.Visible = visible
                fade.amount.Value = targetAmount
                motionScale.Scale = visible and 1 or entranceScale
                return
            end

            fade:capture()
            root.Visible = true
            updateMotion(startAmount)
            blur:setVisible(true)
            fade:play(visible, nil, function()
                root.Visible = visible
                blur:setVisible(false)
                fade:reset()

                if not visible then
                    motionScale.Scale = entranceScale
                end
            end)
        end

        return tab
    end
end

-- src\components\text
local v18 = Instance.new('ModuleScript', v21)
v18.Name = "text"
Links["@self/components/text"] = v18

Modules[v18] = function(script, require)
    local creator = require("@self/modules/creator")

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
local v19 = Instance.new('ModuleScript', v21)
v19.Name = "textInput"
Links["@self/components/textInput"] = v19

Modules[v19] = function(script, require)
    local creator = require("@self/modules/creator")
    local interaction = require("@self/modules/interaction")
    local tween = require("@self/modules/tween")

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
local v20 = Instance.new('ModuleScript', v21)
v20.Name = "window"
Links["@self/components/window"] = v20

Modules[v20] = function(script, require)
    local runService = game:GetService("RunService")
    local userInputService = game:GetService("UserInputService")

    local vindex = require("@self/modules/vindex")
    local creator = require("@self/modules/creator")
    local themes = require("@self/themes")
    local snapLayout = require("@self/modules/snapLayout")
    local tween = require("@self/modules/tween")
    local createDragHandle = require("@self/components/dragHandle")
    local createHeader = require("@self/components/header")
    local createTab = require("@self/components/tab")
    local createResizeHandles = require("@self/components/resizeHandles")
    local createSnapPreview = require("@self/components/snapPreview")
    local createStatusBar = require("@self/components/statusBar")
    local createNotifications = require("@self/components/notification")
    local createSearch = require("@self/components/search")
    local createSplash = require("@self/components/splash")
    local createBackgroundBlur = require("@self/modules/backgroundBlur")
    local createVisibilityFade = require("@self/modules/visibilityFade")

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

        library.deletedOptions = library.deletedOptions or {}
        local window = {
            confirmFlags = {},
            reservedWarnings = {},
            connections = {},
            library = library,
            vindexCommands = config.vindexCommands ~= false,
            ghostText = config.ghostText ~= false,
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

        vindex.registerConfirmation(window, vindex.rememberPrefix .. "delete")

        window.search = createSearch(window)

        function window:dialog(config)
            return self.search.dialog:open(config)
        end

        local fade = createVisibilityFade(window, window.surface, function(amount)
            motionScale.Scale = 1 - amount * 0.035
        end, window.search.root)
        local startupGui
        local destroyCallbacks = {}
        local hiddenNotification, finishClose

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
        window.notifications = createNotifications(window, parent)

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

        function window:resetPosition()
            if self.destroyed then
                return false
            end

            self.resizeController:stop()
            self.cancelDrag()
            self.IsSnapped = false
            self.snapEdge = nil
            self.preMaximize = nil
            self.dragOffset = Vector2.zero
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

        local function updateBlur(animated)
            window.notifications:applyTheme(window:getTheme(), window.blurEnabled, animated)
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
            updateBlur(changed and self.themeApplied)
            creator.setTheme(self.gui, theme, changed and self.themeApplied)
            self.search:applyTheme()

            if startupGui then
                creator.setTheme(startupGui, theme, changed)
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
                creator.disconnect(option.signalOwner)
                if window.usage then
                    window.usage[option] = nil
                end

                if not window.destroyed and window.confirmFlags[option.flag] == option then
                    vindex.detachConfirmation(window, option)
                elseif library.options[flag] == option then
                    library.options[flag] = nil
                end
            end

            table.clear(tab.flags)
        end

        function window:_deleteOption(option)
            local flag = option.flag
            if
                self.destroyed
                or option.window ~= self
                or library.options[flag] ~= option
                or not option.tab
                or not option.root
                or flag:lower():sub(1, #vindex.rememberPrefix) == vindex.rememberPrefix
            then
                return false
            end

            local tab = option.tab
            if self.keyCapture == option then
                option:cancelCapture()
            end

            local index = table.find(tab.keybinds, option)
            if index then
                table.remove(tab.keybinds, index)
            end

            if option.save then
                library.deletedOptions[flag] = {
                    window = self,
                    value = vindex.copy(option.value),
                    multi = option.multi,
                    options = option.multi and table.clone(option.options) or nil,
                }
            end

            library.options[flag] = nil
            tab.flags[flag] = nil

            if self.usage then
                self.usage[option] = nil
            end

            creator.disconnect(option.signalOwner)
            option.root:Destroy()
            self.search:refresh()
            return true
        end

        function window:setSearchShortcut(key, modifier)
            self.searchKey = key
            self.searchModifier = modifier
        end

        function window:toggleSearch()
            if not self.destroyed and not self.loading and not self.loadFailed and not self.search.dialog.active then
                self.search:setOpen(not self.search.opened)
            end
        end

        local searchHighlight, jumpId = nil, 0

        function window:jumpToOption(flag)
            local option = library.options[flag]
            if self.destroyed or not option or option.window ~= self or not option.tab then
                return false
            end

            if not self:showTab(option.tab.id) then
                return false
            end

            jumpId += 1
            local id = jumpId
            local page = option.tab.root

            local function valid()
                return not self.destroyed
                    and self.visible
                    and id == jumpId
                    and library.options[flag] == option
                    and option.root.Parent
                    and self.selectedTab == option.tab.id
            end

            task.defer(function()
                -- AutomaticCanvasSize can settle a frame after the page transition.
                local previous
                local deadline = os.clock() + 2

                while valid() do
                    runService.Heartbeat:Wait()
                    if not valid() or os.clock() >= deadline then
                        return
                    end

                    if
                        option.tab:isTransitioning()
                        or fade.active
                        or (self.snapAnimation and self.snapAnimation.PlaybackState == Enum.PlaybackState.Playing)
                        or page.AbsoluteWindowSize.Y <= 0
                        or option.root.AbsoluteSize.Y <= 0
                    then
                        previous = nil
                        continue
                    end

                    local center = option.root.AbsolutePosition.Y - page.AbsolutePosition.Y + option.root.AbsoluteSize.Y / 2
                    local viewport = page.AbsoluteWindowSize.Y
                    local canvas = page.AbsoluteCanvasSize.Y
                    local current = page.CanvasPosition
                    local target = math.clamp(current.Y + center - viewport / 2, 0, math.max(0, canvas - viewport))
                    local layout = Vector3.new(target, canvas, viewport)

                    if layout == previous then
                        if math.abs(current.Y - target) <= 1 then
                            break
                        end

                        page.CanvasPosition = Vector2.new(current.X, target)
                    end

                    previous = layout
                end

                if not valid() then
                    return
                end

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
            self.header:add(id, title, config.icon)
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
            tab.page:Destroy()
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

        local function notifyHidden()
            local key = config.minimizeKey
            if not key then
                return
            end

            if hiddenNotification then
                hiddenNotification:close()
            end

            local names = {
                LeftControl = "Left Ctrl",
                RightControl = "Right Ctrl",
                LeftShift = "Left Shift",
                RightShift = "Right Shift",
            }

            hiddenNotification = window:notify({
                title = "VineUI hidden",
                text = ("Press %s to show the window"):format(names[key.Name] or key.Name),
                duration = 3.5,
            })
        end

        local function setVisibility(self, visible)
            if
                self.destroyed
                or (visible and (self.loading or self.loadFailed))
                or (self.visible == visible and (not visible or self.gui.Enabled))
            then
                return
            end

            if not visible then
                self.search:setOpen(false)
                if self.destroyed then
                    return
                end

                if self.keyCapture then
                    self.keyCapture:cancelCapture()
                end

                self.resizeController:stop()
                self.cancelDrag()
            end

            self.visible = visible
            for id, tab in self.tabs do
                tab:setPageVisible(id == self.selectedTab, false)
            end

            if not visible and not self.closing then
                notifyHidden()
            elseif hiddenNotification then
                hiddenNotification:close()
                hiddenNotification = nil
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
                if finishClose then
                    finishClose()
                end
            end)

            if visible then
                task.defer(function()
                    if not self.destroyed and fade.animation == motion then
                        fade:capture()
                    end
                end)
            end
        end

        function window:setVisibility(visible)
            if not self.closing then
                setVisibility(self, visible == true)
            end
        end

        local function release(keepNotifications)
            if window.destroyed then
                return
            end

            window.destroyed = true
            finishClose = nil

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

            if keepNotifications then
                window.notifications:detach()
            else
                window.notifications:destroy()
            end

            window.search:destroy()
            for _, option in window.confirmFlags do
                library.options[option.storageKey] = nil
            end

            for flag, option in library.deletedOptions do
                if option.window == window then
                    library.deletedOptions[flag] = nil
                end
            end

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

        function window:close(options)
            if self.destroyed or self.closing then
                return false
            end

            self.closing = true
            local notify = not options or options.notify ~= false
            finishClose = function()
                if self.destroyed then
                    return
                end

                if notify then
                    self:notify({ title = "VineUI", text = "Window closed." })
                end

                release(true)
                self.gui:Destroy()
            end

            if self.visible then
                setVisibility(self, false)
            elseif not fade.animation then
                finishClose()
            end

            return true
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
            if window.closing then
                return
            end

            local key = input.KeyCode
            if window.search.dialog.active and input.UserInputType == Enum.UserInputType.Keyboard then
                pendingMinimize = false
                window.search.dialog:handleKey(key)
                return
            end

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
                and isModifierDown()
                and (not processed or (window.search.opened and window.searchModifier))
            then
                pendingMinimize = false
                window:toggleSearch()
                return
            end

            if
                window.search.opened
                and (
                    key == keyCodes.Escape
                    or key == keyCodes.Up
                    or key == keyCodes.Down
                    or key == keyCodes.Tab
                    or key == keyCodes.Right
                )
            then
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
            window.home = window:addTab({ id = "home", title = config.title or "vineui", icon = "home" })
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
local v38 = Instance.new("ModuleScript", VineUI)
v38.Name = "elements"

-- src\elements\barChart
local v22 = Instance.new('ModuleScript', v38)
v22.Name = "barChart"
Links["@self/elements/barChart"] = v22

Modules[v22] = function(script, require)
    local creator = require("@self/modules/creator")
    local card = require("@self/elements/card")
    local text = require("@self/components/text")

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
local v23 = Instance.new('ModuleScript', v38)
v23.Name = "button"
Links["@self/elements/button"] = v23

Modules[v23] = function(script, require)
    local field = require("@self/components/field")
    local button = require("@self/components/button")
    local metrics = require("@self/modules/controlMetrics")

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
local v24 = Instance.new('ModuleScript', v38)
v24.Name = "card"
Links["@self/elements/card"] = v24

Modules[v24] = function(script, require)
    local creator = require("@self/modules/creator")
    local interaction = require("@self/modules/interaction")
    local tween = require("@self/modules/tween")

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
local v25 = Instance.new('ModuleScript', v38)
v25.Name = "colorPicker"
Links["@self/elements/colorPicker"] = v25

Modules[v25] = function(script, require)
    local userInputService = game:GetService("UserInputService")

    local creator = require("@self/modules/creator")
    local field = require("@self/components/field")
    local button = require("@self/components/button")
    local textInput = require("@self/components/textInput")
    local tween = require("@self/modules/tween")
    local metrics = require("@self/modules/controlMetrics")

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
local v26 = Instance.new('ModuleScript', v38)
v26.Name = "columns"
Links["@self/elements/columns"] = v26

Modules[v26] = function(script, require)
    local creator = require("@self/modules/creator")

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
local v27 = Instance.new('ModuleScript', v38)
v27.Name = "dataTable"
Links["@self/elements/dataTable"] = v27

Modules[v27] = function(script, require)
    local creator = require("@self/modules/creator")
    local card = require("@self/elements/card")
    local text = require("@self/components/text")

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
local v28 = Instance.new('ModuleScript', v38)
v28.Name = "divider"
Links["@self/elements/divider"] = v28

Modules[v28] = function(script, require)
    local creator = require("@self/modules/creator")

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
local v29 = Instance.new('ModuleScript', v38)
v29.Name = "dropdown"
Links["@self/elements/dropdown"] = v29

Modules[v29] = function(script, require)
    local field = require("@self/components/field")
    local dropdownControl = require("@self/components/dropdownControl")
    local metrics = require("@self/modules/controlMetrics")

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
Links["@self/elements"] = v38

Modules[v38] = function(script, require)
    local inputBox = require("@self/elements/input")

    return {
        barChart = require("@self/elements/barChart"),
        columns = require("@self/elements/columns"),
        dataTable = require("@self/elements/dataTable"),
        metric = require("@self/elements/metric"),
        button = require("@self/elements/button"),
        card = require("@self/elements/card"),
        colorPicker = require("@self/elements/colorPicker"),
        divider = require("@self/elements/divider"),
        dropdown = require("@self/elements/dropdown"),
        input = inputBox,
        inputBox = inputBox,
        keybind = require("@self/elements/keybind"),
        label = require("@self/elements/label"),
        paragraph = require("@self/elements/paragraph"),
        slider = require("@self/elements/slider"),
        toggle = require("@self/elements/toggle"),
    }
end

-- src\elements\input
local v31 = Instance.new('ModuleScript', v38)
v31.Name = "input"
Links["@self/elements/input"] = v31

Modules[v31] = function(script, require)
    local creator = require("@self/modules/creator")
    local field = require("@self/components/field")
    local textInput = require("@self/components/textInput")
    local metrics = require("@self/modules/controlMetrics")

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
local v32 = Instance.new('ModuleScript', v38)
v32.Name = "keybind"
Links["@self/elements/keybind"] = v32

Modules[v32] = function(script, require)
    local field = require("@self/components/field")
    local button = require("@self/components/button")
    local metrics = require("@self/modules/controlMetrics")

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
local v33 = Instance.new('ModuleScript', v38)
v33.Name = "label"
Links["@self/elements/label"] = v33

Modules[v33] = function(script, require)
    local field = require("@self/components/field")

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
local v34 = Instance.new('ModuleScript', v38)
v34.Name = "metric"
Links["@self/elements/metric"] = v34

Modules[v34] = function(script, require)
    local card = require("@self/elements/card")
    local text = require("@self/components/text")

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
local v35 = Instance.new('ModuleScript', v38)
v35.Name = "paragraph"
Links["@self/elements/paragraph"] = v35

Modules[v35] = function(script, require)
    local field = require("@self/components/field")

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
local v36 = Instance.new('ModuleScript', v38)
v36.Name = "slider"
Links["@self/elements/slider"] = v36

Modules[v36] = function(script, require)
    local field = require("@self/components/field")
    local rangeSlider = require("@self/components/rangeSlider")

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
local v37 = Instance.new('ModuleScript', v38)
v37.Name = "toggle"
Links["@self/elements/toggle"] = v37

Modules[v37] = function(script, require)
    local userInputService = game:GetService("UserInputService")

    local creator = require("@self/modules/creator")
    local interaction = require("@self/modules/interaction")
    local tween = require("@self/modules/tween")
    local field = require("@self/components/field")
    local switch = require("@self/components/switch")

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
Links["@self"] = VineUI

Modules[VineUI] = function(script, require)
    local players = game:GetService("Players")
    local createWindow = require("@self/components/window")
    local createKeySystem = require("@self/components/keySystem")

    local VineUI = { version = "v0.3.0", options = {}, searchHistory = {}, errors = {}, themes = require("@self/themes") }

    VineUI.getIcon = require("@self/modules/getIcon")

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
local v55 = Instance.new("Folder", VineUI)
v55.Name = "modules"

-- src\modules\backgroundBlur
local v40 = Instance.new('ModuleScript', v55)
v40.Name = "backgroundBlur"
Links["@self/modules/backgroundBlur"] = v40

Modules[v40] = function(script, require)
    local creator = require("@self/modules/creator")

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

        local effect = { instance = success and instance or nil, visible = false, transparencyToken = transparencyToken }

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
            if window and self.transparencyToken then
                local surface = self.instance.Parent
                local transparency = window.blurEnabled and creator.get(window:getTheme(), self.transparencyToken) or 0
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
local v41 = Instance.new('ModuleScript', v55)
v41.Name = "controlMetrics"
Links["@self/modules/controlMetrics"] = v41

Modules[v41] = function(script, require)
    return {
        width = 184,
        height = 30,
        textSize = 15,
    }
end

-- src\modules\creator
local v42 = Instance.new('ModuleScript', v55)
v42.Name = "creator"
Links["@self/modules/creator"] = v42

Modules[v42] = function(script, require)
    local defaults = require("@self/modules/defaultProperties")
    local tween = require("@self/modules/tween")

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
local v43 = Instance.new('ModuleScript', v55)
v43.Name = "defaultProperties"
Links["@self/modules/defaultProperties"] = v43

Modules[v43] = function(script, require)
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

-- src\modules\getIcon
local v44 = Instance.new('ModuleScript', v55)
v44.Name = "getIcon"
Links["@self/modules/getIcon"] = v44

Modules[v44] = function(script, require)
    local creator = require("@self/modules/creator")
    local icons = require("@self/modules/lucideIcons")

    return function(name, size, properties)
        if type(name) ~= "string" then
            return nil
        end

        local key = name:lower():match("^%s*(.-)%s*$")
        if size == nil then
            size = 20
        end

        if type(size) ~= "number" or not (size > 0 and size < math.huge) then
            return nil
        end

        if properties ~= nil and type(properties) ~= "table" then
            return nil
        end

        local asset = icons[size <= 48 and "48px" or "256px"][key]
        if not asset then
            return nil
        end

        local values = {
            Name = "Icon",
            Image = "rbxassetid://" .. asset[1],
            ImageRectSize = Vector2.new(asset[2][1], asset[2][2]),
            ImageRectOffset = Vector2.new(asset[3][1], asset[3][2]),
            Size = UDim2.fromOffset(size, size),
            ScaleType = Enum.ScaleType.Fit,
        }

        for property, value in properties or {} do
            values[property] = value
        end

        return creator.new("ImageLabel", values)
    end
end

-- src\modules\interaction
local v45 = Instance.new('ModuleScript', v55)
v45.Name = "interaction"
Links["@self/modules/interaction"] = v45

Modules[v45] = function(script, require)
    local creator = require("@self/modules/creator")
    local tween = require("@self/modules/tween")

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

-- src\modules\lucideIcons
local v46 = Instance.new('ModuleScript', v55)
v46.Name = "lucideIcons"
Links["@self/modules/lucideIcons"] = v46

Modules[v46] = function(script, require)
    -- https://raw.githubusercontent.com/latte-soft/lucide-roblox/11213a3a4938c5594e0765d8671f2af52c5ab47e/lib/Icons.luau
    --[[
    # MIT License

    Copyright (c) 2023 Latte Softworks <https://latte.to>

    Permission is hereby granted, free of charge, to any person obtaining a copy
    of this software and associated documentation files (the "Software"), to deal
    in the Software without restriction, including without limitation the rights
    to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
    copies of the Software, and to permit persons to whom the Software is
    furnished to do so, subject to the following conditions:

    The above copyright notice and this permission notice shall be included in all
    copies or substantial portions of the Software.

    THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
    IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
    FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
    AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
    LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
    OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
    SOFTWARE.

    # Lucide License (ISC)

    Lucide Icons (this package's icon sources) are licensed under ISC License. You can view it online directly at <https://lucide.dev/license>.

    ## ISC License

    Copyright (c) for portions of Lucide are held by Cole Bemis 2013-2022 as part of Feather (MIT). All other copyright (c) for Lucide are held by Lucide Contributors 2022.

    Permission to use, copy, modify, and/or distribute this software for any purpose with or without fee is hereby granted, provided that the above copyright notice and this permission notice appear in all copies.

    THE SOFTWARE IS PROVIDED "AS IS" AND THE AUTHOR DISCLAIMS ALL WARRANTIES WITH REGARD TO THIS SOFTWARE INCLUDING ALL IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS. IN NO EVENT SHALL THE AUTHOR BE LIABLE FOR ANY SPECIAL, DIRECT, INDIRECT, OR CONSEQUENTIAL DAMAGES OR ANY DAMAGES WHATSOEVER RESULTING FROM LOSS OF USE, DATA OR PROFITS, WHETHER IN AN ACTION OF CONTRACT, NEGLIGENCE OR OTHER TORTIOUS ACTION, ARISING OUT OF OR IN CONNECTION WITH THE USE OR PERFORMANCE OF THIS SOFTWARE.

    ]]
    -- This file was automatically @generated and not intended for manual editing
    --!nocheck

    return {["48px"]={rewind={16898613699,{48,48},{563,967}},fuel={16898613353,{48,48},{196,967}},["square-arrow-out-up-right"]={16898613777,{48,48},{967,514}},["table-cells-split"]={16898613777,{48,48},{771,955}},gavel={16898613353,{48,48},{967,808}},["dna-off"]={16898613044,{48,48},{453,967}},["refresh-ccw-dot"]={16898613699,{48,48},{869,404}},bean={16898612629,{48,48},{967,906}},["arrow-up-right-from-circle"]={16898612629,{48,48},{563,967}},["table-columns-split"]={16898613777,{48,48},{967,808}},bolt={16898612819,{48,48},{306,820}},["square-asterisk"]={16898613777,{48,48},{710,771}},feather={16898613353,{48,48},{771,98}},["align-horizontal-distribute-center"]={16898612629,{48,48},{771,355}},["align-center"]={16898612629,{48,48},{0,869}},["grip-vertical"]={16898613509,{48,48},{0,869}},["person-standing"]={16898613699,{48,48},{563,771}},["badge-swiss-franc"]={16898612629,{48,48},{771,857}},["between-horizontal-end"]={16898612819,{48,48},{771,306}},["rotate-cw"]={16898613699,{48,48},{869,453}},framer={16898613353,{48,48},{661,967}},["bus-front"]={16898612819,{48,48},{869,612}},["shield-ellipsis"]={16898613777,{48,48},{771,306}},["file-lock-2"]={16898613353,{48,48},{257,918}},["between-vertical-end"]={16898612819,{48,48},{257,820}},["globe-lock"]={16898613509,{48,48},{820,514}},["toggle-left"]={16898613869,{48,48},{869,49}},["concierge-bell"]={16898613044,{48,48},{869,147}},video={16898613869,{48,48},{355,967}},["arrow-left-square"]={16898612629,{48,48},{196,820}},["file-down"]={16898613353,{48,48},{98,820}},["picture-in-picture"]={16898613699,{48,48},{257,869}},["messages-square"]={16898613613,{48,48},{306,869}},grab={16898613509,{48,48},{514,820}},["phone-call"]={16898613699,{48,48},{514,820}},["chevron-up-circle"]={16898612819,{48,48},{820,808}},["server-crash"]={16898613699,{48,48},{918,955}},["heading-3"]={16898613509,{48,48},{869,306}},squircle={16898613777,{48,48},{820,759}},["wifi-off"]={16898613869,{48,48},{918,759}},["sun-medium"]={16898613777,{48,48},{661,967}},ungroup={16898613869,{48,48},{257,967}},["cloud-download"]={16898613044,{48,48},{612,820}},["sigma-square"]={16898613777,{48,48},{869,514}},["folder-plus"]={16898613353,{48,48},{661,918}},["hard-drive-download"]={16898613509,{48,48},{918,0}},["scatter-chart"]={16898613699,{48,48},{196,967}},pointer={16898613699,{48,48},{661,771}},ligature={16898613509,{48,48},{612,967}},["chevrons-up-down"]={16898612819,{48,48},{918,759}},["iteration-cw"]={16898613509,{48,48},{869,147}},["rail-symbol"]={16898613699,{48,48},{967,514}},["square-stack"]={16898613777,{48,48},{453,869}},parentheses={16898613613,{48,48},{869,906}},["book-up-2"]={16898612819,{48,48},{306,869}},flame={16898613353,{48,48},{967,306}},["chevrons-up"]={16898612819,{48,48},{869,808}},["chevron-right-square"]={16898612819,{48,48},{918,710}},["square-mouse-pointer"]={16898613777,{48,48},{869,661}},superscript={16898613777,{48,48},{918,759}},signal={16898613777,{48,48},{918,0}},["file-warning"]={16898613353,{48,48},{967,514}},hexagon={16898613509,{48,48},{967,0}},["navigation-2-off"]={16898613613,{48,48},{918,612}},unlock={16898613869,{48,48},{771,710}},["arrows-up-from-line"]={16898612629,{48,48},{918,404}},["square-gantt-chart"]={16898613777,{48,48},{453,820}},["square-chevron-left"]={16898613777,{48,48},{967,49}},scaling={16898613699,{48,48},{967,661}},["inspection-panel"]={16898613509,{48,48},{563,918}},["arrow-left-from-line"]={16898612629,{48,48},{869,147}},ship={16898613777,{48,48},{771,98}},["ticket-percent"]={16898613869,{48,48},{257,869}},["arrow-right-square"]={16898612629,{48,48},{869,404}},["calendar-clock"]={16898612819,{48,48},{918,98}},x={16898613869,{48,48},{869,906}},voicemail={16898613869,{48,48},{869,710}},presentation={16898613699,{48,48},{771,196}},["tree-palm"]={16898613869,{48,48},{820,612}},popsicle={16898613699,{48,48},{563,869}},["captions-off"]={16898612819,{48,48},{661,869}},["align-vertical-justify-center"]={16898612629,{48,48},{49,869}},theater={16898613869,{48,48},{98,771}},tent={16898613869,{48,48},{49,771}},["repeat-1"]={16898613699,{48,48},{918,612}},stethoscope={16898613777,{48,48},{147,967}},["screen-share-off"]={16898613699,{48,48},{771,906}},["arrow-big-up"]={16898612629,{48,48},{918,306}},["volume-x"]={16898613869,{48,48},{710,869}},["mouse-pointer-click"]={16898613613,{48,48},{771,710}},["square-m"]={16898613777,{48,48},{306,967}},["hard-drive"]={16898613509,{48,48},{820,98}},["package-minus"]={16898613613,{48,48},{771,808}},cloud={16898613044,{48,48},{918,306}},["mouse-pointer-square-dashed"]={16898613613,{48,48},{710,771}},["flip-horizontal"]={16898613353,{48,48},{306,967}},["alert-circle"]={16898612629,{48,48},{869,0}},unplug={16898613869,{48,48},{710,771}},["badge-cent"]={16898612629,{48,48},{612,967}},["check-square-2"]={16898612819,{48,48},{820,759}},["monitor-check"]={16898613613,{48,48},{196,771}},trello={16898613869,{48,48},{612,820}},["paintbrush-2"]={16898613613,{48,48},{967,404}},["bar-chart-horizontal"]={16898612629,{48,48},{710,967}},["book-plus"]={16898612819,{48,48},{771,404}},torus={16898613869,{48,48},{147,771}},["panel-right-close"]={16898613613,{48,48},{453,967}},["heart-handshake"]={16898613509,{48,48},{869,563}},trees={16898613869,{48,48},{661,771}},ham={16898613509,{48,48},{355,771}},text={16898613869,{48,48},{771,98}},["nut-off"]={16898613613,{48,48},{98,967}},["bean-off"]={16898612629,{48,48},{869,955}},rat={16898613699,{48,48},{869,612}},["separator-horizontal"]={16898613699,{48,48},{918,906}},["square-arrow-up-right"]={16898613777,{48,48},{820,661}},["signal-zero"]={16898613777,{48,48},{514,869}},citrus={16898613044,{48,48},{306,820}},["phone-missed"]={16898613699,{48,48},{771,98}},["user-round-check"]={16898613869,{48,48},{869,404}},["battery-medium"]={16898612629,{48,48},{869,906}},["square-minus"]={16898613777,{48,48},{918,612}},hotel={16898613509,{48,48},{98,869}},["folder-output"]={16898613353,{48,48},{771,808}},["ice-cream"]={16898613509,{48,48},{869,355}},menu={16898613613,{48,48},{49,820}},["arrow-up-left-square"]={16898612629,{48,48},{710,820}},lightbulb={16898613509,{48,48},{918,196}},["badge-help"]={16898612629,{48,48},{147,967}},angry={16898612629,{48,48},{257,918}},outdent={16898613613,{48,48},{918,661}},["circle-dot-dashed"]={16898613044,{48,48},{771,514}},speech={16898613777,{48,48},{820,147}},["cake-slice"]={16898612819,{48,48},{661,820}},["git-graph"]={16898613509,{48,48},{0,771}},armchair={16898612629,{48,48},{820,147}},["qr-code"]={16898613699,{48,48},{967,257}},copy={16898613044,{48,48},{918,612}},goal={16898613509,{48,48},{563,771}},["trending-down"]={16898613869,{48,48},{563,869}},haze={16898613509,{48,48},{98,820}},nfc={16898613613,{48,48},{612,918}},["receipt-russian-ruble"]={16898613699,{48,48},{514,967}},disc={16898613044,{48,48},{661,967}},["notebook-tabs"]={16898613613,{48,48},{967,98}},["panels-left-bottom"]={16898613613,{48,48},{820,906}},videotape={16898613869,{48,48},{967,612}},["sun-moon"]={16898613777,{48,48},{967,196}},calendar={16898612819,{48,48},{355,918}},["minus-circle"]={16898613613,{48,48},{869,98}},sunset={16898613777,{48,48},{967,710}},["navigation-2"]={16898613613,{48,48},{869,661}},["message-square-heart"]={16898613613,{48,48},{771,147}},["rectangle-ellipsis"]={16898613699,{48,48},{820,196}},["badge-plus"]={16898612629,{48,48},{918,710}},["indian-rupee"]={16898613509,{48,48},{710,771}},["monitor-dot"]={16898613613,{48,48},{147,820}},delete={16898613044,{48,48},{661,918}},["clipboard-pen-line"]={16898613044,{48,48},{918,0}},["folder-search"]={16898613353,{48,48},{918,196}},["utensils-crossed"]={16898613869,{48,48},{918,147}},dices={16898613044,{48,48},{918,710}},reply={16898613699,{48,48},{612,918}},["flask-round"]={16898613353,{48,48},{404,869}},pause={16898613699,{48,48},{0,771}},shrub={16898613777,{48,48},{306,820}},flag={16898613353,{48,48},{98,918}},underline={16898613869,{48,48},{820,404}},["align-horizontal-distribute-end"]={16898612629,{48,48},{355,771}},newspaper={16898613613,{48,48},{661,869}},table={16898613777,{48,48},{820,955}},["move-vertical"]={16898613613,{48,48},{820,453}},["file-pen-line"]={16898613353,{48,48},{612,820}},["badge-russian-ruble"]={16898612629,{48,48},{820,808}},radius={16898613699,{48,48},{257,967}},["loader-2"]={16898613509,{48,48},{820,857}},pilcrow={16898613699,{48,48},{612,771}},["scan-face"]={16898613699,{48,48},{820,808}},spade={16898613777,{48,48},{514,918}},["book-user"]={16898612819,{48,48},{918,514}},["flip-vertical"]={16898613353,{48,48},{918,612}},["square-arrow-down"]={16898613777,{48,48},{453,771}},["circle-plus"]={16898613044,{48,48},{869,0}},view={16898613869,{48,48},{918,661}},cctv={16898612819,{48,48},{355,967}},["more-horizontal"]={16898613613,{48,48},{257,967}},["file-key-2"]={16898613353,{48,48},{404,771}},["pause-octagon"]={16898613699,{48,48},{771,0}},["circle-arrow-out-down-left"]={16898612819,{48,48},{771,955}},volume={16898613869,{48,48},{661,918}},facebook={16898613353,{48,48},{563,771}},["octagon-alert"]={16898613613,{48,48},{918,404}},["panel-bottom-dashed"]={16898613613,{48,48},{918,710}},["book-a"]={16898612819,{48,48},{820,563}},["align-end-vertical"]={16898612629,{48,48},{820,306}},["user-x-2"]={16898613869,{48,48},{771,759}},chrome={16898612819,{48,48},{820,857}},["receipt-japanese-yen"]={16898613699,{48,48},{612,869}},rabbit={16898613699,{48,48},{869,355}},["scissors-square"]={16898613699,{48,48},{869,808}},["check-square"]={16898612819,{48,48},{771,808}},["train-front-tunnel"]={16898613869,{48,48},{771,404}},["panel-left-dashed"]={16898613613,{48,48},{661,967}},fish={16898613353,{48,48},{869,147}},slack={16898613777,{48,48},{0,918}},sliders={16898613777,{48,48},{404,771}},["message-circle-warning"]={16898613613,{48,48},{771,612}},map={16898613613,{48,48},{306,771}},route={16898613699,{48,48},{404,918}},["arrow-up-left"]={16898612629,{48,48},{661,869}},award={16898612629,{48,48},{918,661}},["message-square-plus"]={16898613613,{48,48},{49,869}},["unfold-horizontal"]={16898613869,{48,48},{355,869}},["area-chart"]={16898612629,{48,48},{869,98}},["music-4"]={16898613613,{48,48},{306,967}},["shield-x"]={16898613777,{48,48},{514,820}},["plane-landing"]={16898613699,{48,48},{771,147}},["disc-3"]={16898613044,{48,48},{771,857}},["columns-4"]={16898613044,{48,48},{710,771}},["archive-x"]={16898612629,{48,48},{967,0}},["square-dashed-kanban"]={16898613777,{48,48},{98,918}},["users-2"]={16898613869,{48,48},{612,918}},["shield-off"]={16898613777,{48,48},{820,514}},compass={16898613044,{48,48},{514,967}},vegan={16898613869,{48,48},{967,355}},["message-circle-plus"]={16898613613,{48,48},{257,869}},["stop-circle"]={16898613777,{48,48},{453,918}},nut={16898613613,{48,48},{967,355}},search={16898613699,{48,48},{918,857}},files={16898613353,{48,48},{771,710}},["send-to-back"]={16898613699,{48,48},{820,955}},["alarm-clock"]={16898612629,{48,48},{257,820}},["shopping-basket"]={16898613777,{48,48},{0,869}},send={16898613699,{48,48},{967,857}},["chevron-left-square"]={16898612819,{48,48},{453,918}},["terminal-square"]={16898613869,{48,48},{0,820}},wifi={16898613869,{48,48},{869,808}},["skip-back"]={16898613777,{48,48},{147,771}},["wrap-text"]={16898613869,{48,48},{869,857}},["file-scan"]={16898613353,{48,48},{820,147}},["message-square-dashed"]={16898613613,{48,48},{918,0}},trophy={16898613869,{48,48},{820,147}},umbrella={16898613869,{48,48},{869,355}},touchpad={16898613869,{48,48},{49,869}},["clipboard-copy"]={16898613044,{48,48},{820,563}},pentagon={16898613699,{48,48},{771,306}},["arrow-up-from-line"]={16898612629,{48,48},{820,710}},["circle-chevron-up"]={16898613044,{48,48},{771,0}},worm={16898613869,{48,48},{918,808}},["lamp-desk"]={16898613509,{48,48},{355,918}},["circle-arrow-up"]={16898612819,{48,48},{967,857}},zap={16898613869,{48,48},{918,906}},boxes={16898612819,{48,48},{196,771}},["swiss-franc"]={16898613777,{48,48},{820,857}},["move-left"]={16898613613,{48,48},{98,918}},["chevron-up"]={16898612819,{48,48},{710,918}},instagram={16898613509,{48,48},{514,967}},["pen-tool"]={16898613699,{48,48},{820,0}},["pencil-ruler"]={16898613699,{48,48},{0,820}},["grid-2x2"]={16898613509,{48,48},{771,98}},["arrow-big-down-dash"]={16898612629,{48,48},{771,196}},["clipboard-edit"]={16898613044,{48,48},{771,612}},mic={16898613613,{48,48},{820,612}},["file-minus-2"]={16898613353,{48,48},{869,563}},gitlab={16898613509,{48,48},{820,257}},["rotate-3d"]={16898613699,{48,48},{147,918}},["spell-check"]={16898613777,{48,48},{196,771}},popcorn={16898613699,{48,48},{612,820}},blocks={16898612819,{48,48},{49,820}},["washing-machine"]={16898613869,{48,48},{918,710}},siren={16898613777,{48,48},{771,147}},["cloud-sun"]={16898613044,{48,48},{0,967}},circle={16898613044,{48,48},{771,355}},["shield-alert"]={16898613777,{48,48},{49,771}},rainbow={16898613699,{48,48},{918,563}},["separator-vertical"]={16898613699,{48,48},{869,955}},ampersands={16898612629,{48,48},{355,820}},["user-search"]={16898613869,{48,48},{918,612}},fence={16898613353,{48,48},{98,771}},["square-user-round"]={16898613777,{48,48},{355,967}},sunrise={16898613777,{48,48},{453,967}},strikethrough={16898613777,{48,48},{869,759}},["calendar-days"]={16898612819,{48,48},{869,147}},["dollar-sign"]={16898613044,{48,48},{820,857}},["message-square-quote"]={16898613613,{48,48},{0,918}},["list-minus"]={16898613509,{48,48},{820,808}},["cloud-hail"]={16898613044,{48,48},{967,0}},upload={16898613869,{48,48},{612,869}},["app-window-mac"]={16898612629,{48,48},{661,771}},ellipsis={16898613353,{48,48},{771,49}},["copy-check"]={16898613044,{48,48},{453,820}},history={16898613509,{48,48},{869,98}},satellite={16898613699,{48,48},{147,967}},["bookmark-plus"]={16898612819,{48,48},{612,820}},["folder-key"]={16898613353,{48,48},{355,967}},["lamp-ceiling"]={16898613509,{48,48},{404,869}},["circle-power"]={16898613044,{48,48},{820,49}},hourglass={16898613509,{48,48},{49,918}},keyboard={16898613509,{48,48},{453,820}},triangle={16898613869,{48,48},{869,98}},["layers-2"]={16898613509,{48,48},{196,869}},["battery-full"]={16898612629,{48,48},{967,808}},["user-minus"]={16898613869,{48,48},{49,967}},["x-octagon"]={16898613869,{48,48},{967,808}},["folder-tree"]={16898613353,{48,48},{967,404}},command={16898613044,{48,48},{563,918}},["badge-dollar-sign"]={16898612629,{48,48},{918,196}},["align-start-vertical"]={16898612629,{48,48},{820,98}},["chevrons-down"]={16898612819,{48,48},{967,196}},["bluetooth-off"]={16898612819,{48,48},{869,257}},cannabis={16898612819,{48,48},{710,820}},book={16898612819,{48,48},{820,612}},hammer={16898613509,{48,48},{306,820}},["circle-minus"]={16898613044,{48,48},{771,306}},["audio-waveform"]={16898612629,{48,48},{967,612}},["moon-star"]={16898613613,{48,48},{355,869}},["arrow-right"]={16898612629,{48,48},{453,820}},sparkle={16898613777,{48,48},{967,0}},wand={16898613869,{48,48},{404,967}},["calendar-minus-2"]={16898612819,{48,48},{147,869}},["copy-minus"]={16898613044,{48,48},{404,869}},["folder-input"]={16898613353,{48,48},{453,869}},["book-image"]={16898612819,{48,48},{771,147}},shirt={16898613777,{48,48},{98,771}},["server-off"]={16898613699,{48,48},{967,955}},["move-up"]={16898613613,{48,48},{869,404}},["plug-2"]={16898613699,{48,48},{869,306}},radio={16898613699,{48,48},{306,918}},brackets={16898612819,{48,48},{98,869}},["calendar-heart"]={16898612819,{48,48},{196,820}},["list-ordered"]={16898613509,{48,48},{710,918}},["mic-off"]={16898613613,{48,48},{918,514}},["arrow-big-left"]={16898612629,{48,48},{98,869}},["square-split-horizontal"]={16898613777,{48,48},{918,404}},["tree-deciduous"]={16898613869,{48,48},{869,563}},["sun-snow"]={16898613777,{48,48},{196,967}},["user-2"]={16898613869,{48,48},{514,967}},["help-circle"]={16898613509,{48,48},{563,869}},["clock-2"]={16898613044,{48,48},{771,404}},["calendar-fold"]={16898612819,{48,48},{820,196}},["fish-off"]={16898613353,{48,48},{967,49}},baby={16898612629,{48,48},{771,808}},leaf={16898613509,{48,48},{918,661}},["fold-vertical"]={16898613353,{48,48},{661,869}},hop={16898613509,{48,48},{196,771}},paperclip={16898613613,{48,48},{918,857}},cigarette={16898612819,{48,48},{967,759}},minus={16898613613,{48,48},{771,196}},["smile-plus"]={16898613777,{48,48},{918,514}},["chevron-right-circle"]={16898612819,{48,48},{967,661}},["star-off"]={16898613777,{48,48},{612,967}},["git-pull-request-closed"]={16898613509,{48,48},{771,514}},["badge-check"]={16898612629,{48,48},{967,147}},["test-tube-2"]={16898613869,{48,48},{771,306}},["kanban-square"]={16898613509,{48,48},{98,918}},["plug-zap"]={16898613699,{48,48},{771,404}},["heading-4"]={16898613509,{48,48},{820,355}},["git-pull-request-create"]={16898613509,{48,48},{820,0}},["replace-all"]={16898613699,{48,48},{771,759}},["receipt-swiss-franc"]={16898613699,{48,48},{967,49}},["square-dashed-bottom-code"]={16898613777,{48,48},{196,820}},["clock-7"]={16898613044,{48,48},{918,514}},["scan-text"]={16898613699,{48,48},{661,967}},["shower-head"]={16898613777,{48,48},{771,355}},["equal-not"]={16898613353,{48,48},{49,771}},["move-down"]={16898613613,{48,48},{196,820}},["ticket-slash"]={16898613869,{48,48},{820,563}},ruler={16898613699,{48,48},{710,869}},["circle-user-round"]={16898613044,{48,48},{0,869}},subscript={16898613777,{48,48},{820,808}},["alarm-minus"]={16898612629,{48,48},{820,514}},["layout-grid"]={16898613509,{48,48},{918,404}},cog={16898613044,{48,48},{918,563}},dog={16898613044,{48,48},{869,808}},swords={16898613777,{48,48},{967,759}},["panel-right-dashed"]={16898613613,{48,48},{967,710}},["ship-wheel"]={16898613777,{48,48},{820,49}},bot={16898612819,{48,48},{869,98}},["trash-2"]={16898613869,{48,48},{257,918}},["chevron-down-square"]={16898612819,{48,48},{918,196}},dot={16898613044,{48,48},{918,808}},["file-symlink"]={16898613353,{48,48},{967,257}},["clipboard-paste"]={16898613044,{48,48},{514,869}},plug={16898613699,{48,48},{404,771}},["book-heart"]={16898612819,{48,48},{820,98}},["circle-parking"]={16898613044,{48,48},{820,514}},["volume-1"]={16898613869,{48,48},{820,759}},["circle-chevron-right"]={16898612819,{48,48},{967,955}},speaker={16898613777,{48,48},{869,98}},timer={16898613869,{48,48},{918,0}},forward={16898613353,{48,48},{771,857}},["file-up"]={16898613353,{48,48},{453,771}},["between-vertical-start"]={16898612819,{48,48},{820,514}},database={16898613044,{48,48},{710,869}},["panel-right"]={16898613613,{48,48},{820,857}},["log-out"]={16898613509,{48,48},{820,955}},["git-branch-plus"]={16898613353,{48,48},{967,857}},["clipboard-minus"]={16898613044,{48,48},{563,820}},["file-text"]={16898613353,{48,48},{869,355}},["arrow-right-circle"]={16898612629,{48,48},{49,967}},["table-rows-split"]={16898613777,{48,48},{869,906}},watch={16898613869,{48,48},{869,759}},["cloud-upload"]={16898613044,{48,48},{967,257}},banknote={16898612629,{48,48},{453,967}},["folder-up"]={16898613353,{48,48},{918,453}},["list-checks"]={16898613509,{48,48},{404,967}},bug={16898612819,{48,48},{257,967}},["circle-chevron-left"]={16898612819,{48,48},{918,955}},["arrow-down"]={16898612629,{48,48},{967,49}},["arrow-up-down"]={16898612629,{48,48},{918,612}},["file-audio"]={16898613353,{48,48},{771,355}},["whole-word"]={16898613869,{48,48},{967,710}},monitor={16898613613,{48,48},{404,820}},["flag-off"]={16898613353,{48,48},{820,196}},["align-right"]={16898612629,{48,48},{918,0}},["circle-stop"]={16898613044,{48,48},{49,820}},infinity={16898613509,{48,48},{661,820}},["arrow-big-down"]={16898612629,{48,48},{196,771}},["circle-parking-off"]={16898613044,{48,48},{257,820}},["calendar-x-2"]={16898612819,{48,48},{453,820}},["user-plus"]={16898613869,{48,48},{918,355}},["move-diagonal-2"]={16898613613,{48,48},{967,49}},["gallery-horizontal-end"]={16898613353,{48,48},{967,710}},["panel-top-dashed"]={16898613613,{48,48},{710,967}},["tram-front"]={16898613869,{48,48},{306,869}},podcast={16898613699,{48,48},{820,612}},["image-minus"]={16898613509,{48,48},{771,453}},["flip-vertical-2"]={16898613353,{48,48},{967,563}},github={16898613509,{48,48},{0,820}},pocket={16898613699,{48,48},{869,563}},printer={16898613699,{48,48},{196,771}},["megaphone-off"]={16898613613,{48,48},{514,820}},["file-bar-chart-2"]={16898613353,{48,48},{869,514}},["arrow-big-right"]={16898612629,{48,48},{0,967}},replace={16898613699,{48,48},{710,820}},["toy-brick"]={16898613869,{48,48},{918,257}},["square-chevron-down"]={16898613777,{48,48},{514,967}},["dice-1"]={16898613044,{48,48},{147,967}},["scan-search"]={16898613699,{48,48},{710,918}},["sticky-note"]={16898613777,{48,48},{918,453}},["shield-check"]={16898613777,{48,48},{820,257}},["hand-metal"]={16898613509,{48,48},{771,612}},["x-circle"]={16898613869,{48,48},{771,955}},["spell-check-2"]={16898613777,{48,48},{771,196}},["minus-square"]={16898613613,{48,48},{820,147}},["box-select"]={16898612819,{48,48},{820,147}},sprout={16898613777,{48,48},{918,306}},waypoints={16898613869,{48,48},{771,857}},["ice-cream-cone"]={16898613509,{48,48},{918,306}},["text-quote"]={16898613869,{48,48},{514,820}},wind={16898613869,{48,48},{820,857}},["layout-panel-left"]={16898613509,{48,48},{453,869}},["circle-percent"]={16898613044,{48,48},{563,771}},["circle-arrow-out-down-right"]={16898612819,{48,48},{967,808}},["square-x"]={16898613777,{48,48},{918,661}},italic={16898613509,{48,48},{967,49}},["step-forward"]={16898613777,{48,48},{196,918}},["a-arrow-down"]={16898612629,{48,48},{771,0}},container={16898613044,{48,48},{967,306}},sticker={16898613777,{48,48},{967,404}},["parking-circle-off"]={16898613613,{48,48},{820,955}},import={16898613509,{48,48},{967,514}},vault={16898613869,{48,48},{98,967}},["square-terminal"]={16898613777,{48,48},{404,918}},["file-music"]={16898613353,{48,48},{771,661}},beef={16898612819,{48,48},{0,771}},["route-off"]={16898613699,{48,48},{453,869}},["timer-reset"]={16898613869,{48,48},{514,869}},["monitor-stop"]={16898613613,{48,48},{820,404}},smile={16898613777,{48,48},{869,563}},["signpost-big"]={16898613777,{48,48},{869,49}},["folder-lock"]={16898613353,{48,48},{967,612}},["square-percent"]={16898613777,{48,48},{661,869}},["navigation-off"]={16898613613,{48,48},{820,710}},["arrow-left"]={16898612629,{48,48},{98,918}},["car-taxi-front"]={16898612819,{48,48},{967,98}},laugh={16898613509,{48,48},{869,196}},["x-square"]={16898613869,{48,48},{918,857}},["step-back"]={16898613777,{48,48},{918,196}},equal={16898613353,{48,48},{0,820}},megaphone={16898613613,{48,48},{869,0}},["calendar-x"]={16898612819,{48,48},{404,869}},egg={16898613353,{48,48},{514,771}},["video-off"]={16898613869,{48,48},{404,918}},["japanese-yen"]={16898613509,{48,48},{820,196}},library={16898613509,{48,48},{710,869}},["file-terminal"]={16898613353,{48,48},{918,306}},quote={16898613699,{48,48},{918,306}},accessibility={16898612629,{48,48},{257,771}},["square-library"]={16898613777,{48,48},{355,918}},salad={16898613699,{48,48},{967,147}},["tally-2"]={16898613869,{48,48},{771,0}},sheet={16898613777,{48,48},{820,0}},["circle-check-big"]={16898612819,{48,48},{918,906}},["map-pinned"]={16898613613,{48,48},{771,306}},["corner-down-left"]={16898613044,{48,48},{771,759}},dribbble={16898613044,{48,48},{918,857}},["pilcrow-square"]={16898613699,{48,48},{771,612}},["lamp-wall-up"]={16898613509,{48,48},{918,612}},["book-dashed"]={16898612819,{48,48},{514,869}},["unfold-vertical"]={16898613869,{48,48},{306,918}},["tree-pine"]={16898613869,{48,48},{771,661}},["receipt-indian-rupee"]={16898613699,{48,48},{661,820}},["check-circle-2"]={16898612819,{48,48},{918,661}},["flask-conical"]={16898613353,{48,48},{453,820}},["package-search"]={16898613613,{48,48},{612,967}},columns={16898613044,{48,48},{661,820}},["folder-sync"]={16898613353,{48,48},{147,967}},fingerprint={16898613353,{48,48},{563,918}},["arrow-up-narrow-wide"]={16898612629,{48,48},{612,918}},frame={16898613353,{48,48},{710,918}},["clock-12"]={16898613044,{48,48},{820,355}},images={16898613509,{48,48},{257,967}},lollipop={16898613509,{48,48},{967,857}},["folder-root"]={16898613353,{48,48},{612,967}},["arrow-left-circle"]={16898612629,{48,48},{918,98}},["lamp-floor"]={16898613509,{48,48},{306,967}},image={16898613509,{48,48},{306,918}},["baggage-claim"]={16898612629,{48,48},{967,196}},bike={16898612819,{48,48},{771,563}},option={16898613613,{48,48},{355,967}},["scroll-text"]={16898613699,{48,48},{967,759}},["toggle-right"]={16898613869,{48,48},{820,98}},["ferris-wheel"]={16898613353,{48,48},{49,820}},["camera-off"]={16898612819,{48,48},{306,967}},["function-square"]={16898613353,{48,48},{453,967}},group={16898613509,{48,48},{820,306}},codesandbox={16898613044,{48,48},{257,967}},["message-circle-question"]={16898613613,{48,48},{869,514}},["tent-tree"]={16898613869,{48,48},{771,49}},["rectangle-horizontal"]={16898613699,{48,48},{196,820}},subtitles={16898613777,{48,48},{771,857}},mail={16898613613,{48,48},{820,0}},["brain-cog"]={16898612819,{48,48},{0,967}},["hand-platter"]={16898613509,{48,48},{612,771}},club={16898613044,{48,48},{771,453}},twitch={16898613869,{48,48},{49,918}},pipette={16898613699,{48,48},{869,49}},user={16898613869,{48,48},{661,869}},["align-vertical-space-around"]={16898612629,{48,48},{869,306}},["test-tubes"]={16898613869,{48,48},{820,514}},wheat={16898613869,{48,48},{453,967}},["axis-3d"]={16898612629,{48,48},{820,759}},folders={16898613353,{48,48},{967,661}},diff={16898613044,{48,48},{869,759}},puzzle={16898613699,{48,48},{49,918}},["package-2"]={16898613613,{48,48},{869,710}},indent={16898613509,{48,48},{771,710}},tangent={16898613869,{48,48},{771,514}},["power-circle"]={16898613699,{48,48},{967,0}},["badge-pound-sterling"]={16898612629,{48,48},{869,759}},["mail-minus"]={16898613509,{48,48},{967,955}},["circle-slash"]={16898613044,{48,48},{98,771}},["app-window"]={16898612629,{48,48},{612,820}},["move-down-right"]={16898613613,{48,48},{820,196}},["parking-square-off"]={16898613613,{48,48},{869,955}},["clipboard-pen"]={16898613044,{48,48},{869,49}},["notepad-text"]={16898613613,{48,48},{147,918}},["signal-low"]={16898613777,{48,48},{612,771}},home={16898613509,{48,48},{820,147}},list={16898613509,{48,48},{869,808}},plus={16898613699,{48,48},{257,918}},["square-arrow-right"]={16898613777,{48,48},{918,563}},["scissors-square-dashed-bottom"]={16898613699,{48,48},{918,759}},["remove-formatting"]={16898613699,{48,48},{967,563}},["bookmark-check"]={16898612819,{48,48},{771,661}},["send-horizontal"]={16898613699,{48,48},{869,906}},["chevrons-left-right"]={16898612819,{48,48},{196,967}},["folder-kanban"]={16898613353,{48,48},{404,918}},["a-arrow-up"]={16898612629,{48,48},{0,771}},["list-restart"]={16898613509,{48,48},{967,196}},["cloud-moon"]={16898613044,{48,48},{820,147}},["book-audio"]={16898612819,{48,48},{771,612}},["vibrate-off"]={16898613869,{48,48},{869,453}},["mail-check"]={16898613509,{48,48},{918,955}},["panel-top-inactive"]={16898613613,{48,48},{967,759}},["file-type-2"]={16898613353,{48,48},{820,404}},["file-code"]={16898613353,{48,48},{869,49}},donut={16898613044,{48,48},{771,906}},["list-todo"]={16898613509,{48,48},{967,453}},dna={16898613044,{48,48},{967,710}},["monitor-down"]={16898613613,{48,48},{98,869}},["cassette-tape"]={16898612819,{48,48},{918,404}},["battery-low"]={16898612629,{48,48},{918,857}},flashlight={16898613353,{48,48},{869,404}},wine={16898613869,{48,48},{710,967}},signpost={16898613777,{48,48},{820,98}},["creative-commons"]={16898613044,{48,48},{147,918}},["globe-2"]={16898613509,{48,48},{257,820}},landmark={16898613509,{48,48},{771,759}},["map-pin"]={16898613613,{48,48},{820,257}},["clipboard-x"]={16898613044,{48,48},{98,820}},loader={16898613509,{48,48},{710,967}},bold={16898612819,{48,48},{355,771}},["dice-2"]={16898613044,{48,48},{967,404}},["file-type"]={16898613353,{48,48},{771,453}},utensils={16898613869,{48,48},{869,196}},beer={16898612819,{48,48},{257,771}},["file-video-2"]={16898613353,{48,48},{404,820}},["chef-hat"]={16898612819,{48,48},{661,918}},rocket={16898613699,{48,48},{918,147}},bird={16898612819,{48,48},{869,0}},["file-x"]={16898613353,{48,48},{869,612}},["move-diagonal"]={16898613613,{48,48},{918,98}},["folder-minus"]={16898613353,{48,48},{918,661}},["door-closed"]={16898613044,{48,48},{710,967}},["bluetooth-connected"]={16898612819,{48,48},{0,869}},["layout-template"]={16898613509,{48,48},{355,967}},["air-vent"]={16898612629,{48,48},{820,0}},["rows-2"]={16898613699,{48,48},{967,612}},["pen-square"]={16898613699,{48,48},{514,771}},["panel-bottom-close"]={16898613613,{48,48},{967,661}},["hand-heart"]={16898613509,{48,48},{869,514}},["file-code-2"]={16898613353,{48,48},{918,0}},["arrow-down-wide-narrow"]={16898612629,{48,48},{563,918}},["clock-10"]={16898613044,{48,48},{918,257}},drumstick={16898613044,{48,48},{869,955}},["disc-2"]={16898613044,{48,48},{820,808}},["skip-forward"]={16898613777,{48,48},{98,820}},skull={16898613777,{48,48},{49,869}},["chevron-left"]={16898612819,{48,48},{404,967}},["split-square-vertical"]={16898613777,{48,48},{49,918}},snowflake={16898613777,{48,48},{771,661}},key={16898613509,{48,48},{869,404}},["clock-11"]={16898613044,{48,48},{869,306}},["sliders-horizontal"]={16898613777,{48,48},{820,355}},["ticket-plus"]={16898613869,{48,48},{869,514}},["square-dashed-bottom"]={16898613777,{48,48},{147,869}},["mic-vocal"]={16898613613,{48,48},{869,563}},["activity-square"]={16898612629,{48,48},{771,514}},["monitor-pause"]={16898613613,{48,48},{0,967}},["book-open-check"]={16898612819,{48,48},{918,257}},projector={16898613699,{48,48},{147,820}},["lasso-select"]={16898613509,{48,48},{967,98}},["folder-open-dot"]={16898613353,{48,48},{869,710}},["align-justify"]={16898612629,{48,48},{563,820}},["log-in"]={16898613509,{48,48},{869,906}},tag={16898613777,{48,48},{967,906}},bus={16898612819,{48,48},{820,661}},["locate-fixed"]={16898613509,{48,48},{967,759}},["bed-single"]={16898612629,{48,48},{967,955}},["dice-4"]={16898613044,{48,48},{453,918}},["file-spreadsheet"]={16898613353,{48,48},{49,918}},["sun-dim"]={16898613777,{48,48},{710,918}},["clipboard-list"]={16898613044,{48,48},{612,771}},gamepad={16898613353,{48,48},{967,759}},["contact-round"]={16898613044,{48,48},{98,918}},["align-horizontal-space-around"]={16898612629,{48,48},{771,612}},["music-2"]={16898613613,{48,48},{404,869}},["hard-hat"]={16898613509,{48,48},{771,147}},["file-badge"]={16898613353,{48,48},{257,869}},["battery-warning"]={16898612629,{48,48},{820,955}},rows={16898613699,{48,48},{820,759}},["arrow-down-from-line"]={16898612629,{48,48},{404,820}},["rows-4"]={16898613699,{48,48},{869,710}},biohazard={16898612819,{48,48},{514,820}},["book-up"]={16898612819,{48,48},{257,918}},["heading-6"]={16898613509,{48,48},{404,771}},["scale-3d"]={16898613699,{48,48},{453,918}},["chevron-down-circle"]={16898612819,{48,48},{967,147}},["mail-x"]={16898613613,{48,48},{514,771}},["square-dashed-mouse-pointer"]={16898613777,{48,48},{49,967}},["user-cog"]={16898613869,{48,48},{147,869}},["satellite-dish"]={16898613699,{48,48},{196,918}},["alarm-clock-minus"]={16898612629,{48,48},{820,257}},pizza={16898613699,{48,48},{820,98}},["pc-case"]={16898613699,{48,48},{257,771}},["move-down-left"]={16898613613,{48,48},{869,147}},school={16898613699,{48,48},{453,967}},orbit={16898613613,{48,48},{967,612}},["file-minus"]={16898613353,{48,48},{820,612}},["rotate-ccw"]={16898613699,{48,48},{967,355}},["align-horizontal-justify-center"]={16898612629,{48,48},{257,869}},["phone-incoming"]={16898613699,{48,48},{820,49}},antenna={16898612629,{48,48},{869,563}},["memory-stick"]={16898613613,{48,48},{771,98}},["scan-eye"]={16898613699,{48,48},{869,759}},["align-center-vertical"]={16898612629,{48,48},{49,820}},["square-check"]={16898613777,{48,48},{563,918}},["align-end-horizontal"]={16898612629,{48,48},{869,257}},["message-square-off"]={16898613613,{48,48},{98,820}},["folder-open"]={16898613353,{48,48},{820,759}},["contact-2"]={16898613044,{48,48},{147,869}},["parking-circle"]={16898613613,{48,48},{967,857}},["menu-square"]={16898613613,{48,48},{98,771}},["hand-coins"]={16898613509,{48,48},{257,869}},["message-circle-code"]={16898613613,{48,48},{869,257}},["arrow-up-wide-narrow"]={16898612629,{48,48},{147,918}},["copy-x"]={16898613044,{48,48},{967,563}},clock={16898613044,{48,48},{771,661}},["file-pen"]={16898613353,{48,48},{563,869}},["git-compare-arrows"]={16898613353,{48,48},{918,955}},["square-arrow-down-right"]={16898613777,{48,48},{771,453}},joystick={16898613509,{48,48},{196,820}},["align-vertical-space-between"]={16898612629,{48,48},{820,355}},["file-pie-chart"]={16898613353,{48,48},{514,918}},gem={16898613353,{48,48},{918,857}},["calendar-plus"]={16898612819,{48,48},{918,355}},["bell-electric"]={16898612819,{48,48},{514,771}},["arrow-down-z-a"]={16898612629,{48,48},{514,967}},bath={16898612629,{48,48},{820,906}},anvil={16898612629,{48,48},{820,612}},["unlink-2"]={16898613869,{48,48},{918,563}},["archive-restore"]={16898612629,{48,48},{514,918}},archive={16898612629,{48,48},{918,49}},["folder-check"]={16898613353,{48,48},{563,967}},["arrow-big-left-dash"]={16898612629,{48,48},{147,820}},["book-key"]={16898612819,{48,48},{147,771}},ribbon={16898613699,{48,48},{967,98}},["package-open"]={16898613613,{48,48},{710,869}},["arrow-down-0-1"]={16898612629,{48,48},{869,355}},["library-big"]={16898613509,{48,48},{820,759}},["file-json"]={16898613353,{48,48},{771,404}},["arrow-down-a-z"]={16898612629,{48,48},{771,453}},["arrow-down-left"]={16898612629,{48,48},{257,967}},["square-scissors"]={16898613777,{48,48},{147,918}},["move-up-left"]={16898613613,{48,48},{967,306}},["arrow-down-up"]={16898612629,{48,48},{612,869}},["folder-heart"]={16898613353,{48,48},{869,453}},["gauge-circle"]={16898613353,{48,48},{820,906}},percent={16898613699,{48,48},{771,563}},["arrow-up-1-0"]={16898612629,{48,48},{355,918}},["arrow-up-a-z"]={16898612629,{48,48},{306,967}},["circle-arrow-right"]={16898612819,{48,48},{820,955}},["panel-bottom-inactive"]={16898613613,{48,48},{869,759}},["arrow-up"]={16898612629,{48,48},{967,355}},asterisk={16898612629,{48,48},{869,453}},["gallery-vertical"]={16898613353,{48,48},{771,906}},["swatch-book"]={16898613777,{48,48},{869,808}},["receipt-cent"]={16898613699,{48,48},{771,710}},["audio-lines"]={16898612629,{48,48},{355,967}},["folder-archive"]={16898613353,{48,48},{612,918}},["folder-symlink"]={16898613353,{48,48},{196,918}},["columns-3"]={16898613044,{48,48},{771,710}},ban={16898612629,{48,48},{196,967}},["message-square-x"]={16898613613,{48,48},{404,771}},["paint-roller"]={16898613613,{48,48},{147,967}},["folder-search-2"]={16898613353,{48,48},{967,147}},fan={16898613353,{48,48},{869,0}},["badge-euro"]={16898612629,{48,48},{196,918}},["badge-info"]={16898612629,{48,48},{918,453}},["building-2"]={16898612819,{48,48},{967,514}},square={16898613777,{48,48},{869,710}},medal={16898613613,{48,48},{563,771}},cake={16898612819,{48,48},{612,869}},["cloud-rain"]={16898613044,{48,48},{147,820}},["maximize-2"]={16898613613,{48,48},{820,514}},shell={16898613777,{48,48},{771,49}},wrench={16898613869,{48,48},{820,906}},badge={16898612629,{48,48},{661,967}},codepen={16898613044,{48,48},{306,918}},["corner-right-down"]={16898613044,{48,48},{563,967}},["flag-triangle-right"]={16898613353,{48,48},{147,869}},network={16898613613,{48,48},{710,820}},["bar-chart-3"]={16898612629,{48,48},{918,759}},bell={16898612819,{48,48},{820,257}},["bar-chart"]={16898612629,{48,48},{967,759}},ratio={16898613699,{48,48},{820,661}},["square-chevron-up"]={16898613777,{48,48},{869,147}},["brick-wall"]={16898612819,{48,48},{918,306}},["user-check"]={16898613869,{48,48},{918,98}},proportions={16898613699,{48,48},{98,869}},["alert-octagon"]={16898612629,{48,48},{820,49}},plane={16898613699,{48,48},{98,820}},["webhook-off"]={16898613869,{48,48},{661,967}},["thermometer-sun"]={16898613869,{48,48},{0,869}},["square-arrow-left"]={16898613777,{48,48},{404,820}},["mouse-pointer"]={16898613613,{48,48},{612,869}},heart={16898613509,{48,48},{661,771}},["test-tube-diagonal"]={16898613869,{48,48},{306,771}},["briefcase-medical"]={16898612819,{48,48},{820,404}},["align-vertical-distribute-start"]={16898612629,{48,48},{98,820}},mailbox={16898613613,{48,48},{771,49}},["bell-off"]={16898612819,{48,48},{771,49}},binary={16898612819,{48,48},{563,771}},["book-open-text"]={16898612819,{48,48},{869,306}},split={16898613777,{48,48},{0,967}},twitter={16898613869,{48,48},{0,967}},calculator={16898612819,{48,48},{563,918}},forklift={16898613353,{48,48},{869,759}},bluetooth={16898612819,{48,48},{771,355}},folder={16898613353,{48,48},{404,967}},["square-kanban"]={16898613777,{48,48},{404,869}},["message-square-diff"]={16898613613,{48,48},{869,49}},["square-sigma"]={16898613777,{48,48},{98,967}},["alarm-plus"]={16898612629,{48,48},{771,563}},star={16898613777,{48,48},{967,147}},["rotate-ccw-square"]={16898613699,{48,48},{98,967}},castle={16898612819,{48,48},{453,869}},["book-down"]={16898612819,{48,48},{918,0}},["file-volume-2"]={16898613353,{48,48},{306,918}},["book-headphones"]={16898612819,{48,48},{869,49}},power={16898613699,{48,48},{820,147}},album={16898612629,{48,48},{514,820}},["book-marked"]={16898612819,{48,48},{49,869}},["book-open"]={16898612819,{48,48},{820,355}},["file-box"]={16898613353,{48,48},{771,612}},["book-text"]={16898612819,{48,48},{404,771}},telescope={16898613869,{48,48},{820,0}},["glass-water"]={16898613509,{48,48},{771,306}},filter={16898613353,{48,48},{612,869}},glasses={16898613509,{48,48},{306,771}},["piggy-bank"]={16898613699,{48,48},{820,563}},["book-type"]={16898612819,{48,48},{355,820}},cuboid={16898613044,{48,48},{355,967}},["cloud-off"]={16898613044,{48,48},{771,196}},["check-check"]={16898612819,{48,48},{967,612}},activity={16898612629,{48,48},{514,771}},axe={16898612629,{48,48},{869,710}},["plane-takeoff"]={16898613699,{48,48},{147,771}},["book-x"]={16898612819,{48,48},{869,563}},["cloud-rain-wind"]={16898613044,{48,48},{196,771}},bookmark={16898612819,{48,48},{514,918}},["zoom-in"]={16898613869,{48,48},{869,955}},["square-pilcrow"]={16898613777,{48,48},{563,967}},["file-axis-3d"]={16898613353,{48,48},{355,771}},["receipt-euro"]={16898613699,{48,48},{710,771}},["brain-circuit"]={16898612819,{48,48},{49,918}},["briefcase-business"]={16898612819,{48,48},{869,355}},["bug-play"]={16898612819,{48,48},{306,918}},["tally-3"]={16898613869,{48,48},{0,771}},["clipboard-type"]={16898613044,{48,48},{147,771}},brush={16898612819,{48,48},{404,820}},["tally-5"]={16898613869,{48,48},{257,771}},["cable-car"]={16898612819,{48,48},{771,710}},cable={16898612819,{48,48},{710,771}},["calendar-check"]={16898612819,{48,48},{967,49}},["user-square-2"]={16898613869,{48,48},{869,661}},["calendar-minus"]={16898612819,{48,48},{98,918}},["calendar-plus-2"]={16898612819,{48,48},{967,306}},linkedin={16898613509,{48,48},{453,918}},["life-buoy"]={16898613509,{48,48},{661,918}},["calendar-search"]={16898612819,{48,48},{820,453}},["circle-chevron-down"]={16898612819,{48,48},{967,906}},["volume-2"]={16898613869,{48,48},{771,808}},["battery-charging"]={16898612629,{48,48},{771,955}},["russian-ruble"]={16898613699,{48,48},{661,918}},["square-arrow-up-left"]={16898613777,{48,48},{869,612}},["earth-lock"]={16898613353,{48,48},{771,0}},footprints={16898613353,{48,48},{918,710}},hash={16898613509,{48,48},{147,771}},building={16898612819,{48,48},{918,563}},ear={16898613044,{48,48},{967,955}},caravan={16898612819,{48,48},{869,196}},carrot={16898612819,{48,48},{196,869}},cherry={16898612819,{48,48},{612,967}},["user-check-2"]={16898613869,{48,48},{967,49}},["shield-plus"]={16898613777,{48,48},{771,563}},moon={16898613613,{48,48},{306,918}},["bell-minus"]={16898612819,{48,48},{820,0}},["image-up"]={16898613509,{48,48},{355,869}},["case-sensitive"]={16898612819,{48,48},{98,967}},drum={16898613044,{48,48},{918,906}},["arrow-up-z-a"]={16898612629,{48,48},{98,967}},sun={16898613777,{48,48},{967,453}},["gantt-chart-square"]={16898613353,{48,48},{918,808}},["align-horizontal-justify-start"]={16898612629,{48,48},{820,563}},["file-key"]={16898613353,{48,48},{355,820}},["monitor-smartphone"]={16898613613,{48,48},{918,306}},["move-3d"]={16898613613,{48,48},{514,967}},["scissors-line-dashed"]={16898613699,{48,48},{967,710}},["text-select"]={16898613869,{48,48},{820,49}},["case-lower"]={16898612819,{48,48},{147,918}},["plus-circle"]={16898613699,{48,48},{355,820}},["ticket-check"]={16898613869,{48,48},{355,771}},pyramid={16898613699,{48,48},{0,967}},["chevron-last"]={16898612819,{48,48},{967,404}},["user-cog-2"]={16898613869,{48,48},{196,820}},["refresh-cw-off"]={16898613699,{48,48},{453,820}},piano={16898613699,{48,48},{771,355}},["picture-in-picture-2"]={16898613699,{48,48},{306,820}},["user-round"]={16898613869,{48,48},{967,563}},["flower-2"]={16898613353,{48,48},{869,661}},["chevron-up-square"]={16898612819,{48,48},{771,857}},["chevrons-left"]={16898612819,{48,48},{967,453}},["chevrons-right-left"]={16898612819,{48,48},{453,967}},car={16898612819,{48,48},{918,147}},["keyboard-music"]={16898613509,{48,48},{820,453}},["star-half"]={16898613777,{48,48},{661,918}},mouse={16898613613,{48,48},{563,918}},lock={16898613509,{48,48},{918,857}},["pencil-line"]={16898613699,{48,48},{49,771}},mails={16898613613,{48,48},{49,771}},film={16898613353,{48,48},{710,771}},tablet={16898613777,{48,48},{918,906}},["circle-arrow-left"]={16898612819,{48,48},{820,906}},pi={16898613699,{48,48},{820,306}},trash={16898613869,{48,48},{918,514}},dock={16898613044,{48,48},{918,759}},["hdmi-port"]={16898613509,{48,48},{49,869}},["circle-arrow-out-up-left"]={16898612819,{48,48},{918,857}},["case-upper"]={16898612819,{48,48},{967,355}},["circle-arrow-out-up-right"]={16898612819,{48,48},{869,906}},tags={16898613777,{48,48},{918,955}},croissant={16898613044,{48,48},{967,355}},["circle-check"]={16898612819,{48,48},{869,955}},bomb={16898612819,{48,48},{257,869}},diameter={16898613044,{48,48},{967,147}},["circle-dashed"]={16898613044,{48,48},{0,771}},["bar-chart-big"]={16898612629,{48,48},{820,857}},["upload-cloud"]={16898613869,{48,48},{661,820}},["code-xml"]={16898613044,{48,48},{404,820}},divide={16898613044,{48,48},{967,453}},grape={16898613509,{48,48},{820,49}},["play-square"]={16898613699,{48,48},{0,918}},["party-popper"]={16898613613,{48,48},{918,955}},["circle-ellipsis"]={16898613044,{48,48},{820,0}},file={16898613353,{48,48},{820,661}},["user-circle-2"]={16898613869,{48,48},{869,147}},truck={16898613869,{48,48},{771,196}},["cloud-sun-rain"]={16898613044,{48,48},{49,918}},["calendar-range"]={16898612819,{48,48},{869,404}},contact={16898613044,{48,48},{49,967}},["zap-off"]={16898613869,{48,48},{967,857}},["square-check-big"]={16898613777,{48,48},{612,869}},["circle-user"]={16898613044,{48,48},{869,257}},["layout-panel-top"]={16898613509,{48,48},{404,918}},["roller-coaster"]={16898613699,{48,48},{196,869}},["laptop-minimal"]={16898613509,{48,48},{612,918}},["table-properties"]={16898613777,{48,48},{918,857}},["clipboard-check"]={16898613044,{48,48},{869,514}},layout={16898613509,{48,48},{967,612}},["indent-decrease"]={16898613509,{48,48},{869,612}},cookie={16898613044,{48,48},{869,404}},["message-square-more"]={16898613613,{48,48},{147,771}},clipboard={16898613044,{48,48},{49,869}},euro={16898613353,{48,48},{771,306}},sparkles={16898613777,{48,48},{918,49}},["heart-off"]={16898613509,{48,48},{820,612}},vibrate={16898613869,{48,48},{453,869}},["clock-3"]={16898613044,{48,48},{404,771}},["move-horizontal"]={16898613613,{48,48},{147,869}},["file-sliders"]={16898613353,{48,48},{98,869}},frown={16898613353,{48,48},{967,196}},["move-up-right"]={16898613613,{48,48},{918,355}},["cup-soda"]={16898613044,{48,48},{967,612}},["stretch-vertical"]={16898613777,{48,48},{918,710}},["refresh-cw"]={16898613699,{48,48},{404,869}},sword={16898613777,{48,48},{710,967}},["cloud-drizzle"]={16898613044,{48,48},{563,869}},["laptop-2"]={16898613509,{48,48},{661,869}},earth={16898613353,{48,48},{0,771}},slice={16898613777,{48,48},{869,306}},["land-plot"]={16898613509,{48,48},{820,710}},milk={16898613613,{48,48},{514,918}},["git-pull-request-draft"]={16898613509,{48,48},{771,49}},crown={16898613044,{48,48},{404,918}},["wallet-2"]={16898613869,{48,48},{967,147}},settings={16898613777,{48,48},{771,257}},["rotate-cw-square"]={16898613699,{48,48},{918,404}},atom={16898612629,{48,48},{404,918}},["package-x"]={16898613613,{48,48},{967,147}},["bed-double"]={16898612629,{48,48},{918,955}},["ice-cream-bowl"]={16898613509,{48,48},{967,257}},["circle-dot"]={16898613044,{48,48},{514,771}},["grip-horizontal"]={16898613509,{48,48},{49,820}},cloudy={16898613044,{48,48},{869,355}},["text-cursor-input"]={16898613869,{48,48},{771,563}},["folder-git-2"]={16898613353,{48,48},{967,355}},["message-square-code"]={16898613613,{48,48},{514,869}},clover={16898613044,{48,48},{820,404}},["arrow-down-narrow-wide"]={16898612629,{48,48},{967,514}},code={16898613044,{48,48},{355,869}},["user-x"]={16898613869,{48,48},{710,820}},coins={16898613044,{48,48},{869,612}},dumbbell={16898613044,{48,48},{967,906}},weight={16898613869,{48,48},{196,967}},["alert-triangle"]={16898612629,{48,48},{771,98}},expand={16898613353,{48,48},{306,771}},scale={16898613699,{48,48},{404,967}},component={16898613044,{48,48},{967,49}},["flashlight-off"]={16898613353,{48,48},{918,355}},["panel-top-open"]={16898613613,{48,48},{918,808}},computer={16898613044,{48,48},{918,98}},construction={16898613044,{48,48},{196,820}},notebook={16898613613,{48,48},{869,196}},["power-square"]={16898613699,{48,48},{869,98}},["copy-slash"]={16898613044,{48,48},{306,967}},["square-menu"]={16898613777,{48,48},{967,563}},["circle-play"]={16898613044,{48,48},{514,820}},wallet={16898613869,{48,48},{147,967}},laptop={16898613509,{48,48},{563,967}},["scan-line"]={16898613699,{48,48},{771,857}},["clock-4"]={16898613044,{48,48},{355,820}},["square-arrow-up"]={16898613777,{48,48},{771,710}},copyright={16898613044,{48,48},{820,710}},["chevron-down"]={16898612819,{48,48},{196,918}},["unlock-keyhole"]={16898613869,{48,48},{820,661}},["clock-1"]={16898613044,{48,48},{0,918}},["align-horizontal-distribute-start"]={16898612629,{48,48},{306,820}},["arrow-down-to-line"]={16898612629,{48,48},{661,820}},["mouse-pointer-2"]={16898613613,{48,48},{820,661}},["refresh-ccw"]={16898613699,{48,48},{820,453}},["venetian-mask"]={16898613869,{48,48},{918,404}},["calendar-check-2"]={16898612819,{48,48},{514,967}},["arrow-down-square"]={16898612629,{48,48},{771,710}},spline={16898613777,{48,48},{147,820}},banana={16898612629,{48,48},{967,453}},["git-pull-request-create-arrow"]={16898613509,{48,48},{514,771}},crosshair={16898613044,{48,48},{453,869}},["list-video"]={16898613509,{48,48},{967,710}},["arrow-right-left"]={16898612629,{48,48},{918,355}},["bar-chart-4"]={16898612629,{48,48},{869,808}},["dice-3"]={16898613044,{48,48},{918,453}},["dice-5"]={16898613044,{48,48},{404,967}},["dice-6"]={16898613044,{48,48},{967,661}},["square-plus"]={16898613777,{48,48},{918,147}},["timer-off"]={16898613869,{48,48},{563,820}},["arrow-big-right-dash"]={16898612629,{48,48},{49,918}},["radio-receiver"]={16898613699,{48,48},{404,820}},shield={16898613777,{48,48},{869,0}},["square-equal"]={16898613777,{48,48},{869,404}},backpack={16898612629,{48,48},{710,869}},download={16898613044,{48,48},{820,906}},["drafting-compass"]={16898613044,{48,48},{771,955}},youtube={16898613869,{48,48},{820,955}},["file-plus-2"]={16898613353,{48,48},{967,0}},["message-circle-more"]={16898613613,{48,48},{355,771}},["arrow-down-right"]={16898612629,{48,48},{820,661}},["loader-circle"]={16898613509,{48,48},{771,906}},receipt={16898613699,{48,48},{869,147}},["egg-off"]={16898613353,{48,48},{771,514}},bitcoin={16898612819,{48,48},{820,49}},["eye-off"]={16898613353,{48,48},{820,514}},factory={16898613353,{48,48},{514,820}},["fast-forward"]={16898613353,{48,48},{820,49}},["image-off"]={16898613509,{48,48},{453,771}},["file-audio-2"]={16898613353,{48,48},{820,306}},braces={16898612819,{48,48},{147,820}},cone={16898613044,{48,48},{820,196}},["wand-sparkles"]={16898613869,{48,48},{453,918}},["square-chevron-right"]={16898613777,{48,48},{918,98}},navigation={16898613613,{48,48},{771,759}},["file-check"]={16898613353,{48,48},{563,820}},["file-cog"]={16898613353,{48,48},{820,98}},["file-diff"]={16898613353,{48,48},{771,147}},["file-digit"]={16898613353,{48,48},{147,771}},["power-off"]={16898613699,{48,48},{918,49}},["align-vertical-distribute-center"]={16898612629,{48,48},{771,147}},["tally-1"]={16898613777,{48,48},{967,955}},ampersand={16898612629,{48,48},{404,771}},["line-chart"]={16898613509,{48,48},{196,918}},["shopping-cart"]={16898613777,{48,48},{869,257}},["align-vertical-justify-end"]={16898612629,{48,48},{0,918}},eraser={16898613353,{48,48},{820,257}},["alarm-smoke"]={16898612629,{48,48},{563,771}},["file-line-chart"]={16898613353,{48,48},{306,869}},["file-input"]={16898613353,{48,48},{869,306}},["clock-8"]={16898613044,{48,48},{869,563}},["server-cog"]={16898613699,{48,48},{967,906}},["cloud-cog"]={16898613044,{48,48},{661,771}},blend={16898612819,{48,48},{771,98}},["search-x"]={16898613699,{48,48},{967,808}},["radio-tower"]={16898613699,{48,48},{355,869}},["list-tree"]={16898613509,{48,48},{453,967}},droplet={16898613044,{48,48},{820,955}},heater={16898613509,{48,48},{612,820}},eye={16898613353,{48,48},{771,563}},battery={16898612629,{48,48},{967,857}},lamp={16898613509,{48,48},{869,661}},["link-2-off"]={16898613509,{48,48},{147,967}},["panel-top"]={16898613613,{48,48},{869,857}},["file-volume"]={16898613353,{48,48},{257,967}},["file-x-2"]={16898613353,{48,48},{918,563}},["circle-equal"]={16898613044,{48,48},{771,49}},["flag-triangle-left"]={16898613353,{48,48},{196,820}},flower={16898613353,{48,48},{820,710}},["fold-horizontal"]={16898613353,{48,48},{710,820}},["folder-closed"]={16898613353,{48,48},{918,147}},["folder-dot"]={16898613353,{48,48},{196,869}},["arrow-up-right"]={16898612629,{48,48},{918,147}},router={16898613699,{48,48},{355,967}},["leafy-green"]={16898613509,{48,48},{869,710}},["message-square-dot"]={16898613613,{48,48},{820,98}},focus={16898613353,{48,48},{771,759}},copyleft={16898613044,{48,48},{869,661}},["folder-x"]={16898613353,{48,48},{453,918}},["form-input"]={16898613353,{48,48},{820,808}},["minimize-2"]={16898613613,{48,48},{967,0}},regex={16898613699,{48,48},{306,967}},["gallery-horizontal"]={16898613353,{48,48},{918,759}},university={16898613869,{48,48},{967,514}},["gallery-vertical-end"]={16898613353,{48,48},{820,857}},["file-image"]={16898613353,{48,48},{918,257}},["at-sign"]={16898612629,{48,48},{453,869}},palette={16898613613,{48,48},{453,918}},["user-plus-2"]={16898613869,{48,48},{967,306}},["gallery-thumbnails"]={16898613353,{48,48},{869,808}},["arrow-down-right-from-circle"]={16898612629,{48,48},{918,563}},cpu={16898613044,{48,48},{196,869}},["split-square-horizontal"]={16898613777,{48,48},{98,869}},["thumbs-down"]={16898613869,{48,48},{820,306}},merge={16898613613,{48,48},{0,869}},ghost={16898613353,{48,48},{869,906}},["git-compare"]={16898613353,{48,48},{967,955}},["git-fork"]={16898613509,{48,48},{771,0}},hospital={16898613509,{48,48},{147,820}},["git-merge"]={16898613509,{48,48},{771,257}},["folder-edit"]={16898613353,{48,48},{98,967}},["thumbs-up"]={16898613869,{48,48},{771,355}},globe={16898613509,{48,48},{771,563}},palmtree={16898613613,{48,48},{404,967}},["bug-off"]={16898612819,{48,48},{355,869}},kanban={16898613509,{48,48},{49,967}},["thermometer-snowflake"]={16898613869,{48,48},{49,820}},apple={16898612629,{48,48},{563,869}},["wine-off"]={16898613869,{48,48},{771,906}},["graduation-cap"]={16898613509,{48,48},{869,0}},["hand-helping"]={16898613509,{48,48},{820,563}},hand={16898613509,{48,48},{563,820}},["square-bottom-dashed-scissors"]={16898613777,{48,48},{661,820}},stamp={16898613777,{48,48},{710,869}},["candy-off"]={16898612819,{48,48},{820,710}},["plug-zap-2"]={16898613699,{48,48},{820,355}},["heading-2"]={16898613509,{48,48},{918,257}},["square-activity"]={16898613777,{48,48},{869,355}},["circle-gauge"]={16898613044,{48,48},{0,820}},["cigarette-off"]={16898612819,{48,48},{710,967}},["arrow-up-0-1"]={16898612629,{48,48},{404,869}},["message-circle"]={16898613613,{48,48},{563,820}},["undo-2"]={16898613869,{48,48},{771,453}},headset={16898613509,{48,48},{257,918}},["heart-crack"]={16898613509,{48,48},{918,514}},["git-branch"]={16898613353,{48,48},{918,906}},shovel={16898613777,{48,48},{820,306}},share={16898613777,{48,48},{514,771}},["wallet-cards"]={16898613869,{48,48},{918,196}},["square-arrow-out-down-right"]={16898613777,{48,48},{306,918}},grip={16898613509,{48,48},{869,257}},["monitor-speaker"]={16898613613,{48,48},{869,355}},save={16898613699,{48,48},{918,453}},["cloud-snow"]={16898613044,{48,48},{98,869}},["file-question"]={16898613353,{48,48},{869,98}},["arrow-big-up-dash"]={16898612629,{48,48},{967,257}},coffee={16898613044,{48,48},{967,514}},["image-down"]={16898613509,{48,48},{820,404}},["beer-off"]={16898612819,{48,48},{771,257}},["file-bar-chart"]={16898613353,{48,48},{820,563}},["bar-chart-2"]={16898612629,{48,48},{967,710}},["lock-keyhole-open"]={16898613509,{48,48},{820,906}},["chevrons-down-up"]={16898612819,{48,48},{661,967}},["clipboard-plus"]={16898613044,{48,48},{820,98}},["monitor-up"]={16898613613,{48,48},{771,453}},["list-end"]={16898613509,{48,48},{918,710}},["square-radical"]={16898613777,{48,48},{196,869}},play={16898613699,{48,48},{918,257}},["chevrons-right"]={16898612819,{48,48},{967,710}},["file-badge-2"]={16898613353,{48,48},{306,820}},["message-square-reply"]={16898613613,{48,48},{918,257}},["corner-down-right"]={16898613044,{48,48},{710,820}},phone={16898613699,{48,48},{0,869}},["arrow-left-to-line"]={16898612629,{48,48},{147,869}},["lamp-wall-down"]={16898613509,{48,48},{967,563}},["link-2"]={16898613509,{48,48},{967,404}},["repeat"]={16898613699,{48,48},{820,710}},["ellipsis-vertical"]={16898613353,{48,48},{820,0}},snail={16898613777,{48,48},{820,612}},["paint-bucket"]={16898613613,{48,48},{196,918}},["square-parking"]={16898613777,{48,48},{771,759}},["align-horizontal-justify-end"]={16898612629,{48,48},{869,514}},lasso={16898613509,{48,48},{918,147}},["align-vertical-distribute-end"]={16898612629,{48,48},{147,771}},soup={16898613777,{48,48},{612,820}},airplay={16898612629,{48,48},{771,49}},["layout-dashboard"]={16898613509,{48,48},{967,355}},["heading-1"]={16898613509,{48,48},{0,918}},["circle-x"]={16898613044,{48,48},{820,306}},["monitor-x"]={16898613613,{48,48},{453,771}},["octagon-pause"]={16898613613,{48,48},{869,453}},["library-square"]={16898613509,{48,48},{771,808}},["square-pen"]={16898613777,{48,48},{710,820}},["heart-pulse"]={16898613509,{48,48},{771,661}},["database-backup"]={16898613044,{48,48},{820,759}},["gantt-chart"]={16898613353,{48,48},{869,857}},octagon={16898613613,{48,48},{404,918}},ticket={16898613869,{48,48},{612,771}},["message-square"]={16898613613,{48,48},{355,820}},["list-filter"]={16898613509,{48,48},{869,759}},["train-front"]={16898613869,{48,48},{404,771}},["spray-can"]={16898613777,{48,48},{967,257}},["list-music"]={16898613509,{48,48},{771,857}},["utility-pole"]={16898613869,{48,48},{196,869}},["list-plus"]={16898613509,{48,48},{661,967}},["screen-share"]={16898613699,{48,48},{710,967}},["file-clock"]={16898613353,{48,48},{514,869}},["list-collapse"]={16898613509,{48,48},{967,661}},gauge={16898613353,{48,48},{771,955}},store={16898613777,{48,48},{404,967}},["circle-arrow-down"]={16898612819,{48,48},{869,857}},["notebook-pen"]={16898613613,{48,48},{563,967}},["egg-fried"]={16898613353,{48,48},{257,771}},["calendar-off"]={16898612819,{48,48},{49,967}},["locate-off"]={16898613509,{48,48},{918,808}},["corner-right-up"]={16898613044,{48,48},{967,98}},locate={16898613509,{48,48},{869,857}},["ticket-x"]={16898613869,{48,48},{771,612}},["user-round-plus"]={16898613869,{48,48},{404,869}},["panel-left-close"]={16898613613,{48,48},{710,918}},["lock-keyhole"]={16898613509,{48,48},{771,955}},["lock-open"]={16898613509,{48,48},{967,808}},["user-round-minus"]={16898613869,{48,48},{453,820}},["m-square"]={16898613509,{48,48},{869,955}},magnet={16898613509,{48,48},{967,906}},["message-square-text"]={16898613613,{48,48},{820,355}},["mail-plus"]={16898613613,{48,48},{0,771}},["mail-search"]={16898613613,{48,48},{257,771}},move={16898613613,{48,48},{453,820}},["play-circle"]={16898613699,{48,48},{49,869}},["git-commit-vertical"]={16898613353,{48,48},{967,906}},slash={16898613777,{48,48},{918,257}},["map-pin-off"]={16898613613,{48,48},{0,820}},aperture={16898612629,{48,48},{771,661}},["image-plus"]={16898613509,{48,48},{404,820}},["message-circle-heart"]={16898613613,{48,48},{771,355}},syringe={16898613777,{48,48},{918,808}},info={16898613509,{48,48},{612,869}},["rows-3"]={16898613699,{48,48},{918,661}},check={16898612819,{48,48},{710,869}},["text-search"]={16898613869,{48,48},{869,0}},["square-slash"]={16898613777,{48,48},{967,355}},sandwich={16898613699,{48,48},{918,196}},["settings-2"]={16898613777,{48,48},{0,771}},["file-stack"]={16898613353,{48,48},{0,967}},["external-link"]={16898613353,{48,48},{257,820}},["ice-cream-2"]={16898613509,{48,48},{0,967}},["file-archive"]={16898613353,{48,48},{869,257}},["signal-high"]={16898613777,{48,48},{771,612}},inbox={16898613509,{48,48},{918,563}},["flip-horizontal-2"]={16898613353,{48,48},{355,918}},["traffic-cone"]={16898613869,{48,48},{820,355}},["file-signature"]={16898613353,{48,48},{147,820}},["align-horizontal-space-between"]={16898612629,{48,48},{612,771}},["message-circle-dashed"]={16898613613,{48,48},{820,306}},maximize={16898613613,{48,48},{771,563}},["database-zap"]={16898613044,{48,48},{771,808}},droplets={16898613044,{48,48},{967,857}},["fish-symbol"]={16898613353,{48,48},{918,98}},["message-circle-off"]={16898613613,{48,48},{306,820}},["wheat-off"]={16898613869,{48,48},{967,453}},["layout-list"]={16898613509,{48,48},{869,453}},["file-search"]={16898613353,{48,48},{196,771}},["download-cloud"]={16898613044,{48,48},{869,857}},["alarm-clock-plus"]={16898612629,{48,48},{306,771}},["circle-dollar-sign"]={16898613044,{48,48},{257,771}},usb={16898613869,{48,48},{563,918}},["arrow-up-square"]={16898612629,{48,48},{869,196}},["receipt-pound-sterling"]={16898613699,{48,48},{563,918}},scan={16898613699,{48,48},{967,196}},["heading-5"]={16898613509,{48,48},{771,404}},undo={16898613869,{48,48},{404,820}},["file-search-2"]={16898613353,{48,48},{771,196}},minimize={16898613613,{48,48},{918,49}},["redo-2"]={16898613699,{48,48},{49,967}},thermometer={16898613869,{48,48},{869,257}},["filter-x"]={16898613353,{48,48},{661,820}},["sliders-vertical"]={16898613777,{48,48},{771,404}},["boom-box"]={16898612819,{48,48},{967,0}},["table-2"]={16898613777,{48,48},{869,857}},["touchpad-off"]={16898613869,{48,48},{98,820}},["diamond-percent"]={16898613044,{48,48},{918,196}},brain={16898612819,{48,48},{967,257}},microwave={16898613613,{48,48},{661,771}},["arrow-down-left-square"]={16898612629,{48,48},{306,918}},["user-round-cog"]={16898613869,{48,48},{820,453}},["octagon-x"]={16898613613,{48,48},{453,869}},languages={16898613509,{48,48},{710,820}},["file-json-2"]={16898613353,{48,48},{820,355}},["alarm-clock-check"]={16898612629,{48,48},{0,820}},guitar={16898613509,{48,48},{771,355}},anchor={16898612629,{48,48},{306,869}},["text-cursor"]={16898613869,{48,48},{563,771}},["search-code"]={16898613699,{48,48},{820,906}},["square-parking-off"]={16898613777,{48,48},{820,710}},["notebook-text"]={16898613613,{48,48},{918,147}},["arrow-right-to-line"]={16898612629,{48,48},{820,453}},["ticket-minus"]={16898613869,{48,48},{306,820}},["tally-4"]={16898613869,{48,48},{771,257}},heading={16898613509,{48,48},{355,820}},wallpaper={16898613869,{48,48},{967,404}},["door-open"]={16898613044,{48,48},{967,759}},["arrow-down-circle"]={16898612629,{48,48},{453,771}},["monitor-play"]={16898613613,{48,48},{967,257}},["key-square"]={16898613509,{48,48},{918,355}},["monitor-off"]={16898613613,{48,48},{49,918}},["pocket-knife"]={16898613699,{48,48},{918,514}},["book-copy"]={16898612819,{48,48},{563,820}},["panel-left-inactive"]={16898613613,{48,48},{967,196}},["car-front"]={16898612819,{48,48},{563,967}},["file-video"]={16898613353,{48,48},{355,869}},["reply-all"]={16898613699,{48,48},{661,869}},["cloud-moon-rain"]={16898613044,{48,48},{869,98}},["zoom-out"]={16898613869,{48,48},{967,906}},["search-slash"]={16898613699,{48,48},{771,955}},["notepad-text-dashed"]={16898613613,{48,48},{196,869}},["circle-alert"]={16898612819,{48,48},{918,808}},briefcase={16898612819,{48,48},{771,453}},["list-start"]={16898613509,{48,48},{196,967}},["more-vertical"]={16898613613,{48,48},{967,514}},["a-large-small"]={16898612629,{48,48},{771,257}},tractor={16898613869,{48,48},{869,306}},waves={16898613869,{48,48},{820,808}},["folder-cog"]={16898613353,{48,48},{869,196}},["code-2"]={16898613044,{48,48},{453,771}},["clock-5"]={16898613044,{48,48},{306,869}},vote={16898613869,{48,48},{612,967}},["shield-question"]={16898613777,{48,48},{563,771}},["arrow-right-from-line"]={16898612629,{48,48},{967,306}},["flame-kindling"]={16898613353,{48,48},{49,967}},["square-power"]={16898613777,{48,48},{869,196}},["circle-help"]={16898613044,{48,48},{820,257}},["bring-to-front"]={16898612819,{48,48},{453,771}},["move-right"]={16898613613,{48,48},{49,967}},figma={16898613353,{48,48},{0,869}},["bell-plus"]={16898612819,{48,48},{49,771}},sailboat={16898613699,{48,48},{612,967}},["hard-drive-upload"]={16898613509,{48,48},{869,49}},["pie-chart"]={16898613699,{48,48},{869,514}},meh={16898613613,{48,48},{820,49}},["mail-warning"]={16898613613,{48,48},{771,514}},["music-3"]={16898613613,{48,48},{355,918}},["pause-circle"]={16898613613,{48,48},{967,955}},["panels-right-bottom"]={16898613613,{48,48},{771,955}},["file-edit"]={16898613353,{48,48},{49,869}},redo={16898613699,{48,48},{918,355}},["file-lock"]={16898613353,{48,48},{918,514}},["square-user"]={16898613777,{48,48},{967,612}},["circle-fading-plus"]={16898613044,{48,48},{49,771}},workflow={16898613869,{48,48},{967,759}},["undo-dot"]={16898613869,{48,48},{453,771}},target={16898613869,{48,48},{514,771}},tablets={16898613777,{48,48},{869,955}},radar={16898613699,{48,48},{820,404}},drama={16898613044,{48,48},{967,808}},["signal-medium"]={16898613777,{48,48},{563,820}},baseline={16898612629,{48,48},{869,857}},martini={16898613613,{48,48},{257,820}},contrast={16898613044,{48,48},{918,355}},pickaxe={16898613699,{48,48},{355,771}},["square-divide"]={16898613777,{48,48},{967,306}},["chevron-left-circle"]={16898612819,{48,48},{918,453}},["book-check"]={16898612819,{48,48},{612,771}},["scan-barcode"]={16898613699,{48,48},{918,710}},["book-lock"]={16898612819,{48,48},{98,820}},["panel-right-inactive"]={16898613613,{48,48},{918,759}},refrigerator={16898613699,{48,48},{355,918}},["divide-circle"]={16898613044,{48,48},{967,196}},["package-plus"]={16898613613,{48,48},{661,918}},["mic-2"]={16898613613,{48,48},{257,918}},["hop-off"]={16898613509,{48,48},{771,196}},warehouse={16898613869,{48,48},{967,661}},["plus-square"]={16898613699,{48,48},{306,869}},["square-arrow-out-up-left"]={16898613777,{48,48},{257,967}},["save-all"]={16898613699,{48,48},{967,404}},candy={16898612819,{48,48},{771,759}},["iteration-ccw"]={16898613509,{48,48},{918,98}},["corner-left-down"]={16898613044,{48,48},{661,869}},paintbrush={16898613613,{48,48},{918,453}},["cloud-lightning"]={16898613044,{48,48},{918,49}},["circle-slash-2"]={16898613044,{48,48},{771,98}},["layers-3"]={16898613509,{48,48},{147,918}},["credit-card"]={16898613044,{48,48},{98,967}},["ear-off"]={16898613044,{48,48},{918,955}},["git-commit-horizontal"]={16898613353,{48,48},{869,955}},["panel-bottom"]={16898613613,{48,48},{771,857}},["square-code"]={16898613777,{48,48},{820,196}},["panel-bottom-open"]={16898613613,{48,48},{820,808}},["kanban-square-dashed"]={16898613509,{48,48},{147,869}},["circle-pause"]={16898613044,{48,48},{771,563}},["panel-top-close"]={16898613613,{48,48},{771,906}},ambulance={16898612629,{48,48},{771,404}},["trending-up"]={16898613869,{48,48},{514,918}},["bookmark-x"]={16898612819,{48,48},{563,869}},["clock-9"]={16898613044,{48,48},{820,612}},pen={16898613699,{48,48},{771,49}},["smartphone-nfc"]={16898613777,{48,48},{306,869}},["candy-cane"]={16898612819,{48,48},{869,661}},unlink={16898613869,{48,48},{869,612}},["parking-meter"]={16898613613,{48,48},{918,906}},["gamepad-2"]={16898613353,{48,48},{710,967}},["user-round-search"]={16898613869,{48,48},{355,918}},["parking-square"]={16898613613,{48,48},{967,906}},["paw-print"]={16898613699,{48,48},{771,257}},["arrow-down-right-square"]={16898612629,{48,48},{869,612}},["square-split-vertical"]={16898613777,{48,48},{869,453}},["circle-off"]={16898613044,{48,48},{306,771}},dessert={16898613044,{48,48},{612,967}},eclipse={16898613353,{48,48},{771,257}},squirrel={16898613777,{48,48},{771,808}},["percent-circle"]={16898613699,{48,48},{306,771}},cylinder={16898613044,{48,48},{869,710}},["badge-japanese-yen"]={16898612629,{48,48},{453,918}},["circle-divide"]={16898613044,{48,48},{771,257}},["receipt-text"]={16898613699,{48,48},{918,98}},["square-pi"]={16898613777,{48,48},{612,918}},["align-center-horizontal"]={16898612629,{48,48},{98,771}},["phone-off"]={16898613699,{48,48},{98,771}},["pi-square"]={16898613699,{48,48},{869,257}},["file-output"]={16898613353,{48,48},{661,771}},["disc-album"]={16898613044,{48,48},{710,918}},["percent-square"]={16898613699,{48,48},{820,514}},clapperboard={16898613044,{48,48},{257,869}},captions={16898612819,{48,48},{612,918}},["wallet-minimal"]={16898613869,{48,48},{196,918}},layers={16898613509,{48,48},{98,967}},["umbrella-off"]={16898613869,{48,48},{918,306}},["badge-alert"]={16898612629,{48,48},{661,918}},["arrow-down-left-from-circle"]={16898612629,{48,48},{355,869}},["folder-pen"]={16898613353,{48,48},{710,869}},cross={16898613044,{48,48},{869,453}},["alarm-check"]={16898612629,{48,48},{49,771}},["chevron-right"]={16898612819,{48,48},{869,759}},pill={16898613699,{48,48},{563,820}},["square-arrow-down-left"]={16898613777,{48,48},{820,404}},["share-2"]={16898613777,{48,48},{771,514}},["arrow-up-from-dot"]={16898612629,{48,48},{869,661}},["pin-off"]={16898613699,{48,48},{514,869}},["align-vertical-justify-start"]={16898612629,{48,48},{918,257}},combine={16898613044,{48,48},{612,869}},["tv-2"]={16898613869,{48,48},{147,820}},mountain={16898613613,{48,48},{869,612}},cast={16898612819,{48,48},{869,453}},["indent-increase"]={16898613509,{48,48},{820,661}},currency={16898613044,{48,48},{918,661}},["shield-ban"]={16898613777,{48,48},{0,820}},["message-circle-reply"]={16898613613,{48,48},{820,563}},["corner-left-up"]={16898613044,{48,48},{612,918}},["triangle-right"]={16898613869,{48,48},{918,49}},["folder-clock"]={16898613353,{48,48},{967,98}},link={16898613509,{48,48},{918,453}},["pound-sterling"]={16898613699,{48,48},{514,918}},type={16898613869,{48,48},{967,257}},webhook={16898613869,{48,48},{967,196}},barcode={16898612629,{48,48},{918,808}},["shopping-bag"]={16898613777,{48,48},{49,820}},bed={16898612819,{48,48},{771,0}},["panel-right-open"]={16898613613,{48,48},{869,808}},["pointer-off"]={16898613699,{48,48},{771,661}},turtle={16898613869,{48,48},{196,771}},camera={16898612819,{48,48},{967,563}},scissors={16898613699,{48,48},{820,857}},["user-minus-2"]={16898613869,{48,48},{98,918}},["git-pull-request"]={16898613509,{48,48},{49,771}},["bluetooth-searching"]={16898612819,{48,48},{820,306}},["arrow-up-to-line"]={16898612629,{48,48},{196,869}},drill={16898613044,{48,48},{869,906}},["file-check-2"]={16898613353,{48,48},{612,771}},["badge-percent"]={16898612629,{48,48},{967,661}},shuffle={16898613777,{48,48},{257,869}},radiation={16898613699,{48,48},{771,453}},radical={16898613699,{48,48},{453,771}},microscope={16898613613,{48,48},{771,661}},["message-circle-x"]={16898613613,{48,48},{612,771}},box={16898612819,{48,48},{771,196}},["align-left"]={16898612629,{48,48},{514,869}},["switch-camera"]={16898613777,{48,48},{771,906}},["file-heart"]={16898613353,{48,48},{0,918}},cat={16898612819,{48,48},{404,918}},space={16898613777,{48,48},{563,869}},["rectangle-vertical"]={16898613699,{48,48},{147,869}},["clipboard-signature"]={16898613044,{48,48},{771,147}},["arrow-up-circle"]={16898612629,{48,48},{967,563}},["corner-up-left"]={16898613044,{48,48},{918,147}},["clock-6"]={16898613044,{48,48},{257,918}},["candlestick-chart"]={16898612819,{48,48},{918,612}},["key-round"]={16898613509,{48,48},{967,306}},headphones={16898613509,{48,48},{306,869}},tv={16898613869,{48,48},{98,869}},["book-minus"]={16898612819,{48,48},{0,918}},["bar-chart-horizontal-big"]={16898612629,{48,48},{771,906}},rss={16898613699,{48,48},{771,808}},["user-round-x"]={16898613869,{48,48},{306,967}},highlighter={16898613509,{48,48},{918,49}},["rocking-chair"]={16898613699,{48,48},{869,196}},["square-arrow-out-down-left"]={16898613777,{48,48},{355,869}},music={16898613613,{48,48},{967,563}},handshake={16898613509,{48,48},{514,869}},["check-circle"]={16898612819,{48,48},{869,710}},tornado={16898613869,{48,48},{771,147}},["copy-plus"]={16898613044,{48,48},{355,918}},["folder-git"]={16898613353,{48,48},{918,404}},["triangle-alert"]={16898613869,{48,48},{967,0}},shrink={16898613777,{48,48},{355,771}},sofa={16898613777,{48,48},{661,771}},["school-2"]={16898613699,{48,48},{967,453}},["search-check"]={16898613699,{48,48},{869,857}},crop={16898613044,{48,48},{918,404}},["columns-2"]={16898613044,{48,48},{820,661}},["mouse-pointer-square"]={16898613613,{48,48},{661,820}},["flask-conical-off"]={16898613353,{48,48},{820,453}},milestone={16898613613,{48,48},{612,820}},["wand-2"]={16898613869,{48,48},{918,453}},["square-dot"]={16898613777,{48,48},{918,355}},["badge-minus"]={16898612629,{48,48},{404,967}},["cloud-fog"]={16898613044,{48,48},{514,918}},["milk-off"]={16898613613,{48,48},{563,869}},bone={16898612819,{48,48},{869,514}},["percent-diamond"]={16898613699,{48,48},{257,820}},["package-check"]={16898613613,{48,48},{820,759}},["chevron-first"]={16898612819,{48,48},{147,967}},pencil={16898613699,{48,48},{820,257}},["shield-minus"]={16898613777,{48,48},{257,820}},["list-x"]={16898613509,{48,48},{918,759}},["stretch-horizontal"]={16898613777,{48,48},{967,661}},["panel-left-open"]={16898613613,{48,48},{196,967}},["corner-up-right"]={16898613044,{48,48},{869,196}},["repeat-2"]={16898613699,{48,48},{869,661}},pin={16898613699,{48,48},{918,0}},["mail-question"]={16898613613,{48,48},{771,257}},gift={16898613353,{48,48},{820,955}},["badge-indian-rupee"]={16898612629,{48,48},{967,404}},smartphone={16898613777,{48,48},{257,918}},["redo-dot"]={16898613699,{48,48},{967,306}},["users-round"]={16898613869,{48,48},{563,967}},["align-start-horizontal"]={16898612629,{48,48},{869,49}},["message-square-warning"]={16898613613,{48,48},{771,404}},["file-plus"]={16898613353,{48,48},{918,49}},["git-pull-request-arrow"]={16898613509,{48,48},{257,771}},webcam={16898613869,{48,48},{710,918}},["arrow-down-to-dot"]={16898612629,{48,48},{710,771}},["bell-dot"]={16898612819,{48,48},{771,514}},["folder-down"]={16898613353,{48,48},{147,918}},church={16898612819,{48,48},{771,906}},["square-play"]={16898613777,{48,48},{967,98}},["badge-x"]={16898612629,{48,48},{710,918}},server={16898613777,{48,48},{771,0}},["phone-forwarded"]={16898613699,{48,48},{869,0}},diamond={16898613044,{48,48},{196,918}},blinds={16898612819,{48,48},{98,771}},["user-square"]={16898613869,{48,48},{820,710}},package={16898613613,{48,48},{918,196}},["alarm-clock-off"]={16898612629,{48,48},{771,306}},["table-cells-merge"]={16898613777,{48,48},{820,906}},["helping-hand"]={16898613509,{48,48},{514,918}},recycle={16898613699,{48,48},{98,918}},["mountain-snow"]={16898613613,{48,48},{918,563}},luggage={16898613509,{48,48},{918,906}},["divide-square"]={16898613044,{48,48},{196,967}},["bot-message-square"]={16898612819,{48,48},{918,49}},["phone-outgoing"]={16898613699,{48,48},{49,820}},["smartphone-charging"]={16898613777,{48,48},{355,820}},["panel-left"]={16898613613,{48,48},{967,453}},["train-track"]={16898613869,{48,48},{355,820}},["bookmark-minus"]={16898612819,{48,48},{661,771}},["tablet-smartphone"]={16898613777,{48,48},{967,857}},["fire-extinguisher"]={16898613353,{48,48},{514,967}},sigma={16898613777,{48,48},{820,563}},["shield-half"]={16898613777,{48,48},{306,771}},terminal={16898613869,{48,48},{820,257}},shapes={16898613777,{48,48},{257,771}},["bell-ring"]={16898612819,{48,48},{0,820}},["tower-control"]={16898613869,{48,48},{0,918}},["arrow-down-1-0"]={16898612629,{48,48},{820,404}},users={16898613869,{48,48},{967,98}},scroll={16898613699,{48,48},{918,808}},["arrow-left-right"]={16898612629,{48,48},{820,196}},["lightbulb-off"]={16898613509,{48,48},{967,147}},["panels-top-left"]={16898613613,{48,48},{967,808}},beaker={16898612629,{48,48},{918,906}},["message-square-share"]={16898613613,{48,48},{869,306}},annoyed={16898612629,{48,48},{918,514}},["test-tube"]={16898613869,{48,48},{257,820}},["user-circle"]={16898613869,{48,48},{820,196}},["cooking-pot"]={16898613044,{48,48},{820,453}},["between-horizontal-start"]={16898612819,{48,48},{306,771}},fullscreen={16898613353,{48,48},{967,453}},["circuit-board"]={16898613044,{48,48},{355,771}},["grid-3x3"]={16898613509,{48,48},{98,771}},["mail-open"]={16898613613,{48,48},{771,0}},["square-function"]={16898613777,{48,48},{820,453}},["arrow-up-left-from-circle"]={16898612629,{48,48},{771,759}},variable={16898613869,{48,48},{147,918}},["arrow-up-right-square"]={16898612629,{48,48},{967,98}},["pen-line"]={16898613699,{48,48},{771,514}}},["256px"]={["align-vertical-distribute-center"]={16898613509,{256,256},{514,0}},["chevron-down"]={16898617411,{256,256},{514,257}},["list-restart"]={16898674572,{256,256},{257,257}},["table-cells-split"]={16898787819,{256,256},{514,0}},gavel={16898672166,{256,256},{514,257}},["dna-off"]={16898669271,{256,256},{514,514}},["refresh-ccw-dot"]={16898733036,{256,256},{257,514}},bean={16898615374,{256,256},{257,0}},["arrow-up-right-from-circle"]={16898614410,{256,256},{514,257}},["table-columns-split"]={16898787819,{256,256},{257,257}},bolt={16898615799,{256,256},{0,514}},heater={16898673271,{256,256},{257,0}},feather={16898669897,{256,256},{0,514}},["align-horizontal-distribute-center"]={16898613044,{256,256},{514,514}},["align-center"]={16898613044,{256,256},{0,514}},["grip-vertical"]={16898672700,{256,256},{514,0}},["person-standing"]={16898731539,{256,256},{257,257}},["badge-swiss-franc"]={16898615022,{256,256},{514,0}},["between-horizontal-end"]={16898615428,{256,256},{514,257}},["rotate-cw"]={16898733415,{256,256},{514,0}},framer={16898671684,{256,256},{514,514}},["bus-front"]={16898616879,{256,256},{0,514}},["shield-ellipsis"]={16898734564,{256,256},{514,0}},["file-lock-2"]={16898670241,{256,256},{0,0}},["between-vertical-end"]={16898615428,{256,256},{514,514}},["globe-lock"]={16898672599,{256,256},{514,0}},tags={16898788033,{256,256},{514,0}},["concierge-bell"]={16898619347,{256,256},{257,0}},["user-square"]={16898790047,{256,256},{514,257}},["arrow-left-square"]={16898614166,{256,256},{257,257}},["file-down"]={16898670072,{256,256},{514,514}},["picture-in-picture"]={16898731683,{256,256},{514,514}},["messages-square"]={16898728402,{256,256},{257,514}},["touchpad-off"]={16898788908,{256,256},{257,0}},["user-round-cog"]={16898789825,{256,256},{257,514}},["chevron-up-circle"]={16898617509,{256,256},{514,257}},["server-crash"]={16898734242,{256,256},{514,514}},["heading-3"]={16898672954,{256,256},{257,514}},squircle={16898736597,{256,256},{0,514}},["wifi-off"]={16898790996,{256,256},{257,514}},["sun-medium"]={16898736967,{256,256},{514,257}},["message-square"]={16898728402,{256,256},{514,257}},["cloud-download"]={16898618763,{256,256},{0,257}},["sigma-square"]={16898734792,{256,256},{257,257}},["folder-plus"]={16898671463,{256,256},{257,0}},["hard-drive-download"]={16898672829,{256,256},{257,514}},["scatter-chart"]={16898733817,{256,256},{257,257}},pointer={16898732061,{256,256},{514,514}},["circle-alert"]={16898617705,{256,256},{514,0}},["chevrons-up-down"]={16898617626,{256,256},{514,257}},["iteration-cw"]={16898673616,{256,256},{0,0}},["rail-symbol"]={16898732665,{256,256},{0,514}},["message-circle-more"]={16898675752,{256,256},{0,257}},parentheses={16898731166,{256,256},{257,514}},["book-up-2"]={16898616524,{256,256},{0,0}},flame={16898670919,{256,256},{0,257}},["chevrons-up"]={16898617626,{256,256},{257,514}},["chevron-right-square"]={16898617509,{256,256},{257,257}},["square-mouse-pointer"]={16898736237,{256,256},{257,0}},superscript={16898787671,{256,256},{514,0}},tag={16898788033,{256,256},{0,257}},["file-warning"]={16898670620,{256,256},{0,257}},hexagon={16898673271,{256,256},{257,257}},["navigation-2-off"]={16898730065,{256,256},{257,0}},["eye-off"]={16898669772,{256,256},{514,514}},["arrows-up-from-line"]={16898614574,{256,256},{0,514}},["square-gantt-chart"]={16898736072,{256,256},{257,257}},["square-chevron-left"]={16898735845,{256,256},{257,0}},scaling={16898733674,{256,256},{0,514}},["inspection-panel"]={16898673523,{256,256},{0,514}},["arrow-left-from-line"]={16898614166,{256,256},{0,257}},["signal-medium"]={16898734792,{256,256},{514,514}},["ticket-percent"]={16898788660,{256,256},{257,514}},["arrow-right-square"]={16898614275,{256,256},{257,0}},["calendar-clock"]={16898616953,{256,256},{0,514}},x={16898791349,{256,256},{257,0}},voicemail={16898790439,{256,256},{514,514}},presentation={16898732262,{256,256},{257,514}},["tree-palm"]={16898789012,{256,256},{0,514}},badge={16898615022,{256,256},{0,514}},["captions-off"]={16898617146,{256,256},{514,514}},["align-vertical-justify-center"]={16898613509,{256,256},{514,257}},theater={16898788479,{256,256},{514,514}},tent={16898788248,{256,256},{257,257}},["repeat-1"]={16898733146,{256,256},{0,514}},stethoscope={16898736776,{256,256},{257,257}},["screen-share-off"]={16898734065,{256,256},{0,257}},["arrow-big-up"]={16898613777,{256,256},{514,514}},["volume-x"]={16898790615,{256,256},{0,257}},["mouse-pointer-click"]={16898729337,{256,256},{0,514}},["square-m"]={16898736072,{256,256},{257,514}},["hard-hat"]={16898672954,{256,256},{257,0}},["package-minus"]={16898730417,{256,256},{257,514}},["iteration-ccw"]={16898673523,{256,256},{514,514}},pipette={16898731819,{256,256},{257,514}},["flip-horizontal"]={16898671019,{256,256},{0,0}},["alert-circle"]={16898613044,{256,256},{0,0}},unplug={16898789644,{256,256},{0,0}},["badge-cent"]={16898614755,{256,256},{514,514}},["check-square-2"]={16898617325,{256,256},{514,514}},["monitor-check"]={16898728878,{256,256},{257,257}},trello={16898789012,{256,256},{514,514}},["paintbrush-2"]={16898730641,{256,256},{514,257}},["bar-chart-horizontal"]={16898615143,{256,256},{514,257}},["book-open-text"]={16898616322,{256,256},{257,257}},["parking-meter"]={16898731301,{256,256},{257,0}},cat={16898617325,{256,256},{514,0}},["heart-handshake"]={16898673115,{256,256},{514,257}},trees={16898789012,{256,256},{257,514}},ham={16898672700,{256,256},{257,514}},text={16898788479,{256,256},{257,514}},["circle-pause"]={16898617944,{256,256},{0,514}},["chevron-up-square"]={16898617509,{256,256},{257,514}},rat={16898732665,{256,256},{257,514}},["separator-horizontal"]={16898734242,{256,256},{0,514}},ambulance={16898613613,{256,256},{0,257}},["signal-zero"]={16898734905,{256,256},{0,0}},citrus={16898618228,{256,256},{0,0}},["phone-missed"]={16898731539,{256,256},{514,514}},["calendar-off"]={16898617053,{256,256},{0,257}},["battery-medium"]={16898615240,{256,256},{0,514}},["square-minus"]={16898736237,{256,256},{0,0}},hotel={16898673358,{256,256},{0,257}},["folder-output"]={16898671263,{256,256},{514,514}},["ice-cream"]={16898673358,{256,256},{257,514}},menu={16898675673,{256,256},{514,257}},["arrow-up-left-square"]={16898614410,{256,256},{514,0}},["image-down"]={16898673358,{256,256},{514,514}},terminal={16898788248,{256,256},{514,257}},angry={16898613613,{256,256},{514,257}},outdent={16898730417,{256,256},{257,257}},["circle-dot-dashed"]={16898617884,{256,256},{514,0}},speech={16898735455,{256,256},{257,0}},["cake-slice"]={16898616953,{256,256},{0,0}},["git-graph"]={16898672316,{256,256},{514,514}},armchair={16898613777,{256,256},{0,0}},["qr-code"]={16898732504,{256,256},{257,257}},copy={16898619423,{256,256},{257,514}},goal={16898672599,{256,256},{0,514}},["trending-down"]={16898789153,{256,256},{0,0}},["creative-commons"]={16898668482,{256,256},{257,0}},nfc={16898730065,{256,256},{257,514}},pickaxe={16898731683,{256,256},{514,257}},car={16898617249,{256,256},{514,0}},["notebook-tabs"]={16898730298,{256,256},{0,0}},ear={16898669689,{256,256},{0,257}},videotape={16898790439,{256,256},{514,257}},["sun-moon"]={16898736967,{256,256},{257,514}},calendar={16898617146,{256,256},{0,0}},["minus-circle"]={16898728878,{256,256},{257,0}},["arrow-down-left-from-circle"]={16898613869,{256,256},{0,514}},gift={16898672316,{256,256},{0,0}},["message-square-heart"]={16898675863,{256,256},{0,514}},["rectangle-ellipsis"]={16898733036,{256,256},{0,0}},["badge-plus"]={16898615022,{256,256},{0,0}},["indian-rupee"]={16898673523,{256,256},{0,257}},["monitor-dot"]={16898728878,{256,256},{0,514}},delete={16898668755,{256,256},{514,257}},["clipboard-pen-line"]={16898618228,{256,256},{514,514}},["folder-search"]={16898671463,{256,256},{257,257}},["utensils-crossed"]={16898790259,{256,256},{257,257}},["arrow-up"]={16898614574,{256,256},{257,257}},["arrow-up-from-dot"]={16898614410,{256,256},{0,0}},["flask-round"]={16898670919,{256,256},{257,514}},pause={16898731301,{256,256},{257,514}},shrub={16898734792,{256,256},{0,257}},flag={16898670919,{256,256},{0,0}},underline={16898789303,{256,256},{514,257}},["align-horizontal-distribute-end"]={16898613353,{256,256},{0,0}},newspaper={16898730065,{256,256},{514,257}},table={16898787819,{256,256},{257,514}},["move-vertical"]={16898729752,{256,256},{257,257}},["file-pen-line"]={16898670241,{256,256},{514,257}},["badge-russian-ruble"]={16898615022,{256,256},{0,257}},radius={16898732665,{256,256},{257,257}},["loader-2"]={16898674684,{256,256},{0,257}},pilcrow={16898731819,{256,256},{514,0}},["corner-left-up"]={16898668288,{256,256},{257,257}},spade={16898735175,{256,256},{514,257}},["folder-cog"]={16898671139,{256,256},{514,0}},["flip-vertical"]={16898671019,{256,256},{0,257}},["square-arrow-down"]={16898735593,{256,256},{257,257}},["circle-plus"]={16898617944,{256,256},{514,514}},view={16898790439,{256,256},{257,514}},cctv={16898617325,{256,256},{257,257}},["more-horizontal"]={16898729337,{256,256},{0,0}},rows={16898733534,{256,256},{257,0}},["pause-octagon"]={16898731301,{256,256},{514,257}},["circle-arrow-left"]={16898617705,{256,256},{0,514}},volume={16898790615,{256,256},{514,0}},facebook={16898669897,{256,256},{257,0}},["octagon-alert"]={16898730298,{256,256},{257,514}},["panel-bottom-dashed"]={16898730821,{256,256},{0,257}},["book-a"]={16898615799,{256,256},{514,514}},["align-end-vertical"]={16898613044,{256,256},{257,514}},["user-x-2"]={16898790047,{256,256},{257,514}},chrome={16898617626,{256,256},{514,514}},["receipt-japanese-yen"]={16898732855,{256,256},{514,0}},rabbit={16898732504,{256,256},{514,257}},["scissors-square"]={16898734065,{256,256},{0,0}},["check-square"]={16898617411,{256,256},{0,0}},["train-front-tunnel"]={16898788908,{256,256},{257,514}},["panel-left-dashed"]={16898730821,{256,256},{257,514}},["dice-4"]={16898669042,{256,256},{0,514}},["message-circle-x"]={16898675752,{256,256},{514,514}},["folder-x"]={16898671684,{256,256},{0,0}},["message-circle-warning"]={16898675752,{256,256},{257,514}},map={16898675359,{256,256},{0,514}},move={16898729752,{256,256},{0,514}},["arrow-up-left"]={16898614410,{256,256},{257,257}},award={16898614755,{256,256},{0,257}},["arrow-down-wide-narrow"]={16898614020,{256,256},{257,514}},["unfold-horizontal"]={16898789451,{256,256},{257,0}},["area-chart"]={16898613699,{256,256},{514,514}},["music-4"]={16898729752,{256,256},{514,514}},["shield-x"]={16898734664,{256,256},{0,0}},["plane-landing"]={16898731919,{256,256},{0,0}},["disc-3"]={16898669271,{256,256},{0,257}},["columns-4"]={16898619182,{256,256},{514,0}},["archive-x"]={16898613699,{256,256},{514,257}},["square-dashed-kanban"]={16898735845,{256,256},{257,514}},["mouse-pointer-2"]={16898729337,{256,256},{257,257}},["shield-off"]={16898734564,{256,256},{514,257}},compass={16898619182,{256,256},{257,514}},vegan={16898790439,{256,256},{0,0}},["message-circle-plus"]={16898675752,{256,256},{257,257}},["stop-circle"]={16898736776,{256,256},{257,514}},nut={16898730298,{256,256},{514,257}},search={16898734242,{256,256},{257,0}},files={16898670620,{256,256},{514,257}},["send-to-back"]={16898734242,{256,256},{514,0}},["alarm-clock"]={16898612819,{256,256},{257,257}},["shopping-basket"]={16898734664,{256,256},{514,257}},send={16898734242,{256,256},{257,257}},["chevron-left-square"]={16898617509,{256,256},{257,0}},["terminal-square"]={16898788248,{256,256},{0,514}},["square-arrow-out-down-left"]={16898735593,{256,256},{514,257}},["skip-back"]={16898734905,{256,256},{0,514}},["zoom-in"]={16898791349,{256,256},{0,514}},["file-scan"]={16898670367,{256,256},{514,0}},["message-square-dashed"]={16898675863,{256,256},{0,257}},trophy={16898789153,{256,256},{0,514}},umbrella={16898789303,{256,256},{0,514}},touchpad={16898788908,{256,256},{0,257}},["clipboard-copy"]={16898618228,{256,256},{514,0}},["map-pin-off"]={16898675359,{256,256},{0,257}},headset={16898673115,{256,256},{257,257}},["circle-chevron-up"]={16898617803,{256,256},{514,514}},["align-vertical-space-between"]={16898613613,{256,256},{257,0}},["lamp-desk"]={16898673794,{256,256},{514,0}},["circle-arrow-up"]={16898617803,{256,256},{0,257}},zap={16898791349,{256,256},{257,257}},["triangle-alert"]={16898789153,{256,256},{0,257}},["swiss-franc"]={16898787671,{256,256},{0,514}},["move-left"]={16898729572,{256,256},{514,514}},["chevron-up"]={16898617509,{256,256},{514,514}},instagram={16898673523,{256,256},{514,257}},["pen-tool"]={16898731419,{256,256},{514,0}},["pencil-ruler"]={16898731419,{256,256},{514,257}},dna={16898669433,{256,256},{0,0}},["arrow-big-down-dash"]={16898613777,{256,256},{257,0}},["clipboard-edit"]={16898618228,{256,256},{257,257}},mic={16898728659,{256,256},{0,257}},["folder-search-2"]={16898671463,{256,256},{514,0}},gitlab={16898672450,{256,256},{514,514}},["rotate-3d"]={16898733317,{256,256},{514,514}},["spell-check"]={16898735455,{256,256},{514,0}},popcorn={16898732262,{256,256},{0,0}},blocks={16898615570,{256,256},{514,514}},["washing-machine"]={16898790791,{256,256},{0,514}},["badge-minus"]={16898614945,{256,256},{257,514}},["cloud-sun"]={16898618899,{256,256},{0,514}},circle={16898618049,{256,256},{257,514}},["shield-alert"]={16898734564,{256,256},{0,0}},rainbow={16898732665,{256,256},{514,257}},["separator-vertical"]={16898734242,{256,256},{514,257}},ampersands={16898613613,{256,256},{257,257}},["user-search"]={16898790047,{256,256},{257,257}},fence={16898669897,{256,256},{514,257}},["square-user-round"]={16898736597,{256,256},{257,0}},sunrise={16898787671,{256,256},{257,0}},strikethrough={16898736967,{256,256},{0,257}},["calendar-days"]={16898616953,{256,256},{514,257}},["dollar-sign"]={16898669433,{256,256},{514,0}},puzzle={16898732504,{256,256},{0,257}},["list-minus"]={16898674572,{256,256},{0,0}},["sun-dim"]={16898736967,{256,256},{0,514}},upload={16898789644,{256,256},{0,257}},["app-window-mac"]={16898613699,{256,256},{0,257}},ellipsis={16898669772,{256,256},{257,0}},["copy-check"]={16898619423,{256,256},{0,257}},history={16898673271,{256,256},{514,257}},satellite={16898733674,{256,256},{0,0}},["bookmark-plus"]={16898616524,{256,256},{257,514}},["folder-key"]={16898671263,{256,256},{514,0}},["lamp-ceiling"]={16898673794,{256,256},{0,257}},["circle-power"]={16898618049,{256,256},{0,0}},hourglass={16898673358,{256,256},{514,0}},["folder-git"]={16898671139,{256,256},{514,514}},bomb={16898615799,{256,256},{514,257}},["layers-2"]={16898673999,{256,256},{514,514}},["battery-full"]={16898615240,{256,256},{514,0}},["user-minus"]={16898789825,{256,256},{514,0}},["x-octagon"]={16898791187,{256,256},{514,514}},["folder-tree"]={16898671463,{256,256},{257,514}},command={16898619182,{256,256},{514,257}},regex={16898733146,{256,256},{514,0}},hand={16898672829,{256,256},{0,514}},["chevrons-down"]={16898617626,{256,256},{257,0}},["bluetooth-off"]={16898615799,{256,256},{257,0}},["music-2"]={16898729752,{256,256},{514,257}},book={16898616524,{256,256},{257,257}},hammer={16898672700,{256,256},{514,514}},["circle-minus"]={16898617944,{256,256},{257,0}},["audio-waveform"]={16898614755,{256,256},{257,0}},["moon-star"]={16898729141,{256,256},{257,514}},["arrow-down-narrow-wide"]={16898613869,{256,256},{514,514}},sparkle={16898735175,{256,256},{257,514}},wand={16898790791,{256,256},{514,0}},["calendar-minus-2"]={16898617053,{256,256},{0,0}},["copy-minus"]={16898619423,{256,256},{514,0}},["folder-input"]={16898671263,{256,256},{257,0}},["book-image"]={16898616080,{256,256},{257,514}},shirt={16898734664,{256,256},{257,257}},["server-off"]={16898734421,{256,256},{0,0}},["move-up"]={16898729752,{256,256},{514,0}},["plug-2"]={16898731919,{256,256},{514,257}},radio={16898732665,{256,256},{514,0}},brackets={16898616650,{256,256},{514,514}},["calendar-heart"]={16898616953,{256,256},{514,514}},["list-ordered"]={16898674572,{256,256},{0,257}},["mic-off"]={16898728659,{256,256},{0,0}},["arrow-big-left"]={16898613777,{256,256},{257,257}},["square-split-horizontal"]={16898736398,{256,256},{514,257}},clover={16898619015,{256,256},{0,0}},["sun-snow"]={16898736967,{256,256},{514,514}},["user-2"]={16898789644,{256,256},{257,257}},["help-circle"]={16898673271,{256,256},{0,257}},["clock-2"]={16898618583,{256,256},{257,0}},["calendar-fold"]={16898616953,{256,256},{257,514}},["fish-off"]={16898670775,{256,256},{514,0}},baby={16898614755,{256,256},{0,514}},leaf={16898674337,{256,256},{0,0}},["fold-vertical"]={16898671019,{256,256},{257,514}},hop={16898673358,{256,256},{0,0}},["phone-incoming"]={16898731539,{256,256},{257,514}},cigarette={16898617705,{256,256},{0,257}},minus={16898728878,{256,256},{514,0}},["smile-plus"]={16898735040,{256,256},{514,514}},["folder-edit"]={16898671139,{256,256},{514,257}},["star-off"]={16898736776,{256,256},{0,0}},["git-pull-request-closed"]={16898672450,{256,256},{0,257}},["badge-check"]={16898614945,{256,256},{0,0}},["test-tube-2"]={16898788248,{256,256},{257,514}},["kanban-square"]={16898673616,{256,256},{257,257}},["plug-zap"]={16898731919,{256,256},{514,514}},["heading-4"]={16898672954,{256,256},{514,514}},["git-pull-request-create"]={16898672450,{256,256},{257,257}},["replace-all"]={16898733146,{256,256},{514,514}},["receipt-swiss-franc"]={16898732855,{256,256},{514,257}},["square-dashed-bottom-code"]={16898735845,{256,256},{0,514}},["clock-7"]={16898618583,{256,256},{514,257}},["scan-text"]={16898733817,{256,256},{0,257}},["shower-head"]={16898734792,{256,256},{0,0}},["equal-not"]={16898669772,{256,256},{0,257}},["sliders-horizontal"]={16898735040,{256,256},{0,257}},["ticket-slash"]={16898788789,{256,256},{0,0}},ruler={16898733534,{256,256},{514,0}},["circle-user-round"]={16898618049,{256,256},{257,257}},["list-filter"]={16898674482,{256,256},{514,514}},["alarm-minus"]={16898612819,{256,256},{0,514}},["egg-off"]={16898669689,{256,256},{257,514}},cog={16898619015,{256,256},{514,514}},dog={16898669433,{256,256},{0,257}},swords={16898787671,{256,256},{514,514}},["panel-right-dashed"]={16898731024,{256,256},{514,0}},["ship-wheel"]={16898734664,{256,256},{0,257}},bot={16898616650,{256,256},{514,0}},["trash-2"]={16898789012,{256,256},{0,257}},["chevron-down-square"]={16898617411,{256,256},{0,514}},["panel-left-open"]={16898731024,{256,256},{0,0}},["file-symlink"]={16898670469,{256,256},{257,0}},["clipboard-paste"]={16898618228,{256,256},{257,514}},["chevron-last"]={16898617411,{256,256},{514,514}},["book-heart"]={16898616080,{256,256},{514,257}},["circle-parking"]={16898617944,{256,256},{257,257}},["panel-left"]={16898731024,{256,256},{257,0}},["message-circle-off"]={16898675752,{256,256},{514,0}},speaker={16898735455,{256,256},{0,0}},timer={16898788789,{256,256},{0,514}},forward={16898671684,{256,256},{514,257}},["file-up"]={16898670469,{256,256},{514,257}},["between-vertical-start"]={16898615570,{256,256},{0,0}},database={16898668755,{256,256},{0,514}},["panel-right"]={16898731024,{256,256},{514,257}},["log-out"]={16898674825,{256,256},{257,257}},["git-branch-plus"]={16898672316,{256,256},{257,0}},["shield-half"]={16898734564,{256,256},{257,257}},["square-dot"]={16898736072,{256,256},{257,0}},["arrow-right-circle"]={16898614166,{256,256},{257,514}},["table-rows-split"]={16898787819,{256,256},{514,257}},watch={16898790791,{256,256},{514,257}},["cloud-upload"]={16898618899,{256,256},{514,257}},["screen-share"]={16898734065,{256,256},{514,0}},drumstick={16898669562,{256,256},{514,514}},["list-checks"]={16898674482,{256,256},{0,514}},bug={16898616879,{256,256},{0,257}},["circle-chevron-left"]={16898617803,{256,256},{514,257}},["arrow-down"]={16898614166,{256,256},{0,0}},["arrow-up-down"]={16898614275,{256,256},{514,514}},["folder-dot"]={16898671139,{256,256},{257,257}},["whole-word"]={16898790996,{256,256},{514,257}},monitor={16898729141,{256,256},{514,257}},["flag-off"]={16898670775,{256,256},{514,257}},["align-right"]={16898613509,{256,256},{0,0}},["circle-stop"]={16898618049,{256,256},{514,0}},infinity={16898673523,{256,256},{514,0}},["arrow-big-down"]={16898613777,{256,256},{0,257}},["circle-parking-off"]={16898617944,{256,256},{514,0}},["calendar-x-2"]={16898617053,{256,256},{257,514}},["user-plus"]={16898789825,{256,256},{0,514}},["move-diagonal-2"]={16898729572,{256,256},{0,257}},["gallery-horizontal-end"]={16898672004,{256,256},{257,257}},["panel-top-dashed"]={16898731024,{256,256},{514,514}},["tram-front"]={16898789012,{256,256},{257,0}},podcast={16898732061,{256,256},{514,257}},["audio-lines"]={16898614755,{256,256},{0,0}},["flip-vertical-2"]={16898671019,{256,256},{257,0}},github={16898672450,{256,256},{257,514}},["rows-2"]={16898733415,{256,256},{257,514}},printer={16898732262,{256,256},{514,514}},["megaphone-off"]={16898675673,{256,256},{257,0}},["file-bar-chart-2"]={16898669984,{256,256},{514,257}},["arrow-big-right"]={16898613777,{256,256},{514,257}},["file-clock"]={16898670072,{256,256},{0,257}},["toy-brick"]={16898788908,{256,256},{257,257}},["square-chevron-down"]={16898735845,{256,256},{0,0}},smartphone={16898735040,{256,256},{257,514}},drill={16898669562,{256,256},{257,257}},["app-window"]={16898613699,{256,256},{514,0}},["shield-check"]={16898734564,{256,256},{0,257}},["hand-metal"]={16898672829,{256,256},{514,0}},["x-circle"]={16898791187,{256,256},{257,514}},["spell-check-2"]={16898735455,{256,256},{0,257}},["minus-square"]={16898728878,{256,256},{0,257}},["box-select"]={16898616650,{256,256},{257,257}},["list-plus"]={16898674572,{256,256},{514,0}},waypoints={16898790791,{256,256},{514,514}},["ice-cream-cone"]={16898673358,{256,256},{514,257}},["copy-slash"]={16898619423,{256,256},{0,514}},wind={16898791187,{256,256},{0,0}},["layout-panel-left"]={16898674182,{256,256},{0,514}},pill={16898731819,{256,256},{257,257}},grip={16898672700,{256,256},{257,257}},["square-x"]={16898736597,{256,256},{514,0}},italic={16898673523,{256,256},{257,514}},["step-forward"]={16898736776,{256,256},{514,0}},["a-arrow-down"]={16898612629,{256,256},{0,0}},container={16898619347,{256,256},{257,514}},sticker={16898736776,{256,256},{0,514}},["parking-circle-off"]={16898731166,{256,256},{514,514}},import={16898673447,{256,256},{514,257}},bird={16898615570,{256,256},{257,257}},["square-terminal"]={16898736597,{256,256},{0,0}},gem={16898672166,{256,256},{257,514}},beef={16898615374,{256,256},{0,514}},["ticket-x"]={16898788789,{256,256},{257,0}},["timer-reset"]={16898788789,{256,256},{257,257}},["monitor-stop"]={16898729141,{256,256},{514,0}},smile={16898735175,{256,256},{0,0}},["signpost-big"]={16898734905,{256,256},{0,257}},cloudy={16898618899,{256,256},{514,514}},["square-percent"]={16898736237,{256,256},{0,514}},["navigation-off"]={16898730065,{256,256},{514,0}},["arrow-left"]={16898614166,{256,256},{514,257}},["car-taxi-front"]={16898617249,{256,256},{0,257}},laugh={16898673999,{256,256},{257,514}},["x-square"]={16898791349,{256,256},{0,0}},["step-back"]={16898736776,{256,256},{0,257}},equal={16898669772,{256,256},{514,0}},megaphone={16898675673,{256,256},{0,257}},["chevron-left"]={16898617509,{256,256},{0,257}},egg={16898669689,{256,256},{514,514}},["video-off"]={16898790439,{256,256},{257,257}},["japanese-yen"]={16898673616,{256,256},{257,0}},library={16898674337,{256,256},{257,257}},["file-terminal"]={16898670469,{256,256},{0,257}},["circle-chevron-down"]={16898617803,{256,256},{0,514}},["bell-off"]={16898615428,{256,256},{0,257}},["square-library"]={16898736072,{256,256},{514,257}},salad={16898733534,{256,256},{514,257}},["tally-2"]={16898788033,{256,256},{0,514}},sheet={16898734421,{256,256},{257,514}},["circle-check-big"]={16898617803,{256,256},{514,0}},["map-pinned"]={16898675359,{256,256},{257,257}},["corner-down-left"]={16898668288,{256,256},{257,0}},dribbble={16898669562,{256,256},{514,0}},["pilcrow-square"]={16898731819,{256,256},{0,257}},["lamp-wall-up"]={16898673794,{256,256},{514,257}},["book-dashed"]={16898616080,{256,256},{514,0}},bluetooth={16898615799,{256,256},{514,0}},["tree-pine"]={16898789012,{256,256},{514,257}},["receipt-indian-rupee"]={16898732855,{256,256},{0,257}},["check-circle-2"]={16898617325,{256,256},{514,257}},["flask-conical"]={16898670919,{256,256},{514,257}},["package-search"]={16898730641,{256,256},{257,0}},columns={16898619182,{256,256},{257,257}},["folder-sync"]={16898671463,{256,256},{514,257}},fingerprint={16898670775,{256,256},{257,0}},["arrow-up-narrow-wide"]={16898614410,{256,256},{0,514}},frame={16898671684,{256,256},{257,514}},["clock-12"]={16898618583,{256,256},{0,0}},images={16898673447,{256,256},{0,514}},lollipop={16898674825,{256,256},{0,514}},["folder-root"]={16898671463,{256,256},{0,257}},["arrow-left-circle"]={16898614166,{256,256},{257,0}},["lamp-floor"]={16898673794,{256,256},{257,257}},image={16898673447,{256,256},{257,257}},["badge-euro"]={16898614945,{256,256},{0,257}},bike={16898615570,{256,256},{257,0}},option={16898730417,{256,256},{0,257}},["scroll-text"]={16898734065,{256,256},{257,257}},["toggle-right"]={16898788789,{256,256},{257,514}},["ferris-wheel"]={16898669897,{256,256},{257,514}},["camera-off"]={16898617146,{256,256},{257,0}},["function-square"]={16898672004,{256,256},{514,0}},group={16898672700,{256,256},{0,514}},codesandbox={16898619015,{256,256},{514,257}},expand={16898669772,{256,256},{514,257}},["tent-tree"]={16898788248,{256,256},{514,0}},settings={16898734421,{256,256},{514,0}},bitcoin={16898615570,{256,256},{0,514}},["thumbs-up"]={16898788660,{256,256},{257,257}},["calendar-search"]={16898617053,{256,256},{514,257}},["hand-platter"]={16898672829,{256,256},{257,257}},["circle-x"]={16898618049,{256,256},{514,257}},["file-diff"]={16898670072,{256,256},{514,257}},["archive-restore"]={16898613699,{256,256},{0,514}},["clock-10"]={16898618392,{256,256},{257,514}},["dice-1"]={16898669042,{256,256},{0,257}},["copy-x"]={16898619423,{256,256},{514,257}},["folder-open-dot"]={16898671263,{256,256},{514,257}},["axis-3d"]={16898614755,{256,256},{257,257}},["arrow-down-1-0"]={16898613869,{256,256},{257,0}},["clipboard-check"]={16898618228,{256,256},{0,257}},["file-x"]={16898670620,{256,256},{257,257}},diff={16898669271,{256,256},{0,0}},dot={16898669433,{256,256},{257,514}},castle={16898617325,{256,256},{0,257}},["power-circle"]={16898732262,{256,256},{514,0}},["fast-forward"]={16898669897,{256,256},{257,257}},["mail-minus"]={16898675156,{256,256},{257,0}},["file-minus-2"]={16898670241,{256,256},{0,257}},paintbrush={16898730641,{256,256},{257,514}},cast={16898617325,{256,256},{257,0}},["parking-square-off"]={16898731301,{256,256},{0,257}},["clipboard-pen"]={16898618392,{256,256},{0,0}},["settings-2"]={16898734421,{256,256},{0,257}},["alarm-clock-off"]={16898612819,{256,256},{0,257}},["ice-cream-2"]={16898673358,{256,256},{257,257}},list={16898674684,{256,256},{257,0}},["file-pie-chart"]={16898670241,{256,256},{514,514}},["square-arrow-right"]={16898735664,{256,256},{257,0}},["scissors-square-dashed-bottom"]={16898733817,{256,256},{514,514}},["remove-formatting"]={16898733146,{256,256},{257,257}},["bookmark-check"]={16898616524,{256,256},{0,514}},cannabis={16898617146,{256,256},{257,514}},["file-plus-2"]={16898670367,{256,256},{0,0}},["bookmark-x"]={16898616524,{256,256},{514,514}},["a-arrow-up"]={16898612629,{256,256},{257,0}},["chevron-right-circle"]={16898617509,{256,256},{514,0}},caravan={16898617249,{256,256},{257,257}},["file-text"]={16898670469,{256,256},{514,0}},["vibrate-off"]={16898790439,{256,256},{0,257}},["mail-check"]={16898675156,{256,256},{0,0}},["square-split-vertical"]={16898736398,{256,256},{257,514}},["file-type-2"]={16898670469,{256,256},{257,257}},["file-code"]={16898670072,{256,256},{257,257}},["file-volume"]={16898670620,{256,256},{257,0}},["flag-triangle-left"]={16898670775,{256,256},{257,514}},["square-equal"]={16898736072,{256,256},{0,257}},["scan-barcode"]={16898733674,{256,256},{514,257}},["cassette-tape"]={16898617325,{256,256},{0,0}},["battery-low"]={16898615240,{256,256},{257,257}},["utility-pole"]={16898790259,{256,256},{514,257}},folder={16898671684,{256,256},{257,0}},signpost={16898734905,{256,256},{514,0}},["file-edit"]={16898670171,{256,256},{0,0}},["globe-2"]={16898672599,{256,256},{0,257}},landmark={16898673999,{256,256},{0,0}},["fish-symbol"]={16898670775,{256,256},{257,257}},["form-input"]={16898671684,{256,256},{0,514}},loader={16898674684,{256,256},{257,257}},bold={16898615799,{256,256},{257,257}},["dice-2"]={16898669042,{256,256},{514,0}},["file-type"]={16898670469,{256,256},{0,514}},["book-user"]={16898616524,{256,256},{0,257}},beer={16898615374,{256,256},{257,514}},["gantt-chart-square"]={16898672166,{256,256},{0,257}},ghost={16898672166,{256,256},{514,514}},globe={16898672599,{256,256},{257,257}},["satellite-dish"]={16898733534,{256,256},{514,514}},binary={16898615570,{256,256},{0,257}},["move-diagonal"]={16898729572,{256,256},{514,0}},["table-cells-merge"]={16898787819,{256,256},{0,257}},["door-closed"]={16898669433,{256,256},{0,514}},["image-minus"]={16898673447,{256,256},{0,0}},utensils={16898790259,{256,256},{0,514}},["paw-print"]={16898731301,{256,256},{514,514}},["bar-chart-4"]={16898615143,{256,256},{514,0}},["book-x"]={16898616524,{256,256},{514,0}},["panel-bottom-close"]={16898730821,{256,256},{257,0}},["hand-heart"]={16898672829,{256,256},{257,0}},["file-code-2"]={16898670072,{256,256},{514,0}},["move-down-left"]={16898729572,{256,256},{257,257}},indent={16898673523,{256,256},{257,0}},joystick={16898673616,{256,256},{0,257}},keyboard={16898673794,{256,256},{257,0}},["toggle-left"]={16898788789,{256,256},{514,257}},skull={16898734905,{256,256},{257,514}},["route-off"]={16898733415,{256,256},{257,257}},["dice-6"]={16898669042,{256,256},{257,514}},lightbulb={16898674337,{256,256},{514,514}},key={16898673616,{256,256},{514,514}},["clock-11"]={16898618392,{256,256},{514,514}},["list-video"]={16898674572,{256,256},{514,514}},["ticket-plus"]={16898788660,{256,256},{514,514}},["square-dashed-bottom"]={16898735845,{256,256},{514,257}},["layout-panel-top"]={16898674182,{256,256},{514,257}},["more-vertical"]={16898729337,{256,256},{257,0}},["monitor-pause"]={16898728878,{256,256},{514,514}},["book-open-check"]={16898616322,{256,256},{514,0}},projector={16898732504,{256,256},{0,0}},["lasso-select"]={16898673999,{256,256},{0,514}},maximize={16898675359,{256,256},{514,514}},["text-quote"]={16898788479,{256,256},{257,257}},["image-up"]={16898673447,{256,256},{514,0}},["message-square-quote"]={16898728402,{256,256},{0,0}},bus={16898616879,{256,256},{514,257}},["square-arrow-down-right"]={16898735593,{256,256},{514,0}},["bed-single"]={16898615374,{256,256},{514,0}},["list-music"]={16898674572,{256,256},{257,0}},["file-spreadsheet"]={16898670367,{256,256},{514,514}},["heart-pulse"]={16898673115,{256,256},{514,514}},["clipboard-list"]={16898618228,{256,256},{0,514}},video={16898790439,{256,256},{0,514}},["contact-round"]={16898619347,{256,256},{0,514}},battery={16898615240,{256,256},{257,514}},microscope={16898728659,{256,256},{514,0}},["message-circle-question"]={16898675752,{256,256},{0,514}},["file-badge"]={16898669984,{256,256},{0,514}},["battery-warning"]={16898615240,{256,256},{514,257}},["git-pull-request"]={16898672450,{256,256},{514,257}},["arrow-down-from-line"]={16898613869,{256,256},{257,257}},briefcase={16898616757,{256,256},{514,257}},biohazard={16898615570,{256,256},{514,0}},moon={16898729141,{256,256},{514,514}},["heading-6"]={16898673115,{256,256},{257,0}},["scale-3d"]={16898733674,{256,256},{514,0}},["chevron-down-circle"]={16898617411,{256,256},{257,257}},["mail-x"]={16898675156,{256,256},{257,514}},["square-dashed-mouse-pointer"]={16898735845,{256,256},{514,514}},["user-cog"]={16898789825,{256,256},{257,0}},["lock-open"]={16898674825,{256,256},{257,0}},["mouse-pointer-square-dashed"]={16898729337,{256,256},{514,257}},pizza={16898731819,{256,256},{514,514}},["pc-case"]={16898731419,{256,256},{0,0}},["arrow-up-wide-narrow"]={16898614574,{256,256},{0,257}},["mouse-pointer"]={16898729337,{256,256},{514,514}},["clock-5"]={16898618583,{256,256},{257,257}},dices={16898669042,{256,256},{514,514}},["rotate-ccw"]={16898733415,{256,256},{257,0}},["align-horizontal-justify-center"]={16898613353,{256,256},{0,257}},mouse={16898729572,{256,256},{0,0}},antenna={16898613613,{256,256},{514,514}},["memory-stick"]={16898675673,{256,256},{257,257}},["scan-eye"]={16898733674,{256,256},{257,514}},["bean-off"]={16898615374,{256,256},{0,0}},["square-check"]={16898735664,{256,256},{514,514}},unlock={16898789451,{256,256},{514,514}},highlighter={16898673271,{256,256},{0,514}},["loader-circle"]={16898674684,{256,256},{514,0}},["hard-drive-upload"]={16898672829,{256,256},{514,514}},["gallery-vertical-end"]={16898672004,{256,256},{257,514}},["menu-square"]={16898675673,{256,256},{0,514}},["hand-coins"]={16898672829,{256,256},{0,0}},["notepad-text"]={16898730298,{256,256},{257,257}},orbit={16898730417,{256,256},{514,0}},["package-open"]={16898730417,{256,256},{514,514}},clock={16898618763,{256,256},{0,0}},["file-pen"]={16898670241,{256,256},{257,514}},["git-compare-arrows"]={16898672316,{256,256},{0,514}},["cloud-sun-rain"]={16898618899,{256,256},{257,257}},["align-horizontal-justify-start"]={16898613353,{256,256},{257,257}},["grid-2x2"]={16898672700,{256,256},{0,0}},percent={16898731539,{256,256},{514,0}},vibrate={16898790439,{256,256},{514,0}},["calendar-plus"]={16898617053,{256,256},{257,257}},brain={16898616757,{256,256},{0,257}},["arrow-down-z-a"]={16898614020,{256,256},{514,514}},bath={16898615240,{256,256},{257,0}},["panel-right-close"]={16898731024,{256,256},{0,257}},["unlink-2"]={16898789451,{256,256},{0,514}},paperclip={16898731166,{256,256},{514,257}},["parking-circle"]={16898731301,{256,256},{0,0}},["folder-check"]={16898671139,{256,256},{0,0}},["parking-square"]={16898731301,{256,256},{514,0}},["book-key"]={16898616080,{256,256},{514,514}},ribbon={16898733317,{256,256},{257,257}},microwave={16898728659,{256,256},{257,257}},["air-vent"]={16898612629,{256,256},{514,257}},["library-big"]={16898674337,{256,256},{0,257}},["file-json"]={16898670171,{256,256},{0,514}},["folder-open"]={16898671263,{256,256},{257,514}},["monitor-off"]={16898728878,{256,256},{257,514}},["square-scissors"]={16898736398,{256,256},{514,0}},["move-up-left"]={16898729752,{256,256},{257,0}},brush={16898616757,{256,256},{514,514}},["folder-heart"]={16898671263,{256,256},{0,0}},hash={16898672954,{256,256},{0,257}},["arrow-up-1-0"]={16898614275,{256,256},{0,514}},["arrow-right"]={16898614275,{256,256},{514,0}},["arrow-up-a-z"]={16898614275,{256,256},{514,257}},["badge-x"]={16898615022,{256,256},{257,257}},["panel-bottom-inactive"]={16898730821,{256,256},{514,0}},["file-video-2"]={16898670469,{256,256},{257,514}},["phone-call"]={16898731539,{256,256},{0,514}},construction={16898619347,{256,256},{514,0}},["swatch-book"]={16898787671,{256,256},{257,257}},["receipt-cent"]={16898732855,{256,256},{0,0}},["badge-pound-sterling"]={16898615022,{256,256},{257,0}},["folder-archive"]={16898671019,{256,256},{514,514}},["folder-symlink"]={16898671463,{256,256},{0,514}},["columns-3"]={16898619182,{256,256},{0,257}},ban={16898615022,{256,256},{257,514}},["message-square-x"]={16898728402,{256,256},{0,514}},["paint-roller"]={16898730641,{256,256},{0,514}},plug={16898732061,{256,256},{0,0}},gamepad={16898672166,{256,256},{257,0}},["book-minus"]={16898616322,{256,256},{0,257}},popsicle={16898732262,{256,256},{257,0}},["building-2"]={16898616879,{256,256},{514,0}},["circle-slash-2"]={16898618049,{256,256},{257,0}},["rectangle-horizontal"]={16898733036,{256,256},{257,0}},cake={16898616953,{256,256},{257,0}},["cloud-rain"]={16898618899,{256,256},{0,257}},["maximize-2"]={16898675359,{256,256},{257,514}},["redo-2"]={16898733036,{256,256},{257,257}},wrench={16898791187,{256,256},{514,257}},["repeat-2"]={16898733146,{256,256},{514,257}},codepen={16898619015,{256,256},{0,514}},reply={16898733317,{256,256},{0,257}},["flag-triangle-right"]={16898670775,{256,256},{514,514}},["rotate-ccw-square"]={16898733415,{256,256},{0,0}},["scan-search"]={16898733817,{256,256},{257,0}},bell={16898615428,{256,256},{0,514}},["grid-3x3"]={16898672700,{256,256},{257,0}},save={16898733674,{256,256},{0,257}},["music-3"]={16898729752,{256,256},{257,514}},focus={16898671019,{256,256},{0,514}},["user-check"]={16898789644,{256,256},{514,257}},proportions={16898732504,{256,256},{257,0}},["alert-octagon"]={16898613044,{256,256},{257,0}},plane={16898731919,{256,256},{0,257}},["webhook-off"]={16898790996,{256,256},{257,0}},carrot={16898617249,{256,256},{0,514}},["square-arrow-left"]={16898735593,{256,256},{0,514}},["file-cog"]={16898670072,{256,256},{0,514}},heart={16898673271,{256,256},{0,0}},["scan-face"]={16898733674,{256,256},{514,514}},["folder-down"]={16898671139,{256,256},{0,514}},["layout-template"]={16898674182,{256,256},{257,514}},mailbox={16898675359,{256,256},{0,0}},home={16898673271,{256,256},{257,514}},["traffic-cone"]={16898788908,{256,256},{514,257}},scissors={16898734065,{256,256},{257,0}},split={16898735455,{256,256},{257,514}},twitter={16898789303,{256,256},{0,257}},["locate-off"]={16898674684,{256,256},{514,257}},forklift={16898671684,{256,256},{257,257}},["square-arrow-out-up-left"]={16898735593,{256,256},{514,514}},component={16898619182,{256,256},{514,514}},["panels-left-bottom"]={16898731166,{256,256},{514,0}},["message-square-diff"]={16898675863,{256,256},{514,0}},["book-marked"]={16898616322,{256,256},{257,0}},["alarm-plus"]={16898612819,{256,256},{514,257}},["bluetooth-connected"]={16898615799,{256,256},{0,0}},unlink={16898789451,{256,256},{514,257}},signal={16898734905,{256,256},{257,0}},slack={16898734905,{256,256},{514,514}},["file-volume-2"]={16898670620,{256,256},{0,0}},["pound-sterling"]={16898732262,{256,256},{0,257}},power={16898732262,{256,256},{514,257}},["skip-forward"]={16898734905,{256,256},{514,257}},["m-square"]={16898674825,{256,256},{257,514}},["git-merge"]={16898672450,{256,256},{0,0}},["file-box"]={16898669984,{256,256},{514,514}},["align-justify"]={16898613353,{256,256},{257,514}},["paint-bucket"]={16898730641,{256,256},{257,257}},wallpaper={16898790791,{256,256},{0,0}},filter={16898670775,{256,256},{0,0}},glasses={16898672599,{256,256},{257,0}},["piggy-bank"]={16898731819,{256,256},{257,0}},["square-play"]={16898736237,{256,256},{514,514}},shell={16898734421,{256,256},{514,514}},["cloud-off"]={16898618899,{256,256},{0,0}},["check-check"]={16898617325,{256,256},{0,514}},activity={16898612629,{256,256},{0,514}},axe={16898614755,{256,256},{514,0}},["plane-takeoff"]={16898731919,{256,256},{257,0}},snowflake={16898735175,{256,256},{0,257}},["cloud-rain-wind"]={16898618899,{256,256},{257,0}},["square-plus"]={16898736398,{256,256},{0,0}},["dice-5"]={16898669042,{256,256},{514,257}},["search-slash"]={16898734065,{256,256},{514,514}},["file-axis-3d"]={16898669984,{256,256},{514,0}},["receipt-euro"]={16898732855,{256,256},{257,0}},["square-radical"]={16898736398,{256,256},{0,257}},["cloud-drizzle"]={16898618763,{256,256},{514,0}},["bug-play"]={16898616879,{256,256},{257,0}},["align-vertical-distribute-start"]={16898613509,{256,256},{0,514}},layout={16898674182,{256,256},{514,514}},["square-stack"]={16898736398,{256,256},{514,514}},["tally-5"]={16898788033,{256,256},{514,514}},squirrel={16898736597,{256,256},{514,257}},["pen-square"]={16898731419,{256,256},{0,257}},["folder-lock"]={16898671263,{256,256},{257,257}},["circle-divide"]={16898617884,{256,256},{257,0}},["case-sensitive"]={16898617249,{256,256},{257,514}},sunset={16898787671,{256,256},{0,257}},linkedin={16898674482,{256,256},{257,257}},["life-buoy"]={16898674337,{256,256},{0,514}},["circle-play"]={16898617944,{256,256},{257,514}},["tally-4"]={16898788033,{256,256},{257,514}},["volume-2"]={16898790615,{256,256},{257,0}},["battery-charging"]={16898615240,{256,256},{0,257}},["russian-ruble"]={16898733534,{256,256},{257,257}},["wallet-minimal"]={16898790615,{256,256},{257,514}},["earth-lock"]={16898669689,{256,256},{514,0}},footprints={16898671684,{256,256},{514,0}},["text-cursor-input"]={16898788479,{256,256},{0,257}},building={16898616879,{256,256},{257,257}},["lock-keyhole-open"]={16898674684,{256,256},{514,514}},twitch={16898789303,{256,256},{257,0}},["thermometer-sun"]={16898788660,{256,256},{257,0}},["switch-camera"]={16898787671,{256,256},{514,257}},club={16898619015,{256,256},{257,0}},["shield-plus"]={16898734564,{256,256},{257,514}},["alarm-check"]={16898612629,{256,256},{514,514}},["bell-minus"]={16898615428,{256,256},{257,0}},["log-in"]={16898674825,{256,256},{514,0}},["bot-message-square"]={16898616650,{256,256},{0,257}},drum={16898669562,{256,256},{257,514}},["arrow-up-z-a"]={16898614574,{256,256},{514,0}},sun={16898787671,{256,256},{0,0}},["layers-3"]={16898674182,{256,256},{0,0}},["zoom-out"]={16898791349,{256,256},{514,257}},["file-key"]={16898670171,{256,256},{257,514}},tractor={16898788908,{256,256},{0,514}},["school-2"]={16898733817,{256,256},{0,514}},["scissors-line-dashed"]={16898733817,{256,256},{257,514}},["text-select"]={16898788479,{256,256},{514,257}},["file-search"]={16898670367,{256,256},{0,514}},["unfold-vertical"]={16898789451,{256,256},{0,257}},["ticket-check"]={16898788660,{256,256},{0,514}},pyramid={16898732504,{256,256},{514,0}},["hard-drive"]={16898672954,{256,256},{0,0}},["user-cog-2"]={16898789825,{256,256},{0,0}},["refresh-cw-off"]={16898733146,{256,256},{0,0}},["external-link"]={16898669772,{256,256},{257,514}},["picture-in-picture-2"]={16898731683,{256,256},{257,514}},["file-x-2"]={16898670620,{256,256},{514,0}},["flower-2"]={16898671019,{256,256},{514,0}},["calendar-x"]={16898617053,{256,256},{514,514}},["user-round-check"]={16898789825,{256,256},{514,257}},["user-round"]={16898790047,{256,256},{514,0}},["link-2-off"]={16898674482,{256,256},{257,0}},["keyboard-music"]={16898673794,{256,256},{0,0}},["star-half"]={16898736597,{256,256},{514,514}},["user-x"]={16898790047,{256,256},{514,514}},["code-xml"]={16898619015,{256,256},{514,0}},["trending-up"]={16898789153,{256,256},{257,0}},mails={16898675359,{256,256},{257,0}},["brain-cog"]={16898616757,{256,256},{257,0}},tablet={16898788033,{256,256},{0,0}},["users-round"]={16898790259,{256,256},{0,257}},pi={16898731683,{256,256},{257,257}},trash={16898789012,{256,256},{514,0}},dock={16898669433,{256,256},{257,0}},["hdmi-port"]={16898672954,{256,256},{257,257}},braces={16898616650,{256,256},{257,514}},["case-upper"]={16898617249,{256,256},{514,514}},["move-3d"]={16898729572,{256,256},{257,0}},wallet={16898790615,{256,256},{514,514}},croissant={16898668482,{256,256},{514,0}},["monitor-speaker"]={16898729141,{256,256},{0,257}},waves={16898790791,{256,256},{257,514}},barcode={16898615143,{256,256},{514,514}},lock={16898674825,{256,256},{0,257}},["wheat-off"]={16898790996,{256,256},{257,257}},bed={16898615374,{256,256},{257,257}},quote={16898732504,{256,256},{0,514}},divide={16898669271,{256,256},{257,514}},grape={16898672599,{256,256},{514,514}},["play-square"]={16898731919,{256,256},{257,257}},["party-popper"]={16898731301,{256,256},{257,257}},["file-video"]={16898670469,{256,256},{514,514}},university={16898789451,{256,256},{257,257}},["user-circle-2"]={16898789644,{256,256},{257,514}},truck={16898789153,{256,256},{514,257}},box={16898616650,{256,256},{0,514}},["calendar-range"]={16898617053,{256,256},{0,514}},subscript={16898736967,{256,256},{514,0}},["zap-off"]={16898791349,{256,256},{514,0}},["square-check-big"]={16898735664,{256,256},{257,514}},["wand-sparkles"]={16898790791,{256,256},{0,257}},["square-chevron-up"]={16898735845,{256,256},{514,0}},["circle-ellipsis"]={16898617884,{256,256},{0,514}},["laptop-minimal"]={16898673999,{256,256},{514,0}},["radio-receiver"]={16898732665,{256,256},{257,0}},sofa={16898735175,{256,256},{514,0}},["square-asterisk"]={16898735664,{256,256},{0,514}},wine={16898791187,{256,256},{0,257}},cookie={16898619423,{256,256},{0,0}},["message-square-more"]={16898675863,{256,256},{514,257}},clapperboard={16898618228,{256,256},{257,0}},euro={16898669772,{256,256},{0,514}},["dice-3"]={16898669042,{256,256},{257,257}},["heart-off"]={16898673115,{256,256},{257,514}},["clipboard-minus"]={16898618228,{256,256},{514,257}},info={16898673523,{256,256},{257,257}},["move-horizontal"]={16898729572,{256,256},{257,514}},["file-sliders"]={16898670367,{256,256},{257,514}},frown={16898672004,{256,256},{0,0}},["cloud-hail"]={16898618763,{256,256},{0,514}},["cup-soda"]={16898668755,{256,256},{0,0}},["cable-car"]={16898616879,{256,256},{257,514}},["lock-keyhole"]={16898674825,{256,256},{0,0}},sword={16898787671,{256,256},{257,514}},play={16898731919,{256,256},{0,514}},["laptop-2"]={16898673999,{256,256},{0,257}},earth={16898669689,{256,256},{257,257}},slice={16898735040,{256,256},{257,0}},["land-plot"]={16898673794,{256,256},{514,514}},milk={16898728659,{256,256},{257,514}},["circle-user"]={16898618049,{256,256},{0,514}},["align-left"]={16898613353,{256,256},{514,514}},["circle-slash"]={16898618049,{256,256},{0,257}},contact={16898619347,{256,256},{514,257}},["rotate-cw-square"]={16898733415,{256,256},{0,257}},atom={16898614574,{256,256},{514,514}},["package-x"]={16898730641,{256,256},{0,257}},["bed-double"]={16898615374,{256,256},{0,257}},anchor={16898613613,{256,256},{0,514}},["circle-dot"]={16898617884,{256,256},{257,257}},["git-commit-horizontal"]={16898672316,{256,256},{514,0}},["git-commit-vertical"]={16898672316,{256,256},{257,257}},["message-circle-code"]={16898675673,{256,256},{514,514}},["folder-git-2"]={16898671139,{256,256},{257,514}},["message-square-code"]={16898675863,{256,256},{257,0}},["mail-plus"]={16898675156,{256,256},{514,0}},["diamond-percent"]={16898669042,{256,256},{0,0}},["message-circle-heart"]={16898675752,{256,256},{257,0}},["arrow-big-left-dash"]={16898613777,{256,256},{514,0}},["circle-arrow-out-down-left"]={16898617705,{256,256},{514,257}},dumbbell={16898669689,{256,256},{0,0}},["file-music"]={16898670241,{256,256},{257,257}},["alert-triangle"]={16898613044,{256,256},{0,257}},["chevrons-right-left"]={16898617626,{256,256},{257,257}},scale={16898733674,{256,256},{257,257}},eraser={16898669772,{256,256},{257,257}},["flashlight-off"]={16898670919,{256,256},{514,0}},["panel-top-open"]={16898731166,{256,256},{257,0}},["cloud-lightning"]={16898618763,{256,256},{514,257}},ungroup={16898789451,{256,256},{514,0}},notebook={16898730298,{256,256},{0,257}},["power-square"]={16898732262,{256,256},{0,514}},sprout={16898735593,{256,256},{0,0}},["square-menu"]={16898736072,{256,256},{514,514}},["mic-vocal"]={16898728659,{256,256},{257,0}},["monitor-smartphone"]={16898729141,{256,256},{257,0}},laptop={16898673999,{256,256},{257,257}},["scan-line"]={16898733817,{256,256},{0,0}},["clock-4"]={16898618583,{256,256},{514,0}},["square-arrow-up"]={16898735664,{256,256},{257,257}},copyright={16898668288,{256,256},{0,0}},["monitor-up"]={16898729141,{256,256},{257,257}},["unlock-keyhole"]={16898789451,{256,256},{257,514}},usb={16898789644,{256,256},{514,0}},rocket={16898733317,{256,256},{0,514}},["arrow-down-to-line"]={16898614020,{256,256},{0,514}},["book-plus"]={16898616322,{256,256},{514,257}},["refresh-ccw"]={16898733036,{256,256},{514,514}},["venetian-mask"]={16898790439,{256,256},{257,0}},["calendar-check-2"]={16898616953,{256,256},{514,0}},["arrow-down-square"]={16898614020,{256,256},{514,0}},spline={16898735455,{256,256},{257,257}},mail={16898675156,{256,256},{514,514}},["git-pull-request-create-arrow"]={16898672450,{256,256},{514,0}},["library-square"]={16898674337,{256,256},{514,0}},["circle-check"]={16898617803,{256,256},{257,257}},["square-arrow-up-right"]={16898735664,{256,256},{514,0}},["book-text"]={16898616322,{256,256},{257,514}},user={16898790259,{256,256},{0,0}},["file-key-2"]={16898670171,{256,256},{514,257}},["gallery-horizontal"]={16898672004,{256,256},{0,514}},["circle-chevron-right"]={16898617803,{256,256},{257,514}},["timer-off"]={16898788789,{256,256},{514,0}},["arrow-big-right-dash"]={16898613777,{256,256},{0,514}},["wallet-2"]={16898790615,{256,256},{0,514}},cloud={16898618899,{256,256},{257,514}},triangle={16898789153,{256,256},{257,257}},backpack={16898614755,{256,256},{514,257}},lamp={16898673794,{256,256},{257,514}},flower={16898671019,{256,256},{257,257}},youtube={16898791349,{256,256},{0,257}},["upload-cloud"]={16898789644,{256,256},{257,0}},lasso={16898673999,{256,256},{514,257}},["arrow-down-right"]={16898614020,{256,256},{0,257}},sailboat={16898733534,{256,256},{0,514}},receipt={16898732855,{256,256},{514,514}},["bell-ring"]={16898615428,{256,256},{257,257}},["heart-crack"]={16898673115,{256,256},{0,514}},["tree-deciduous"]={16898789012,{256,256},{257,257}},["fire-extinguisher"]={16898670775,{256,256},{0,257}},["baggage-claim"]={16898615022,{256,256},{514,257}},["image-off"]={16898673447,{256,256},{257,0}},["arrow-left-to-line"]={16898614166,{256,256},{0,514}},["layout-grid"]={16898674182,{256,256},{514,0}},["pi-square"]={16898731683,{256,256},{514,0}},["clock-3"]={16898618583,{256,256},{0,257}},["square-chevron-right"]={16898735845,{256,256},{0,257}},navigation={16898730065,{256,256},{257,257}},["filter-x"]={16898670620,{256,256},{514,514}},["bar-chart-3"]={16898615143,{256,256},{0,257}},["map-pin"]={16898675359,{256,256},{514,0}},["arrow-down-right-from-circle"]={16898614020,{256,256},{0,0}},["shopping-bag"]={16898734664,{256,256},{0,514}},["chevron-right"]={16898617509,{256,256},{0,514}},["tally-1"]={16898788033,{256,256},{257,257}},ampersand={16898613613,{256,256},{514,0}},["arrow-up-from-line"]={16898614410,{256,256},{257,0}},["shopping-cart"]={16898734664,{256,256},{257,514}},["user-minus-2"]={16898789825,{256,256},{0,257}},vote={16898790615,{256,256},{257,257}},["alarm-smoke"]={16898612819,{256,256},{257,514}},["file-line-chart"]={16898670171,{256,256},{514,514}},["file-input"]={16898670171,{256,256},{514,0}},["clock-8"]={16898618583,{256,256},{257,514}},["server-cog"]={16898734242,{256,256},{257,514}},["cloud-cog"]={16898618763,{256,256},{257,0}},blend={16898615570,{256,256},{514,257}},["search-x"]={16898734242,{256,256},{0,0}},["radio-tower"]={16898732665,{256,256},{0,257}},["list-tree"]={16898674572,{256,256},{257,514}},droplet={16898669562,{256,256},{0,514}},["panel-right-open"]={16898731024,{256,256},{0,514}},eye={16898669897,{256,256},{0,0}},siren={16898734905,{256,256},{257,257}},star={16898736776,{256,256},{257,0}},banana={16898615022,{256,256},{514,514}},["panel-top"]={16898731166,{256,256},{0,257}},donut={16898669433,{256,256},{257,257}},telescope={16898788248,{256,256},{0,257}},["circle-equal"]={16898617884,{256,256},{514,257}},["arrow-up-right"]={16898614410,{256,256},{514,514}},calculator={16898616953,{256,256},{0,257}},magnet={16898674825,{256,256},{514,514}},crown={16898668482,{256,256},{257,514}},subtitles={16898736967,{256,256},{257,257}},["brick-wall"]={16898616757,{256,256},{514,0}},["message-circle-dashed"]={16898675752,{256,256},{0,0}},["leafy-green"]={16898674337,{256,256},{257,0}},["message-square-dot"]={16898675863,{256,256},{257,257}},["arrow-down-a-z"]={16898613869,{256,256},{0,257}},copyleft={16898619423,{256,256},{514,514}},["monitor-play"]={16898729141,{256,256},{0,0}},["text-cursor"]={16898788479,{256,256},{514,0}},["minimize-2"]={16898728659,{256,256},{514,514}},disc={16898669271,{256,256},{257,257}},locate={16898674684,{256,256},{257,514}},cone={16898619347,{256,256},{0,257}},["heading-1"]={16898672954,{256,256},{0,514}},["file-image"]={16898670171,{256,256},{0,257}},sparkles={16898735175,{256,256},{514,514}},palette={16898730641,{256,256},{514,514}},["user-plus-2"]={16898789825,{256,256},{257,257}},["gallery-thumbnails"]={16898672004,{256,256},{514,257}},["book-up"]={16898616524,{256,256},{257,0}},cpu={16898668482,{256,256},{0,0}},["split-square-horizontal"]={16898735455,{256,256},{0,514}},["thumbs-down"]={16898788660,{256,256},{514,0}},merge={16898675673,{256,256},{257,514}},["circle-dashed"]={16898617884,{256,256},{0,0}},["bar-chart-big"]={16898615143,{256,256},{257,257}},["test-tubes"]={16898788479,{256,256},{257,0}},hospital={16898673358,{256,256},{257,0}},haze={16898672954,{256,256},{514,0}},plus={16898732061,{256,256},{514,0}},["align-vertical-space-around"]={16898613613,{256,256},{0,0}},["key-square"]={16898673616,{256,256},{257,514}},palmtree={16898730821,{256,256},{0,0}},["file-audio"]={16898669984,{256,256},{0,257}},kanban={16898673616,{256,256},{0,514}},["sliders-vertical"]={16898735040,{256,256},{514,0}},apple={16898613699,{256,256},{257,257}},["wine-off"]={16898791187,{256,256},{257,0}},["check-circle"]={16898617325,{256,256},{257,514}},cuboid={16898668482,{256,256},{514,514}},["square-code"]={16898735845,{256,256},{257,257}},["bug-off"]={16898616879,{256,256},{0,0}},["circle-arrow-out-up-left"]={16898617705,{256,256},{514,514}},["corner-right-down"]={16898668288,{256,256},{0,514}},["plug-zap-2"]={16898731919,{256,256},{257,514}},["heading-2"]={16898672954,{256,256},{514,257}},["square-activity"]={16898735593,{256,256},{257,0}},["package-plus"]={16898730641,{256,256},{0,0}},["cigarette-off"]={16898617705,{256,256},{257,0}},["align-vertical-justify-start"]={16898613509,{256,256},{514,514}},["power-off"]={16898732262,{256,256},{257,257}},["undo-2"]={16898789303,{256,256},{257,514}},router={16898733415,{256,256},{514,257}},["tower-control"]={16898788908,{256,256},{514,0}},["git-branch"]={16898672316,{256,256},{0,257}},shovel={16898734664,{256,256},{514,514}},share={16898734421,{256,256},{514,257}},["wallet-cards"]={16898790615,{256,256},{514,257}},["square-arrow-out-down-right"]={16898735593,{256,256},{257,514}},["circuit-board"]={16898618049,{256,256},{514,514}},shield={16898734664,{256,256},{257,0}},["bar-chart-2"]={16898615143,{256,256},{257,0}},["cloud-snow"]={16898618899,{256,256},{514,0}},["file-question"]={16898670367,{256,256},{0,257}},["arrow-big-up-dash"]={16898613777,{256,256},{257,514}},["folder-closed"]={16898671139,{256,256},{0,257}},["smartphone-nfc"]={16898735040,{256,256},{514,257}},network={16898730065,{256,256},{0,514}},["file-bar-chart"]={16898669984,{256,256},{257,514}},["user-round-x"]={16898790047,{256,256},{0,257}},["signal-low"]={16898734792,{256,256},{257,514}},["mail-question"]={16898675156,{256,256},{257,257}},["clipboard-plus"]={16898618392,{256,256},{257,0}},["file-minus"]={16898670241,{256,256},{514,0}},["list-end"]={16898674482,{256,256},{257,514}},torus={16898788908,{256,256},{0,0}},["arrow-down-left"]={16898613869,{256,256},{257,514}},["chevrons-right"]={16898617626,{256,256},{0,514}},["file-badge-2"]={16898669984,{256,256},{257,257}},["message-square-reply"]={16898728402,{256,256},{257,0}},["corner-down-right"]={16898668288,{256,256},{0,257}},["gauge-circle"]={16898672166,{256,256},{257,257}},["users-2"]={16898790259,{256,256},{257,0}},["lamp-wall-down"]={16898673794,{256,256},{0,514}},["square-bottom-dashed-scissors"]={16898735664,{256,256},{514,257}},["repeat"]={16898733146,{256,256},{257,514}},["ellipsis-vertical"]={16898669772,{256,256},{0,0}},snail={16898735175,{256,256},{257,0}},check={16898617411,{256,256},{257,0}},["square-parking"]={16898736237,{256,256},{514,0}},["align-horizontal-justify-end"]={16898613353,{256,256},{514,0}},["mail-search"]={16898675156,{256,256},{0,514}},["align-vertical-distribute-end"]={16898613509,{256,256},{257,257}},soup={16898735175,{256,256},{257,257}},airplay={16898612629,{256,256},{257,514}},pentagon={16898731419,{256,256},{514,514}},["rocking-chair"]={16898733317,{256,256},{514,257}},["between-horizontal-start"]={16898615428,{256,256},{257,514}},["monitor-x"]={16898729141,{256,256},{0,514}},["octagon-pause"]={16898730298,{256,256},{514,514}},["square-kanban"]={16898736072,{256,256},{0,514}},["square-pen"]={16898736237,{256,256},{257,257}},["rectangle-vertical"]={16898733036,{256,256},{0,257}},["panels-right-bottom"]={16898731166,{256,256},{257,257}},["gantt-chart"]={16898672166,{256,256},{514,0}},octagon={16898730417,{256,256},{257,0}},ticket={16898788789,{256,256},{0,257}},pocket={16898732061,{256,256},{0,514}},["link-2"]={16898674482,{256,256},{0,257}},["train-front"]={16898788908,{256,256},{514,514}},["spray-can"]={16898735455,{256,256},{514,514}},["arrow-up-0-1"]={16898614275,{256,256},{257,257}},album={16898612819,{256,256},{514,514}},replace={16898733317,{256,256},{0,0}},["move-right"]={16898729752,{256,256},{0,0}},["hand-helping"]={16898672829,{256,256},{0,257}},["list-collapse"]={16898674482,{256,256},{514,257}},gauge={16898672166,{256,256},{0,514}},store={16898736776,{256,256},{514,514}},["circle-arrow-down"]={16898617705,{256,256},{257,257}},["notebook-pen"]={16898730065,{256,256},{514,514}},["egg-fried"]={16898669689,{256,256},{514,257}},ligature={16898674337,{256,256},{514,257}},["sticky-note"]={16898736776,{256,256},{514,257}},["corner-right-up"]={16898668288,{256,256},{514,257}},["badge-help"]={16898614945,{256,256},{514,0}},["panel-top-inactive"]={16898731166,{256,256},{0,0}},["user-round-plus"]={16898790047,{256,256},{0,0}},["panel-left-close"]={16898730821,{256,256},{514,257}},rewind={16898733317,{256,256},{514,0}},fuel={16898672004,{256,256},{257,0}},["divide-circle"]={16898669271,{256,256},{0,514}},["square-arrow-out-up-right"]={16898735664,{256,256},{0,0}},["chevrons-down-up"]={16898617626,{256,256},{0,0}},["message-square-text"]={16898728402,{256,256},{514,0}},["user-round-search"]={16898790047,{256,256},{257,0}},scan={16898733817,{256,256},{514,0}},["monitor-down"]={16898728878,{256,256},{514,257}},["play-circle"]={16898731919,{256,256},{514,0}},["file-digit"]={16898670072,{256,256},{257,514}},slash={16898735040,{256,256},{0,0}},["split-square-vertical"]={16898735455,{256,256},{514,257}},aperture={16898613699,{256,256},{257,0}},["arrow-right-left"]={16898614275,{256,256},{0,0}},["helping-hand"]={16898673271,{256,256},{514,0}},["flask-conical-off"]={16898670919,{256,256},{0,514}},["circle-gauge"]={16898617884,{256,256},{514,514}},crosshair={16898668482,{256,256},{514,257}},["move-down-right"]={16898729572,{256,256},{0,514}},["text-search"]={16898788479,{256,256},{0,514}},["square-slash"]={16898736398,{256,256},{0,514}},sandwich={16898733534,{256,256},{257,514}},factory={16898669897,{256,256},{0,257}},["chef-hat"]={16898617411,{256,256},{0,257}},["arrow-down-to-dot"]={16898614020,{256,256},{257,257}},["image-plus"]={16898673447,{256,256},{0,257}},["file-archive"]={16898669984,{256,256},{0,0}},["signal-high"]={16898734792,{256,256},{514,257}},inbox={16898673447,{256,256},{257,514}},["flip-horizontal-2"]={16898670919,{256,256},{514,514}},["book-type"]={16898616322,{256,256},{514,514}},["file-signature"]={16898670367,{256,256},{514,257}},["align-horizontal-space-between"]={16898613353,{256,256},{514,257}},["bookmark-minus"]={16898616524,{256,256},{514,257}},["calendar-check"]={16898616953,{256,256},{257,257}},["database-zap"]={16898668755,{256,256},{257,257}},droplets={16898669562,{256,256},{514,257}},boxes={16898616650,{256,256},{514,257}},["bell-electric"]={16898615428,{256,256},{0,0}},["bar-chart"]={16898615143,{256,256},{257,514}},["layout-list"]={16898674182,{256,256},{257,257}},link={16898674482,{256,256},{514,0}},["download-cloud"]={16898669433,{256,256},{514,514}},["alarm-clock-plus"]={16898612819,{256,256},{514,0}},["circle-dollar-sign"]={16898617884,{256,256},{0,257}},["activity-square"]={16898612629,{256,256},{257,257}},["arrow-up-square"]={16898614574,{256,256},{0,0}},["receipt-pound-sterling"]={16898732855,{256,256},{257,257}},grab={16898672599,{256,256},{514,257}},["align-center-horizontal"]={16898613044,{256,256},{514,0}},undo={16898789451,{256,256},{0,0}},ratio={16898732665,{256,256},{514,514}},minimize={16898728878,{256,256},{0,0}},["user-square-2"]={16898790047,{256,256},{0,514}},heading={16898673115,{256,256},{0,257}},["panel-top-close"]={16898731024,{256,256},{257,514}},["grip-horizontal"]={16898672700,{256,256},{0,257}},["boom-box"]={16898616650,{256,256},{257,0}},package={16898730641,{256,256},{514,0}},["user-round-minus"]={16898789825,{256,256},{514,514}},["file-audio-2"]={16898669984,{256,256},{257,0}},["align-end-horizontal"]={16898613044,{256,256},{514,257}},mountain={16898729337,{256,256},{514,0}},["arrow-down-left-square"]={16898613869,{256,256},{514,257}},["folder-kanban"]={16898671263,{256,256},{0,257}},["octagon-x"]={16898730417,{256,256},{0,0}},languages={16898673999,{256,256},{257,0}},["file-json-2"]={16898670171,{256,256},{257,257}},["alarm-clock-check"]={16898612819,{256,256},{0,0}},["refresh-cw"]={16898733146,{256,256},{257,0}},medal={16898675673,{256,256},{0,0}},["beer-off"]={16898615374,{256,256},{514,257}},["search-code"]={16898734065,{256,256},{257,514}},["square-parking-off"]={16898736237,{256,256},{0,257}},["notebook-text"]={16898730298,{256,256},{257,0}},["arrow-right-to-line"]={16898614275,{256,256},{0,257}},["ticket-minus"]={16898788660,{256,256},{514,257}},["test-tube-diagonal"]={16898788248,{256,256},{514,514}},["rows-4"]={16898733534,{256,256},{0,0}},["pencil-line"]={16898731419,{256,256},{0,514}},["door-open"]={16898669433,{256,256},{514,257}},["arrow-down-circle"]={16898613869,{256,256},{514,0}},["pen-line"]={16898731419,{256,256},{257,0}},file={16898670620,{256,256},{0,514}},["git-compare"]={16898672316,{256,256},{514,257}},["pocket-knife"]={16898732061,{256,256},{257,257}},["book-copy"]={16898616080,{256,256},{0,257}},["panel-left-inactive"]={16898730821,{256,256},{514,514}},["car-front"]={16898617249,{256,256},{257,0}},["align-start-horizontal"]={16898613509,{256,256},{257,0}},["reply-all"]={16898733317,{256,256},{257,0}},["cloud-moon-rain"]={16898618763,{256,256},{257,514}},["clipboard-type"]={16898618392,{256,256},{514,0}},["contact-2"]={16898619347,{256,256},{257,257}},["list-todo"]={16898674572,{256,256},{514,257}},tablets={16898788033,{256,256},{257,0}},["pie-chart"]={16898731819,{256,256},{0,0}},["list-start"]={16898674572,{256,256},{0,514}},milestone={16898728659,{256,256},{0,514}},["a-large-small"]={16898612629,{256,256},{0,257}},ship={16898734664,{256,256},{514,0}},["percent-circle"]={16898731539,{256,256},{0,0}},radiation={16898732504,{256,256},{514,514}},["code-2"]={16898619015,{256,256},{0,257}},["tablet-smartphone"]={16898787819,{256,256},{514,514}},["phone-forwarded"]={16898731539,{256,256},{514,257}},["gallery-vertical"]={16898672004,{256,256},{514,514}},["arrow-right-from-line"]={16898614166,{256,256},{514,514}},webcam={16898790996,{256,256},{0,0}},["square-power"]={16898736398,{256,256},{257,0}},["circle-help"]={16898617944,{256,256},{0,0}},["bring-to-front"]={16898616757,{256,256},{257,514}},archive={16898613699,{256,256},{257,514}},figma={16898669897,{256,256},{514,514}},school={16898733817,{256,256},{514,257}},download={16898669562,{256,256},{0,0}},piano={16898731683,{256,256},{0,514}},["line-chart"]={16898674482,{256,256},{0,0}},folders={16898671684,{256,256},{0,257}},["mail-warning"]={16898675156,{256,256},{514,257}},vault={16898790259,{256,256},{514,514}},["pause-circle"]={16898731301,{256,256},{0,514}},["mic-2"]={16898728402,{256,256},{514,514}},["chevrons-left-right"]={16898617626,{256,256},{0,257}},redo={16898733036,{256,256},{514,257}},["file-lock"]={16898670241,{256,256},{257,0}},radar={16898732504,{256,256},{257,514}},["circle-fading-plus"]={16898617884,{256,256},{257,514}},workflow={16898791187,{256,256},{514,0}},["undo-dot"]={16898789303,{256,256},{514,514}},target={16898788248,{256,256},{257,0}},["corner-left-down"]={16898668288,{256,256},{514,0}},["indent-increase"]={16898673523,{256,256},{0,0}},drama={16898669562,{256,256},{0,257}},["arrow-down-up"]={16898614020,{256,256},{514,257}},baseline={16898615240,{256,256},{0,0}},martini={16898675359,{256,256},{514,257}},contrast={16898619347,{256,256},{514,514}},["shield-ban"]={16898734564,{256,256},{257,0}},syringe={16898787819,{256,256},{0,0}},["chevron-left-circle"]={16898617509,{256,256},{0,0}},["book-check"]={16898616080,{256,256},{257,0}},["nut-off"]={16898730298,{256,256},{0,514}},["book-lock"]={16898616322,{256,256},{0,0}},["panel-right-inactive"]={16898731024,{256,256},{257,257}},["briefcase-medical"]={16898616757,{256,256},{0,514}},bookmark={16898616650,{256,256},{0,0}},["heading-5"]={16898673115,{256,256},{0,0}},["align-vertical-justify-end"]={16898613509,{256,256},{257,514}},["hop-off"]={16898673271,{256,256},{514,514}},warehouse={16898790791,{256,256},{257,257}},["plus-square"]={16898732061,{256,256},{0,257}},["drafting-compass"]={16898669562,{256,256},{257,0}},["save-all"]={16898733674,{256,256},{257,0}},["plus-circle"]={16898732061,{256,256},{257,0}},["square-sigma"]={16898736398,{256,256},{257,257}},["clipboard-signature"]={16898618392,{256,256},{0,257}},["fold-horizontal"]={16898671019,{256,256},{514,257}},["notepad-text-dashed"]={16898730298,{256,256},{514,0}},["glass-water"]={16898672599,{256,256},{0,0}},["book-headphones"]={16898616080,{256,256},{0,514}},["credit-card"]={16898668482,{256,256},{0,257}},["message-circle"]={16898675863,{256,256},{0,0}},["square-pilcrow"]={16898736237,{256,256},{257,514}},radical={16898732665,{256,256},{0,0}},["tally-3"]={16898788033,{256,256},{514,257}},["panel-bottom-open"]={16898730821,{256,256},{257,257}},["kanban-square-dashed"]={16898673616,{256,256},{514,0}},["book-audio"]={16898616080,{256,256},{0,0}},["file-search-2"]={16898670367,{256,256},{257,257}},["receipt-russian-ruble"]={16898732855,{256,256},{0,514}},["square-arrow-up-left"]={16898735664,{256,256},{0,257}},["locate-fixed"]={16898674684,{256,256},{0,514}},["clock-9"]={16898618583,{256,256},{514,514}},pen={16898731419,{256,256},{257,257}},["navigation-2"]={16898730065,{256,256},{0,257}},["candy-cane"]={16898617146,{256,256},{257,257}},["book-open"]={16898616322,{256,256},{0,514}},["user-check-2"]={16898789644,{256,256},{0,514}},["gamepad-2"]={16898672166,{256,256},{0,0}},["badge-info"]={16898614945,{256,256},{0,514}},wheat={16898790996,{256,256},{0,514}},["roller-coaster"]={16898733317,{256,256},{257,514}},["arrow-down-right-square"]={16898614020,{256,256},{257,0}},["shield-minus"]={16898734564,{256,256},{0,514}},thermometer={16898788660,{256,256},{0,257}},dessert={16898668755,{256,256},{257,514}},eclipse={16898669689,{256,256},{0,514}},church={16898617705,{256,256},{0,0}},combine={16898619182,{256,256},{0,514}},cylinder={16898668755,{256,256},{0,257}},["badge-japanese-yen"]={16898614945,{256,256},{514,257}},["calendar-plus-2"]={16898617053,{256,256},{514,0}},["receipt-text"]={16898732855,{256,256},{257,514}},film={16898670620,{256,256},{257,514}},["book-down"]={16898616080,{256,256},{257,257}},asterisk={16898614574,{256,256},{514,257}},cable={16898616879,{256,256},{514,514}},["file-output"]={16898670241,{256,256},{0,514}},["disc-album"]={16898669271,{256,256},{514,0}},["percent-square"]={16898731539,{256,256},{0,257}},["arrow-down-0-1"]={16898613869,{256,256},{0,0}},captions={16898617249,{256,256},{0,0}},diameter={16898668755,{256,256},{514,514}},bone={16898615799,{256,256},{257,514}},["umbrella-off"]={16898789303,{256,256},{257,257}},["badge-alert"]={16898614755,{256,256},{257,514}},flashlight={16898670919,{256,256},{257,257}},["folder-pen"]={16898671463,{256,256},{0,0}},cross={16898668482,{256,256},{0,514}},["badge-dollar-sign"]={16898614945,{256,256},{257,0}},["ice-cream-bowl"]={16898673358,{256,256},{0,514}},worm={16898791187,{256,256},{257,257}},["square-arrow-down-left"]={16898735593,{256,256},{0,257}},["share-2"]={16898734421,{256,256},{0,514}},["circle-arrow-out-down-right"]={16898617705,{256,256},{257,514}},["ear-off"]={16898669689,{256,256},{257,0}},wifi={16898790996,{256,256},{514,514}},["message-square-off"]={16898675863,{256,256},{257,514}},["tv-2"]={16898789153,{256,256},{514,514}},fish={16898670775,{256,256},{0,514}},sliders={16898735040,{256,256},{257,257}},["stretch-horizontal"]={16898736967,{256,256},{0,0}},currency={16898668755,{256,256},{257,0}},coffee={16898619015,{256,256},{257,514}},["message-circle-reply"]={16898675752,{256,256},{514,257}},route={16898733415,{256,256},{0,514}},["triangle-right"]={16898789153,{256,256},{514,0}},["folder-clock"]={16898671139,{256,256},{257,0}},["circle-off"]={16898617944,{256,256},{0,257}},["message-square-plus"]={16898675863,{256,256},{514,514}},type={16898789303,{256,256},{514,0}},webhook={16898790996,{256,256},{0,257}},["candlestick-chart"]={16898617146,{256,256},{514,0}},phone={16898731683,{256,256},{0,257}},["package-2"]={16898730417,{256,256},{0,514}},["chevrons-left"]={16898617626,{256,256},{514,0}},["pointer-off"]={16898732061,{256,256},{257,514}},turtle={16898789153,{256,256},{257,514}},camera={16898617146,{256,256},{0,257}},["thermometer-snowflake"]={16898788660,{256,256},{0,0}},clipboard={16898618392,{256,256},{0,514}},["send-horizontal"]={16898734242,{256,256},{0,257}},["bluetooth-searching"]={16898615799,{256,256},{0,257}},["arrow-up-to-line"]={16898614574,{256,256},{257,0}},["wrap-text"]={16898791187,{256,256},{0,514}},["file-check-2"]={16898670072,{256,256},{0,0}},["badge-percent"]={16898614945,{256,256},{514,514}},shuffle={16898734792,{256,256},{514,0}},refrigerator={16898733146,{256,256},{0,257}},["rows-3"]={16898733415,{256,256},{514,514}},sigma={16898734792,{256,256},{0,514}},["milk-off"]={16898728659,{256,256},{514,257}},["file-check"]={16898670072,{256,256},{257,0}},["pin-off"]={16898731819,{256,256},{0,514}},["clock-1"]={16898618392,{256,256},{514,257}},["file-heart"]={16898670171,{256,256},{257,0}},beaker={16898615240,{256,256},{514,514}},space={16898735175,{256,256},{0,514}},users={16898790259,{256,256},{514,0}},["shield-question"]={16898734564,{256,256},{514,514}},["arrow-up-circle"]={16898614275,{256,256},{257,514}},["corner-up-left"]={16898668288,{256,256},{257,514}},["clock-6"]={16898618583,{256,256},{0,514}},["layout-dashboard"]={16898674182,{256,256},{0,257}},["key-round"]={16898673616,{256,256},{514,257}},headphones={16898673115,{256,256},{514,0}},tv={16898789303,{256,256},{0,0}},["brain-circuit"]={16898616757,{256,256},{0,0}},["bar-chart-horizontal-big"]={16898615143,{256,256},{0,514}},rss={16898733534,{256,256},{0,257}},["file-stack"]={16898670469,{256,256},{0,0}},["at-sign"]={16898614574,{256,256},{257,514}},code={16898619015,{256,256},{257,257}},["calendar-minus"]={16898617053,{256,256},{257,0}},music={16898730065,{256,256},{0,0}},handshake={16898672829,{256,256},{514,257}},["graduation-cap"]={16898672599,{256,256},{257,514}},tornado={16898788789,{256,256},{514,514}},["copy-plus"]={16898619423,{256,256},{257,257}},stamp={16898736597,{256,256},{257,514}},cherry={16898617411,{256,256},{514,0}},shrink={16898734792,{256,256},{257,0}},["circle-arrow-out-up-right"]={16898617803,{256,256},{0,0}},meh={16898675673,{256,256},{514,0}},["search-check"]={16898734065,{256,256},{514,257}},crop={16898668482,{256,256},{257,257}},["columns-2"]={16898619182,{256,256},{257,0}},["mouse-pointer-square"]={16898729337,{256,256},{257,514}},["indent-decrease"]={16898673447,{256,256},{514,514}},["align-center-vertical"]={16898613044,{256,256},{257,257}},["wand-2"]={16898790791,{256,256},{257,0}},anvil={16898613699,{256,256},{0,0}},["align-start-vertical"]={16898613509,{256,256},{0,257}},["cloud-fog"]={16898618763,{256,256},{257,257}},accessibility={16898612629,{256,256},{514,0}},layers={16898674182,{256,256},{257,0}},["percent-diamond"]={16898731539,{256,256},{257,0}},["package-check"]={16898730417,{256,256},{514,257}},["chevron-first"]={16898617411,{256,256},{257,514}},pencil={16898731419,{256,256},{257,514}},["database-backup"]={16898668755,{256,256},{514,0}},["list-x"]={16898674684,{256,256},{0,0}},shapes={16898734421,{256,256},{257,257}},["move-down"]={16898729572,{256,256},{514,257}},["corner-up-right"]={16898668288,{256,256},{514,514}},computer={16898619347,{256,256},{0,0}},pin={16898731819,{256,256},{514,257}},["phone-off"]={16898731683,{256,256},{0,0}},["clipboard-x"]={16898618392,{256,256},{257,257}},fullscreen={16898672004,{256,256},{0,257}},["align-horizontal-distribute-start"]={16898613353,{256,256},{257,0}},["redo-dot"]={16898733036,{256,256},{0,514}},["cloud-moon"]={16898618763,{256,256},{514,514}},["stretch-vertical"]={16898736967,{256,256},{257,0}},["message-square-warning"]={16898728402,{256,256},{257,257}},["file-plus"]={16898670367,{256,256},{257,0}},["git-pull-request-arrow"]={16898672450,{256,256},{257,0}},guitar={16898672700,{256,256},{514,257}},tangent={16898788248,{256,256},{0,0}},["bell-dot"]={16898615374,{256,256},{514,514}},["panel-bottom"]={16898730821,{256,256},{0,514}},["flame-kindling"]={16898670919,{256,256},{257,0}},["table-2"]={16898787819,{256,256},{257,0}},["align-horizontal-space-around"]={16898613353,{256,256},{0,514}},server={16898734421,{256,256},{257,0}},["briefcase-business"]={16898616757,{256,256},{257,257}},diamond={16898669042,{256,256},{257,0}},blinds={16898615570,{256,256},{257,514}},weight={16898790996,{256,256},{514,0}},candy={16898617146,{256,256},{514,257}},["volume-1"]={16898790615,{256,256},{0,0}},["table-properties"]={16898787819,{256,256},{0,514}},["git-fork"]={16898672316,{256,256},{257,514}},recycle={16898733036,{256,256},{514,0}},["mountain-snow"]={16898729337,{256,256},{0,257}},luggage={16898674825,{256,256},{514,257}},["divide-square"]={16898669271,{256,256},{514,257}},["folder-minus"]={16898671263,{256,256},{0,514}},["phone-outgoing"]={16898731683,{256,256},{257,0}},["smartphone-charging"]={16898735040,{256,256},{0,514}},banknote={16898615143,{256,256},{0,0}},["train-track"]={16898789012,{256,256},{0,0}},["folder-up"]={16898671463,{256,256},{514,514}},["circle-percent"]={16898617944,{256,256},{514,257}},["bell-plus"]={16898615428,{256,256},{514,0}},fan={16898669897,{256,256},{514,0}},["disc-2"]={16898669271,{256,256},{257,0}},["git-pull-request-draft"]={16898672450,{256,256},{0,514}},coins={16898619182,{256,256},{0,0}},["square-divide"]={16898736072,{256,256},{0,0}},scroll={16898734065,{256,256},{0,514}},["circle-arrow-right"]={16898617803,{256,256},{257,0}},["candy-off"]={16898617146,{256,256},{0,514}},["square-pi"]={16898736237,{256,256},{514,257}},["arrow-left-right"]={16898614166,{256,256},{514,0}},["lightbulb-off"]={16898674337,{256,256},{257,514}},["panels-top-left"]={16898731166,{256,256},{0,514}},["move-up-right"]={16898729752,{256,256},{0,257}},["message-square-share"]={16898728402,{256,256},{0,257}},annoyed={16898613613,{256,256},{257,514}},["test-tube"]={16898788479,{256,256},{0,0}},["user-circle"]={16898789644,{256,256},{514,514}},["cooking-pot"]={16898619423,{256,256},{257,0}},["case-lower"]={16898617249,{256,256},{514,257}},["alarm-clock-minus"]={16898612819,{256,256},{257,0}},["square-user"]={16898736597,{256,256},{0,257}},square={16898736597,{256,256},{257,257}},["mail-open"]={16898675156,{256,256},{0,257}},["square-function"]={16898736072,{256,256},{514,0}},["arrow-up-left-from-circle"]={16898614410,{256,256},{0,257}},variable={16898790259,{256,256},{257,514}},["arrow-up-right-square"]={16898614410,{256,256},{257,514}},["badge-indian-rupee"]={16898614945,{256,256},{257,257}}}}
end

-- src\modules\presets
local v47 = Instance.new('ModuleScript', v55)
v47.Name = "presets"
Links["@self/modules/presets"] = v47

Modules[v47] = function(script, require)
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
        theme = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
        notification = TweenInfo.new(0.27, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
        searchHighlight = TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
        snap = TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
    }
end

-- src\modules\resizeLayout
local v48 = Instance.new('ModuleScript', v55)
v48.Name = "resizeLayout"
Links["@self/modules/resizeLayout"] = v48

Modules[v48] = function(script, require)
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
local v49 = Instance.new('ModuleScript', v55)
v49.Name = "scrollbar"
Links["@self/modules/scrollbar"] = v49

Modules[v49] = function(script, require)
    local creator = require("@self/modules/creator")
    local tween = require("@self/modules/tween")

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
local v50 = Instance.new('ModuleScript', v55)
v50.Name = "searchIndex"
Links["@self/modules/searchIndex"] = v50

Modules[v50] = function(script, require)
    local vindex = require("@self/modules/vindex")
    local searchIndex = {}

    function searchIndex.used(window, name, flag)
        window.usageClock = (window.usageClock or 0) + 1

        if flag then
            window.verbUsage = window.verbUsage or {}
            window.verbUsage[name] = window.verbUsage[name] or {}
            window.verbUsage[name][flag] = window.usageClock
        else
            window.usage = window.usage or {}
            window.usage[name] = window.usageClock
        end
    end

    function searchIndex.submit(window, input, keys, finished)
        input = vindex.query(input)
        local command = vindex.parse(input, true)

        if not command then
            return
        end

        local verb, flag = command.verb, command.flag
        local options = window.library.options

        if flag then
            local target = flag:lower()
            if verb == "reset" and (target == "size" or target == "position") then
                flag = target
            else
                local option = vindex.resolve(options, window, flag)
                flag = option and option.flag
            end
        end

        local function done(ok, message, silent)
            if window.destroyed then
                return
            end

            if ok and flag and verb ~= "delete" then
                searchIndex.used(window, verb, flag)
            end

            finished(ok, message, verb, input, silent)
        end

        local ok, message, silent = vindex.execute(command, options, window, keys, done)
        if ok ~= nil then
            done(ok, message, silent)
        end
    end

    local function verbRank(verb, query)
        if verb:sub(1, #query) == query then
            return 3
        end
    end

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

    local function score(option, query, flagsOnly)
        local title, flag = flagsOnly and "" or option.name:lower(), option.flag:lower()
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

    local function searchable(option, window)
        return option.window == window and option.tab ~= nil and option.root ~= nil
    end

    function searchIndex.getResults(library, window, input, flagsOnly, verb)
        local query = input:lower():match("^%s*(.-)%s*$")
        local history, matches, saved = {}, {}, {}
        local usage = window.usage or {}
        local verbUsage = verb and window.verbUsage and window.verbUsage[verb] or {}

        for index, flag in library.searchHistory do
            saved[flag] = -index
        end

        local function add(option, rank, recent)
            if rank then
                table.insert(matches, { option = option, rank = rank, recent = recent })
            end
        end

        for key, option in library.options do
            if not searchable(option, window) then
                continue
            end

            local flag = option.flag:lower()
            if verb == "reset" and (flag == "size" or flag == "position") then
                continue
            end

            if verb == "delete" and flag:sub(1, #vindex.rememberPrefix) == vindex.rememberPrefix then
                continue
            end

            local rank = query == "" and 0 or score(option, query, flagsOnly)
            local recent = if flagsOnly then verbUsage[option.flag] else usage[option] or saved[key]

            add(option, rank, recent)
        end

        if verb == "reset" then
            for _, name in { "size", "position" } do
                local target = { name = name, flag = name, target = true }
                local rank = score(target, query, true)

                add(target, rank or 5, rank and verbUsage[name])
            end
        elseif window.vindexCommands and not flagsOnly and query ~= "" then
            for name, description in vindex.verbs do
                local rank = verbRank(name, query)
                if rank then
                    add({ name = name, flag = name, verb = name, description = description }, rank)
                end
            end
        end

        table.sort(matches, function(a, b)
            if (a.option.verb ~= nil) ~= (b.option.verb ~= nil) then
                return a.option.verb ~= nil
            end

            if a.recent ~= b.recent then
                return (a.recent or -math.huge) > (b.recent or -math.huge)
            end

            if a.rank ~= b.rank then
                return a.rank < b.rank
            end

            local left, right = a.option.name:lower(), b.option.name:lower()
            return left < right or (left == right and a.option.flag < b.option.flag)
        end)

        local results = {}
        local limit = query == "" and 6 or 20

        for _, match in matches do
            if query == "" and match.recent then
                if #history < 10 then
                    table.insert(history, match.option)
                    continue
                end

                if flagsOnly then
                    continue
                end
            end

            if #results < limit or match.option.verb or match.option.target then
                table.insert(results, match.option)
            end
        end

        return history, results
    end

    function searchIndex.suggestions(library, window, command, keys)
        local results = {}
        if command.error then
            return results, command.error
        end

        if command.value and (command.verb == "set" or command.value ~= "") then
            if command.verb ~= "set" then
                return results, "Expected a single flag"
            end

            local option = vindex.resolve(library.options, window, command.flag)
            if not option then
                return results, "No matching flag"
            end

            local hint, values = vindex.suggest(option, command.value, keys)
            return values, hint
        end

        local exact = vindex.resolve(library.options, window, command.flag)
        local target = command.flag:lower()
        local resetWindow = command.verb == "reset" and (target == "size" or target == "position")

        if exact and not resetWindow then
            local protected = command.verb == "delete" and target:sub(1, #vindex.rememberPrefix) == vindex.rememberPrefix
            if not searchable(exact, window) or protected then
                return {}, "Press Enter to continue"
            end
        end

        local history, flags = searchIndex.getResults(library, window, command.flag, true, command.verb)
        local first = history[1] or flags[1]

        if not first or (first.target and not score(first, target, true)) then
            return flags, "No matching flag"
        end

        return flags, nil, history
    end

    function searchIndex.groups(library, window, input, command, keys)
        local query = command and command.flag or input
        local groupName = query:match("%S") and "results" or "suggested"
        local history, results, hint

        if command then
            results, hint, history = searchIndex.suggestions(library, window, command, keys)
            if command.verb == "set" and command.value then
                groupName = "value"
            end
        else
            history, results = searchIndex.getResults(library, window, query, false)
        end

        return history or {}, results, groupName, hint
    end

    -- Return the text to insert or execute. A nil result leaves the query untouched.
    function searchIndex.pick(library, window, input, selected, tab, clicked)
        input = vindex.query(input)
        if input == "" and tab then
            return nil
        end

        local command = window.vindexCommands and vindex.parse(input, true)
        if selected and selected.verb then
            local verb = selected.verb
            if vindex.actions[verb] then
                return verb, not tab
            end

            return verb .. " ", false
        end

        if not command then
            return nil
        end

        local verb = command.verb
        if command.error or vindex.actions[verb] then
            if not tab then
                return input, true
            end

            return nil
        end

        if command.value and (verb == "set" or command.value ~= "") then
            if selected and selected.suggestion then
                return input:sub(1, #input - #selected.prefix) .. selected.flag, not tab
            end

            if
                not tab
                and (verb ~= "set" or (command.value ~= "" and vindex.resolve(library.options, window, command.flag)))
            then
                return input, true
            end

            return nil
        end

        if command.flag == "" and not input:match("%s$") then
            return verb .. " ", false
        end

        if not selected and command.flag ~= "" then
            selected = vindex.resolve(library.options, window, command.flag)
        elseif selected and selected.target and not clicked and not score(selected, command.flag:lower(), true) then
            return nil
        end

        if not selected then
            return nil
        end

        local line = verb .. " " .. vindex.quote(selected.flag)
        if verb == "set" then
            return line .. " ", false
        end

        return line, not tab
    end

    function searchIndex.complete(entries, selected, input, formatFlag)
        local option = entries[selected]
        if not option then
            return ""
        end

        if not formatFlag and not option.suggestion then
            input = vindex.query(input)
        end

        if input == "" and not option.suggestion then
            return ""
        end

        local flag = formatFlag and formatFlag(option.flag) or option.flag
        if flag:sub(1, #input) == input then
            return flag:sub(#input + 1)
        end

        if not formatFlag and option.name:sub(1, #input) == input then
            return option.name:sub(#input + 1)
        end

        return ""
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
local v51 = Instance.new('ModuleScript', v55)
v51.Name = "snapLayout"
Links["@self/modules/snapLayout"] = v51

Modules[v51] = function(script, require)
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
local v52 = Instance.new('ModuleScript', v55)
v52.Name = "tween"
Links["@self/modules/tween"] = v52

Modules[v52] = function(script, require)
    local tweenService = game:GetService("TweenService")
    local presets = require("@self/modules/presets")

    local tween = {}

    function tween.play(target, properties, preset)
        local animation = tweenService:Create(target, presets[preset], properties)
        animation:Play()
        return animation
    end

    return tween
end

-- src\modules\vindex
local v53 = Instance.new('ModuleScript', v55)
v53.Name = "vindex"
Links["@self/modules/vindex"] = v53

Modules[v53] = function(script, require)
    local vindex = {}
    vindex.verbs = {
        set = "Change a control value",
        get = "Read a control value",
        reset = "Restore a default value, size or position",
        delete = "Remove a control for this session",
        hide = "Hide the window",
        maximize = "Maximize or restore the window",
        close = "Destroy the window",
    }

    vindex.actions = { hide = true, maximize = true, close = true }
    vindex.rememberPrefix = "dont_ask_again."
    vindex.propertySeparator = ":"

    function vindex.validateFlag(flag)
        if flag:find(vindex.propertySeparator, 1, true) then
            return false, ('Option flag "%s" cannot contain ":" (reserved for flag:property)'):format(flag)
        end

        return true
    end

    local function preference(window, flag, key, value)
        local library = window.library
        local option = {
            flag = flag,
            storageKey = key,
            name = flag,
            window = window,
            value = value,
            defaultValue = false,
            save = true,
            vindexKind = "toggle",
        }

        function option:setValue(nextValue, notify)
            if type(nextValue) ~= "boolean" then
                return false
            end

            if self.value ~= nextValue then
                self.value = nextValue
                if notify ~= false and library.options[key] == self then
                    library:_notifyOptionChanged(key, self)
                end
            end

            return true
        end

        return option
    end

    function vindex.registerConfirmation(window, flag, toggle)
        local options = window.library.options
        local previous = window.confirmFlags[flag]
        local existing = options[flag]

        if not previous and existing and existing.window == window and existing.vindexKind == "toggle" then
            previous = existing
        end

        local key, suffix = previous and (previous.storageKey or flag) or flag, 1
        while not previous and options[key] do
            suffix += 1
            key = flag .. "." .. suffix
        end

        local option = toggle or previous or preference(window, flag, key, false)
        option.storageKey = key
        option.defaultValue = false
        option.save = true
        options[key] = option
        window.confirmFlags[flag] = option

        if toggle and previous and previous.value ~= toggle.value then
            toggle:setValue(previous.value, true)
        end

        return option
    end

    function vindex.detachConfirmation(window, toggle)
        local flag, key = toggle.flag, toggle.storageKey
        local option = preference(window, flag, key, toggle.value)

        window.library.options[key] = option
        window.confirmFlags[flag] = option
    end

    function vindex.copy(value)
        if type(value) ~= "table" then
            return value
        end

        local result = {}
        for key, item in value do
            result[key] = vindex.copy(item)
        end

        return result
    end

    local booleans = { ["true"] = true, ["false"] = false, on = true, off = false }

    function vindex.quote(value)
        if value == "" or value:find('[%s,"]') then
            return '"' .. value:gsub('"', '""') .. '"'
        end

        return value
    end

    -- Read a flag or dropdown label. A doubled quote inside a quoted token is literal.
    local function token(input)
        if input:sub(1, 1) ~= '"' then
            local value, rest = input:match("^([^%s,]*)(.*)$")
            return value, rest, true
        end

        local parts, start = {}, 2
        while true do
            local stop = input:find('"', start, true)
            if not stop then
                table.insert(parts, input:sub(start))
                return table.concat(parts), "", false
            end

            table.insert(parts, input:sub(start, stop - 1))
            if input:sub(stop + 1, stop + 1) ~= '"' then
                return table.concat(parts), input:sub(stop + 1), true
            end

            table.insert(parts, '"')
            start = stop + 2
        end
    end

    function vindex.clean(input)
        return (input:gsub("[\n\r\t]", ""))
    end

    function vindex.query(input)
        return (vindex.clean(input):gsub("^%s+", ""))
    end

    function vindex.parse(input, submitting)
        input = vindex.query(input)
        local verb, space, tail = input:match("^(%S+)(%s*)(.*)$")
        verb = verb and verb:lower()

        if not vindex.verbs[verb] then
            return nil
        end

        if vindex.actions[verb] then
            return { verb = verb, raw = tail, error = tail ~= "" and verb .. " takes no arguments." or nil }
        elseif space == "" and not submitting then
            -- Keep a bare verb in the suggestion list until the user submits it.
            return nil
        end

        local flag, rest, closed = token(tail)
        local command = { verb = verb, flag = flag, raw = tail }

        if not closed then
            command.error = "Close the quoted flag."
        elseif rest:match("^%s") then
            command.value = rest:match("^%s+(.*)$")
        elseif rest ~= "" then
            command.error = "Expected a space after the flag."
        end

        return command
    end

    function vindex.resolve(options, window, flag)
        local exact = (window.confirmFlags and window.confirmFlags[flag]) or options[flag]
        if exact and exact.window == window then
            return exact
        end

        local found
        for _, option in options do
            local name = option.flag
            if option.window == window and name:lower() == flag:lower() then
                if found then
                    return nil, "Ambiguous flag. Use the exact capitalization."
                end

                found = option
            end
        end

        return found
    end

    local function nearby(options, window, flag)
        local best, distance
        -- Bound edit-distance work for long pasted flags.
        local query = flag:lower():sub(1, 64)

        for _, option in options do
            local name = option.flag
            if option.window ~= window or not option.tab or not option.root then
                continue
            end

            local candidate = name:lower():sub(1, 64)
            local row = {}

            for i = 0, #query do
                row[i] = i
            end

            for i = 1, #candidate do
                local previous = row[0]
                row[0] = i

                for j = 1, #query do
                    local cost = candidate:byte(i) == query:byte(j) and 0 or 1
                    local old = row[j]

                    row[j] = math.min(old + 1, row[j - 1] + 1, previous + cost)
                    previous = old
                end
            end

            local score = row[#query]
            if not distance or score < distance or (score == distance and name < best) then
                best, distance = name, score
            end
        end

        if best and distance <= math.max(2, #query / 2) then
            return " Did you mean " .. vindex.quote(best) .. "?"
        end

        return ""
    end

    local function dropdownValue(option, raw)
        local indices = {}
        while true do
            local label, rest, closed = token(raw)
            if not closed or (rest ~= "" and not rest:match("^%s*,%s*")) then
                return nil, "Quote option names containing spaces."
            end

            local index = table.find(option.options, label)
            if not index then
                for i, name in option.options do
                    if type(name) == "string" and name:lower() == label:lower() then
                        index = i
                        break
                    end
                end
            end

            if not index then
                return nil, "Unknown option: " .. vindex.quote(label)
            end

            table.insert(indices, index)
            if rest == "" then
                return option.multi and indices or index
            end

            if not option.multi then
                return nil, "Choose one option."
            end

            raw = rest:match("^%s*,%s*(.*)$")
            if raw == "" then
                return nil, "Expected an option after the comma."
            end
        end
    end

    local function convert(option, raw, keys)
        local kind = option.vindexKind
        if kind == "input" then
            if raw == '""' then
                return ""
            end

            return raw
        end

        raw = raw:match("^(.-)%s*$")
        if kind == "toggle" then
            return booleans[raw:lower()], "Expected true, false, on or off."
        elseif kind == "slider" then
            local number = tonumber(raw)
            if number and math.abs(number) < math.huge then
                return number
            end

            return nil, "Expected a finite number."
        elseif kind == "dropdown" then
            return dropdownValue(option, raw)
        elseif kind == "colorPicker" then
            return raw:match("^#?%x%x%x%x%x%x$"), "Expected #RRGGBB or RRGGBB."
        elseif kind == "keybind" then
            return keys[raw:lower()], "Unknown Enum.KeyCode: " .. raw
        end

        return nil, "Unsupported control."
    end

    local function display(option)
        local value = option.value
        if option.vindexKind == "dropdown" then
            if not option.multi then
                return vindex.quote(tostring(option.options[value]))
            end

            local labels = {}
            for _, index in value do
                table.insert(labels, vindex.quote(tostring(option.options[index])))
            end

            return #labels > 0 and table.concat(labels, ", ") or "(none)"
        elseif option.vindexKind == "colorPicker" then
            return "#" .. value:ToHex():upper()
        elseif option.vindexKind == "keybind" then
            return value.Name
        elseif value == "" then
            return '""'
        end

        return tostring(value)
    end

    local function dropdownPrefix(option, raw)
        while option.multi do
            local _, rest = token(raw)
            local nextValue = rest:match("^%s*,%s*(.*)$")

            if not nextValue then
                break
            end

            raw = nextValue
        end

        return raw
    end

    function vindex.suggest(option, raw, keys)
        local kind = option.vindexKind
        local matches = {}
        local current, default = option.value, option.defaultValue

        if kind == "dropdown" then
            raw = dropdownPrefix(option, raw)
        end

        local prefix = raw:lower()
        local function add(name, selected, isDefault)
            local lower = name:lower()
            if lower:sub(1, #prefix) ~= prefix then
                return
            end

            local row = {
                name = name,
                flag = name,
                suggestion = true,
                prefix = raw,
                current = selected,
                description = isDefault and "default" or selected and "selected" or nil,
            }

            if prefix ~= "" and lower == prefix then
                table.insert(matches, 1, row)
            else
                table.insert(matches, row)
            end
        end

        if kind == "toggle" then
            add("true", current == true, default == true)
            add("false", current == false, default == false)
        elseif kind == "slider" then
            return ("%g–%g, current %g"):format(option.min, option.max, option.value + 0), {}, raw
        elseif kind == "dropdown" then
            local function contains(value, index)
                if option.multi then
                    return type(value) == "table" and table.find(value, index) ~= nil
                end

                return value == index
            end

            for index, label in option.options do
                if type(label) == "string" then
                    add(vindex.quote(label), contains(current, index), contains(default, index))
                end
            end
        elseif kind == "keybind" then
            local sorted = {}
            for _, key in keys do
                table.insert(sorted, key)
            end

            table.sort(sorted, function(a, b)
                return a.Name < b.Name
            end)

            for _, key in sorted do
                add(key.Name, key == current, key == default)
            end
        elseif kind == "input" then
            return 'Text · use "" to clear', {}, raw
        elseif kind == "colorPicker" then
            local color = display(option)
            local hint = "Hex · #RRGGBB · current " .. color

            if color:sub(1, #raw) == raw then
                add(color, true, default ~= nil and "#" .. default:ToHex():upper() == color)
            end

            return hint, matches, raw
        end

        local hint
        if kind == "keybind" then
            hint = "Key name · current " .. (current and display(option) or "(none)")
        elseif option.multi then
            hint = "Separate options with commas"
        elseif #matches == 0 then
            hint = "No matching values"
        end

        return hint, matches, raw
    end

    function vindex.confirmAction(window, option, finished)
        local function run()
            if not option then
                window:close()
                return true, "Window closed.", true
            elseif window:_deleteOption(option) then
                return true, "Deleted " .. option.flag .. " for this session."
            end

            return false, "The control is no longer available."
        end

        local flag = option and vindex.rememberPrefix .. "delete"
        local remember = flag and window.confirmFlags and window.confirmFlags[flag]

        if remember and remember.value then
            return run()
        end

        local accepted = window:dialog({
            title = option and "Delete " .. option.flag .. "?" or "Are you sure you want to close this window?",
            description = option
                    and "This deletes the control for this session only. Code holding a reference to it may fail."
                or "This destroys the window and its controls.",
            rememberFlag = flag,
            onYes = function()
                local ok, message, silent = run()
                if finished then
                    finished(ok, message, silent)
                end
            end,
        })

        if not accepted then
            return false, "Could not open confirmation."
        end

        return nil
    end

    function vindex.execute(command, options, window, keys, finished)
        if command.error then
            return false, command.error
        end

        local verb = command.verb
        if verb == "hide" then
            window:setVisibility(false)
            return true, "Window hidden.", true
        elseif verb == "maximize" then
            if window:toggleMaximize() == false then
                return false, "Could not change the window size."
            end

            return true, "Window size changed."
        elseif verb == "close" then
            return vindex.confirmAction(window, nil, finished)
        end

        if command.flag == "" then
            local usage = verb .. " <flag>" .. (verb == "set" and " <value>" or "")
            return false, "Expected a flag. Usage: " .. usage
        end

        if verb ~= "set" and command.value and command.value ~= "" then
            return false, verb .. " takes only a flag."
        end

        local target = command.flag:lower()
        if verb == "reset" and (target == "size" or target == "position") then
            local applied
            if target == "size" then
                applied = window:setSize()
            else
                applied = window:resetPosition()
            end

            if applied == false then
                return false, "Could not reset window " .. target .. "."
            end

            return true, "Reset window " .. target .. "."
        end

        local option, reason = vindex.resolve(options, window, command.flag)
        if not option then
            return false, reason or "Unknown flag: " .. command.flag .. "." .. nearby(options, window, command.flag)
        end

        local value, warning
        if command.verb == "set" then
            if not command.value or command.value == "" then
                return false, "Expected a value for " .. option.flag .. "."
            end

            value, reason = convert(option, command.value, keys)
            if value == nil then
                return false, reason
            end

            if option.vindexKind == "slider" and (value < option.min or value > option.max) then
                warning = (" (outside %g to %g, clamped)"):format(option.min, option.max)
            end
        elseif verb == "reset" then
            if option.defaultValue == nil then
                return false, "No default recorded for " .. option.flag .. "."
            end

            value = vindex.copy(option.defaultValue)
        elseif verb == "delete" then
            if option.flag:lower():sub(1, #vindex.rememberPrefix) == vindex.rememberPrefix then
                return false, "Cannot delete a confirmation flag."
            end

            return vindex.confirmAction(window, option, finished)
        elseif command.verb ~= "get" then
            return false, "Unknown command."
        end

        if value ~= nil and option:setValue(value, true) == false then
            return false, "Could not update " .. option.flag .. "."
        end

        return true, option.flag .. " = " .. display(option) .. (warning or "")
    end

    return vindex
end

-- src\modules\visibilityFade
local v54 = Instance.new('ModuleScript', v55)
v54.Name = "visibilityFade"
Links["@self/modules/visibilityFade"] = v54

Modules[v54] = function(script, require)
    local creator = require("@self/modules/creator")
    local tween = require("@self/modules/tween")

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

            if blur and blur.instance then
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

                if blur and blur.instance then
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
local v59 = Instance.new("ModuleScript", VineUI)
v59.Name = "themes"

-- src\themes\dark
local v56 = Instance.new('ModuleScript', v59)
v56.Name = "dark"
Links["@self/themes/dark"] = v56

Modules[v56] = function(script, require)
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

        ["text.descriptionTransparency"] = 0.25,
        ["slider.track"] = Color3.fromRGB(255, 255, 255),
        ["slider.trackTransparency"] = 0.88,
        ["switch.off"] = "slider.track",
        ["toggle.offTransparency"] = 0.85,
        ["switch.thumb"] = Color3.fromHex("FFFFFF"),

        ["status.running"] = Color3.fromHex("2AC36B"),

        ["dialog.surface"] = "surface.search",
        ["dialog.transparency"] = "search.transparency",
        ["dialog.stroke"] = "color.stroke",
        ["dialog.strokeTransparency"] = "search.strokeTransparency",
        ["dialog.button"] = "color.accent",
        ["dialog.buttonTransparency"] = 0.9,
        ["dialog.buttonHoverTransparency"] = 0.78,
        ["dialog.buttonPressTransparency"] = 0.65,
        ["dialog.buttonText"] = "color.text",
        ["dialog.focus"] = "color.accent",
        ["dialog.focusTransparency"] = 0.55,
        ["dialog.focusHoverTransparency"] = 0.43,
        ["dialog.focusPressTransparency"] = 0.3,
        ["dialog.focusText"] = "color.text",
        ["dialog.checkbox"] = "surface.field",
        ["dialog.checkboxTransparency"] = 1,
        ["dialog.checkboxCheckedTransparency"] = 0,
        ["dialog.checkboxStroke"] = "color.muted",
        ["dialog.checkboxChecked"] = "color.accent",
        ["dialog.check"] = "color.onAccent",

        ["search.backdrop"] = Color3.fromRGB(0, 0, 0),
        ["search.backdropTransparency"] = 0.75,
        ["search.backdropBlurColor"] = Color3.fromRGB(255, 255, 255),
        ["search.backdropBlurTransparency"] = 0.7,
        ["search.transparency"] = 0.35,
        ["search.shadow"] = "color.shadow",
        ["search.shadowTransparency"] = 0.75,
        ["search.strokeTransparency"] = 0.2,
        ["search.command"] = "search.highlight",
        ["search.commandText"] = "color.text",
        ["search.commandDescription"] = "color.muted",
        ["search.ghost"] = "color.muted",
        ["search.query"] = "color.accent",
        ["search.queryTransparency"] = 0.8,
        ["search.highlight"] = "color.accent",
        ["search.highlightTransparency"] = 0.8,
        ["search.hiddenTransparency"] = 1,

        ["snap.preview"] = Color3.new(1, 1, 1),
    }
end

-- src\themes\init
Links["@self/themes"] = v59

Modules[v59] = function(script, require)
    return {
        default = "light",
        dark = require("@self/themes/dark"),
        light = require("@self/themes/light"),
    }
end

-- src\themes\light
local v58 = Instance.new('ModuleScript', v59)
v58.Name = "light"
Links["@self/themes/light"] = v58

Modules[v58] = function(script, require)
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

        ["text.descriptionTransparency"] = 0.2,
        ["slider.track"] = Color3.fromRGB(0, 0, 0),
        ["slider.trackTransparency"] = 0.88,
        ["switch.off"] = "slider.track",
        ["toggle.offTransparency"] = 0.85,
        ["switch.thumb"] = Color3.fromHex("FFFFFF"),

        ["status.running"] = Color3.fromHex("2AC36B"),

        ["dialog.surface"] = "surface.search",
        ["dialog.transparency"] = "search.transparency",
        ["dialog.stroke"] = "color.stroke",
        ["dialog.strokeTransparency"] = 0,
        ["dialog.button"] = "color.accent",
        ["dialog.buttonTransparency"] = 0.9,
        ["dialog.buttonHoverTransparency"] = 0.78,
        ["dialog.buttonPressTransparency"] = 0.65,
        ["dialog.buttonText"] = "color.text",
        ["dialog.focus"] = "color.accent",
        ["dialog.focusTransparency"] = 0.55,
        ["dialog.focusHoverTransparency"] = 0.43,
        ["dialog.focusPressTransparency"] = 0.3,
        ["dialog.focusText"] = "color.text",
        ["dialog.checkbox"] = "surface.field",
        ["dialog.checkboxTransparency"] = 1,
        ["dialog.checkboxCheckedTransparency"] = 0,
        ["dialog.checkboxStroke"] = "color.muted",
        ["dialog.checkboxChecked"] = "color.accent",
        ["dialog.check"] = "color.onAccent",

        ["search.backdrop"] = Color3.fromRGB(0, 0, 0),
        ["search.backdropTransparency"] = 0.75,
        ["search.backdropBlurColor"] = Color3.fromRGB(255, 255, 255),
        ["search.backdropBlurTransparency"] = 0.7,
        ["search.transparency"] = 0.35,
        ["search.shadow"] = Color3.fromRGB(127, 127, 127),
        ["search.shadowTransparency"] = 0.75,
        ["search.strokeTransparency"] = 0.2,
        ["search.command"] = "search.highlight",
        ["search.commandText"] = "color.text",
        ["search.commandDescription"] = "color.muted",
        ["search.ghost"] = "color.muted",
        ["search.query"] = Color3.fromRGB(253, 253, 253),
        ["search.queryTransparency"] = 0.5,
        ["search.highlight"] = Color3.fromRGB(253, 253, 253),
        ["search.highlightTransparency"] = 0.5,
        ["search.hiddenTransparency"] = 1,

        ["snap.preview"] = Color3.new(0, 0, 0),
    }
end

local Cache = {}
local Loading = {}
local OldRequire = require

local function Require(link)
    local target = Links[link] or link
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

return Require("@self")
