local RES = GetCurrentResourceName()

Railways = {
    depots = {},
    fleet = {},
    activeTrains = {},
    trainLastPos = {},
    contracts = {},
    driverRoutes = {},
    driverCooldown = {},
    stationMarkers = {},
    stationByMarker = {},
    barriers = {},
    nextFleetId = 1,
    nextContractId = 1,
    dirty = {},
    panelOpen = {},
    alertCooldown = {},
}

-- Wear belongs to a locomotive, not to a train number: trains join, split and get other numbers, a car's id stays.
-- trainCondition[train] reads the worst locomotive of the train and writes to all of them.
Railways.carCondition = {}

local function locosOf(trainId)
    local live = GetTrain(tonumber(trainId) or -1)
    local out = {}
    for _, c in ipairs(live and live.cars or {}) do
        if c.loco and c.id then out[#out + 1] = c.id end
    end
    return out
end

Railways.trainCondition = setmetatable({}, {
    __index = function(_, trainId)
        local worst = nil
        for _, id in ipairs(locosOf(trainId)) do
            local v = Railways.carCondition[id]
            if v and (not worst or v < worst) then worst = v end
        end
        return worst
    end,
    __newindex = function(_, trainId, value)
        for _, id in ipairs(locosOf(trainId)) do Railways.carCondition[id] = value end
    end,
})

function Railways.core()
    local ok, c = pcall(function() return exports['orp-core'] end)
    return ok and c or nil
end

function Railways.d8()
    local ok, d = pcall(function() return exports['d8-rails'] end)
    return ok and d or nil
end

function Railways.d8Call(fn, ...)
    local d = Railways.d8()
    if not d then return nil, 'd8-rails unavailable' end
    local args = { ... }
    local ok, a, b, c = pcall(function()
        return d[fn](d, table.unpack(args))
    end)
    if not ok then return nil, tostring(a) end
    return a, b, c
end

-- The cars of a train with what d8-rails knows of them (meta.orpFleetId: the fleet unit they belong to).
function Railways.trainCars(trainId)
    local cars = Railways.d8Call('GetTrainCars', trainId)
    return type(cars) == 'table' and cars or {}
end

-- Where the cars of the fleet are now: unit id -> { train = the train with its locomotive, cars = { { id, train, ... } } }.
function Railways.fleetOnTrack()
    local out = {}
    for _, tid in ipairs(GetTrains() or {}) do
        for _, c in ipairs(Railways.trainCars(tid)) do
            local fid = type(c.meta) == 'table' and tonumber(c.meta.orpFleetId) or nil
            if fid then
                local u = out[fid] or { cars = {} }
                out[fid] = u
                c.train = tid
                u.cars[#u.cars + 1] = c
                if c.loco then u.train = tid end
            end
        end
    end
    return out
end

-- Which train every unit is in, after trains joined, split, were stored or removed. A number left over from before a
-- server restart, which may be someone else's train by now, is dropped here too.
function Railways.syncFleet()
    local at = Railways.fleetOnTrack()
    Railways.activeTrains = {}
    for fid, unit in pairs(Railways.fleet) do
        if type(unit) == 'table' then
            local here = at[tonumber(unit.id) or fid]
            local tid = here and here.train or nil
            if unit.spawnedTrainId ~= tid then
                unit.spawnedTrainId = tid
                Railways.markDirty('fleet')
            end
            if tid then
                local rec = Railways.activeTrains[tid] or { trainId = tid, fleetId = unit.id, depotId = unit.depotId, owner = unit.owner, label = unit.label, units = {} }
                rec.units[#rec.units + 1] = unit.id
                Railways.activeTrains[tid] = rec
                for _, c in ipairs(here.cars) do
                    if c.loco and c.id and Railways.carCondition[c.id] == nil then Railways.carCondition[c.id] = unit.condition or 100.0 end
                end
            end
        end
    end
    return at
end

-- The condition and the fuel of each unit in a train go to the fleet list, which outlives the train: a server restart
-- takes depot trains off the track, and what was paid at the pump must not go with them. Coupled locomotives count
-- their tanks together, so each unit gets its share.
function Railways.saveConditions(trainId)
    local cars, locos = Railways.trainCars(trainId), 0
    for _, c in ipairs(cars) do if c.loco then locos = locos + 1 end end
    local fuel = locos > 0 and Railways.d8Call('GetTrainFuel', trainId) or nil
    for _, c in ipairs(cars) do
        local fid = c.loco and type(c.meta) == 'table' and tonumber(c.meta.orpFleetId) or nil
        local unit = fid and Railways.fleet[fid]
        if unit and Railways.carCondition[c.id] and unit.condition ~= Railways.carCondition[c.id] then
            unit.condition = Railways.carCondition[c.id]
            Railways.markDirty('fleet')
        end
        if unit and type(fuel) == 'number' then
            local share = math.min(unit.maxFuel or 1000, fuel / locos)
            if math.abs((unit.fuel or 0) - share) >= 1 or (share <= 0 and unit.fuel ~= 0) then
                unit.fuel = share
                Railways.markDirty('fleet')
            end
        end
    end
end

function Railways.charId(player)
    if type(player) == 'string' then
        return (player:match('^%d+$') or player:match('^%d+#%d+$')) and player or nil
    end
    if type(player) ~= 'number' or player <= 0 then return nil end
    local byChar = rawget(_G, 'GetPlayerCharacterId')
    if byChar then return byChar(player) end
    local s = GetPlayerSteamId(player)
    return s and (s:gsub('^Steam_', '')) or nil
end

function Railways.sourceOf(id)
    local c = Railways.core()
    if not c then return nil end
    local ok, list = pcall(function() return c:GetOnlinePlayers() end)
    if not ok or type(list) ~= 'table' then return nil end
    for _, p in ipairs(list) do
        if p.id == id then return p.source end
    end
    return nil
end

function Railways.nameOf(id)
    local c = Railways.core()
    if not c or not id then return tostring(id or 'Unknown') end
    local ok, ch = pcall(function() return c:GetCharacter(id) end)
    if ok and type(ch) == 'table' and ch.name then return ch.name end
    return tostring(id)
end

function Railways.moneyStr(n)
    return (Config.Currency or '$') .. tostring(math.floor(tonumber(n) or 0))
end

function Railways.dist3(a, b)
    if type(a) ~= 'table' or type(b) ~= 'table' then return 999999 end
    local dx = (a.x or a[1] or 0) - (b.x or b[1] or 0)
    local dy = (a.y or a[2] or 0) - (b.y or b[2] or 0)
    local dz = (a.z or a[3] or 0) - (b.z or b[3] or 0)
    return math.sqrt(dx * dx + dy * dy + dz * dz)
end

function Railways.dist2d(a, b)
    if type(a) ~= 'table' or type(b) ~= 'table' then return 999999 end
    local dx = (a.x or a[1] or 0) - (b.x or b[1] or 0)
    local dz = (a.z or a[3] or 0) - (b.z or b[3] or 0)
    return math.sqrt(dx * dx + dz * dz)
end

function Railways.log(category, message)
    local cat = category or 'job'
    local text = '[orp-railways] ' .. tostring(message)
    local ok = pcall(function()
        exports['orp-logs']:Log(cat, text)
    end)
    if not ok then
        TriggerEvent('orp:log', cat, text, {})
    end
end

function Railways.notify(source, text, kind)
    if type(source) ~= 'number' or source <= 0 then return end
    local n = rawget(_G, 'Notify')
    if n then
        n(source, tostring(text), { type = kind or 'info' })
    else
        SendChatMessage(source, tostring(text))
    end
end

function Railways.getJob(player)
    local c = Railways.core()
    if not c then return { name = 'unemployed', grade = 0, boss = false, label = 'Unemployed', gradeLabel = 'Unemployed' } end
    local ok, j = pcall(function() return c:GetJob(player) end)
    if ok and type(j) == 'table' then return j end
    return { name = 'unemployed', grade = 0, boss = false, label = 'Unemployed', gradeLabel = 'Unemployed' }
end

function Railways.hasJob(player)
    local j = Railways.getJob(player)
    return j.name == (Config.Job or 'railways')
end

function Railways.isOnDuty(player)
    if not Railways.hasJob(player) then return false end
    local c = Railways.core()
    if not c then return false end
    local ok, on = pcall(function() return c:IsOnDuty(player) end)
    return ok and on == true
end

function Railways.hasLicense(player, kind)
    if not kind then return false end
    local c = Railways.core()
    if c then
        local ok, has = pcall(function() return c:HasLicense(player, kind) end)
        if ok and has == true then return true end
    end
    local id = Railways.charId(player)
    if not id then return false end
    local stored = GetPlayerData(id, 'orp_railways_licenses')
    return type(stored) == 'table' and stored[kind] ~= nil
end

function Railways.grantLicense(player, kind, by)
    if not kind then return false, 'invalid licence' end
    local c = Railways.core()
    if c then
        local ok, res, err = pcall(function() return c:AddLicense(player, kind, by) end)
        if ok and res == true then return true end
        if ok and err == 'already has it' then return false, 'already has this licence' end
    end
    local id = Railways.charId(player)
    if not id then return false, 'unknown player' end
    local stored = GetPlayerData(id, 'orp_railways_licenses') or {}
    if stored[kind] then return false, 'already has this licence' end
    stored[kind] = { t = os.time(), by = tostring(by or '') }
    SetPlayerData(id, 'orp_railways_licenses', stored)
    return true
end

function Railways.revokeLicense(player, kind, by)
    if not kind then return false, 'invalid licence' end
    local c = Railways.core()
    local removedCore = false
    if c then
        local ok, res = pcall(function() return c:RemoveLicense(player, kind, by) end)
        if ok and res == true then removedCore = true end
    end
    local id = Railways.charId(player)
    if not id then return removedCore, removedCore and nil or 'unknown player' end
    local stored = GetPlayerData(id, 'orp_railways_licenses')
    if type(stored) == 'table' and stored[kind] then
        stored[kind] = nil
        SetPlayerData(id, 'orp_railways_licenses', stored)
        return true
    end
    if removedCore then return true end
    return false, 'does not hold this licence'
end

function Railways.isDispatcher(player)
    local j = Railways.getJob(player)
    if j.name ~= (Config.Job or 'railways') then return false end
    local dispCfg = Config.Licenses and Config.Licenses.Dispatcher
    if dispCfg and dispCfg.requiredForDispatch then
        if not Railways.hasLicense(player, dispCfg.id) and not j.boss then
            return false
        end
    end
    if j.boss then return true end
    if (j.grade or 0) >= (Config.DispatcherMinGrade or 3) then return true end
    if dispCfg and Railways.hasLicense(player, dispCfg.id) then return true end
    return false
end

function Railways.isSupervisor(source)
    if type(source) == 'number' and source > 0 then
        local hasAce = rawget(_G, 'IsPlayerAceAllowed')
        if hasAce and hasAce(source, 'command.railgrantlicence') then return true end
    end
    local j = Railways.getJob(source)
    if j.name == (Config.Job or 'railways') and (j.boss or (j.grade or 0) >= (Config.SupervisorMinGrade or 3)) then
        return true
    end
    return false
end

function Railways.chargePlayer(player, amount, reason, bankFirst)
    amount = math.floor(tonumber(amount) or 0)
    if amount <= 0 then return true, 'free' end
    local c = Railways.core()
    if not c then return false, 'orp-core unavailable' end
    local first = (bankFirst ~= false) and 'bank' or 'cash'
    local second = first == 'bank' and 'cash' or 'bank'
    local ok1, res1 = pcall(function() return c:RemoveMoney(player, first, amount, reason or 'railways') end)
    if ok1 and res1 == true then return true, first end
    local ok2, res2 = pcall(function() return c:RemoveMoney(player, second, amount, reason or 'railways') end)
    if ok2 and res2 == true then return true, second end
    return false, 'not enough money'
end

function Railways.payPlayer(player, amount, reason, societyPercent)
    amount = math.floor(tonumber(amount) or 0)
    if amount <= 0 then return false end
    local c = Railways.core()
    if not c then return false end
    pcall(function() c:AddMoney(player, 'bank', amount, reason or 'railways') end)
    local pct = tonumber(societyPercent) or 0
    if pct > 0 then
        local cut = math.floor(amount * pct / 100)
        if cut > 0 then
            pcall(function() c:AddSocietyMoney(Config.Job or 'railways', cut, reason or 'railways') end)
        end
    end
    return true
end

function Railways.getStation(stationId)
    for _, st in ipairs(Config.Stations or {}) do
        if st.id == stationId then return st end
    end
    return nil
end

function Railways.getDepot(depotId)
    for _, d in ipairs(Config.Depots or {}) do
        if d.id == depotId then return d end
    end
    return nil
end

function Railways.getRoute(routeId)
    for _, r in ipairs(Config.Routes or {}) do
        if r.id == routeId then return r end
    end
    return nil
end

function Railways.markDirty(bucket)
    Railways.dirty[bucket] = true
end

function Railways.saveAll(force)
    if force or Railways.dirty.depots then
        SetResourceKvp('orp_railways:depots', Railways.depots)
        Railways.dirty.depots = nil
    end
    if force or Railways.dirty.fleet then
        SetResourceKvp('orp_railways:fleet', {
            nextId = Railways.nextFleetId,
            items = Railways.fleet,
        })
        Railways.dirty.fleet = nil
    end
    if force or Railways.dirty.contracts then
        SetResourceKvp('orp_railways:contracts', {
            nextId = Railways.nextContractId,
            items = Railways.contracts,
        })
        Railways.dirty.contracts = nil
    end
    -- Scheduled routes only live in memory; an ensure keeps them through this key (read once by the next start).
    if force then
        SetResourceKvp('orp_railways:routes', { routes = Railways.driverRoutes, cooldown = Railways.driverCooldown })
    end
end

function Railways.loadAll()
    local d = GetResourceKvp('orp_railways:depots')
    if type(d) == 'table' then Railways.depots = d end

    local f = GetResourceKvp('orp_railways:fleet')
    if type(f) == 'table' then
        Railways.nextFleetId = tonumber(f.nextId) or 1
        if type(f.items) == 'table' then Railways.fleet = f.items end
    end

    local c = GetResourceKvp('orp_railways:contracts')
    if type(c) == 'table' then
        Railways.nextContractId = tonumber(c.nextId) or 1
        if type(c.items) == 'table' then Railways.contracts = c.items end
    end

    -- Trains spawned from the fleet stay on the network (d8-rails) through an ensure of this resource: track them
    -- again, so their condition and fuel keep belonging to the fleet unit instead of starting fresh.
    Railways.syncFleet()
    Railways.checkContracts()

    local r = GetResourceKvp('orp_railways:routes')
    DeleteResourceKvp('orp_railways:routes')
    if type(r) == 'table' then
        for charId, rt in pairs(type(r.routes) == 'table' and r.routes or {}) do
            if type(rt) == 'table' and tonumber(rt.trainId) and GetTrain(tonumber(rt.trainId)) then
                rt.trainId = tonumber(rt.trainId)
                Railways.driverRoutes[charId] = rt
            end
        end
        for charId, t in pairs(type(r.cooldown) == 'table' and r.cooldown or {}) do
            Railways.driverCooldown[charId] = tonumber(t)
        end
    end
end

AddEventHandler('onResourceStop', function(name)
    if name ~= RES then return end
    Railways.saveAll(true)
end)
