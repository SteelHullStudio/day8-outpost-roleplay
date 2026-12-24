-- Runs orp-health's server script against stub natives and a fake orp-core: conditions over reconnects, character
-- switches and restarts, cures used twice, /treat by a medic, what the HUD gets. Also the client's HUD hand-over.
-- usage: luajit tests/stub_run.lua <path to resources/[orp]/orp-health>   (LuaJIT or Lua 5.1: uses setfenv)
local dir = assert(arg[1], 'usage: luajit tests/stub_run.lua <orp-health folder>')
local passes, failures = 0, 0
local function check(ok, what)
    if ok then passes = passes + 1; print('PASS ' .. what) else failures = failures + 1; print('FAIL ' .. what) end
end
math.randomseed(7)

local function deepcopy(v)
    if type(v) ~= 'table' then return v end
    local o = {}
    for k, x in pairs(v) do o[deepcopy(k)] = deepcopy(x) end
    return o
end

local function newWorld(store, before)
    local W = { pdata = store or {}, players = {}, chars = {}, jobs = {}, duty = {}, bank = {}, society = {}, bags = {}, looks = {},
        notes = {}, chat = {}, sent = {}, sounds = {}, cmds = {}, events = {}, handlers = {}, exports = {}, timers = {}, takes = {},
        mods = {}, screens = {}, loops = {}, t = 100000, c = 1000 }
    local S = { pairs = pairs, ipairs = ipairs, next = next, type = type, tostring = tostring, tonumber = tonumber, math = math,
        string = string, table = table, pcall = pcall, error = error, print = function() end, select = select, rawget = rawget }
    S._G = S
    S.os = { time = function() return W.t end, clock = function() return W.c end }
    local function idOf(p) if type(p) == 'number' then return W.chars[p] end return p end
    local function per(t, src) t[src] = t[src] or {} return t[src] end
    S.GetPlayerData = function(p, k) return deepcopy((W.pdata[idOf(p)] or {})[k]) end
    S.SetPlayerData = function(p, k, v) local id = idOf(p) W.pdata[id] = W.pdata[id] or {} W.pdata[id][k] = deepcopy(v) end
    S.GetPlayerCharacterId = function(src) return W.chars[src] end
    S.GetPlayerSteamId = function(src) return W.chars[src] and ('Steam_' .. W.chars[src]:gsub('#.*', '')) or nil end
    S.GetPlayer = function(src) return W.players[src] and deepcopy(W.players[src]) or nil end
    S.Notify = function(src, text, opts) W.notes[#W.notes + 1] = { src = src, text = text, type = opts and opts.type } end
    S.SendChatMessage = function(src, text) W.chat[#W.chat + 1] = { src = src, text = text } end
    S.RegisterCommand = function(name, fn) W.cmds[name] = fn end
    S.AddEventHandler = function(name, fn) W.events[name] = W.events[name] or {}; table.insert(W.events[name], fn) end
    S.RegisterNetEvent = function(name, a, b) W.handlers[name] = b or a end
    S.TriggerEvent = function() end
    S.TriggerClientEvent = function(name, src, ...) W.sent[#W.sent + 1] = { name = name, src = src, args = deepcopy({ ... }) } end
    S.SetTimeout = function(ms, fn) W.timers[#W.timers + 1] = { at = W.c + ms / 1000, fn = fn } end
    S.GetCurrentResourceName = function() return 'orp-health' end
    S.SetWorldSystem = function() end
    S.ResetWorldSystem = function() end
    -- the player's game: symptoms only reach a player who stands in the world, as with Day8
    local function fx(fn)
        return function(src, ...)
            if not (W.players[src] and W.players[src].spawned) then return false, 'player not in the world' end
            fn(src, ...)
            return true
        end
    end
    S.SetPlayerStatModifier = fx(function(src, id, stat, mult) per(W.mods, src)[id] = mult end)
    S.ClearPlayerStatModifier = fx(function(src, id) if id then per(W.mods, src)[id] = nil else W.mods[src] = {} end end)
    S.PlayPlayerScreenEffect = fx(function(src, name, strength) per(W.screens, src)[name] = strength end)
    S.StopPlayerScreenEffect = fx(function(src, name) if name then per(W.screens, src)[name] = nil else W.screens[src] = {} end end)
    S.PlayPlayerSound = fx(function(src, name, opts)
        if opts and opts.loop then local l = per(W.loops, src) l[name] = (l[name] or 0) + 1 end
        W.sounds[#W.sounds + 1] = { src = src, name = name }
    end)
    S.StopPlayerSound = fx(function(src, name) per(W.loops, src)[name] = nil end)
    S.RagdollPlayer = fx(function() end)
    S.DamagePlayer = fx(function() end)
    -- the game answers later: the test decides when
    S.TakeItem = function(src, item, count, cb)
        W.takes[#W.takes + 1] = function()
            if not W.players[src] then return cb(false, 'the player left') end
            local bag = per(W.bags, src)
            if (bag[item] or 0) < count then return cb(false, 'not enough ' .. item) end
            bag[item] = bag[item] - count
            cb(true, count)
        end
    end
    S.GiveItem = function(src, item, count) local bag = per(W.bags, src) bag[item] = (bag[item] or 0) + (count or 1) return true end
    local core = {
        GetOnlinePlayers = function()
            local t = {}
            for src, id in pairs(W.chars) do if W.players[src] then t[#t + 1] = { source = src, id = id } end end
            return t
        end,
        GetCharacter = function(_, p) local id = idOf(p) return id and { name = 'Char ' .. id } or nil end,
        GetJob = function(_, p) return { name = W.jobs[idOf(p)] or 'unemployed' } end,
        IsOnDuty = function(_, p) return W.duty[idOf(p)] == true end,
        GetMoney = function(_, p) return W.bank[idOf(p)] end,
        RemoveMoney = function(_, p, acc, n)
            local id = idOf(p)
            if type(n) ~= 'number' or n <= 0 or n ~= math.floor(n) then return false, 'amount must be a whole number above 0' end
            if (W.bank[id] or 0) < n then return false, 'not enough money' end
            W.bank[id] = W.bank[id] - n
            return true
        end,
        AddSocietyMoney = function(_, job, n) W.society[job] = (W.society[job] or 0) + n return true end,
    }
    S.exports = setmetatable({}, {
        __index = function(_, res)
            if res == 'orp-core' then return core end
            if res == 'orp-identity' then return { GetLook = function(_, p) return deepcopy(W.looks[idOf(p)]) end } end
            error('no running resource ' .. tostring(res))
        end,
        __call = function(_, name, fn) W.exports[name] = fn end,
    })
    local cfgEnv = {}
    local cf = assert(loadfile(dir .. '/config.default.lua'))
    setfenv(cf, cfgEnv); cf()
    S.Config = cfgEnv.Config
    W.S = S
    if before then before(W) end
    local f = assert(loadfile(dir .. '/server/main.lua'))
    setfenv(f, S); f()
    function W.fire(name, ...) for _, fn in ipairs(W.events[name] or {}) do fn(...) end end
    function W.net(src, name, ...) S.source = src; W.handlers[name](...) end
    function W.cmd(src, name, ...) W.cmds[name](src, { ... }) end
    -- joining: orp-core loads the character before the player stands in the world
    function W.join(src, id, o)
        o = o or {}
        W.players[src] = { source = src, name = 'P' .. src, position = o.pos or { x = src, y = 0, z = 0 }, spawned = false }
        W.chars[src] = id
        W.jobs[id] = o.job
        W.bank[id] = o.bank or W.bank[id] or 0
        W.bags[src] = o.bag or {}
        W.fire('orp:playerLoaded', src, { name = 'Char ' .. id })
    end
    function W.spawn(src, how) W.players[src].spawned = true W.fire('playerSpawned', W.players[src], how or 'JoinMultiplayer') end
    function W.leave(src) W.fire('playerDropped', W.players[src], 'disconnect') W.players[src] = nil W.chars[src] = nil end
    function W.switch(src, id) W.chars[src] = id W.fire('orp:playerLoaded', src, { name = 'Char ' .. id }) end
    -- time passes; every timer that is due runs at its own moment (the symptom rounds every TickSeconds)
    function W.wait(seconds)
        local target = W.c + seconds
        while true do
            local best, bi
            for i, t in ipairs(W.timers) do if t.at <= target and (not best or t.at < best.at) then best, bi = t, i end end
            if not best then break end
            table.remove(W.timers, bi)
            if best.at > W.c then W.t = W.t + (best.at - W.c); W.c = best.at end
            best.fn()
        end
        W.t = W.t + (target - W.c); W.c = target
    end
    function W.answerTakes() while #W.takes > 0 do table.remove(W.takes, 1)() end end
    function W.saved(id) return ((W.pdata[id] or {}).conditions) or {} end
    function W.status(src)
        for i = #W.sent, 1, -1 do
            local e = W.sent[i]
            if e.name == 'orp-health:status' and e.src == src then return e.args[1] end
        end
    end
    function W.noted(src, pat, kind)
        for _, n in ipairs(W.notes) do
            if n.src == src and n.text:find(pat, 1, true) and (kind == nil or n.type == kind) then return true end
        end
        return false
    end
    W.fire('onResourceStart', 'orp-health', store ~= nil)
    return W
end

local function medic(W, src, id, bag)
    W.join(src, id, { job = 'ambulance', bag = bag })
    W.spawn(src)
    W.duty[id] = true
end

-- 1. a reconnect: the character is loaded before the player stands in the world; the symptoms come once they do
do
    local W = newWorld({ ['1001'] = { conditions = { sprain = { left = 200 }, bleeding = { left = 60 } } } })
    W.join(1, '1001')
    W.spawn(1)
    check((W.mods[1] or {})['orp-health:sprain:run'] == 0.6, 'reconnect: the limp of a sprained leg is back once the player stands in the world')
    check((W.loops[1] or {}).buff_bleeding == 1, 'reconnect: the bleeding sound plays again, once')
    W.S.Config.ClearOnDeath = false
    W.fire('playerDied', W.players[1])
    W.spawn(1, 'Died')
    check((W.loops[1] or {}).buff_bleeding == 1 and (W.mods[1] or {})['orp-health:sprain:run'] == 0.6,
        'respawn (ClearOnDeath off): the symptoms are put on again without doubling the sound')
end

-- 2. a character switch: the character played until then keeps the time it had left, the next one starts clean
do
    local W = newWorld()
    W.join(1, '1001'); W.spawn(1)
    W.exports.AddCondition(1, 'bleeding')                          -- 90 s
    W.wait(60)
    W.switch(1, '1001#2')
    local b = W.saved('1001').bleeding
    check(b ~= nil and b.left ~= nil and b.left <= 31, 'switch: the old character keeps the bleeding time it had left (not 90 s again)')
    check(next(W.mods[1] or {}) == nil and not (W.loops[1] or {}).buff_bleeding, 'switch: the next character neither limps nor bleeds')
    local list = W.status(1)
    check(type(list) == 'table' and #list == 0 and next(list) == nil, 'switch: the HUD gets an empty list for the next character')
    W.switch(1, '1001')
    check(W.exports.HasCondition(1, 'bleeding') and W.exports.GetConditions(1).bleeding.left <= 31, 'switch back: the bleeding goes on where it was')
end

-- 3. an infection keeps getting worse on schedule over a relog (the stage timer started again on every load)
do
    local W = newWorld()
    W.join(1, '1001'); W.spawn(1)
    W.exports.AddCondition(1, 'infection')                         -- stage 1, the next stage after 600 s
    W.wait(500)
    W.leave(1)
    W.join(1, '1001'); W.spawn(1)
    W.wait(110)
    check(W.exports.GetConditions(1).infection.stage == 2, 'relog: the infection reaches stage 2 after 600 s in all (a relog no longer resets it)')
end

-- 4. an ensure: conditions, their time and the infection's schedule come back, with one round of symptoms
do
    local store = {}
    local W = newWorld(store)
    W.join(1, '1001'); W.spawn(1)
    W.exports.AddCondition(1, 'infection')                         -- the next stage after 600 s
    W.wait(490)
    W.exports.AddCondition(1, 'bleeding')                          -- 90 s
    W.wait(30)
    W.fire('onResourceStop', 'orp-health')
    local W2 = newWorld(store, function(W2) W2.players, W2.chars, W2.t, W2.c = W.players, W.chars, W.t, W.c end)
    check(#W2.timers == 1, 'ensure: one round of symptoms runs, not two')
    local c = W2.exports.GetConditions(1)
    check(c.bleeding and c.bleeding.left <= 61 and c.bleeding.left >= 59, 'ensure: the bleeding keeps its time left')
    check((W2.loops[1] or {}).buff_bleeding == 1, 'ensure: the symptoms are on at once (the player is in the world)')
    W2.wait(100)
    check(W2.exports.GetConditions(1).infection.stage == 2, 'ensure: the infection keeps its schedule (stage 2 after 600 s in all)')
end

-- 5. antibiotics twice: the second dose does not restart the cure
do
    local W = newWorld()
    W.join(1, '1001'); W.spawn(1)
    W.exports.AddCondition(1, 'infection')
    W.net(1, 'orp-health:used', 'drugAntibiotics', true)          -- cured within 120 s
    W.wait(60)
    W.net(1, 'orp-health:used', 'drugAntibiotics', true)
    W.wait(65)
    check(not W.exports.HasCondition(1, 'infection'), 'antibiotics: a second dose does not push the cure back (cured 2 minutes after the first)')
end

-- 6. /treat twice while the game still answers: one item, one fee, the second is refused
do
    local W = newWorld()
    W.join(1, '1001', { bank = 500 }); W.spawn(1)
    medic(W, 2, '2002', { drugAntibiotics = 2 })
    W.exports.AddCondition(1, 'infection')
    W.cmd(2, 'treat', '1')
    W.cmd(2, 'treat', '1')
    W.answerTakes()
    check(W.bags[2].drugAntibiotics == 1, '/treat twice: one dose of antibiotics is used')
    check(W.bank['1001'] == 450 and W.society.ambulance == 50, '/treat twice: the patient pays once')
    check(W.noted(2, 'being treated already', 'error'), '/treat twice: the second is refused while the first runs')
    check(W.noted(2, 'Treated: patient now', 'success') and W.noted(1, 'Medical treatment: $50', 'info'), '/treat: the medic and the patient are told')
    W.cmd(2, 'treat', '1')
    W.answerTakes()
    check(W.bags[2].drugAntibiotics == 1 and W.bank['1001'] == 450 and W.noted(2, 'You carry nothing that helps', 'error'),
        '/treat: antibiotics that already work are not given again, and cost nothing')
end

-- 7. a broken leg in a cast takes no second cast; nothing is taken from the medic's bag for nothing
do
    local W = newWorld()
    W.join(1, '1001', { bank = 500 }); W.spawn(1)
    medic(W, 2, '2002', { medicalPlasterCast = 2, medicalSplint = 1 })
    W.exports.AddCondition(1, 'fracture')
    W.cmd(2, 'treat', '1'); W.answerTakes()
    check(W.bags[2].medicalPlasterCast == 1 and W.bags[2].medicalSplint == 1 and W.bank['1001'] == 450, '/treat: a broken leg gets a cast, the patient pays')
    W.cmd(2, 'treat', '1'); W.answerTakes()
    check(W.bags[2].medicalPlasterCast == 1 and W.bags[2].medicalSplint == 1 and W.bank['1001'] == 450 and #W.takes == 0,
        '/treat: a leg already in a cast takes no second cast or splint and costs nothing')
    check(W.noted(2, 'treated already', 'error'), '/treat: the medic hears that everything is treated already')
    W.exports.AddCondition(1, 'bleeding')
    W.cmd(2, 'treat', '1'); W.answerTakes()
    check(W.noted(2, 'You carry nothing that helps', 'error') and W.bank['1001'] == 450, '/treat: without a bandage the medic is told, nothing is paid')
end

-- 8. medics without items: a treated condition cannot be charged for again and again
do
    local W = newWorld()
    W.S.Config.MedicNeedsItems = false
    W.join(1, '1001', { bank = 500 }); W.spawn(1)
    medic(W, 2, '2002')
    W.exports.AddCondition(1, 'sprain')
    W.cmd(2, 'treat', '1')
    check(W.bank['1001'] == 450 and W.noted(2, 'Treated: patient now Sprained leg (treated)', 'success'), '/treat without items: splinted, paid, the medic is told')
    W.cmd(2, 'treat', '1')
    W.cmd(2, 'treat', '1')
    check(W.bank['1001'] == 450 and W.noted(2, 'treated already', 'error'), '/treat without items: a splinted leg is not paid for again')
end

-- 9. the fee: the EMS account only gets what the patient paid
do
    local W = newWorld()
    W.S.Config.TreatFee = 12.5
    W.join(1, '1001', { bank = 500 }); W.spawn(1)
    medic(W, 2, '2002', { medicalSplint = 1 })
    W.exports.AddCondition(1, 'sprain')
    W.cmd(2, 'treat', '1'); W.answerTakes()
    check((W.society.ambulance or 0) == 500 - W.bank['1001'] and W.bank['1001'] == 488, 'fee: a fee that is not a whole number is paid as whole dollars, and only what was paid is booked')
end

-- 10. female characters use the female voice (the look is kept by orp-identity)
do
    local W = newWorld()
    W.looks['1001'] = { male = false }
    W.join(1, '1001'); W.spawn(1)
    W.exports.AddCondition(1, 'sprain')
    check(W.sounds[#W.sounds] and W.sounds[#W.sounds].name == 'player2painsm', 'voice: a female character groans with the female voice')
    W.join(2, '2002'); W.spawn(2)
    W.exports.AddCondition(2, 'sprain')
    check(W.sounds[#W.sounds] and W.sounds[#W.sounds].name == 'player1painsm', 'voice: a male character with the male voice')
end

-- 11. the HUD: an array with the time left, sent again when what the HUD shows changes, empty when nothing is left
do
    local W = newWorld()
    W.join(1, '1001'); W.spawn(1)
    W.exports.AddCondition(1, 'bleeding')
    local first = W.status(1)
    check(type(first) == 'table' and #first == 1 and first[1].left == 90, 'hud: the list is an array with the time left')
    W.wait(33)
    local now = W.status(1)
    check(now and now[1] and now[1].left < 60 and now[1].left > 50, 'hud: the time left is sent again when the HUD would show another value')
    local sent = #W.sent
    W.exports.AddCondition(1, 'sprain')
    W.exports.TreatWithItem(1, 'medicalSplint')
    W.wait(4)
    local list = W.status(1)
    check(#list == 2 and list[2].treated == true, 'hud: a treated condition shows as treated')
    W.exports.CureCondition(1, 'bleeding'); W.exports.CureCondition(1, 'sprain')
    local empty = W.status(1)
    check(type(empty) == 'table' and next(empty) == nil and #W.sent > sent, 'hud: an empty list when nothing is left')
end

-- 12. messages are notifications, not also chat lines; the commands answer as notifications
do
    local W = newWorld()
    W.join(1, '1001'); W.spawn(1)
    W.exports.AddCondition(1, 'sprain')
    check(W.noted(1, 'Sprained leg', 'error') and #W.chat == 0, 'notify: a new condition shows as a notification, not also as a chat line')
    W.cmd(1, 'health')
    check(W.noted(1, 'You: Sprained leg', 'info') and #W.chat == 0, '/health: answers as a notification')
    medic(W, 2, '2002')
    W.cmd(2, 'diagnose', '1')
    check(W.noted(2, 'Patient 1: Sprained leg', 'info'), '/diagnose: answers as a notification')
    W.cmd(2, 'treat', 'x')
    check(W.noted(2, 'Usage: /treat', 'error'), '/treat: the usage as a notification')
    W.cmd(3, 'cure', '1')
    check(not W.exports.HasCondition(1, 'sprain') and W.noted(1, 'A staff member cured you.', 'success'), '/cure: cured and told')
end

-- 13. the client: stopping takes its lines off the HUD (they stayed there frozen)
do
    local C = { events = {}, net = {}, fired = {} }
    local S = { pairs = pairs, ipairs = ipairs, next = next, type = type, tostring = tostring, tonumber = tonumber, math = math,
        string = string, table = table, pcall = pcall, rawget = rawget }
    S._G = S
    S.RegisterNetEvent = function(name, fn) C.net[name] = fn end
    S.AddEventHandler = function(name, fn) C.events[name] = C.events[name] or {}; table.insert(C.events[name], fn) end
    S.TriggerEvent = function(name, ...) C.fired[#C.fired + 1] = { name = name, args = { ... } } end
    S.TriggerServerEvent = function() end
    S.CreateThread = function() end
    S.Wait = function() end
    S.GetCurrentResourceName = function() return 'orp-health' end
    local f = assert(loadfile(dir .. '/client/main.lua'))
    setfenv(f, S); f()
    C.net['orp-health:status']({ { name = 'bleeding', label = 'Bleeding' } })
    for _, fn in ipairs(C.events.onClientResourceStop or {}) do fn('orp-health') end
    local last = C.fired[#C.fired]
    check(last and last.name == 'orp-hud:conditions' and type(last.args[1]) == 'table' and next(last.args[1]) == nil,
        'client: stopping takes the conditions off the HUD')
end

-- 14. what takes health is on screen in time, with what helps; nothing is taken from a downed player
do
    local W = newWorld()
    local hits, downed = {}, {}
    W.S.DamagePlayer = function(src, amount, kind) hits[#hits + 1] = { src = src, amount = amount, kind = kind } return true end
    W.S.IsPlayerDowned = function(src) return downed[src] == true end
    W.join(1, '1001'); W.spawn(1)
    W.exports.AddCondition(1, 'bleeding')
    check(W.noted(1, 'Bleeding: You lose health. A bandage', 'error'), 'help: a new condition says what helps against it')
    local entry = W.status(1)[1]
    check(entry and entry.hurts == true, 'help: the HUD marks a condition that takes health')
    W.wait(9)
    local n = 0
    for _, note in ipairs(W.notes) do if note.text:find('Bleeding takes your health. A bandage', 1, true) then n = n + 1 end end
    check(#hits >= 2 and n == 1, 'help: while it takes health a reminder names what helps, once per RemindSeconds')
    check(W.exports.GetLastHarm(1) == 'Bleeding', 'cause: orp-ems can ask what took the health last')
    W.wait(30)
    check(W.exports.GetLastHarm(1) == 'Bleeding' and W.exports.GetLastHarm(1, 1) == nil, 'cause: only within the seconds asked for')
    downed[1] = true
    local before = #hits
    W.wait(20)
    check(#hits == before, 'downed: a condition takes no health from a downed player (orp-ems counts their time)')
    downed[1] = false
    W.wait(5)
    check(#hits > before, 'downed: back on their feet the bleeding takes health again')
    W.exports.AddCondition(1, 'sprain')
    local sprain
    for _, e in ipairs(W.status(1)) do if e.name == 'sprain' then sprain = e end end
    check(sprain and sprain.hurts == nil, 'help: a sprain is not marked as taking health')
end

-- 15. the infection says when it starts to take health
do
    local W = newWorld()
    W.join(1, '1001'); W.spawn(1)
    W.exports.AddCondition(1, 'infection')
    check(W.noted(1, 'Infection: From stage 3 it takes health. Antibiotics cure it', 'error'), 'infection: the start says what cures it')
    W.wait(1205)
    check(W.exports.GetConditions(1).infection.stage == 3 and W.noted(1, 'Infection: stage 3 of 4, it takes your health now. Antibiotics', 'error'),
        'infection: stage 3 says it takes health from now on')
end

print(('%d passed, %d failed'):format(passes, failures))
os.exit(failures == 0 and 0 or 1)
