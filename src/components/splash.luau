local creator = require(script.Parent.Parent.modules.creator)
local createSplashLayout = require(script.Parent.splashLayout)

local new = creator.new

return function(window, parent, config, onFinished)
    local steps = config.loadSteps
    local screen, status = createSplashLayout(parent, window.library, {
        window = window,
        name = "VineUISplash",
        title = config.title,
        theme = window:getTheme(),
        displayOrder = window.gui.DisplayOrder + 1,
        splashImage = window.splashImage,
    }, function(content, font)
        return new("TextLabel", {
            Name = "LoadingStatus",
            AnchorPoint = Vector2.new(1, 0),
            Position = UDim2.fromScale(1, 0),
            Size = UDim2.fromScale(0.46, 1),
            FontFace = font,
            Text = "",
            themeTag = { TextColor3 = "color.text" },
            TextSize = 19,
            TextWrapped = true,
            TextXAlignment = Enum.TextXAlignment.Right,
            Parent = content,
        })
    end)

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
