local resizeLayout = {}

local function resizeAxis(first, last, delta, direction, minimum, length, grip)
    if direction < 0 then
        local latest = math.min(last - minimum, math.max(first, length - grip))
        first = math.clamp(first + delta, math.min(first, 0, latest), latest)
    elseif direction > 0 then
        local earliest = first + minimum
        last = math.clamp(last + delta, earliest, math.max(last, length, earliest))
    end

    return first, last
end

function resizeLayout.getBounds(position, size, direction, delta, viewport)
    local minWidth = math.min(360, size.X, math.max(1, viewport.X * 0.8))
    local minHeight = math.min(300, size.Y, math.max(1, viewport.Y * 0.75))
    local left, right = resizeAxis(position.X, position.X + size.X, delta.X, direction.X, minWidth, viewport.X, 96)
    local top, bottom = resizeAxis(position.Y, position.Y + size.Y, delta.Y, direction.Y, minHeight, viewport.Y, 28)

    left, right = math.round(left), math.round(right)
    top, bottom = math.round(top), math.round(bottom)
    return Vector2.new(left, top), Vector2.new(math.max(1, right - left), math.max(1, bottom - top))
end

return resizeLayout
