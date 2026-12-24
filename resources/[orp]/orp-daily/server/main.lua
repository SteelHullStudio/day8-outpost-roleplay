local core = exports['orp-core']
local since = {}
local NOTICE_MAX = 200

local function native(name) return rawget(_G, name) end
local function reply(s, t) if type(s) == 'number' and s > 0 then SendChatMessage(s, t) end end
local function notify(s, t, kind, seconds)
    if type(s) ~= 'number' or s <= 0 then return end
    t = tostring(t)
    if #t > NOTICE_MAX then t = t:sub(1, NOTICE_MAX - 3) .. '...' end
    local n = native('Notify')
    if n then n(s, t, { type = kind or 'info', seconds = seconds }) else SendChatMessage(s, t) end
end
local function cur(n) return '$' .. tostring(math.floor(n)) end
local function log(message) TriggerEvent('orp:log', 'daily', message, {}) end

local function charId(player)
    if type(player) == 'string' then return (player:match('^%d+$') or player:match('^%d+#%d+$')) and player or nil end
    if type(player) ~= 'number' or player <= 0 then return nil end
    local byChar = rawget(_G, 'GetPlayerCharacterId')
    if byChar then return byChar(player) end
    local s = GetPlayerSteamId(player)
    return s and (s:gsub('^Steam_', '')) or nil
end

local function sourceOf(id)
    for _, p in ipairs(core:GetOnlinePlayers()) do if p.id == id then return p.source end end
    return nil
end

local function nameOf(id)
    local c = id and core:GetCharacter(id)
    return c and c.name or tostring(id)
end

local function today()
    local t = os.date('*t')
    local noon = os.time({ year = t.year, month = t.month, day = t.day, hour = 12 })
    local day = math.floor(noon / 86400)
    if t.hour < (Config.ResetHour or 0) then day = day - 1 end
    return day
end

local function rewardFor(streak)
    local list, n = Config.Rewards, #Config.Rewards
    if n == 0 then return nil, 0 end
    local i = Config.Cycle and ((streak - 1) % n) + 1 or math.min(streak, n)
    return list[i], i
end

