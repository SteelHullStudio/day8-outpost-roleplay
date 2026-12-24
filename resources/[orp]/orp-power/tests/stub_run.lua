-- Runs orp-power's server script (and its client script) against stub natives, a fake orp-core and a fake orp-housing:
-- panels, circuits, who may change them, meters and bills, an ensure.
-- usage: luajit tests/stub_run.lua <path to resources/[orp]/orp-power>   (LuaJIT or Lua 5.1: uses setfenv)
local dir = assert(arg[1], 'usage: luajit tests/stub_run.lua <orp-power folder>')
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

local function config(overrides)
    local env = {}
    local cf = assert(loadfile(dir .. '/config.default.lua'))
    setfenv(cf, env); cf()
    for k, v in pairs(overrides or {}) do env.Config[k] = v end
    return env.Config
end

local function k3(p) return ('%d_%d_%d'):format(p.x, p.y, p.z) end
local HOUR = 3600

-- store: the resource's KVP of an earlier run (an ensure); before(W) runs before onResourceStart; cfg: config changes
local function newWorld(store, before, cfg)
    local W = { kvp = store or {}, players = {}, chars = {}, staff = {}, bank = {}, society = {}, nodes = {}, circuits = {}, items = {},
        wires = {}, meters = {}, disabled = {}, props = {}, access = {}, residents = {}, notes = {}, sent = {}, cmds = {},
        events = {}, net = {}, exports = {}, timers = {}, now = 1767787200 }
    W.triggered = {}
    local S = { pairs = pairs, ipairs = ipairs, next = next, type = type, tostring = tostring, tonumber = tonumber, string = string,
        table = table, math = math, pcall = pcall, error = error, print = function() end, select = select, rawget = rawget }
    S.os = setmetatable({ time = function() return W.now end }, { __index = os })
    S._G = S
    S.GetResourceKvp = function(k) return deepcopy(W.kvp[k]) end
    S.SetResourceKvp = function(k, v) W.kvp[k] = deepcopy(v) end
    S.DeleteResourceKvp = function(k) W.kvp[k] = nil end
    S.UpdateResourceKvp = function(k, fn) W.kvp[k] = deepcopy(fn(deepcopy(W.kvp[k]))) return deepcopy(W.kvp[k]) end
    S.GetResourceKvpKeys = function(prefix)
        local t = {}
        for k in pairs(W.kvp) do if k:sub(1, #prefix) == prefix then t[#t + 1] = k end end
        return t
    end
    S.GetPlayerCharacterId = function(src) return W.players[src] and W.chars[src] or nil end
    S.GetPlayerSteamId = function(src) return W.players[src] and ('Steam_' .. W.chars[src]) or nil end
    S.GetPlayer = function(src) local p = W.players[src] return p and deepcopy(p) or nil end
    S.IsPlayerAceAllowed = function(src) return W.staff[src] == true end
    S.RegisterCommand = function(name, fn) W.cmds[name] = fn end
    S.RegisterNetEvent = function(name, fn) W.net[name] = fn end
    S.AddEventHandler = function(name, fn) W.events[name] = W.events[name] or {}; table.insert(W.events[name], fn) end
    -- server events other resources hear; cutThen: whether the saved meter said cut at that moment
    S.TriggerEvent = function(name, a1)
        if name == 'orp:log' then return end
        local m = W.kvp['meter:' .. tostring(a1)]
        W.triggered[#W.triggered + 1] = { name = name, arg = a1, cutThen = m and m.cut }
    end
    S.TriggerClientEvent = function(name, src, payload) W.sent[#W.sent + 1] = { name = name, src = src, payload = deepcopy(payload) } end
    S.SetTimeout = function(_, fn) W.timers[#W.timers + 1] = fn return #W.timers end
    S.GetCurrentResourceName = function() return 'orp-power' end
    -- what a player carries (W.items[src][item]), answered at once
    S.GetItemCount = function(src, item, cb) cb((W.items[src] or {})[item] or 0, 'game') end
    -- the power grid: W.nodes by 'x_y_z'
    S.GetBlock = function(x, y, z) local n = W.nodes[k3({ x = x, y = y, z = z })] return n and { x = x, y = y, z = z, name = n.name } or nil end
    S.GetPowerNode = function(p)
        local n = W.nodes[k3(p)]
        if not n then return nil end
        local c = deepcopy(n)
        c.enabled = not W.disabled[k3(p)]
        return c
    end
    S.GetPowerNodesNear = function(p, r)
        local list = {}
        for _, n in pairs(W.nodes) do
            local d = math.sqrt((n.x - p.x) ^ 2 + (n.y - p.y) ^ 2 + (n.z - p.z) ^ 2)
            if d <= r then local c = deepcopy(n) c.distance = d list[#list + 1] = c end
        end
        table.sort(list, function(a, b) return a.distance < b.distance end)
        return list
    end
    S.SetPowerCircuit = function(id, c)
        if not W.nodes[k3(c.feed)] then return false end
        local old = W.circuits[id]
        local on = c.on
        if on == nil then on = old == nil or old.on end
        W.circuits[id] = { feed = deepcopy(c.feed), lamps = deepcopy(c.lamps), switches = deepcopy(c.switches), timer = deepcopy(c.timer), on = on }
        return true
    end
    S.IsPowerCircuitOn = function(id) local c = W.circuits[id] if not c then return nil end return c.on end
    S.SetPowerCircuitOn = function(id, on) local c = W.circuits[id] if not c then return false end c.on = on return true end
    S.RemovePowerCircuit = function(id) local had = W.circuits[id] ~= nil W.circuits[id] = nil return had end
    S.SetPowerWiresVisible = function(p, visible) W.wires[k3(p)] = visible return true end
    S.CreatePowerMeter = function(id) W.meters[id] = W.meters[id] or { kwh = 0 } return true end
    S.GetEnergyUsed = function(id) local m = W.meters[id] return m and m.kwh or nil end
    S.ResetPowerMeter = function(id) if not W.meters[id] then return false end W.meters[id].kwh = 0 return true end
    S.GetMeterWatts = function(id) return W.meters[id] and 0 or nil end
    S.SetConsumerEnabled = function(p, on) W.disabled[k3(p)] = not on or nil return true end
    local core = {
        Notify = function(_, src, text, kind) W.notes[#W.notes + 1] = { src = src, text = text, type = kind } end,
        GetOnlinePlayers = function() local t = {} for src, id in pairs(W.chars) do if W.players[src] then t[#t + 1] = { source = src, id = id } end end return t end,
        RemoveMoney = function(_, id, acc, n)
            if type(n) ~= 'number' or n <= 0 or n ~= math.floor(n) then return false, 'amount must be a whole number above 0' end
            if (W.bank[id] or 0) < n then return false, 'not enough money' end
            W.bank[id] = W.bank[id] - n
            return true
        end,
        AddSocietyMoney = function(_, job, n) W.society[job] = (W.society[job] or 0) + n return true end,
    }
    local housing = {
        GetProperties = function() return deepcopy(W.props) end,
        HasAccess = function(_, id, propId) return (W.access[propId] or {})[id] == true end,
        GetResidents = function(_, propId) local t = {} for _, id in ipairs(W.residents[propId] or {}) do t[#t + 1] = { id = id } end return t end,
    }
    S.exports = setmetatable({}, {
        __index = function(_, res)
            if res == 'orp-core' then return core end
            if res == 'orp-housing' then return housing end
            -- W.cityPower = { [propId] = true }: orp-electrician runs and holds those properties off
            if res == 'orp-electrician' and W.cityPower then
                return { IsPropertyOff = function(_, propId) return W.cityPower[propId] == true end }
            end
            error('no running resource ' .. tostring(res))
        end,
        __call = function(_, name, fn) W.exports[name] = fn end,
    })
    S.Config = config(cfg)
    -- a net event from a player's game: the sender is the global source
    function W.from(src, name, ...)
        if not W.net[name] then return end   -- an event this version does not have
        S.source = src
        W.net[name](...)
        S.source = nil
    end
    local f = assert(loadfile(dir .. '/server/main.lua'))
    setfenv(f, S); f()

    function W.node(p, kind, name) W.nodes[k3(p)] = { x = p.x, y = p.y, z = p.z, kind = kind, name = name, demandWatts = 5, powered = true, live = true, on = true } end
    -- a player joins with a wire tool in the hand (tool = false: without one)
    function W.join(src, id, pos, bank, tool)
        W.players[src] = { source = src, name = 'P' .. src, position = pos or { x = 0, y = 60, z = 0 } }
        W.chars[src] = id
        W.bank[id] = bank or 0
        if tool ~= false then
            W.items[src] = { meleeToolWireTool = 1 }
            W.from(src, 'orp-power:holding', true)
        end
    end
    -- the game's own window of a block; true when orp-power refused it
    function W.use(src, name, p)
        local refused = false
        for _, fn in ipairs(W.events.blockActivated or {}) do
            if fn({ source = src }, { x = p.x, y = p.y, z = p.z, name = name, action = 'use', allowed = true }) == true then refused = true end
        end
        return refused
    end
    function W.sentTo(src, name)
        for i = #W.sent, 1, -1 do if W.sent[i].src == src and W.sent[i].name == name then return W.sent[i].payload end end
    end
    function W.drop(src)
        local p = W.players[src]
        W.players[src] = nil
        for _, fn in ipairs(W.events.playerDropped or {}) do fn(p, 'disconnect') end
    end
    function W.act(src, key, action, data) W.from(src, 'orp-power:action', key, action, data) end
    function W.cmd(src, name, ...) W.cmds[name](src, { ... }) end
    function W.loop() local due = W.timers W.timers = {} for _, fn in ipairs(due) do fn() end end
    function W.shown(src) local n = 0 for _, s in ipairs(W.sent) do if s.src == src and s.name == 'orp-power:show' then n = n + 1 end end return n end
    function W.last(src) for i = #W.sent, 1, -1 do if W.sent[i].src == src then return W.sent[i].payload end end end
    function W.noted(src, pat, kind)
        for _, n in ipairs(W.notes) do
            if n.src == src and n.text:find(pat, 1, true) and (kind == nil or n.type == kind) then return true end
        end
        return false
    end
    function W.has(circuit, p)
        local c = W.circuits[circuit]
        for _, l in ipairs(c and c.lamps or {}) do if k3(l) == k3(p) then return true end end
        for _, l in ipairs(c and c.switches or {}) do if k3(l) == k3(p) then return true end end
        return false
    end
    if before then before(W) end
    for _, fn in ipairs(W.events.onResourceStart or {}) do fn('orp-power', store ~= nil) end
    W.S = S
    return W
end

-- the client script with its page: what it sends the page, whether the page has the cursor
local function newClient(cfg)
    local C = { focus = false, page = {}, toServer = {}, net = {}, nui = {}, events = {} }
    local E = { pairs = pairs, ipairs = ipairs, type = type, tostring = tostring, tonumber = tonumber, pcall = pcall, rawget = rawget,
        string = string, math = math, print = function() end }
    C.targets, C.global = {}, {}
    E.exports = { ['orp-target'] = {
        AddBlockTarget = function(_, block, opt) C.targets[block] = opt return true end,
        AddGlobalBlockOption = function(_, opt) C.global[opt.id] = opt return true end,
    } }
    E._G = E
    E.SetNuiFocus = function(on) C.focus = on end
    E.SendNUIMessage = function(m) C.page[#C.page + 1] = deepcopy(m) end
    E.TriggerServerEvent = function(name, ...) C.toServer[#C.toServer + 1] = { name = name, args = { ... } } end
    E.RegisterNetEvent = function(name, fn) C.net[name] = fn end
    E.RegisterNUICallback = function(name, fn) C.nui[name] = fn end
    E.RegisterCommand = function() end
    E.RegisterKeyMapping = function() end
    E.CreateThread = function() end
    E.AddEventHandler = function(name, fn) C.events[name] = fn end
    E.GetCurrentResourceName = function() return 'orp-power' end
    E.Notify = function() end
    E.Config = config(cfg)
    local f = assert(loadfile(dir .. '/client/main.lua'))
    setfenv(f, E); f()
    function C.callback(name, data) local answer C.nui[name](data, function(r) answer = r end) return answer end
    function C.fire(name, ...) if C.events[name] then C.events[name](...) end end
    function C.receive(name, ...) if C.net[name] then C.net[name](...) end end
    return C
end

local PANEL, LAMP1, LAMP2, SWITCH, GEN = { x = 0, y = 60, z = 0 }, { x = 3, y = 60, z = 0 }, { x = 5, y = 60, z = 0 }, { x = 2, y = 61, z = 0 }, { x = 1, y = 60, z = 2 }

local function room(W)
    W.node(PANEL, 'relay', 'electricwirerelay')
    W.node(LAMP1, 'consumer', 'ceilingLight01_player')
    W.node(LAMP2, 'consumer', 'ceilingLight01_player')
    W.node(SWITCH, 'switch', 'switchLight')
    W.node(GEN, 'source', 'generatorbank')
end

-- 1. a panel: a circuit, lamps and a switch on it; the page gets lists
do
    local W = newWorld(nil, room)
    W.join(1, '111')
    W.from(1, 'orp-power:open', { x = 0, y = 60, z = 0 })
    local p = W.last(1)
    check(p and p.key == '0_60_0' and p.canEdit == true and #p.nearby == 3, 'open: lamps and switches near the panel, not the generator')
    W.act(1, '0_60_0', 'newCircuit', { name = 'Living room' })
    W.act(1, '0_60_0', 'assign', { id = 'c1', node = '3_60_0' })
    W.act(1, '0_60_0', 'assign', { id = 'c1', node = '2_61_0' })
    check(W.has('0_60_0:c1', LAMP1) and W.has('0_60_0:c1', SWITCH) and W.circuits['0_60_0:c1'].on == true, 'circuit: a lamp and a switch on it')
    W.act(1, '0_60_0', 'toggle', { id = 'c1' })
    check(W.circuits['0_60_0:c1'].on == false and W.last(1).circuits[1].on == false, 'circuit: switched off from the panel')
end

-- 2. who may change a panel: the first user; others only look; staff always
do
    local W = newWorld(nil, room)
    W.join(1, '111'); W.join(2, '222'); W.join(3, '333')
    W.staff[3] = true
    W.from(1, 'orp-power:open', { x = 0, y = 60, z = 0 })
    W.act(1, '0_60_0', 'newCircuit', { name = 'Hall' })
    W.from(2, 'orp-power:open', { x = 0, y = 60, z = 0 })
    check(W.last(2).canEdit == false, 'owner: another player sees the panel read-only')
    W.act(2, '0_60_0', 'rename', { name = 'Mine now' })
    check(W.noted(2, 'this panel is not yours', 'error') and W.exports.GetPanel('0_60_0').name == 'Electrical panel', 'owner: another player cannot change it')
    W.from(3, 'orp-power:open', { x = 0, y = 60, z = 0 })
    W.act(3, '0_60_0', 'rename', { name = 'Checked' })
    check(W.exports.GetPanel('0_60_0').name == 'Checked', 'owner: staff can')
    W.act(2, '1_60_0', 'rename', { name = 'x' })
    check(W.exports.GetPanel('1_60_0') == nil, 'owner: an action for a panel the player did not open is ignored')
end

-- 3. a player who left no longer gets the panel when someone else changes it
do
    local W = newWorld(nil, room)
    W.join(1, '111'); W.join(2, '222')
    W.from(1, 'orp-power:open', { x = 0, y = 60, z = 0 })
    W.from(2, 'orp-power:open', { x = 0, y = 60, z = 0 })
    W.act(1, '0_60_0', 'newCircuit', { name = 'Hall' })
    check(W.shown(2) == 2, 'live: a second viewer sees the change')
    W.drop(2)
    W.act(1, '0_60_0', 'rename', { name = 'Bungalow' })
    check(W.shown(2) == 2, 'live: a player who left is no longer sent the panel')
end

-- 4. a node key from the client is read as a position: a lamp on another panel cannot be taken with "03_60_0"
do
    local W = newWorld(nil, function(W)
        room(W)
        W.node({ x = 8, y = 60, z = 0 }, 'relay', 'electricwirerelay')
    end)
    W.join(1, '111'); W.join(2, '222', { x = 8, y = 60, z = 0 })
    W.from(1, 'orp-power:open', { x = 0, y = 60, z = 0 })
    W.act(1, '0_60_0', 'newCircuit', { name = 'Mine' })
    W.act(1, '0_60_0', 'assign', { id = 'c1', node = '3_60_0' })
    W.from(2, 'orp-power:open', { x = 8, y = 60, z = 0 })
    W.act(2, '8_60_0', 'newCircuit', { name = 'Theirs' })
    W.act(2, '8_60_0', 'assign', { id = 'c1', node = '3_60_0' })
    W.act(2, '8_60_0', 'assign', { id = 'c1', node = '03_60_0' })
    W.act(2, '8_60_0', 'assign', { id = 'c1', node = '3_60_00' })
    check(not W.has('8_60_0:c1', LAMP1) and W.has('0_60_0:c1', LAMP1), 'assign: a lamp on another panel stays there, whatever the key looks like')
    check(W.noted(2, 'already on another panel', 'error'), 'assign: told why')
    W.act(1, '0_60_0', 'assign', { id = 'c1', node = '1_60_2' })
    check(not W.has('0_60_0:c1', GEN), 'assign: a generator is no lamp or switch of a circuit')
    W.act(1, '0_60_0', 'unassign', { node = '03_60_0' })
    check(not W.has('0_60_0:c1', LAMP1), 'unassign: the same lamp, whatever the key looks like')
end

-- 5. a panel outside a property cannot take the lamps inside it; the residents can
do
    local W = newWorld(nil, function(W)
        W.props = { { id = 'house', label = 'Bungalow', shape = { min = { x = 20, y = 50, z = 0 }, max = { x = 40, y = 80, z = 20 } } } }
        W.access.house = { ['111'] = true }
        W.residents.house = { '111' }
        W.node({ x = 16, y = 60, z = 5 }, 'relay', 'electricwirerelay')      -- on the pavement, outside the plot
        W.node({ x = 25, y = 60, z = 5 }, 'relay', 'electricwirerelay')      -- in the house
        W.node({ x = 22, y = 60, z = 5 }, 'consumer', 'ceilingLight01_player')
    end)
    W.join(1, '111', { x = 25, y = 60, z = 5 }); W.join(2, '222', { x = 16, y = 60, z = 5 })
    W.from(2, 'orp-power:open', { x = 16, y = 60, z = 5 })
    W.act(2, '16_60_5', 'newCircuit', { name = 'Street' })
    W.act(2, '16_60_5', 'assign', { id = 'c1', node = '22_60_5' })
    check(not W.has('16_60_5:c1', { x = 22, y = 60, z = 5 }) and W.noted(2, 'Bungalow', 'error'), 'property: a stranger cannot put a lamp of the house on a circuit')
    W.from(1, 'orp-power:open', { x = 25, y = 60, z = 5 })
    W.act(1, '25_60_5', 'newCircuit', { name = 'Living room' })
    W.act(1, '25_60_5', 'assign', { id = 'c1', node = '22_60_5' })
    check(W.has('25_60_5:c1', { x = 22, y = 60, z = 5 }), 'property: a resident can')
    W.players[2].position = { x = 24, y = 60, z = 5 }
    W.from(2, 'orp-power:open', { x = 25, y = 60, z = 5 })
    check(W.last(2).key == '25_60_5' and W.last(2).canEdit == false, 'property: a stranger sees the house panel read-only')
end

-- 6. bills: one per period, an ensure does not bill again; unpaid bills cut the power off
do
    local W = newWorld(nil, function(W)
        W.props = { { id = 'house', label = 'Bungalow', shape = { min = { x = 20, y = 50, z = 0 }, max = { x = 40, y = 80, z = 20 } } } }
        W.residents.house = { '111' }
        W.node({ x = 22, y = 60, z = 5 }, 'consumer', 'ceilingLight01_player')
    end)
    W.join(1, '111', nil, 1000)
    W.meters.prop_house.kwh = 4                         -- 4 kWh x 25 = 100
    W.loop()
    check(W.bank['111'] == 1000 and W.kvp['meter:house'].kwh == 4, 'bill: the meter is booked, the bill waits for its period')
    W.now = W.now + 25 * HOUR
    W.loop()
    check(W.bank['111'] == 900 and W.society.electrician == 100 and W.noted(1, 'Electricity bill paid: $100', 'info'), 'bill: paid from the bank to the society')
    W.loop()
    check(W.bank['111'] == 900, 'bill: once per period')
    for _, fn in ipairs(W.events.onResourceStop or {}) do fn('orp-power') end
    local W2 = newWorld(W.kvp, function(W2)
        W2.now = W.now
        W2.props = W.props
        W2.residents.house = { '111' }
        W2.node({ x = 22, y = 60, z = 5 }, 'consumer', 'ceilingLight01_player')
    end)
    W2.join(1, '111', nil, 900)
    W2.loop()
    check(W2.bank['111'] == 900, 'bill: an ensure does not bill again')
    W2.bank['111'] = 0
    for i = 1, 3 do
        W2.meters.prop_house.kwh = 4
        W2.now = W2.now + 25 * HOUR
        W2.loop()
    end
    check(W2.kvp['meter:house'].arrears == 3 and W2.kvp['meter:house'].cut == true and W2.disabled['22_60_5'], 'bill: cut off after MaxArrears unpaid bills')
    W2.bank['111'] = 1000
    W2.cmd(1, 'powerbill')
    check(W2.bank['111'] == 700 and W2.kvp['meter:house'].arrears == 0 and not W2.disabled['22_60_5'] and W2.noted(1, 'the power is back on', 'success'), 'powerbill: pays what is open and reconnects')
end

-- 7. /powerbill without the money is no missed bill: it does not add arrears or cut the power off
do
    local W = newWorld(nil, function(W)
        W.props = { { id = 'house', label = 'Bungalow', shape = { min = { x = 20, y = 50, z = 0 }, max = { x = 40, y = 80, z = 20 } } } }
        W.residents.house = { '111' }
        W.node({ x = 22, y = 60, z = 5 }, 'consumer', 'ceilingLight01_player')
    end)
    W.join(1, '111', nil, 0)
    W.meters.prop_house.kwh = 4
    W.loop()
    W.now = W.now + 25 * HOUR
    W.loop()
    local due = W.kvp['meter:house'].nextBill
    check(W.kvp['meter:house'].arrears == 1, 'powerbill: one bill unpaid')
    W.cmd(1, 'powerbill')
    W.cmd(1, 'powerbill')
    W.cmd(1, 'powerbill')
    local m = W.kvp['meter:house']
    check(m.arrears == 1 and not m.cut and not W.disabled['22_60_5'] and m.nextBill == due, 'powerbill: trying without money changes nothing')
    check(W.noted(1, 'not enough money in the bank', 'error'), 'powerbill: told why')
    for _ = 1, 2 do W.now = W.now + 25 * HOUR W.loop() end
    check(W.kvp['meter:house'].cut == true and W.disabled['22_60_5'], 'powerbill: cut off after MaxArrears')
    W.exports.AddUsage('house', -W.kvp['meter:house'].kwh)   -- the usage is taken off (a faulty meter)
    W.cmd(1, 'powerbill')
    check(not W.kvp['meter:house'].cut and not W.disabled['22_60_5'], 'powerbill: nothing left to pay reconnects')
end

-- 8. an ensure: panels, circuits with their switch, hidden cables come back
do
    local W = newWorld(nil, room)
    W.join(1, '111')
    W.from(1, 'orp-power:open', { x = 0, y = 60, z = 0 })
    W.act(1, '0_60_0', 'newCircuit', { name = 'Hall' })
    W.act(1, '0_60_0', 'assign', { id = 'c1', node = '3_60_0' })
    W.act(1, '0_60_0', 'wires', { hidden = true })
    W.circuits['0_60_0:c1'].on = false                    -- a switch in the room turned it off
    for _, fn in ipairs(W.events.onResourceStop or {}) do fn('orp-power') end
    local W2 = newWorld(W.kvp, room)
    check(W2.circuits['0_60_0:c1'] and W2.circuits['0_60_0:c1'].on == false and W2.has('0_60_0:c1', LAMP1), 'ensure: the circuit comes back, off as it was')
    check(W2.wires['0_60_0'] == false, 'ensure: hidden cables stay hidden')
end

-- 9. the page: a change by someone else that crosses closing the panel does not open it again
do
    local W = newWorld(nil, room)
    W.join(1, '111'); W.join(2, '222')
    local C = newClient()
    W.from(1, 'orp-power:open', { x = 0, y = 60, z = 0 })
    C.net['orp-power:show'](W.last(1))
    check(C.focus == true and C.page[#C.page].action == 'show', 'page: opens with the cursor')
    W.from(2, 'orp-power:open', { x = 0, y = 60, z = 0 })
    C.callback('close', {})                               -- closed in the game; the server has not heard it yet
    W.act(2, '0_60_0', 'newCircuit', { name = 'Hall' })   -- player 2 owns it now: the panel is sent to player 1 too
    C.net['orp-power:show'](W.last(1))
    check(C.focus == false and C.page[#C.page].action == 'close', 'page: a change arriving after closing does not open it again')
    W.from(1, C.toServer[#C.toServer].name)
    W.act(2, '0_60_0', 'rename', { name = 'Hall' })
    check(W.shown(1) == 2, 'page: closed, the server no longer sends it')
end

-- 10. the page closes on the panel's own key too (it has the keyboard while open)
do
    local W = newWorld(nil, room)
    W.join(1, '111')
    local C = newClient({ Key = 'K' })
    W.from(1, 'orp-power:open', { x = 0, y = 60, z = 0 })
    C.net['orp-power:show'](W.last(1))
    check(C.page[#C.page].closeKey == 'K', 'page: told the key that closes it')
    local C2 = newClient()
    C2.net['orp-power:show'](W.last(1))
    check(C2.page[#C2.page].closeKey == nil, 'page: no own key, only Escape')
end

-- 11. a relay picked up (or moved a few blocks) lets go of its lamps: its panel can never be opened again
do
    local W = newWorld(nil, function(W)
        room(W)
        W.node({ x = 0, y = 60, z = 4 }, 'relay', 'electricwirerelay')
    end)
    W.join(1, '111'); W.join(2, '222')
    W.from(1, 'orp-power:open', { x = 0, y = 60, z = 0 })
    W.act(1, '0_60_0', 'newCircuit', { name = 'Hall' })
    W.act(1, '0_60_0', 'assign', { id = 'c1', node = '3_60_0' })
    W.from(1, 'orp-power:open', { x = 0, y = 60, z = 4 })
    local function lamp() for _, n in ipairs(W.last(1).nearby) do if n.key == '3_60_0' then return n end end end
    check(lamp() and lamp().elsewhere == true, 'moved relay: a lamp of a panel that is still there shows as taken')
    W.nodes['0_60_0'] = nil                                   -- the relay is picked up
    W.from(1, 'orp-power:open', { x = 0, y = 60, z = 4 })
    check(lamp() and not lamp().elsewhere, 'moved relay: the lamps of the old panel show as free')
    W.act(1, '0_60_4', 'newCircuit', { name = 'Hall' })
    W.act(1, '0_60_4', 'assign', { id = 'c1', node = '3_60_0' })
    check(W.has('0_60_4:c1', LAMP1) and not W.has('0_60_0:c1', LAMP1), 'moved relay: the new panel takes them')
    check(#W.exports.GetPanel('0_60_0').circuits[1].lamps == 0 and #W.kvp['panel:0_60_0'].circuits[1].lamps == 0, 'moved relay: the old panel lets go of them, also on disk')
end

-- 12. /powerbill switches on only what the unpaid bill switched off: a device an electrician switched off stays off,
--     and while City Power (orp-electrician) holds the property off, paying switches nothing on
do
    local A, B, C = { x = 22, y = 60, z = 5 }, { x = 24, y = 60, z = 5 }, { x = 26, y = 60, z = 5 }
    local function house(W)
        W.props = { { id = 'house', label = 'Bungalow', shape = { min = { x = 20, y = 50, z = 0 }, max = { x = 40, y = 80, z = 20 } } } }
        W.residents.house = { '111' }
        for _, p in ipairs({ A, B, C }) do W.node(p, 'consumer', 'ceilingLight01_player') end
    end
    local function unpaid(W)
        W.meters.prop_house.kwh = 4
        W.loop()                                              -- the meter is booked; the first bill waits for its period
        for _ = 1, 3 do W.meters.prop_house.kwh = 4 W.now = W.now + 25 * HOUR W.loop() end
    end
    local W = newWorld(nil, house)
    W.join(1, '111', nil, 0)
    W.S.SetConsumerEnabled(C, false)                          -- an electrician switched this one off on purpose
    unpaid(W)
    check(W.kvp['meter:house'].cut and W.disabled[k3(A)] and W.disabled[k3(B)] and W.disabled[k3(C)], 'bill cut: the property is off')
    W.node({ x = 28, y = 60, z = 5 }, 'consumer', 'ceilingLight01_player')   -- a lamp placed during the cut
    W.loop()
    check(W.disabled['28_60_5'] == true, 'bill cut: a lamp placed during the cut goes off too')
    W.bank['111'] = 1000
    W.cmd(1, 'powerbill')
    check(not W.kvp['meter:house'].cut and not W.disabled[k3(A)] and not W.disabled[k3(B)] and not W.disabled['28_60_5'], 'powerbill: what the bill switched off is back on')
    check(W.disabled[k3(C)] == true, 'powerbill: a device switched off before the cut stays off')
    check(W.kvp['meter:house'].cutNodes == nil, 'powerbill: the list of the cut is gone with it')
    local heard
    for _, e in ipairs(W.triggered) do if e.name == 'orp-power:reconnected' then heard = e end end
    check(heard ~= nil and heard.arg == 'house' and heard.cutThen == false, 'powerbill: orp-power:reconnected is raised after the meter is saved')

    local W2 = newWorld(nil, function(W2) house(W2) W2.cityPower = { house = true } end)
    W2.join(1, '111', nil, 0)
    unpaid(W2)
    W2.bank['111'] = 1000
    W2.cmd(1, 'powerbill')
    check(not W2.kvp['meter:house'].cut and W2.disabled[k3(A)] and W2.disabled[k3(B)] and W2.disabled[k3(C)], 'powerbill: nothing comes on while City Power holds the property off')
    check(W2.noted(1, 'City Power still has the power off', 'success') and not W2.noted(1, 'the power is back on'), 'powerbill: told that City Power keeps it off')

    -- a cut saved by an older orp-power (no list): after an ensure every device of the property is the bill's
    local W3 = newWorld({ ['meter:house'] = { kwh = 0, arrears = 3, cut = true, nextBill = 1767787200 + 24 * HOUR } }, function(W3)
        house(W3)
        for _, p in ipairs({ A, B, C }) do W3.disabled[k3(p)] = true end
    end)
    W3.join(1, '111', nil, 1000)
    W3.cmd(1, 'powerbill')
    check(not W3.disabled[k3(A)] and not W3.disabled[k3(B)] and not W3.disabled[k3(C)], 'powerbill: a cut from an older version gives every device back')

    -- the same when the start finds none of those devices yet (they come in later)
    local W4 = newWorld({ ['meter:house'] = { kwh = 0, arrears = 3, cut = true, nextBill = 1767787200 + 24 * HOUR } }, function(W4)
        W4.props = { { id = 'house', label = 'Bungalow', shape = { min = { x = 20, y = 50, z = 0 }, max = { x = 40, y = 80, z = 20 } } } }
        W4.residents.house = { '111' }
    end)
    for _, p in ipairs({ A, B }) do W4.node(p, 'consumer', 'ceilingLight01_player') W4.disabled[k3(p)] = true end
    W4.join(1, '111', nil, 1000)
    W4.cmd(1, 'powerbill')
    check(not W4.disabled[k3(A)] and not W4.disabled[k3(B)], 'powerbill: an older cut gives every device back, also when the start found none')
end

-- 13. the wire tool opens the panel: in the hand and owned; put away or never owned, it does not; staff do not need it
do
    local W = newWorld(nil, room)
    W.join(1, '111')
    W.join(2, '222', nil, 0, false)
    W.join(3, '333', nil, 0, false)
    W.staff[3] = true
    W.from(1, 'orp-power:open', PANEL)
    check(W.shown(1) == 1, 'tool: with the wire tool in the hand the panel opens')
    W.from(2, 'orp-power:open', PANEL)
    check(W.shown(2) == 0 and W.noted(2, 'Hold the wire tool', 'error'), 'tool: without it the panel does not open, and says why')
    W.from(2, 'orp-power:holding', true)                  -- the game says so, but the player owns no wire tool
    W.from(2, 'orp-power:open', PANEL)
    check(W.shown(2) == 0, 'tool: a game that claims the tool without one in the inventory opens nothing')
    W.from(1, 'orp-power:holding', false)
    W.from(1, 'orp-power:open', PANEL)
    check(W.shown(1) == 1, 'tool: put away, the panel no longer opens')
    W.from(3, 'orp-power:open', PANEL)
    check(W.shown(3) == 1, 'tool: staff open it without one')
    local W2 = newWorld(nil, room, { Tool = false })
    W2.join(4, '444', nil, 0, false)
    W2.from(4, 'orp-power:open', PANEL)
    check(W2.shown(4) == 1, 'tool: Tool = false needs none, as before')
end

-- 14. with the tool a lamp or switch opens the panel it is on, marked; one on no circuit the nearest relay; far from
--     any relay it says how to make a panel
do
    local W = newWorld(nil, function(W)
        room(W)
        W.node({ x = 40, y = 60, z = 0 }, 'consumer', 'ceilingLight01_player')
    end)
    W.join(1, '111')
    W.from(1, 'orp-power:open', PANEL)
    W.act(1, '0_60_0', 'newCircuit', { name = 'Hall' })
    W.act(1, '0_60_0', 'assign', { id = 'c1', node = '3_60_0' })
    W.from(1, 'orp-power:open', LAMP1)
    local p = W.last(1)
    check(p and p.key == '0_60_0' and p.focus == '3_60_0', 'lamp: opens the panel it is on, with that lamp marked')
    W.from(1, 'orp-power:open', SWITCH)
    p = W.last(1)
    check(p and p.key == '0_60_0' and p.focus == '2_61_0', 'switch: on no circuit, opens the nearest relay\'s panel')
    W.act(1, '0_60_0', 'rename', { name = 'Hall panel' })
    check(W.last(1).focus == '2_61_0', 'lamp: the mark stays when the panel changes')
    W.players[1].position = { x = 40, y = 60, z = 1 }
    W.from(1, 'orp-power:open', { x = 40, y = 60, z = 0 })
    check(W.noted(1, 'No panel near this block', 'error'), 'lamp: far from any relay it says how to make a panel')
end

-- 15. the game's own settings window of a timer relay or sensor opens only with the tool; a generator's keeps opening
do
    local W = newWorld(nil, room)
    W.join(1, '111')
    W.join(2, '222', nil, 0, false)
    check(W.use(2, 'electrictimerrelay', { x = 1, y = 61, z = 1 }) == true and W.noted(2, 'Hold the wire tool to change the settings', 'info'),
        'window: a timer relay\'s settings stay shut without the tool')
    check(W.use(2, 'motionSensor', { x = 1, y = 61, z = 2 }) == true, 'window: a motion sensor too (block names in any case)')
    check(W.use(2, 'generatorbank', GEN) == false, 'window: a generator opens without the tool, for its fuel')
    check(W.use(1, 'electrictimerrelay', { x = 1, y = 61, z = 1 }) == false, 'window: with the tool in the hand it opens')
    local W2 = newWorld(nil, room, { Tool = false })
    W2.join(3, '333', nil, 0, false)
    check(W2.use(3, 'electrictimerrelay', { x = 1, y = 61, z = 1 }) == false, 'window: Tool = false locks nothing')
end

-- 16. taking the tool in the hand sends the power blocks around (blocks of the world, not a resource's nodes); walking
--     on, a new list at most every 2 s
do
    local W = newWorld(nil, function(W)
        room(W)
        W.node({ x = 2, y = 60, z = 3 }, 'relay', 'electricwirerelay')
        W.nodes['2_60_3'].resource = 'orp-electrician'
    end)
    W.join(1, '111')
    local list = W.sentTo(1, 'orp-power:near') or {}
    local has = {}
    for _, k in ipairs(list) do has[k] = true end
    check(has['3_60_0'] and has['2_61_0'] and has['0_60_0'] and has['1_60_2'] and not has['2_60_3'], 'near: the world\'s power blocks around, not a resource\'s node')
    local before = #W.sent
    W.from(1, 'orp-power:nearAgain')
    check(#W.sent == before, 'near: asked again at once, nothing is sent')
    W.now = W.now + 3
    W.from(1, 'orp-power:nearAgain')
    check(#W.sent == before + 1, 'near: after 2 s a new list')
    W.from(1, 'orp-power:holding', false)
    W.now = W.now + 3
    W.from(1, 'orp-power:nearAgain')
    check(#W.sent == before + 1, 'near: the tool put away, no more lists')
end

-- 17. the client: the target options show only with the tool in the hand, the settings option only on a power block
--     around; a change of the hand is told to the server once
do
    local C = newClient()
    C.fire('onClientResourceStart', 'orp-target')
    local relay, settings = C.targets.electricwirerelay, C.global['orp-power:settings']
    local lamp = { kind = 'block', block = 'ceilingLight01_player', blockPos = { x = 3, y = 60, z = 0 } }
    check(relay and relay.canInteract and relay.canInteract() == false and settings and settings.canInteract(lamp) == false,
        'client: without the tool no electrical option')
    relay = relay or { canInteract = function() return nil end }
    settings = settings or { canInteract = function() return nil end }
    C.fire('activeItemChanged', { name = 'meleeToolWireTool', slot = 1 })
    local last = C.toServer[#C.toServer] or { args = {} }
    check(last.name == 'orp-power:holding' and last.args[1] == true, 'client: the tool in the hand is told to the server')
    check(relay.canInteract() == true and settings.canInteract(lamp) == false, 'client: with the tool the relay offers its panel; a lamp not yet known does not')
    C.receive('orp-power:near', { '3_60_0', '0_60_0' })
    check(settings.canInteract(lamp) == true and settings.canInteract({ kind = 'block', block = 'electricwirerelay', blockPos = { x = 0, y = 60, z = 0 } }) == false,
        'client: a lamp around offers the settings; the relay keeps only its own option')
    local n = #C.toServer
    C.fire('activeItemChanged', { name = 'meleeToolWireTool', slot = 1, durability = 0.9 })
    check(#C.toServer == n, 'client: wear on the same tool tells the server nothing')
    local function walk(x) C.fire('playerLocationChanged', { pos = { x = x, y = 60, z = 0 }, heading = 90 }) end
    walk(0); walk(5)
    check(#C.toServer == n, 'client: walking a few metres with the tool asks nothing')
    walk(13)
    check(#C.toServer == n + 1 and C.toServer[#C.toServer].name == 'orp-power:nearAgain', 'client: past half the reach it asks for the blocks around again')
    walk(20)
    check(#C.toServer == n + 1, 'client: and again only half the reach further')
    n = #C.toServer
    C.fire('activeItemChanged', nil)
    last = C.toServer[#C.toServer] or { args = {} }
    check(last.args[1] == false and settings.canInteract(lamp) == false and relay.canInteract() == false, 'client: put away, the options are gone')
    local C2 = newClient({ Tool = false })
    C2.fire('onClientResourceStart', 'orp-target')
    check(C2.targets.electricwirerelay and C2.targets.electricwirerelay.canInteract == nil and C2.global['orp-power:settings'] == nil,
        'client: Tool = false keeps the relay option as before')
end

print(('%d passed, %d failed'):format(passes, failures))
os.exit(failures == 0 and 0 or 1)
