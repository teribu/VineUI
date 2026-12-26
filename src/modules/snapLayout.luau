local snapLayout = {}

local edgeThreshold = 20
local cornerThreshold = 60

local function region(x, y, width, height)
    return {
        position = UDim2.fromScale(x, y),
        size = UDim2.fromScale(width, height),
    }
end

local regions = {
    top = region(0, 0, 1, 1),
    left = region(0, 0, 0.5, 1),
    right = region(0.5, 0, 0.5, 1),
    topLeft = region(0, 0, 0.5, 0.5),
    topRight = region(0.5, 0, 0.5, 0.5),
    bottomLeft = region(0, 0.5, 0.5, 0.5),
    bottomRight = region(0.5, 0.5, 0.5, 0.5),
}

function snapLayout.getEdge(pointer, viewport)
    local x, y = pointer.X, pointer.Y
    if viewport.X <= 0 or viewport.Y <= 0 or x < 0 or y < 0 or x > viewport.X or y > viewport.Y then
        return nil
    end

    local fromRight = viewport.X - x
    local fromBottom = viewport.Y - y
    local cornerWidth = math.min(cornerThreshold, viewport.X / 2)
    local cornerHeight = math.min(cornerThreshold, viewport.Y / 2)

    if x <= cornerWidth then
        if y <= cornerHeight then
            return "topLeft"
        elseif fromBottom <= cornerHeight then
            return "bottomLeft"
        end
    elseif fromRight <= cornerWidth then
        if y <= cornerHeight then
            return "topRight"
        elseif fromBottom <= cornerHeight then
            return "bottomRight"
        end
    end

    if y <= edgeThreshold then
        return "top"
    elseif x <= edgeThreshold then
        return "left"
    elseif fromRight <= edgeThreshold then
        return "right"
    end

    return nil
end

function snapLayout.getRegion(edge)
    return regions[edge]
end

return snapLayout
