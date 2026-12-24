-- Runs orp-spawn's server script against stub natives: the spawn picker, last positions, character switches.
-- usage: luajit tests/stub_run.lua <path to resources/[orp]/orp-spawn>   (LuaJIT or Lua 5.1: uses setfenv)
local dir = assert(arg[1], 'usage: luajit tests/stub_run.lua <orp-spawn folder>')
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

local blobs, nextBlob = {}, 0
local json = {
    encode = function(v) nextBlob = nextBlob + 1; local k = 'json#' .. nextBlob; blobs[k] = deepcopy(v); return k end,
    decode = function(s) if blobs[s] == nil then error('bad json') end return deepcopy(blobs[s]) end,
}

local function newWorld()
    local W = { kvp = {}, players = {}, chars = {}, heldBy = {}, safeOn = {}, sent = {}, handlers = {}, events = {}, exports = {}, timers = {}, moves = {} }
    local S = { pairs = pairs, ipairs = ipairs, next = next, type = type, tostring = tostring, tonumber = tonumber, math = math, string = string,
        table = table, os = os, pcall = pcall, error = error, print = function() end, select = select, rawget = rawget, coroutine = coroutine }
    S._G = S
    S.json = json
    S.GetResourceKvp = function(k) return deepcopy(W.kvp[k]) end
    S.SetResourceKvp = function(k, v) W.kvp[k] = deepcopy(v) end
    S.DeleteResourceKvp = function(k) W.kvp[k] = nil end
    S.GetResourceKvpKeys = function(prefix) local t = {} for k in pairs(W.kvp) do if k:sub(1, #prefix) == prefix then t[#t + 1] = k end end return t end
    S.GetPlayers = function() local t = {} for s in pairs(W.players) do t[#t + 1] = s end table.sort(t) return t end
    S.GetPlayer = function(src) return W.players[src] and deepcopy(W.players[src]) or nil end
    S.GetPlayerSteamId = function(src) return 'Steam_' .. src end
    S.GetPlayerName = function(src) return 'P' .. src end
    S.GetPlayerCharacterId = function(src) return W.chars[src] end
    S.SetPlayerHeld = function(src, on) W.heldBy[src] = on and true or nil end
    S.IsPlayerHeld = function(src) return W.heldBy[src] == true end
    S.SetPlayerSafe = function(src, on) W.safeOn[src] = on and true or nil end
    S.SetPlayerPosition = function(src, pos) W.players[src].position = deepcopy(pos) W.moves[#W.moves + 1] = { src = src, pos = deepcopy(pos) } return true end
    S.GetTerrainHeight = function() return 60 end
    S.TriggerClientEvent = function(name, src, ...) W.sent[#W.sent + 1] = { name = name, src = src, args = { ... } } end
    S.TriggerEvent = function() end
    S.RegisterNetEvent = function(name, fn) W.handlers[name] = fn end
    S.AddEventHandler = function(name, fn) W.events[name] = W.events[name] or {}; table.insert(W.events[name], fn) end
    S.RegisterCommand = function() end
    S.SetTimeout = function(ms, fn) W.timers[#W.timers + 1] = { ms = ms, fn = fn } end
    S.CreateThread = function(fn) W.thread = coroutine.create(fn) coroutine.resume(W.thread) end
    S.Wait = function(ms) coroutine.yield(ms) end
    S.exports = setmetatable({}, {
        __index = function(_, res)
            if res == 'orp-identity' then return { IsRegistered = function() return true end } end
            if res == 'orp-ems' and W.hospital then
                return { NeedsHospital = function() return true end, GetRespawnPoint = function() return { x = 1151, y = 62, z = 590 } end,
                    HospitalRespawn = function(_, src) W.players[src].position = { x = 1151, y = 62, z = 590 } return true, { x = 1151, y = 62, z = 590 } end }
            end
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
    function W.fire(name, ...) for _, fn in ipairs(W.events[name] or {}) do fn(...) end end
    function W.net(src, name, ...) S.source = src; W.handlers[name](...) end
    function W.saveTick() coroutine.resume(W.thread) end
    -- a join: held at the waiting spot until the character is chosen and the spawn picked
    function W.join(src, id, pos)
        W.players[src] = { source = src, name = 'P' .. src, position = pos or { x = 850, y = 250, z = 665 } }
        W.chars[src] = id
        W.heldBy[src] = true
        W.fire('playerSpawned', { source = src }, 'JoinMultiplayer')
    end
    function W.lastOpen(src)
        for i = #W.sent, 1, -1 do if W.sent[i].name == 'orp-spawn:open' and W.sent[i].src == src then return W.sent[i].args[1] end end
    end
    function W.lastPos(id) local raw = W.kvp['lastpos:' .. id] return raw and json.decode(raw) or nil end
    return W
end

-- 1. a join: the picker offers the last location; choosing it moves the player there and lets them go
do
    local W = newWorld()
    W.kvp['lastpos:1001'] = json.encode({ x = 100, y = 70, z = 200 })
    W.join(1, '1001')
    W.fire('orp:characterChosen', 1)
    W.net(1, 'orp-spawn:requestOpen')
    local list = W.lastOpen(1)
    check(list and list[1].id == 'last' and list[1].x == 100, 'join: the picker offers the last location first')
    W.saveTick()
    check(W.lastPos('1001').x == 100, 'join: the waiting spot is never saved as last location')
    W.net(1, 'orp-spawn:choose', 'last')
    check(W.players[1].position.x == 100 and not W.heldBy[1], 'join: moved to the last location and let go')
    W.players[1].position = { x = 300, y = 65, z = 400 }
    W.saveTick()
    check(W.lastPos('1001').x == 300, 'play: the position is saved')
end

-- 2. a character switch: the old character keeps where it stood, the new one is not given that spot
do
    local W = newWorld()
    W.join(1, '1001')
    W.fire('orp:characterChosen', 1)
    W.net(1, 'orp-spawn:requestOpen')
    W.net(1, 'orp-spawn:choose', 'diersville')
    W.players[1].position = { x = 500, y = 64, z = 500 }
    W.saveTick()
    W.players[1].position = { x = 520, y = 64, z = 530 }   -- walked on, no save yet
    -- the character screen opens (orp-identity holds the player) and slot 2 is chosen
    W.chars[1] = '1001#2'
    W.fire('orp:playerUnloaded', 1, '1001')
    check(W.lastPos('1001').x == 520 and W.lastPos('1001').z == 530, 'switch: the old character keeps the exact spot it left')
    W.heldBy[1] = nil   -- a Day8 without IsPlayerHeld, or the hold already gone
    W.saveTick()
    check(W.lastPos('1001#2') == nil, 'switch: nothing is saved for the new character before it spawns')
    W.fire('orp:characterChosen', 1)
    W.net(1, 'orp-spawn:requestOpen')
    local list = W.lastOpen(1)
    check(list[1].id ~= 'last' or list[1].x ~= 520, 'switch: the new character is not offered the old one\'s spot')
    W.net(1, 'orp-spawn:choose', 'perishton')
    W.saveTick()
    check(W.lastPos('1001#2') and W.lastPos('1001#2').x == -1280, 'switch: the new character saves once it spawned')
end

-- 3. a choice the server did not offer falls back, never leaving the player at the waiting spot
do
    local W = newWorld()
    W.kvp['lastpos:1001'] = json.encode({ x = 100, y = 70, z = 200 })
    W.join(1, '1001')
    W.fire('orp:characterChosen', 1)
    W.net(1, 'orp-spawn:requestOpen')
    W.net(1, 'orp-spawn:choose', 'somewhere_else')
    check(W.players[1].position.x == 100 and not W.heldBy[1], 'choose: an unknown choice goes to the last position')
end

-- 4. a player who must go to the hospital is only offered the hospital
do
    local W = newWorld()
    W.hospital = true
    W.join(1, '1001')
    W.fire('orp:characterChosen', 1)
    W.net(1, 'orp-spawn:requestOpen')
    local list = W.lastOpen(1)
    check(#list == 1 and list[1].id == 'ems-hospital', 'hospital: the only choice')
    W.net(1, 'orp-spawn:choose', 'ems-hospital')
    check(W.players[1].position.x == 1151, 'hospital: brought there')
end

print(('%d passed, %d failed'):format(passes, failures))
os.exit(failures == 0 and 0 or 1)
