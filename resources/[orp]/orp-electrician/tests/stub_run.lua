-- Runs orp-electrician's server scripts (and its client script) against stub natives and fake orp-core, orp-billing,
-- orp-housing and orp-power: crafting, repairs, refuelling, work orders, claims, the tablet and restarts.
-- usage: luajit tests/stub_run.lua <path to resources/[orp]/orp-electrician>   (LuaJIT or Lua 5.1: uses setfenv)
local dir = assert(arg[1], 'usage: luajit tests/stub_run.lua <orp-electrician folder>')
local passes, failures = 0, 0
local function check(ok, what)
    if ok then passes = passes + 1; print('PASS ' .. what) else failures = failures + 1; print('FAIL ' .. what) end
end
local function test(name, fn)
    local ok, err = pcall(fn)
    if not ok then check(false, name .. ' (error: ' .. tostring(err) .. ')') end
end

local function deepcopy(v)
    if type(v) ~= 'table' then return v end
    local o = {}
    for k, x in pairs(v) do o[deepcopy(k)] = deepcopy(x) end
    return o
end

-- KVP and player data are stored as JSON: a list stays a list, any other table gets string keys.
local function jsonish(v)
    if type(v) ~= 'table' then return v end
    local count = 0
    for _ in pairs(v) do count = count + 1 end
    local o = {}
    if count == #v then
        for i = 1, #v do o[i] = jsonish(v[i]) end
    else
        for k, x in pairs(v) do o[tostring(k)] = jsonish(x) end
    end
    return o
end

local SERVER_FILES = { 'state', 'grid', 'faults', 'workshop', 'customers', 'main' }
local ELI, CARA, ED = '76561100000000001', '76561100000000002', '76561100000000003'
local AT_WORKSHOP = { x = -1472, y = 82, z = 1796 }
local AT_PLANT = { x = -1460, y = 82, z = 1785 }
local AT_SUBSTATION = { x = -1620, y = 82, z = 1765 }

