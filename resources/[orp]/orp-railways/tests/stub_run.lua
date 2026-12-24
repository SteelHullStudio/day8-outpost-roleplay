-- Stub test for orp-railways without a game: the panel keys, keys Day8 refuses, GPS through orp-map, the dispatcher
-- check behind the dispatch key and the page closing on its keys.
-- Run: luajit tests/stub_run.lua <resource dir>
local dir = arg[1] or '.'
local passes, failures = 0, 0

local function check(cond, msg)
    if cond then passes = passes + 1 print('PASS ' .. msg) else failures = failures + 1 print('FAIL ' .. msg) end
end

local function test(name, fn)
    local ok, err = pcall(fn)
    if not ok then failures = failures + 1 print('FAIL ' .. name .. ': ' .. tostring(err)) end
end

local function has(list, v)
    for _, x in ipairs(list or {}) do if x == v then return true end end
    return false
end

local function config()
    local env = {}
    local f = assert(loadfile(dir .. '/config.default.lua'))
    setfenv(f, env)
    f()
    return env.Config
end

-- Loads client/main.lua as Day8 would. RegisterKeyMapping throws on the keys Day8 reserves (F1, F8, Escape), or on
-- every key with refuseAll; CreateThread runs at once so the orp-target options are there to look at.
local function loadClient(set, refuseAll)
    local C = { nui = {}, server = {}, net = {}, cmds = {}, keys = {}, events = {}, callbacks = {}, targets = {}, blocks = {}, prints = {} }
    local S = { pairs = pairs, ipairs = ipairs, type = type, tostring = tostring, tonumber = tonumber, string = string,
        table = table, pcall = pcall, error = error, rawget = rawget, math = math, next = next }
    S._G = S
    S.print = function(line) C.prints[#C.prints + 1] = tostring(line) end
    S.Config = config()
    for k, v in pairs(set or {}) do S.Config[k] = v end
    S.SetNuiFocus = function(f) C.focus = f end
    S.SendNUIMessage = function(m) C.nui[#C.nui + 1] = m end
    S.TriggerServerEvent = function(name, ...) C.server[#C.server + 1] = { name = name, args = { ... } } end
    S.RegisterNetEvent = function(name, fn) C.net[name] = fn end
    S.RegisterNUICallback = function(name, fn) C.callbacks[name] = fn end
    S.RegisterCommand = function(name, fn) C.cmds[name] = fn end
    S.RegisterKeyMapping = function(cmd, _, _, key)
        local k = tostring(key):upper()
        if refuseAll or k == 'F1' or k == 'F8' or k == 'ESCAPE' or k == 'ESC' then
            error('RegisterKeyMapping: ' .. tostring(key) .. ' is reserved for Day8')
        end
        C.keys[cmd] = key
    end
    S.AddEventHandler = function(name, fn) C.events[name] = fn end
    S.CreateThread = function(fn) fn() end
    S.Wait = function() end
    S.GetCurrentResourceName = function() return 'orp-railways' end
    S.exports = setmetatable({}, { __index = function(_, name)
        if name == 'orp-target' then
            return { AddBlockTarget = function(_, block, opt) C.targets[#C.targets + 1] = opt.label C.blocks[block] = opt.label end }
        end
        error('no resource ' .. tostring(name))
    end })
    for _, file in ipairs({ '/shared/targets.lua', '/client/main.lua' }) do
        local f = loadfile(dir .. file)
        if f or file ~= '/shared/targets.lua' then
            f = assert(f or loadfile(dir .. file))
            setfenv(f, S)
            C.ok, C.err = pcall(f)
            if not C.ok then break end
        end
    end
    return C
end

-- 1. the keys run client commands that ask the server (a key cannot run a server command)
test('keys', function()
    local C = loadClient()
    check(C.ok, 'keys: the client loads with the default keys')
    check(C.keys['+orp_railpanel'] == 'F6' and C.cmds['+orp_railpanel'] ~= nil, 'keys: F6 is bound to a client command')
    check(C.keys['+orp_raildispatch'] == 'F7' and C.cmds['+orp_raildispatch'] ~= nil, 'keys: F7 is bound to a client command')
    check(C.cmds.railpanel == nil and C.cmds.raildispatch == nil, 'keys: no client command has the name of a server command')
    C.cmds['+orp_railpanel'](0, {})
    local last = C.server[#C.server]
    check(last and last.name == 'orp-railways:openPanel' and last.args[1] == nil, 'keys: F6 asks the server for the panel')
    C.cmds['+orp_raildispatch'](0, {})
    last = C.server[#C.server]
    check(last and last.name == 'orp-railways:openPanel' and last.args[1] == 'dispatch', 'keys: F7 asks the server for the dispatch console')
    C.net['orp-railways:showPanel']({ tab = 'contracts' })
    local shown = C.nui[#C.nui]
    check(C.focus == true and shown and shown.action == 'show', 'keys: the panel opens')
    check(shown and has(shown.keys, 'F6') and has(shown.keys, 'F7'), 'keys: the page gets both keys to close on')
    local n = #C.server
    C.cmds['+orp_railpanel'](0, {})
    check(C.focus == false and C.nui[#C.nui].action == 'close' and #C.server == n + 1
        and C.server[#C.server].name == 'orp-railways:closePanel', 'keys: the key closes an open panel and tells the server')
    check(has(C.targets, 'Rail Freight Board') and has(C.targets, 'Refuel Locomotive'), 'keys: the menu options appear')
    check(#C.prints == 0, 'keys: nothing in the log with the default keys')
end)

-- 2. a key Day8 refuses costs only that key and one log line, never the rest of the file
test('reserved', function()
    local C = loadClient({ PanelKey = 'F8', DispatchKey = ' esc ' })
    check(C.ok, 'reserved: a config.lua with F8 and Esc still loads the whole client')
    check(next(C.keys) == nil, 'reserved: no reserved key is bound')
    check(has(C.targets, 'Rail Freight Board') and has(C.targets, 'Refuel Locomotive'), 'reserved: the menu options still appear')
    check(C.net['orp-railways:waypoint'] ~= nil and C.events['orp-railways:close'] ~= nil and C.callbacks.close ~= nil,
        'reserved: the events after the keys are there')
    check(#C.prints == 2 and C.prints[1]:find('F8', 1, true) ~= nil and C.prints[1]:find('/railpanel', 1, true) ~= nil
        and C.prints[2]:find('/raildispatch', 1, true) ~= nil, 'reserved: one clear log line per key, naming the chat command')
    C.net['orp-railways:showPanel']({ tab = 'contracts' })
    check(type(C.nui[#C.nui].keys) == 'table' and #C.nui[#C.nui].keys == 0, 'reserved: the page gets no close key but Escape')
    local R = loadClient(nil, true)
    check(R.ok and next(R.keys) == nil and has(R.targets, 'Rail Freight Board'), 'reserved: a key Day8 refuses costs only the key')
    check(#R.prints == 2 and R.prints[1]:find('refused', 1, true) ~= nil, 'reserved: a refused key leaves one log line')
    local O = loadClient({ PanelKey = 'F8' })
    check(O.ok and O.keys['+orp_raildispatch'] == 'F7' and O.keys['+orp_railpanel'] == nil, 'reserved: the other key still works')
end)

-- 3. GPS: orp-map keeps the waypoint (Day8 has no SetWaypoint)
test('waypoint', function()
    local C = loadClient()
    C.net['orp-railways:waypoint']({ x = 100.5, y = 40, z = -220 }, 'Junction')
    local last = C.server[#C.server]
    check(last and last.name == 'orp-map:setWaypoint' and last.args[1] == 100.5 and last.args[2] == -220
        and last.args[3] == 'Junction', 'waypoint: GPS through orp-map with x, z and the label')
    local n = #C.server
    C.net['orp-railways:waypoint']('nope')
    C.net['orp-railways:waypoint']({ x = 'a', z = 1 })
    check(#C.server == n, 'waypoint: a bad position sends nothing')
    C.net['orp-railways:waypoint']({ x = 1, y = 2, z = 3 })
    check(C.server[#C.server].args[3] == 'Rail Destination', 'waypoint: a default label')
end)

-- 4. the server: the dispatch console from its key needs a dispatcher, as /raildispatch does
test('server', function()
    local T = { sent = {}, notes = {}, net = {}, cmds = {} }
    local S = { pairs = pairs, ipairs = ipairs, type = type, tostring = tostring, tonumber = tonumber, string = string,
        table = table, pcall = pcall, error = error, math = math, next = next, os = os, print = function() end }
    S._G = S
    S.Config = config()
    S.RegisterNetEvent = function(name, a, b) T.net[name] = b or a end
    S.RegisterCommand = function(name, fn) T.cmds[name] = fn end
    S.AddEventHandler = function() end
    S.CreateThread = function() end
    S.exports = setmetatable({}, { __call = function() end, __index = function() return nil end })
    S.GetPlayer = function(src) return src == 1 or src == 2 end
    S.TriggerClientEvent = function(name, src, payload) T.sent[#T.sent + 1] = { name = name, src = src, payload = payload } end
    S.Railways = {
        panelOpen = {},
        isDispatcher = function(src) return src == 2 end,
        notify = function(src, text) T.notes[#T.notes + 1] = { src = src, text = text } end,
        buildPanelPayload = function(_, tab) return { tab = tab or 'contracts' } end,
    }
    local sf = loadfile(dir .. '/shared/targets.lua')
    if sf then setfenv(sf, S); sf() end
    local f = assert(loadfile(dir .. '/server/main.lua'))
    setfenv(f, S)
    local ok, err = pcall(f)
    check(ok, 'server: main.lua loads (' .. tostring(err) .. ')')
    local open = T.net['orp-railways:openPanel']
    check(type(open) == 'function', 'server: the open event is there')
    if type(open) ~= 'function' then return end
    S.source = 1
    open('dispatch')
    check(#T.sent == 0 and T.notes[1] and T.notes[1].src == 1 and T.notes[1].text:find('Dispatcher', 1, true) ~= nil,
        'server: the dispatch console from the key needs a dispatcher')
    open()
    check(#T.sent == 1 and T.sent[1].name == 'orp-railways:showPanel' and T.sent[1].src == 1, 'server: the panel key opens the panel')
    S.source = 2
    open('dispatch')
    check(#T.sent == 2 and T.sent[2].src == 2 and T.sent[2].payload.tab == 'dispatch', 'server: a dispatcher gets the console')
    S.source = 1
    T.cmds.raildispatch(1, {})
    check(#T.sent == 2, 'server: /raildispatch still checks the dispatcher')
end)

-- 5. the page closes on the panel's keys as well as on Escape (the game does not see keys while the page is open)
test('page', function()
    local fh = assert(io.open(dir .. '/html/app.js', 'r'))
    local page = fh:read('*a')
    fh:close()
    check(page:find('closeKeys', 1, true) ~= nil and page:find('msg.keys', 1, true) ~= nil, 'page: closes on the keys it was sent')
    check(page:find("e.key === 'Escape'", 1, true) ~= nil, 'page: Escape still closes')
end)

-- 6. a config.lua with the old target blocks (names the game does not have) gets the current ones, with one line in the
--    server log; a list of the owner's own stays
test('old target blocks', function()
    local old = { StationBoard = { 'd8railStationPost', 'signShopOpen', 'bulletinBoard' }, FuelPump = { 'cntGasPump', 'cntGasPumpEmpty', 'gasPump' } }
    local C = loadClient({ TargetBlocks = old })
    check(C.ok and C.blocks.signBulletinBoard01 and C.blocks.signBulletinBoard02 and C.blocks.cntGasPumpFull and not C.blocks.bulletinBoard
        and not C.blocks.gasPump, 'old target blocks: Left Alt works on bulletin boards and gas pumps')
    local mine = { StationBoard = { 'signShopOpen' }, FuelPump = { 'cntGasPump', 'cntGasPumpEmpty', 'gasPump' } }
    C = loadClient({ TargetBlocks = mine })
    check(C.ok and C.blocks.signShopOpen and not C.blocks.d8railStationPost and C.blocks.cntGasPumpFull and not C.blocks.gasPump,
        'old target blocks: a list of the owner\'s own stays, an old one next to it is replaced')
    local function serverLog(blocks)
        local printed = {}
        local S = { pairs = pairs, ipairs = ipairs, type = type, tostring = tostring, tonumber = tonumber, string = string,
            table = table, pcall = pcall, error = error, math = math, next = next, os = os }
        S._G = S
        S.print = function(line) printed[#printed + 1] = tostring(line) end
        S.Config = config()
        S.Config.TargetBlocks = blocks
        for _, n in ipairs({ 'RegisterNetEvent', 'RegisterCommand', 'AddEventHandler', 'CreateThread' }) do S[n] = function() end end
        S.exports = setmetatable({}, { __call = function() end, __index = function() return nil end })
        S.Railways = { panelOpen = {} }
        for _, file in ipairs({ '/shared/targets.lua', '/server/main.lua' }) do
            local f = loadfile(dir .. file)
            if f then setfenv(f, S); f() end
        end
        local told = 0
        for _, line in ipairs(printed) do if line:find('TargetBlocks', 1, true) then told = told + 1 end end
        return told
    end
    check(serverLog(old) == 1, 'old target blocks: the server log says so once')
    check(serverLog({ StationBoard = { 'signShopOpen' } }) == 0, 'old target blocks: nothing in the log for a list of the owner\'s own')
end)

print(('%d passed, %d failed'):format(passes, failures))
os.exit(failures == 0 and 0 or 1)
