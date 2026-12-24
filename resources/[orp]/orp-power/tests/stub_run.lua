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
        events = {}, net = {}, exports = {}, timers = {}, now = 1767787200, gw = {}, open = {}, links = {}, calls = {} }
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
    -- nil where the chunk is not loaded; W.loaded: every chunk is loaded (air where no power block is)
    S.GetBlock = function(x, y, z)
        local n = W.nodes[k3({ x = x, y = y, z = z })]
        if n then return { x = x, y = y, z = z, name = n.name } end
        return W.loaded and { x = x, y = y, z = z, name = 'air' } or nil
    end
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
        for i = #list, 257, -1 do list[i] = nil end   -- like the native: the 256 nearest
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
    -- the game's wires (W.gw by 'a|b', the smaller key first) and orp-power's links (W.links by id)
    local function pair(a, b) a, b = k3(a), k3(b) if a > b then a, b = b, a end return a .. '|' .. b end
    function W.wire(a, b) W.gw[pair(a, b)] = true end
    function W.cutWire(a, b) W.gw[pair(a, b)] = nil W.open[pair(a, b)] = nil end
    function W.isOpen(a, b) return W.open[pair(a, b)] == true end
    function W.isWired(a, b) return W.gw[pair(a, b)] == true end
    S.GetPowerWires = function(p)
        W.calls.wires = (W.calls.wires or 0) + 1
        local k, list = k3(p), {}
        for pr in pairs(W.gw) do
            local a, b = pr:match('^(.-)|(.*)$')
            local other = a == k and b or (b == k and a or nil)
            if other then local n = W.nodes[other] if n then list[#list + 1] = { x = n.x, y = n.y, z = n.z } end end
        end
        for _, l in pairs(W.links) do
            if k3(l.from) == k then list[#list + 1] = deepcopy(l.to) elseif k3(l.to) == k then list[#list + 1] = deepcopy(l.from) end
        end
        return list
    end
    S.SetPowerWireOpen = function(a, b, open)
        if not W.gw[pair(a, b)] then return false end
        W.open[pair(a, b)] = open ~= false or nil
        return true
    end
    S.LinkPower = function(id, from, to)
        if not W.nodes[k3(from)] or not W.nodes[k3(to)] or W.gw[pair(from, to)] then return false end
        for lid, l in pairs(W.links) do if lid ~= id and pair(l.from, l.to) == pair(from, to) then return false end end
        W.links[id] = { from = deepcopy(from), to = deepcopy(to) }
        return true
    end
    S.UnlinkPower = function(id) local had = W.links[id] ~= nil W.links[id] = nil return had end
    S.CheckPowerWire = function() if W.checkFail then return false, W.checkFail end return true end
    -- one part for the whole fake world: what its sources give against what its lamps draw
    S.GetPowerPart = function(p)
        if not W.nodes[k3(p)] then return nil end
        local supply, demand, count = 0, 0, 0
        for _, n in pairs(W.nodes) do
            count = count + 1
            supply = supply + (n.supplyWatts or 0)
            if n.kind == 'consumer' and n.on ~= false then demand = demand + (n.demandWatts or 0) end
        end
        return { part = 1, supply = supply, demand = demand, served = math.min(supply, demand), output = math.min(supply, demand), charging = 0,
            powered = supply > 0, shedding = demand > supply, nodes = count, sources = 1 }
    end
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

    function W.node(p, kind, name)
        W.nodes[k3(p)] = { x = p.x, y = p.y, z = p.z, kind = kind, name = name, demandWatts = 5, powered = true, live = true, on = true, part = 1,
            supplyWatts = (kind == 'source') and 1000 or nil }
    end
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
    -- the wire tool: true when orp-power refused the game's wire (it made its own)
    function W.tool(src, action, from, fromName, to, toName)
        local refused = false
        for _, fn in ipairs(W.events.wireToolUsed or {}) do
            if fn({ source = src }, { action = action, from = deepcopy(from), to = deepcopy(to), fromName = fromName, toName = toName }) == true then refused = true end
        end
        return refused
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
    function W.cmd(src, name, ...) if W.cmds[name] then W.cmds[name](src, { ... }) end end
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

-- nil-safe reads for the tests below (they also run against older versions)
local function lampsOf(W, key, i)
    local p = W.exports.GetPanel(key)
    local c = p and p.circuits[i or 1]
    return c and #c.lamps or 0, p and #p.circuits or 0
end
local function takenOf(W) return W.exports.GetTakenOver and W.exports.GetTakenOver() or {} end

-- 18. the wire tool lays orp-power's wires: a lamp wired to a relay goes on its panel (no game wire), a switch too;
--     a generator to a relay becomes a link, back after an ensure; Wires = 'lamps' and 'game' leave those to the game
do
    local R3 = { x = 9, y = 60, z = 9 }
    local function world(W) room(W) W.node(R3, 'relay', 'electricwirerelay') end
    local W = newWorld(nil, world)
    W.join(1, '111')
    check(W.tool(1, 'lay', PANEL, 'electricwirerelay', LAMP1, 'ceilingLight01_player') == true, 'wire tool: the game lays no wire from the relay to the lamp')
    local p = W.exports.GetPanel('0_60_0')
    check(p and #p.circuits == 1 and p.circuits[1].name == 'Lights' and W.has('0_60_0:c1', LAMP1) and W.noted(1, 'Ceiling Light 01 is on Lights of Electrical panel now', 'success'),
        'wire tool: the lamp is on the panel, on a new circuit Lights')
    check(W.tool(1, 'lay', PANEL, 'electricwirerelay', SWITCH, 'switchLight') == true and W.has('0_60_0:c1', SWITCH), 'wire tool: a switch goes on the same circuit')
    check(W.tool(1, 'lay', GEN, 'generatorbank', PANEL, 'electricwirerelay') == true and W.links['orp-power:link:1_60_2>0_60_0'] ~= nil and W.noted(1, 'Linked Generatorbank to Electricwirerelay', 'success'),
        'wire tool: a generator to the relay is a link of orp-power')
    W.checkFail = 'too long for this wire'
    check(W.tool(1, 'lay', PANEL, 'electricwirerelay', R3, 'electricwirerelay') == true and W.links['orp-power:link:0_60_0>9_60_9'] == nil and W.noted(1, 'No wire: too long for this wire', 'error'),
        'wire tool: a link the wire check refuses is not made, and says why')
    local W2 = newWorld(W.kvp, world)
    check(W2.links['orp-power:link:1_60_2>0_60_0'] ~= nil, 'wire tool: an ensure makes the links again')
    local W3 = newWorld(W.kvp, function(W3) W3.node(PANEL, 'relay', 'electricwirerelay') W3.loaded = true end)
    W3.loop()
    check(W3.links['orp-power:link:1_60_2>0_60_0'] == nil and (W3.kvp.links or {})['orp-power:link:1_60_2>0_60_0'] ~= nil, 'wire tool: a link to a block that is gone is kept for two looks')
    W3.loop()
    check((W3.kvp.links or {})['orp-power:link:1_60_2>0_60_0'] == nil, 'wire tool: a link to a block that is really gone is dropped at the third look')
    local W4 = newWorld(nil, world, { Wires = 'lamps' })
    W4.join(1, '111')
    check(W4.tool(1, 'lay', PANEL, 'electricwirerelay', LAMP2, 'ceilingLight01_player') == true and W4.has('0_60_0:c1', LAMP2), "lamps: a lamp still goes on the panel")
    check(W4.tool(1, 'lay', GEN, 'generatorbank', PANEL, 'electricwirerelay') == false and next(W4.links) == nil, "lamps: a generator's wire stays the game's")
    local W5 = newWorld(nil, world, { Wires = 'game' })
    W5.join(1, '111')
    check(W5.tool(1, 'lay', PANEL, 'electricwirerelay', LAMP1, 'ceilingLight01_player') == false and W5.exports.GetPanel('0_60_0') == nil, "game: the game's own wires, as before")
end

-- 19. the wire tool into a panel that is not yours, or too far from it, is refused with the reason and changes nothing
do
    local FAR = { x = 30, y = 60, z = 0 }
    local W = newWorld(nil, function(W) room(W) W.node(FAR, 'consumer', 'ceilingLight01_player') end)
    W.join(1, '111'); W.join(2, '222')
    W.tool(1, 'lay', PANEL, 'electricwirerelay', LAMP1, 'ceilingLight01_player')    -- player 1 owns the panel now
    check(W.tool(2, 'lay', PANEL, 'electricwirerelay', LAMP2, 'ceilingLight01_player') == true and not W.has('0_60_0:c1', LAMP2) and W.noted(2, 'No wire: this panel is not yours', 'error'),
        'refused: a panel that is not yours')
    check(W.tool(1, 'lay', PANEL, 'electricwirerelay', FAR, 'ceilingLight01_player') == true and W.noted(1, 'too far from the panel', 'error') and select(2, lampsOf(W, '0_60_0')) == 1,
        'refused: too far, and no empty circuit is left behind')
end

-- 20. an old world with the game's wires: the lamps wired to a relay are taken over once as a player comes near (on the
--     relay's panel, the old wires held open and hidden); the switch before the relay and a door stay wired; an ensure
--     holds them open again without taking them over twice; a cut with the wire tool is a cut for real
local R2, L3, L4, L5 = { x = 200, y = 60, z = 0 }, { x = 203, y = 60, z = 0 }, { x = 205, y = 61, z = 0 }, { x = 201, y = 60, z = 4 }
local G2, SW2, DOOR = { x = 196, y = 60, z = 0 }, { x = 198, y = 60, z = 0 }, { x = 202, y = 60, z = -3 }
local function oldBase(W)
    W.node(G2, 'source', 'generatorbank')
    W.node(SW2, 'switch', 'switchLight')
    W.node(R2, 'relay', 'electricwirerelay')
    W.node(L3, 'consumer', 'ceilingLight01_player')
    W.node(L4, 'consumer', 'streetLight01')
    W.node(L5, 'consumer', 'ceilingLight01_player')
    W.node(DOOR, 'consumer', 'poweredDoor1')
    W.wire(G2, SW2); W.wire(SW2, R2); W.wire(R2, L3); W.wire(R2, L4); W.wire(R2, L5); W.wire(R2, DOOR)
end
do
    local W = newWorld(nil, oldBase)
    W.join(1, '111', { x = 210, y = 60, z = 0 })
    check(W.exports.GetPanel('200_60_0') == nil, 'takeover: nothing before a player comes near')
    W.loop()
    local p = W.exports.GetPanel('200_60_0')
    check(p and #p.circuits == 1 and p.circuits[1].name == 'Lights' and lampsOf(W, '200_60_0') == 3 and W.has('200_60_0:c1', L4), 'takeover: the three lamps are on the relay\'s panel')
    check(W.isOpen(R2, L3) and W.isOpen(R2, L4) and W.isOpen(R2, L5) and W.isWired(R2, L3), 'takeover: their old wires are held open, and still there for the save')
    check(not W.isOpen(R2, DOOR) and not W.isOpen(SW2, R2) and not W.isOpen(G2, SW2) and not W.has('200_60_0:c1', DOOR), 'takeover: the door and the switch before the relay stay wired')
    check(W.wires['200_60_0'] == false and (W.circuits['200_60_0:c1'] or {}).on == true, 'takeover: the old wires are hidden, the lamps stay lit')
    local W2 = newWorld(W.kvp, oldBase)
    check(W2.isOpen(R2, L3) and W2.isOpen(R2, L5) and lampsOf(W2, '200_60_0') == 3, 'takeover: an ensure holds them open again')
    W2.join(1, '111', { x = 210, y = 60, z = 0 })
    W2.loop()
    check(select(2, lampsOf(W2, '200_60_0')) == 1 and lampsOf(W2, '200_60_0') == 3, 'takeover: and does not take them over twice')
    check(W2.tool(1, 'cut', R2, 'electricwirerelay', L3, 'ceilingLight01_player') == false and takenOf(W2)['203_60_0'] == nil and W2.has('200_60_0:c1', L3) and W2.isOpen(R2, L5),
        'takeover: the wire tool cuts an old wire for real; its lamp stays on the panel')
end

-- 21. the way back: /powerwires restore closes every old wire, takes the lamps off, removes the panels it made and
--     shows their wires; no takeover follows until /powerwires takeover, also after an ensure
do
    local W = newWorld(nil, oldBase)
    W.join(1, '111', { x = 210, y = 60, z = 0 })
    W.staff[1] = true
    W.loop()
    W.cmd(1, 'powerwires', 'restore')
    check(not W.isOpen(R2, L3) and not W.isOpen(R2, L4) and W.isWired(R2, L3) and W.noted(1, '3 old wire(s) given back', 'info'), 'restore: the old wires carry the power again')
    check(W.exports.GetPanel('200_60_0') == nil and W.circuits['200_60_0:c1'] == nil and W.wires['200_60_0'] == true, 'restore: the panel it made is gone, its wires are shown again')
    W.loop()
    check(not W.isOpen(R2, L3), 'restore: no new takeover')
    local W2 = newWorld(W.kvp, oldBase)
    W2.join(1, '111', { x = 210, y = 60, z = 0 })
    W2.loop()
    check(not W2.isOpen(R2, L3) and W2.exports.GetPanel('200_60_0') == nil, 'restore: an ensure does not take them over again')
    W2.staff[1] = true
    W2.cmd(1, 'powerwires', 'takeover')
    W2.loop()
    check(W2.isOpen(R2, L3) and W2.has('200_60_0:c1', L3), 'restore: /powerwires takeover takes them over again')
    W2.staff[2] = nil
    W2.join(2, '222', { x = 210, y = 60, z = 0 })
    local before = #W2.notes
    W2.cmd(2, 'powerwires', 'restore')
    check(W2.isOpen(R2, L3) and #W2.notes == before, 'restore: only staff')
end

-- 22. a panel opened with the tool takes its relay's old lamps over first; a lamp already on a panel is left alone
do
    local W = newWorld(nil, function(W)
        oldBase(W)
        W.node({ x = 207, y = 60, z = 0 }, 'relay', 'electricwirerelay')
        W.node({ x = 208, y = 60, z = 1 }, 'consumer', 'ceilingLight01_player')
        W.wire({ x = 207, y = 60, z = 0 }, { x = 208, y = 60, z = 1 })
    end, { TakeOverSeconds = 3600 })
    W.join(1, '111', { x = 206, y = 60, z = 0 })
    W.from(1, 'orp-power:open', R2)
    local p = W.last(1)
    check(p and p.key == '200_60_0' and W.isOpen(R2, L3) and lampsOf(W, '200_60_0') == 3, 'open: the panel shows its lamps taken over')
    check(not W.isOpen({ x = 207, y = 60, z = 0 }, { x = 208, y = 60, z = 1 }) or W.exports.GetPanel('207_60_0') ~= nil, 'open: another relay around is only taken over with its own panel')
end

-- 23. the overview: the grid's load against what its sources give, its sources with fuel or charge, batteries, what
--     tripped; per circuit what its lamps draw and how many are lit
do
    local BAT, BRK = { x = 2, y = 60, z = -3 }, { x = -3, y = 60, z = 1 }
    local W = newWorld(nil, function(W)
        room(W)
        W.node(BAT, 'battery', 'batterybank')
        W.nodes[k3(BAT)].storedWh, W.nodes[k3(BAT)].capacityWh = 1500, 4000
        W.node(BRK, 'breaker', 'breakerPanel')
        W.nodes[k3(BRK)].tripped = true
        W.nodes[k3(GEN)].outputWatts = 10
    end)
    W.join(1, '111')
    W.from(1, 'orp-power:open', PANEL)
    W.act(1, '0_60_0', 'newCircuit', { name = 'Hall' })
    W.act(1, '0_60_0', 'assign', { id = 'c1', node = '3_60_0' })
    W.act(1, '0_60_0', 'assign', { id = 'c1', node = '5_60_0' })
    W.nodes['5_60_0'].powered = false
    W.from(1, 'orp-power:open', PANEL)
    local g = (W.last(1) or {}).grid or {}
    check(g.known and g.supply == 1000 and g.demand == 10 and g.powered == true and g.shedding == false, 'overview: the load against what the sources give')
    local kinds = {}
    for _, src in ipairs(g.sources or {}) do kinds[src.kind] = src end
    check(kinds.source and kinds.source.output == 10 and kinds.battery and kinds.battery.capacityWh == 4000 and g.storedWh == 1500 and g.capacityWh == 4000,
        'overview: the generator and the battery, with its charge')
    check(#(g.tripped or {}) == 1 and g.tripped[1].label == 'Breaker Panel', 'overview: the tripped breaker')
    local c = ((W.last(1) or {}).circuits or {})[1] or {}
    check(c.watts == 10 and c.lit == 1, 'overview: the circuit draws 10 W, one of its two lamps is lit')
end

-- 24. the whole panel's switches: all off, all on, night (every circuit dusk to dawn, pressed again no timers);
--     only for who may change the panel
do
    local W = newWorld(nil, room)
    W.join(1, '111'); W.join(2, '222')
    W.from(1, 'orp-power:open', PANEL)
    W.act(1, '0_60_0', 'newCircuit', { name = 'Hall' })
    W.act(1, '0_60_0', 'newCircuit', { name = 'Porch' })
    W.act(1, '0_60_0', 'allOff')
    check(W.circuits['0_60_0:c1'].on == false and W.circuits['0_60_0:c2'].on == false, 'all off: every circuit off')
    W.act(1, '0_60_0', 'allOn')
    check(W.circuits['0_60_0:c1'].on == true and W.circuits['0_60_0:c2'].on == true, 'all on: every circuit on')
    W.act(1, '0_60_0', 'night')
    local t1, t2 = W.circuits['0_60_0:c1'].timer, W.circuits['0_60_0:c2'].timer
    check(t1 and t1.on == 'dusk' and t1.off == 'dawn' and t2 and t2.on == 'dusk', 'night: every circuit dusk to dawn')
    W.act(1, '0_60_0', 'night')
    check(W.circuits['0_60_0:c1'].timer == nil and W.circuits['0_60_0:c2'].timer == nil, 'night: pressed again, no timers')
    W.from(2, 'orp-power:open', PANEL)
    W.act(2, '0_60_0', 'allOff')
    check(W.circuits['0_60_0:c1'].on == true and W.noted(2, 'this panel is not yours', 'error'), 'all off: not for somebody else\'s panel')
end

-- 25. the wire tool's positions come from the player's game: one end within WireReach (10 m) of the player, the
--     other within WireLength (30 m) more
do
    local FAR = { x = 0, y = 60, z = 38 }
    local W = newWorld(nil, function(W) room(W) W.node(FAR, 'relay', 'electricwirerelay') end)
    W.join(1, '111', { x = 60, y = 60, z = 60 })
    check(W.tool(1, 'lay', GEN, 'generatorbank', PANEL, 'electricwirerelay') == true and W.links['orp-power:link:1_60_2>0_60_0'] == nil
        and W.noted(1, 'No wire: you are too far from it', 'error'), 'reach: no link for a player far from both blocks')
    check(W.tool(1, 'lay', PANEL, 'electricwirerelay', LAMP1, 'ceilingLight01_player') == true and #((W.exports.GetPanel('0_60_0') or {}).circuits or {}) == 0,
        'reach: no lamp put on a panel from far away')
    W.players[1].position = { x = 2, y = 60, z = 0 }
    check(W.tool(1, 'lay', PANEL, 'electricwirerelay', FAR, 'electricwirerelay') == true and W.links['orp-power:link:0_60_0>0_60_38'] ~= nil,
        'reach: one end near, the other 38 m away: linked')
    W.players[1].position = { x = 0, y = 60, z = -12 }
    check(W.tool(1, 'lay', GEN, 'generatorbank', PANEL, 'electricwirerelay') == true and W.links['orp-power:link:1_60_2>0_60_0'] == nil,
        'reach: 12 m from the nearest end: refused')
end

-- 26. at a start, links and old wires that cannot be made yet are kept and tried again every sweep; one goes only
--     when its block is really gone (chunk loaded, no power block, three looks in a row) or both its blocks are there
--     and it still cannot be made
do
    local LINK = 'orp-power:link:1_60_2>0_60_0'
    local saved = { links = { [LINK] = { from = '1_60_2', to = '0_60_0', by = '111' } }, takeover = { ['3_60_0'] = { from = '0_60_0' } } }
    -- the world's power is not there yet at the start: kept, then made when it is
    local W = newWorld(deepcopy(saved), function() end)
    check((W.kvp.links or {})[LINK] ~= nil and (W.kvp.takeover or {})['3_60_0'] ~= nil, 'start: kept while the world\'s power is not there')
    for _ = 1, 4 do W.loop() end
    check((W.kvp.links or {})[LINK] ~= nil and (W.kvp.takeover or {})['3_60_0'] ~= nil, 'start: kept while the chunks are not loaded, however long')
    room(W)
    W.wire(PANEL, LAMP1)
    W.loop()
    check(W.links[LINK] ~= nil and W.isOpen(PANEL, LAMP1), 'start: made again at the next sweep once the power is there')
    -- the generator is really gone, and the old wire was cut while orp-power was stopped
    local W2 = newWorld(deepcopy(saved), function(W2)
        W2.node(PANEL, 'relay', 'electricwirerelay')
        W2.node(LAMP1, 'consumer', 'ceilingLight01_player')
        W2.loaded = true
    end)
    W2.loop()
    check((W2.kvp.links or {})[LINK] ~= nil and (W2.kvp.takeover or {})['3_60_0'] ~= nil, 'start: a block gone is kept for two looks')
    W2.loop()
    check((W2.kvp.links or {})[LINK] == nil and (W2.kvp.takeover or {})['3_60_0'] == nil, 'start: dropped at the third look')
end

-- 27. the panel shows the wire tool's links of its relay and around it; who may change the panel takes one away
do
    local W = newWorld(nil, room)
    W.join(1, '111'); W.join(2, '222')
    W.tool(1, 'lay', GEN, 'generatorbank', PANEL, 'electricwirerelay')
    W.tool(1, 'lay', SWITCH, 'switchLight', LAMP2, 'ceilingLight01_player')
    W.from(1, 'orp-power:open', PANEL)
    W.act(1, '0_60_0', 'rename', { name = 'Hall' })   -- the first who changes a panel owns it
    local ls, byId = (W.last(1) or {}).links or {}, {}
    for _, l in ipairs(ls) do byId[l.id] = l end
    local gl = byId['orp-power:link:1_60_2>0_60_0'] or {}
    check(#ls == 2 and gl.from == 'Generatorbank' and gl.toHere == true and byId['orp-power:link:2_61_0>5_60_0'] ~= nil,
        'links: the panel shows the generator\'s link and the switch\'s link near it')
    W.from(2, 'orp-power:open', PANEL)
    W.act(2, '0_60_0', 'unlink', { id = 'orp-power:link:1_60_2>0_60_0' })
    check(W.links['orp-power:link:1_60_2>0_60_0'] ~= nil, 'links: not taken away by somebody who may not change the panel')
    W.act(1, '0_60_0', 'unlink', { id = 'orp-power:link:1_60_2>0_60_0' })
    local W2 = newWorld(W.kvp, room)
    check(W.links['orp-power:link:1_60_2>0_60_0'] == nil and W2.links['orp-power:link:1_60_2>0_60_0'] == nil and W2.links['orp-power:link:2_61_0>5_60_0'] ~= nil,
        'links: taken away from the panel, still away after an ensure')
end

-- 28. the takeover looks at the whole cell a player comes into, its far corner too, also when 300 other power blocks
--     stand in the middle (the native gives the 256 nearest: a crowded cell is looked at in quarters)
do
    local R, L = { x = 62, y = 60, z = 62 }, { x = 62, y = 60, z = 60 }
    local function corner(W)
        W.node(R, 'relay', 'electricwirerelay')
        W.node(L, 'consumer', 'ceilingLight01_player')
        W.wire(R, L)
    end
    local W = newWorld(nil, corner)
    W.join(1, '111', { x = 1, y = 60, z = 1 })
    W.loop()
    check(W.isOpen(R, L) and lampsOf(W, '62_60_62') == 1, 'takeover: the relay in the far corner of the cell (86 m away) is taken over')
    local W2 = newWorld(nil, function(W2)
        corner(W2)
        for i = 0, 299 do W2.node({ x = 24 + i % 17, y = 60, z = 24 + math.floor(i / 17) }, 'consumer', 'ceilingLight01_player') end
    end)
    W2.join(1, '111', { x = 1, y = 60, z = 1 })
    W2.loop()
    check(W2.isOpen(R, L), 'takeover: also with 300 power blocks in the middle of the cell')
end

-- The bench (ORP_BENCH=1): 300 lamps on 25 relays behind one generator, wired the old way; a player walks past them.
-- Times include the fake natives of this file, so they are an upper bound; the counts are exact.
if os.getenv('ORP_BENCH') == '1' then
    local function size(v)
        if type(v) == 'table' then local n = 2 for k, x in pairs(v) do n = n + size(k) + size(x) + 2 end return n end
        return #tostring(v) + 2
    end
    local function town(W)
        local G = { x = 990, y = 60, z = 0 }
        W.node(G, 'source', 'generatorbank')
        for r = 0, 24 do
            local R = { x = 1000 + r * 20, y = 60, z = 0 }
            W.node(R, 'relay', 'electricwirerelay')
            W.wire(G, R)
            for i = 1, 12 do
                local L = { x = R.x + (i % 6) - 2, y = 61 + math.floor(i / 6), z = 3 + (i % 3) }
                W.node(L, 'consumer', 'ceilingLight01_player')
                W.wire(R, L)
            end
        end
    end
    local function walk(W, players)
        local t, kb = 0, 0
        for step = 0, 50 do
            for i = 1, players do W.players[i].position = { x = 1000 + step * 10, y = 60, z = i } end
            collectgarbage('collect')
            local m, c = collectgarbage('count'), os.clock()
            W.loop()
            t, kb = t + (os.clock() - c), kb + math.max(0, collectgarbage('count') - m)
        end
        return t * 1000, kb
    end
    for _, mode in ipairs({ { name = 'before (no takeover)', cfg = { TakeOver = false } }, { name = 'after (takeover)', cfg = {} } }) do
        local W = newWorld(nil, town, mode.cfg)
        for i = 1, 20 do W.join(i, tostring(100 + i), { x = 1000, y = 60, z = i }) end
        W.calls.wires = 0
        local walkMs, walkKb = walk(W, 20)
        local taken = 0 for _ in pairs(W.exports.GetTakenOver and W.exports.GetTakenOver() or {}) do taken = taken + 1 end
        -- the same walk again: every part of the map was seen, what is left is the sweep itself
        local idleMs, idleKb = walk(W, 20)
        local bytes = 0 for k, v in pairs(W.kvp) do if k:find('^panel:') or k == 'takeover' or k == 'links' then bytes = bytes + size(v) end end
        -- a panel opened in the middle of the town, 20 times (the overview reads the grid around it)
        W.players[1].position = { x = 1240, y = 60, z = 0 }
        W.items[1] = { meleeToolWireTool = 1 }
        W.from(1, 'orp-power:holding', true)
        local o = os.clock()
        for _ = 1, 20 do W.from(1, 'orp-power:open', { x = 1240, y = 60, z = 0 }) end
        local openMs = (os.clock() - o) * 1000 / 20
        local c = os.clock()
        local W2 = newWorld(W.kvp, town, mode.cfg)
        local startMs = (os.clock() - c) * 1000
        local open = 0 for k in pairs(W2.open) do open = open + 1 end
        print(('BENCH %-21s 300 lamps, 20 players: first walk %6.1f ms (%5.0f kB), taken over %3d, GetPowerWires %2d; same walk again %5.2f ms (%4.0f kB) = %.3f ms a sweep; kvp %6d B; ensure %5.1f ms, %3d held open; panel open %.2f ms'):format(
            mode.name, walkMs, walkKb, taken, W.calls.wires, idleMs, idleKb, idleMs / 51, bytes, startMs, open, openMs))
    end
end

print(('%d passed, %d failed'):format(passes, failures))
os.exit(failures == 0 and 0 or 1)