local function partsOf(r)
    local parts = {}
    if r.money and r.money > 0 then
        local cash = r.account == 'cash'
        parts[1] = { money = r.money, account = cash and 'cash' or 'bank', text = cur(r.money) .. (cash and ' cash' or ' on the bank') }
    end
    for _, it in ipairs(r.items or {}) do
        local count = it.count or 1
        parts[#parts + 1] = { item = it.name, count = count, text = ('%dx %s'):format(count, tostring(it.name)) }
    end
    return parts
end

local function textOf(parts)
    local t = {}
    for _, p in ipairs(parts) do t[#t + 1] = p.reason and ('%s (%s)'):format(p.text, p.reason) or p.text end
    return #t > 0 and table.concat(t, ', ') or 'nothing'
end

local function describe(r) return textOf(partsOf(r)) end

local function status(player)
    local id = charId(player)
    if not id or not core:GetCharacter(id) then return nil end
    local source = type(player) == 'number' and player or sourceOf(id)
    local d = GetPlayerData(id, 'daily') or {}
    local now = today()
    local claimed = d.last == now
    local keeps = d.last and (now - d.last) <= 1 + (Config.GraceDays or 0)
    local next = claimed and (d.streak or 1) + 1 or (keeps and (d.streak or 0) + 1 or 1)
    local online = source and since[source] and os.time() - since[source] or 0
    local wait = math.max(0, math.ceil(((Config.MinOnlineMinutes or 0) * 60 - online) / 60))
    return { claimed = claimed, streak = claimed and (d.streak or 1) or (keeps and (d.streak or 0) or 0),
             next = next, reward = (rewardFor(next)), waitMinutes = wait, total = d.total or 0 }
end

local function give(source, id, streak, p)
    if p.money then return core:AddMoney(id, p.account, p.money, 'daily reward day ' .. streak) end
    local ran, ok, err = pcall(GiveItem, source, p.item, p.count)
    if not ran then return false, ok end
    return ok, err
end

local function hand(source, id, streak, r)
    local got, missing = {}, {}
    for _, p in ipairs(partsOf(r)) do
        local ok, err = give(source, id, streak, p)
        if ok then
            got[#got + 1] = p
        else
            p.reason = tostring(err or 'refused')
            missing[#missing + 1] = p
        end
    end
    return got, missing
end

local function claim(player)
    local id = charId(player)
    if not id or not core:GetCharacter(id) then return false, 'no character loaded' end
    local source = type(player) == 'number' and player or sourceOf(id)
    if not source or not since[source] then return false, 'the player must be online' end
    local s = status(source)
    if s.claimed then return false, 'already claimed today' end
    if s.waitMinutes > 0 then return false, ('be online %d more minute(s) first'):format(s.waitMinutes) end
    local r = rewardFor(s.next)
    if not r then return false, 'no rewards set' end
    local now, streak, ok = today(), nil, true
    UpdatePlayerData(id, 'daily', function(d)
        d = d or {}
        if d.last == now then ok = false; return d end
        local keeps = d.last and (now - d.last) <= 1 + (Config.GraceDays or 0)
        streak = keeps and (d.streak or 0) + 1 or 1
        d.last, d.streak, d.total = now, streak, (d.total or 0) + 1
        d.best = math.max(d.best or 0, streak)
        return d
    end)
    if not ok then return false, 'already claimed today' end
    r = rewardFor(streak)
    local got, missing = hand(source, id, streak, r)
    log(('%s claimed the daily reward, day %d: %s'):format(nameOf(id), streak, textOf(got)))
    if #missing > 0 then
        local line = ('%s (%s) did not receive all of the daily reward, day %d: %s'):format(nameOf(id), id, streak, textOf(missing))
        log(line)
        print(line)
        notify(source, ('Ask staff for the rest of your daily reward, it is in their log: %s'):format(textOf(missing)), 'error', 12)
    end
    TriggerEvent('orp:dailyClaimed', id, streak, r)
    return true, streak, r, missing, got
end

local function claimInChat(source)
    local ok, streak, _, missing, got = claim(source)
    if not ok then notify(source, 'Daily reward: ' .. tostring(streak), 'error'); return false end
    if #got > 0 or #missing == 0 then
        local items = false
        for _, p in ipairs(got) do if p.item then items = true end end
        notify(source, ('Daily reward, day %d in a row: %s%s'):format(streak, textOf(got), items and '. The items are at your feet.' or ''), 'success')
    end
    local nextR = rewardFor(streak + 1)
    if nextR then reply(source, ('Tomorrow (day %d): %s. Miss a day and the streak starts again.'):format(streak + 1, describe(nextR))) end
    return true
end

local function payload(source)
    local s = status(source)
    if not s then return nil end
    local d = GetPlayerData(charId(source), 'daily') or {}
    local _, at = rewardFor(s.claimed and s.streak or s.next)
    local days = {}
    for i, r in ipairs(Config.Rewards) do
        local items = {}
        for _, it in ipairs(r.items or {}) do items[#items + 1] = { name = it.name, count = it.count or 1 } end
        days[i] = { day = i, money = r.money or 0, account = r.account == 'cash' and 'cash' or 'bank', items = #items > 0 and items or nil }
    end
    return { days = days, today = at, streak = s.streak, best = d.best or 0, total = s.total, claimed = s.claimed,
             next = s.next, waitMinutes = s.waitMinutes, cycle = Config.Cycle and true or false,
             resetHour = Config.ResetHour or 0 }
end

local lastClaim = {}
RegisterNetEvent('orp-daily:claim', function()
    local source = source
    if type(source) ~= 'number' or source <= 0 then return end
    local now = os.time()
    if lastClaim[source] and now - lastClaim[source] < 2 then return end
    lastClaim[source] = now
    claimInChat(source)
    local p = payload(source)
    if p then TriggerClientEvent('orp-daily:refresh', source, p) end
end)

RegisterCommand('daily', function(source)
    if type(source) ~= 'number' or source <= 0 then return end
    if Config.UseNui == false then return claimInChat(source) end
    local p = payload(source)
    if not p then return notify(source, 'Daily reward: no character loaded', 'error') end
    TriggerClientEvent('orp-daily:open', source, p)
end, { help = 'Shows your daily reward and lets you claim it' })

RegisterCommand('streak', function(source)
    local s = status(source)
    if not s then return notify(source, 'Daily reward: no character loaded', 'error') end
    local d = GetPlayerData(charId(source), 'daily') or {}
    reply(source, ('Streak: %d day(s), best %d, claimed %d time(s). %s'):format(s.streak, d.best or 0, s.total,
        s.claimed and 'Today is claimed.' or ('Today: day %d, %s. /daily'):format(s.next, s.reward and describe(s.reward) or 'nothing')))
end, { help = 'Your daily reward streak' })

local function remind(source)
    if not Config.Remind or not since[source] then return end
    local s = status(source)
    if s and not s.claimed then reply(source, ('[ffd200]Your daily reward is ready[-] (day %d: %s). /daily'):format(s.next, s.reward and describe(s.reward) or 'nothing')) end
end

AddEventHandler('orp:playerLoaded', function(source)
    since[source] = os.time()
    local s = status(source)
    if not s or s.claimed or not Config.Remind then return end
    local wait = (Config.MinOnlineMinutes or 0) * 60
    if wait <= 0 then return remind(source) end
    local joined = since[source]
    SetTimeout(wait * 1000 + 1000, function() if since[source] == joined then remind(source) end end)
end)

AddEventHandler('playerDropped', function(player) since[player.source] = nil; lastClaim[player.source] = nil end)

AddEventHandler('orp:characterDeleted', function(id) DeletePlayerData(id, 'daily') end)

AddEventHandler('onResourceStart', function(name)
    if name ~= GetCurrentResourceName() then return end
    for _, p in ipairs(core:GetOnlinePlayers()) do since[p.source] = os.time() end
    print(('%d reward days%s, new day at %02d:00, %d min online first, %d grace day(s)'):format(#Config.Rewards,
        Config.Cycle and ' (repeating)' or '', Config.ResetHour or 0, Config.MinOnlineMinutes or 0, Config.GraceDays or 0))
end)

exports('GetDailyStatus', status)
exports('ClaimDaily', function(player)
    local ok, streak, r, missing = claim(player)
    return ok, streak, r, missing
end)
