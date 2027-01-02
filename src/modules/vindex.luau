local vindex = {}
vindex.verbs = {
    set = "Change a control value",
    get = "Read a control value",
    reset = "Restore a default value, size or position",
    delete = "Remove a control for this session",
    hide = "Hide the window",
    maximize = "Maximize or restore the window",
    close = "Destroy the window",
}

vindex.actions = { hide = true, maximize = true, close = true }
vindex.rememberPrefix = "dont_ask_again."
vindex.propertySeparator = ":"

function vindex.validateFlag(flag)
    if flag:find(vindex.propertySeparator, 1, true) then
        return false, ('Option flag "%s" cannot contain ":" (reserved for flag:property)'):format(flag)
    end

    return true
end

local function preference(window, flag, key, value)
    local library = window.library
    local option = {
        flag = flag,
        storageKey = key,
        name = flag,
        window = window,
        value = value,
        defaultValue = false,
        save = true,
        vindexKind = "toggle",
    }

    function option:setValue(nextValue, notify)
        if type(nextValue) ~= "boolean" then
            return false
        end

        if self.value ~= nextValue then
            self.value = nextValue
            if notify ~= false and library.options[key] == self then
                library:_notifyOptionChanged(key, self)
            end
        end

        return true
    end

    return option
end

function vindex.registerConfirmation(window, flag, toggle)
    local options = window.library.options
    local previous = window.confirmFlags[flag]
    local existing = options[flag]

    if not previous and existing and existing.window == window and existing.vindexKind == "toggle" then
        previous = existing
    end

    local key, suffix = previous and (previous.storageKey or flag) or flag, 1
    while not previous and options[key] do
        suffix += 1
        key = flag .. "." .. suffix
    end

    local option = toggle or previous or preference(window, flag, key, false)
    option.storageKey = key
    option.defaultValue = false
    option.save = true
    options[key] = option
    window.confirmFlags[flag] = option

    if toggle and previous and previous.value ~= toggle.value then
        toggle:setValue(previous.value, true)
    end

    return option
end

function vindex.detachConfirmation(window, toggle)
    local flag, key = toggle.flag, toggle.storageKey
    local option = preference(window, flag, key, toggle.value)

    window.library.options[key] = option
    window.confirmFlags[flag] = option
end

function vindex.copy(value)
    if type(value) ~= "table" then
        return value
    end

    local result = {}
    for key, item in value do
        result[key] = vindex.copy(item)
    end

    return result
end

local booleans = { ["true"] = true, ["false"] = false, on = true, off = false }

function vindex.quote(value)
    if value == "" or value:find('[%s,"]') then
        return '"' .. value:gsub('"', '""') .. '"'
    end

    return value
end

-- Read a flag or dropdown label. A doubled quote inside a quoted token is literal.
local function token(input)
    if input:sub(1, 1) ~= '"' then
        local value, rest = input:match("^([^%s,]*)(.*)$")
        return value, rest, true
    end

    local parts, start = {}, 2
    while true do
        local stop = input:find('"', start, true)
        if not stop then
            table.insert(parts, input:sub(start))
            return table.concat(parts), "", false
        end

        table.insert(parts, input:sub(start, stop - 1))
        if input:sub(stop + 1, stop + 1) ~= '"' then
            return table.concat(parts), input:sub(stop + 1), true
        end

        table.insert(parts, '"')
        start = stop + 2
    end
end

function vindex.clean(input)
    return (input:gsub("[\n\r\t]", ""))
end

function vindex.query(input)
    return (vindex.clean(input):gsub("^%s+", ""))
end

function vindex.parse(input, submitting)
    input = vindex.query(input)
    local verb, space, tail = input:match("^(%S+)(%s*)(.*)$")
    verb = verb and verb:lower()

    if not vindex.verbs[verb] then
        return nil
    end

    if vindex.actions[verb] then
        return { verb = verb, raw = tail, error = tail ~= "" and verb .. " takes no arguments." or nil }
    elseif space == "" and not submitting then
        -- Keep a bare verb in the suggestion list until the user submits it.
        return nil
    end

    local flag, rest, closed = token(tail)
    local command = { verb = verb, flag = flag, raw = tail }

    if not closed then
        command.error = "Close the quoted flag."
    elseif rest:match("^%s") then
        command.value = rest:match("^%s+(.*)$")
    elseif rest ~= "" then
        command.error = "Expected a space after the flag."
    end

    return command
end

function vindex.resolve(options, window, flag)
    local exact = (window.confirmFlags and window.confirmFlags[flag]) or options[flag]
    if exact and exact.window == window then
        return exact
    end

    local found
    for _, option in options do
        local name = option.flag
        if option.window == window and name:lower() == flag:lower() then
            if found then
                return nil, "Ambiguous flag. Use the exact capitalization."
            end

            found = option
        end
    end

    return found
