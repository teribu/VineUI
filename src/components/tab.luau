local creator = require("../modules/creator")
local elements = require("../elements")
local bindScrollbar = require("../modules/scrollbar")
local createBackgroundBlur = require("../modules/backgroundBlur")
local createVisibilityFade = require("../modules/visibilityFade")

local vindex = require("../modules/vindex")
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
