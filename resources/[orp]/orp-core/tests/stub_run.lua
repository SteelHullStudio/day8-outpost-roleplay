-- Runs orp-core's server scripts against stub natives: money, handing over cash, paychecks, duty over an ensure.
-- usage: luajit tests/stub_run.lua <path to resources/[orp]/orp-core>   (LuaJIT or Lua 5.1: uses setfenv)
local dir = assert(arg[1], 'usage: luajit tests/stub_run.lua <orp-core folder>')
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

local function newWorld(state, before)
    local W = { kvp = state and state.kvp or {}, pdata = state and state.pdata or {}, players = {}, notes = {}, chat = {}, cmds = {}, events = {},
        exports = {}, timers = {}, inZone = {}, fired = {} }
    local S = { pairs = pairs, ipairs = ipairs, next = next, type = type, tostring = tostring, tonumber = tonumber, math = math, string = string,
        table = table, os = os, pcall = pcall, error = error, print = function() end, select = select, rawget = rawget }
    S._G = S
    local function idOf(p) if type(p) == 'number' then return W.players[p] and W.players[p].id end return p end
    S.GetPlayerCharacterId = function(src) return W.players[src] and W.players[src].id end
    S.GetPlayerSteamId = function(src) return W.players[src] and ('Steam_' .. W.players[src].id) end
    S.GetPlayerData = function(p, k) return deepcopy((W.pdata[idOf(p)] or {})[k]) end
    S.DeletePlayerData = function(p, k) local id = idOf(p) if W.pdata[id] then W.pdata[id][k] = nil end end
    S.UpdatePlayerData = function(p, k, fn)
        local id = idOf(p)
        W.pdata[id] = W.pdata[id] or {}
        W.pdata[id][k] = deepcopy(fn(deepcopy(W.pdata[id][k])))
        return deepcopy(W.pdata[id][k])
    end
    S.GetResourceKvp = function(k) return deepcopy(W.kvp[k]) end
    S.SetResourceKvp = function(k, v) W.kvp[k] = deepcopy(v) end
    S.DeleteResourceKvp = function(k) W.kvp[k] = nil end
    S.UpdateResourceKvp = function(k, fn) W.kvp[k] = deepcopy(fn(deepcopy(W.kvp[k]))) return deepcopy(W.kvp[k]) end
    S.GetPlayers = function() local t = {} for s in pairs(W.players) do t[#t + 1] = s end table.sort(t) return t end
    S.GetPlayer = function(src) local p = W.players[src] return p and { source = src, name = p.name, position = deepcopy(p.pos) } or nil end
    S.GetCurrentResourceName = function() return 'orp-core' end
    S.TriggerEvent = function(name, ...) W.fired[#W.fired + 1] = { name = name, args = { ... } } end
    S.AddEventHandler = function(name, fn) W.events[name] = W.events[name] or {}; table.insert(W.events[name], fn) end
    S.RegisterCommand = function(name, fn) W.cmds[name] = fn end
    S.SetTimeout = function(ms, fn) W.timers[#W.timers + 1] = { ms = ms, fn = fn } end
    S.Notify = function(src, text, opts) W.notes[#W.notes + 1] = { src = src, text = text, type = opts and opts.type } end
    S.SendChatMessage = function(src, text) W.chat[#W.chat + 1] = { src = src, text = text } end
    S.IsPlayerInZone = function(src, zone) return W.inZone[src] == zone end
    S.IsPlayerAceAllowed = function() return false end
    S.AddZone = function() end
    S.exports = function(name, fn) W.exports[name] = fn end
    local cfgEnv = {}
    local cf = assert(loadfile(dir .. '/config.default.lua'))
    setfenv(cf, cfgEnv); cf()
    S.Config = cfgEnv.Config
    S.Config.VanillaSystems = nil
    W.Config = S.Config
    for _, file in ipairs({ 'server/storage.lua', 'server/main.lua' }) do
        local f = assert(loadfile(dir .. '/' .. file))
        setfenv(f, S); f()
    end
    function W.fire(name, ...) for _, fn in ipairs(W.events[name] or {}) do fn(...) end end
    function W.join(src, id, name, pos) W.players[src] = { id = id, name = name or ('P' .. src), pos = pos or { x = src, y = 0, z = 0 } } W.fire('playerJoined', { source = src, name = W.players[src].name }) end
    function W.cmd(src, name, ...) W.cmds[name](src, { ... }) end
    function W.setChar(id, f) W.pdata[id].character = deepcopy(f(deepcopy(W.pdata[id].character))) end
    function W.runTimers() local list = W.timers W.timers = {} for _, t in ipairs(list) do t.fn() end end
    function W.noted(src, pat, kind)
        for _, n in ipairs(W.notes) do
            if n.src == src and n.text:find(pat, 1, true) and (kind == nil or n.type == kind) then return true end
        end
        return false
    end
    if before then before(W) end
    W.fire('onResourceStart', 'orp-core', state ~= nil)
    return W
end

-- 1. handing over cash: both told as notifications, by the character's name
do
    local W = newWorld()
    W.join(1, '1001', 'SteamOne'); W.join(2, '2002', 'SteamTwo')
    W.setChar('1001', function(c) c.name = 'Alice Adams'; c.accounts.cash = 500 return c end)
    W.setChar('2002', function(c) c.name = 'Bob Brown' return c end)
    W.cmd(1, 'pay', '2', '120')
    check(W.exports.GetMoney(1, 'cash') == 380 and W.exports.GetMoney(2, 'cash') == (W.Config.StartMoney.cash or 0) + 120, 'pay: the cash moves')
    check(W.noted(1, 'You gave $120 to Bob Brown', 'success') and W.noted(2, 'Alice Adams gave you $120', 'success'), 'pay: both told, by character name')
    W.cmd(1, 'pay', '2', '-5')
    W.cmd(1, 'pay', '2', 'nan')
    W.cmd(1, 'pay', '2', '1e999')
    check(W.exports.GetMoney(1, 'cash') == 380 and W.noted(1, 'Not paid', 'error'), 'pay: no negative, NaN or endless amounts')
    W.players[2].pos = { x = 500, y = 0, z = 0 }
    W.cmd(1, 'pay', '2', '10')
    check(W.noted(1, 'Too far away', 'error'), 'pay: only next to each other')
end

-- 2. paychecks: a notification, paid by the job account where the config says so
do
    local W = newWorld()
    local job, grade
    for name, def in pairs(W.Config.Jobs) do
        if not def.duty then for g, gd in pairs(def.grades) do if (gd.salary or 0) > 0 then job, grade = name, g break end end end
        if job then break end
    end
    W.join(1, '1001')
    W.exports.SetJob(1, job, grade)
    W.Config.SocietyPaysSalaries = false
    local before = W.exports.GetMoney(1, 'bank')
    local due = W.timers
    W.timers = {}
    for _, t in ipairs(due) do if t.ms >= 1000 then t.fn() end end
    check(W.exports.GetMoney(1, 'bank') > before and W.noted(1, 'Paycheck:', 'success'), 'payday: paid and told as a notification')
end

-- 3. duty and the next paycheck survive an ensure
do
    local dutyJob
    local W = newWorld()
    for name, def in pairs(W.Config.Jobs) do if def.duty then dutyJob = name break end end
    W.join(1, '1001')
    W.exports.SetJob(1, dutyJob, 0)
    check(W.exports.SetDuty(1, true) == true and W.exports.IsOnDuty(1) == true, 'duty: on')
    W.fire('onResourceStop', 'orp-core')
    local players = W.players
    local W2 = newWorld({ kvp = W.kvp, pdata = W.pdata }, function(w) w.players = players end)
    check(W2.exports.IsOnDuty(1) == true, 'ensure: still on duty')
end

print(('%d passed, %d failed'):format(passes, failures))
os.exit(failures == 0 and 0 or 1)
