-- Runs orp-map's server script against stub natives (waypoints), and checks the page closes on the configured key.
-- usage: luajit tests/stub_run.lua <path to resources/[orp]/orp-map>   (LuaJIT or Lua 5.1: uses setfenv)
local dir = assert(arg[1], 'usage: luajit tests/stub_run.lua <orp-map folder>')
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
    local W = { kvp = store or {}, players = {}, sent = {}, handlers = {}, events = {}, blips = {} }
    local S = { pairs = pairs, ipairs = ipairs, next = next, type = type, tostring = tostring, tonumber = tonumber, math = math, string = string,
        table = table, os = os, pcall = pcall, error = error, print = function() end, select = select, rawget = rawget }
    S._G = S
    S.GetResourceKvp = function(k) return deepcopy(W.kvp[k]) end
    S.SetResourceKvp = function(k, v) W.kvp[k] = deepcopy(v) end
    S.DeleteResourceKvp = function(k) W.kvp[k] = nil end
    S.GetResourceKvpKeys = function(prefix) local t = {} for k in pairs(W.kvp) do if k:sub(1, #prefix) == prefix then t[#t + 1] = k end end return t end
    S.GetPlayers = function() local t = {} for s in pairs(W.players) do t[#t + 1] = s end return t end
    S.GetPlayerSteamId = function(src) return W.players[src] and ('Steam_' .. W.players[src]) or nil end
    S.GetPlayerName = function(src) return 'P' .. src end
    S.GetMapInfo = function() return { minX = -3000, maxX = 3000, minZ = -3000, maxZ = 3000 } end
    S.GetTerrainHeight = function() return 61 end
    S.AddBlip = function(id, o) W.blips[id] = deepcopy(o) end
    S.RemoveBlip = function(id) W.blips[id] = nil return true end
    S.TriggerClientEvent = function(name, src, ...) W.sent[#W.sent + 1] = { name = name, src = src, args = { ... } } end
    S.RegisterNetEvent = function(name, fn) W.handlers[name] = fn end
    S.AddEventHandler = function(name, fn) W.events[name] = W.events[name] or {}; table.insert(W.events[name], fn) end
    S.GetCurrentResourceName = function() return 'orp-map' end
    local cfgEnv = {}
    local cf = assert(loadfile(dir .. '/config.default.lua'))
    setfenv(cf, cfgEnv); cf()
    S.Config = cfgEnv.Config
    local f = assert(loadfile(dir .. '/server/main.lua'))
    setfenv(f, S); f()
    function W.net(src, name, ...) S.source = src; W.handlers[name](...) end
    function W.fire(name, ...) for _, fn in ipairs(W.events[name] or {}) do fn(...) end end
    if before then before(W) end
    W.fire('onResourceStart', 'orp-map', store ~= nil)
    return W
end

-- 1. a waypoint: a blip only for that player; values outside the map or not a number are refused
do
    local W = newWorld()
    W.players[1] = '7656001'
    W.net(1, 'orp-map:setWaypoint', 100, 200, 'Home')
    check(W.blips['wp:1'] and W.blips['wp:1'].visibleTo[1] == 1 and W.blips['wp:1'].pos.y == 61, 'waypoint: a blip for that player, on the ground')
    W.net(1, 'orp-map:setWaypoint', 0 / 0, 5, 'x')
    W.net(1, 'orp-map:setWaypoint', 1e9, 5, 'x')
    check(W.blips['wp:1'].pos.x == 100, 'waypoint: not a number or outside the map is refused')
    W.net(1, 'orp-map:clearWaypoint')
    check(W.blips['wp:1'] == nil and W.kvp['wp:1'] == nil, 'waypoint: cleared')
    local last = W.sent[#W.sent]
    check(last and last.name == 'orp-map:waypoint' and last.src == 1 and last.args[1] == false, 'waypoint: the player\'s screens (map, minimap) hear it is gone')
end

-- 2. an ensure keeps the waypoint for the same player, not for someone else on that source
do
    local W = newWorld()
    W.players[1] = '7656001'
    W.net(1, 'orp-map:setWaypoint', 100, 200, 'Home')
    local W2 = newWorld(W.kvp, function(w) w.players[1] = '7656001' end)
    check(W2.blips['wp:1'] and W2.blips['wp:1'].label == 'Home', 'ensure: the waypoint is kept')
    local W3 = newWorld(W.kvp, function(w) w.players[1] = '7656999' end)
    check(W3.blips['wp:1'] == nil, 'ensure: another player on that source does not get it')
end

-- 3. the page closes on the configured key (sent with the open message), not on a fixed M
do
    local fh = assert(io.open(dir .. '/ui/index.html', 'r'))
    local page = fh:read('*a')
    fh:close()
    local cf = assert(io.open(dir .. '/client/main.lua', 'r'))
    local client = cf:read('*a')
    cf:close()
    check(client:find("key = Config.Key", 1, true) ~= nil and page:find('closeKey = keyName(d.key)', 1, true) ~= nil
        and page:find("e.key.toLowerCase() === 'm'", 1, true) == nil, 'page: closes on Config.Key')
end

-- 4. the client script: with a Day8 that gives the page the location, nothing runs while a player walks with the map closed
local function newClient(day8)
    local C = { nui = {}, events = {}, commands = {}, callbacks = {}, server = {}, notes = 0, pos = { x = 10, y = 60, z = 20 } }
    local S = { type = type, tonumber = tonumber, tostring = tostring, pairs = pairs, ipairs = ipairs, math = math, rawget = rawget }
    S._G = S
    S.Config = { Key = 'M', WaypointReachedDistance = 20 }
    S.SendNUIMessage = function(m) C.nui[#C.nui + 1] = m end
    S.SetNuiFocus = function() end
    S.AddEventHandler = function(name, fn) C.events[name] = fn end
    S.RegisterNetEvent = S.AddEventHandler
    S.RegisterCommand = function(name, fn) C.commands[name] = fn end
    S.RegisterKeyMapping = function() end
    S.RegisterNUICallback = function(name, fn) C.callbacks[name] = fn end
    S.TriggerServerEvent = function(name) C.server[#C.server + 1] = name end
    S.GetCurrentResourceName = function() return 'orp-map' end
    S.Notify = function() C.notes = C.notes + 1 end
    S.PlayerPedId = function() return 7 end
    S.GetEntityCoords = function() return C.pos end
    S.GetEntityHeading = function() return 45 end
    S.CreateThread = function(fn) C.threads = (C.threads or 0) + 1; C.thread = coroutine.create(fn); coroutine.resume(C.thread) end
    S.Wait = function() coroutine.yield() end
    if day8 then S.SetNuiLocation = function(on) C.location = on end end
    local f = assert(loadfile(dir .. '/client/main.lua'))
    setfenv(f, S); f()
    function C.last(action) for i = #C.nui, 1, -1 do if C.nui[i].action == action then return C.nui[i] end end end
    return C
end
do
    local C = newClient(true)
    check(C.events.playerLocationChanged == nil and not C.location and C.thread == nil, 'client: map closed, no waypoint: nothing listens and nothing runs')
    C.commands['+orp_map']()
    local open = C.last('open')
    check(C.location == true and open.loc.pos.x == 10 and open.loc.heading == 45, 'client: open: where you are now, and Day8 keeps the page posted')
    C.callbacks.close({}, function() end)
    check(C.location == false and C.last('close') ~= nil, 'client: closed: it stops')
    C.events['orp-map:waypoint']({ x = 300, z = 20 })
    C.events['orp-map:waypoint']({ x = 200, z = 20 })
    check(C.threads == 1 and coroutine.status(C.thread) == 'suspended', 'client: a waypoint: one loop looks, also after another waypoint')
    C.pos = { x = 185, y = 60, z = 20 }
    coroutine.resume(C.thread)
    check(C.server[#C.server] == 'orp-map:clearWaypoint' and C.notes == 1 and C.last('waypoint').waypoint == false, 'client: reached: cleared and told')
    coroutine.resume(C.thread)
    check(coroutine.status(C.thread) == 'dead', 'client: no waypoint any more: the loop ends')
    C.events['orp-map:waypoint']({ x = 900, z = 20 })
    check(C.threads == 2 and coroutine.status(C.thread) == 'suspended', 'client: the next waypoint starts it again')
end
do
    local C = newClient(false)
    C.commands['+orp_map']()
    C.events['orp-map:waypoint']({ x = 12, z = 20 })
    C.events.playerLocationChanged({ pos = { x = 10, y = 60, z = 20 }, heading = 5 })
    check(C.last('pos') ~= nil and C.notes == 1 and C.thread == nil, 'client: an older Day8: the event does it, as it was')
end

print(('%d passed, %d failed'):format(passes, failures))
os.exit(failures == 0 and 0 or 1)
