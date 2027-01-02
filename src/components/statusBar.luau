local creator = require("../modules/creator")
local getIcon = require("../modules/getIcon")
local button = require("./button")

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
