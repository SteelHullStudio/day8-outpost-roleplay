-- Runs orp-target's server script: the look-at menu on a player, with orp-core and orp-police called as Day8 calls
-- exports (a new proxy for every exports['res'], and only that proxy dropped as the first argument).
-- usage: luajit tests/server_test.lua <path to resources/[orp]/orp-target>   (LuaJIT or Lua 5.1: uses setfenv)
local dir = assert(arg[1], 'usage: luajit tests/server_test.lua <orp-target folder>')
local unpack = unpack or table.unpack
local passes, failures = 0, 0
local function check(ok, what)
    if ok then passes = passes + 1; print('PASS ' .. what) else failures = failures + 1; print('FAIL ' .. what) end
end

local function newWorld()
    local W = { players = {}, jobs = {}, duty = {}, downed = {}, cuffed = {}, vehicles = {}, net = {}, sent = {}, others = {}, clock = 0 }
    local S = { pairs = pairs, ipairs = ipairs, next = next, type = type, tostring = tostring, tonumber = tonumber, math = math,
        string = string, table = setmetatable({ unpack = unpack }, { __index = table }), os = os, pcall = pcall, error = error,
        print = function() end, select = select, rawget = rawget, setmetatable = setmetatable }
    S._G = S
    S.GetGameTimer = function() W.clock = W.clock + 1000 return W.clock end
    S.GetPlayer = function(src) local p = W.players[src] return p and { source = src, entityId = p.entityId, position = p.position } or nil end
    S.GetPlayers = function() local t = {} for src in pairs(W.players) do t[#t + 1] = src end table.sort(t) return t end
    S.GetPlayerSteamId = function(src) return 'Steam_7656119800000000' .. src end
    S.GetPlayerName = function(src) return 'P' .. src end
    S.IsPlayerDowned = function(src) return W.downed[src] == true end
    S.GetVehicle = function(eid) return W.vehicles[eid] end
    S.GetResourceKvp = function() return nil end
    S.SetResourceKvp = function() end
    S.DeleteResourceKvp = function() end
    S.GetResourceKvpKeys = function() return {} end
    S.GetCurrentResourceName = function() return 'orp-target' end
    S.AddEventHandler = function() end
    S.RegisterNetEvent = function(name, a, b) W.net[name] = type(a) == 'function' and a or b end
    S.TriggerClientEvent = function(name, src, ...) W.sent[#W.sent + 1] = { name = name, src = src, args = { ... } } end
    -- the other resources as their own scripts define their exports: no self argument
    W.others['orp-core'] = {
        GetJob = function(player) return type(player) == 'number' and { name = W.jobs[player] or 'unemployed' } or { name = 'unemployed' } end,
        IsOnDuty = function(player) return type(player) == 'number' and W.duty[player] == true end,
    }
    W.others['orp-police'] = { IsCuffed = function(player) return type(player) == 'number' and W.cuffed[player] == true end }
    local function day8Proxy(res)
        local proxy = {}
        return setmetatable(proxy, { __index = function(_, fn)
            return function(...)
                local n, args = select('#', ...), { ... }
                local t = W.others[res]
                if not t or not t[fn] then error(("no running resource '%s' (for export %s)"):format(res, fn)) end
                return t[fn](unpack(args, (n > 0 and args[1] == proxy) and 2 or 1, n))
            end
        end })
    end
    S.exports = setmetatable({}, { __index = function(_, res) return day8Proxy(res) end, __call = function() end })
    local cfgEnv = {}
    local cf = assert(loadfile(dir .. '/config.default.lua'))
    setfenv(cf, cfgEnv); cf()
    S.Config = cfgEnv.Config
    local f = assert(loadfile(dir .. '/server/main.lua'))
    setfenv(f, S); f()
    function W.join(src, job, onDuty)
        W.players[src] = { entityId = 100 + src, position = { x = src, y = 60, z = 0 } }
        W.jobs[src], W.duty[src] = job, onDuty == true
    end
    -- src looks at the player target (or a vehicle): the labels of the menu it gets, with their commands
    function W.lookAt(src, target, entityType)
        W.sent = {}
        S.source = src
        W.net['orp-target:entity']({ entityId = entityType == 'vehicle' and target or W.players[target].entityId, entityType = entityType or 'player' })
        local labels = {}
        for _, e in ipairs(W.sent) do
            if e.name == 'orp-target:entityMenu' then for _, it in ipairs(e.args[4] or {}) do labels[it.label] = it.command end end
        end
        return labels
    end
    return W
end

-- 1. a medic on duty looking at a downed player: revive and invoice, as the job and duty allow
do
    local W = newWorld()
    W.join(1, 'trucker')
    W.join(2, 'ambulance', true)
    W.downed[1] = true
    local menu = W.lookAt(2, 1)
    check(menu.Revive == 'revive 1', 'look-at: a medic on duty can revive a downed player')
    check(menu['Send an invoice'] ~= nil, 'look-at: and send an invoice')
    check(menu['Give cash'] ~= nil, 'look-at: and give cash, as everyone')
    W.downed[1] = nil
    check(W.lookAt(2, 1).Revive == nil, 'look-at: no revive for a player who is not down')
    W.duty[2] = false
    W.downed[1] = true
    check(W.lookAt(2, 1).Revive == nil, 'look-at: no revive off duty')
    check(W.lookAt(1, 2).Revive == nil, 'look-at: and none for a trucker')
end

-- 2. police on duty: cuff an uncuffed player, uncuff a cuffed one
do
    local W = newWorld()
    W.join(1, 'unemployed')
    W.join(2, 'police', true)
    local menu = W.lookAt(2, 1)
    check(menu.Cuff == 'cuff 1' and menu.Uncuff == nil, 'look-at: an officer on duty can cuff')
    W.cuffed[1] = true
    menu = W.lookAt(2, 1)
    check(menu.Uncuff == 'uncuff 1' and menu.Cuff == nil, 'look-at: and uncuff a cuffed player')
    check(W.lookAt(1, 2).Cuff == nil, 'look-at: a civilian cannot cuff')
end

-- 3. a vehicle: the police on duty can impound it, everyone can lock it
do
    local W = newWorld()
    W.join(1, 'unemployed')
    W.join(2, 'police', true)
    W.vehicles[500] = { entityId = 500, position = { x = 1, y = 60, z = 1 }, plate = 'ORP 123', fuel = 30, maxFuel = 60, locked = false }
    check(W.lookAt(2, 500, 'vehicle').Impound == 'impound', 'look-at: an officer on duty can impound a vehicle')
    check(W.lookAt(1, 500, 'vehicle').Impound == nil, 'look-at: a civilian cannot')
    check(W.lookAt(1, 500, 'vehicle')['Lock / unlock'] == 'lock', 'look-at: everyone can lock or unlock it')
end

print(('%d passed, %d failed'):format(passes, failures))
os.exit(failures == 0 and 0 or 1)
