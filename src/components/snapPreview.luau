local creator = require(script.Parent.Parent.modules.creator)
local snapLayout = require(script.Parent.Parent.modules.snapLayout)
local tween = require(script.Parent.Parent.modules.tween)

local new = creator.new
local addSignal = creator.addSignal

return function(window)
    local preview = {}
    local corner = new("UICorner", { CornerRadius = window.corner.CornerRadius })
    local outline = new("UIStroke", {
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        Thickness = 1,
        Transparency = 0.5,
        themeTag = { Color = "snap.preview" },
    })

    preview.root = new("Frame", {
        Name = "SnapPreview",
        BackgroundTransparency = 0.85,
        Visible = false,
        Active = false,
        ZIndex = window.card.ZIndex + 1,
        Parent = window.gui,
        themeTag = { BackgroundColor3 = "snap.preview" },
    }, {
        corner,
        outline,
    })

    addSignal(window, window.corner:GetPropertyChangedSignal("CornerRadius"), function()
        corner.CornerRadius = window.corner.CornerRadius
    end)

    local frameTween
    local outlineTween
    local lastPointer = Vector2.zero

    function preview:setTarget(edge, pointer, floating)
        if pointer then
            lastPointer = pointer
        end

        local mode = edge or (floating and "floating")
        if mode == self.mode then
            if floating then
                self.root.Position = floating.position
                self.root.Size = floating.size
            end

            return
        end

        self.mode = mode
        if frameTween then
            frameTween:Cancel()
        end

        if outlineTween then
            outlineTween:Cancel()
        end

        local pointerPosition = UDim2.fromOffset(lastPointer.X, lastPointer.Y)
        local region = snapLayout.getRegion(edge)

        if not region and not floating then
            local fade = tween.play(self.root, {
                Position = pointerPosition,
                Size = UDim2.fromOffset(0, 0),
                BackgroundTransparency = 1,
            }, "snap")
            frameTween = fade
            outlineTween = tween.play(outline, { Transparency = 1 }, "snap")
            fade.Completed:Once(function(state)
                if state == Enum.PlaybackState.Completed and frameTween == fade and not self.mode then
                    self.root.Visible = false
                    self.root.BackgroundTransparency = 0.85
                    outline.Transparency = 0.5
                end
            end)

            return
        end

        self.root.BackgroundTransparency = 0.85
        outline.Transparency = 0.5
        self.root.Visible = true
        outlineTween = nil

        if floating then
            self.root.Position = floating.position
            self.root.Size = floating.size
            frameTween = nil
        else
            self.root.Position = pointerPosition
            self.root.Size = UDim2.fromOffset(0, 0)
            frameTween = tween.play(self.root, { Position = region.position, Size = region.size }, "snap")
        end
    end

    return preview
end
