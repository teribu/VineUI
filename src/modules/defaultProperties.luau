local font = Font.new("rbxassetid://11702779409")

return {
    ScreenGui = { ResetOnSpawn = false, IgnoreGuiInset = true, ZIndexBehavior = Enum.ZIndexBehavior.Sibling },
    Frame = { BackgroundTransparency = 1, BorderSizePixel = 0 },
    ScrollingFrame = {
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 3,
        ScrollBarImageTransparency = 1,
        ScrollingDirection = Enum.ScrollingDirection.Y,
    },
    TextLabel = {
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        FontFace = font,
        TextXAlignment = Enum.TextXAlignment.Left,
    },
    TextButton = {
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        AutoButtonColor = false,
        FontFace = font,
    },
    TextBox = {
        BorderSizePixel = 0,
        ClearTextOnFocus = false,
        FontFace = font,
    },
    ImageLabel = { BackgroundTransparency = 1, BorderSizePixel = 0 },
}
