local creator = require(script.Parent.creator)
local tween = require(script.Parent.tween)

local interaction = {}

function interaction.bindHover(owner, target, update)
    local hovered = false
    local selected = false
    local active = false

    local function refresh()
        local nextActive = hovered or selected
        if nextActive ~= active then
            active = nextActive
            update(active)
        end
    end

    creator.addSignal(owner, target.MouseEnter, function()
        hovered = true
        refresh()
    end)

    creator.addSignal(owner, target.MouseLeave, function()
        hovered = false
        refresh()
    end)

    creator.addSignal(owner, target.SelectionGained, function()
        selected = true
        refresh()
    end)

    creator.addSignal(owner, target.SelectionLost, function()
        selected = false
        refresh()
    end)
end

function interaction.bindFlash(owner, button)
    local flash = creator.new("UIStroke", {
        Name = "ClickFlash",
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        Thickness = 1.5,
        Transparency = 1,
        Parent = button,
        themeTag = { Color = "color.accent" },
    })

    local motion
    creator.addSignal(owner, button.Activated, function()
        if motion then
            motion:Cancel()
        end

        flash.Transparency = 0.18
        motion = tween.play(flash, { Transparency = 1 }, "clickFlash")
    end)
end

return interaction
