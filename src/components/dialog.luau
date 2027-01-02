local userInputService = game:GetService("UserInputService")

local createVisibilityFade = require("../modules/visibilityFade")
local creator = require("../modules/creator")
local getIcon = require("../modules/getIcon")
local interaction = require("../modules/interaction")
local tween = require("../modules/tween")
local vindex = require("../modules/vindex")
local text = require("./text")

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