-- shared = what outlives a restart of the resource: kvp, player data, items, money, who is online
local function newWorld(shared, opts)
    opts = opts or {}
    shared = shared or { kvp = {}, pdata = {}, items = {}, money = {}, society = {}, players = {}, chars = {}, jobs = {}, duty = {} }
    local W = { shared = shared, kvp = shared.kvp, pdata = shared.pdata, items = shared.items, money = shared.money, society = shared.society,
        players = shared.players, chars = shared.chars, jobs = shared.jobs, duty = shared.duty,
        notes = {}, sent = {}, net = {}, cmds = {}, events = {}, exports = {}, blips = {}, interactions = {}, timers = {},
        takes = {}, invQueue = {}, bills = {}, staff = {}, started = { ['orp-billing'] = true, ['orp-map'] = true, ['orp-power'] = true },
        props = {}, residents = {}, powerCut = {}, nodes = {}, consumers = {}, menus = {}, now = 1000000 }
    local S = { pairs = pairs, ipairs = ipairs, next = next, type = type, tostring = tostring, tonumber = tonumber, string = string,
        table = table, pcall = pcall, error = error, print = function() end, select = select, rawget = rawget, unpack = unpack,
        setmetatable = setmetatable, getmetatable = getmetatable }
    S.math = setmetatable({ random = function(a, b) if a then return a end return 0.99 end }, { __index = math })
    S.os = { time = function() return W.now end, date = os.date, clock = os.clock }
    S._G = S
    local function idOf(p) if type(p) == 'number' then return W.chars[p] end return p end

    S.GetCurrentResourceName = function() return 'orp-electrician' end
    S.GetResourceKvp = function(k) return deepcopy(W.kvp[k]) end
    S.SetResourceKvp = function(k, v) W.kvp[k] = jsonish(v) end
    S.DeleteResourceKvp = function(k) W.kvp[k] = nil end
    S.GetPlayerData = function(p, k) return deepcopy((W.pdata[idOf(p)] or {})[k]) end
    S.SetPlayerData = function(p, k, v) local id = idOf(p) W.pdata[id] = W.pdata[id] or {} W.pdata[id][k] = jsonish(v) end
    S.DeletePlayerData = function(p, k) local id = idOf(p) if W.pdata[id] then W.pdata[id][k] = nil end end
    S.UpdatePlayerData = function(p, k, fn)
        local id = assert(idOf(p), 'no such player')
        W.pdata[id] = W.pdata[id] or {}
        W.pdata[id][k] = jsonish(fn(deepcopy(W.pdata[id][k])))
        return deepcopy(W.pdata[id][k])
    end
    S.GetPlayerCharacterId = function(src) return W.chars[src] end
    S.GetPlayerSteamId = function(src) return W.chars[src] and ('Steam_' .. W.chars[src]) or nil end
    S.GetPlayer = function(src) local p = W.players[src] return p and deepcopy(p) or nil end
    S.GetPlayers = function() local t = {} for s in pairs(W.players) do t[#t + 1] = s end return t end
    S.IsPlayerAceAllowed = function(src) return W.staff[src] == true end
    S.GetResourceState = function(name) return W.started[name] and 'started' or 'stopped' end
    S.Notify = function(src, text, o) if #tostring(text) > 200 then error('Notify: text longer than 200 characters') end W.notes[#W.notes + 1] = { src = src, text = text, type = o and o.type } end
    S.SendChatMessage = function(src, text) W.notes[#W.notes + 1] = { src = src, text = text, type = 'chat' } end
    S.RegisterCommand = function(name, fn) W.cmds[name] = fn end
    S.RegisterNetEvent = function(name, o, fn) if type(o) == 'function' then fn = o end W.net[name] = fn end
    S.AddEventHandler = function(name, fn) W.events[name] = W.events[name] or {}; table.insert(W.events[name], fn) end
    S.TriggerEvent = function() end
    S.TriggerClientEvent = function(name, src, ...) W.sent[#W.sent + 1] = { name = name, src = src, args = deepcopy({ ... }) } end
    S.SetTimeout = function(ms, fn) W.timers[#W.timers + 1] = fn end
    S.CreateThread = function(fn) W.thread = coroutine.create(fn) end
    S.Wait = function(ms) coroutine.yield(ms) end
    S.AddInteraction = function(id, o) W.interactions[id] = o end
    S.RemoveInteraction = function(id) W.interactions[id] = nil end
    S.AddBlip = function(id, o) W.blips[id] = o end
    S.RemoveBlip = function(id) W.blips[id] = nil end

    -- items: the game answers TakeItem later, the test decides when
    local function bag(src) W.items[src] = W.items[src] or {} return W.items[src] end
    S.GiveItem = function(src, item, count)
        if not W.players[src] then return false, 'no player' end
        bag(src)[item] = (bag(src)[item] or 0) + (count or 1)
        return true
    end
    S.TakeItem = function(src, item, count, cb)
        W.takes[#W.takes + 1] = function()
            if not W.players[src] then return cb(false, 'the player left') end
            local have = bag(src)[item] or 0
            if have < count then return cb(false, 'not enough ' .. item) end
            bag(src)[item] = have - count
            cb(true, count)
        end
    end
    S.GetInventory = function(src, cb)
        local function answer()
            local list = {}
            for name, n in pairs(W.items[src] or {}) do if n > 0 then list[#list + 1] = { name = name, count = n } end end
            cb(list, 'game')
        end
        if W.asyncInv then W.invQueue[#W.invQueue + 1] = answer else answer() end
    end

    -- power grid (only used when W.powerMode is 'day8')
    S.GetPowerMode = function() return opts.powerMode or 'off' end
    S.AddPowerNode = function() return true end
    S.LinkPower = function() return true end
    S.UnlinkPower = function() return true end
    S.GetPowerNode = function() return { powered = true, on = true } end
    S.GetPowerPart = function() return { demand = 0, served = 0, output = 0 } end
    S.SetPowerSwitch = function() return true end
    S.ResetPowerWire = function() return true end
    S.SetPowerNode = function() return true end
    S.SetPowerTimer = function() return true end
    S.RegisterWireClass = function() return true end
    S.GetPowerNodesNear = function() return deepcopy(W.nodes) end
    S.SetConsumerEnabled = function(pos, on) W.consumers[#W.consumers + 1] = { x = pos.x, y = pos.y, z = pos.z, on = on } end
    S.GetMeterWatts = function() return 0 end
    S.GetEnergyUsed = function() return 0 end

    local core = {
        GetJob = function(_, p)
            local j = W.jobs[idOf(p)]
            if not j then return { name = 'unemployed', grade = 0, label = 'Unemployed', gradeLabel = 'Unemployed' } end
            return { name = j.name, grade = j.grade or 0, boss = j.boss == true, label = 'Electrician', gradeLabel = 'Grade ' .. tostring(j.grade or 0) }
        end,
        IsOnDuty = function(_, p) return W.duty[idOf(p)] == true end,
        SetDuty = function(_, p, on) W.duty[idOf(p)] = on and true or nil return true end,
        GetOnlinePlayers = function()
            local t = {}
            for src, id in pairs(W.chars) do if W.players[src] then t[#t + 1] = { source = src, id = id, name = W.players[src].name } end end
            return t
        end,
        GetCharacter = function(_, p) local id = idOf(p) return id and W.money[id] and { name = 'Char ' .. id:sub(-1) } or nil end,
        AddMoney = function(_, p, acc, n)
            local id = idOf(p)
            if type(n) ~= 'number' or n ~= n or n <= 0 or n ~= math.floor(n) or n > 1000000000 then return false, 'bad amount' end
            W.money[id] = W.money[id] or { cash = 0, bank = 0 }
            W.money[id][acc] = (W.money[id][acc] or 0) + n
            return true
        end,
        RemoveMoney = function(_, p, acc, n)
            local id = idOf(p)
            if type(n) ~= 'number' or n ~= n or n <= 0 or n ~= math.floor(n) or n > 1000000000 then return false, 'bad amount' end
            local m = W.money[id]
            if not m or (m[acc] or 0) < n then return false, 'not enough money' end
            m[acc] = m[acc] - n
            return true
        end,
        AddSocietyMoney = function(_, job, n) W.society[job] = (W.society[job] or 0) + n return true end,
    }
    local billing = {
        SendBill = function(_, sender, target, amount, reason)
            local s, t = idOf(sender), idOf(target)
            if s == t then return false, 'not yourself' end
            if not W.jobs[s] or W.jobs[s].name ~= 'electrician' then return false, 'your job cannot send invoices' end
            if not W.duty[s] then return false, 'only on duty' end
            if type(amount) ~= 'number' or amount <= 0 or amount ~= math.floor(amount) then return false, 'amount must be a whole number above 0' end
            if amount > 15000 then return false, 'at most $15000 per invoice' end
            W.bills[#W.bills + 1] = { from = s, to = t, amount = amount, reason = reason }
            return true, #W.bills
        end,
    }
    local housing = {
        GetProperties = function() return deepcopy(W.props) end,
        GetResidents = function(_, propId) return deepcopy(W.residents[propId] or {}) end,
    }
    local power = { ReadMeter = function(_, propId) return { kwh = 0, arrears = 0, cut = W.powerCut[propId] == true } end }
    local target = { OpenMenu = function(_, src, m) W.menus[#W.menus + 1] = { src = src, menu = m } return true end }
    local logs = { Log = function() end }
    S.exports = setmetatable({}, {
        __index = function(_, res)
            if res == 'orp-core' then return core end
            if res == 'orp-billing' and W.started['orp-billing'] then return billing end
            if res == 'orp-housing' then return housing end
            if res == 'orp-power' and W.started['orp-power'] then return power end
            if res == 'orp-target' then return target end
            if res == 'orp-logs' then return logs end
            error('no running resource ' .. tostring(res))
        end,
        __call = function(_, name, fn) W.exports[name] = fn end,
    })

    local cfgEnv = {}
    local cf = assert(loadfile(dir .. '/config.default.lua'))
    setfenv(cf, cfgEnv); cf()
    cfgEnv.Config.Faults.Enabled = false
    S.Config = cfgEnv.Config
    for _, name in ipairs(SERVER_FILES) do
        local f = assert(loadfile(dir .. '/server/' .. name .. '.lua'))
        setfenv(f, S); f()
    end
    W.S = S

    local function resume()
        local ok, err = coroutine.resume(W.thread)
        if not ok then check(false, 'main thread: ' .. tostring(err)) end
    end
    -- the main thread: first the short wait, then loading and the grid, then one step per 5 s tick
    function W.boot(partial) resume() if not partial then resume() end end
    function W.tick(n) for _ = 1, n or 1 do resume() end end
    function W.join(src, id, o)
        o = o or {}
        W.players[src] = { source = src, name = o.name or ('Player ' .. src), position = deepcopy(o.pos or { x = 0, y = 0, z = 0 }) }
        W.chars[src] = id
        W.money[id] = W.money[id] or { cash = o.cash or 0, bank = o.bank or 0 }
        if o.job then W.jobs[id] = { name = o.job, grade = o.grade or 0, boss = o.boss } end
        if o.duty then W.duty[id] = true end
        if o.staff then W.staff[src] = true end
    end
    function W.leave(src)
        local p = W.players[src]
        W.players[src] = nil
        for _, fn in ipairs(W.events.playerDropped or {}) do fn(p, 'disconnect') end
        W.chars[src] = nil
    end
    function W.fire(name, ...) for _, fn in ipairs(W.events[name] or {}) do fn(...) end end
    function W.netFrom(src, name, ...) S.source = src; W.net[name](...); S.source = nil end
    function W.act(src, action, data) W.netFrom(src, 'orp-electrician:action', action, data) end
    function W.cmd(src, name, ...) W.cmds[name](src, { ... }) end
    function W.give(src, item, n) bag(src)[item] = (bag(src)[item] or 0) + n end
    function W.answerTakes() local list = W.takes W.takes = {} for _, fn in ipairs(list) do fn() end return #list end
    function W.runTimers() local list = W.timers W.timers = {} for _, fn in ipairs(list) do fn() end return #list end
    function W.answerInventory() local list = W.invQueue W.invQueue = {} for _, fn in ipairs(list) do fn() end end
    function W.flush() for _ = 1, 50 do if W.answerTakes() + W.runTimers() == 0 then return end end end
    function W.stop() for _, fn in ipairs(W.events.onResourceStop or {}) do fn('orp-electrician') end end
    function W.noted(src, pat, kind)
        for _, n in ipairs(W.notes) do
            if n.src == src and n.text:find(pat, 1, true) and (kind == nil or n.type == kind) then return true end
        end
        return false
    end
    function W.panels(src)
        local t = {}
        for _, s in ipairs(W.sent) do if s.name == 'orp-electrician:showPanel' and s.src == src then t[#t + 1] = s.args[1] end end
        return t
    end
    function W.bank(id) return (W.money[id] or {}).bank or 0 end
    return W
end

local function electrician(W, src, id, pos, grade) W.join(src, id, { job = 'electrician', grade = grade or 0, duty = true, pos = pos, bank = 1000 }) end
local function openOrders(W) local t = {} for _, o in ipairs(W.S.Electrician.getOpenWorkOrders()) do t[o.id] = o end return t end

-- 1. crafting takes the ingredients from the inventory; without them nothing is made
test('craft', function()
    local W = newWorld()
    electrician(W, 1, ELI, AT_WORKSHOP)
    W.boot()
    W.give(1, 'resourceForgedIron', 2); W.give(1, 'resourceMechanicalParts', 2); W.give(1, 'resourceDuctTape', 1)
    W.act(1, 'craft', { recipeId = 'wire_tool' })
    W.flush()
    check(W.items[1].meleeToolWireTool == 1 and W.items[1].resourceForgedIron == 0 and W.items[1].resourceDuctTape == 0,
        'craft: the ingredients are taken and the tool is made')
    W.act(1, 'craft', { recipeId = 'wire_tool' })
    W.flush()
    check(W.items[1].meleeToolWireTool == 1 and W.noted(1, 'Missing', 'error'), 'craft: without the ingredients nothing is made')
    check(W.items[1].resourceForgedIron == 0 and W.items[1].resourceMechanicalParts == 0, 'craft: a failed craft gives back what it took')
end)

-- 2. a second press while the game is still taking the ingredients does not start a second craft
test('craft double', function()
    local W = newWorld()
    electrician(W, 1, ELI, AT_WORKSHOP)
    W.boot()
    W.give(1, 'resourceForgedIron', 4); W.give(1, 'resourceMechanicalParts', 4); W.give(1, 'resourceDuctTape', 2)
    W.act(1, 'craft', { recipeId = 'wire_tool' })
    W.act(1, 'craft', { recipeId = 'wire_tool' })
    W.flush()
    check(W.items[1].meleeToolWireTool == 1 and W.items[1].resourceForgedIron == 2, 'craft: two presses make one tool')
end)

-- 3. a player who leaves (or the resource that stops) during a craft gets the result at the next spawn
test('craft leave', function()
    local W = newWorld()
    electrician(W, 1, ELI, AT_WORKSHOP)
    W.boot()
    W.give(1, 'resourceForgedIron', 2); W.give(1, 'resourceMechanicalParts', 2); W.give(1, 'resourceDuctTape', 1)
    W.act(1, 'craft', { recipeId = 'wire_tool' })
    for _ = 1, 3 do W.answerTakes() end
    W.leave(1)
    W.runTimers()
    W.join(5, ELI, { pos = AT_WORKSHOP })
    W.fire('playerSpawned', W.S.GetPlayer(5), 'JoinMultiplayer')
    check((W.items[5] or {}).meleeToolWireTool == 1, 'craft: left during the craft, the tool comes at the next spawn')
    W.items[5] = {}
    W.fire('playerSpawned', W.S.GetPlayer(5), 'Died')
    check((W.items[5] or {}).meleeToolWireTool == nil, 'craft: given once')

    local W1 = newWorld()
    electrician(W1, 1, ELI, AT_WORKSHOP)
    W1.boot()
    W1.give(1, 'resourceForgedIron', 2); W1.give(1, 'resourceMechanicalParts', 2); W1.give(1, 'resourceDuctTape', 1)
    W1.act(1, 'craft', { recipeId = 'wire_tool' })
    for _ = 1, 3 do W1.answerTakes() end
    W1.stop()
    local W2 = newWorld(W1.shared)
    W2.boot()
    local it = W2.items[1]
    check(it.meleeToolWireTool == 1 or (it.resourceForgedIron == 2 and it.resourceMechanicalParts == 2 and it.resourceDuctTape == 1),
        'craft: an ensure during the craft gives the tool or the ingredients back')
end)

-- 4. a repair takes the parts; without parts there is no repair and no pay
test('repair parts', function()
    local W = newWorld()
    electrician(W, 1, ELI, AT_SUBSTATION)
    W.boot()
    W.fire('powerBreakerTripped', AT_SUBSTATION)
    local f = W.S.Electrician.getActiveFaults()[1]
    check(f ~= nil and f.repairItem == 'resourceElectricParts', 'repair: a tripped substation makes a fault')
    W.act(1, 'repairFault', { faultId = f.id })
    W.flush()
    check(W.bank(ELI) == 1000 and #W.S.Electrician.getActiveFaults() == 1, 'repair: without the parts no repair and no pay')
    W.give(1, 'resourceElectricParts', 4)
    W.act(1, 'repairFault', { faultId = f.id })
    W.act(1, 'repairFault', { faultId = f.id })
    W.flush()
    check(W.items[1].resourceElectricParts == 2 and W.bank(ELI) == 1000 + f.reward and #W.S.Electrician.getActiveFaults() == 0,
        'repair: the parts are taken once and the reward paid once')
end)

-- 5. a fault claimed by an electrician who plays cannot be repaired by another; when the claimer leaves it can
test('repair claim', function()
    local W = newWorld()
    electrician(W, 1, ELI, AT_SUBSTATION)
    electrician(W, 3, ED, AT_SUBSTATION)
    W.boot()
    W.fire('powerBreakerTripped', AT_SUBSTATION)
    local f = W.S.Electrician.getActiveFaults()[1]
    W.act(1, 'claimFault', { faultId = f.id })
    W.give(3, 'resourceElectricParts', 2)
    W.act(3, 'repairFault', { faultId = f.id })
    W.flush()
    check(W.bank(ED) == 1000 and #W.S.Electrician.getActiveFaults() == 1 and W.noted(3, 'claimed', 'error'),
        'claim: another electrician cannot repair a claimed fault')
    W.leave(1)
    check(W.S.Electrician.getActiveFaults()[1].status == 'open', 'claim: released when the claimer leaves')
    W.act(3, 'repairFault', { faultId = f.id })
    W.flush()
    check(W.bank(ED) == 1000 + f.reward, 'claim: after the claimer left, another electrician repairs it')
end)

-- 6. refuelling the plant uses the gas cans first, money only without them; one delivery at a time
test('refuel', function()
    local W = newWorld()
    electrician(W, 1, ELI, AT_PLANT)
    W.boot()
    W.S.Electrician.plant.storedWh = 0
    W.give(1, 'ammoGasCan', 100)
    W.cmd(1, 'elecref')
    W.cmd(1, 'elecref')
    W.flush()
    check(W.items[1].ammoGasCan == 50 and W.bank(ELI) == 1000 + 180 and W.S.Electrician.plant.storedWh == 350000,
        'refuel: 50 gas cans, no money; a second press while unloading is refused')
    W.cmd(1, 'elecref')
    W.flush()
    W.cmd(1, 'elecref')
    W.flush()
    check(W.items[1].ammoGasCan == 0 and W.bank(ELI) == 1000 + 180 * 3 - 250 and W.S.Electrician.plant.storedWh == 1050000,
        'refuel: without gas cans the delivery is paid with money')
    -- 1050 + 350 kWh still fits in 1500; then a full delivery does not fit, so nothing is taken or paid
    W.give(1, 'ammoGasCan', 100)
    W.cmd(1, 'elecref')
    W.flush()
    local bank = W.bank(ELI)
    check(W.S.Electrician.plant.storedWh == 1400000 and W.items[1].ammoGasCan == 50, 'refuel: a delivery that fits is taken')
    W.cmd(1, 'elecref')
    W.flush()
    check(W.S.Electrician.plant.storedWh == 1400000 and W.items[1].ammoGasCan == 50 and W.bank(ELI) == bank,
        'refuel: a delivery that does not fit is refused before the cans are taken, and pays nothing')
    check(W.noted(1, 'The power plant is 93% full (1400 of 1500 kWh): a delivery of 350 kWh fits from 76% down.', 'error'),
        'refuel: the refusal says how full the plant is')
end)

-- 6b. grid notices name the tablet's key in use (F10 by default, F10 for an old F8, /elecpanel without a key)
test('tablet hint', function()
    local W = newWorld()
    electrician(W, 1, ELI, AT_PLANT)
    W.boot()
    W.S.Electrician.createFault({ kind = 'substation_fuse', pos = { x = 1, y = 2, z = 3 }, label = 'Test fault', district = 'Test' })
    check(W.noted(1, 'open the tablet (F10) for GPS', 'warning') and not W.noted(1, 'F8'), 'tablet: a grid alert names F10, not F8')
    W.S.Config.PanelKey = 'F8'
    check(W.S.Electrician.tabletHint() == 'the tablet (F10)', 'tablet: an old F8 in config.lua is named F10, as the client binds it')
    W.S.Config.PanelKey = ' K '
    check(W.S.Electrician.tabletHint() == 'the tablet (K)', 'tablet: another key is named as configured')
    W.S.Config.PanelKey = ''
    check(W.S.Electrician.tabletHint() == 'the tablet (/elecpanel)', 'tablet: without a key the notice names /elecpanel')
end)

-- 7. a work order bills the fee of the order, not what the client says; a citizen's fee is checked
test('order fee', function()
    local W = newWorld()
    electrician(W, 1, ELI, AT_WORKSHOP)
    W.join(2, CARA, { bank = 100000 })
    W.boot()
    W.act(2, 'createOrder', { type = 'install_panel', notes = 'Bank St 4', fee = 450 })
    local o = W.S.Electrician.getOpenWorkOrders()[1]
    check(o and o.fee == 450, 'order: created with the fee')
    W.act(1, 'claimOrder', { orderId = o.id })
    W.act(1, 'completeOrder', { orderId = o.id, amount = 99999 })
    check(W.bank(CARA) == 100000 and #W.bills == 1 and W.bills[1].amount == 450, 'order: the invoice is the order fee, not the client amount')
    for _, bad in ipairs({ 1e12, -5, 0 / 0, math.huge, 'lots' }) do
        W.act(2, 'createOrder', { type = 'install_panel', notes = 'x', fee = bad })
    end
    check(#W.S.Electrician.getOpenWorkOrders() == 0, 'order: a fee that is huge, negative, NaN or not a number is refused')
    local W2 = newWorld()
    W2.join(2, CARA, { bank = 100 })
    W2.boot()
    W2.act(2, 'createOrder', { type = { 'x' }, notes = 'x', fee = 300 })
    local o2 = W2.S.Electrician.getOpenWorkOrders()[1]
    check(o2 and o2.type == 'install_panel', 'order: an unknown type becomes the default type')
end)

-- 8. an electrician who completes their own order is not paid by the city
test('order own', function()
    local W = newWorld()
    electrician(W, 1, ELI, AT_WORKSHOP)
    W.boot()
    W.act(1, 'createOrder', { type = 'install_panel', notes = 'mine', fee = 15000 })
    local o = W.S.Electrician.getOpenWorkOrders()[1]
    W.act(1, 'claimOrder', { orderId = o.id })
    W.act(1, 'completeOrder', { orderId = o.id, amount = 15000 })
    check(W.bank(ELI) == 1000 and (W.society.electrician or 0) == 0, 'order: completing your own order pays nothing')
end)

-- 9. without orp-billing a customer pays the fee directly: the electrician and the society share it, nothing is added
test('order no billing', function()
    local W = newWorld()
    electrician(W, 1, ELI, AT_WORKSHOP)
    W.join(2, CARA, { bank = 5000 })
    W.started['orp-billing'] = false
    W.boot()
    W.act(2, 'createOrder', { type = 'install_panel', notes = 'x', fee = 1000 })
    local o = W.S.Electrician.getOpenWorkOrders()[1]
    W.act(1, 'completeOrder', { orderId = o.id })
    check(W.bank(CARA) == 4000 and (W.bank(ELI) - 1000) + (W.society.electrician or 0) == 1000,
        'order: what the customer paid is split, no money is made')
end)

-- 10. a claimed order is released when the claimer leaves
test('order claim', function()
    local W = newWorld()
    electrician(W, 1, ELI, AT_WORKSHOP)
    electrician(W, 3, ED, AT_WORKSHOP)
    W.join(2, CARA, { bank = 5000 })
    W.boot()
    W.act(2, 'createOrder', { type = 'install_panel', notes = 'x', fee = 400 })
    local id = W.S.Electrician.getOpenWorkOrders()[1].id
    W.act(1, 'claimOrder', { orderId = id })
    W.act(3, 'claimOrder', { orderId = id })
    check(openOrders(W)[id].claimedBy == ELI, 'order: a claim holds while the claimer plays')
    W.leave(1)
    W.act(3, 'claimOrder', { orderId = id })
    check(openOrders(W)[id].claimedBy == ED, 'order: after the claimer left another electrician can claim it')
end)

-- 11. orders survive a restart by id; finished orders are not kept on disk; nothing is lost when the resource stops early
test('order restart', function()
    local W = newWorld()
    electrician(W, 1, ELI, AT_WORKSHOP)
    W.join(2, CARA, { bank = 5000 })
    W.boot()
    for i = 1, 3 do W.act(2, 'createOrder', { type = 'install_panel', notes = 'n' .. i, fee = 300 }) end
    W.act(2, 'cancelOrder', { orderId = 2 })
    W.stop()
    local stored = 0
    for _ in pairs((W.kvp['orp_elec:workOrders'] or {}).items or {}) do stored = stored + 1 end
    check(stored == 2, 'restart: a cancelled order is not kept on disk')
    local W2 = newWorld(W.shared)
    W2.boot()
    W2.act(1, 'claimOrder', { orderId = 3 })
    check(openOrders(W2)[3] and openOrders(W2)[3].claimedBy == ELI, 'restart: an order is found by its id after a restart')
    W2.act(2, 'createOrder', { type = 'install_panel', notes = 'n4', fee = 300 })
    check(openOrders(W2)[4] ~= nil, 'restart: new orders get new ids')
    local W3 = newWorld(W.shared)
    W3.boot(true)
    W3.stop()
    local W4 = newWorld(W.shared)
    W4.boot()
    check(openOrders(W4)[3] ~= nil, 'restart: a stop right after the start does not wipe the orders')
end)

-- 12. billing a property needs orp-billing: the electrician cannot take money from a resident directly
test('bill property', function()
    local W = newWorld()
    electrician(W, 1, ELI, AT_WORKSHOP)
    W.join(2, CARA, { bank = 50000 })
    W.props = { { id = 'house1', label = 'House 1', point = { x = 0, y = 60, z = 0 } } }
    W.residents.house1 = { { id = CARA } }
    W.started['orp-billing'] = false
    W.boot()
    W.act(1, 'billCustomer', { propId = 'house1', amount = 40000, reason = 'wiring' })
    check(W.bank(CARA) == 50000 and W.bank(ELI) == 1000, 'bill: no direct charge without orp-billing')
    W.started['orp-billing'] = true
    W.act(1, 'billCustomer', { propId = 'house1', amount = 500, reason = 'wiring' })
    check(#W.bills == 1 and W.bills[1].amount == 500, 'bill: with orp-billing an invoice is sent')
end)

-- 13. the tablet: refreshes keep the page's tab, a closed tablet is not opened again, the faults list updates live
test('panel', function()
    local W = newWorld()
    electrician(W, 1, ELI, AT_WORKSHOP)
    electrician(W, 3, ED, AT_SUBSTATION)
    W.boot()
    W.cmd(1, 'elecpanel')
    local first = W.panels(1)[1]
    check(first and first.tab == 'grid' and not first.refresh, 'panel: opened on the grid tab')
    W.tick()
    local p = W.panels(1)
    check(#p == 2 and p[2].refresh == true, 'panel: the grid refresh is marked so the page keeps its tab')
    W.act(1, 'tab', { tab = 'workshop' })
    W.sent = {}
    W.tick()
    check(#W.panels(1) == 0, 'panel: no grid refresh while the page shows another tab')
    W.act(1, 'tab', { tab = 'grid' })
    W.asyncInv = true
    W.sent = {}
    W.tick()
    W.netFrom(1, 'orp-electrician:closePanel')
    W.answerInventory()
    check(#W.panels(1) == 0, 'panel: a refresh that arrives after closing does not open it again')
    W.asyncInv = false
    W.cmd(3, 'elecpanel', 'faults')
    W.sent = {}
    W.fire('powerBreakerTripped', AT_SUBSTATION)
    local live = W.panels(3)
    check(#live == 1 and live[1].refresh == true and live[1].live == true and #live[1].faults == 1, 'panel: a new fault reaches an open faults list')
    W.sent = {}
    W.act(1, 'tab', { tab = 'grid' })
    W.tick()
    check(#W.panels(1) == 0, 'panel: a closed tablet cannot be marked open by a tab message')
end)

-- 14. map blips use the configured icons
test('blips', function()
    local W = newWorld()
    W.boot()
    check(W.blips['orpe:plant'] and W.blips['orpe:plant'].icon == W.S.Config.PlantBlipSprite
        and W.blips['orpe:workshop'].icon == W.S.Config.WorkshopBlipSprite, 'blips: the configured icons are used')
end)

-- 15. GPS goes through orp-map; claims set it too
test('gps', function()
    local W = newWorld()
    electrician(W, 1, ELI, AT_SUBSTATION)
    W.boot()
    W.act(1, 'waypoint', { pos = { x = 10, y = 60, z = 20 }, label = 'Plant' })
    local wp
    for _, s in ipairs(W.sent) do if s.name == 'orp-electrician:waypoint' then wp = s end end
    check(wp and wp.args[1].x == 10 and wp.args[3] == true, 'gps: the client is told to use orp-map')
    W.started['orp-map'] = false
    W.act(1, 'waypoint', { pos = { x = 10, y = 60, z = 20 }, label = 'Plant' })
    check(W.noted(1, 'orp-map', 'error'), 'gps: without orp-map the player is told so')
end)

-- 16. the start does not switch on devices that orp-power cut off; a restore by an electrician neither
test('consumers', function()
    local W = newWorld(nil, { powerMode = 'day8' })
    electrician(W, 1, ELI, AT_WORKSHOP, 2)
    W.props = {
        { id = 'house1', label = 'House 1', shape = { min = { x = 0, y = 50, z = 0 }, max = { x = 10, y = 70, z = 10 } } },
    }
    W.nodes = { { kind = 'consumer', x = 5, y = 60, z = 5 } }
    W.powerCut.house1 = true
    W.boot()
    local switchedOn = false
    for _, c in ipairs(W.consumers) do if c.on then switchedOn = true end end
    check(not switchedOn, 'consumers: the start leaves devices that orp-power cut off alone')
    W.act(1, 'setShutoff', { propId = 'house1', cut = true })
    W.act(1, 'setShutoff', { propId = 'house1', cut = false })
    switchedOn = false
    for _, c in ipairs(W.consumers) do if c.on then switchedOn = true end end
    check(not switchedOn and W.consumers[#W.consumers].on == false, 'consumers: a restore keeps orp-power\'s cut-off')
    W.powerCut.house1 = nil
    W.act(1, 'setShutoff', { propId = 'house1', cut = true })
    W.act(1, 'setShutoff', { propId = 'house1', cut = false })
    check(W.consumers[#W.consumers].on == true, 'consumers: a restore switches the devices back on when orp-power has no cut-off')
end)

-- 16b. orp-power asks whether City Power holds a property off; a paid electricity bill then switches nothing back on
test('property off', function()
    local W = newWorld(nil, { powerMode = 'day8' })
    electrician(W, 1, ELI, AT_WORKSHOP, 2)
    W.props = {
        { id = 'house1', label = 'House 1', shape = { min = { x = 0, y = 50, z = 0 }, max = { x = 10, y = 70, z = 10 } } },
    }
    W.nodes = { { kind = 'consumer', x = 5, y = 60, z = 5 } }
    W.boot()
    check(W.exports.IsPropertyOff('house1') == false, 'property off: not while connected')
    W.act(1, 'setShutoff', { propId = 'house1', cut = true })
    check(W.exports.IsPropertyOff('house1') == true, 'property off: a service shutoff holds it off')
    W.act(1, 'setShutoff', { propId = 'house1', cut = false })
    check(W.exports.IsPropertyOff('house1') == false, 'property off: a restore lets go')
    W.act(1, 'setConnection', { propId = 'house1', connected = false })
    check(W.exports.IsPropertyOff('house1') == true, 'property off: a disconnected property is held off')
    check(W.exports.IsPropertyOff('nowhere') == false, 'property off: an unknown property is not')
    local W2 = newWorld(nil, { powerMode = 'off' })
    W2.boot()
    check(W2.exports.IsPropertyOff('house1') == false, 'property off: never without the grid (City Power switches nothing then)')
end)

-- 16c. a restore while orp-power has the property cut off waits for the bills; orp-power's reconnect lets it come on
test('reconnect', function()
    local W = newWorld(nil, { powerMode = 'day8' })
    electrician(W, 1, ELI, AT_WORKSHOP, 2)
    W.props = {
        { id = 'house1', label = 'House 1', shape = { min = { x = 0, y = 50, z = 0 }, max = { x = 10, y = 70, z = 10 } } },
    }
    W.nodes = { { kind = 'consumer', x = 5, y = 60, z = 5 } }
    W.boot()
    W.act(1, 'setShutoff', { propId = 'house1', cut = true })
    W.powerCut.house1 = true                                     -- then the bills are not paid
    W.act(1, 'setShutoff', { propId = 'house1', cut = false })
    check(W.consumers[#W.consumers].on == false, 'reconnect: a restore during the bill cut waits')
    W.powerCut.house1 = nil
    W.fire('orp-power:reconnected', 'house1')
    check(W.consumers[#W.consumers].on == true, 'reconnect: it comes on once orp-power reconnects the property')
    W.act(1, 'setShutoff', { propId = 'house1', cut = true })
    local calls = #W.consumers
    W.fire('orp-power:reconnected', 'house1')
    check(#W.consumers > calls and W.consumers[#W.consumers].on == false, 'reconnect: a property City Power shut off stays off')
end)

-- 17. the client: a key that is not reserved by Day8, a refresh never opens a closed tablet, GPS through orp-map.
-- RegisterKeyMapping throws on the keys Day8 reserves (F1, F8, Escape), or on every key with refuseAll; CreateThread
-- runs at once so the orp-target options are there to look at.
local function loadClient(panelKey, refuseAll)
    local C = { nui = {}, server = {}, net = {}, cmds = {}, keys = {}, events = {}, callbacks = {}, targets = {}, prints = {} }
    local S = { pairs = pairs, ipairs = ipairs, type = type, tostring = tostring, tonumber = tonumber, string = string, table = table,
        pcall = pcall, error = error, rawget = rawget, math = math, next = next }
    S._G = S
    S.print = function(line) C.prints[#C.prints + 1] = tostring(line) end
    local cfgEnv = {}
    local cf = assert(loadfile(dir .. '/config.default.lua'))
    setfenv(cf, cfgEnv); cf()
    S.Config = cfgEnv.Config
    if panelKey ~= nil then S.Config.PanelKey = panelKey end
    S.SetNuiFocus = function(f) C.focus = f end
    S.SendNUIMessage = function(m) C.nui[#C.nui + 1] = deepcopy(m) end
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
    S.GetCurrentResourceName = function() return 'orp-electrician' end
    S.exports = setmetatable({}, { __index = function(_, name)
        if name == 'orp-target' then
            return { AddBlockTarget = function(_, _, opt) C.targets[opt.label] = true end }
        end
        error('no resource')
    end })
    local f = assert(loadfile(dir .. '/client/main.lua'))
    setfenv(f, S)
    C.ok, C.err = pcall(f)
    C.S = S
    return C
end

local function menuOptions(C)
    return C.targets['Grid Monitor'] and C.targets['Inspect / Repair Grid'] and C.targets['Electrical Workshop'] and true or false
end

test('client', function()
    local C = loadClient()
    local S = C.S
    local ok = C.ok
    check(ok, 'client: the script loads with the default key')
    local cmd, key = next(C.keys)
    check(cmd ~= nil and key ~= 'F8' and C.cmds[cmd] ~= nil, 'client: the tablet key is bound to a client command')
    if cmd and C.cmds[cmd] then
        C.cmds[cmd](0, {})
        check(C.server[#C.server] and C.server[#C.server].name == 'orp-electrician:openPanel', 'client: the key asks the server to open the tablet')
    end
    C.net['orp-electrician:showPanel']({ tab = 'grid', refresh = true })
    check(#C.nui == 0 and not C.focus, 'client: a refresh does not open a closed tablet')
    C.net['orp-electrician:showPanel']({ tab = 'grid' })
    check(#C.nui == 1 and C.nui[1].action == 'show' and C.nui[1].key == S.Config.PanelKey and C.focus == true,
        'client: an open shows the page with the key that closes it')
    C.net['orp-electrician:waypoint']({ x = 10, y = 60, z = 20 }, 'Plant', true)
    local last = C.server[#C.server]
    check(last and last.name == 'orp-map:setWaypoint' and last.args[1] == 10 and last.args[2] == 20, 'client: GPS through orp-map')
end)

-- 17b. the old default F8 in a server's own config.lua, Esc in any spelling, or any key Day8 refuses: the tablet loses
-- at most its key (with one line in the log), never the menu options or the rest of the client
test('client keys', function()
    local C = loadClient()
    check(C.ok and menuOptions(C) and #C.prints == 0, 'client keys: the default key, the menu options and nothing in the log')
    local O = loadClient('F8')
    check(O.ok and O.keys['+orp_elecpanel'] == 'F10', 'client keys: an old config.lua with F8 gets F10')
    check(menuOptions(O), 'client keys: with F8 in config.lua Grid Monitor, Inspect / Repair Grid and Electrical Workshop appear')
    check(#O.prints == 1 and O.prints[1]:find('F8', 1, true) ~= nil, 'client keys: F8 leaves one clear log line')
    check(O.net['orp-electrician:waypoint'] ~= nil and O.events['orp-electrician:close'] ~= nil, 'client keys: the events after the key are there')
    local E = loadClient(' esc ')
    check(E.ok and E.keys['+orp_elecpanel'] == 'F10', 'client keys: Esc in any spelling is not bound')
    local R = loadClient(nil, true)
    check(R.ok and next(R.keys) == nil and menuOptions(R), 'client keys: a key Day8 refuses costs only the key')
    check(#R.prints == 1 and R.prints[1]:find('refused', 1, true) ~= nil and R.prints[1]:find('/elecpanel', 1, true) ~= nil,
        'client keys: a refused key leaves one log line naming /elecpanel')
    R.net['orp-electrician:showPanel']({ tab = 'grid' })
    check(R.nui[1] and R.nui[1].action == 'show' and R.nui[1].key == nil, 'client keys: without a key the page closes on Escape only')
end)

-- 18. the page: lists that arrive as {} work, it closes on its key and keeps its tab on a refresh
test('page', function()
    local fh = assert(io.open(dir .. '/html/app.js', 'r'))
    local page = fh:read('*a')
    fh:close()
    check(page:find('list(state.faults)', 1, true) ~= nil and page:find('list(state.workOrders)', 1, true) ~= nil
        and page:find('list(r.ingredients)', 1, true) ~= nil and page:find('state.faults || []', 1, true) == nil,
        'page: server lists are read as lists also when they arrive as {}')
    check(page:find('closeKey', 1, true) ~= nil, 'page: closes on the key that opened it')
    check(page:find('msg.refresh', 1, true) ~= nil and page:find("sendAction('tab'", 1, true) ~= nil, 'page: keeps its tab and tells the server')
end)

print(('%d passed, %d failed'):format(passes, failures))
os.exit(failures == 0 and 0 or 1)
