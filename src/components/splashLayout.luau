local creator = require(script.Parent.Parent.modules.creator)
local createBackgroundBlur = require(script.Parent.Parent.modules.backgroundBlur)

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
