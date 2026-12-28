local RES = GetCurrentResourceName()

Railways = {
    depots = {},
    fleet = {},
    activeTrains = {},
    trainLastPos = {},
    trainCrew = {},
    tickets = {},
    dynamicStations = {},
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

-- The condition of a locomotive in percent, by the id of its car. There is one truth: where d8-rails keeps the health of its
-- trains (Config.Damage there) this is that health; with an older d8-rails, or with damage off, it is kept here.
local ownCondition, carWhere = {}, {}

-- The train a car is in and its number there; nil when it is gone.
function Railways.carTrain(carId)
    local w = carWhere[carId]
    local live = w and GetTrain(w[1])
    if live and live.cars and live.cars[w[2]] and live.cars[w[2]].id == carId then return w[1], w[2] end
    carWhere = {}
    for _, tid in ipairs(GetTrains() or {}) do
        local t = GetTrain(tid)
        for i, c in ipairs(t and t.cars or {}) do if c.id then carWhere[c.id] = { tid, i } end end
    end
    w = carWhere[carId]
    if w then return w[1], w[2] end
    return nil
end

function Railways.d8Health() return Railways.d8Call('IsTrainDamageOn') == true end

Railways.carCondition = setmetatable({}, {
    __index = function(_, carId)
        if not Railways.d8Health() then return ownCondition[carId] end
        local tid, index = Railways.carTrain(carId)
        if not tid then return nil end
        local health, most = Railways.d8Call('GetTrainHealth', tid, index)
        return type(health) == 'number' and health / math.max(1, most or 1) * 100 or ownCondition[carId]
    end,
    __newindex = function(_, carId, value)
        ownCondition[carId] = value
        if value == nil or not Railways.d8Health() then return end
        local tid, index = Railways.carTrain(carId)
        local _, most = Railways.d8Call('GetTrainHealth', tid or -1, index)
        -- wear alone never sets a train on fire
        if tid and type(most) == 'number' then Railways.d8Call('SetTrainHealth', tid, math.max(1, most * value / 100), index) end
    end,
})
local seenCar = {} -- the cars whose condition was taken over from the fleet

local DEFAULT_LOCOS = {
    { type = 'shunter',     label = 'Diesel Shunter',        price = 12000, maxFuel = 1000, startFuel = 500, minGrade = 0, wearScale = 1.00 },
    { type = 'railcar',     label = 'Armored Motor Railbus', price = 8500,  maxFuel = 500,  startFuel = 250, minGrade = 0, wearScale = 0.85, passenger = true, storage = true },
    { type = 'freightloco', label = 'Heavy Freight Loco',    price = 28000, maxFuel = 1800, startFuel = 900, minGrade = 2, wearScale = 0.80, heavy = true },
}

local DEFAULT_WAGONS = {
    { type = 'minecart',    label = 'Mine Cart (16 slots)',          price = 2500,  minGrade = 0, storage = true, role = 'bulk' },
    { type = 'flatbed',     label = 'Flatbed Wagon (36 slots)',      price = 4800,  minGrade = 0, storage = true, role = 'flatbed' },
    { type = 'boxcar',      label = 'Freight Boxcar (48 slots)',     price = 6500,  minGrade = 1, storage = true, role = 'boxcar' },
    { type = 'tanker',      label = 'Fuel Tanker (32 slots)',        price = 7200,  minGrade = 1, storage = true, role = 'tanker' },
    { type = 'passenger',   label = 'Passenger Coach (6 seats)',     price = 7500,  minGrade = 1, storage = true, role = 'passenger', passenger = true },
    { type = 'caboose',     label = 'Observation Caboose (4 seats)', price = 8800,  minGrade = 1, storage = true, role = 'caboose',   passenger = true, caboose = true },
    { type = 'gunwagon',    label = 'Armored Gun Wagon (7.62mm)',    price = 14000, minGrade = 2, storage = true, role = 'armed',     armed = true, escortPermit = true },
    { type = 'cannonwagon', label = 'Heavy Rail Cannon (105mm HE)',  price = 22000, minGrade = 3, storage = true, role = 'armed',     armed = true, escortPermit = true },
}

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

function Railways.availableD8Cars()
    local defs = Railways.d8Call('GetCarDefinitions')
    if type(defs) ~= 'table' or next(defs) == nil then return nil end
    local map = {}
    for k, v in pairs(defs) do
        if type(k) == 'string' then map[k] = true end
        if type(v) == 'table' and type(v.name) == 'string' then map[v.name] = true end
    end
    return next(map) ~= nil and map or nil
end

function Railways.locoCatalog()
    local rs = Config.RollingStock or {}
    local src = (type(rs.Locomotives) == 'table' and #rs.Locomotives > 0) and rs.Locomotives or DEFAULT_LOCOS
    local avail = Railways.availableD8Cars()
    local out = {}
    for _, item in ipairs(src) do
        if not avail or avail[item.type] then
            local copy = {}
            for k, v in pairs(item) do copy[k] = v end
            if copy.type == 'shunter' and rs.ShunterPrice and src == DEFAULT_LOCOS then copy.price = rs.ShunterPrice end
            out[#out + 1] = copy
        end
    end
    if #out == 0 then out[1] = DEFAULT_LOCOS[1] end
    return out
end

function Railways.wagonCatalog()
    local rs = Config.RollingStock or {}
    local src = (type(rs.Wagons) == 'table' and #rs.Wagons > 0) and rs.Wagons or DEFAULT_WAGONS
    local avail = Railways.availableD8Cars()
    local out = {}
    for _, item in ipairs(src) do
        if not avail or avail[item.type] then
            local copy = {}
            for k, v in pairs(item) do copy[k] = v end
            if copy.type == 'minecart' and rs.MineCartPrice and src == DEFAULT_WAGONS then copy.price = rs.MineCartPrice end
            out[#out + 1] = copy
        end
    end
    if #out == 0 then out[1] = DEFAULT_WAGONS[1] end
    return out
end

function Railways.locoDef(carType)
    for _, item in ipairs(Railways.locoCatalog()) do
        if item.type == carType then return item end
    end
    for _, item in ipairs(DEFAULT_LOCOS) do
        if item.type == carType then return item end
    end
    return DEFAULT_LOCOS[1]
end

function Railways.wagonDef(carType)
    for _, item in ipairs(Railways.wagonCatalog()) do
        if item.type == carType then return item end
    end
    for _, item in ipairs(DEFAULT_WAGONS) do
        if item.type == carType then return item end
    end
    return nil
end

function Railways.isStorageCarType(carType)
    if carType == 'minecart' or carType == 'flatbed' or carType == 'boxcar' or carType == 'tanker'
        or carType == 'passenger' or carType == 'caboose' or carType == 'gunwagon' or carType == 'cannonwagon'
        or carType == 'railcar' then
        return true
    end
    local w = Railways.wagonDef(carType)
    if w and w.storage ~= false then return true end
    local l = Railways.locoDef(carType)
    return l ~= nil and l.type == carType and l.storage == true
end

function Railways.isArmedCarType(carType)
    if carType == 'gunwagon' or carType == 'cannonwagon' then return true end
    local w = Railways.wagonDef(carType)
    return w ~= nil and w.armed == true
end

function Railways.isPassengerCarType(carType)
    if carType == 'passenger' or carType == 'caboose' or carType == 'railcar' then return true end
    local w = Railways.wagonDef(carType)
    if w and w.passenger == true then return true end
    local l = Railways.locoDef(carType)
    return l ~= nil and l.type == carType and l.passenger == true
end

function Railways.consistSummary(consist)
    if type(consist) ~= 'table' or #consist == 0 then return 'shunter' end
    local order, counts = {}, {}
    for _, car in ipairs(consist) do
        local ty = type(car) == 'table' and (car.type or 'car') or tostring(car)
        if not counts[ty] then
            counts[ty] = 0
            order[#order + 1] = ty
        end
        counts[ty] = counts[ty] + 1
    end
    local parts = {}
    for _, ty in ipairs(order) do
        parts[#parts + 1] = counts[ty] > 1 and (tostring(counts[ty]) .. 'x ' .. ty) or ty
    end
    return table.concat(parts, ' + ')
end

function Railways.trainCars(trainId)
    local cars = Railways.d8Call('GetTrainCars', trainId)
    return type(cars) == 'table' and cars or {}
end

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
                    if c.loco and c.id and not seenCar[c.id] then
                        seenCar[c.id] = true
                        local now = Railways.carCondition[c.id]
                        if now == nil or now >= 100 and (unit.condition or 100.0) < 100 then Railways.carCondition[c.id] = unit.condition or 100.0 end
                    end
                end
            end
        end
    end
    return at
end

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

function Railways.setCrewMember(trainId, role, source, joined, carIndex)
    if not trainId or not source then return end
    if not joined then
        for tid, rec in pairs(Railways.trainCrew) do
            if not trainId or tid == trainId then
                if rec.gunners then rec.gunners[source] = nil end
                if rec.passengers then rec.passengers[source] = nil end
                if next(rec.gunners or {}) == nil and next(rec.passengers or {}) == nil then
                    Railways.trainCrew[tid] = nil
                end
            end
        end
        return
    end
    for tid, rec in pairs(Railways.trainCrew) do
        if rec.gunners then rec.gunners[source] = nil end
        if rec.passengers then rec.passengers[source] = nil end
    end
    local rec = Railways.trainCrew[trainId] or { gunners = {}, passengers = {} }
    Railways.trainCrew[trainId] = rec
    if role == 'gunner' then
        rec.gunners[source] = tonumber(carIndex) or true
    else
        rec.passengers[source] = tonumber(carIndex) or true
    end
end

function Railways.clearCrewForPlayer(source)
    if not source then return end
    for tid, rec in pairs(Railways.trainCrew) do
        if rec.gunners then rec.gunners[source] = nil end
        if rec.passengers then rec.passengers[source] = nil end
        if next(rec.gunners or {}) == nil and next(rec.passengers or {}) == nil then
            Railways.trainCrew[tid] = nil
        end
    end
end

function Railways.getTrainCrew(trainId)
    local rec = Railways.trainCrew[trainId]
    local gunners, passengers = {}, {}
    if type(rec) == 'table' then
        for src in pairs(rec.gunners or {}) do
            if GetPlayer(src) then gunners[#gunners + 1] = src else rec.gunners[src] = nil end
        end
        for src in pairs(rec.passengers or {}) do
            if GetPlayer(src) then passengers[#passengers + 1] = src else rec.passengers[src] = nil end
        end
    end
    return gunners, passengers
end

function Railways.getStats(charId)
    local base = { deliveries = 0, routeStops = 0, onTimeStreak = 0, bestStreak = 0, totalKm = 0, totalEarned = 0, escortRuns = 0 }
    if not charId then return base end
    local saved = GetPlayerData and GetPlayerData(charId, 'orp_railways_stats')
    if type(saved) == 'table' then
        for k, v in pairs(base) do base[k] = tonumber(saved[k]) or v end
    end
    return base
end

function Railways.recordRunStats(charId, kind, km, earned, onTime)
    if not charId or not SetPlayerData then return Railways.getStats(charId) end
    local st = Railways.getStats(charId)
    if kind == 'contract' then
        st.deliveries = st.deliveries + 1
    elseif kind == 'route' then
        st.routeStops = st.routeStops + 1
    elseif kind == 'escort' then
        st.escortRuns = st.escortRuns + 1
    end
    st.totalKm = math.floor((st.totalKm + (tonumber(km) or 0)) * 10 + 0.5) / 10
    st.totalEarned = st.totalEarned + math.floor(tonumber(earned) or 0)
    if onTime == true then
        st.onTimeStreak = st.onTimeStreak + 1
        if st.onTimeStreak > st.bestStreak then st.bestStreak = st.onTimeStreak end
    elseif onTime == false then
        st.onTimeStreak = 0
    end
    SetPlayerData(charId, 'orp_railways_stats', st)
    return st
end

function Railways.streakBonusPercent(charId)
    local st = Railways.getStats(charId)
    local cc = Config.Career or {}
    local step = tonumber(cc.StreakStepPercent) or 5
    local cap = tonumber(cc.MaxStreakBonusPercent) or 25
    return math.min(cap, math.max(0, (st.onTimeStreak or 0) * step))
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

function Railways.paySociety(amount, reason)
    amount = math.floor(tonumber(amount) or 0)
    if amount <= 0 then return false end
    local c = Railways.core()
    if not c then return false end
    pcall(function() c:AddSocietyMoney(Config.Job or 'railways', amount, reason or 'railways') end)
    return true
end

function Railways.refreshDynamicStations()
    if Config.DiscoverD8Stations == false then
        Railways.dynamicStations = {}
        return
    end
    local out = {}
    local function existsNear(pos)
        for _, st in ipairs(Config.Stations or {}) do
            if st.pos and Railways.dist2d(st.pos, pos) <= 60.0 then return true end
        end
        for _, st in ipairs(out) do
            if st.pos and Railways.dist2d(st.pos, pos) <= 60.0 then return true end
        end
        return false
    end
    local d8Stations = Railways.d8Call('GetStations')
    if type(d8Stations) == 'table' then
        for _, st in ipairs(d8Stations) do
            local p = st.pos or st.position
            if type(p) == 'table' and p.x and p.z and not existsNear(p) then
                out[#out + 1] = {
                    id = 'd8st_' .. tostring(st.id or #out + 1),
                    label = tostring(st.name or ('Rail Station #' .. tostring(st.id or #out + 1))),
                    pos = { x = p.x, y = p.y or 62, z = p.z },
                    radius = 14.0,
                    dynamic = true,
                }
            end
        end
    end
    local worldLine = Railways.d8Call('GetWorldRailway')
    if type(worldLine) == 'table' and type(worldLine.stations) == 'table' then
        for idx, st in ipairs(worldLine.stations) do
            local p = st.pos or (st.x and st.z and { x = st.x, y = st.y or 62, z = st.z })
            if type(p) == 'table' and not existsNear(p) then
                out[#out + 1] = {
                    id = 'worldst_' .. tostring(idx),
                    label = tostring(st.name or ('Mainline Station #' .. tostring(idx))),
                    pos = { x = p.x, y = p.y or 62, z = p.z },
                    radius = 16.0,
                    dynamic = true,
                }
            end
        end
    end
    Railways.dynamicStations = out
end

function Railways.allStations()
    local list = {}
    for _, st in ipairs(Config.Stations or {}) do list[#list + 1] = st end
    for _, st in ipairs(Railways.dynamicStations or {}) do list[#list + 1] = st end
    return list
end

function Railways.getStation(stationId)
    for _, st in ipairs(Railways.allStations()) do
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

    Railways.refreshDynamicStations()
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
