local players = game:GetService("Players")
local createWindow = require(script.components.window)

local VineUI = { options = {}, searchHistory = {}, errors = {}, themes = require(script.themes) }

function VineUI:safeCallback(context, callback, ...)
    local results = table.pack(pcall(callback, ...))
    if not results[1] then
        local message = tostring(results[2])
        if #self.errors >= 50 then
            table.remove(self.errors, 1)
        end

        table.insert(self.errors, { context = context, message = message, time = os.time() })
        warn(("[VineUI] %s: %s"):format(context, message))
        return false, message
    end

    return true, table.unpack(results, 2, results.n)
end

local optionListeners = {}

function VineUI:onOptionChanged(callback)
    assert(type(callback) == "function", "Expected an option change callback")
    local subscription = {}
    optionListeners[subscription] = callback
    return function()
        optionListeners[subscription] = nil
    end
end

function VineUI:_notifyOptionChanged(flag, option)
    for subscription, callback in table.clone(optionListeners) do
        if optionListeners[subscription] then
            self:safeCallback("onOptionChanged", callback, flag, option)
        end
    end
end

function VineUI.new(config)
    config = config or {}
    local player = players.LocalPlayer
    assert(config.parent or player, "VineUI requires a PlayerGui on the client")
    return createWindow(config.parent or player:WaitForChild("PlayerGui"), config, VineUI)
end

function VineUI:createWindow(config)
    return VineUI.new(config)
end

return VineUI
