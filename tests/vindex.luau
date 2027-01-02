local vindex = require("../src/modules/vindex")
local index = require("../src/modules/searchIndex")

local window, other = {}, {}
local options = {}
local keys = { space = { Name = "Space" }, leftcontrol = { Name = "LeftControl" } }
local calls = 0

local function register(flag, kind, value, owner)
    local option = {
        flag = flag,
        name = flag,
        vindexKind = kind,
        value = value,
        window = owner or window,
        tab = {},
        root = {},
    }

    function option:setValue(nextValue, notify)
        assert(notify == true and self.window == window)
        calls += 1

        if kind == "slider" then
            nextValue = math.clamp(math.round(nextValue / self.step) * self.step, self.min, self.max)
        elseif kind == "colorPicker" then
            local hex = nextValue:gsub("#", "")
            nextValue = {
                ToHex = function()
                    return hex
                end,
            }
        end

        self.value = nextValue
    end

    option.defaultValue = vindex.copy(value)
    options[flag] = option
    return option
end

local toggle = register("window.resizable", "toggle", true)
local slider = register("audio.volume", "slider", 0)

slider.min, slider.max, slider.step = 0, 100, 5
local dropdown = register("period", "dropdown", 1)
dropdown.options = { "Today", "Last 7 days", 'A, "B"' }
local multi = register("actions", "dropdown", {})
multi.multi, multi.options = true, { "Jump", "Run fast", "Crouch" }
local input = register("profile name", "input", "")
local color = register("accent", "colorPicker", nil)
local key = register("shortcut", "keybind", keys.space)

register("outside", "toggle", false, other)

local function run(line, expected)
    local command = assert(vindex.parse(line), line)
    local before = calls
    local ok, message, silent = vindex.execute(command, options, window, keys)

    assert(not not silent == (ok and (command.verb == "hide" or command.verb == "close")))

    assert(ok == expected, line .. " -> " .. message)
    local changes = command.verb == "set"
        or (command.verb == "reset" and command.flag ~= "size" and command.flag ~= "position")
    assert(calls == before + (ok and changes and 1 or 0), line)
    return message
end

for _, line in
    {
        "",
        "set",
        "SET",
        "get",
        "toggle",
        "setback x",
        "toggle period",
        "toggle outside",
        "minimize",
        "show",
        "se",
    }
do
    assert(vindex.parse(line) == nil)
end

for _, line in { "get a", "set   a  true", "close", "hide", "maximize", "set x", 'get "  a"' } do
    local expected = assert(vindex.parse(line))
    local actual = assert(vindex.parse("   " .. line))

    assert(actual.verb == expected.verb and actual.flag == expected.flag)
    assert(actual.raw == expected.raw and actual.value == expected.value and actual.error == expected.error)
end

assert(vindex.parse('get "  a"').flag == "  a")
assert(not vindex.parse("     ", true))

for _, verb in { "set", "get", "reset", "delete" } do
    local usage = verb .. " <flag>" .. (verb == "set" and " <value>" or "")
    local expected = "Expected a flag. Usage: " .. usage

    for _, line in { verb, verb:upper(), verb .. " ", verb .. "   " } do
        local command = assert(vindex.parse(line, true))
        assert(command.verb == verb and command.flag == "")
        local ok, message = vindex.execute(command, options, window, keys)
        assert(ok == false and message == expected, line)
    end

    assert(vindex.parse(verb) == nil)
    assert(vindex.parse(verb .. " ").flag == "")
end

for _, line in
    {
        "set audio.volume",
        "set audio.volume   ",
        "set audio.volume NaN",
        "set audio.volume 1e999",
        "set window.resizable maybe",
        "hide extra",
        "maximize extra",
        "close extra",
        "reset size extra",
        "delete period extra",
        "get period extra",
        "set period Last 7 days",
        'set period "Last 7 days',
        "set period missing",
        "set period Today,Today",
        "set actions Jump,missing",
        "set actions Jump,",
        "set accent #12345G",
        "set shortcut Nope",
        "get outside",
        'set "profile name" ',
        "get nonexistent",
    }
do
    run(line, false)
end

assert(run("get audio.volum", false):find("Did you mean audio.volume?", 1, true))
assert(run("SeT   WINDOW.Resizable   oFF", true) == "window.resizable = false" and not toggle.value)
assert(run("reset Window.resizable", true) == "window.resizable = true")
assert(run("get window.resizable", true) == "window.resizable = true")
assert(run("set audio.volume 42", true) == "audio.volume = 40")
assert(run("set audio.volume 120", true):find("clamped") and slider.value == 100)
assert(run("set audio.volume -2", true):find("clamped") and slider.value == 0)
run('set period "last 7 days"', true)
assert(dropdown.value == 2)
run('set period "A, ""B"""', true)
assert(dropdown.value == 3)
run('set actions Jump,  "Run fast",Crouch', true)
assert(table.concat(multi.value, ",") == "1,2,3")
run('set "profile name" a  b c', true)
assert(input.value == "a  b c")
run('set "profile name" ""', true)
assert(input.value == "")
assert(run("set accent c0ffee", true) == "accent = #C0FFEE")
assert(run("set accent #abcdef", true) == "accent = #ABCDEF")
assert(run("get accent", true) == "accent = #ABCDEF")
run("set shortcut LEFTcontrol", true)
assert(key.value == keys.leftcontrol)

local hint, values, prefix = vindex.suggest(multi, 'Jump, "Ru', keys)
assert(hint:find("commas") and values[1].flag == '"Run fast"' and values[1].prefix == prefix and prefix == '"Ru')
local library = { options = options, searchHistory = {} }
window.library = library
window.confirmFlags = {}

local textOption = register("a", "input", "")
local spacedOption = register("  a", "input", "quoted")
local submitted

index.submit(window, "   set a x", keys, function(ok, _, verb, line)
    assert(ok and verb == "set")
    submitted = line
end)

assert(submitted == "set a x" and window.verbUsage.set.a)
assert(textOption.value == "x" and spacedOption.value == "quoted")
assert(run('   get "  a"', true) == "  a = quoted")
options["a"], options["  a"] = nil, nil

local function suggestionsFor(line)
    local command = vindex.parse(line)
    if command and not vindex.actions[command.verb] then
        return index.suggestions(library, window, command, keys)
    end

    return select(2, index.getResults(library, window, line, false))
end

local function pick(line, tab, row)
    local entries = suggestionsFor(line)
    return index.pick(library, window, line, entries[row or 1], tab)
end

local function checkPick(line, tab, expected, execute, row)
    local result, runNow = pick(line, tab, row)
    assert(result == expected and runNow == execute, line .. " -> " .. tostring(result))
end

