-- Runs orp-jobs' server script against stub natives and a fake orp-core.
-- usage: luajit tests/stub_run.lua <path to resources/[orp]/orp-jobs>   (LuaJIT or Lua 5.1: uses setfenv)
local dir = assert(arg[1], 'usage: luajit tests/stub_run.lua <orp-jobs folder>')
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

-- opts.truck: keep the config's work truck (the vehicles live in W.vehicles by entity id)
local function newWorld(store, before, opts)
    opts = opts or {}
    local W = { kvp = store or {}, pdata = {}, players = {}, chars = {}, jobs = {}, onDuty = {}, bank = {}, society = {}, items = {},
        inZone = {}, notes = {}, chat = {}, cmds = {}, events = {}, exports = {}, pendingTakes = {}, menus = {}, vehicles = {}, nextEntity = 500 }
    local S = { pairs = pairs, ipairs = ipairs, next = next, type = type, tostring = tostring, tonumber = tonumber, string = string,
        table = table, os = os, pcall = pcall, error = error, print = function() end, select = select, rawget = rawget }
    S.math = setmetatable({ random = function(n) return 1 end }, { __index = math })
    S._G = S
    local function idOf(p) if type(p) == 'number' then return W.chars[p] end return p end
    S.GetResourceKvp = function(k) return deepcopy(W.kvp[k]) end
    S.SetResourceKvp = function(k, v) W.kvp[k] = deepcopy(v) end
    S.DeleteResourceKvp = function(k) W.kvp[k] = nil end
    S.UpdateResourceKvp = function(k, fn) W.kvp[k] = deepcopy(fn(deepcopy(W.kvp[k]))) return deepcopy(W.kvp[k]) end
    S.GetPlayerData = function(p, k) return deepcopy((W.pdata[idOf(p)] or {})[k]) end
    S.SetPlayerData = function(p, k, v) local id = idOf(p) W.pdata[id] = W.pdata[id] or {} W.pdata[id][k] = deepcopy(v) end
    S.DeletePlayerData = function(p, k) local id = idOf(p) if W.pdata[id] then W.pdata[id][k] = nil end end
    S.GetPlayerCharacterId = function(src) return W.chars[src] end
    S.GetPlayer = function(src) local p = W.players[src] return p and deepcopy(p) or nil end
    S.IsPlayerInZone = function(src, zone) return W.inZone[src] == zone end
    S.AddZone = function() end
    S.Notify = function(src, text, opts) W.notes[#W.notes + 1] = { src = src, text = text, type = opts and opts.type } end
    S.SendChatMessage = function(src, text) W.chat[#W.chat + 1] = { src = src, text = text } end
    S.RegisterCommand = function(name, fn) W.cmds[name] = fn end
    S.AddEventHandler = function(name, fn) W.events[name] = W.events[name] or {}; table.insert(W.events[name], fn) end
    S.TriggerEvent = function() end
    S.SetTimeout = function(_, fn) fn() end
    S.GetCurrentResourceName = function() return 'orp-jobs' end
    S.GiveItem = function(src, item, count)
        W.items[src] = W.items[src] or {}
        W.items[src][item] = (W.items[src][item] or 0) + (count or 1)
        return true
    end
    -- the game answers later: the test decides when
    S.TakeItem = function(src, item, count, cb)
        W.pendingTakes[#W.pendingTakes + 1] = function()
            local have = (W.items[src] or {})[item] or 0
            if have < count then return cb(false, 'not enough ' .. item) end
            W.items[src][item] = have - count
            cb(true, count)
        end
    end
    local core = {
        GetOnlinePlayers = function() local t = {} for src, id in pairs(W.chars) do t[#t + 1] = { source = src, id = id } end return t end,
        GetCharacter = function(_, p) local id = idOf(p) return id and W.jobs[id] and { name = 'Char ' .. id } or nil end,
        GetJob = function(_, p) return { name = W.jobs[idOf(p)] or 'unemployed' } end,
        IsOnDuty = function(_, p) return W.onDuty[idOf(p)] == true end,
        AddMoney = function(_, p, acc, n) local id = idOf(p) W.bank[id] = (W.bank[id] or 0) + n return true end,
        AddSocietyMoney = function(_, job, n) W.society[job] = (W.society[job] or 0) + n return true end,
        RemoveSocietyMoney = function(_, job, n)
            if (W.society[job] or 0) < n then return false, 'not enough money in the society' end
            W.society[job] = W.society[job] - n
            return true
        end,
        GetPlayersWithJob = function() return {} end,
        GetJobs = function() return { trucker = {}, mechanic = {} } end,
    }
    S.exports = setmetatable({}, {
        __index = function(_, res)
            if res == 'orp-core' then return core end
            if res == 'orp-target' then return { OpenMenu = function(_, src, m) W.menus[#W.menus + 1] = m return true end } end
            error('no running resource ' .. tostring(res))
        end,
        __call = function(_, name, fn) W.exports[name] = fn end,
    })
    S.SpawnVehicle = function(item, pos, rot, o)
        W.nextEntity = W.nextEntity + 1
        W.vehicles[W.nextEntity] = { item = item, pos = deepcopy(pos), owner = o and o.owner, plate = o and o.plate, passengers = {} }
        return W.nextEntity
    end
    S.GetVehicle = function(eid) local v = W.vehicles[eid] return v and deepcopy(v) or nil end
    S.DeleteVehicle = function(eid) local had = W.vehicles[eid] ~= nil W.vehicles[eid] = nil return had end
    local cfgEnv = {}
    local cf = assert(loadfile(dir .. '/config.default.lua'))
    setfenv(cf, cfgEnv); cf()
    if not opts.truck then cfgEnv.Config.Deliveries.Truck = nil end
    if opts.truckItem then cfgEnv.Config.Deliveries.Truck.item = opts.truckItem end
    W.printed = {}
    S.print = function(line) W.printed[#W.printed + 1] = tostring(line) end
    S.Config = cfgEnv.Config
    local f = assert(loadfile(dir .. '/server/main.lua'))
    setfenv(f, S); f()
    function W.join(src, id, job) W.players[src] = { source = src, position = { x = -1501, y = 81, z = 1876 } } W.chars[src] = id W.jobs[id] = job end
    -- orp-core on a character switch: the old character is unloaded, the player plays the new one
    function W.switch(src, id, job)
        local old = W.chars[src]
        for _, fn in ipairs(W.events['orp:playerUnloaded'] or {}) do fn(src, old) end
        W.chars[src] = id
        W.jobs[id] = job
        for _, fn in ipairs(W.events['orp:playerLoaded'] or {}) do fn(src, { id = id }, false) end
    end
    function W.trucks() local n = 0 for _ in pairs(W.vehicles) do n = n + 1 end return n end
    if before then before(W) end
    for _, fn in ipairs(W.events.onResourceStart or {}) do fn('orp-jobs', store ~= nil) end

    function W.cmd(src, name, ...) W.cmds[name](src, { ... }) end
    function W.answerTakes() local list = W.pendingTakes W.pendingTakes = {} for _, fn in ipairs(list) do fn() end end
    function W.clock(sec) os.time = function() return sec end end
    function W.noted(src, pat, kind)
        for _, n in ipairs(W.notes) do
            if n.src == src and n.text:find(pat, 1, true) and (kind == nil or n.type == kind) then return true end
        end
        return false
    end
    function W.stop() for _, fn in ipairs(W.events.onResourceStop or {}) do fn('orp-jobs') end end
    W.clock(100000)
    return W
end

local firstDest = 'jobs_dest_factory'

-- 1. a delivery: start at the depot, hand in at the destination, paid once
do
    local W = newWorld()
    W.join(1, '1001', 'trucker')
    W.inZone[1] = 'jobs_depot'
    W.cmd(1, 'startdelivery')
    check(W.items[1].orpCargoCrate == 3 and W.noted(1, 'Route: 3 cargo crates', 'success'), 'start: crates and a notification')
    W.clock(100000 + 900)
    W.inZone[1] = firstDest
    W.cmd(1, 'deliver')
    W.answerTakes()
    check((W.bank['1001'] or 0) > 0 and W.noted(1, 'Delivered.', 'success'), 'deliver: paid into the bank')
end

-- 2. two presses while the game takes the crates pay once, even with crates to spare
do
    local W = newWorld()
    W.join(1, '1001', 'trucker')
    W.inZone[1] = 'jobs_depot'
    W.cmd(1, 'startdelivery')
    W.items[1].orpCargoCrate = 6
    W.clock(100000 + 900)
    W.inZone[1] = firstDest
    W.cmd(1, 'deliver')
    W.cmd(1, 'deliver')
    check(#W.pendingTakes == 1, 'double press: one hand-in at a time')
    W.answerTakes()
    local paid = W.bank['1001']
    W.cmd(1, 'deliver')
    W.answerTakes()
    check(W.bank['1001'] == paid and W.items[1].orpCargoCrate == 3, 'double press: paid once, the spare crates stay')
end

-- 3. an expired route no longer blocks a new one; the cooldown says how long
do
    local W = newWorld()
    W.join(1, '1001', 'trucker')
    W.inZone[1] = 'jobs_depot'
    W.cmd(1, 'startdelivery')
    W.clock(100000 + 30)
    W.cmd(1, 'startdelivery')
    check(W.noted(1, 'already have a route', 'error'), 'route: one at a time')
    W.clock(100000 + 5 * 3600)
    W.cmd(1, 'route')
    check(W.noted(1, 'Too late for', 'error'), 'route: says when it is too late')
    W.cmd(1, 'startdelivery')
    check(W.noted(1, 'Route: 3 cargo crates', 'success') and W.exports.GetActiveRoute(1).startedAt == 100000 + 5 * 3600, 'route: an expired route makes way for a new one')
    W.cmd(1, 'canceldelivery')
    W.cmd(1, 'startdelivery')
    check(W.noted(1, 'the next route is ready in 2 min', 'error'), 'cooldown: says how long')
end

-- 4. a route survives an ensure, not a cancel during the hand-in
do
    local W = newWorld()
    W.join(1, '1001', 'trucker')
    W.inZone[1] = 'jobs_depot'
    W.cmd(1, 'startdelivery')
    W.stop()
    local W2 = newWorld(W.kvp, function(w) w.join(1, '1001', 'trucker') end)
    W2.clock(100000)
    check(W2.exports.GetActiveRoute(1) ~= nil, 'ensure: the route is kept')
    W2.items[1] = { orpCargoCrate = 3 }
    W2.clock(100000 + 900)
    W2.inZone[1] = firstDest
    W2.cmd(1, 'deliver')
    W2.cmd(1, 'canceldelivery')
    check(W2.noted(1, 'being handed in', 'error'), 'cancel: not while the crates are handed in')
    W2.answerTakes()
    check((W2.bank['1001'] or 0) > 0, 'ensure: the kept route pays')
end

-- 5. lockers: on duty only, paid by the job, a cooldown that says how long
do
    local W = newWorld()
    W.join(2, '2001', 'mechanic')
    W.society.mechanic = 1000
    W.inZone[2] = 'jobs_locker_garage'
    W.cmd(2, 'locker', '1')
    check(W.noted(2, 'only for mechanic on duty', 'error'), 'locker: only on duty')
    W.onDuty['2001'] = true
    W.cmd(2, 'locker', '1')
    check(W.items[2].resourceRepairKit == 5 and W.society.mechanic == 850, 'locker: items given, the job account pays')
    W.cmd(2, 'locker', '1')
    check(W.noted(2, 'the locker is yours again in 10 min', 'error'), 'locker: the cooldown says how long')
    W.cmd(2, 'locker')
    check(#W.menus == 1 and #W.menus[1].items == 2, 'locker: the menu lists the supplies')
end

-- 6. the work truck is a vehicle item the game has (orp-items holds the game's own item list)
do
    local cfgEnv = {}
    local cf = assert(loadfile(dir .. '/config.default.lua'))
    setfenv(cf, cfgEnv); cf()
    local item = cfgEnv.Config.Deliveries.Truck and cfgEnv.Config.Deliveries.Truck.item
    local fh = io.open(dir .. '/../orp-items/content/items/vehicle.lua', 'r')
    if fh then
        local src = fh:read('*a')
        fh:close()
        check(item ~= nil and src:find("Item('" .. item .. "'", 1, true) ~= nil, 'truck: ' .. tostring(item) .. ' is a game item')
    else
        print('SKIP truck: orp-items not next to this resource')
    end
end

-- 7. the work truck and the route end with the shift: a character switch takes them away as leaving does; a truck
--    with someone in it goes once they step out
do
    local W = newWorld(nil, nil, { truck = true })
    W.join(1, '1001', 'trucker')
    W.inZone[1] = 'jobs_depot'
    W.cmd(1, 'startdelivery')
    local eid = next(W.vehicles)
    check(eid ~= nil and W.noted(1, 'Your work truck is next to you', 'info'), 'truck: given with the first route')
    W.switch(1, '1001#2', 'unemployed')
    check(W.trucks() == 0, 'switch: the old character\'s work truck is gone')
    check(W.exports.GetActiveRoute('1001') == nil, 'switch: the old character\'s route has ended')
    W.switch(1, '1001', 'trucker')
    W.clock(100000 + 3600)
    W.cmd(1, 'startdelivery')
    local eid2 = next(W.vehicles)
    check(eid2 ~= nil and eid2 ~= eid, 'truck: a new one with the next route')
    W.vehicles[eid2].driver = 7                                   -- someone sits in it
    W.switch(1, '1001#2', 'unemployed')
    check(W.vehicles[eid2] ~= nil, 'switch: a truck with someone in it waits')
    W.vehicles[eid2].driver = nil
    for _, fn in ipairs(W.events.vehicleExited or {}) do fn({ source = 7 }, { entityId = eid2 }) end
    check(W.trucks() == 0, 'switch: it goes once they step out')
    W.switch(1, '1001', 'trucker')
    W.clock(100000 + 7200)
    W.cmd(1, 'startdelivery')
    for _, fn in ipairs(W.events.playerDropped or {}) do fn({ source = 1 }) end
    check(W.trucks() == 0 and W.exports.GetActiveRoute('1001') == nil, 'leave: the truck and the route go as before')
end

-- 8. a config.lua with the old truck name (no item of this game version) gets the right one, with one line in the log;
--    another name stays
do
    local W = newWorld(nil, nil, { truck = true, truckItem = 'vehicle4x4TruckPlaceable' })
    W.join(1, '1001', 'trucker')
    W.inZone[1] = 'jobs_depot'
    W.cmd(1, 'startdelivery')
    local eid = next(W.vehicles)
    check(eid ~= nil and W.vehicles[eid].item == 'vehicleTruck4x4Placeable', 'old truck name: the right truck appears')
    local told = 0
    for _, line in ipairs(W.printed) do if line:find('vehicle4x4TruckPlaceable', 1, true) then told = told + 1 end end
    check(told == 1, 'old truck name: the server log says so once')
    local W2 = newWorld(nil, nil, { truck = true, truckItem = 'vehicleMinibikePlaceable' })
    W2.join(1, '1001', 'trucker')
    W2.inZone[1] = 'jobs_depot'
    W2.cmd(1, 'startdelivery')
    local eid2 = next(W2.vehicles)
    local logged = false
    for _, line in ipairs(W2.printed) do if line:find('Truck.item', 1, true) then logged = true end end
    check(eid2 ~= nil and W2.vehicles[eid2].item == 'vehicleMinibikePlaceable' and not logged, 'old truck name: another truck stays, nothing in the log')
end

print(('%d passed, %d failed'):format(passes, failures))
os.exit(failures == 0 and 0 or 1)
