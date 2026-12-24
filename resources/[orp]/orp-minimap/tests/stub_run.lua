-- Runs orp-minimap's server and client scripts against stub natives: showing after an ensure, the waypoint, icons.
-- usage: luajit tests/stub_run.lua <path to resources/[orp]/orp-minimap>   (LuaJIT or Lua 5.1: uses setfenv)
local dir = assert(arg[1], 'usage: luajit tests/stub_run.lua <orp-minimap folder>')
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

local function base()
    local S = { pairs = pairs, ipairs = ipairs, next = next, type = type, tostring = tostring, tonumber = tonumber, math = math, string = string,
        table = table, os = os, pcall = pcall, error = error, print = function() end, select = select, rawget = rawget }
    S._G = S
    local cfgEnv = {}
    local cf = assert(loadfile(dir .. '/config.default.lua'))
    setfenv(cf, cfgEnv); cf()
    S.Config = cfgEnv.Config
    return S
end

-- server: who already plays a character, also over an ensure
local function newServer(store, players)
    local W = { kvp = store or {}, players = players or {}, sent = {}, handlers = {}, events = {} }
    local S = base()
    S.GetResourceKvp = function(k) return deepcopy(W.kvp[k]) end
    S.SetResourceKvp = function(k, v) W.kvp[k] = deepcopy(v) end
    S.DeleteResourceKvp = function(k) W.kvp[k] = nil end
    S.GetResourceKvpKeys = function(prefix) local t = {} for k in pairs(W.kvp) do if k:sub(1, #prefix) == prefix then t[#t + 1] = k end end return t end
    S.GetPlayers = function() local t = {} for s in pairs(W.players) do t[#t + 1] = s end return t end
    S.GetPlayerSteamId = function(src) return W.players[src] and ('Steam_' .. W.players[src]) or nil end
    S.GetPlayerName = function(src) return 'P' .. src end
    S.TriggerClientEvent = function(name, src) W.sent[#W.sent + 1] = { name = name, src = src } end
    S.RegisterNetEvent = function(name, fn) W.handlers[name] = fn end
    S.AddEventHandler = function(name, fn) W.events[name] = W.events[name] or {}; table.insert(W.events[name], fn) end
    S.exports = setmetatable({}, { __index = function(_, res) error('no running resource ' .. tostring(res)) end })
    local f = assert(loadfile(dir .. '/server/main.lua'))
    setfenv(f, S); f()
    function W.net(src, name, ...) S.source = src; W.handlers[name](...) end
    function W.fire(name, ...) for _, fn in ipairs(W.events[name] or {}) do fn(...) end end
    return W
end

-- client: what the page and the server hear
local function newClient()
    local C = { nui = {}, server = {}, events = {}, net = {}, keys = {} }
    local S = base()
    S.SendNUIMessage = function(m) C.nui[#C.nui + 1] = deepcopy(m) end
    S.TriggerServerEvent = function(name, ...) C.server[#C.server + 1] = name end
    S.AddEventHandler = function(name, fn) C.events[name] = C.events[name] or {}; table.insert(C.events[name], fn) end
    S.RegisterNetEvent = function(name, fn) C.net[name] = fn end
    S.RegisterCommand = function() end
    S.RegisterKeyMapping = function(cmd, _, _, key) C.keys[cmd] = key end
    S.RegisterNUICallback = function() end
    S.CreateThread = function() end
    S.IsNuiFocused = function() return false end
    S.GetCurrentResourceName = function() return 'orp-minimap' end
    S.exports = setmetatable({}, { __call = function() end })
    local f = assert(loadfile(dir .. '/client/main.lua'))
    setfenv(f, S); f()
    function C.fire(name, ...) for _, fn in ipairs(C.events[name] or {}) do fn(...) end end
    return C
end

-- 1. an ensure of the minimap: a player who already plays sees it again
do
    local W = newServer(nil, { [1] = '7656001' })
    W.fire('orp:characterChosen', 1)
    local W2 = newServer(W.kvp, { [1] = '7656001' })
    W2.net(1, 'orp-minimap:ready')
    check(W2.sent[1] and W2.sent[1].name == 'orp-minimap:resume', 'ensure: a player who plays gets the minimap back')
    local W3 = newServer(W.kvp, { [1] = '7656999' })
    W3.net(1, 'orp-minimap:ready')
    check(#W3.sent == 0, 'ensure: another player on that source does not')
end

-- 2. the waypoint: set and gone reach the page; after an ensure the minimap asks orp-map for it
do
    local C = newClient()
    C.net['orp-map:waypoint']({ x = 10, y = 60, z = 20 })
    check(C.nui[#C.nui].action == 'waypoint' and C.nui[#C.nui].waypoint.x == 10, 'waypoint: set')
    C.net['orp-map:waypoint'](false)
    check(C.nui[#C.nui].action == 'waypoint' and C.nui[#C.nui].waypoint == false, 'waypoint: gone')
    C.fire('onClientResourceStart', 'orp-minimap', true)
    check(C.server[#C.server] == 'orp-map:resync', 'ensure: asks orp-map for the waypoint')
end

-- 3. the page asks for icons in parts through orp-icons.js
do
    local fh = assert(io.open(dir .. '/html/app.js', 'r'))
    local page = fh:read('*a')
    fh:close()
    local ih = assert(io.open(dir .. '/html/index.html', 'r'))
    local index = ih:read('*a')
    ih:close()
    check(page:find('ORPIcons.request', 1, true) ~= nil and page:find('__day8_icons', 1, true) == nil
        and index:find('orp-icons.js', 1, true) ~= nil, 'icons: in parts through orp-icons.js')
end

-- 4. the minimap sits above every line orp-hud shows (its game buffs too), not only above orp-health's list
do
    local C = newClient()
    local function count()
        for i = #C.nui, 1, -1 do if C.nui[i].action == 'conditions' then return C.nui[i].count end end
    end
    C.fire('orp-hud:conditions', { { name = 'bleeding' } })
    check(count() == 1, 'conditions: an older orp-hud, the list it is sent is counted')
    C.fire('orp-hud:conditionsShown', 3)
    check(count() == 3, 'conditions: orp-hud says how many lines it shows (game buffs included)')
    C.fire('orp-hud:conditions', { { name = 'bleeding' } })
    check(count() == 3, 'conditions: after that, only orp-hud\'s count counts')
end

-- 5. the page gets a tick only when the map changes: standing still costs no redraws (the page redraws everything for
--    each tick), walking, turning, a door in the terrain and another player nearby still reach it
do
    local C = { nui = {}, events = {}, nuiCb = {} }
    local S = base()
    local co
    S.SendNUIMessage = function(m) C.nui[#C.nui + 1] = deepcopy(m) end
    S.TriggerServerEvent = function() end
    S.AddEventHandler = function(name, fn) C.events[name] = C.events[name] or {}; table.insert(C.events[name], fn) end
    S.RegisterNetEvent = function() end
    S.RegisterCommand = function() end
    S.RegisterKeyMapping = function() end
    S.RegisterNUICallback = function(name, fn) C.nuiCb[name] = fn end
    S.IsNuiFocused = function() return false end
    S.GetCurrentResourceName = function() return 'orp-minimap' end
    S.exports = setmetatable({}, { __call = function() end })
    S.CreateThread = function(fn) co = coroutine.create(fn) end
    S.Wait = function(ms) coroutine.yield(ms) end
    local pos, heading = { x = 10.2, y = 50, z = 20.7 }, 90
    local scanNow = { cx = 10, cy = 50, cz = 20, radius = 1, size = 3, levels = { { 1, 0, 1, 0, 1, 0, 1, 1, 1 } }, entities = {} }
    S.PlayerPedId = function() return 7 end
    S.GetEntityCoords = function() return { x = pos.x, y = pos.y, z = pos.z } end
    S.GetEntityHeading = function() return heading end
    -- each cell counts the times it is compared: a slice in the game is some 3,000 cells, too many to go through on
    -- every scan
    local compares = 0
    local cell = { __eq = function(a, b) compares = compares + 1 return a.v == b.v end }
    S.GetRadarVoxels = function()
        local s = deepcopy(scanNow)
        for i, v in ipairs(s.levels[1]) do s.levels[1][i] = setmetatable({ v = v }, cell) end
        return s
    end
    local clock = 0
    S.GetGameTimer = function() return clock end
    local f = assert(loadfile(dir .. '/client/main.lua'))
    setfenv(f, S); f()
    for _, fn in ipairs(C.events['orp:characterReady'] or {}) do fn() end
    coroutine.resume(co)   -- the wait before the first tick
    local function ticks(n, each)
        local before = #C.nui
        for _ = 1, n do
            if each then each() end
            clock = clock + 200
            coroutine.resume(co)
        end
        local sent, withTerrain = 0, 0
        for i = before + 1, #C.nui do
            if C.nui[i].action == 'tick' then sent = sent + 1 if C.nui[i].voxels then withTerrain = withTerrain + 1 end end
        end
        return sent, withTerrain
    end
    local sent, terrain = ticks(25)
    check(sent == 1 and terrain == 1, 'minimap: standing still for five seconds, one tick with the terrain, then nothing (' .. sent .. ')')
    check(compares <= 5 * 9, 'minimap: standing still, the terrain is gone through at most once a second (' .. compares / 9 .. ' times in 5 s)')
    compares = 0
    sent = ticks(10, function() pos.x = pos.x + 0.4 end)
    check(sent == 10, 'minimap: walking, every tick reaches the page')
    check(compares <= 2 * 9, 'minimap: walking in the same block, the terrain is gone through at most once a second (' .. compares / 9 .. ' times in 2 s)')
    local _, walkTerrain = ticks(4, function() pos.x = pos.x + 0.3 scanNow.cx = math.floor(pos.x) end)
    check(walkTerrain == 2, 'minimap: walking into the next blocks, their terrain reaches the page')
    sent = ticks(5, function() heading = heading + 3 end)
    check(sent == 5, 'minimap: turning on the spot, every tick reaches the page')
    sent = ticks(5)
    check(sent == 0, 'minimap: still again, nothing')
    scanNow.levels[1][2] = 2
    sent, terrain = ticks(5)
    check(sent == 1 and terrain == 1, 'minimap: a door closes in the terrain, it reaches the page within a second')
    scanNow.levels[1][3] = 2
    sent, terrain = ticks(5, function() heading = heading + 10 end)
    check(terrain == 1, 'minimap: turning on the spot while a door closes, it reaches the page within a second')
    scanNow.entities = { { x = 12, z = 22, isPlayer = true } }
    sent, terrain = ticks(2)
    check(sent == 1 and terrain == 1, 'minimap: another player walks up, the dot reaches the page')
    C.nuiCb.ready({}, function() end)
    sent, terrain = ticks(2)
    check(sent >= 1 and terrain == 1, 'minimap: the page loaded again, it gets everything again (' .. sent .. ' ticks, ' .. terrain .. ' with terrain)')
end

-- 6. with GetRadarChanges (Day8Core 0.7.232) the page gets everything once and then only what changed
for _, day8 in ipairs({ 'with SetNuiPlace', 'older Day8' }) do
    local check = function(ok, what) check(ok, what .. ' (' .. day8 .. ')') end
    local nui, nuiCb, events, co, given = {}, {}, {}, nil, nil
    local S = base()
    local nothing = function() end
    S.SendNUIMessage = function(m) nui[#nui + 1] = m end
    S.TriggerServerEvent, S.RegisterNetEvent, S.RegisterCommand, S.RegisterKeyMapping = nothing, nothing, nothing, nothing
    S.AddEventHandler = function(name, fn) events[name] = fn end
    S.RegisterNUICallback = function(name, fn) nuiCb[name] = fn end
    S.IsNuiFocused = function() return false end
    S.GetCurrentResourceName = function() return 'orp-minimap' end
    S.exports = setmetatable({}, { __call = function() end })
    S.CreateThread = function(fn) co = coroutine.create(fn) end
    S.Wait = function(ms) coroutine.yield(ms) end
    S.GetGameTimer = function() return 0 end
    S.PlayerPedId = function() return 7 end
    local x, door, other, scans = 10.5, false, nil, 0
    S.GetEntityCoords = function() return { x = x, y = 50, z = 20 } end
    S.GetEntityHeading = function() return 0 end
    local fed = nil
    if day8 ~= 'older Day8' then   -- Day8 gives the page the place itself: the script does not ask where the player is
        S.SetNuiPlace = function(on, every) fed = on and every or nil end
        S.GetEntityCoords, S.GetEntityHeading, S.PlayerPedId = nil, nil, nil
    end
    S.GetRadarVoxels = function() scans = scans + 1 end
    S.GetRadarChanges = function(radius, levels, full)
        local cx = math.floor(x)
        full = full or not given
        if not full and given.cx == cx and given.other == other and not door then return false end
        local d = { cx = cx, cy = 50, cz = 20, radius = radius, size = radius * 2 + 1, heightLevels = levels, full = full or nil }
        if full or door or given.cx ~= cx then d.changes = '0:1' end
        if full or given.other ~= other then d.entities = { { x = other or 0, z = 20, isPlayer = other ~= nil, hostile = other == nil } } end
        given, door = { cx = cx, other = other }, false
        return d
    end
    local f = assert(loadfile(dir .. '/client/main.lua'))
    setfenv(f, S); f()
    events['orp:characterReady']()
    coroutine.resume(co)
    local function ticks(n)
        local from, t = #nui, {}
        for _ = 1, n do assert(coroutine.resume(co)) end
        for i = from + 1, #nui do if nui[i].action == 'tick' then t[#t + 1] = nui[i] end end
        return t
    end
    local t = ticks(6)
    check(#t == 1 and t[1].blocks.full and #t[1].blocks.entities == 0, 'changes: everything once, without the zombie, then nothing')
    x = x + 1
    t = ticks(2)
    check(t[#t].number == 2 and not (t[1].blocks or t[2] and t[2].blocks).full, 'changes: a step sends what changed')
    door = true
    t = ticks(2)
    check(#t == 1 and t[1].blocks.changes, 'changes: a door, while standing still, within two ticks')
    other = 12
    t = ticks(2)
    check(#t == 1 and t[1].blocks.entities[1].player, 'changes: another player walks up')
    nuiCb.blocks({}, function() end)
    t = ticks(1)
    check(#t == 1 and t[1].blocks.full, 'changes: the page missed a message, everything with the next tick')
    nuiCb.ready({}, function() end)
    t = ticks(1)
    check(#t == 1 and t[1].blocks.full, 'changes: the page opened again, everything with the next tick')
    check(scans == 0, 'changes: the whole area is never read')
    if day8 ~= 'older Day8' then
        check(fed == 200 and t[1].x == nil, 'the page gets the place from Day8, at the pace of the config')
        events['orp:characterSelecting']() check(fed == nil, 'hidden: no longer')
        t = ticks(4) check(#t == 0, 'hidden: no blocks either')
        events['orp:characterReady']() t = ticks(1)
        check(fed == 200 and #t == 1 and t[1].blocks.full, 'shown again: the place and everything around')
    else
        check(t[1].x == x, 'the place comes along')
    end
end

print(('%d passed, %d failed'):format(passes, failures))
os.exit(failures == 0 and 0 or 1)
