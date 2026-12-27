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
