local interface = loadstring(game:HttpGet("https://raw.githubusercontent.com/teribu/VineUI/main/main.luau"))()
local window = interface:createWindow({
    title = "vineui",
    defaultTab = false,
    status = "example ready",
    resizableWindow = true,
    minimizeKey = Enum.KeyCode.LeftControl,
    loadSteps = {
        {
            "Connecting to Auth Server...",
            function()
                task.wait(0.7)
                return true
            end,
        },
        {
            "Verifying HWID & Session...",
            function()
                task.wait(1.0)
                return true
            end,
        },
        {
            "Checking Blacklist & Security...",
            function()
                task.wait(0.8)
                return true
            end,
        },
        {
            "Validating License Key...",
            function()
                task.wait(0.9)
                return true
            end,
        },
        {
            "Loading User Permissions...",
            function()
                task.wait(0.6)
                return true
            end,
        },
        {
            "Authenticated!",
            function()
                return true
            end,
        },
    },
})

local currentMessage = "example ready"
local currentState = "idle"
local currentFailure

local function refreshStatus()
    window:setStatus(("%s   ·   %s"):format(os.date("%H:%M:%S"), currentMessage), currentState, currentFailure)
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

local dashboard = window:addTab({ id = "dashboard", title = "dashboard" })
local settings = window:addTab({ id = "settings", title = "settings" })

local noise = Instance.new("ImageLabel")
noise.Name = "BackgroundBlur"
noise.BackgroundTransparency = 1
noise.Size = UDim2.fromScale(1, 1)
noise.ZIndex = 0
noise.ScaleType = Enum.ScaleType.Crop
noise.ImageTransparency = 0.84
noise.Image = script and script:GetAttribute("BlurImage") or "rbxassetid://125154930226274"
noise.Parent = window.surface
local noiseCorner = Instance.new("UICorner")
noiseCorner.CornerRadius = window.corner.CornerRadius
noiseCorner.Parent = noise
window.corner:GetPropertyChangedSignal("CornerRadius"):Connect(function()
    noiseCorner.CornerRadius = window.corner.CornerRadius
end)

local heading, filters = dashboard:addColumns({ weights = { 1.6, 1 }, gap = 12, minWidth = 246 })
heading:addLabel({
    text = "Workspace overview",
    description = "Player engagement and recent activity · Example data",
    textSize = 30,
    weight = Enum.FontWeight.SemiBold,
})

local players, sessions, completion = dashboard:addColumns({ weights = { 1, 1, 1 }, minWidth = 154 })
local playersMetric = players:addMetric({ title = "Active players" })
local sessionsMetric = sessions:addMetric({ title = "Play sessions" })
local completionMetric = completion:addMetric({ title = "Onboarding complete" })

local activity = dashboard:addBarChart({ title = "Activity trend", description = "Sessions by period", height = 112 })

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
        rows = { { "Tutorial finished", "New players", "Complete" }, { "Checkpoint reached", "Adventure", "Recorded" } },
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
        points[position] = { label = report.labels[position], value = value, highlight = position == #report.values }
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

sample:addInputBox("status.message", {
    name = "StatusInput",
    title = "Status message",
    placeholder = "Type a status, then press Enter",
    onChange = setStatus,
})

local actions = settings:addSection({ name = "WindowActions", title = "Actions and status" })

actions:addDropdown("status.indicator", {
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
