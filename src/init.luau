local players = game:GetService("Players")
local createWindow = require("@self/components/window")
local createKeySystem = require("@self/components/keySystem")

local VineUI = { version = "v0.3.0", options = {}, searchHistory = {}, errors = {}, themes = require("@self/themes") }

VineUI.getIcon = require("@self/modules/getIcon")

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

local optionListeners, historyListeners = {}, {}

local function subscribe(listeners, callback)
    assert(type(callback) == "function", "Expected a change callback")
    local subscription = {}
    listeners[subscription] = callback
    return function()
        listeners[subscription] = nil
    end
end

function VineUI:onOptionChanged(callback)
    return subscribe(optionListeners, callback)
end

function VineUI:onSearchHistoryChanged(callback)
    return subscribe(historyListeners, callback)
end

local function notify(listeners, context, ...)
    for subscription, callback in table.clone(listeners) do
        if listeners[subscription] then
            VineUI:safeCallback(context, callback, ...)
        end
    end
end

function VineUI:_notifySearchHistoryChanged(option)
    notify(historyListeners, "onSearchHistoryChanged", option)
end

function VineUI:_notifyOptionChanged(flag, option)
    notify(optionListeners, "onOptionChanged", flag, option)
end

local pendingKeySystem

local function getParent(config)
    local player = players.LocalPlayer
    assert(config.parent or player, "VineUI requires a PlayerGui on the client")
    return config.parent or player:WaitForChild("PlayerGui")
end

function VineUI:createKeySystem(config)
    assert(type(config) == "table", "Expected a key system configuration")
    assert(type(config.check) == "function", "keySystem.check must be a function")
    assert(type(config.callback) == "function", "keySystem.callback must be a function")
    assert(config.onCopy == nil or type(config.onCopy) == "function", "keySystem.onCopy must be a function")
    assert(config.title == nil or type(config.title) == "string", "keySystem.title must be a string")
    assert(config.placeholder == nil or type(config.placeholder) == "string", "keySystem.placeholder must be a string")

    local parent = getParent(config)
    assert(not pendingKeySystem or not pendingKeySystem.Parent, "A key system is already open")
    pendingKeySystem = createKeySystem(parent, config, self, function()
        pendingKeySystem = nil
        self:safeCallback("keySystem.callback", config.callback)
    end)

    return pendingKeySystem
end

function VineUI.new(config)
    config = config or {}
    assert(config.keySystem == nil, "Use VineUI:createKeySystem() before creating a window")
    local parent = getParent(config)
    assert(not pendingKeySystem, "Complete the key check before creating a window")
    return createWindow(parent, config, VineUI)
end

function VineUI:createWindow(config)
    return VineUI.new(config)
end

return VineUI
