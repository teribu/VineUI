local interface = loadstring(game:HttpGet("https://raw.githubusercontent.com/teribu/VineUI/main/main.luau"))()
local function createExample()
    local window = interface:createWindow({
        title = "vineui",
        defaultTab = false,
        status = "example ready",
        resizableWindow = true,
        minimizeKey = Enum.KeyCode.LeftControl,
        splashScreen = {
            title = "<b>VineUI v0.3.0</b>\nFree Edition",
            loadSteps = {
                {
                    "Preparing window...",
                    function()
                        task.wait(0.7)
                        return true
                    end,
                },
                {
                    "Applying theme...",
                    function()
                        task.wait(1.0)
                        return true
                    end,
                },
                {
                    "Building dashboard...",
                    function()
                        task.wait(0.8)
                        return true
                    end,
                },
                {
                    "Setting up controls...",
                    function()
                        task.wait(0.9)
                        return true
                    end,
                },
                {
                    "Preparing search...",
                    function()
                        task.wait(0.6)
                        return true
                    end,
                },
                {
                    "Ready!",
                    function()
                        return true
                    end,
                },
            },
        },
    })

    local currentMessage = "example ready"
    local currentState = "idle"
    local currentFailure

    local function refreshStatus()
        window:setStatus(
            ("%s   \u{00B7}   %s"):format(os.date("%H:%M:%S"), currentMessage),
            currentState,
            currentFailure
        )
    end

    local function setStatus(message, state, failedAction)
        currentMessage = message
        currentState = state or "idle"
        currentFailure = failedAction
        refreshStatus()
    end

    refreshStatus()
    task.spawn(function()
        while task.wait(1) and window.gui.Parent do
            refreshStatus()
        end
    end)

    -- Try these Vindex commands with Ctrl + Space.
    -- Press Enter or Tab on set, get, reset or delete to browse flags.
    -- Tab completes a suggestion. Enter runs a completed action.
    -- reset example.volume
    -- delete example.volume
    -- reset size
    -- reset position
    -- hide, maximize, close
    -- get controller.sensitivity
    -- set controller.sensitivity 40
    -- set dashboard.period "Last 7 days"
    -- set controller.actions Jump, Sprint
    -- set accessibility.profile My profile
    -- set accessibility.captionColor 7C83FD
    -- set window.notificationKey N
    local dashboard = window:addTab({ id = "dashboard", title = "dashboard", icon = "layout-dashboard" })
    local settings = window:addTab({ id = "settings", title = "settings", icon = "settings" })

    local heading, filters = dashboard:addColumns({ weights = { 1.6, 1 }, gap = 12, minWidth = 246 })
    heading:addLabel({
        text = "Workspace overview",
        description = "Player engagement and recent activity \u{00B7} Example data",
        textSize = 30,
        weight = Enum.FontWeight.SemiBold,
    })

    local players, sessions, completion = dashboard:addColumns({ weights = { 1, 1, 1 }, minWidth = 154 })
    local playersMetric = players:addMetric({ title = "Active players" })
    local sessionsMetric = sessions:addMetric({ title = "Play sessions" })
    local completionMetric = completion:addMetric({ title = "Onboarding complete" })

    local activity =
        dashboard:addBarChart({ title = "Activity trend", description = "Sessions by period", height = 112 })

    local recent = dashboard:addDataTable({
        title = "Recent activity",
        columns = { { title = "Event", weight = 1.6 }, { title = "Source" }, { title = "Result" } },
    })

    local reports = {
        {
            labels = { "Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun" },
            values = { 320, 410, 380, 505, 486, 709, 950 },
            players = "1,284",
            sessions = "3,760",
            completed = "78%",
            rows = {
                { "Tutorial finished", "New players", "Complete" },
                { "Checkpoint reached", "Adventure", "Recorded" },
            },
        },
        {
            labels = { "Week 1", "Week 2", "Week 3", "Week 4" },
            values = { 2900, 3200, 3550, 5032 },
            players = "4,918",
            sessions = "14,682",
            completed = "74%",
            rows = {
                { "Monthly challenge", "Seasonal", "Complete" },
                { "Starter guide refresh", "New players", "Complete" },
            },
        },
    }

    local function showReport(index)
        local report = reports[index]
        playersMetric:setText(report.players)
        sessionsMetric:setText(report.sessions)
        completionMetric:setText(report.completed)
        local points = {}

        for position, value in report.values do
            points[position] =
                { label = report.labels[position], value = value, highlight = position == #report.values }
        end

        activity:setPoints(points)
        recent:setRows(report.rows)
    end

    filters:addDropdown("dashboard.period", {
        title = "Date range",
        width = 130,
        options = { "Last 7 days", "Last 30 days" },
        onChange = showReport,
    })

    showReport(1)

    local sample = settings:addSection({
        name = "ControlExamples",
        title = "Appearance and window",
    })

    sample:addSlider("example.volume", {
        title = "Example volume",
        description = "Try set example.volume 80, reset example.volume or delete example.volume.",
        min = 0,
        max = 100,
        step = 5,
        value = 35,
    })

    sample:addToggle("window.resizable", {
        name = "ResizeToggle",
        title = "Window resizing",
        description = "Allow dragging a window edge or corner.",
        value = true,
        onChange = function(enabled)
            window:setResizable(enabled)
            setStatus(enabled and "resize enabled" or "resize disabled")
        end,
    })

    local blurToggle = sample:addToggle("window.blur", {
        name = "BlurToggle",
        title = "Background blur",
        value = window.blurEnabled,
        save = false,
        onChange = function(enabled)
            window:setBlur(enabled)
        end,
    })

    window.preferencesChanged.Event:Connect(function()
        blurToggle:setValue(window.blurEnabled, false)
    end)

    local widthSlider = sample:addSlider("window.width", {
        name = "WindowWidth",
        title = "Window width",
        description = "Set the window width as a percentage of the viewport.",
        min = 30,
        max = 100,
        step = 1,
        value = 60,
        onChange = function(width)
            window:setSize(UDim2.fromScale(width / 100, 0.6))
            setStatus(("requested width %d%%"):format(width))
        end,
    })

    local themePicker = sample:addDropdown("window.theme", {
        name = "ThemePicker",
        title = "Theme",
        options = { "light", "dark" },
        value = 1,
        onChange = function(_, theme)
            window:setTheme(theme)
            setStatus(theme .. " theme")
        end,
    })

    window:onThemeChanged(function(theme)
        themePicker:setValue(theme == "light" and 1 or 2, false)
    end)

    sample:addDivider()
    sample:addParagraph({
        title = "Shortcuts",
        text = "Click a binding to change it. Press Escape to cancel or Backspace to clear it.",
    })

    sample:addKeybind("window.notificationKey", {
        title = "Show a notification",
        value = Enum.KeyCode.N,
        onPress = function()
            window:notify({ title = "VineUI", text = "Notification shortcut pressed." })
        end,
    })

    sample:addInputBox("status.message", {
        save = false,
        name = "StatusInput",
        title = "Status message",
        placeholder = "Type a status, then press Enter",
        onChange = setStatus,
    })

    local actions = settings:addSection({ name = "WindowActions", title = "Actions and status" })

    actions:addDropdown("status.indicator", {
        save = false,
        name = "StatusState",
        title = "Status indicator",
        description = "Preview the three states set by your script.",
        options = { "idle", "running", "error" },
        onChange = function(_, state)
            setStatus("example task", state, state == "error" and "load settings" or nil)
        end,
    })

    actions:addButton({
        title = "Window size",
        text = "reset size",
        onClick = function()
            window:setSize()
            widthSlider:setValue(60, false)
            setStatus("size reset")
        end,
    })

    actions:addButton({
        title = "Notifications",
        description = "Double-click beside the grabber to maximize or restore the window.",
        text = "show notification",
        onClick = function()
            window:notify({
                title = "VineUI example",
                text = "Click again to stack notices. Hover to expand the stack.",
                duration = 5,
            })
        end,
    })

    local confirmations = settings:addSection({ title = "Confirmations" })
    confirmations:addToggle("dont_ask_again.delete", {
        title = "Skip delete confirmation",
        value = false,
    })

    local controller = settings:addSection({ name = "Controller", title = "controller" })

    controller:addToggle("controller.vibration", {
        title = "Controller vibration",
        description = "Store a vibration preference for this example.",
        value = true,
        onChange = function(enabled)
            setStatus(enabled and "vibration enabled" or "vibration disabled")
        end,
    })

    controller:addSlider("controller.sensitivity", {
        title = "Stick sensitivity",
        min = 1,
        max = 100,
        value = 45,
        onChange = function(value)
            setStatus(("stick sensitivity %d"):format(value))
        end,
    })

    controller:addDropdown("controller.layout", {
        title = "Button layout",
        options = { "standard", "southpaw", "custom" },
        onChange = function(_, layout)
            setStatus(layout .. " layout")
        end,
    })

    controller:addDropdown("controller.actions", {
        title = "Enabled actions",
        options = { "Jump", "Sprint", "Crouch" },
        multi = true,
        value = { 1, 2 },
        onChange = function(_, labels)
            setStatus(#labels > 0 and table.concat(labels, ", ") or "No actions selected")
        end,
    })

    local accessibility = settings:addSection({ name = "Accessibility", title = "accessibility" })

    accessibility:addToggle("accessibility.captions", {
        title = "Show captions",
        value = true,
        onChange = function(enabled)
            setStatus(enabled and "captions on" or "captions off")
        end,
    })

    accessibility:addSlider("accessibility.captionSize", {
        title = "Caption size",
        min = 12,
        max = 30,
        value = 16,
        onChange = function(value)
            setStatus(("caption size %d"):format(value))
        end,
    })

    accessibility:addColorPicker("accessibility.captionColor", {
        title = "Caption color",
        value = Color3.fromRGB(255, 255, 255),
        onChange = function(color)
            setStatus("Caption color #" .. color:ToHex():upper())
        end,
    })

    accessibility:addInputBox("accessibility.profile", {
        title = "Profile name",
        value = "default",
        placeholder = "Name this configuration",
        onChange = function(value)
            setStatus("profile: " .. value)
        end,
    })

    accessibility:addButton({
        title = "Reset captions",
        text = "reset",
        onClick = function()
            interface.options["accessibility.captions"]:setValue(true)
            interface.options["accessibility.captionSize"]:setValue(16)
            setStatus("captions reset")
        end,
    })

    actions:addButton({
        title = "Find a control",
        description = "Click the grabber or press Ctrl + Space to search by name or flag.",
        text = "open search",
        onClick = function()
            window:toggleSearch()
        end,
    })

    if type(readfile) == "function" and type(writefile) == "function" and type(isfile) == "function" then
        local SaveManager =
            loadstring(game:HttpGet("https://raw.githubusercontent.com/teribu/VineUI/main/addons/saveManager.luau"))()
        local saves = SaveManager.new(interface, { window = window })
        local ok, reason = saves:load()

        if not ok then
            warn("[VineUI saveManager] " .. tostring(reason))
        end
    end
end

interface:createKeySystem({
    title = "<b>VineUI v0.3.0</b>\nKey System",
    check = function(key)
        return key == "1"
    end,
    onCopy = function()
        return true
    end,
    callback = createExample,
})
