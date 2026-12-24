-- Runs orp-admin's server scripts against stub natives and fake exports (permissions, reports, teleports, heal, safe
-- mode, weather, bans, item spawns), and its client script against a stub page.
-- usage: luajit tests/stub_run.lua <path to resources/[orp]/orp-admin>   (LuaJIT or Lua 5.1: uses setfenv)
local dir = assert(arg[1], 'usage: luajit tests/stub_run.lua <orp-admin folder>')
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

local function loadConfig(overrides)
    local env = {}
    local cf = assert(loadfile(dir .. '/config.default.lua'))
    setfenv(cf, env); cf()
    for k, v in pairs(overrides or {}) do env.Config[k] = v end
    return env.Config
end

-- the presets d8-weather has (d8-weather/shared/constants.lua)
local D8_PRESETS = { clear = true, rain = true, storm = true, snow = true, blizzard = true, fog = true, sandstorm = true,
    acid = true, hail = true, ashfall = true, aurora = true, rainbow = true }

local function newWorld(opts)
    opts = opts or {}
    local W = { kvp = opts.kvp or {}, players = {}, aces = {}, notes = {}, chat = {}, sent = {}, handlers = {}, cmds = {},
        cmdAce = {}, events = {}, exports = {}, timers = {}, given = {}, moved = {}, safe = {}, bans = {}, dropped = {},
        conditions = {}, cured = {}, weather = {}, running = { ['orp-core'] = true, ['orp-health'] = true, ['d8-weather'] = true } }
    local S = { pairs = pairs, ipairs = ipairs, next = next, type = type, tostring = tostring, tonumber = tonumber, math = math,
        string = string, table = table, os = os, pcall = pcall, error = error, select = select,
        rawget = rawget, unpack = unpack }
    S._G = S
    W.printed = {}
    S.print = function(line) W.printed[#W.printed + 1] = tostring(line) end
    S.GetResourceKvp = function(k) return deepcopy(W.kvp[k]) end
    S.SetResourceKvp = function(k, v) W.kvp[k] = deepcopy(v) end
    S.DeleteResourceKvp = function(k) W.kvp[k] = nil end
    S.UpdateResourceKvp = function(k, fn) W.kvp[k] = deepcopy(fn(deepcopy(W.kvp[k]))) return deepcopy(W.kvp[k]) end
    S.GetResourceKvpKeys = function(prefix)
        local t = {}
        for k in pairs(W.kvp) do if k:sub(1, #(prefix or '')) == (prefix or '') then t[#t + 1] = k end end
        return t
    end
    S.GetCurrentResourceName = function() return 'orp-admin' end
    S.GetResourceState = function(res) return W.running[res] and 'started' or 'missing' end
    S.GetPlayers = function() local t = {} for s in pairs(W.players) do t[#t + 1] = s end table.sort(t) return t end
    S.GetPlayer = function(src) local p = W.players[src] return p and deepcopy(p) or nil end
    S.GetPlayerName = function(src) return W.players[src] and W.players[src].name end
    S.GetPlayerSteamId = function(src) return W.players[src] and W.players[src].steamId end
    S.IsPlayerAceAllowed = function(src, ace) return W.aces[src] ~= nil and W.aces[src][ace] == true end
    S.SendChatMessage = function(src, text) W.chat[#W.chat + 1] = { src = src, text = text } end
    S.Notify = function(src, text, o) if #tostring(text) > 200 then error('Notify: text longer than 200 characters') end W.notes[#W.notes + 1] = { src = src, text = text, type = o and o.type } end
    S.TriggerClientEvent = function(name, src, ...) W.sent[#W.sent + 1] = { name = name, src = src, args = deepcopy({ ... }) } end
    S.TriggerEvent = function() end
    S.RegisterNetEvent = function(name, a, b) W.handlers[name] = type(a) == 'function' and a or b end
    S.RegisterCommand = function(name, fn, o) W.cmds[name] = fn; W.cmdAce[name] = type(o) == 'table' and o.ace or nil end
    S.AddEventHandler = function(name, fn) W.events[name] = W.events[name] or {}; table.insert(W.events[name], fn) end
    S.SetTimeout = function(_, fn) W.timers[#W.timers + 1] = fn end
    S.LoadResourceFile = function() return nil end
    S.GiveItem = function(src, item, count, quality)
        if not W.players[src] then return false, 'no such player' end
        if item == 'notAnItem' then return false, "unknown item 'notAnItem'" end
        if count < 1 or count > 10000 then return false, 'count must be 1..10000' end
        W.given[#W.given + 1] = { src = src, item = item, count = count, quality = quality }
        return true
    end
    -- as in Day8: a wrong argument type is a Lua error, a refusal is false plus the reason
    S.SetPlayerPosition = function(src, pos)
        if type(pos) ~= 'table' then error('bad argument #2 to SetPlayerPosition (table expected, got ' .. type(pos) .. ')') end
        if W.tpFails then return false, W.tpFails end
        W.moved[#W.moved + 1] = { src = src, pos = deepcopy(pos) }
        return true
    end
    S.SetPlayerSafe = function(src, on)
        if W.safeFails then return false, W.safeFails end
        W.safe[src] = on or nil
        return true
    end
    S.IsPlayerSafe = function(src) return W.safe[src] == true end
    S.RemovePlayerBuff = function() return true end
    S.RevivePlayer = function() return false, 'not downed' end
    S.DropPlayer = function(src, reason) W.dropped[#W.dropped + 1] = { src = src, reason = reason } return true end
    S.BanPlayer = function(src, reason, duration)
        if not W.players[src] then return false end
        local d = tostring(duration or 'permanent')
        local n = tonumber(d:match('^(%d+)[mhdw]$'))
        if d ~= 'permanent' and (not n or n < 1 or n > 100000000) then
            error('BanPlayer: duration is seconds, or text like 30m, 12h, 7d, 2w or permanent')
        end
        W.bans[#W.bans + 1] = { src = src, reason = reason, duration = d }
        return true
    end
    S.UnbanIdentifier = function() return false end
    S.GetBans = function() return deepcopy(W.banList or {}) end

    -- exports as in Day8: any resource name gives a proxy; calling an export it does not have, or of a resource that
    -- does not run, is a Lua error
    local provided = {
        ['orp-core'] = {
            Notify = function(src, text, kind) S.Notify(src, text, { type = kind }) end,
            GetCharacter = function(src) return W.players[src] and { name = W.players[src].name, accounts = { cash = 0, bank = 0 } } or nil end,
            GetJob = function() return { name = 'unemployed', label = 'Unemployed', grade = 0, gradeLabel = '' } end,
            GetJobs = function() return { unemployed = { label = 'Unemployed', grades = { [0] = { label = 'Citizen' } } } } end,
        },
        ['orp-health'] = {
            GetConditions = function(src) return deepcopy(W.conditions[src]) end,
            CureCondition = function(src, cname)
                if not (W.conditions[src] and W.conditions[src][cname]) then return false end
                W.conditions[src][cname] = nil
                W.cured[#W.cured + 1] = cname
                return true
            end,
        },
        ['d8-weather'] = {
            ApplyPreset = function(biome, preset)
                if not D8_PRESETS[preset] then return false, 'Unknown weather preset: ' .. tostring(preset) end
                W.weather = { biome = biome, preset = preset }
                return true
            end,
            ResetWeather = function(biome) W.weather = { biome = biome, reset = true } return true end,
        },
    }
    S.exports = setmetatable({}, {
        __index = function(_, res)
            local proxy = {}
            return setmetatable(proxy, { __index = function(_, fnName)
                return function(...)
                    local n, args = select('#', ...), { ... }
                    local first = (n > 0 and args[1] == proxy) and 2 or 1
                    if not W.running[res] or not provided[res] then error(("no running resource '%s' (for export %s)"):format(res, fnName)) end
                    local fn = provided[res][fnName]
                    if not fn then error(("resource '%s' has no export '%s'"):format(res, fnName)) end
                    return fn(unpack(args, first, n))
                end
            end })
        end,
        __call = function(_, name, fn) W.exports[name] = fn end,
    })

    W.S = S
    function W.join(src, name, aces, steamId)
        W.players[src] = { source = src, name = name, steamId = steamId or ('Steam_7656119800000000' .. src),
            position = { x = src * 10, y = 40, z = -src } }
        W.aces[src] = {}
        for _, a in ipairs(aces or {}) do W.aces[src][a] = true end
    end
    function W.leave(src)
        local p = W.players[src]
        W.players[src] = nil
        for _, fn in ipairs(W.events.playerDropped or {}) do fn(p) end
    end
    function W.cmd(src, name, ...) W.cmds[name](src, { ... }) end
    function W.net(src, name, ...) S.source = src; W.handlers[name](...) end
    function W.action(src, action, data) W.net(src, 'orp-admin:staffAction', action, data) end
    function W.lastSent(src, name)
        for i = #W.sent, 1, -1 do
            local e = W.sent[i]
            if e.name == name and e.src == src then return e.args[1] end
        end
    end
    function W.result(src) return W.lastSent(src, 'orp-admin:actionResult') or {} end
    function W.noted(src, pat, kind)
        for _, n in ipairs(W.notes) do
            if n.src == src and n.text:find(pat, 1, true) and (kind == nil or n.type == kind) then return true end
        end
        return false
    end
    function W.chatted(src, pat)
        for _, c in ipairs(W.chat) do if c.src == src and c.text:find(pat, 1, true) then return true end end
        return false
    end
    function W.runTimers() local list = W.timers W.timers = {} for _, fn in ipairs(list) do fn() end end

    S.Config = loadConfig(opts.config)
    for _, file in ipairs({ 'server/fallback.lua', 'server/give.lua', 'server/main.lua' }) do
        local f = assert(loadfile(dir .. '/' .. file))
        setfenv(f, S); f()
    end
    if opts.before then opts.before(W) end
    for _, fn in ipairs(W.events.onResourceStart or {}) do fn('orp-admin', opts.before ~= nil) end
    return W
end

local function newClient(cfg)
    local C = { nui = {}, server = {}, handlers = {}, nuiCb = {}, cmds = {}, keys = {}, events = {} }
    local S = { pairs = pairs, ipairs = ipairs, next = next, type = type, tostring = tostring, tonumber = tonumber, math = math,
        string = string, table = table, pcall = pcall, rawget = rawget, select = select }
    S._G = S
    S.Config = loadConfig(cfg)
    S.SetNuiFocus = function(f) C.focus = f end
    S.SendNUIMessage = function(m) C.nui[#C.nui + 1] = deepcopy(m) end
    S.TriggerServerEvent = function(name, ...) C.server[#C.server + 1] = { name = name, args = { ... } } end
    S.RegisterNetEvent = function(name, a, b) C.handlers[name] = type(a) == 'function' and a or b end
    S.RegisterNUICallback = function(name, fn) C.nuiCb[name] = fn end
    S.RegisterCommand = function(name, fn) C.cmds[name] = fn end
    S.RegisterKeyMapping = function(cmd, _, _, key) C.keys[cmd] = key end
    S.AddEventHandler = function(name, fn) C.events[name] = fn end
    S.GetCurrentResourceName = function() return 'orp-admin' end
    local f = assert(loadfile(dir .. '/client/main.lua'))
    setfenv(f, S); f()
    function C.fire(name, ...) local h = C.handlers[name] if h then h(...) end end
    function C.lastNui(action) for i = #C.nui, 1, -1 do if C.nui[i].action == action then return C.nui[i] end end end
    return C
end

-- 1. the server checks the aces of every request from a game, not the page
do
    local W = newWorld()
    W.join(1, 'Mod', { 'orp.staff' }); W.join(2, 'Bob')
    W.action(2, 'kick', { target = 1, reason = 'x' })
    check(#W.dropped == 0 and W.result(2).ok == false, 'perms: a player cannot kick')
    W.action(1, 'ban', { target = 2, reason = 'x', duration = '7d' })
    check(#W.bans == 0 and W.result(1).ok == false, 'perms: staff without the admin ace cannot ban')
    W.net(1, 'orp-admin:spawnItem', 1, 'foodCanChili', 1, 0)
    check(W.lastSent(1, 'orp-admin:deliverItem') == nil and W.result(1).ok == false, 'perms: staff without the spawn ace cannot spawn')
    W.net(2, 'orp-admin:requestOpen', 'players')
    check(W.lastSent(2, 'orp-admin:open') == nil and W.noted(2, 'permission', 'error'), 'perms: a player cannot open the panel')
end

-- 2. teleports: the staff member goes to the player, a player is brought; a refused teleport says why
do
    local W = newWorld()
    W.join(1, 'Mod', { 'orp.staff' }); W.join(2, 'Bob')
    W.action(1, 'teleportTo', { target = 2 })
    local m = W.moved[#W.moved]
    check(m ~= nil and m.src == 1 and m.pos.x == 20 and m.pos.z == -2 and W.result(1).ok == true, 'tp to: the staff member stands at the player')
    W.action(1, 'bring', { target = 2 })
    m = W.moved[#W.moved]
    check(m ~= nil and m.src == 2 and m.pos.x == 10 and W.result(1).ok == true and W.noted(2, 'You were teleported by Mod'),
        'bring: the player stands at the staff member and is told')
    W.tpFails = 'player not in the world'
    W.action(1, 'teleportTo', { target = 2 })
    check(W.result(1).ok == false and (W.result(1).message or ''):find('not in the world', 1, true) ~= nil, 'tp: a refused teleport is an error with the reason')
end

-- 3. TP to Reporter only goes to the reporter: once they left, their number can belong to someone else
do
    local W = newWorld()
    W.join(1, 'Mod', { 'orp.staff' }); W.join(3, 'Carl')
    W.cmd(3, 'report', 'stuck', 'in', 'a', 'wall')
    W.action(1, 'tpReport', { reportId = 1 })
    check(#W.moved == 1 and W.moved[1].src == 1 and W.moved[1].pos.x == 30, 'tp to reporter: goes to the reporter')
    W.leave(3); W.join(3, 'Dana', nil, 'Steam_76561198000000999')
    W.action(1, 'tpReport', { reportId = 1 })
    check(#W.moved == 1 and W.result(1).ok == false, 'tp to reporter: not to another player with the same number')
    W.cmd(1, 'reports')
    check(W.chatted(1, '#1 Carl (offline): stuck in a wall'), '/reports: a reporter who left shows as offline')
end

-- 4. heal cures the conditions of orp-health (it lists them by name)
do
    local W = newWorld()
    W.join(1, 'Mod', { 'orp.staff' }); W.join(2, 'Bob')
    W.conditions[2] = { infection = { stage = 1 }, fracture = { stage = 2 } }
    W.action(1, 'heal', { target = 2 })
    check(#W.cured == 2 and next(W.conditions[2]) == nil and W.result(1).ok == true, 'heal: orp-health conditions are cured')
end

-- 5. safe mode: off stays off, on turns on, a refusal is an error
do
    local W = newWorld()
    W.join(1, 'Mod', { 'orp.staff' })
    W.action(1, 'toggleSafe', { on = false })
    check(W.safe[1] == nil, 'safe: switching off while it is off does not switch it on')
    W.action(1, 'toggleSafe', { on = true })
    check(W.safe[1] == true and W.result(1).ok == true, 'safe: switched on')
    W.safeFails = 'not now'
    W.action(1, 'toggleSafe', { on = false })
    check(W.result(1).ok == false and W.safe[1] == true, 'safe: a refusal is an error, not a success')
end

-- 6. weather goes through d8-weather's exports; without d8-weather the panel says so
do
    local W = newWorld()
    W.join(1, 'Admin', { 'orp.admin' })
    W.action(1, 'setWeather', { preset = 'rain' })
    check(W.weather.preset == 'rain' and W.weather.biome == 'all' and W.result(1).ok == true, 'weather: a preset is applied everywhere')
    W.action(1, 'setWeather', { preset = 'auto' })
    check(W.weather.reset == true and W.result(1).ok == true, 'weather: back to automatic')
    W.action(1, 'setWeather', { preset = 'bloodmoon' })
    check(W.result(1).ok == false and (W.result(1).message or ''):find('Unknown weather preset', 1, true) ~= nil, 'weather: an unknown preset says so')
    W.net(1, 'orp-admin:requestRefresh')
    local st = W.lastSent(1, 'orp-admin:state')
    local known = st ~= nil and #st.weather.presets > 0
    for _, p in ipairs(st and st.weather.presets or {}) do known = known and D8_PRESETS[p] == true end
    check(st ~= nil and st.weather.available == true and known, 'weather: the panel offers presets d8-weather has')
    W.running['d8-weather'] = nil
    W.net(1, 'orp-admin:requestRefresh')
    st = W.lastSent(1, 'orp-admin:state')
    check(st ~= nil and st.weather.available == false, 'weather: the panel knows when d8-weather does not run')
end

-- 6b. a config.lua with the old preset list (cloudy and bloodmoon, which d8-weather does not have) gets the current
--     one, with one line in the log; a list of the owner's own stays
do
    local W = newWorld({ config = { WeatherPresets = { 'clear', 'cloudy', 'rain', 'storm', 'fog', 'snow', 'bloodmoon' } } })
    W.join(1, 'Admin', { 'orp.admin' })
    W.net(1, 'orp-admin:requestRefresh')
    local st = W.lastSent(1, 'orp-admin:state')
    local known = st ~= nil and #st.weather.presets > 0
    for _, p in ipairs(st and st.weather.presets or {}) do known = known and D8_PRESETS[p] == true end
    check(known, 'old presets: the panel offers only presets d8-weather has')
    local told = 0
    for _, line in ipairs(W.printed) do if line:find('WeatherPresets', 1, true) then told = told + 1 end end
    check(told == 1, 'old presets: the server log says so once')
    local W2 = newWorld({ config = { WeatherPresets = { 'clear', 'rain' } } })
    W2.join(1, 'Admin', { 'orp.admin' })
    W2.net(1, 'orp-admin:requestRefresh')
    st = W2.lastSent(1, 'orp-admin:state')
    local logged = false
    for _, line in ipairs(W2.printed) do if line:find('WeatherPresets', 1, true) then logged = true end end
    check(st ~= nil and #st.weather.presets == 2 and st.weather.presets[2] == 'rain' and not logged, 'old presets: a list of the owner\'s own stays')
end

-- 7. reports reach the panels of the staff online at once; the reporter is told by notification
do
    local W = newWorld()
    W.join(1, 'Mod', { 'orp.staff' }); W.join(2, 'Bob')
    W.cmd(2, 'report', 'help')
    local list = W.lastSent(1, 'orp-admin:reports')
    check(list ~= nil and #list == 1 and list[1].text == 'help', 'reports: a new report reaches the staff panel')
    W.action(1, 'claimReport', { reportId = 1 })
    list = W.lastSent(1, 'orp-admin:reports')
    check(list ~= nil and list[1] ~= nil and list[1].claimedName == 'Mod', 'reports: a claim reaches the staff panels')
    W.action(1, 'resolveReport', { reportId = 1, note = 'fixed' })
    list = W.lastSent(1, 'orp-admin:reports')
    check(list ~= nil and #list == 0, 'reports: closing the last report leaves an empty list')
    check(W.noted(2, 'Your report #1 was handled by Mod. fixed', 'success'), 'reports: the reporter is told by notification')
    W.exports.AddReport(2, 'from a resource')
    check(W.chatted(1, 'from a resource') and #(W.lastSent(1, 'orp-admin:reports') or {}) == 1, 'reports: a report from another resource reaches the staff too')
end

-- 7b. a long closing note still reaches the reporter (Day8's Notify refuses over 200 characters): shortened to fit
do
    local W = newWorld()
    W.join(1, 'Mod', { 'orp.staff' }); W.join(2, 'Bob')
    W.cmd(2, 'report', 'help')
    W.action(1, 'resolveReport', { reportId = 1, note = string.rep('done and dusted ', 15) })
    local got
    for _, n in ipairs(W.notes) do if n.src == 2 and n.text:find('Your report #1 was handled by Mod.', 1, true) then got = n.text end end
    check(got ~= nil and #got <= 200 and got:sub(-3) == '...', 'reports: a long closing note reaches the reporter, shortened to fit')
end

-- 7c. staff hear the open reports once per join, not after every teleport; again when there are more, or after a rejoin
do
    local W = newWorld()
    W.join(1, 'Mod', { 'orp.staff' }); W.join(2, 'Bob'); W.join(3, 'Ann')
    W.cmd(2, 'report', 'help')
    local function spawn(src) for _, fn in ipairs(W.events.playerSpawned or {}) do fn(W.players[src]) end end
    local function told(src)
        local n = 0
        for _, c in ipairs(W.chat) do if c.src == src and c.text:find('open report(s)', 1, true) then n = n + 1 end end
        return n
    end
    spawn(1)
    check(told(1) == 1 and W.chatted(1, '1 open report(s)'), 'reports at spawn: told at the first spawn after a join')
    spawn(1); spawn(1)
    check(told(1) == 1, 'reports at spawn: not again after a teleport')
    W.cmd(3, 'report', 'stuck')
    spawn(1)
    check(told(1) == 2 and W.chatted(1, '2 open report(s)'), 'reports at spawn: again when there are more')
    W.action(1, 'resolveReport', { reportId = 2, note = 'done' })
    spawn(1)
    check(told(1) == 2, 'reports at spawn: not when there are fewer')
    W.leave(1); W.join(1, 'Mod', { 'orp.staff' })
    spawn(1)
    check(told(1) == 3, 'reports at spawn: told again after a rejoin')
    spawn(2)
    check(told(2) == 0, 'reports at spawn: never to a player who is not staff')
end

-- 8. the report cooldown is per Steam account: leaving and joining again does not reset it
do
    local W = newWorld()
    W.join(2, 'Bob', nil, 'Steam_76561198000000002')
    W.cmd(2, 'report', 'one')
    W.leave(2); W.join(5, 'Bob', nil, 'Steam_76561198000000002')
    W.cmd(5, 'report', 'two')
    local n = 0
    for _ in pairs(W.kvp.reports and W.kvp.reports.open or {}) do n = n + 1 end
    check(n == 1 and W.chatted(5, 'Wait'), 'report: the cooldown holds after a rejoin')
end

-- 9. an item that cannot be given is told to the staff member; a count that is not a number is refused
do
    local W = newWorld()
    W.join(1, 'Admin', { 'orp.admin' }); W.join(2, 'Bob')
    W.net(1, 'orp-admin:spawnItem', 2, 'notAnItem', 1, 0)
    W.net(2, 'orp-admin:deliverAck', W.lastSent(2, 'orp-admin:deliverItem'), false)
    check(W.noted(1, "unknown item 'notAnItem'", 'error'), 'spawn: a refused delivery is told to the staff member')
    W.notes = {}
    W.net(1, 'orp-admin:spawnItem', 2, 'notAnItem', 2, 0)
    W.runTimers()
    check(W.noted(1, "unknown item 'notAnItem'", 'error'), 'spawn: no answer from the game and a refused fallback is told too')
    W.net(1, 'orp-admin:spawnItem', 2, 'foodCanChili', 3, 0)
    W.net(2, 'orp-admin:deliverAck', W.lastSent(2, 'orp-admin:deliverItem'), true)
    W.runTimers()
    check(#W.given == 0, 'spawn: delivered by the game, not given a second time')
    local before = #W.sent
    local fine, ok = pcall(W.exports.SpawnItemForPlayer, 1, 2, 'foodCanChili', 0 / 0, 0)
    check(fine and ok == false and #W.sent == before, 'spawn: a count that is not a number is refused')
end

-- 10. a ban the server refuses (a duration of 0) is told, not a silent script error
do
    local W = newWorld()
    W.join(1, 'Admin', { 'orp.admin' }); W.join(2, 'Bob')
    local fine = pcall(W.cmd, 1, 'ban', '2', '0m', 'cheating')
    check(fine and #W.bans == 0 and W.chatted(1, 'duration'), '/ban: a refused duration is told to the admin')
    fine = pcall(W.action, 1, 'ban', { target = 2, duration = '0d', reason = 'cheating' })
    check(fine and #W.bans == 0 and W.result(1).ok == false, 'ban (panel): a refused duration is an error')
    W.cmd(1, 'ban', '2', '7d', 'cheating')
    check(#W.bans == 1 and W.bans[1].duration == '7d' and W.chatted(1, 'Bob banned (7d)'), '/ban: banned for the duration')
end

-- 11. /bans shows when a ban ends as a date
do
    local W = newWorld()
    W.join(1, 'Admin', { 'orp.admin' })
    W.banList = { { name = 'Bob', steamId = '76561198000000002', reason = 'cheating', permanent = false, expires = 1893456000 } }
    W.cmd(1, 'bans')
    check(W.chatted(1, os.date('%Y-%m-%d', 1893456000)) and not W.chatted(1, '1893456000'), '/bans: the end of a ban as a date')
end

-- 12. the commands ask the aces of the settings
do
    local W = newWorld({ config = { StaffAce = 'city.mod', AdminAce = 'city.admin' } })
    check(W.cmdAce.kick == 'city.mod' and W.cmdAce.reports == 'city.mod' and W.cmdAce.closereport == 'city.mod' and W.cmdAce.announce == 'city.mod',
        'aces: the staff commands ask StaffAce')
    check(W.cmdAce.ban == 'city.admin' and W.cmdAce.unban == 'city.admin' and W.cmdAce.bans == 'city.admin', 'aces: the admin commands ask AdminAce')
end

-- 13. an ensure keeps the open reports and the staff member's safe mode
do
    local W = newWorld()
    W.join(1, 'Mod', { 'orp.staff' }); W.join(2, 'Bob')
    W.cmd(2, 'report', 'help')
    W.action(1, 'toggleSafe', { on = true })
    local W2 = newWorld({ kvp = W.kvp, before = function(X) X.join(1, 'Mod', { 'orp.staff' }); X.join(2, 'Bob') end })
    check(W2.safe[1] == true, 'ensure: safe mode is put back')
    W2.cmd(1, 'reports')
    check(W2.chatted(1, '#1 Bob (id 2): help'), 'ensure: the open reports are kept')
end

-- 14. the fallback item list has the game's wood frame block
do
    local W = newWorld()
    local names = {}
    for _, it in ipairs(W.S.AdminFallback.getCatalog()) do names[it.name] = true end
    check(names['frameShapes:VariantHelper'] == true and names.woodFrameBlockVariantHelper == nil, 'fallback: the wood frame is frameShapes:VariantHelper')
end

-- 15. client: the page learns the keys that open it (while it has the keyboard the game does not see them);
-- report changes reach an open panel only
do
    local C = newClient({ CreativeKey = 'U', StaffKey = 'F10' })
    C.fire('orp-admin:open', { tab = 'players', perms = { staff = true }, players = {}, reports = {} })
    local m = C.lastNui('open')
    local keys = {}
    for _, k in ipairs(m and m.keys or {}) do keys[k] = true end
    check(keys.U == true and keys.F10 == true, 'client: the page closes on the keys that open it')
    C.fire('orp-admin:reports', { { id = 1, name = 'Bob', text = 'help' } })
    local r = C.lastNui('reports')
    check(r ~= nil and #r.reports == 1, 'client: a report change reaches the open panel')
    C.nuiCb.close({}, function() end)
    local before = #C.nui
    C.fire('orp-admin:reports', {})
    check(C.handlers['orp-admin:reports'] ~= nil and #C.nui == before and C.focus == false, 'client: a closed panel gets no report updates')
end

print(('%d passed, %d failed'):format(passes, failures))
os.exit(failures == 0 and 0 or 1)