input.name = "New window"
local _, results = index.getResults(library, window, "Wi")
assert(results[1] == toggle and results[2] == input)
assert(index.complete(results, 2, "Wi") == "")
assert(index.complete(results, 1, "indow") == "")
assert(index.complete(results, 2, "New") == " window")
assert(index.complete(results, 2, "New", vindex.quote) == "")
assert(index.complete(results, 1, "") == "")
assert(#select(2, index.getResults(library, window, "New", true)) == 0)
assert(#select(2, index.getResults(library, window, "outside")) == 0)
window.vindexCommands = true

local function resultsFor(query, verb)
    return select(2, index.getResults(library, window, query, verb ~= nil, verb))
end

assert(resultsFor("se")[1].verb == "set")
assert(index.complete(resultsFor("se"), 1, "se") == "t")

for prefix, verb in { d = "delete", se = "set", re = "reset", g = "get", h = "hide", m = "maximize", c = "close" } do
    local action = vindex.actions[verb] == true
    for _, line in { prefix, verb } do
        checkPick(line, true, action and verb or verb .. " ", false)
        checkPick(line, false, action and verb or verb .. " ", action)
    end
end

for _, verb in { "get", "set", "reset", "delete" } do
    local completion = verb .. " window.resizable" .. (verb == "set" and " " or "")
    checkPick(verb .. " wi", true, completion, false)
    checkPick(verb .. " wi", false, completion, verb ~= "set")
    assert(suggestionsFor(verb .. " ")[1])
end

checkPick("get pro", true, 'get "profile name"', false)
checkPick("set pro", false, 'set "profile name" ', false)
checkPick("set window.resizable off", false, "set window.resizable off", true)
checkPick("set window.resizable maybe", false, "set window.resizable maybe", true)
assert(not pick("set missing", false) and not pick("set missing 123", false))
assert(not pick("delete missing", false) and not pick("get missing", false))
checkPick("reset si", false, "reset size", true)
checkPick("reset po", true, "reset position", false)
checkPick("get wi", false, "get window.resizable", true)
assert(index.complete(suggestionsFor("get wi"), 1, "wi", vindex.quote) == "ndow.resizable")
assert(select(2, suggestionsFor("get missing")) == "No matching flag")
assert(not pick("reset missing", false))
assert(#suggestionsFor("reset missing") == 2)
local boolRows = suggestionsFor(pick("set wi", false))
assert(#boolRows == 2 and boolRows[1].flag == "true" and boolRows[2].flag == "false")
checkPick("set window.resizable ", true, "set window.resizable false", false, 2)
run(pick("set window.resizable ", false, 2), true)
assert(not toggle.value)
run(pick("reset wi", false), true)
assert(toggle.value)
assert(run(pick("get wi", false), true) == "window.resizable = true")
local labels = suggestionsFor("set period ")
assert(#labels == 3 and labels[2].flag == '"Last 7 days"' and labels[3].flag == '"A, ""B"""')
checkPick("set actions Jump, ", false, 'set actions Jump, "Run fast"', true, 2)
checkPick('set actions Jump, "Ru', true, 'set actions Jump, "Run fast"', false)
local numbers, range = suggestionsFor("set audio.volume ")
assert(#numbers == 0 and range == "0–100, current 0")
assert(not pick("set audio.volume ", false))
checkPick("set audio.volume 42", false, "set audio.volume 42", true)
local colors, hex = suggestionsFor("set accent ")
assert(colors[1].flag == "#ABCDEF" and hex:find("#RRGGBB") and hex:find("#ABCDEF"))
checkPick("set accent #12345G", false, "set accent #12345G", true)
local keyRows, keyHint = suggestionsFor("set shortcut ")
assert(keyRows[1].flag == "LeftControl" and keyHint:find("LeftControl"))
checkPick("set shortcut spa", false, "set shortcut Space", true)
local strings, textHint = suggestionsFor('set "profile name" ')
assert(#strings == 0 and textHint:find("Text"))
checkPick('set "profile name" a b', false, 'set "profile name" a b', true)

for _, query in { "a", "control", "value", "destroy" } do
    for _, result in resultsFor(query) do
        assert(not result.verb, query)
    end
end

for prefix, verb in { s = "set", d = "delete", g = "get", r = "reset", h = "hide", m = "maximize", c = "close" } do
    for _, query in { prefix, prefix:upper() } do
        local rows = resultsFor(query)
        assert(rows[1].verb == verb and rows[1].description == vindex.verbs[verb])

        for i = 2, #rows do
            assert(not rows[i].verb, query)
        end
    end
end

local suggestions = resultsFor("s")
assert(suggestions[1].verb == "set" and suggestions[2] == key)
index.used(window, key)
index.used(window, multi)
suggestions = resultsFor("s")
assert(suggestions[1].verb == "set" and suggestions[2] == multi and suggestions[3] == key)
assert(resultsFor("se")[1].verb == "set")
assert(resultsFor("short")[1] == key)
assert(resultsFor("s", "get")[1] == key)
assert(index.complete(suggestions, 1, "s") == "et")
assert(index.complete(suggestions, 1, "S") == "")
assert(index.complete(suggestions, 2, "s") == "")
assert(index.complete(suggestions, 3, "s") == "hortcut")
assert(index.complete(suggestions, 2, "s", vindex.quote) == "")
assert(index.complete(suggestions, 3, "s", vindex.quote) == "hortcut")
assert(#library.searchHistory == 0)
index.record(library, key.flag)
assert(library.searchHistory[1] == key.flag)
assert(resultsFor("s")[1].verb == "set")
window.vindexCommands = false
assert(#resultsFor("se") == 0)
window.vindexCommands = true
assert(#resultsFor("se", "get") == 0)

local size = register("size", "toggle", true)
local position = register("position", "toggle", true)

function window:setSize(...)
    assert(select("#", ...) == 0)
    self.sized = true
end

function window:resetPosition()
    self.centered = true
end

run("reset size", true)
run("reset position", true)
assert(window.sized and window.centered and size.value and position.value)
assert(resultsFor("si", "reset")[1].target and resultsFor("po", "reset")[1].target)
assert(resultsFor("si", "set")[1] == size)
run("set size false", true)
assert(not size.value)
assert(run("reset accent", false):find("No default"))
run("reset actions", true)
assert(#multi.value == 0)
table.insert(multi.value, 1)
run("reset actions", true)
assert(#multi.value == 0)
local original = { { 1 } }
local copy = vindex.copy(original)

copy[1][1] = 2
assert(original[1][1] == 1)

function window:setVisibility(visible)
    self.visible = visible
end

function window:toggleMaximize()
    self.maximized = not self.maximized
end

function window:close()
    self.destroyed = true
    return true
end

function window:_deleteOption(option)
    if options[option.flag] ~= option then
        return false
    end

    options[option.flag] = nil
    return true
end

function window:dialog(config)
    self.dialogConfig = config
    return true
end

for _, prefix in { "h", "m", "c" } do
    local _, execute = pick(prefix, true)
    assert(not execute and not window.destroyed and not window.maximized and window.visible == nil)
    assert(not window.dialogConfig)
end

run(pick("h", false), true)
assert(window.visible == false)
run(pick("m", false), true)
assert(window.maximized)
run("maximize ", true)
assert(not window.maximized)
assert(vindex.rememberPrefix == "dont_ask_again.")
local deleteFlag = "dont_ask_again.delete"

function library:_notifyOptionChanged(storageKey, option)
    assert(self.options[storageKey] == option)
end

local earlyWindow = { library = { options = {} }, confirmFlags = {} }
local early = { flag = deleteFlag, window = earlyWindow, vindexKind = "toggle", value = false }

earlyWindow.library.options[deleteFlag] = early
assert(vindex.registerConfirmation(earlyWindow, deleteFlag) == early)
assert(earlyWindow.confirmFlags[deleteFlag] == early and not earlyWindow.library.options[deleteFlag .. ".2"])

local hidden = register("private", "toggle", false)
hidden.tab, hidden.root = nil, nil
local preference = vindex.registerConfirmation(window, deleteFlag)
assert(preference.save and preference.value == false and preference.defaultValue == false)
local setPreference = preference.setValue

function preference:setValue(value, notify)
    assert(notify == true)
    calls += 1
    return setPreference(self, value, notify)
end

for _, line in { "get dont_ask_again.close", "set dont_ask_again.close true", "reset dont_ask_again.close" } do
    assert(run(line, false):find("Unknown flag: dont_ask_again.close", 1, true))
end

for _, flag in { "private", deleteFlag } do
    assert(#resultsFor(flag) == 0)
    for _, verb in { "get", "set", "reset", "delete" } do
        assert(not table.find(resultsFor(flag, verb), options[flag]))
    end

    assert(run(pick("get " .. flag, false), true) == flag .. " = false")
    local line = pick("set " .. flag, false)
    assert(line == "set " .. flag .. " ")
    run(line .. "true", true)
    assert(options[flag].value)
    run(pick("reset " .. flag, false), true)
    assert(not options[flag].value)
end

assert(#resultsFor("dont_ask_again", "set") == 0)
assert(run(pick("delete " .. deleteFlag, false), false) == "Cannot delete a confirmation flag.")
assert(not pick("get priv", false))
assert(not pick("set priv", true))
assert(not pick("reset priv", false))
assert(select(2, suggestionsFor("set priv")) == "No matching flag")
assert(index.complete(resultsFor("priv"), 1, "priv") == "")
preference:setValue(true, true)
local late = register(deleteFlag, "toggle", false)
assert(vindex.registerConfirmation(window, deleteFlag, late) == late)
assert(late.value and late.save and not late.defaultValue and options[deleteFlag] == late)
assert(window.confirmFlags[deleteFlag] == late and not options[deleteFlag .. ".2"])
assert(#resultsFor("dont_ask_again", "set") == 1)
local visible = suggestionsFor("set dont_ask_again")
local deleteIndex = table.find(visible, late)

checkPick("set dont_ask_again", false, "set " .. deleteFlag .. " ", false, deleteIndex)
checkPick("set dont_ask_again", true, "set " .. deleteFlag .. " ", false, deleteIndex)
run("reset " .. deleteFlag, true)
assert(not late.value)
vindex.detachConfirmation(window, late)
assert(#resultsFor("dont_ask_again", "set") == 0)
assert(vindex.registerConfirmation(window, deleteFlag, late) == late)
other.library, other.confirmFlags = library, {}
local second = vindex.registerConfirmation(other, deleteFlag)
assert(second.storageKey == deleteFlag .. ".2" and options[second.storageKey] == second)
assert(vindex.resolve(options, other, deleteFlag) == second)
assert(vindex.resolve(options, window, deleteFlag) == late)
local secondToggle = { flag = deleteFlag, window = other, value = false, root = {}, tab = {}, vindexKind = "toggle" }
assert(vindex.registerConfirmation(other, deleteFlag, secondToggle) == secondToggle)
assert(secondToggle.storageKey == second.storageKey and not options[deleteFlag .. ".3"])
assert(options[deleteFlag] == late and options[second.storageKey] == secondToggle)
local third = { library = library, confirmFlags = {} }
local thirdPreference = vindex.registerConfirmation(third, deleteFlag)

assert(thirdPreference.storageKey == deleteFlag .. ".3" and options[thirdPreference.storageKey] == thirdPreference)

assert(vindex.clean("a\nb\rc\td\r\n") == "abcd")
assert(vindex.parse("g\ret \twindow.\nresizable").flag == toggle.flag)

local session = { vindexCommands = true, library = { options = {}, searchHistory = {} } }

local function addOption(flag, name)
    local option =
        { name = name, flag = flag, window = session, root = {}, tab = {}, vindexKind = "toggle", value = false }
    function option:setValue(value, notify)
        assert(notify == true)
        self.value = value
    end

    session.library.options[flag] = option
    return option
end

local blur = addOption("window.blur", "Blur")
local wide = addOption("window.width", "Width")
local profile = addOption("profile name", "Profile")

local function groups(line)
    return index.groups(session.library, session, line, vindex.parse(line), keys)
end

local function submit(line, expected)
    local success
    index.submit(session, line, keys, function(ok, _, _, input)
        success = ok
        assert(input == vindex.clean(line):match("^%s*(.*)$"))
    end)

    assert(success == expected, line)
end

local function checkEmpty(expected)
    local recent, suggested, group = groups("")
    assert(group == "suggested")
    assert(recent[1] == expected)

    for _, rows in { recent, suggested } do
        for _, row in rows do
            assert(not row.verb and row.root)
            assert(index.complete({ row }, 1, "") == "")
            assert(index.pick(session.library, session, "", row, true) == nil)
        end
    end
end

checkEmpty(nil)
local recent, suggested, group = groups("reset ")
assert(#recent == 0 and group == "suggested")
local targets = {}

for _, row in suggested do
    if row.target then
        targets[row.flag] = true
    end
end

assert(targets.size and targets.position)

submit("set window.blur maybe", false)
assert(not session.usage and not session.verbUsage)
submit("s\ret WINDOW.\nBLUR f\talse\n", true)
submit("  set   window.blur  true", true)
assert(blur.value)
assert(session.verbUsage.set[blur.flag] and not session.usage)
checkEmpty(nil)
recent, suggested, group = groups("set ")
assert(#recent == 1 and recent[1] == blur and group == "suggested")
assert(not table.find(suggested, blur) and table.find(suggested, wide))
assert(index.complete(recent, 1, "", vindex.quote) == "")
index.used(session, profile)
checkEmpty(profile)
recent, suggested, group = groups("get ")
assert(#recent == 0 and group == "suggested" and table.find(suggested, blur))
submit("get window.width", true)
submit("   get window.width", true)
recent, suggested, group = groups("get ")
assert(#recent == 1 and recent[1] == wide and table.find(suggested, blur))
recent, suggested, group = groups("set wi")
assert(#recent == 0 and group == "results" and suggested[1] == blur and suggested[2] == wide)
recent, suggested, group = groups("get wi")
assert(#recent == 0 and group == "results" and suggested[1] == wide and suggested[2] == blur)
local _, plain = groups("wind")
local _, padded = groups("   wind")

assert(#plain == 2 and #padded == #plain and padded[1] == plain[1] and padded[2] == plain[2])
local _, valueRows, valueGroup, valueHint = groups("set window.blur ")
assert(valueGroup == "value" and not valueHint and #valueRows == 2)
local volume = addOption("volume", "Volume")
volume.vindexKind, volume.min, volume.max, volume.value = "slider", 0, 100, 25
local _, numbers, numberGroup, rangeHint = groups("set volume ")
assert(numberGroup == "value" and #numbers == 0 and rangeHint == "0–100, current 25")
session.setSize, session.resetPosition = window.setSize, window.resetPosition
submit("reset SIZE", true)
submit("reset position", true)
recent, suggested, group = groups("reset ")
assert(#recent == 2 and recent[1].flag == "position" and recent[2].flag == "size")
assert(recent[1].target and recent[2].target and group == "suggested")

for _, row in suggested do
    assert(not row.target)
end

session.toggleMaximize = window.toggleMaximize
submit("maximize", true)
checkEmpty(profile)
assert(session.maximized)
recent = groups("")
assert(#recent == 1 and recent[1] == profile)
assert(not session.usage.set and not session.usage.maximize and not session.usage.get and not session.usage.reset)
session.vindexCommands = false
recent = groups("")
assert(#recent == 1 and recent[1] == profile)
session.vindexCommands = true

session.dialog = window.dialog
local clock = session.usageClock
submit("delete window.blur", nil)

local function answer(accepted)
    local config = session.dialogConfig
    session.dialogConfig = nil
    local callback = if accepted then config.onYes else config.onNo

    if callback then
        callback()
    end
end

answer(false)
assert(session.library.options[blur.flag] == blur)
assert(session.usageClock == clock and not session.usage.delete)
session._deleteOption = function(self, option)
    self.library.options[option.flag] = nil
    return true
end

submit("delete window.blur", nil)
answer(true)
assert(session.usageClock == clock and not session.verbUsage.delete)
assert(not session.usage.delete and not session.library.options[blur.flag])
submit("get missing", false)
assert(session.usageClock == clock)
submit("set window.width maybe", false)
assert(session.usageClock == clock and not session.verbUsage.set[wide.flag])

for i = 1, 12 do
    index.used(session, addOption("extra" .. i, "Extra " .. i))
end

recent, suggested = groups("")
assert(#recent == 10 and recent[1].flag == "extra12" and recent[10].flag == "extra3")

for _, row in suggested do
    assert(not row.verb)
end

local function pending(line)
    local completed
    local ok = vindex.execute(vindex.parse(line), options, window, keys, function(success, _, silent)
        assert(not not silent == (line == "close"))
        completed = success
    end)

    assert(ok == nil and completed == nil)
    return function()
        window.dialogConfig.onYes()
        return completed
    end
end

pending(pick("delete per", false))
assert(options.period and window.dialogConfig.rememberFlag == deleteFlag)
assert(window.dialogConfig.description:find("session") and window.dialogConfig.description:find("reference"))
local confirm = pending(pick("delete per", false))
assert(confirm() and not options.period)
run("delete period", false)
late:setValue(true, true)
run("delete actions", true)
assert(not options.actions)
local closeRow

for i, row in suggestionsFor("c") do
    if row.verb == "close" then
        closeRow = i
    end
end

checkPick("c", true, "close", false, closeRow)
local close = pending(pick("c", false, closeRow))
assert(not window.destroyed and window.dialogConfig.rememberFlag == nil)
assert(window.dialogConfig.title == "Are you sure you want to close this window?")
assert(window.dialogConfig.description == "This destroys the window and its controls.")
close = pending("close")
assert(window.dialogConfig.rememberFlag == nil and close() and window.destroyed)

-- Run the real dialog with mock UI objects and explicit keyboard event ordering.
local roblox = require("@lune/roblox")
local keyCodes = {}

for _, name in { "Return", "KeypadEnter", "Escape", "Tab", "Left", "Right", "Up", "Down" } do
    keyCodes[name] = roblox.Enum.KeyCode[name]
end

local held = {}
local input = {
    GetFocusedTextBox = function()
        return nil
    end,
    IsKeyDown = function(_, key)
        return held[key] == true
    end,
    InputBegan = {},
    InputEnded = {},
    InputChanged = {},
    WindowFocusReleased = {},
    WindowFocused = {},
}

local objects = {}
local function new(class, properties, children)
    properties = properties or {}
    properties.ClassName = class

    if class == "ScreenGui" then
        properties.ResetOnSpawn = false
        properties.Enabled = properties.Enabled ~= false
    end

    properties.AbsoluteSize = class == "ScreenGui" and roblox.Vector2.new(1200, 800) or roblox.Vector2.new(320, 38)
    properties.AbsolutePosition = roblox.Vector2.zero
    properties.AbsoluteContentSize = roblox.Vector2.zero
    properties.AbsoluteWindowSize = roblox.Vector2.new(320, 48)
    properties.TextFits = true
    properties.TextBounds = roblox.Vector2.zero
    properties.InputBegan = {}
    properties.InputEnded = {}
    properties.SelectionGained = {}
    properties.SelectionLost = {}
    properties.Destroying = {}
    properties.Fire = function() end
    properties.MouseEnter = {}
    properties.MouseLeave = {}
    properties.Activated = {}
    properties.FocusLost = {}
    properties.signals = {}
    properties.attributes = {}
    table.insert(objects, properties)

    for _, child in children or {} do
        child.Parent = properties
    end

    function properties:GetChildren()
        local children = {}
        for _, object in objects do
            if object.Parent == self then
                table.insert(children, object)
            end
        end

        return children
    end

    function properties:FindFirstChildOfClass(className)
        for _, child in self:GetChildren() do
            if child.ClassName == className then
                return child
            end
        end
    end

    function properties:Destroy()
        self.Parent = nil
        self.destroyed = true
    end

    function properties:IsA(name)
        return name == "GuiObject" and self.ClassName ~= "UIListLayout" and self.ClassName ~= "UIFlexItem"
    end

    function properties:IsFocused()
        return self.focused
    end

    function properties:CaptureFocus()
        self.focused = true
    end

    function properties:ReleaseFocus()
        self.focused = false
    end

    function properties:GetPropertyChangedSignal(name)
        self.signals[name] = self.signals[name] or { Connect = function() end }
        return self.signals[name]
    end

    function properties:SetAttribute(name, value)
        self.attributes[name] = value
    end

    return properties
end

local heldMotions, lastPreset, timers = {}, {}, {}
local function completeMotion(root)
    local motion = assert(heldMotions[root])
    heldMotions[root] = nil
    motion.finish()
end

local modules = {
    ["../modules/creator"] = {
        new = new,
        activeFades = {},
        get = function(theme, key)
            return theme[key]
        end,
        resolveTheme = table.clone,
        setTheme = function(object, theme)
            local token = object.attributes.VineUITheme_BackgroundTransparency
            if token then
                object.BackgroundTransparency = theme[token]
            end
        end,
        addSignal = function(_, signal, callback)
            if signal then
                local previous = signal.fire
                signal.fire = function(...)
                    if previous then
                        previous(...)
                    end

                    callback(...)
                end
            end
        end,
        disconnect = function() end,
    },
    ["../modules/getIcon"] = function(_, _, properties)
        return new("ImageLabel", properties)
    end,
    ["../modules/vindex"] = vindex,
    ["./text"] = function(parent, config)
        local label = new("TextLabel", { Parent = parent, Name = config.name, Text = config.text })
        label.color, label.textSize = config.color, config.textSize
        return label
    end,
    ["../modules/searchIndex"] = index,
    ["../modules/scrollbar"] = function() end,
    ["../modules/backgroundBlur"] = function()
        return { update = function() end }
    end,
    ["../modules/tween"] = {
        play = function(object, props, preset)
            lastPreset[object.Parent] = preset
            if preset ~= "hide" or not object.Parent.holdHide then
                object.Value = props.Value
                local signal = object:GetPropertyChangedSignal("Value")

                if signal.fire then
                    signal.fire()
                end
            end

            local motion = { Completed = {} }
            function motion:Cancel()
                self.cancelled = true
                if heldMotions[object.Parent] == self then
                    heldMotions[object.Parent] = nil
                end
            end

            function motion.Completed:Once(callback)
                function motion.finish()
                    if not motion.cancelled and preset == "hide" and object.Parent.holdHide then
                        object.Value = props.Value
                        object:GetPropertyChangedSignal("Value").fire()
                    end

                    callback(
                        motion.cancelled and roblox.Enum.PlaybackState.Cancelled or roblox.Enum.PlaybackState.Completed
                    )
                end

                if preset == "hide" and object.Parent.holdHide then
                    heldMotions[object.Parent] = motion
                else
                    motion.finish()
                end
            end

            return motion
        end,
    },
}

local function loadModule(path)
    local source = require("@lune/fs").readFile("src/" .. path .. ".luau")
    return require("@lune/luau").load(source, {
        environment = {
            require = function(path)
                return modules[path]
            end,
            game = {
                GetService = function(_, name)
                    if name == "TextService" then
                        return {
                            GetTextBoundsAsync = function()
                                return roblox.Vector2.new(100, 18)
                            end,
                        }
                    end

                    assert(name == "UserInputService" or name == "RunService")
                    return input
                end,
            },
            Enum = {
                UserInputType = roblox.Enum.UserInputType,
                ScreenInsets = roblox.Enum.ScreenInsets,
                ScaleType = roblox.Enum.ScaleType,
                KeyCode = roblox.Enum.KeyCode,
                UIFlexMode = roblox.Enum.UIFlexMode,
                UIFlexAlignment = roblox.Enum.UIFlexAlignment,
                FillDirection = roblox.Enum.FillDirection,
                VerticalAlignment = roblox.Enum.VerticalAlignment,
                PlaybackState = roblox.Enum.PlaybackState,
                TextXAlignment = roblox.Enum.TextXAlignment,
                TextTruncate = roblox.Enum.TextTruncate,
                SortOrder = roblox.Enum.SortOrder,
                AutomaticSize = roblox.Enum.AutomaticSize,
                FontWeight = roblox.Enum.FontWeight,
                ApplyStrokeMode = roblox.Enum.ApplyStrokeMode,
                HorizontalAlignment = roblox.Enum.HorizontalAlignment,
            },
            task = {
                spawn = function(callback)
                    callback()
                end,
                delay = function(duration, callback)
                    local timer = { duration = duration }
                    function timer.fire()
                        assert(timers[timer])
                        timers[timer] = nil
                        callback()
                    end

                    timers[timer] = true
                    return timer
                end,
                cancel = function(timer)
                    timers[timer] = nil
                end,
                defer = function(callback)
                    callback()
                end,
            },
            Color3 = roblox.Color3,
            ColorSequence = roblox.ColorSequence,
            ColorSequenceKeypoint = roblox.ColorSequenceKeypoint,
            NumberSequence = roblox.NumberSequence,
            Vector2 = roblox.Vector2,
            UDim = roblox.UDim,
            UDim2 = roblox.UDim2,
        },
    })()
end

modules["./creator"] = modules["../modules/creator"]
modules["./tween"] = modules["../modules/tween"]

local function checkTheme(name, base, descriptionTransparency)
    local theme = loadModule("themes/" .. name)
    assert(theme["slider.track"] == base)
    assert(theme["switch.off"] == "slider.track")
    assert(theme["slider.trackTransparency"] == 0.88)
    assert(theme["toggle.offTransparency"] == 0.85)
    assert(theme["color.accent"] == roblox.Color3.fromHex("7C83FD"))
    assert(theme["switch.thumb"] == roblox.Color3.fromRGB(255, 255, 255))
    assert(theme["text.descriptionTransparency"] == descriptionTransparency)
end

checkTheme("light", roblox.Color3.fromRGB(0, 0, 0), 0.2)
checkTheme("dark", roblox.Color3.fromRGB(255, 255, 255), 0.25)

modules["../modules/visibilityFade"] = loadModule("modules/visibilityFade")
modules["../modules/interaction"] = loadModule("modules/interaction")
local createDialog = loadModule("components/dialog")
modules["./dialog"] = createDialog

local search = {
    show = function()
        return true
    end,
    setOpen = function()
        return {
            Completed = {
                Once = function(_, callback)
                    callback()
                end,
            },
        }
    end,
}

local dialogWindow = {
    getTheme = function()
        return {
            ["dialog.checkboxTransparency"] = 1,
            ["dialog.checkboxCheckedTransparency"] = 0,
            ["dialog.buttonTransparency"] = 0.9,
            ["dialog.buttonHoverTransparency"] = 0.78,
            ["dialog.buttonPressTransparency"] = 0.65,
            ["dialog.focusTransparency"] = 0.55,
            ["dialog.focusHoverTransparency"] = 0.43,
            ["dialog.focusPressTransparency"] = 0.3,
        }
    end,
    library = {
        safeCallback = function(_, _, callback)
            callback()
        end,
    },
}

local fade = {
    setTransparency = function(_, object, property, value)
        object[property] = value
    end,
}

local dialog = createDialog(dialogWindow, search, {}, fade)
local function find(parent, name)
    for _, child in parent:GetChildren() do
        if child.Name == name or child.ClassName == name then
            return child
        end
    end
end

local body = find(dialog.panel, "Content")
local remember = find(body, "Remember")
local box = find(remember, "Box")
local layout = find(body, "UIListLayout")
local actions = find(dialog.panel, "Actions")

assert(find(actions, "Yes").LayoutOrder < find(actions, "No").LayoutOrder)
assert(body.ClassName == "Frame" and body.ClipsDescendants == false)
assert(remember.Size == roblox.UDim2.new(1, 0, 0, 30) and remember.BackgroundTransparency == 1)
layout.AbsoluteContentSize = roblox.Vector2.new(300, 80)
dialog:resize(440, 200)
assert(dialog.panel.Size.Y.Offset == 170 and not find(dialog.panel, "ScrollingFrame"))
local preference = { window = dialogWindow, flag = "preference", vindexKind = "toggle" }
dialogWindow.library.options =
    { preference = preference, volume = { window = dialogWindow, flag = "volume", vindexKind = "slider" } }

for _, flag in { "missing", "volume", false } do
    assert(not dialog:open({ rememberFlag = flag }) and not dialog.active)
end

assert(dialog:open({ rememberFlag = "preference", description = string.rep("long ", 200) }))
assert(remember.Visible and find(remember, "TextLabel").Text == "Don't ask again")
layout.AbsoluteContentSize = roblox.Vector2.new(300, 600)
layout.signals.AbsoluteContentSize.fire()
local scroll = find(dialog.panel, "ContentScroll")
assert(scroll.ClassName == "ScrollingFrame" and body.Parent == scroll)
assert(scroll.CanvasSize.Y.Offset == 600 and scroll.Size.Y.Offset == 110)
assert(dialog.panel.Size.Y.Offset == 200)
dialog:resize(440, 700)
assert(body.Parent == dialog.panel and not find(dialog.panel, "ScrollingFrame"))
assert(dialog.panel.Size.Y.Offset == 690)
assert(not remember.MouseEnter.fire and not remember.MouseLeave.fire and not box.MouseEnter.fire)
assert(remember.BackgroundTransparency == 1 and box.BackgroundTransparency == 1)
remember.Activated.fire()
local check = find(box, "ImageLabel")
assert(check.ImageTransparency == 0 and find(check, "UIScale").Scale == 1)
assert(box.BackgroundTransparency == 0 and remember.BackgroundTransparency == 1)
remember.Activated.fire()
assert(check.ImageTransparency == 1 and box.BackgroundTransparency == 1)
remember.Activated.fire()
assert(box.BackgroundTransparency == 0)
remember.Activated.fire()
assert(box.BackgroundTransparency == 1)
assert(box.BackgroundTransparency == 1 and remember.BackgroundTransparency == 1)
assert(find(box, "UIStroke").Thickness == 1)
dialog:answer(false)
local yes, no = 0, 0
local config = {
    onYes = function()
        yes += 1
    end,
    onNo = function()
        no += 1
    end,
}

local yesButton, noButton = find(actions, "Yes"), find(actions, "No")
local mouse = { UserInputType = roblox.Enum.UserInputType.MouseButton1, KeyCode = roblox.Enum.KeyCode.None }
local touch = { UserInputType = roblox.Enum.UserInputType.Touch, KeyCode = roblox.Enum.KeyCode.None }

-- Model GuiButton.Activated on release inside the original target.
local function release(button, pointer, inside)
    if not inside then
        button.MouseLeave.fire()
    end

    if inside then
        button.InputEnded.fire(pointer)
        button.Activated.fire(pointer)
    end

    input.InputEnded.fire(pointer)
end

assert(dialog:open(config))
assert(not remember.Visible)
assert(yesButton.BackgroundTransparency == 0.55 and noButton.BackgroundTransparency == 0.9)
noButton.MouseEnter.fire()
assert(lastPreset[noButton] == "hover" and noButton.BackgroundTransparency == 0.78)
noButton.InputBegan.fire(mouse)
assert(lastPreset[noButton] == "press" and noButton.BackgroundTransparency == 0.65)
release(noButton, mouse, false)
assert(dialog.active and no == 0 and noButton.BackgroundTransparency == 0.9)
noButton.MouseEnter.fire()
dialog:handleKey(keyCodes.Return)
assert(yes == 1 and no == 0)

assert(dialog:open(config))
yesButton.MouseEnter.fire()
assert(yesButton.BackgroundTransparency == 0.43)
yesButton.InputBegan.fire(touch)
assert(yesButton.BackgroundTransparency == 0.3 and lastPreset[yesButton] == "press")
release(yesButton, touch, false)
assert(dialog.active and yes == 1 and yesButton.BackgroundTransparency == 0.55)
dialog:handleKey(keyCodes.Tab)
assert(noButton.BackgroundTransparency == 0.55 and yesButton.BackgroundTransparency == 0.9)
yesButton.InputBegan.fire(touch)
release(yesButton, touch, true)
assert(yes == 2 and not dialog.active)
assert(dialog:open(config))
noButton.InputBegan.fire(mouse)
release(noButton, mouse, true)
assert(no == 1 and not dialog.active)

local function focusLost(enterPressed)
    if enterPressed then
        assert(dialog:open(config))
    end
end

local function inputBegan(key)
    held[key] = true
    if dialog.active then
        dialog:handleKey(key)
    end
end

local function inputEnded(key)
    held[key] = nil
    input.InputEnded.fire({ KeyCode = key })
end

for _, key in { keyCodes.Return, keyCodes.KeypadEnter } do
    yes, no = 0, 0
    held[key] = true
    focusLost(true)
    inputBegan(key)
    assert(dialog.active and yes == 0 and no == 0)
    inputBegan(roblox.Enum.KeyCode.Space)
    inputEnded(roblox.Enum.KeyCode.Space)
    dialog:handleKey(key)
    assert(dialog.active and yes == 0 and no == 0)
    inputEnded(key)
    inputBegan(key)
    assert(not dialog.active and yes == 1 and no == 0)
    inputEnded(key)

    -- A click opens the dialog with neither Enter key held.
    assert(dialog:open(config))
    inputBegan(key)
    assert(not dialog.active and yes == 2 and no == 0)
    inputEnded(key)

    held[key] = true
    focusLost(true)
    inputBegan(keyCodes.Escape)
    assert(not dialog.active and no == 1)
    assert(dialog:open(config))
    inputEnded(keyCodes.Escape)
    inputBegan(key)
    assert(dialog.active and yes == 2 and no == 1)
    inputBegan(keyCodes.Tab)
    inputEnded(keyCodes.Tab)
    inputEnded(key)
    inputBegan(key)
    assert(not dialog.active and yes == 2 and no == 2)
    inputEnded(key)

    -- Closing without InputEnded must not block the next opening.
    held[key] = true
    focusLost(true)
    dialog:answer(false)
    held[key] = nil
    assert(dialog:open(config))
    inputBegan(key)
    assert(not dialog.active and yes == 3 and no == 3)
    inputEnded(key)

    held[key] = true
    focusLost(true)
    held[key] = nil
    input.WindowFocused.fire()
    inputBegan(keyCodes.Left)
    inputEnded(keyCodes.Left)
    inputBegan(key)
    assert(not dialog.active and yes == 3 and no == 4)
    inputEnded(key)
end

held[keyCodes.Return] = true
held[keyCodes.KeypadEnter] = true
focusLost(true)
inputBegan(keyCodes.Return)
inputEnded(keyCodes.Return)
inputBegan(keyCodes.KeypadEnter)
assert(dialog.active and yes == 3 and no == 4)
inputEnded(keyCodes.KeypadEnter)
inputBegan(keyCodes.Return)
assert(not dialog.active and yes == 4 and no == 4)

focusLost(true)
dialog:destroy()
assert(not dialog.active and yes == 4 and no == 4)
-- Exercise the actual search key handler after successful submissions.
local createSearch = loadModule("components/search")
session.corner = new("UICorner", {})
session.getTheme = dialogWindow.getTheme
session.ghostText = true
local panel = createSearch(session)
panel.opened = true
local editor = panel.input
local ghost = find(editor.Parent, "Ghost")

assert(editor.ClipsDescendants and ghost.ClipsDescendants)
assert(panel.historyIndex == nil and panel.draft == nil and panel.commands == nil and panel.recall == nil)
assert(index.recall == nil and session.commands == nil)
assert(debug.info(index.submit, "a") == 4 and debug.info(index.complete, "a") == 4)
assert(debug.info(index.pick, "a") == 6)

local function query(line)
    editor.Text = line
    editor.CursorPosition = #line + 1
    editor:CaptureFocus()
    panel:refresh()
end

query("")
assert(panel.selected == 1 and panel.entries[1] == recent[1])
assert(not ghost.Visible and ghost.Text == "" and editor.PlaceholderText == "Search by name or flag")

for _, key in { keyCodes.Tab, keyCodes.Right, keyCodes.Up, keyCodes.Down, keyCodes.Up } do
    panel:handleKey(key)
    assert(editor.Text == "" and not ghost.Visible and editor.PlaceholderText == "Search by name or flag")
end

assert(panel.selected == 1)
panel.buttons[2].AbsolutePosition = roblox.Vector2.new(0, 80)
panel:handleKey(keyCodes.Down)
assert(panel.selected == 2 and panel.list.CanvasPosition.Y > 0 and editor.Text == "")
panel:setSelected(#panel.entries)
panel:handleKey(keyCodes.Down)
assert(panel.selected == #panel.entries and editor.Text == "")
query("no matching name")
panel:handleKey(keyCodes.Up)
panel:handleKey(keyCodes.Down)
assert(editor.Text == "no matching name" and not panel.selected)

local function checkCompletion(line, expected, row)
    for _, key in { keyCodes.Tab, keyCodes.Right } do
        query(line)
        panel:setSelected(row or 1)
        panel:handleKey(key)
        assert(editor.Text == expected and editor.CursorPosition == #expected + 1, line)
        assert(panel.opened and not panel.dialog.active)
    end
end

checkCompletion("   s", "set ")
checkCompletion("   get wi", "get window.width")
checkCompletion("   set wi", "set window.width ")
checkCompletion("   set window.width ", "set window.width true")
checkCompletion("  set   window.width  t", "set   window.width  true")
checkCompletion("   pro", "   profile name")
checkCompletion("s", "set ")
checkCompletion("d", "delete ")
checkCompletion("get wi", "get window.width")
local _, flagRows = groups("get ")
checkCompletion("get ", "get " .. vindex.quote(flagRows[1].flag), 2)
checkCompletion("set window.width t", "set window.width true")
checkCompletion("set wi", "set window.width ")
checkCompletion("get ", "get window.width")
session.maximized = false
checkCompletion("max", "maximize")
assert(not session.maximized)
checkCompletion("cl", "close")
checkCompletion("pro", "profile name")
checkCompletion("get profile", 'get "profile name"')
query("   get wi")
assert(editor.Text == "   get wi" and editor.CursorPosition == 10)
assert(ghost.Visible and ghost.Text == "   get window.width")
query("  set window.width ")
assert(panel.groupName == "value" and #panel.entries == 2)
assert(ghost.Visible and ghost.Text == "  set window.width false")
query("   pro")
assert(ghost.Visible and ghost.Text == "   profile name")
query("   pRo")
assert(not ghost.Visible and ghost.Text == "")
query("get ")
assert(ghost.Visible and ghost.Text == "get window.width")
panel:setSelected(2)
assert(not ghost.Visible and ghost.Text == "")
query("set ")
assert(not ghost.Visible and ghost.Text == "")
query("set wi")
assert(ghost.Visible and ghost.Text == "set window.width")
query("d")
assert(ghost.Visible and ghost.Text == "delete")
query("get ")
panel:handleKey(keyCodes.Down)
assert(editor.Text == "get " and panel.selected == 2)
panel:handleKey(keyCodes.Up)
assert(editor.Text == "get " and panel.selected == 1)
query("get wi")
editor.CursorPosition = 3
panel:handleKey(keyCodes.Right)
assert(editor.Text == "get wi" and editor.CursorPosition == 3 and editor:IsFocused())
editor:ReleaseFocus()
editor.CursorPosition = #editor.Text + 1
panel:handleKey(keyCodes.Right)
assert(editor.Text == "get wi" and not editor:IsFocused())
query("pro")
editor.TextBounds = roblox.Vector2.new(400, 20)
editor.signals.TextBounds.fire()
assert(not ghost.Visible and ghost.Text == "")
query("")
local jumped
session.jumpToOption = function(_, flag)
    jumped = flag
    return true
end

session.library._notifySearchHistoryChanged = function() end
session.preferencesChanged = { Fire = function() end }
panel.setOpen = function(self, open)
    self.opened = open
end

query("     ")
assert(panel.groupName == "suggested" and panel.entries[1] == recent[1] and not panel.command)
assert(not ghost.Visible and ghost.Text == "")

for _, key in { keyCodes.Tab, keyCodes.Right } do
    panel:handleKey(key)
    assert(editor.Text == "     " and editor.CursorPosition == 6)
end

editor.FocusLost.fire(true)
assert(not jumped and panel.opened and editor.Text == "     ")
index.submit(session, "     ", keys, function()
    error("Whitespace must not submit a command")
end)

query("")
editor.FocusLost.fire(true)
assert(jumped == recent[1].flag and not panel.opened)
panel:destroy()

-- Exercise value rows through the real search component with an isolated control.
do
    local owner = table.clone(session)
    owner.library = { options = {}, searchHistory = {} }
    local control = { flag = "status", name = "Status", window = owner, root = {}, tab = {} }
    owner.library.options.status = control
    local valuePanel = createSearch(owner)
    valuePanel.opened = true
    local box = valuePanel.input
    local valueGhost = find(box.Parent, "Ghost")
    local line = "set status "

    local function finishLayout()
        for timer in timers do
            if timer.duration == 0 then
                timer.fire()
            end
        end
    end

    local function refresh(prefix)
        box.Text = line .. (prefix or "")
        box.CursorPosition = #box.Text + 1
        box:CaptureFocus()
        valuePanel:refresh()
    end

    local function checkRows(expected, selected)
        refresh()
        assert(#valuePanel.entries == #expected and valuePanel.selected == selected)

        for i, row in valuePanel.entries do
            local name, description, current = table.unpack(expected[i])
            assert(row.name == name and row.flag == name and row.prefix == "" and row.suggestion)
            assert(row.description == description and row.current == (current == true))
            local button = valuePanel.buttons[i]
            assert(button.Parent.Size.Y.Offset == (description and 48 or 30))
            local labels = {}

            for _, child in button:GetChildren() do
                if child.ClassName == "TextLabel" then
                    table.insert(labels, child)
                end
            end

            assert(#labels == (description and 2 or 1) and labels[1].Text == name)
            if description then
                assert(labels[2].Text == description and labels[2].textSize == 12)
                assert(labels[2].color == "search.commandDescription")
            end
        end

        assert(valueGhost.Visible and valueGhost.Text == line .. expected[selected][1])
    end

    control.vindexKind, control.value, control.defaultValue = "toggle", true, false
    checkRows({ { "true", "selected", true }, { "false", "default" } }, 1)
    control.value = false
    checkRows({ { "true" }, { "false", "default", true } }, 2)
    control.defaultValue = nil
    checkRows({ { "true" }, { "false", "selected", true } }, 2)

    control.vindexKind = "dropdown"
    control.options = { "idle", "runner", "running", "run" }
    control.value, control.defaultValue = 3, 1
    checkRows({ { "idle", "default" }, { "runner" }, { "running", "selected", true }, { "run" } }, 3)
    local buttons = valuePanel.buttons

    local function layoutRows()
        local y = 20 - valuePanel.list.CanvasPosition.Y
        for _, button in buttons do
            local height = button.Parent.Size.Y.Offset
            button.AbsolutePosition = roblox.Vector2.new(0, y)
            button.AbsoluteSize = roblox.Vector2.new(320, height)
            y += height + 4
        end
    end

    layoutRows()
    finishLayout()
    assert(valuePanel.list.CanvasPosition.Y == 106)
    layoutRows()
    valuePanel:handleKey(keyCodes.Up)
    assert(valuePanel.selected == 2 and valuePanel.list.CanvasPosition.Y == 72 and valueGhost.Text == line .. "runner")
    layoutRows()
    valuePanel:handleKey(keyCodes.Down)
    assert(valuePanel.selected == 3 and valuePanel.list.CanvasPosition.Y == 106)
    buttons[1].MouseEnter.fire()
    assert(valuePanel.selected == 1 and valueGhost.Text == line .. "idle")
    refresh("r")
    assert(valuePanel.selected == 1 and valueGhost.Text == line .. "runner")
    valuePanel:handleKey(keyCodes.Down)
    local filtered = valuePanel.buttons
    refresh("ru")
    assert(valuePanel.buttons == filtered and valuePanel.selected == 1 and valueGhost.Text == line .. "runner")
    refresh("run")
    assert(valuePanel.selected == 1 and valuePanel.entries[1].flag == "run" and not valueGhost.Visible)
    assert(valuePanel.entries[2].flag == "runner" and valuePanel.entries[3].current)
    refresh("ru")
    assert(valuePanel.selected == 1 and valueGhost.Text == line .. "runner")
    assert(valuePanel.entries[2].current)
    assert(valuePanel.buttons ~= filtered)
    refresh()
    assert(valuePanel.selected == 3 and valueGhost.Text == line .. "running")

    for _, keyCode in { keyCodes.Tab, keyCodes.Right } do
        refresh()
        valuePanel:handleKey(keyCode)
        assert(box.Text == line .. "running")
    end

    local applied = 0
    function control:setValue(value, notify)
        assert(notify and value == self.value)
        applied += 1
    end

    local message
    function owner:notify(notification)
        message = notification.text
    end

    function valuePanel:setOpen(open)
        self.opened = open
    end

    refresh()
    box.FocusLost.fire(true)
    assert(message == "status = running" and applied == 1 and not valuePanel.opened)
    valuePanel.opened = true

    control.defaultValue = 3
    checkRows({ { "idle" }, { "runner" }, { "running", "default", true }, { "run" } }, 3)
    control.options = { "one", 42, "two", "three", "four", "five" }
    control.multi, control.value, control.defaultValue = true, { 5, 3, 4 }, { 1, 4, 6 }
    checkRows({
        { "one", "default" },
        { "two", "selected", true },
        { "three", "default", true },
        { "four", "selected", true },
        { "five", "default" },
    }, 2)
    refresh("one, ")
    assert(valuePanel.selected == 1 and valueGhost.Text == line .. "one, one")
    control.value = { 2 }
    refresh()
    assert(valuePanel.selected == 1 and not valuePanel.entries[1].current)

    control.multi, control.vindexKind = false, "keybind"
    control.value, control.defaultValue = roblox.Enum.KeyCode.Space, roblox.Enum.KeyCode.LeftControl
    refresh()
    local previous = ""

    for i, row in valuePanel.entries do
        assert(previous < row.name)
        previous = row.name

        if row.name == "Space" then
            assert(row.current and row.description == "selected" and valuePanel.selected == i and i > 1)
        elseif row.name == "LeftControl" then
            assert(not row.current and row.description == "default")
        else
            assert(not row.current and not row.description)
        end
    end

    assert(valueGhost.Text == line .. "Space")
    control.vindexKind = "colorPicker"
    control.value, control.defaultValue = roblox.Color3.fromHex("ABCDEF"), roblox.Color3.fromHex("123456")
    checkRows({ { "#ABCDEF", "selected", true } }, 1)
    control.defaultValue = roblox.Color3.fromHex("abcdef")
    checkRows({ { "#ABCDEF", "default", true } }, 1)
    valuePanel:destroy()
    finishLayout()
end

-- Exercise the real window, search, notification stack and visibility fades.
local fs = require("@lune/fs")

for _, filename in fs.readDir("src/components") do
    local source = fs.readFile("src/components/" .. filename)
    assert(not source:find("hintGui") and not source:find("hintStack") and not source:find("VineUIRestoreHint"))
end

local function noop() end
modules["../themes"] = { default = "light", light = dialogWindow:getTheme(), dark = dialogWindow:getTheme() }
modules["../themes"].dark["notification.transparency"] = 0.4
modules["./search"] = createSearch
modules["./notification"] = loadModule("components/notification")
modules["./dragHandle"] = function(owner)
    owner.cancelDrag = noop
end

modules["./header"] = function()
    return { update = noop, disconnect = noop }
end

modules["./statusBar"] = function()
    return {
        setMode = noop,
        setSize = noop,
        setTheme = noop,
        setMessage = noop,
        setState = function()
            return true
        end,
    }
end

modules["./resizeHandles"] = function()
    return { stop = noop, setEnabled = noop }
end

modules["./snapPreview"] = noop
local createWindow = loadModule("components/window")

local function makeWindow()
    local parent = new("Folder")
    local lib = {
        options = {},
        searchHistory = {},
        safeCallback = dialogWindow.library.safeCallback,
        _notifyOptionChanged = noop,
    }

    local win = createWindow(parent, {
        defaultTab = false,
        minimizeKey = roblox.Enum.KeyCode.LeftControl,
        displayOrder = 42,
    }, lib)
    local stack = win.notifications
    assert(win.confirmFlags[deleteFlag] and not win.confirmFlags["dont_ask_again.close"])
    assert(not lib.options["dont_ask_again.close"] and not win.confirmFlags[deleteFlag].value)
    assert(#parent:GetChildren() == 2 and stack.gui.Parent == win.gui.Parent)
    assert(stack.gui.Name == "VineUINotifications" and stack.gui.DisplayOrder == 43)
    assert(stack.gui.ScreenInsets == win.gui.ScreenInsets and stack.gui.ResetOnSpawn == win.gui.ResetOnSpawn)
    assert(stack.root.Parent == stack.gui and stack.gui.Enabled)
    return win, stack
end

local function enter(win, line)
    local search = win.search
    win:toggleSearch()
    search.input.Text = line
    search.input.signals.Text.fire()
    search.input.FocusLost.fire(true)
end

do
    local win, stack = makeWindow()
    local first = win:notify({ title = "Original", duration = false })

    win.gui.Enabled = false
    assert(stack.gui.Enabled and stack.root.Visible and not first.closed)
    win.gui.Enabled = true
    win:setVisibility(false)
    win:setVisibility(false)
    assert(not win.gui.Enabled and stack.gui.Enabled and stack.root.Visible and not first.closed)
    assert(#stack.entries == 2 and #stack.gui.Parent:GetChildren() == 2)
    local hidden = stack.entries[2]
    assert(hidden.title.Text == "VineUI hidden" and hidden.message.Text == "Press Left Ctrl to show the window")
    assert(hidden.timer.duration == 3.5 and first.root.Interactable ~= false)
    local timer = hidden.timer
    win:setVisibility(true)
    assert(hidden.closed and not timers[timer] and #stack.entries == 1 and stack.entries[1] == first)
    enter(win, "hide")
    assert(#stack.entries == 2 and stack.entries[2].title.Text == "VineUI hidden")
    win:setVisibility(true)
    win:clearNotifications()
    assert(#stack.entries == 0 and not stack.gui.destroyed)
    enter(win, "  hide")
    assert(#stack.entries == 1 and stack.entries[1].title.Text == "VineUI hidden")
    win:setVisibility(true)
    enter(win, "   get " .. deleteFlag)
    assert(#stack.entries == 1 and stack.entries[1].title.Text == "Vindex")
    win:clearNotifications()
    win.toggleMaximize = function()
        return true
    end

    for _, line in { "set " .. deleteFlag .. " true", "get " .. deleteFlag, "maximize", "hide extra" } do
        enter(win, line)
        assert(
            #stack.entries == 1 and stack.entries[1].title.Text == (line == "hide extra" and "Vindex error" or "Vindex")
        )

        win:clearNotifications()
        win.search:setOpen(false)
    end

    local entry = win:notify({ title = "Persistent" })
    local pendingTimer = entry.timer

    win.surface.holdHide = true
    win:destroy()
    assert(win.destroyed and win.gui.destroyed and stack.gui.destroyed and entry.closed and not timers[pendingTimer])
    assert(not heldMotions[win.surface] and #stack.entries == 0 and not win:close())
end

do
    local win, stack = makeWindow()
    win:setTheme("dark")
    win:setBlur(false)
    local scale = stack.scale.Scale
    local first = win:notify({ title = "Original", duration = false })

    win.confirmFlags[deleteFlag]:setValue(true, true)
    win.surface.holdHide = true
    local prompt = win.search.dialog
    local content = find(prompt.panel, "Content")

    for attempt = 1, 2 do
        enter(win, "  close")

        assert(prompt.active and not heldMotions[win.surface])
        assert(find(content, "Title").Text == "Are you sure you want to close this window?")
        assert(not find(content, "Remember").Visible)
        prompt:answer(attempt == 2)
    end

    assert(not win.search.opened and not win.search.dialog.active)
    assert(heldMotions[win.surface] and not win.destroyed and #stack.entries == 1 and not win:close())
    win:setVisibility(true)
    assert(not win.visible)
    win:onDestroy(function()
        assert(#stack.entries == 2 and stack.entries[2].message.Text == "Window closed.")
        assert(not win.gui.destroyed and not stack.gui.destroyed)
    end)

    completeMotion(win.surface)
    assert(win.destroyed and win.gui.destroyed and not win:close() and not stack.gui.destroyed)
    local closed = stack.entries[2]
    assert(closed.title.Text == "VineUI" and closed.timer.duration == 4.5)
    assert(stack.scale.Scale == scale and stack:getTheme() ~= win:getTheme() and not stack.blurEnabled)
    win.activeTheme["notification.transparency"] = 0
    win.getTheme = function()
        error("Destroyed window theme")
    end

    win.gui.AbsoluteSize = nil
    stack.gui.signals.AbsoluteSize.fire()
    assert(stack:getTheme()["notification.transparency"] == 0.4 and stack.scale.Scale == scale)
    closed.root.holdHide = true
    closed.timer.fire()
    first.closeButton.Activated.fire()
    assert(#stack.entries == 0 and not stack.gui.destroyed)
    completeMotion(closed.root)
    assert(stack.gui.destroyed)
end

do
    local win, stack = makeWindow()
    assert(win:dialog({ title = "Confirm" }))
    win.surface.holdHide = true
    assert(win:close() and not win:close())
    assert(not win.search.dialog.active and not win.search.opened and #stack.entries == 0)
    local motion = heldMotions[win.surface]
    win:destroy()
    assert(win.destroyed and stack.gui.destroyed and motion.cancelled)
    motion.finish()
    assert(#stack.entries == 0 and not win:close())
end

do
    local win, stack = makeWindow()
    win.surface.holdHide = true
    assert(win:close({ notify = false }) and #stack.entries == 0)
    completeMotion(win.surface)
    assert(win.destroyed and stack.gui.destroyed and #stack.entries == 0)
end

do
    local win, stack = makeWindow()
    win.surface.holdHide = true
    win:setVisibility(false)
    local motion = heldMotions[win.surface]
    assert(win:close() and heldMotions[win.surface] == motion)
    completeMotion(win.surface)
    assert(win.destroyed and #stack.entries == 2 and stack.entries[2].message.Text == "Window closed.")
    stack:clear()
    assert(stack.gui.destroyed)
end

-- Exercise registration through the real tab and search with the existing UI mocks.
do
    local elements = {}
    modules["../elements"] = elements
    modules["../modules/controlMetrics"] = loadModule("modules/controlMetrics")
    modules["../components/field"] = loadModule("components/field")

    for _, name in { "button", "textInput", "switch", "rangeSlider", "dropdownControl" } do
        local component = loadModule("components/" .. name)
        modules["./" .. name] = component
        modules["../components/" .. name] = component
    end

    for _, name in { "toggle", "slider", "keybind", "colorPicker", "dropdown", "input", "card", "label" } do
        elements[name] = loadModule("elements/" .. name)
    end

    elements.inputBox = elements.input
    local win = makeWindow()
    local tab = loadModule("components/tab")(win, win.body, "settings", "Settings: controls")
    local lib, panel = win.library, win.search

    panel:setOpen(true)
    assert(vindex.propertySeparator == ":")
    local cases = {
        { "addToggle", "status.indicator", { title = "Status: active" } },
        { "addSlider", "run speed", { min = 0, max = 10, value = 5 } },
        { "addKeybind", 'key "A"', { value = roblox.Enum.KeyCode.A } },
        { "addColorPicker", "accent_color", { value = roblox.Color3.fromRGB(1, 2, 3) } },
        { "addDropdown", "chế độ", { options = { "Mode: A", "Mode: B" }, value = 2 } },
        { "addInputBox", "message", { value = "Time: 12:30" } },
    }

    local function checkUnchanged(current, previous)
        for key, value in previous do
            assert(current[key] == value)
        end

        for key, value in current do
            assert(previous[key] == value)
        end
    end

    for _, case in cases do
        local method, valid, config = table.unpack(case)
        local add = tab[method]

        assert(vindex.validateFlag(valid) == true)
        for _, flag in { "a:b", ":x", "x:", "x:y:z", valid .. ":" } do
            local expected = ('Option flag "%s" cannot contain ":" (reserved for flag:property)'):format(flag)
            local ok, reason = vindex.validateFlag(flag)

            assert(ok == false and reason == expected)
            lib.deletedOptions[flag] = { flag = flag }
            local before = table.clone(lib.options)
            local flags = table.clone(tab.flags)
            local confirmations = table.clone(win.confirmFlags)
            local deleted = table.clone(lib.deletedOptions)
            local rows = table.clone(panel.entries)
            local buttons = table.clone(panel.buttons)
            local order, count = tab.order, #objects
            local named = table.clone(config)

            named.flag = flag
            for _, args in { { flag, config }, { named } } do
                local success, message = pcall(add, tab, table.unpack(args))
                assert(not success and message == expected)
                checkUnchanged(lib.options, before)
                checkUnchanged(tab.flags, flags)
                checkUnchanged(win.confirmFlags, confirmations)
                checkUnchanged(lib.deletedOptions, deleted)
                checkUnchanged(panel.entries, rows)
                checkUnchanged(panel.buttons, buttons)
                assert(tab.order == order and #objects == count)
            end
        end

        local option = add(tab, valid, config)
        assert(lib.options[valid] == option and tab.flags[valid] == option)
        assert(table.find(panel.entries, option))
    end

    local dropdown = lib.options["chế độ"]
    assert(dropdown.options[dropdown.value] == "Mode: B")
    assert(lib.options.message.value == "Time: 12:30")
    local multi = tab:addDropdown({ multi = true, options = { "Mode: A", "Mode: B" }, value = { "Mode: B" } })
    assert(multi.value[1] == 2)
    local section = tab:addSection({ title = "Settings: display" })
    assert(section.title == "Settings: display")
    local unflagged = section:addToggle({ title = "Status: ready" })
    assert(unflagged.flag == nil and unflagged.name == "Status: ready")

    local preference = win.confirmFlags[deleteFlag]
    assert(vindex.validateFlag(deleteFlag) and lib.options[preference.storageKey] == preference)
    local toggle = tab:addToggle({ flag = deleteFlag, title = "Skip delete confirmation" })
    assert(win.confirmFlags[deleteFlag] == toggle and lib.options[toggle.storageKey] == toggle)
    assert(tab.flags[toggle.storageKey] == toggle and not lib.options[deleteFlag .. ".2"])

    panel:setOpen(false)
    local prompt = panel.dialog
    local checkbox = find(find(prompt.panel, "Content"), "Remember")

    local function askDelete()
        enter(win, "delete status.indicator")
        assert(prompt.active and checkbox.Visible and lib.options["status.indicator"])
        checkbox.Activated.fire()
    end

    askDelete()
    find(find(prompt.panel, "Actions"), "No").Activated.fire()
    assert(not toggle.value and lib.options["status.indicator"])
    askDelete()
    prompt:handleKey(keyCodes.Escape)
    assert(not toggle.value and lib.options["status.indicator"])
    askDelete()
    input.InputBegan.fire({
        UserInputType = mouse.UserInputType,
        KeyCode = mouse.KeyCode,
        Position = roblox.Vector2.new(-1, -1),
    })

    assert(not prompt.active and not toggle.value and lib.options["status.indicator"])
    askDelete()
    find(find(prompt.panel, "Actions"), "Yes").Activated.fire()
    assert(toggle.value and not lib.options["status.indicator"])
    enter(win, "delete accent_color")
    assert(not prompt.active and not lib.options.accent_color)

    enter(win, "close")
    assert(prompt.active and not checkbox.Visible)
    prompt:answer(false)
    enter(win, "set " .. deleteFlag .. " false")
    enter(win, "delete message")
    assert(prompt.active and checkbox.Visible and not toggle.value)
    prompt:answer(false)

    win:clearNotifications()
    assert(vindex.validateFlag(deleteFlag .. ".2"))
    assert(win:close({ notify = false }))
end

assert(not next(timers))
print("Vindex, keyboard, dialog, window and notification lifecycle tests passed.")
