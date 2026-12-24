-- Runs orp-hygiene's server script (with its shared helpers) against stub natives and a fake orp-core: the filthy buff
-- over reconnects, character switches and restarts, washing with soap, the HUD line and the smell. Also the client's
-- HUD list.
-- usage: luajit tests/stub_run.lua <path to resources/[orp]/orp-hygiene>   (LuaJIT or Lua 5.1: uses setfenv)
local dir = assert(arg[1], 'usage: luajit tests/stub_run.lua <orp-hygiene folder>')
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
    local W = { pdata = store or {}, players = {}, chars = {}, bags = {}, buffs = {}, blocks = {}, notes = {}, chat = {}, sent = {},
        cmds = {}, events = {}, handlers = {}, exports = {}, timers = {}, takes = {}, t = 100000, c = 1000 }
    local S = { pairs = pairs, ipairs = ipairs, next = next, type = type, tostring = tostring, tonumber = tonumber, math = math,
        string = string, table = table, pcall = pcall, error = error, print = function() end, select = select, rawget = rawget }
    S._G = S
    S.os = { time = function() return W.t end, clock = function() return W.c end }
    local function idOf(p) if type(p) == 'number' then return W.chars[p] end return p end
    local function per(t, src) t[src] = t[src] or {} return t[src] end
    local function inWorld(src) return W.players[src] and W.players[src].spawned end
    S.GetPlayerData = function(p, k) return deepcopy((W.pdata[idOf(p)] or {})[k]) end
    S.SetPlayerData = function(p, k, v) local id = idOf(p) W.pdata[id] = W.pdata[id] or {} W.pdata[id][k] = deepcopy(v) end
    S.GetPlayerCharacterId = function(src) return W.chars[src] end
    S.GetPlayerSteamId = function(src) return W.chars[src] and ('Steam_' .. W.chars[src]:gsub('#.*', '')) or nil end
    S.GetPlayer = function(src)
        local p = W.players[src]
        if not p then return nil end
        local c = deepcopy(p)
        c.entityId = p.spawned and (100 + src) or -1
        if not p.spawned then c.position = { x = 0, y = 0, z = 0 } end
        return c
    end
    S.Notify = function(src, text, opts) W.notes[#W.notes + 1] = { src = src, text = text, type = opts and opts.type } end
    S.SendChatMessage = function(src, text) W.chat[#W.chat + 1] = { src = src, text = text } end
    S.RegisterCommand = function(name, fn) W.cmds[name] = fn end
    S.AddEventHandler = function(name, fn) W.events[name] = W.events[name] or {}; table.insert(W.events[name], fn) end
    S.RegisterNetEvent = function(name, a, b) W.handlers[name] = b or a end
    S.TriggerEvent = function() end
    S.TriggerClientEvent = function(name, src, ...) W.sent[#W.sent + 1] = { name = name, src = src, args = deepcopy({ ... }) } end
    S.SetTimeout = function(ms, fn) W.timers[#W.timers + 1] = { at = W.c + ms / 1000, fn = fn } end
    S.GetCurrentResourceName = function() return 'orp-hygiene' end
    -- the game keeps buffs with the player (in its save, over a reconnect), not with the character
    S.AddPlayerBuff = function(src, name)
        if not inWorld(src) then return false, 'player not in the world' end
        per(W.buffs, src)[name] = true
        return true
    end
    S.RemovePlayerBuff = function(src, name)
        if not inWorld(src) then return false, 'player not in the world' end
        per(W.buffs, src)[name] = nil
        return true
    end
    S.SetPlayerStatModifier = function() return true end
    S.ClearPlayerStatModifier = function() return true end
    S.PlayPlayerSound = function() return true end
    S.GetBlock = function(x, y, z) local b = W.blocks[x .. ',' .. y .. ',' .. z] return b and { x = x, y = y, z = z, name = b } or nil end
    S.GetBiomeAt = function() return 'pine_forest' end
    S.GetBiomeWeather = function() return { rain = 0 } end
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
    local core = {
        GetOnlinePlayers = function()
            local t = {}
            for src, id in pairs(W.chars) do if W.players[src] then t[#t + 1] = { source = src, id = id } end end
            return t
        end,
    }
    S.exports = setmetatable({}, {
        __index = function(_, res) if res == 'orp-core' then return core end error('no running resource ' .. tostring(res)) end,
        __call = function(_, name, fn) W.exports[name] = fn end,
    })
    local cfgEnv = {}
    local cf = assert(loadfile(dir .. '/config.default.lua'))
    setfenv(cf, cfgEnv); cf()
    S.Config = cfgEnv.Config
    W.S = S
    if before then before(W) end
    for _, file in ipairs({ '/shared/hygiene.lua', '/server/main.lua' }) do
        local f = assert(loadfile(dir .. file))
        setfenv(f, S); f()
    end
    function W.fire(name, ...) for _, fn in ipairs(W.events[name] or {}) do fn(...) end end
    function W.net(src, name, ...) S.source = src; W.handlers[name](...) end
    function W.cmd(src, name, ...) W.cmds[name](src, { ... }) end
    -- joining: orp-core loads the character before the player stands in the world
    function W.join(src, id, o)
        o = o or {}
        W.players[src] = { source = src, name = 'P' .. src, position = o.pos or { x = 10 * src, y = 60, z = 0 }, spawned = false }
        W.chars[src] = id
        W.bags[src] = o.bag or {}
        W.fire('orp:playerLoaded', src, { name = 'Char ' .. id })
    end
    function W.spawn(src, how) W.players[src].spawned = true W.fire('playerSpawned', W.players[src], how or 'JoinMultiplayer') end
    function W.leave(src) W.fire('playerDropped', W.players[src], 'disconnect') W.players[src] = nil W.chars[src] = nil end
    function W.switch(src, id) W.chars[src] = id W.fire('orp:playerLoaded', src, { name = 'Char ' .. id }) end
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
    function W.hasBuff(src) return (W.buffs[src] or {}).buffOrpFilthy == true end
    function W.noted(src, pat, kind)
        for _, n in ipairs(W.notes) do
            if n.src == src and n.text:find(pat, 1, true) and (kind == nil or n.type == kind) then return true end
        end
        return false
    end
    function W.count(src, pat)
        local n = 0
        for _, x in ipairs(W.notes) do if x.src == src and x.text:find(pat, 1, true) then n = n + 1 end end
        return n
    end
    function W.status(src)
        for i = #W.sent, 1, -1 do
            local e = W.sent[i]
            if e.name == 'orp-hygiene:status' and e.src == src then return e.args[1], true end
        end
    end
    -- a shower next to where player src stands
    function W.shower(src)
        local p = W.players[src].position
        W.blocks[(p.x + 1) .. ',' .. p.y .. ',' .. p.z] = 'shower01'
        return p.x + 1.2, p.y + 0.5, p.z + 0.4
    end
    W.fire('onResourceStart', 'orp-hygiene', store ~= nil)
    return W
end

-- 1. the game keeps the filthy buff with the player: a clean character loses one left from another character
do
    local W = newWorld({ ['1001'] = { hygiene = 100 } })
    W.buffs[1] = { buffOrpFilthy = true }                          -- from the character played last time
    W.join(1, '1001')
    W.spawn(1)
    check(not W.hasBuff(1), 'buff: a clean character loses the filthy buff the game kept from another character')
end

-- 2. a filthy character gets the buff once in the world; a character switch takes it off and puts it back
do
    local W = newWorld({ ['1001'] = { hygiene = 5 } })
    W.join(1, '1001')
    check(not W.hasBuff(1), 'buff: nothing before the player stands in the world')
    W.spawn(1)
    check(W.hasBuff(1), 'buff: a filthy character gets it once in the world')
    W.switch(1, '1001#2')
    check(not W.hasBuff(1), 'switch: the next (clean) character loses it')
    W.switch(1, '1001')
    check(W.hasBuff(1), 'switch: the filthy character gets it back')
    W.fire('playerDied', W.players[1]); W.buffs[1].buffOrpFilthy = nil      -- the game drops it on death
    W.spawn(1, 'Died')
    check(W.hasBuff(1), 'respawn: the buff comes back while still filthy')
end

-- 3. an ensure takes the buff off on stop and puts it back on start; the value is kept
do
    local store = { ['1001'] = { hygiene = 10 } }
    local W = newWorld(store)
    W.join(1, '1001'); W.spawn(1)
    W.fire('onResourceStop', 'orp-hygiene')
    check(not W.hasBuff(1) and W.pdata['1001'].hygiene == 10, 'ensure: the buff goes on stop, the value is saved')
    local W2 = newWorld(store, function(W2) W2.players, W2.chars, W2.buffs = W.players, W.chars, W.buffs end)
    check(W2.hasBuff(1) and W2.exports.GetHygiene(1) == 10, 'ensure: back on start with the same value')
    check(#W2.timers == 1, 'ensure: one round runs, not two')
end

-- 4. washing: pressing again while the soap is taken starts no second wash; the player hears why
do
    local W = newWorld({ ['1001'] = { hygiene = 20 } })
    W.join(1, '1001', { bag = { orpSoap = 2 } }); W.spawn(1)
    local x, y, z = W.shower(1)
    W.net(1, 'orp-hygiene:wash', x, y, z)
    W.net(1, 'orp-hygiene:wash', x, y, z)
    check(W.noted(1, 'You are already washing.', 'info'), 'wash: a second press while washing says so')
    W.wait(6)                                                      -- the wash ends; the soap is asked for
    W.net(1, 'orp-hygiene:wash', x, y, z)                          -- pressed again before the game answered
    W.answerTakes()
    W.wait(6); W.answerTakes()
    check(W.count(1, 'Washing...') == 1 and W.bags[1].orpSoap == 1, 'wash: one wash and one soap, also when pressed while the soap was taken')
    check(W.noted(1, 'Washed with soap: hygiene 100%', 'success') and W.exports.GetHygiene(1) >= 99.9, 'wash: soap brings you to 100%')
end

-- 5. soap is only used when it adds something
do
    local W = newWorld({ ['1001'] = { hygiene = 70 } })
    W.join(1, '1001', { bag = { orpSoap = 1 } }); W.spawn(1)
    local x, y, z = W.shower(1)
    W.net(1, 'orp-hygiene:wash', x, y, z)
    W.wait(6); W.answerTakes()
    check(W.bags[1].orpSoap == 1 and W.noted(1, 'Washed: hygiene 100%', 'success'), 'soap: kept when the wash alone gets you clean')
    W.net(1, 'orp-hygiene:wash', x, y, z)
    check(W.noted(1, 'You just washed.', 'info'), 'wash: the cooldown says so')
end

-- 6. messages are notifications, not also chat lines; /hygiene answers as a notification
do
    local W = newWorld({ ['1001'] = { hygiene = 100 } })
    W.join(1, '1001'); W.spawn(1)
    W.cmd(1, 'hygiene')
    check(W.noted(1, 'Hygiene: 100% (Clean)', 'info') and #W.chat == 0, '/hygiene: answers as a notification')
    W.net(1, 'orp-hygiene:wash', 500, 60, 500)
    check(W.noted(1, 'You cannot wash here.', 'info') and #W.chat == 0, 'wash: no wash block says so, without a chat line')
    W.cmd(0, 'sethygiene', '1', '12.5')
    check(W.exports.GetHygiene(1) == 12.5 and W.pdata['1001'].hygiene == 12.5, '/sethygiene: set and saved')
end

-- 7. hygiene switched off: a filthy buff the game kept from before goes when the player spawns
do
    local W = newWorld(nil, function(W) W.S.Config.Enabled = false end)
    W.buffs[1] = { buffOrpFilthy = true }
    W.join(1, '1001'); W.spawn(1)
    check(not W.hasBuff(1), 'off: a player who spawns loses a filthy buff left from before')
end

-- 8. the HUD line and the smell
do
    local W = newWorld({ ['1001'] = { hygiene = 10 }, ['2002'] = { hygiene = 100 } })
    W.join(1, '1001', { pos = { x = 0, y = 60, z = 0 } }); W.spawn(1)
    W.join(2, '2002', { pos = { x = 2, y = 60, z = 0 } }); W.spawn(2)
    local entry = W.status(1)
    check(type(entry) == 'table' and entry.label == 'Filthy · hygiene 10%' and entry.hygiene == true, 'hud: a filthy character gets the line')
    local e2, sent = W.status(2)
    check(sent and e2 == nil, 'hud: a clean character gets no line')
    W.wait(10)
    check(W.noted(2, 'Someone close by really needs a wash.', 'info') and #W.chat == 0, 'smell: a player close by notices, as a notification only')
    local stinky
    for _, e in ipairs(W.sent) do if e.name == 'orp-hygiene:stinky' then stinky = e.args[1] end end
    check(type(stinky) == 'table' and #stinky == 1 and stinky[1] == 101, 'smell: everyone gets the list of smelly players')
end

-- 9. the client: its line is merged into orp-health's list for orp-hud, always as an array, and taken off on stop
do
    local C = { events = {}, net = {}, fired = {}, later = {} }
    local S = { pairs = pairs, ipairs = ipairs, next = next, type = type, tostring = tostring, tonumber = tonumber, math = math,
        string = string, table = table, pcall = pcall, rawget = rawget }
    S._G = S
    S.Config = { Enabled = true, Wash = {}, Stink = {} }
    S.RegisterNetEvent = function(name, fn) C.net[name] = fn end
    S.AddEventHandler = function(name, fn) C.events[name] = C.events[name] or {}; table.insert(C.events[name], fn) end
    S.TriggerEvent = function(name, ...)
        C.fired[#C.fired + 1] = { name = name, args = deepcopy({ ... }) }
        for _, fn in ipairs(C.events[name] or {}) do fn(...) end
    end
    S.TriggerServerEvent = function() end
    S.SetTimeout = function(ms, fn) C.later[#C.later + 1] = fn end
    S.CreateThread = function() end
    S.Wait = function() end
    S.RegisterCommand = function() end
    S.RegisterKeyMapping = function() end
    S.GetCurrentResourceName = function() return 'orp-hygiene' end
    for _, file in ipairs({ '/shared/hygiene.lua', '/client/main.lua' }) do
        local f = assert(loadfile(dir .. file))
        setfenv(f, S); f()
    end
    local function run() local l = C.later C.later = {} for _, fn in ipairs(l) do fn() end end
    local function last() for i = #C.fired, 1, -1 do if C.fired[i].name == 'orp-hud:conditions' then return C.fired[i].args[1] end end end
    C.net['orp-hygiene:status']({ name = 'hygiene', label = 'Dirty · hygiene 20%', hygiene = true }, 20)
    local l = last()
    check(type(l) == 'table' and #l == 1 and l[1].name == 'hygiene', 'client: the hygiene line goes to the HUD')
    S.TriggerEvent('orp-hud:conditions', { { name = 'bleeding', label = 'Bleeding' } })   -- orp-health's list
    run()
    l = last()
    check(#l == 2 and l[1].name == 'bleeding' and l[2].name == 'hygiene', 'client: merged with orp-health\'s list')
    S.TriggerEvent('orp-hud:conditions', {})
    run()
    l = last()
    check(#l == 1 and l[1].name == 'hygiene', 'client: orp-health\'s empty list keeps the hygiene line')
    C.net['orp-hygiene:status'](nil, 80)
    l = last()
    check(type(l) == 'table' and next(l) == nil, 'client: clean again, the HUD gets an empty list')
end

-- Exertion: with GetPlayerStat the script reads one number twice a second and never gets the table of all stats; with an
-- older Day8 the event does it. Both report the same for the same run, but for the half second between two looks.
do
    local function report(new)
        local C = { events = {}, threads = {}, sent = {} }
        local stats = { stamina = 100, maxStamina = 120, temperature = 50 }
        local S = { pairs = pairs, ipairs = ipairs, next = next, type = type, tostring = tostring, tonumber = tonumber, math = math,
            string = string, table = table, pcall = pcall, rawget = rawget }
        S._G = S
        S.Config = { Enabled = true, Wash = {}, Stink = {}, TickSeconds = 10 }
        S.AddEventHandler = function(name, fn) C.events[name] = fn end
        S.TriggerServerEvent = function(name, data) if name == 'orp-hygiene:report' then C.sent[#C.sent + 1] = data end end
        S.CreateThread = function(fn) C.threads[#C.threads + 1] = { co = coroutine.create(fn), at = 0 } end
        S.Wait = function(ms) coroutine.yield(ms) end
        S.GetCurrentResourceName = function() return 'orp-hygiene' end
        for _, n in ipairs({ 'RegisterNetEvent', 'TriggerEvent', 'SetTimeout', 'RegisterCommand', 'RegisterKeyMapping' }) do S[n] = function() end end
        if new then S.GetPlayerStat = function(name) return stats[name] end end
        for _, file in ipairs({ '/shared/hygiene.lua', '/client/main.lua' }) do
            local f = assert(loadfile(dir .. file))
            setfenv(f, S); f()
        end
        for now = 0, 13500, 250 do
            stats.stamina = now <= 8000 and 100 - now / 8000 * 30 or math.min(100, stats.stamina + 2.5)   -- 30 spent, then back
            if C.events.playerStatsChanged then C.events.playerStatsChanged(stats) end
            for _, t in ipairs(C.threads) do
                if t.at <= now and coroutine.status(t.co) == 'suspended' then
                    local ok, ms = coroutine.resume(t.co)
                    if ok and ms then t.at = now + ms end
                end
            end
        end
        return C.sent[1], C.events.playerStatsChanged ~= nil
    end
    local a, listensA = report(true)
    local b, listensB = report(false)
    check(not listensA and listensB, 'client: with GetPlayerStat it does not listen to the stats, with an older Day8 it does')
    check(a and b and math.abs(b.exert - 0.5) < 0.001 and math.abs(a.exert - 0.5) <= 0.5 * 0.5 / 8 + 0.001 and a.temp == 50 and b.temp == 50,
        ('client: the same exertion and temperature either way (%s, %s)'):format(tostring(a and a.exert), tostring(b and b.exert)))
end

-- An old config.lua with the wash key K (the phone's key): no wash key, one line in the server log; another key stays.
do
    local function clientKeys(wash)
        local keys = {}
        local S = { pairs = pairs, ipairs = ipairs, next = next, type = type, tostring = tostring, tonumber = tonumber, math = math,
            string = string, table = table, pcall = pcall, rawget = rawget, select = select }
        S._G = S
        S.Config = { Enabled = true, Wash = wash, Stink = {} }
        for _, n in ipairs({ 'RegisterNetEvent', 'AddEventHandler', 'TriggerEvent', 'TriggerServerEvent', 'SetTimeout', 'CreateThread',
            'Wait', 'RegisterCommand' }) do S[n] = function() end end
        S.RegisterKeyMapping = function(cmd, _, _, key) keys[#keys + 1] = cmd .. '=' .. tostring(key) end
        S.GetCurrentResourceName = function() return 'orp-hygiene' end
        for _, file in ipairs({ '/shared/hygiene.lua', '/client/main.lua' }) do
            local f = assert(loadfile(dir .. file))
            setfenv(f, S); f()
        end
        return table.concat(keys, ' ')
    end
    check(clientKeys({ Key = 'K', Command = 'wash' }) == '', 'wash key: an old K binds no key (K stays the phone)')
    check(clientKeys({ Key = 'J', Command = 'wash' }) == 'wash=J', 'wash key: another key is kept')
    local printed = {}
    newWorld(nil, function(W) W.S.Config.Wash.Key = 'K' W.S.print = function(line) printed[#printed + 1] = tostring(line) end end)
    local told = 0
    for _, line in ipairs(printed) do if line:find("Wash.Key 'K'", 1, true) then told = told + 1 end end
    check(told == 1, 'wash key: the server log says so once')
    printed = {}
    newWorld(nil, function(W) W.S.Config.Wash.Key = 'J' W.S.print = function(line) printed[#printed + 1] = tostring(line) end end)
    told = 0
    for _, line in ipairs(printed) do if line:find('Wash.Key', 1, true) then told = told + 1 end end
    check(told == 0, 'wash key: nothing in the log for a key that is not the old one')
end

print(('%d passed, %d failed'):format(passes, failures))
os.exit(failures == 0 and 0 or 1)
