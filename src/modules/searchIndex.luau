local searchIndex = {}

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

local function score(option, query)
    local title, flag = option.name:lower(), option.flag:lower()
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

function searchIndex.getResults(library, window, input)
    local query = input:lower():match("^%s*(.-)%s*$")
    local history, matches, seen = {}, {}, {}

    if query == "" then
        for _, flag in library.searchHistory do
            local option = library.options[flag]
            if option and option.window == window and not seen[flag] then
                table.insert(history, option)
                seen[flag] = true
            end
        end
    end

    for flag, option in library.options do
        if option.window == window and not seen[flag] then
            local rank = query == "" and 0 or score(option, query)
            if rank then
                table.insert(matches, { option = option, rank = rank })
            end
        end
    end

    table.sort(matches, function(a, b)
        if a.rank ~= b.rank then
            return a.rank < b.rank
        end

        local left, right = a.option.name:lower(), b.option.name:lower()
        return left < right or (left == right and a.option.flag < b.option.flag)
    end)

    local results = {}
    local limit = query == "" and 6 or 20

    for index = 1, math.min(limit, #matches) do
        results[index] = matches[index].option
    end

    return history, results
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
