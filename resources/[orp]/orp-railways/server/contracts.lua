local function countOpenContracts()
    local n = 0
    local now = os.time()
    for _, c in pairs(Railways.contracts) do
        if c.status == 'open' and (not c.expiresAt or c.expiresAt > now) then
            n = n + 1
        end
    end
    return n
end

local function pruneExpiredContracts()
    local now = os.time()
    local changed = false
    for cid, c in pairs(Railways.contracts) do
        if c.status == 'open' and c.expiresAt and c.expiresAt <= now then
            Railways.contracts[cid] = nil
            changed = true
            TriggerEvent('orp-railways:contractExpired', cid, c)
        elseif c.status == 'delivered' and c.completedAt and (now - c.completedAt) > 3600 then
            Railways.contracts[cid] = nil
            changed = true
        end
    end
    if changed then Railways.markDirty('contracts') end
end

-- The cars a contract's cargo is in, wherever they are now: { { id, train, index, type } }, and how many are gone.
local function contractCars(c)
    local want, out = {}, {}
    for _, id in ipairs(type(c.cars) == 'table' and c.cars or {}) do want[id] = true end
    for _, tid in ipairs(GetTrains() or {}) do
        local live = GetTrain(tid)
        for i, car in ipairs(live and live.cars or {}) do
            if car.id and want[car.id] then out[#out + 1] = { id = car.id, train = tid, index = i, type = car.type } end
        end
    end
    return out, #(c.cars or {}) - #out
end

local function freightOf(car, contractId)
    for _, it in ipairs(Railways.d8Call('GetCartStorage', car.train, car.index) or {}) do
        if type(it) == 'table' and it.orpFreight and (it.orpFreight == contractId or it.orpFreight == true) then return it end
    end
    return nil
end

-- Puts the cargo of a contract in its cars, or takes it out. What others keep in the same carts stays.
local function setFreight(c, loaded)
    local cars = contractCars(c)
    local kg = loaded and (c.weightKg or 0) / math.max(1, #(c.cars or {})) or 0
    for _, car in ipairs(cars) do
        if car.type == 'minecart' then
            local items = {}
            for _, it in ipairs(Railways.d8Call('GetCartStorage', car.train, car.index) or {}) do
                if type(it) == 'table' and not (it.orpFreight == c.id or it.orpFreight == true) then items[#items + 1] = it end
            end
            if loaded and c.cargoItem then
                items[#items + 1] = { name = c.cargoItem, count = math.max(1, math.floor((c.units or 1) / #c.cars)), quality = 1, orpFreight = c.id, save = false }
            end
            Railways.d8Call('SetCartStorage', car.train, car.index, items)
        end
        if loaded or car.type ~= 'minecart' then SetTrainCargo(car.train, car.index, kg) end
    end
end

-- The train a contract is on: the one with all its cargo, or nil and how many cars are missing from `trainId`.
local function carriesContract(c, trainId)
    if type(c.cars) ~= 'table' then return c.trainId == trainId, 0 end -- taken before cars were remembered
    local here = 0
    for _, car in ipairs((contractCars(c))) do if car.train == trainId then here = here + 1 end end
    return here == #c.cars, #c.cars - here
end

-- After trains joined or split: contracts and routes get the number their train has now, the cargo its weight.
function Railways.followTrains(a, b)
    for _, c in pairs(Railways.contracts) do
        if c.status == 'active' and type(c.cars) == 'table' then
            local cars = contractCars(c)
            if cars[1] and (cars[1].train == a or cars[1].train == b) then
                if c.trainId ~= cars[1].train then c.trainId = cars[1].train Railways.markDirty('contracts') end
                for _, car in ipairs(cars) do SetTrainCargo(car.train, car.index, (c.weightKg or 0) / #c.cars) end
            end
        end
    end
    for charId, rt in pairs(Railways.driverRoutes) do
        if rt.trainId == a or rt.trainId == b then
            local src = Railways.sourceOf(charId)
            for _, tid in ipairs({ a, b }) do
                if GetTrain(tid) and (src and Railways.d8Call('GetTrainDriver', tid) == src or not GetTrain(rt.trainId)) then rt.trainId = tid end
            end
        end
    end
end

-- A contract whose cargo is no longer on any train (the server was restarted) goes back to the board.
function Railways.checkContracts()
    for _, c in pairs(Railways.contracts) do
        if type(c) == 'table' and c.status == 'active' and type(c.cars) == 'table' then
            local cars = contractCars(c)
            local lost = #cars < #c.cars
            for _, car in ipairs(cars) do
                if car.type == 'minecart' and c.cargoItem and not freightOf(car, c.id) then lost = true end
            end
            if lost then
                c.status, c.driver, c.driverName, c.trainId, c.cars, c.acceptedAt, c.dueAt = 'open', nil, nil, nil, nil, nil, nil
                Railways.markDirty('contracts')
            end
        end
    end
end

function Railways.clearContractFreight(c)
    setFreight(c, false)
end

function Railways.registerStationMarkers()
    local radius = Config.StationTrackRadius or 18.0
    for _, st in ipairs(Config.Stations or {}) do
        if not Railways.stationMarkers[st.id] and st.pos then
            local tp = FindTrack(vector3(st.pos.x, st.pos.y, st.pos.z), radius)
            if tp then
                local mid = AddTrackMarker('station', tp, {
                    name = st.label,
                    radius = st.radius or 12.0,
                })
                if mid then
                    Railways.stationMarkers[st.id] = mid
                    Railways.stationByMarker[mid] = st.id
                end
            end
        end
    end
end

function Railways.createFreightContract(spec)
    if type(spec) ~= 'table' then return nil, 'contract spec must be a table' end
    pruneExpiredContracts()

    local maxActive = (Config.Freight and Config.Freight.MaxActiveContracts) or 24
    local activeCount = 0
    for _, c in pairs(Railways.contracts) do
        if c.status == 'open' or c.status == 'active' then activeCount = activeCount + 1 end
    end
    if activeCount >= maxActive then
        return nil, 'maximum active freight contracts reached'
    end

    local origin = Railways.getStation(spec.origin)
    local dest = Railways.getStation(spec.destination)
    if not origin or not dest then return nil, 'unknown origin or destination station' end
    if origin.id == dest.id then return nil, 'origin and destination must differ' end

    local fc = Config.Freight or {}
    local dist = math.max(100, Railways.dist2d(origin.pos, dest.pos))
    local km = dist / 1000.0
    local units = math.max(1, math.floor(tonumber(spec.units) or 15))
    local weightKg = tonumber(spec.weightKg) or (units * (fc.CargoKgPerUnit or 45))
    local rawPay = tonumber(spec.pay) or math.floor(180 + 150 * km)
    local pay = math.max(fc.MinPay or 150, math.min(fc.MaxPay or 15000, math.floor(rawPay)))
    local targetSec = tonumber(spec.deadlineSec) or math.floor(km * (fc.TargetSecPerKm or 135) + (fc.ExtraTargetSec or 90))
    local expiryMin = tonumber(spec.expiryMinutes) or fc.DefaultExpiryMinutes or 45

    local cid = Railways.nextContractId
    Railways.nextContractId = cid + 1

    local contract = {
        id = cid,
        origin = origin.id,
        originLabel = origin.label,
        destination = dest.id,
        destinationLabel = dest.label,
        cargoType = tostring(spec.cargoType or 'freight'),
        cargoLabel = tostring(spec.cargoLabel or 'General Freight'),
        cargoItem = spec.cargoItem or 'resourceWood',
        units = units,
        weightKg = weightKg,
        distance = math.floor(dist),
        pay = pay,
        targetSec = targetSec,
        minSec = math.floor(dist / (fc.MaxDeliverySpeedMps or 45.0)),
        issuer = tostring(spec.issuer or 'Rail Freight Board'),
        businessId = spec.businessId,
        meta = type(spec.meta) == 'table' and spec.meta or nil,
        status = 'open',
        createdAt = os.time(),
        expiresAt = os.time() + expiryMin * 60,
        driver = nil,
        driverName = nil,
        trainId = nil,
        acceptedAt = nil,
    }

    Railways.contracts[cid] = contract
    Railways.markDirty('contracts')
    TriggerEvent('orp-railways:contractCreated', cid, contract)
    return cid, contract
end

function Railways.seedAutoContracts()
    pruneExpiredContracts()
    local stations = Config.Stations or {}
    local cargos = (Config.Freight and Config.Freight.StandardCargos) or {}
    if #stations < 2 or #cargos == 0 then return end

    local want = (Config.Freight and Config.Freight.AutoGenerateCount) or 5
    local attempts = 0
    while countOpenContracts() < want and attempts < 20 do
        attempts = attempts + 1
        local a = stations[math.random(#stations)]
        local b = stations[math.random(#stations)]
        if a and b and a.id ~= b.id then
            local cargo = cargos[math.random(#cargos)]
            local dist = Railways.dist2d(a.pos, b.pos)
            local km = dist / 1000.0
            local pay = math.floor((cargo.basePay or 180) + (cargo.payPerKm or 140) * km)
            Railways.createFreightContract({
                origin = a.id,
                destination = b.id,
                cargoType = cargo.type,
                cargoLabel = cargo.label,
                cargoItem = cargo.item,
                units = cargo.units or 20,
                pay = pay,
                issuer = 'Navezgane Freight Exchange',
            })
        end
    end
end

function Railways.getActiveContractForDriver(charId)
    for _, c in pairs(Railways.contracts) do
        if c.status == 'active' and c.driver == charId then
            return c
        end
    end
    return nil
end

function Railways.acceptContract(source, contractId, trainId)
    local id = Railways.charId(source)
    if not id then return false, 'unknown character' end
    if not Railways.hasJob(source) then return false, 'only railway employees can accept freight contracts' end
    if not Railways.isOnDuty(source) then return false, 'clock on duty first (/railduty)' end

    local drvLic = Config.Licenses and Config.Licenses.Driver
    if drvLic and drvLic.requiredForContracts and not Railways.hasLicense(source, drvLic.id) then
        return false, 'you need a ' .. (drvLic.label or 'train driver licence')
    end

    if Railways.getActiveContractForDriver(id) or Railways.driverRoutes[id] then
        return false, 'complete or cancel your current assignment first'
    end

    local last = Railways.driverCooldown[id]
    local cd = (Config.Freight and Config.Freight.CooldownSeconds) or 30
    if last and (os.time() - last) < cd then
        return false, ('wait %d seconds before taking the next contract'):format(cd - (os.time() - last))
    end

    local c = Railways.contracts[tonumber(contractId)]
    if not c or c.status ~= 'open' then return false, 'contract is no longer available' end

    local tid = tonumber(trainId) or Railways.findNearestTrainForPlayer(source, 30.0)
    if not tid then return false, 'bring a locomotive near the origin station or sit in the cab first' end
    local live = GetTrain(tid)
    if not live or not live.front then return false, 'train not found' end

    local origin = Railways.getStation(c.origin)
    if origin and Railways.dist3(live.front, origin.pos) > math.max(45.0, (origin.radius or 12.0) * 3.0) then
        return false, ('move Train #%d closer to %s to load cargo'):format(tid, origin.label)
    end

    c.status = 'active'
    c.driver = id
    c.driverName = Railways.nameOf(id)
    c.trainId = tid
    c.acceptedAt = os.time()
    c.dueAt = c.acceptedAt + (c.targetSec or 300)

    -- the cargo goes in the carts; a locomotive alone carries it itself
    c.cars = {}
    for _, car in ipairs(live.cars or {}) do if car.id and not car.loco then c.cars[#c.cars + 1] = car.id end end
    if #c.cars == 0 and live.cars and live.cars[1] and live.cars[1].id then c.cars[1] = live.cars[1].id end
    setFreight(c, true)
    Railways.markDirty('contracts')

    local dest = Railways.getStation(c.destination)
    if dest and dest.pos then
        TriggerClientEvent('orp-railways:waypoint', source, dest.pos, dest.label)
    end

    Railways.log('job', ('%s accepted contract #%d (%s -> %s, %s x%d) on Train #%d'):format(
        c.driverName, c.id, c.originLabel, c.destinationLabel, c.cargoLabel, c.units, tid
    ))
    return true, ('Loaded %s x%d (%d kg). Deliver to %s within %d min.'):format(
        c.cargoLabel, c.units, math.floor(c.weightKg), c.destinationLabel, math.max(1, math.floor((c.targetSec or 300) / 60))
    )
end

function Railways.cancelContract(source, contractId)
    local id = Railways.charId(source)
    local c = Railways.contracts[tonumber(contractId)]
    if not c then return false, 'contract not found' end
    if c.status == 'active' then
        if c.driver ~= id and not Railways.isDispatcher(source) then
            return false, 'only the assigned driver or a dispatcher can cancel this contract'
        end
        setFreight(c, false)
        c.cars = nil
        c.status = 'open'
        c.driver = nil
        c.driverName = nil
        c.trainId = nil
        c.acceptedAt = nil
        c.dueAt = nil
        Railways.markDirty('contracts')
        return true, 'Contract #' .. tostring(c.id) .. ' returned to the freight board.'
    elseif c.status == 'open' and Railways.isDispatcher(source) then
        Railways.contracts[c.id] = nil
        Railways.markDirty('contracts')
        return true, 'Removed contract #' .. tostring(c.id) .. '.'
    end
    return false, 'cannot cancel this contract'
end

function Railways.startScheduledRoute(source, routeId, trainId)
    local id = Railways.charId(source)
    if not id then return false, 'unknown character' end
    if not Railways.hasJob(source) or not Railways.isOnDuty(source) then
        return false, 'clock on duty as railway staff first'
    end

    local drvLic = Config.Licenses and Config.Licenses.Driver
    if drvLic and drvLic.requiredForContracts and not Railways.hasLicense(source, drvLic.id) then
        return false, 'you need a ' .. (drvLic.label or 'train driver licence')
    end

    if Railways.getActiveContractForDriver(id) or Railways.driverRoutes[id] then
        return false, 'complete or cancel your current assignment first'
    end

    local route = Railways.getRoute(routeId)
    if not route or type(route.stations) ~= 'table' or #route.stations < 2 then
        return false, 'invalid route'
    end

    local tid = tonumber(trainId) or Railways.findNearestTrainForPlayer(source, 30.0)
    if not tid then return false, 'bring a locomotive nearby or sit in the cab first' end

    local firstSt = Railways.getStation(route.stations[1])
    local nextSt = Railways.getStation(route.stations[2])
    if not firstSt or not nextSt then return false, 'route stations misconfigured' end

    local dist = math.max(100, Railways.dist2d(firstSt.pos, nextSt.pos))
    local km = dist / 1000.0
    local targetSec = math.floor(km * (route.targetSecPerKm or 135) + (route.extraTargetSec or 90))
    local now = os.time()

    Railways.driverRoutes[id] = {
        routeId = route.id,
        label = route.label,
        stations = route.stations,
        legIndex = 2,
        trainId = tid,
        legStartedAt = now,
        legDueAt = now + targetSec,
        legDistance = math.floor(dist),
        legMinSec = math.floor(dist / ((Config.Freight and Config.Freight.MaxDeliverySpeedMps) or 45.0)),
    }

    if nextSt.pos then
        TriggerClientEvent('orp-railways:waypoint', source, nextSt.pos, nextSt.label)
    end
    return true, ('Started route %s. Next stop: %s.'):format(route.label, nextSt.label)
end

function Railways.cancelScheduledRoute(source)
    local id = Railways.charId(source)
    if not id or not Railways.driverRoutes[id] then return false, 'no active route' end
    Railways.driverRoutes[id] = nil
    return true, 'Cancelled scheduled route.'
end

function Railways.settleArrival(trainId, stationId, explicitSource)
    local station = Railways.getStation(stationId)
    if not station then return false, 'unknown station' end

    local drvSource = explicitSource or Railways.d8Call('GetTrainDriver', trainId)
    local charId = drvSource and Railways.charId(drvSource) or nil
    if not charId then
        for _, c in pairs(Railways.contracts) do
            if c.status == 'active' and c.trainId == trainId then
                charId = c.driver
                drvSource = Railways.sourceOf(charId)
                break
            end
        end
    end
    if not charId then return false, 'no driver assigned to this train' end

    local now = os.time()
    local c = Railways.getActiveContractForDriver(charId)
    local carries, missing = false, 0
    if c and c.destination == stationId then carries, missing = carriesContract(c, trainId) end
    if c and c.destination == stationId and not carries and missing > 0 and missing < #c.cars then
        return false, ('%d of %d carts with the cargo are not in this train'):format(missing, #c.cars)
    end
    if c and carries then
        local took = math.max(1, now - (c.acceptedAt or now))
        if took < (c.minSec or 0) then
            Railways.log('admin', ('Refused impossible rail delivery #%d by %s (%ds < %ds)'):format(c.id, Railways.nameOf(charId), took, c.minSec or 0))
            return false, 'arrival too fast; delivery refused'
        end

        local onTime = (not c.dueAt) or (now <= c.dueAt)
        local bonusPct = onTime and ((Config.Freight and Config.Freight.OnTimeBonusPercent) or 20) or 0
        local bonus = math.floor(c.pay * bonusPct / 100)
        local totalPay = c.pay + bonus
        local socPct = (Config.Freight and Config.Freight.SocietyCutPercent) or 12

        setFreight(c, false)
        Railways.payPlayer(charId, totalPay, 'rail freight #' .. tostring(c.id), socPct)

        c.status = 'delivered'
        c.completedAt = now
        c.tookSec = took
        c.onTime = onTime
        c.totalPay = totalPay
        Railways.driverCooldown[charId] = now
        Railways.markDirty('contracts')

        local payload = {
            contractId = c.id,
            origin = c.origin,
            destination = c.destination,
            cargoType = c.cargoType,
            cargoLabel = c.cargoLabel,
            cargoItem = c.cargoItem,
            units = c.units,
            weightKg = c.weightKg,
            pay = c.pay,
            bonus = bonus,
            totalPay = totalPay,
            onTime = onTime,
            tookSec = took,
            issuer = c.issuer,
            businessId = c.businessId,
            meta = c.meta,
        }
        TriggerEvent('orp-railways:contractDelivered', c.id, charId, payload)

        Railways.log('job', ('%s delivered contract #%d to %s in %ds (%s, %s)'):format(
            Railways.nameOf(charId), c.id, station.label, took, Railways.moneyStr(totalPay), onTime and 'on time' or 'late'
        ))
        if drvSource then
            local msg = onTime
                and ('Delivered %s to %s! Paid %s (includes %s on-time bonus).'):format(c.cargoLabel, station.label, Railways.moneyStr(totalPay), Railways.moneyStr(bonus))
                or ('Delivered %s to %s! Paid %s.'):format(c.cargoLabel, station.label, Railways.moneyStr(totalPay))
            Railways.notify(drvSource, msg, 'success')
        end
        Railways.seedAutoContracts()
        return true, totalPay
    end

    local rt = Railways.driverRoutes[charId]
    if rt and rt.trainId == trainId and rt.stations[rt.legIndex] == stationId then
        local routeCfg = Railways.getRoute(rt.routeId)
        local took = math.max(1, now - (rt.legStartedAt or now))
        if took < (rt.legMinSec or 0) then
            return false, 'arrival too fast for timetable'
        end

        local km = (rt.legDistance or 500) / 1000.0
        local base = math.floor(((routeCfg and routeCfg.basePay) or 200) + ((routeCfg and routeCfg.payPerKm) or 140) * km)
        local onTime = (not rt.legDueAt) or (now <= rt.legDueAt)
        local bonusPct = onTime and ((routeCfg and routeCfg.onTimeBonusPercent) or 25) or 0
        local bonus = math.floor(base * bonusPct / 100)
        local totalPay = base + bonus
        local socPct = (Config.Freight and Config.Freight.SocietyCutPercent) or 12

        Railways.payPlayer(charId, totalPay, 'rail route ' .. rt.routeId, socPct)
        Railways.log('job', ('%s reached %s on route %s (%s, %s)'):format(
            Railways.nameOf(charId), station.label, rt.label, Railways.moneyStr(totalPay), onTime and 'on time' or 'late'
        ))

        if rt.legIndex >= #rt.stations then
            Railways.driverRoutes[charId] = nil
            Railways.driverCooldown[charId] = now
            if drvSource then
                Railways.notify(drvSource, ('Completed route %s at %s! Paid %s.'):format(rt.label, station.label, Railways.moneyStr(totalPay)), 'success')
            end
        else
            rt.legIndex = rt.legIndex + 1
            local nextSt = Railways.getStation(rt.stations[rt.legIndex])
            local nextDist = nextSt and math.max(100, Railways.dist2d(station.pos, nextSt.pos)) or 500
            local nextKm = nextDist / 1000.0
            local nextTarget = math.floor(nextKm * ((routeCfg and routeCfg.targetSecPerKm) or 135) + ((routeCfg and routeCfg.extraTargetSec) or 90))
            rt.legStartedAt = now
            rt.legDueAt = now + nextTarget
            rt.legDistance = math.floor(nextDist)
            rt.legMinSec = math.floor(nextDist / ((Config.Freight and Config.Freight.MaxDeliverySpeedMps) or 45.0))
            if drvSource then
                Railways.notify(drvSource, ('Stop %s cleared! Paid %s. Next: %s.'):format(station.label, Railways.moneyStr(totalPay), nextSt and nextSt.label or '?'), 'success')
                if nextSt and nextSt.pos then
                    TriggerClientEvent('orp-railways:waypoint', drvSource, nextSt.pos, nextSt.label)
                end
            end
        end
        return true, totalPay
    end

    return false, 'no matching contract or route stop at ' .. station.label
end

function Railways.deliverAtCurrentStation(source)
    local tid = Railways.findNearestTrainForPlayer(source, 30.0)
    if not tid then return false, 'no train nearby' end
    local live = GetTrain(tid)
    if not live or not live.front then return false, 'train not found' end
    if math.abs(live.speedKmh or 0) > 4.0 then
        return false, 'bring the train to a stop before unloading'
    end

    local bestSt, bestD = nil, 45.0
    for _, st in ipairs(Config.Stations or {}) do
        local d = Railways.dist3(live.front, st.pos)
        if d < bestD then bestSt, bestD = st, d end
    end
    if not bestSt then return false, 'no railway station nearby' end

    return Railways.settleArrival(tid, bestSt.id, source)
end

function Railways.getPublicContracts()
    pruneExpiredContracts()
    local list = {}
    for _, c in pairs(Railways.contracts) do
        if c.status == 'open' or c.status == 'active' then
            list[#list + 1] = c
        end
    end
    table.sort(list, function(a, b) return a.id < b.id end)
    return list
end
