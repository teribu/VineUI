local creator = require("./creator")
local icons = require("./lucideIcons")

return function(name, size, properties)
    if type(name) ~= "string" then
        return nil
    end

    local key = name:lower():match("^%s*(.-)%s*$")
    if size == nil then
        size = 20
    end

    if type(size) ~= "number" or not (size > 0 and size < math.huge) then
        return nil
    end

    if properties ~= nil and type(properties) ~= "table" then
        return nil
    end

    local asset = icons[size <= 48 and "48px" or "256px"][key]
    if not asset then
        return nil
    end

    local values = {
        Name = "Icon",
        Image = "rbxassetid://" .. asset[1],
        ImageRectSize = Vector2.new(asset[2][1], asset[2][2]),
        ImageRectOffset = Vector2.new(asset[3][1], asset[3][2]),
        Size = UDim2.fromOffset(size, size),
        ScaleType = Enum.ScaleType.Fit,
    }

    for property, value in properties or {} do
        values[property] = value
    end

    return creator.new("ImageLabel", values)
end
