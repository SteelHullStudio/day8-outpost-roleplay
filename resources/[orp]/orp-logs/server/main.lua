local queue = {}
local backoffUntil = 0

local function webhook(category)
    local per = GetConvar('orp_logs_webhook_' .. category, '')
    if per ~= '' then return per end
    return GetConvar('orp_logs_webhook', '')
end

-- A category listed in the config is sent, unless it is false or has enabled = false; listed as true it goes under
-- its own name. One that is not listed is sent only when the owner sets OtherCategories = true: a new category never
-- starts posting by itself.
local function categoryOf(name)
    local cat = Config.Categories[name]
    if cat == false or (type(cat) == 'table' and cat.enabled == false) then return nil end
    if type(cat) == 'table' then return cat end
    if cat ~= true and Config.OtherCategories ~= true then return nil end
    return { enabled = true, title = (name:gsub('^%l', string.upper)), color = 9807270 }
end

local function enqueue(category, message)
    category = tostring(category or ''):lower():gsub('[^%w_]', '')
    if category == '' then return end
    if not categoryOf(category) then return end
    queue[category] = queue[category] or {}
    local q = queue[category]
    if #q >= 200 then table.remove(q, 1) end
    q[#q + 1] = { text = tostring(message):sub(1, 900), time = os.date('!%H:%M:%S') }
end

-- A batch Discord did not take because of its rate limit or because it could not be reached goes back to the front of
-- the queue (the newest 200 kept); one it refused outright (a wrong or deleted webhook) is dropped.
local function requeue(category, sent)
    local q = queue[category] or {}
    for i = #sent, 1, -1 do table.insert(q, 1, sent[i]) end
    while #q > 200 do table.remove(q, 1) end
    queue[category] = q
end

local function post(url, payload, category, sent)
    local body = json.serialize(payload)
    if Config.DryRun then
        print(('dry run %s -> %s'):format(category, body))
        return
    end
    PerformHttpRequest(url, function(status, resp)
        status = tonumber(status) or 0
        if status == 429 then
            backoffUntil = os.time() + 15
            requeue(category, sent)
            print(('Discord rate limit for %s; waiting 15 s'):format(category))
        elseif status == 0 or status >= 500 then
            backoffUntil = os.time() + 30
            requeue(category, sent)
            print(('sending %s failed: HTTP %s %s; trying again in 30 s'):format(category, tostring(status), tostring(resp):sub(1, 200)))
        elseif status >= 400 then
            print(('sending %s failed: HTTP %s %s'):format(category, tostring(status), tostring(resp):sub(1, 200)))
        end
    end, 'POST', body, { ['Content-Type'] = 'application/json' })
end

local function flush()
    if os.time() >= backoffUntil then
        for category, q in pairs(queue) do
            if #q > 0 then
                local url = webhook(category)
                if url == '' and not Config.DryRun then
                    queue[category] = {}
                else
                    local lines, size, n = {}, 0, 0
                    for _, m in ipairs(q) do
                        local line = ('`%s` %s'):format(m.time, m.text)
                        if size + #line + 1 > 3800 then break end
                        lines[#lines + 1] = line; size = size + #line + 1; n = n + 1
                    end
                    local sent = {}
                    for _ = 1, n do sent[#sent + 1] = table.remove(q, 1) end
                    local cat = categoryOf(category) or { title = category, color = 9807270 }
                    post(url, {
                        username = Config.Username,
                        embeds = { { title = cat.title, color = cat.color, description = table.concat(lines, '\n'),
                                     footer = { text = GetConvar('sv_hostname', 'Day8 server') } } },
                    }, category, sent)
                end
            end
        end
    end
    SetTimeout(math.max(1, Config.BatchSeconds) * 1000, flush)
end

AddEventHandler('orp:log', function(category, message, data)
    enqueue(category, message)
end)

if Config.LogJoins then
    AddEventHandler('playerJoined', function(player)
        enqueue('player', ('%s joined (%s)'):format(player.name, player.steamId or '?'))
    end)
    AddEventHandler('playerDropped', function(player, reason)
        enqueue('player', ('%s left%s'):format(player.name, reason and reason ~= '' and (' (' .. reason .. ')') or ''))
    end)
end

-- Lines still waiting for the next batch would be lost on an ensure: keep them on disk and send them after the start
AddEventHandler('onResourceStop', function(name)
    if name ~= GetCurrentResourceName() then return end
    for category, q in pairs(queue) do
        -- one key per category, newest 60 lines, to stay under the 64 KB a stored value may have
        local keep = {}
        for i = math.max(1, #q - 59), #q do keep[#keep + 1] = q[i] end
        if #keep > 0 then SetResourceKvp('pending:' .. category, keep) end
    end
end)

AddEventHandler('onResourceStart', function(name)
    if name ~= GetCurrentResourceName() then return end
    for _, key in ipairs(GetResourceKvpKeys('pending:') or {}) do
        local category, q = key:sub(9), GetResourceKvp(key)
        if type(q) == 'table' and categoryOf(category) then
            queue[category] = queue[category] or {}
            for _, m in ipairs(q) do table.insert(queue[category], m) end
        end
        DeleteResourceKvp(key)
    end
    local set = webhook('money') ~= '' or webhook('admin') ~= ''
    print(('started: %s, batches every %d s%s'):format(set and 'webhook set' or 'no webhook (set orp_logs_webhook in day8.cfg)',
        Config.BatchSeconds, Config.DryRun and ', DRY RUN' or ''))
    SetTimeout(math.max(1, Config.BatchSeconds) * 1000, flush)
end)

exports('Log', function(category, message) enqueue(category, message); return true end)
