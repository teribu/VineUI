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
