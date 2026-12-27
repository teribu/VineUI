local defaults = require(script.Parent.defaultProperties)
local tween = require(script.Parent.tween)

local creator = { activeFades = setmetatable({}, { __mode = "kv" }) }
local themePrefix = "VineUITheme_"
local maxAliasDepth = 16

-- Themes are flat tables keyed "group.name" ("surface.splash", "color.accent"), like
-- Zed themes and VS Code colorCustomizations. A string value that is the key of another
-- entry in the same theme is replaced by that entry's value, so entries can alias each
-- other ("search.highlight" = "color.accent"). Any other string is kept as is.
function creator.get(theme, key)
    local value = theme[key]
    for _ = 1, maxAliasDepth do
        if type(value) ~= "string" then
            break
        end

        local target = theme[value]
        if target == nil then
            break
        end

        value = target
    end

    return value
end

function creator.resolveTheme(theme)
    local resolved = {}
    for key in theme do
        resolved[key] = creator.get(theme, key)
    end

    return resolved
end

function creator.new(className, properties, children)
    local object = Instance.new(className)
    for key, value in defaults[className] or {} do
        object[key] = value
    end

    for key, value in properties or {} do
        if key ~= "Parent" and key ~= "themeTag" then
            object[key] = value
        end
    end

    for _, child in children or {} do
        child.Parent = object
    end

    if properties then
        for property, token in properties.themeTag or {} do
            if type(token) == "string" then
                object:SetAttribute(themePrefix .. property, token)
            else
                object[property] = token
            end
        end

        object.Parent = properties.Parent
    end

    return object
end

function creator.setTheme(root, theme, animated)
    local function apply(object)
        local colors
        for key, token in object:GetAttributes() do
            if key:sub(1, #themePrefix) == themePrefix then
                local value = creator.get(theme, token)
                if value ~= nil then
                    local property = key:sub(#themePrefix + 1)
                    if animated and typeof(value) == "Color3" then
                        colors = colors or {}
                        colors[property] = value
                    else
                        local fade = creator.activeFades[object]
                        if fade and type(value) == "number" and property:match("Transparency$") then
                            fade:setTransparency(object, property, value)
                        else
                            object[property] = value
                        end
                    end
                end
            end
        end

        if colors then
            tween.play(object, colors, "theme")
        end
    end

    apply(root)
    for _, object in root:GetDescendants() do
        apply(object)
    end
end

function creator.addSignal(owner, signal, callback)
    local connection = signal:Connect(callback)
    table.insert(owner.connections, connection)
    return connection
end

function creator.disconnect(owner)
    for _, connection in owner.connections do
        connection:Disconnect()
    end

    table.clear(owner.connections)
end

return creator
