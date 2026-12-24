-- Runs orp-crafting's server script against stub natives: crafting at a bench, leaving halfway, restarts.
-- usage: luajit tests/stub_run.lua <path to resources/[orp]/orp-crafting>   (LuaJIT or Lua 5.1: uses setfenv)
local dir = assert(arg[1], 'usage: luajit tests/stub_run.lua <orp-crafting folder>')
local passes, failures = 0, 0
local function check(ok, what)
    if ok then passes = passes + 1; print('PASS ' .. what) else failures = failures + 1; print('FAIL ' .. what) end
end

local function deepcopy(v)
    if type(v) ~= 'table' then return v end
    local o = {}
    for k, x in pairs(v) do o[deepcopy(k)] = deepcopy(x) end
    return o
end

local function newWorld(store, before)
    local W = { kvp = store or {}, players = {}, chars = {}, bags = {}, notes = {}, sent = {}, handlers = {}, events = {}, timers = {}, takes = {}, waiting = {} }
    local S = { pairs = pairs, ipairs = ipairs, next = next, type = type, tostring = tostring, tonumber = tonumber, math = math, string = string,
        table = table, os = os, pcall = pcall, error = error, print = function() end, select = select, rawget = rawget }
    S._G = S
    S.GetResourceKvp = function(k) return deepcopy(W.kvp[k]) end
    S.SetResourceKvp = function(k, v) W.kvp[k] = deepcopy(v) end
    S.DeleteResourceKvp = function(k) W.kvp[k] = nil end
    S.UpdateResourceKvp = function(k, fn) W.kvp[k] = deepcopy(fn(deepcopy(W.kvp[k]))) return deepcopy(W.kvp[k]) end
    S.GetResourceKvpKeys = function(prefix) local t = {} for k in pairs(W.kvp) do if k:sub(1, #prefix) == prefix then t[#t + 1] = k end end return t end
    S.GetPlayers = function() local t = {} for s in pairs(W.players) do t[#t + 1] = s end return t end
    S.GetPlayer = function(src) return W.players[src] and deepcopy(W.players[src]) or nil end
    S.GetPlayerCharacterId = function(src) return W.chars[src] end
    S.GetPlayerSteamId = function(src) return 'Steam_' .. tostring(W.chars[src]) end
    S.Notify = function(src, text, opts) W.notes[#W.notes + 1] = { src = src, text = text, type = opts and opts.type } end
    S.TriggerClientEvent = function(name, src, ...) W.sent[#W.sent + 1] = { name = name, src = src } end
    S.RegisterNetEvent = function(name, fn) W.handlers[name] = fn end
    S.AddEventHandler = function(name, fn) W.events[name] = W.events[name] or {}; table.insert(W.events[name], fn) end
    S.SetTimeout = function(ms, fn) W.timers[#W.timers + 1] = fn end
    S.AddInteraction = function() end
    S.AddMarker = function() end
    S.AddBlip = function() end
    S.GetCurrentResourceName = function() return 'orp-crafting' end
    S.GetInventory = function(src, cb) local t = {} for n, c in pairs(W.bags[src] or {}) do t[#t + 1] = { name = n, count = c } end cb(t, 'game') end
    -- the game answers later: the test decides when
    S.TakeItem = function(src, item, count, cb)
        W.takes[#W.takes + 1] = function()
            if not W.players[src] then return cb(false, 'the player left') end
            local have = (W.bags[src] or {})[item] or 0
            if have < count then return cb(false, 'not enough ' .. item) end
            W.bags[src][item] = have - count
            if W.tells then cb(true, count, W.tells(item, count)) else cb(true, count) end
        end
    end
    S.GiveItem = function(src, item, count, quality, wear)
        W.gave = W.gave or {}
        W.gave[#W.gave + 1] = ('%d Q%s %s %s'):format(count or 1, tostring(quality), tostring(wear and wear.durability), tostring(wear and wear.maxDurability))
        if not W.players[src] then return false, 'no such player' end
        W.bags[src] = W.bags[src] or {}
        W.bags[src][item] = (W.bags[src][item] or 0) + (count or 1)
        return true
    end
    local core = { GetJob = function() return { name = 'mechanic' } end, IsOnDuty = function() return true end }
    S.exports = setmetatable({}, {
        __index = function(_, res)
            if res == 'orp-core' then return core end
            if res == 'orp-spawn' then return { IsWaiting = function(_, src) return W.waiting[src] == true end } end
            error('no running resource ' .. tostring(res))
        end,
        __call = function() end,
    })
    local cfgEnv = {}
    local cf = assert(loadfile(dir .. '/config.default.lua'))
    setfenv(cf, cfgEnv); cf()
    S.Config = cfgEnv.Config
    local f = assert(loadfile(dir .. '/server/main.lua'))
    setfenv(f, S); f()
    local st = S.Config.Stations[1]
    W.station = st
    function W.join(src, id) W.players[src] = { source = src, position = { x = st.pos.x, y = st.pos.y, z = st.pos.z } } W.chars[src] = id W.bags[src] = W.bags[src] or {} end
    function W.leave(src) W.players[src] = nil for _, fn in ipairs(W.events.playerDropped or {}) do fn({ source = src }) end end
    function W.fire(name, ...) for _, fn in ipairs(W.events[name] or {}) do fn(...) end end
    function W.net(src, name, ...) S.source = src; W.handlers[name](...) end
    function W.answerTakes() while #W.takes > 0 do local fn = table.remove(W.takes, 1) fn() end end
    function W.runTimers() local list = W.timers W.timers = {} for _, fn in ipairs(list) do fn() end end
    function W.noted(src, pat, kind)
        for _, n in ipairs(W.notes) do
            if n.src == src and n.text:find(pat, 1, true) and (kind == nil or n.type == kind) then return true end
        end
        return false
    end
    if before then before(W) end
    W.fire('onResourceStart', 'orp-crafting', store ~= nil)
    return W
end

-- the first recipe of the first station (the mechanic's repair kit: forged iron and duct tape)
local function recipe(W) return W.station.recipes[1] end
local function stock(W, src)
    for _, ing in ipairs(recipe(W).ingredients) do W.bags[src][ing.item] = ing.count end
end

-- 1. a craft: ingredients taken, the result after the timer, once
do
    local W = newWorld()
    W.join(1, '1001'); stock(W, 1)
    W.net(1, 'orp-crafting:craft', W.station.id, recipe(W).id)
    W.net(1, 'orp-crafting:craft', W.station.id, recipe(W).id)
    check(W.noted(1, 'Already crafting'), 'craft: one at a time')
    W.answerTakes(); W.runTimers()
    check(W.bags[1][recipe(W).item] == (recipe(W).count or 1) and W.noted(1, 'Crafted', 'success'), 'craft: the result is given')
end

-- 2. leaving during the craft: the result waits and is given once the player stands in the world again
do
    local W = newWorld()
    W.join(1, '1001'); stock(W, 1)
    W.net(1, 'orp-crafting:craft', W.station.id, recipe(W).id)
    W.answerTakes()
    W.leave(1)
    W.runTimers()
    check(W.kvp['owed:1001'] and #W.kvp['owed:1001'] == 1, 'leave: the paid result is kept for the character')
    W.join(2, '1001')
    W.waiting[2] = true
    W.fire('orp:playerLoaded', 2); W.runTimers()
    check((W.bags[2][recipe(W).item] or 0) == 0, 'rejoin: nothing is dropped while the player still picks a spawn point')
    W.waiting[2] = nil
    W.fire('orp-spawn:spawned', 2, 'last')
    check(W.bags[2][recipe(W).item] == (recipe(W).count or 1) and W.kvp['owed:1001'] == nil and W.noted(2, 'From the workbench'), 'rejoin: the result is given once')
    W.fire('orp-spawn:spawned', 2, 'last')
    check(W.bags[2][recipe(W).item] == (recipe(W).count or 1), 'rejoin: not twice')
end

-- 3. leaving while the ingredients are taken: what was taken comes back later
do
    local W = newWorld()
    W.join(1, '1001'); stock(W, 1)
    W.net(1, 'orp-crafting:craft', W.station.id, recipe(W).id)
    local first = table.remove(W.takes, 1); first()   -- the first ingredient is taken
    W.leave(1)
    W.answerTakes()                                     -- the second fails: the player left
    local owed = W.kvp['owed:1001']
    check(owed and #owed == 1 and owed[1].item == recipe(W).ingredients[1].item, 'leave halfway: the taken ingredient is kept for the character')
end

-- 4. a restart with a craft in progress for a player who is gone: kept, not lost
do
    local W = newWorld()
    W.join(1, '1001'); stock(W, 1)
    W.net(1, 'orp-crafting:craft', W.station.id, recipe(W).id)
    W.answerTakes()                                     -- paid; the timer has not run
    local W2 = newWorld(W.kvp)                          -- a server start: nobody online
    check(W2.kvp['owed:1001'] and W2.kvp['owed:1001'][1].item == recipe(W).item, 'restart: the paid result waits for the player')
end

-- 5. what is given back keeps its quality and wear (a Day8Core that tells what it took)
do
    local function told(item, count)
        if item == recipe(newWorld()).ingredients[1].item then return { { name = item, count = 1, quality = 4, durability = 0.3, maxDurability = 0.8 }, { name = item, count = count - 1, quality = 0 } } end
        return { { name = item, count = count, quality = 0 } }
    end
    local n = recipe(newWorld()).ingredients[1].count
    local want = '1 Q4 0.3 0.8; ' .. (n - 1) .. ' Qnil nil nil'
    local W = newWorld()
    W.tells = told
    W.join(1, '1001'); stock(W, 1)
    W.bags[1][recipe(W).ingredients[2].item] = 0
    W.net(1, 'orp-crafting:craft', W.station.id, recipe(W).id)
    W.answerTakes()
    check(table.concat(W.gave or {}, '; ') == want, 'refund: with its own quality and wear (' .. table.concat(W.gave or {}, '; ') .. ')')
    W = newWorld()
    W.tells = told
    W.join(1, '1001'); stock(W, 1)
    W.net(1, 'orp-crafting:craft', W.station.id, recipe(W).id)
    local first = table.remove(W.takes, 1); first()
    local W2 = newWorld(W.kvp) -- a server start halfway: it waits for the player
    W2.join(3, '1001')
    W2.fire('orp-spawn:spawned', 3, 'last')
    check(table.concat(W2.gave or {}, '; ') == want, 'refund after a restart: the same (' .. table.concat(W2.gave or {}, '; ') .. ')')
end

print(('%d passed, %d failed'):format(passes, failures))
os.exit(failures == 0 and 0 or 1)
