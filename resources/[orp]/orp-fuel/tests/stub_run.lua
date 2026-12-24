-- Runs orp-fuel's server script against stub natives and a fake orp-core: paying, filling, refunds.
-- usage: luajit tests/stub_run.lua <path to resources/[orp]/orp-fuel>   (LuaJIT or Lua 5.1: uses setfenv)
local dir = assert(arg[1], 'usage: luajit tests/stub_run.lua <orp-fuel folder>')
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
    local W = { players = {}, chars = {}, money = {}, notes = {}, events = {}, cmds = {}, timers = {}, vehicles = {}, seat = {} }
    local S = { pairs = pairs, ipairs = ipairs, next = next, type = type, tostring = tostring, tonumber = tonumber, math = math, string = string,
        table = table, os = os, pcall = pcall, error = error, print = function() end, select = select, rawget = rawget }
    S._G = S
    local function idOf(p) if type(p) == 'number' then return W.chars[p] end return p end
    S.GetPlayer = function(src) return W.players[src] and deepcopy(W.players[src]) or nil end
    S.GetPlayerCharacterId = function(src) return W.chars[src] end
    S.Notify = function(src, text, opts) W.notes[#W.notes + 1] = { src = src, text = text, type = opts and opts.type } end
    S.AddEventHandler = function(name, fn) W.events[name] = W.events[name] or {}; table.insert(W.events[name], fn) end
    S.RegisterCommand = function(name, fn) W.cmds[name] = fn end
    S.GetCurrentResourceName = function() return 'orp-fuel' end
    S.SetTimeout = function(ms, fn) W.timers[#W.timers + 1] = fn end
    S.AddInteraction = function() end
    S.AddBlip = function() end
    S.GetVehicles = function() local t = {} for _, v in pairs(W.vehicles) do t[#t + 1] = deepcopy(v) end return t end
    S.GetPlayerVehicle = function(src) local eid = W.seat[src] return eid and deepcopy(W.vehicles[eid]) or nil end
    S.SetVehicleFuel = function(eid, amount)
        local v = W.vehicles[eid]
        if not v then return false, 'no such vehicle' end
        v.fuel = math.min(v.maxFuel, amount)
        return true
    end
    local core = {
        GetMoney = function(_, p, acc) return (W.money[idOf(p)] or {})[acc] or 0 end,
        RemoveMoney = function(_, p, acc, n)
            local m = W.money[idOf(p)]
            if not m or (m[acc] or 0) < n then return false, 'not enough money' end
            m[acc] = m[acc] - n
            return true
        end,
        AddMoney = function(_, p, acc, n) local m = W.money[idOf(p)] m[acc] = (m[acc] or 0) + n return true end,
    }
    S.exports = setmetatable({}, {
        __index = function(_, res) if res == 'orp-core' then return core end error('no running resource ' .. tostring(res)) end,
    })
    local cfgEnv = {}
    local cf = assert(loadfile(dir .. '/config.default.lua'))
    setfenv(cf, cfgEnv); cf()
    S.Config = cfgEnv.Config
    local f = assert(loadfile(dir .. '/server/main.lua'))
    setfenv(f, S); f()
    for _, fn in ipairs(W.events.onResourceStart or {}) do fn('orp-fuel') end
    local pump = S.Config.Stations[1]
    function W.join(src, id, cash, bank)
        W.players[src] = { source = src, position = { x = pump.pos.x + 1, y = pump.pos.y, z = pump.pos.z } }
        W.chars[src] = id
        W.money[id] = { cash = cash or 0, bank = bank or 0 }
    end
    function W.car(eid, fuel, maxFuel) W.vehicles[eid] = { entityId = eid, fuel = fuel, maxFuel = maxFuel, position = deepcopy(pump.pos) } end
    function W.press(src) for _, fn in ipairs(W.events.interactionPressed or {}) do fn({ source = src }, 'fuel:' .. pump.id) end end
    function W.leave(src) W.players[src] = nil for _, fn in ipairs(W.events.playerDropped or {}) do fn({ source = src }) end end
    function W.runTimers() local list = W.timers W.timers = {} for _, fn in ipairs(list) do fn() end end
    function W.stop() for _, fn in ipairs(W.events.onResourceStop or {}) do fn('orp-fuel') end end
    function W.noted(src, pat, kind)
        for _, n in ipairs(W.notes) do
            if n.src == src and n.text:find(pat, 1, true) and (kind == nil or n.type == kind) then return true end
        end
        return false
    end
    return W
end

-- 1. the price is per percent of the tank, whatever the game measures a tank in
do
    local W = newWorld()
    W.join(1, '1001', 1000)
    W.car(10, 500, 2000)        -- a quarter full
    W.press(1)
    W.runTimers()
    check(W.money['1001'].cash == 1000 - 75 * 2 and W.vehicles[10].fuel == 2000, 'price: 75% of the tank costs 75 units')
    W.press(1)
    check(W.noted(1, 'already full'), 'full: nothing to pay')
end

-- 2. two players at one pump pay for one tank once
do
    local W = newWorld()
    W.join(1, '1001', 1000); W.join(2, '2002', 1000)
    W.car(10, 0, 100)
    W.press(1)
    W.press(2)
    W.runTimers()
    check(W.money['1001'].cash == 800 and W.money['2002'].cash == 1000 and W.noted(2, 'being refuelled already'), 'pump: the second player does not pay for the same tank')
end

-- 3. leaving during the fill: the tank still fills; when it cannot, the money goes back to the character
do
    local W = newWorld()
    W.join(1, '1001', 1000)
    W.car(10, 0, 100)
    W.press(1)
    W.leave(1)
    W.runTimers()
    check(W.vehicles[10].fuel == 100 and W.money['1001'].cash == 800, 'leave: paid and filled')
    W.join(1, '1001', 1000)
    W.car(11, 0, 100)
    W.seat[1] = 11
    W.press(1)
    W.leave(1)
    W.vehicles[11] = nil
    W.runTimers()
    check(W.money['1001'].cash == 1000, 'leave: the vehicle gone, the money back on the character')
end

-- 4. a stop during the fill fills the tank or gives the money back
do
    local W = newWorld()
    W.join(1, '1001', 1000)
    W.car(10, 0, 100)
    W.press(1)
    W.leave(1)
    W.stop()
    check(W.vehicles[10].fuel == 100 and W.money['1001'].cash == 800, 'stop: the paid tank is filled')
end

print(('%d passed, %d failed'):format(passes, failures))
os.exit(failures == 0 and 0 or 1)