end

local function nearby(options, window, flag)
    local best, distance
    -- Bound edit-distance work for long pasted flags.
    local query = flag:lower():sub(1, 64)

    for _, option in options do
        local name = option.flag
        if option.window ~= window or not option.tab or not option.root then
            continue
        end

        local candidate = name:lower():sub(1, 64)
        local row = {}

        for i = 0, #query do
            row[i] = i
        end

        for i = 1, #candidate do
            local previous = row[0]
            row[0] = i

            for j = 1, #query do
                local cost = candidate:byte(i) == query:byte(j) and 0 or 1
                local old = row[j]

                row[j] = math.min(old + 1, row[j - 1] + 1, previous + cost)
                previous = old
            end
        end

        local score = row[#query]
        if not distance or score < distance or (score == distance and name < best) then
            best, distance = name, score
        end
    end

    if best and distance <= math.max(2, #query / 2) then
        return " Did you mean " .. vindex.quote(best) .. "?"
    end

    return ""
end

local function dropdownValue(option, raw)
    local indices = {}
    while true do
        local label, rest, closed = token(raw)
        if not closed or (rest ~= "" and not rest:match("^%s*,%s*")) then
            return nil, "Quote option names containing spaces."
        end

        local index = table.find(option.options, label)
        if not index then
            for i, name in option.options do
                if type(name) == "string" and name:lower() == label:lower() then
                    index = i
                    break
                end
            end
        end

        if not index then
            return nil, "Unknown option: " .. vindex.quote(label)
        end

        table.insert(indices, index)
        if rest == "" then
            return option.multi and indices or index
        end

        if not option.multi then
            return nil, "Choose one option."
        end

        raw = rest:match("^%s*,%s*(.*)$")
        if raw == "" then
            return nil, "Expected an option after the comma."
        end
    end
end

local function convert(option, raw, keys)
    local kind = option.vindexKind
    if kind == "input" then
        if raw == '""' then
            return ""
        end

        return raw
    end

    raw = raw:match("^(.-)%s*$")
    if kind == "toggle" then
        return booleans[raw:lower()], "Expected true, false, on or off."
    elseif kind == "slider" then
        local number = tonumber(raw)
        if number and math.abs(number) < math.huge then
            return number
        end

        return nil, "Expected a finite number."
    elseif kind == "dropdown" then
        return dropdownValue(option, raw)
    elseif kind == "colorPicker" then
        return raw:match("^#?%x%x%x%x%x%x$"), "Expected #RRGGBB or RRGGBB."
    elseif kind == "keybind" then
        return keys[raw:lower()], "Unknown Enum.KeyCode: " .. raw
    end

    return nil, "Unsupported control."
end

local function display(option)
    local value = option.value
    if option.vindexKind == "dropdown" then
        if not option.multi then
            return vindex.quote(tostring(option.options[value]))
        end

        local labels = {}
        for _, index in value do
            table.insert(labels, vindex.quote(tostring(option.options[index])))
        end

        return #labels > 0 and table.concat(labels, ", ") or "(none)"
    elseif option.vindexKind == "colorPicker" then
        return "#" .. value:ToHex():upper()
    elseif option.vindexKind == "keybind" then
        return value.Name
    elseif value == "" then
        return '""'
    end

    return tostring(value)
end

local function dropdownPrefix(option, raw)
    while option.multi do
        local _, rest = token(raw)
        local nextValue = rest:match("^%s*,%s*(.*)$")

        if not nextValue then
            break
        end

        raw = nextValue
    end

    return raw
end

function vindex.suggest(option, raw, keys)
    local kind = option.vindexKind
    local matches = {}
    local current, default = option.value, option.defaultValue

    if kind == "dropdown" then
        raw = dropdownPrefix(option, raw)
    end

    local prefix = raw:lower()
    local function add(name, selected, isDefault)
        local lower = name:lower()
        if lower:sub(1, #prefix) ~= prefix then
            return
        end

        local row = {
            name = name,
            flag = name,
            suggestion = true,
            prefix = raw,
            current = selected,
            description = isDefault and "default" or selected and "selected" or nil,
        }

        if prefix ~= "" and lower == prefix then
            table.insert(matches, 1, row)
        else
            table.insert(matches, row)
        end
    end

    if kind == "toggle" then
        add("true", current == true, default == true)
        add("false", current == false, default == false)
    elseif kind == "slider" then
        return ("%g–%g, current %g"):format(option.min, option.max, option.value + 0), {}, raw
    elseif kind == "dropdown" then
        local function contains(value, index)
            if option.multi then
                return type(value) == "table" and table.find(value, index) ~= nil
            end

            return value == index
        end

        for index, label in option.options do
            if type(label) == "string" then
                add(vindex.quote(label), contains(current, index), contains(default, index))
            end
        end
    elseif kind == "keybind" then
        local sorted = {}
        for _, key in keys do
            table.insert(sorted, key)
        end

        table.sort(sorted, function(a, b)
            return a.Name < b.Name
        end)

        for _, key in sorted do
            add(key.Name, key == current, key == default)
        end
    elseif kind == "input" then
        return 'Text · use "" to clear', {}, raw
    elseif kind == "colorPicker" then
        local color = display(option)
        local hint = "Hex · #RRGGBB · current " .. color

        if color:sub(1, #raw) == raw then
            add(color, true, default ~= nil and "#" .. default:ToHex():upper() == color)
        end

        return hint, matches, raw
    end

    local hint
    if kind == "keybind" then
        hint = "Key name · current " .. (current and display(option) or "(none)")
    elseif option.multi then
        hint = "Separate options with commas"
    elseif #matches == 0 then
        hint = "No matching values"
    end

    return hint, matches, raw
end

function vindex.confirmAction(window, option, finished)
    local function run()
        if not option then
            window:close()
            return true, "Window closed.", true
        elseif window:_deleteOption(option) then
            return true, "Deleted " .. option.flag .. " for this session."
        end

        return false, "The control is no longer available."
    end

    local flag = option and vindex.rememberPrefix .. "delete"
    local remember = flag and window.confirmFlags and window.confirmFlags[flag]

    if remember and remember.value then
        return run()
    end

    local accepted = window:dialog({
        title = option and "Delete " .. option.flag .. "?" or "Are you sure you want to close this window?",
        description = option
                and "This deletes the control for this session only. Code holding a reference to it may fail."
            or "This destroys the window and its controls.",
        rememberFlag = flag,
        onYes = function()
            local ok, message, silent = run()
            if finished then
                finished(ok, message, silent)
            end
        end,
    })

    if not accepted then
        return false, "Could not open confirmation."
    end

    return nil
end

function vindex.execute(command, options, window, keys, finished)
    if command.error then
        return false, command.error
    end

    local verb = command.verb
    if verb == "hide" then
        window:setVisibility(false)
        return true, "Window hidden.", true
    elseif verb == "maximize" then
        if window:toggleMaximize() == false then
            return false, "Could not change the window size."
        end

        return true, "Window size changed."
    elseif verb == "close" then
        return vindex.confirmAction(window, nil, finished)
    end

    if command.flag == "" then
        local usage = verb .. " <flag>" .. (verb == "set" and " <value>" or "")
        return false, "Expected a flag. Usage: " .. usage
    end

    if verb ~= "set" and command.value and command.value ~= "" then
        return false, verb .. " takes only a flag."
    end

    local target = command.flag:lower()
    if verb == "reset" and (target == "size" or target == "position") then
        local applied
        if target == "size" then
            applied = window:setSize()
        else
            applied = window:resetPosition()
        end

        if applied == false then
            return false, "Could not reset window " .. target .. "."
        end

        return true, "Reset window " .. target .. "."
    end

    local option, reason = vindex.resolve(options, window, command.flag)
    if not option then
        return false, reason or "Unknown flag: " .. command.flag .. "." .. nearby(options, window, command.flag)
    end

    local value, warning
    if command.verb == "set" then
        if not command.value or command.value == "" then
            return false, "Expected a value for " .. option.flag .. "."
        end

        value, reason = convert(option, command.value, keys)
        if value == nil then
            return false, reason
        end

        if option.vindexKind == "slider" and (value < option.min or value > option.max) then
            warning = (" (outside %g to %g, clamped)"):format(option.min, option.max)
        end
    elseif verb == "reset" then
        if option.defaultValue == nil then
            return false, "No default recorded for " .. option.flag .. "."
        end

        value = vindex.copy(option.defaultValue)
    elseif verb == "delete" then
        if option.flag:lower():sub(1, #vindex.rememberPrefix) == vindex.rememberPrefix then
            return false, "Cannot delete a confirmation flag."
        end

        return vindex.confirmAction(window, option, finished)
    elseif command.verb ~= "get" then
        return false, "Unknown command."
    end

    if value ~= nil and option:setValue(value, true) == false then
        return false, "Could not update " .. option.flag .. "."
    end

    return true, option.flag .. " = " .. display(option) .. (warning or "")
end

return vindex
