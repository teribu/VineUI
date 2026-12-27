local creator = require(script.Parent.Parent.modules.creator)
local createSplashLayout = require(script.Parent.splashLayout)
local textInput = require(script.Parent.textInput)
local button = require(script.Parent.button)

local new = creator.new
local buttonSize = 36
local gap = 8

return function(parent, config, library, onAccepted)
    local theme = creator.resolveTheme(library.themes[config.theme] or library.themes[library.themes.default])
    local owner = { connections = {} }

    function owner:getTheme()
        return theme
    end

    local placeholder = config.placeholder or "Enter Key"
    local busy = false
    local resetTask
    local screen, input

    local function cancelReset()
        if resetTask then
            task.cancel(resetTask)
            resetTask = nil
        end
    end

    local function showFeedback(message)
        cancelReset()
        input.Text = ""
        input.PlaceholderText = message
        resetTask = task.delay(1, function()
            resetTask = nil
            if screen.Parent then
                input.PlaceholderText = placeholder
            end
        end)
    end

    local function submit()
        if busy or not screen.Parent then
            return
        end

        local key = input.Text:match("^%s*(.-)%s*$")
        input.Text = ""

        if key == "" then
            return
        end

        cancelReset()
        busy = true
        input.TextEditable = false
        local ok, accepted = library:safeCallback("keySystem.check", config.check, key)

        if not screen.Parent then
            return
        end

        if ok and accepted == true then
            input.Text = ""
            input.PlaceholderText = "Authenticated!"
            task.wait(1)

            if screen.Parent then
                screen:Destroy()
                onAccepted()
            end

            return
        end

        busy = false
        input.TextEditable = true
        showFeedback("Invalid Key")
    end

    local function copy()
        if busy or not screen.Parent then
            return
        end

        if config.onCopy then
            busy = true
            local ok, copied = library:safeCallback("keySystem.onCopy", config.onCopy, input.Text)
            busy = false

            if screen.Parent and ok and copied ~= false then
                showFeedback("Link copied")
            end
        elseif input.Text ~= "" then
            input:CaptureFocus()
            input.CursorPosition = #input.Text + 1
            input.SelectionStart = 1
        end
    end

    screen, input = createSplashLayout(parent, library, {
        name = "VineUIKeySystem",
        title = config.title,
        theme = theme,
        displayOrder = config.displayOrder or 21,
        splashImage = config.splashImage,
    }, function(content, font)
        local row = new("Frame", {
            Name = "KeyControls",
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.fromScale(1, 0.5),
            Size = UDim2.new(0.46, 0, 0, buttonSize),
            Parent = content,
        }, {
            new("UIListLayout", {
                FillDirection = Enum.FillDirection.Horizontal,
                SortOrder = Enum.SortOrder.LayoutOrder,
                Padding = UDim.new(0, gap),
            }),
        })

        local field = textInput(row, {
            owner = owner,
            name = "KeyInput",
            font = font,
            paddingBottom = 4,
            placeholder = placeholder,
            size = UDim2.new(1, -2 * (buttonSize + gap), 1, 0),
        })

        button(owner, row, {
            name = "Copy",
            text = "",
            image = "rbxassetid://10709812159",
            size = UDim2.fromOffset(buttonSize, buttonSize),
            cornerRadius = UDim.new(0, 10),
            order = 1,
            style = "outline",
            activate = copy,
        })

        button(owner, row, {
            name = "Submit",
            text = "",
            image = "rbxassetid://10709768347",
            size = UDim2.fromOffset(buttonSize, buttonSize),
            cornerRadius = UDim.new(0, 10),
            order = 2,
            style = "primary",
            activate = submit,
        })

        return field
    end)

    creator.addSignal(owner, input.FocusLost, function(enterPressed)
        if enterPressed then
            task.defer(submit)
        end
    end)

    screen.Destroying:Connect(function()
        cancelReset()
        creator.disconnect(owner)
    end)

    return screen
end
