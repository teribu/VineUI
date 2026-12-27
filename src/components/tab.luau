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
