local creator = require(script.Parent.Parent.modules.creator)

local new = creator.new
local width, height = 800, 180
local radius = UDim.new(0, 20)
local font = Font.new("rbxasset://fonts/families/Michroma.json")

return function(window, parent, steps, onFinished)
    local screen = new("ScreenGui", {
        Name = "VineUISplash",
        DisplayOrder = window.gui.DisplayOrder + 1,
        ScreenInsets = window.gui.ScreenInsets,
        Parent = parent,
    })

    local scale = new("UIScale")
    local card = new("Frame", {
        Name = "Splash",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(width, height),
        BackgroundColor3 = Color3.new(0, 0, 0),
        BackgroundTransparency = 0,
        Parent = screen,
    }, {
        scale,
        new("UICorner", { CornerRadius = radius }),
        new("UIStroke", { Color = Color3.fromRGB(54, 49, 65), Thickness = 1 }),
        new("UIShadow", {
            BlurRadius = UDim.new(0, 20),
            Offset = UDim2.fromOffset(0, 5),
            Transparency = 0.6,
            ZIndex = -1,
        }),
    })

    if window.splashImage and window.splashImage ~= "" then
        new("ImageLabel", {
            Name = "Background",
            Image = window.splashImage,
            ImageTransparency = 0.2,
            Size = UDim2.fromScale(1, 1),
            ZIndex = 0,
            Parent = card,
        }, { new("UICorner", { CornerRadius = radius }) })
    end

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
        Text = "<b>VineUI Library</b><br />Free Edition",
        TextColor3 = Color3.new(1, 1, 1),
        TextSize = 35,
        TextTransparency = 0.2,
        TextWrapped = true,
        Parent = content,
    })

    local status = new("TextLabel", {
        Name = "LoadingStatus",
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.fromScale(1, 0),
        Size = UDim2.fromScale(0.46, 1),
        FontFace = font,
        Text = "",
        TextColor3 = Color3.new(1, 1, 1),
        TextSize = 16,
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Right,
        Parent = content,
    })

    local function resize()
        local viewport = screen.AbsoluteSize
        if viewport.X > 0 and viewport.Y > 0 then
            scale.Scale = math.min(1, viewport.X * 0.94 / width, viewport.Y * 0.88 / height)
        end
    end

    screen:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize)
    resize()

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
