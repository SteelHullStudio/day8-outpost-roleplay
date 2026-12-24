-- Runs orp-ems' server script against stub natives, a fake orp-core and a fake orp-dispatch.
-- usage: luajit tests/stub_run.lua <path to resources/[orp]/orp-ems>   (LuaJIT or Lua 5.1: uses setfenv)
local dir = assert(arg[1], 'usage: luajit tests/stub_run.lua <orp-ems folder>')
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

local function newWorld()
    local W = { kvp = {}, pdata = {}, players = {}, chars = {}, jobs = {}, duty = {}, bank = {}, society = {}, notes = {}, chat = {},
        cmds = {}, events = {}, exports = {}, timers = {}, calls = {}, nextCall = 1, killed = {}, revived = {}, screens = {}, buffs = {} }
    local S = { pairs = pairs, ipairs = ipairs, next = next, type = type, tostring = tostring, tonumber = tonumber, math = math, string = string,
        table = table, os = os, pcall = pcall, error = error, print = function() end, select = select, rawget = rawget }
    S._G = S
    local function idOf(p) if type(p) == 'number' then return W.chars[p] end return p end
    S.GetResourceKvp = function(k) return deepcopy(W.kvp[k]) end
    S.SetResourceKvp = function(k, v) W.kvp[k] = deepcopy(v) end
    S.DeleteResourceKvp = function(k) W.kvp[k] = nil end
    S.GetResourceKvpKeys = function(prefix) local t = {} for k in pairs(W.kvp) do if k:sub(1, #prefix) == prefix then t[#t + 1] = k end end return t end
    S.GetPlayerData = function(p, k) return deepcopy((W.pdata[idOf(p)] or {})[k]) end
    S.SetPlayerData = function(p, k, v) local id = idOf(p) W.pdata[id] = W.pdata[id] or {} W.pdata[id][k] = deepcopy(v) end
    S.DeletePlayerData = function(p, k) local id = idOf(p) if W.pdata[id] then W.pdata[id][k] = nil end end
    S.GetPlayerCharacterId = function(src) return W.chars[src] end
    S.GetPlayerSteamId = function(src) return 'Steam_' .. tostring(W.chars[src]) end
    S.GetPlayerName = function(src) return W.players[src] and W.players[src].name end
    S.GetPlayer = function(src) return W.players[src] and deepcopy(W.players[src]) or nil end
    S.IsPlayerInZone = function() return true end
    S.AddZone = function() end
    S.Notify = function(src, text, opts) W.notes[#W.notes + 1] = { src = src, text = text, type = opts and opts.type } end
    S.SendChatMessage = function(src, text) W.chat[#W.chat + 1] = { src = src, text = text } end
    S.RegisterCommand = function(name, fn) W.cmds[name] = fn end
    S.AddEventHandler = function(name, fn) W.events[name] = W.events[name] or {}; table.insert(W.events[name], fn) end
    S.TriggerEvent = function() end
    S.SetTimeout = function(ms, fn) W.timers[#W.timers + 1] = { ms = ms, fn = fn } end
    S.GetCurrentResourceName = function() return 'orp-ems' end
    S.SetPlayerPosition = function() return true end
    S.RevivePlayer = function(src) W.revived[#W.revived + 1] = src return true end
    S.KillPlayer = function(src) W.killed[#W.killed + 1] = src return true end
    S.AddInteraction = function() end
    S.RemoveInteraction = function() end
    S.SetDownedScreen = function(src, screen) W.screens[src] = screen return true end
    S.GetPlayerBuffs = function(src) return W.buffs[src] end
    S.GetGameBuffs = function() return { { name = 'buffStatusHungry03', label = 'Starving' } } end
    S.ClearDownedScreen = function() end
    S.GiveItem = function() return true end
    local core = {
        GetOnlinePlayers = function() local t = {} for src, id in pairs(W.chars) do t[#t + 1] = { source = src, id = id } end return t end,
        GetCharacter = function(_, p) local id = idOf(p) return id and W.jobs[id] and { name = 'Char ' .. id } or nil end,
        GetJob = function(_, p) return { name = W.jobs[idOf(p)] or 'unemployed' } end,
        IsOnDuty = function(_, p) return W.duty[idOf(p)] == true end,
        GetPlayersOnDuty = function(_, job) local t = {} for src, id in pairs(W.chars) do if W.duty[id] and W.jobs[id] == job then t[#t + 1] = src end end return t end,
        GetPlayersWithJob = function() return {} end,
        GetMoney = function(_, p) return W.bank[idOf(p)] or 0 end,
        RemoveMoney = function(_, p, acc, n) local id = idOf(p) W.bank[id] = (W.bank[id] or 0) - n return true end,
        AddSocietyMoney = function(_, job, n) W.society[job] = (W.society[job] or 0) + n return true end,
        RemoveSocietyMoney = function(_, job, n) W.society[job] = (W.society[job] or 0) - n return true end,
    }
    local dispatch = {
        AddCall = function(_, job, caller, message, pos, kind)
            local n = W.nextCall
            W.nextCall = n + 1
            W.calls[n] = { job = job, caller = caller, message = message, kind = kind }
            return true, n, 1
        end,
        CloseCall = function(_, player, id) if not W.calls[id] then return false, 'no such call' end W.calls[id] = nil return true end,
        MoveCall = function() return true end,
    }
    S.exports = setmetatable({}, {
        __index = function(_, res)
            if res == 'orp-core' then return core end
            if res == 'orp-dispatch' then return dispatch end
            if res == 'orp-identity' then return { HasChosen = function() return true end } end
            if res == 'orp-health' and W.health then return W.health end
            error('no running resource ' .. tostring(res))
        end,
        __call = function(_, name, fn) W.exports[name] = fn end,
    })
    local cfgEnv = {}
    local cf = assert(loadfile(dir .. '/config.default.lua'))
    setfenv(cf, cfgEnv); cf()
    S.Config = cfgEnv.Config
    local f = assert(loadfile(dir .. '/server/main.lua'))
    setfenv(f, S); f()
    for _, fn in ipairs(W.events.onResourceStart or {}) do fn('orp-ems', false) end
    function W.join(src, id, job, bank)
        W.players[src] = { source = src, name = 'P' .. src, position = { x = src, y = 0, z = 0 } }
        W.chars[src] = id
        W.jobs[id] = job or 'unemployed'
        W.bank[id] = bank or 0
    end
    W.env = S
    function W.fire(name, ...) for _, fn in ipairs(W.events[name] or {}) do fn(...) end end
    function W.cmd(src, name, ...) W.cmds[name](src, { ... }) end
    function W.openCalls() local n = 0 for _ in pairs(W.calls) do n = n + 1 end return n end
    function W.runTimers(maxMs)
        local list = W.timers
        W.timers = {}
        for _, t in ipairs(list) do if t.ms <= maxMs then t.fn() else W.timers[#W.timers + 1] = t end end
    end
    function W.clock(sec) os.time = function() return sec end end
    function W.noted(src, pat, kind)
        for _, n in ipairs(W.notes) do
            if n.src == src and n.text:find(pat, 1, true) and (kind == nil or n.type == kind) then return true end
        end
        return false
    end
    W.clock(10000)
    return W
end

-- 1. downed, then revived: the medics' call closes, both are told
do
    local W = newWorld()
    W.join(1, '1001', 'unemployed', 500); W.join(2, '2002', 'ambulance')
    W.duty['2002'] = true
    W.fire('playerDowned', W.players[1], nil)
    check(W.openCalls() == 1, 'downed: the medics get a call')
    W.cmd(2, 'revive', '1')
    check(#W.revived == 1 and W.openCalls() == 0, 'revive: the call closes')
    check(W.noted(2, 'is revived', 'success') and W.noted(1, 'You have been revived. Treatment: $100', 'success'), 'revive: both told as notifications')
end

-- 2. downed, then given up: one call for the incident, closed; the death that follows is no second call
do
    local W = newWorld()
    W.join(1, '1001', 'unemployed', 500)
    W.fire('playerDowned', W.players[1], nil)
    W.clock(10000 + 200)
    W.cmd(1, 'giveup')
    check(#W.killed == 1 and W.openCalls() == 0, 'give up: the call closes')
    W.fire('playerDied', W.players[1], nil)
    check(W.openCalls() == 0 and W.nextCall == 2, 'give up: the death that follows opens no second call')
    W.fire('playerRespawned', W.players[1])
    check(W.bank['1001'] == 250 and W.noted(1, 'Hospital bill: $250'), 'give up: the hospital bill, as a notification')
end

-- 3. downed until the end: bled out, the same
do
    local W = newWorld()
    W.join(1, '1001', 'unemployed', 0)
    W.fire('playerDowned', W.players[1], nil)
    W.clock(10000 + 700)
    W.runTimers(1e9)
    check(#W.killed == 1 and W.openCalls() == 0, 'bleed out: the call closes')
    W.fire('playerDied', W.players[1], nil)
    check(W.nextCall == 2, 'bleed out: no second call')
end

-- 4. a plain death: a call until the respawn; a new death replaces the old call
do
    local W = newWorld()
    W.join(1, '1001', 'unemployed', 1000)
    W.fire('playerDied', W.players[1], nil)
    check(W.openCalls() == 1 and W.noted(1, 'No medics are on duty', 'error') == false and W.noted(1, 'medics on duty got your position'), 'death: a call, the player is told')
    W.fire('playerRespawned', W.players[1])
    check(W.openCalls() == 0, 'respawn: the call closes')
    W.fire('playerDied', W.players[1], nil)
    W.fire('playerDied', W.players[1], nil)
    check(W.openCalls() == 1, 'death: one open call per person')
end

-- 5. leaving while downed: counts as dead, the call closes
do
    local W = newWorld()
    W.join(1, '1001', 'unemployed', 1000)
    W.fire('playerDowned', W.players[1], nil)
    W.fire('playerDropped', W.players[1])
    check(W.openCalls() == 0 and W.pdata['1001'].hospitalPending == true, 'leave while downed: the call closes, the hospital waits')
end

-- 6. revived by staff or another resource: the core only says playerRevived. The bleed-out must stop counting.
do
    local W = newWorld()
    W.join(1, '1001', 'unemployed', 500)
    W.fire('playerDowned', W.players[1], nil)
    W.clock(10000 + 11)
    W.fire('playerRevived', W.players[1])
    check(W.openCalls() == 0 and W.exports.IsDowned(1) == false, 'revived by staff: no longer down here, the call closes')
    check(W.kvp['downed:1001'] == nil, 'revived by staff: nothing left on disk')
    W.clock(10000 + 700)
    W.runTimers(1e9)
    check(#W.killed == 0, 'revived by staff: alive ten minutes later')
    W.cmd(1, 'giveup')
    check(#W.killed == 0, 'revived by staff: /giveup does not kill a healthy player')
    W.fire('playerDropped', W.players[1])
    check(W.pdata['1001'].hospitalPending == nil, 'revived by staff, then left: no hospital at the next join')
end

-- 7. the event was missed (an ensure in between): the game's own answer decides, for the timers and for /giveup
do
    local W, up = newWorld(), false
    W.env.IsPlayerDowned = function() return not up end
    W.join(1, '1001', 'unemployed', 500)
    W.fire('playerDowned', W.players[1], nil)
    up = true
    W.clock(10000 + 700)
    W.runTimers(1e9)
    check(#W.killed == 0 and W.openCalls() == 0, 'not down for the game: the timer lets them go')
    W.fire('playerDowned', W.players[1], nil)
    W.clock(10000 + 700 + 200)
    W.cmd(1, 'giveup')
    check(#W.killed == 0, 'not down for the game: /giveup does nothing')
    up = false
    W.fire('playerDowned', W.players[1], nil)
    W.clock(10000 + 700 + 200 + 601)
    W.runTimers(1e9)
    check(#W.killed == 1 and W.noted(1, 'You bled out', 'error'), 'still down for the game: bleeds out, and is told why')
end

-- 8. down twice without a revive in between: one call, and the time counts from the last fall
do
    local W = newWorld()
    W.join(1, '1001', 'unemployed', 500)
    W.fire('playerDowned', W.players[1], nil)
    local first = W.timers
    W.timers = {}
    W.clock(10000 + 5)
    W.fire('playerDowned', W.players[1], nil)
    check(W.openCalls() == 1, 'down twice: one open call')
    for _, t in ipairs(first) do t.fn() end
    check(#W.killed == 0, 'down twice: the timers of the first fall do nothing')
end

-- 9. a medic's revive with the core's confirmation after it: billed once, and the medic's name stays
do
    local W = newWorld()
    W.join(1, '1001', 'unemployed', 500); W.join(2, '2002', 'ambulance')
    W.duty['2002'] = true
    W.fire('playerDowned', W.players[1], nil)
    W.cmd(2, 'revive', '1')
    W.fire('playerRevived', W.players[1])
    check(W.bank['1001'] == 400 and W.pdata['1001'].lastDeath.revivedBy == '2002', 'medic, then the confirmation: one bill, the medic on record')
end

-- 10. the cause: on the downed screen, in the medics' call, and told at the death itself
do
    local function screenHas(W, src, text)
        for _, l in ipairs((W.screens[src] or {}).lines or {}) do if l == text then return true end end
        return false
    end
    local W = newWorld()
    W.join(1, '1001')
    W.fire('playerDamaged', W.players[1], { type = 'slashing', amount = 30, attackerClass = 'zombieBoe' })
    W.fire('playerDowned', W.players[1], { class = 'zombieBoe', isPlayer = false })
    check(screenHas(W, 1, 'Cause: a zombie'), 'cause: the downed screen names what took them down')
    check(W.calls[1] and W.calls[1].message == 'Person down (a zombie)', 'cause: the medics\' call names it too')
    W.fire('playerDied', W.players[1], { class = 'zombieBoe', isPlayer = false })
    check(W.noted(1, 'You died: a zombie.', 'error'), 'cause: finished off while down, the death names it')

    local W2 = newWorld()
    W2.join(1, '1001')
    W2.health = { GetLastHarm = function(_, src) return src == 1 and 'Bleeding' or nil end }
    W2.fire('playerDamaged', W2.players[1], { type = 'bloodLoss', amount = 1, source = 'internal' })
    W2.fire('playerDied', W2.players[1], nil)
    local chat = false
    for _, c in ipairs(W2.chat) do if c.src == 1 and c.text == 'You died: Bleeding.' then chat = true end end
    check(W2.noted(1, 'You died: Bleeding.', 'error') and chat, 'cause: a death by an orp-health condition names it, as a notification and a chat line')

    local W3 = newWorld()
    W3.join(1, '1001')
    W3.fire('playerDamaged', W3.players[1], { type = 'falling', amount = 80 })
    W3.fire('playerDowned', W3.players[1], nil)
    check(screenHas(W3, 1, 'Cause: a fall'), 'cause: a fall without a killer')

    local W4 = newWorld()
    W4.join(1, '1001')
    W4.buffs[1] = { { name = 'buffElementWet', game = true, hidden = false }, { name = 'buffStatusHungry03', game = true, hidden = false } }
    W4.fire('playerDied', W4.players[1], nil)
    check(W4.noted(1, 'You died: Starving.', 'error'), 'cause: no hit at all, a buff that takes health (by its game label)')

    local W5 = newWorld()
    W5.join(1, '1001')
    W5.fire('playerDowned', W5.players[1], nil)
    W5.runTimers(600000)
    W5.runTimers(600000)
    W5.fire('playerDied', W5.players[1], nil)
    check(#W5.killed == 1 and W5.noted(1, 'You bled out', 'error') and not W5.noted(1, 'You died:'), 'bleed out: told once, the death after it adds nothing')
end

print(('%d passed, %d failed'):format(passes, failures))
os.exit(failures == 0 and 0 or 1)
