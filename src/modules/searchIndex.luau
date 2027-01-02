local vindex = require("./vindex")
local searchIndex = {}

function searchIndex.used(window, name, flag)
    window.usageClock = (window.usageClock or 0) + 1

    if flag then
        window.verbUsage = window.verbUsage or {}
        window.verbUsage[name] = window.verbUsage[name] or {}
        window.verbUsage[name][flag] = window.usageClock
    else
        window.usage = window.usage or {}
        window.usage[name] = window.usageClock
    end
end

function searchIndex.submit(window, input, keys, finished)
    input = vindex.query(input)
    local command = vindex.parse(input, true)

    if not command then
        return
    end

    local verb, flag = command.verb, command.flag
    local options = window.library.options

    if flag then
        local target = flag:lower()
        if verb == "reset" and (target == "size" or target == "position") then
            flag = target
        else
            local option = vindex.resolve(options, window, flag)
            flag = option and option.flag
        end
    end

    local function done(ok, message, silent)
        if window.destroyed then
            return
        end

        if ok and flag and verb ~= "delete" then
            searchIndex.used(window, verb, flag)
        end

        finished(ok, message, verb, input, silent)
    end

    local ok, message, silent = vindex.execute(command, options, window, keys, done)
    if ok ~= nil then
        done(ok, message, silent)
    end
end

local function verbRank(verb, query)
    if verb:sub(1, #query) == query then
        return 3
    end
end

function searchIndex.path(option)
    local parts = {}
    local parent = option.parent

    while parent do
        if parent.title and parent.title ~= "" then
            table.insert(parts, 1, parent.title)
        end

        parent = parent.parent
    end

    return table.concat(parts, "/")
end

local function score(option, query, flagsOnly)
    local title, flag = flagsOnly and "" or option.name:lower(), option.flag:lower()
    if title == query or flag == query then
        return 0
    end

    if title:sub(1, #query) == query or flag:sub(1, #query) == query then
        return 1
    end

    for word in query:gmatch("%S+") do
        if not (title:find(word, 1, true) or flag:find(word, 1, true)) then
            return nil
        end
    end

    return 2
end

local function searchable(option, window)
    return option.window == window and option.tab ~= nil and option.root ~= nil
end

function searchIndex.getResults(library, window, input, flagsOnly, verb)
    local query = input:lower():match("^%s*(.-)%s*$")
    local history, matches, saved = {}, {}, {}
    local usage = window.usage or {}
    local verbUsage = verb and window.verbUsage and window.verbUsage[verb] or {}

    for index, flag in library.searchHistory do
        saved[flag] = -index
    end

    local function add(option, rank, recent)
        if rank then
            table.insert(matches, { option = option, rank = rank, recent = recent })
        end
    end

    for key, option in library.options do
        if not searchable(option, window) then
            continue
        end

        local flag = option.flag:lower()
        if verb == "reset" and (flag == "size" or flag == "position") then
            continue
        end

        if verb == "delete" and flag:sub(1, #vindex.rememberPrefix) == vindex.rememberPrefix then
            continue
        end

        local rank = query == "" and 0 or score(option, query, flagsOnly)
        local recent = if flagsOnly then verbUsage[option.flag] else usage[option] or saved[key]

        add(option, rank, recent)
    end

    if verb == "reset" then
        for _, name in { "size", "position" } do
            local target = { name = name, flag = name, target = true }
            local rank = score(target, query, true)

            add(target, rank or 5, rank and verbUsage[name])
        end
    elseif window.vindexCommands and not flagsOnly and query ~= "" then
        for name, description in vindex.verbs do
            local rank = verbRank(name, query)
            if rank then
                add({ name = name, flag = name, verb = name, description = description }, rank)
            end
        end
    end

    table.sort(matches, function(a, b)
        if (a.option.verb ~= nil) ~= (b.option.verb ~= nil) then
            return a.option.verb ~= nil
        end

        if a.recent ~= b.recent then
            return (a.recent or -math.huge) > (b.recent or -math.huge)
        end

        if a.rank ~= b.rank then
            return a.rank < b.rank
        end

        local left, right = a.option.name:lower(), b.option.name:lower()
        return left < right or (left == right and a.option.flag < b.option.flag)
    end)

    local results = {}
    local limit = query == "" and 6 or 20

    for _, match in matches do
        if query == "" and match.recent then
            if #history < 10 then
                table.insert(history, match.option)
                continue
            end

            if flagsOnly then
                continue
            end
        end

        if #results < limit or match.option.verb or match.option.target then
            table.insert(results, match.option)
        end
    end

    return history, results
end

function searchIndex.suggestions(library, window, command, keys)
    local results = {}
    if command.error then
        return results, command.error
    end

    if command.value and (command.verb == "set" or command.value ~= "") then
        if command.verb ~= "set" then
            return results, "Expected a single flag"
        end

        local option = vindex.resolve(library.options, window, command.flag)
        if not option then
            return results, "No matching flag"
        end

        local hint, values = vindex.suggest(option, command.value, keys)
        return values, hint
    end

    local exact = vindex.resolve(library.options, window, command.flag)
    local target = command.flag:lower()
    local resetWindow = command.verb == "reset" and (target == "size" or target == "position")

    if exact and not resetWindow then
        local protected = command.verb == "delete" and target:sub(1, #vindex.rememberPrefix) == vindex.rememberPrefix
        if not searchable(exact, window) or protected then
            return {}, "Press Enter to continue"
        end
    end

    local history, flags = searchIndex.getResults(library, window, command.flag, true, command.verb)
    local first = history[1] or flags[1]

    if not first or (first.target and not score(first, target, true)) then
        return flags, "No matching flag"
    end

    return flags, nil, history
end

function searchIndex.groups(library, window, input, command, keys)
    local query = command and command.flag or input
    local groupName = query:match("%S") and "results" or "suggested"
    local history, results, hint

    if command then
        results, hint, history = searchIndex.suggestions(library, window, command, keys)
        if command.verb == "set" and command.value then
            groupName = "value"
        end
    else
        history, results = searchIndex.getResults(library, window, query, false)
    end

    return history or {}, results, groupName, hint
end

-- Return the text to insert or execute. A nil result leaves the query untouched.
function searchIndex.pick(library, window, input, selected, tab, clicked)
    input = vindex.query(input)
    if input == "" and tab then
        return nil
    end

    local command = window.vindexCommands and vindex.parse(input, true)
    if selected and selected.verb then
        local verb = selected.verb
        if vindex.actions[verb] then
            return verb, not tab
        end

        return verb .. " ", false
    end

    if not command then
        return nil
    end

    local verb = command.verb
    if command.error or vindex.actions[verb] then
        if not tab then
            return input, true
        end

        return nil
    end

    if command.value and (verb == "set" or command.value ~= "") then
        if selected and selected.suggestion then
            return input:sub(1, #input - #selected.prefix) .. selected.flag, not tab
        end

        if
            not tab
            and (verb ~= "set" or (command.value ~= "" and vindex.resolve(library.options, window, command.flag)))
        then
            return input, true
        end

        return nil
    end

    if command.flag == "" and not input:match("%s$") then
        return verb .. " ", false
    end

    if not selected and command.flag ~= "" then
        selected = vindex.resolve(library.options, window, command.flag)
    elseif selected and selected.target and not clicked and not score(selected, command.flag:lower(), true) then
        return nil
    end

    if not selected then
        return nil
    end

    local line = verb .. " " .. vindex.quote(selected.flag)
    if verb == "set" then
        return line .. " ", false
    end

    return line, not tab
end

function searchIndex.complete(entries, selected, input, formatFlag)
    local option = entries[selected]
    if not option then
        return ""
    end

    if not formatFlag and not option.suggestion then
        input = vindex.query(input)
    end

    if input == "" and not option.suggestion then
        return ""
    end

    local flag = formatFlag and formatFlag(option.flag) or option.flag
    if flag:sub(1, #input) == input then
        return flag:sub(#input + 1)
    end

    if not formatFlag and option.name:sub(1, #input) == input then
        return option.name:sub(#input + 1)
    end

    return ""
end

function searchIndex.record(library, flag)
    local history = library.searchHistory
    local existing = table.find(history, flag)

    if existing then
        table.remove(history, existing)
    end

    table.insert(history, 1, flag)
    if #history > 10 then
        table.remove(history)
    end
end

return searchIndex
