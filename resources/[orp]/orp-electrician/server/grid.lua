local function syncPlantFuel()
    if not Electrician.gridEnabled or not Electrician.plant then return end
    local node = GetPowerNode(Electrician.plant.pos)
    if node and type(node.storedWh) == 'number' and node.storedWh >= 0 then
        Electrician.plant.storedWh = node.storedWh
    end
end

function Electrician.findSubstation(subId)
    return Electrician.substations[subId]
end

function Electrician.nearestSubstation(pos)
    local best, bestDist = nil, 9999999
    for _, sub in pairs(Electrician.substations) do
        local d = Electrician.dist3(pos, sub.pos)
        if d < bestDist then
            best = sub
            bestDist = d
        end
    end
    return best, bestDist
end

function Electrician.nearestTransformer(pos, subId)
    local best, bestDist = nil, 9999999
    for _, xf in pairs(Electrician.transformers) do
        if not subId or xf.substation == subId then
            local d = Electrician.dist3(pos, xf.pos)
            if d < bestDist then
                best = xf
                bestDist = d
            end
        end
    end
    return best, bestDist
end

function Electrician.initGrid()
    Electrician.substations = {}
    Electrician.transformers = {}
    Electrician.streetlights = {}
    Electrician.links = {}

    local plantCfg = Config.PowerPlant or {}
    local savedFuel = Electrician.savedGrid and Electrician.savedGrid.plantFuel
    local savedCond = Electrician.savedGrid and Electrician.savedGrid.transformerCondition or {}

    Electrician.plant = {
        id = plantCfg.id or 'navezgane_plant',
        label = plantCfg.label or 'Municipal Power Plant',
        pos = plantCfg.pos or { x = -1460, y = 82, z = 1785 },
        watts = plantCfg.watts or 250000,
        storedWh = type(savedFuel) == 'number' and savedFuel or (plantCfg.storedWh or 1500000),
        capacityWh = plantCfg.capacityWh or 1500000,
        merit = plantCfg.merit or 2,
        idle = plantCfg.idle or 0.08,
        on = true,
    }

    for _, sub in ipairs(Config.Substations or {}) do
        Electrician.substations[sub.id] = {
            id = sub.id,
            label = sub.label,
            district = sub.district or sub.label,
            pos = sub.pos,
            rating = sub.rating or 50000,
            tripDelay = sub.tripDelay or 8,
            on = true,
            tripped = false,
            streetlights = sub.streetlights or {},
        }
    end

    for _, xf in ipairs(Config.Transformers or {}) do
        Electrician.transformers[xf.id] = {
            id = xf.id,
            label = xf.label,
            substation = xf.substation,
            pos = xf.pos,
            rating = xf.rating or 15000,
            condition = type(savedCond[xf.id]) == 'number' and savedCond[xf.id] or 100,
            on = true,
            tripped = false,
        }
    end

    Electrician.gridEnabled = Electrician.isPowerGridAvailable()
    if not Electrician.gridEnabled then
        print(('orp-electrician: power grid mode is %s (or A16 natives missing); running in fallback mode'):format(tostring(Electrician.gridMode)))
        return
    end

    local regWire = Electrician.native('RegisterWireClass')
    if regWire then
        for name, spec in pairs(Config.WireClasses or {}) do
            pcall(regWire, name, spec)
        end
    end

    AddPowerNode(Electrician.plant.pos, {
        kind = 'generator',
        watts = Electrician.plant.watts,
        storedWh = Electrician.plant.storedWh,
        capacityWh = Electrician.plant.capacityWh,
        merit = Electrician.plant.merit,
        idle = Electrician.plant.idle,
        level = 2,
        on = true,
    })

    local setTimer = Electrician.native('SetPowerTimer')
    local timerSpec = Config.StreetlightTimer or { on = 'dusk', off = 'dawn' }

    for _, sub in pairs(Electrician.substations) do
        AddPowerNode(sub.pos, {
            kind = 'breaker',
            transformer = true,
            rating = sub.rating,
            tripDelay = sub.tripDelay,
            level = 1,
            on = true,
        })
        local linkId = 'hv_' .. sub.id
        LinkPower(linkId, Electrician.plant.pos, sub.pos, { class = 'hv_trunk' })
        Electrician.links[linkId] = { id = linkId, from = Electrician.plant.pos, to = sub.pos, class = 'hv_trunk', substation = sub.id }

        for _, sl in ipairs(sub.streetlights or {}) do
            Electrician.streetlights[sl.id] = {
                id = sl.id,
                label = sl.label,
                substation = sub.id,
                pos = sl.pos,
                watts = sl.watts or 60,
                on = true,
            }
            AddPowerNode(sl.pos, {
                kind = 'consumer',
                watts = sl.watts or 60,
                priority = 5,
                level = 0,
                on = true,
            })
            local slLink = 'sl_' .. sl.id
            LinkPower(slLink, sub.pos, sl.pos, { class = 'lv_drop' })
            Electrician.links[slLink] = { id = slLink, from = sub.pos, to = sl.pos, class = 'lv_drop', substation = sub.id, streetlight = sl.id }
            if setTimer then
                pcall(setTimer, sl.pos, timerSpec)
            end
        end
    end

    for _, xf in pairs(Electrician.transformers) do
        local sub = Electrician.substations[xf.substation]
        AddPowerNode(xf.pos, {
            kind = 'breaker',
            transformer = true,
            rating = xf.rating,
            tripDelay = 6,
            level = 0,
            on = true,
        })
        if sub then
            local linkId = 'mv_' .. xf.id
            LinkPower(linkId, sub.pos, xf.pos, { class = 'mv_feeder' })
            Electrician.links[linkId] = { id = linkId, from = sub.pos, to = xf.pos, class = 'mv_feeder', substation = sub.id, transformer = xf.id }
        end
    end

    print(('orp-electrician: city power grid online (%d substations, %d transformers)'):format(
        (function() local n = 0 for _ in pairs(Electrician.substations) do n = n + 1 end return n end)(),
        (function() local n = 0 for _ in pairs(Electrician.transformers) do n = n + 1 end return n end)()
    ))
end

function Electrician.getSubstationSnapshot(sub)
    local node = Electrician.gridEnabled and GetPowerNode(sub.pos) or nil
    local part = Electrician.gridEnabled and GetPowerPart(sub.pos) or nil
    local demand = part and (part.demand or 0) or 0
    local served = part and (part.served or 0) or 0
    local loadPct = sub.rating > 0 and math.min(100, math.floor((demand / sub.rating) * 100 + 0.5)) or 0
    local tripped = node and node.tripped == true or sub.tripped == true
    local online = Electrician.gridEnabled and (node and node.powered == true and not tripped) or (sub.on and not tripped)
    local windCount = 0
    for _, wf in pairs(Electrician.windFeeds) do
        if wf.substationId == sub.id then windCount = windCount + 1 end
    end
    return {
        id = sub.id,
        label = sub.label,
        district = sub.district,
        pos = sub.pos,
        rating = sub.rating,
        on = node and (node.on ~= false) or sub.on,
        online = online,
        tripped = tripped,
        shedding = part and part.shedding == true or false,
        demandWatts = math.floor(demand),
        servedWatts = math.floor(served),
        loadPercent = loadPct,
        windFeeds = windCount,
    }
end

function Electrician.getSubstations()
    local list = {}
    for _, sub in ipairs(Config.Substations or {}) do
        local st = Electrician.substations[sub.id]
        if st then
            list[#list + 1] = Electrician.getSubstationSnapshot(st)
        end
    end
    return list
end

function Electrician.getGridStatus()
    syncPlantFuel()
    local plant = Electrician.plant or {}
    local pNode = (Electrician.gridEnabled and plant.pos) and GetPowerNode(plant.pos) or nil
    local pPart = (Electrician.gridEnabled and plant.pos) and GetPowerPart(plant.pos) or nil
    local cap = math.max(1, tonumber(plant.capacityWh) or 1)
    local stored = math.max(0, tonumber(plant.storedWh) or 0)
    local fuelPct = math.min(100, math.floor((stored / cap) * 100 + 0.5))
    local subs = Electrician.getSubstations()
    local trippedCount, onlineCount = 0, 0
    for _, s in ipairs(subs) do
        if s.tripped then trippedCount = trippedCount + 1 end
        if s.online then onlineCount = onlineCount + 1 end
    end
    local windTotal = 0
    for _ in pairs(Electrician.windFeeds) do windTotal = windTotal + 1 end
    return {
        enabled = Electrician.gridEnabled,
        mode = Electrician.gridMode,
        plant = {
            id = plant.id,
            label = plant.label,
            pos = plant.pos,
            on = pNode and (pNode.on ~= false) or (plant.on ~= false),
            powered = pNode and pNode.powered == true or false,
            capacityWatts = plant.watts or 0,
            outputWatts = pNode and math.floor(pNode.outputWatts or 0) or (pPart and math.floor(pPart.output or 0) or 0),
            demandWatts = pPart and math.floor(pPart.demand or 0) or 0,
            servedWatts = pPart and math.floor(pPart.served or 0) or 0,
            shedding = pPart and pPart.shedding == true or false,
            storedWh = math.floor(stored),
            capacityWh = math.floor(cap),
            fuelPercent = fuelPct,
        },
        substations = subs,
        substationsOnline = onlineCount,
        substationsTotal = #subs,
        trippedBreakers = trippedCount,
        windFeeds = windTotal,
        activeFaults = Electrician.countActiveFaults and Electrician.countActiveFaults() or 0,
    }
end

function Electrician.toggleSubstation(source, subId, targetOn)
    if not Electrician.canControlGrid(source) then
        return false, 'Grid Chief clearance required for remote switching.'
    end
    local sub = Electrician.substations[subId]
    if not sub then return false, 'unknown substation' end
    local on = targetOn == true
    sub.on = on
    if on then sub.tripped = false end
    if Electrician.gridEnabled then
        local setSw = Electrician.native('SetPowerSwitch')
        local resetW = Electrician.native('ResetPowerWire')
        if on and resetW and Electrician.plant then
            pcall(resetW, Electrician.plant.pos, sub.pos)
        end
        if setSw then
            pcall(setSw, sub.pos, on)
        end
    end
    local actor = Electrician.nameOf(Electrician.charId(source))
    Electrician.log('job', ('%s remotely %s %s'):format(actor, on and 'energized' or 'tripped', sub.label))
    if not on then
        TriggerEvent('orp-electrician:gridOutage', {
            substationId = sub.id,
            district = sub.district,
            reason = 'remote_trip',
        })
    end
    return true, ('%s %s.'):format(sub.label, on and 'energized' or 'isolated')
end

function Electrician.togglePlant(source, targetOn)
    if not Electrician.canControlGrid(source) then
        return false, 'Grid Chief clearance required for power plant control.'
    end
    if not Electrician.plant then return false, 'no power plant configured' end
    local on = targetOn == true
    Electrician.plant.on = on
    if Electrician.gridEnabled then
        local setSw = Electrician.native('SetPowerSwitch')
        if setSw then pcall(setSw, Electrician.plant.pos, on) end
    end
    local actor = Electrician.nameOf(Electrician.charId(source))
    Electrician.log('job', ('%s remotely %s %s'):format(actor, on and 'started' or 'shut down', Electrician.plant.label))
    if not on then
        TriggerEvent('orp-electrician:gridOutage', {
            substationId = 'all',
            district = 'Citywide',
            reason = 'plant_shutdown',
        })
    end
    return true, ('%s %s.'):format(Electrician.plant.label, on and 'brought online' or 'shut down')
end

-- The plant takes one delivery at a time: the gas cans are taken by the game (TakeItem answers later), so a second
-- press meanwhile is refused. Without the cans the depot delivers for money. done(ok, message) is called once.
local unloading = nil

function Electrician.refuelPowerPlant(source, done)
    done = done or function() end
    if not Electrician.isOnDuty(source) and not Electrician.isStaff(source) then
        return done(false, 'You must be an on-duty electrician to refuel the power plant.')
    end
    if not Electrician.plant then return done(false, 'no power plant configured') end
    local p = GetPlayer(source)
    if not Electrician.isStaff(source) and (not p or not p.position or Electrician.dist3(p.position, Electrician.plant.pos) > 12.0) then
        return done(false, 'Move closer to the Municipal Power Plant fuel intake.')
    end
    if unloading then return done(false, 'A fuel delivery is being unloaded already.') end
    syncPlantFuel()
    local cfg = Config.PowerPlant or {}
    local addWh = tonumber(cfg.refuelWh) or 350000
    local stored, cap = Electrician.plant.storedWh, Electrician.plant.capacityWh
    if stored >= cap then
        return done(false, 'Power plant fuel reserves are already at 100%.')
    end
    -- A delivery pays its full reward, so it is only taken when all of it fits (an empty plant always takes one):
    -- otherwise refuelling a nearly full plant over and over would make money out of nothing.
    if stored > 0 and stored + addWh > cap then
        return done(false, ('The power plant is %d%% full (%d of %d kWh): a delivery of %d kWh fits from %d%% down.'):format(
            math.floor(stored / cap * 100), math.floor(stored / 1000), math.floor(cap / 1000), math.floor(addWh / 1000),
            math.max(0, math.floor((cap - addWh) / cap * 100))))
    end
    local cost = tonumber(cfg.refuelCost) or 250
    local gasNeed = tonumber(cfg.refuelGasCans) or 50
    local who = Electrician.charId(source)
    local token = {}
    unloading = token

    local function deliver(usedGas)
        if unloading ~= token then return end
        unloading = nil
        if not GetPlayer(source) then return done(false, 'the delivery was called off') end
        if not usedGas and cost > 0 then
            local okPay, err = Electrician.chargePlayer(who, cost, 'Power plant fuel delivery')
            if not okPay then
                return done(false, ('Need %d ammoGasCan or %s for fuel delivery (%s).'):format(gasNeed, Electrician.moneyStr(cost), tostring(err)))
            end
        end

        Electrician.plant.storedWh = math.min(Electrician.plant.capacityWh, Electrician.plant.storedWh + addWh)
        if Electrician.gridEnabled then
            local setNode = Electrician.native('SetPowerNode')
            local setSw = Electrician.native('SetPowerSwitch')
            if setNode then
                pcall(setNode, Electrician.plant.pos, { storedWh = Electrician.plant.storedWh })
            end
            if setSw and Electrician.plant.on then
                pcall(setSw, Electrician.plant.pos, true)
            end
        end
        Electrician.markDirty('grid')
        local reward = tonumber(cfg.refuelReward) or 180
        if Electrician.isOnDuty(source) and reward > 0 then
            Electrician.payElectrician(who, reward, 'Power plant refueling')
        end
        if Electrician.resolveFaultsByKind then
            Electrician.resolveFaultsByKind('low_plant_fuel', source)
        end
        Electrician.log('job', ('%s refueled %s (%d%% reserves)'):format(
            Electrician.nameOf(who),
            Electrician.plant.label,
            math.floor((Electrician.plant.storedWh / math.max(1, Electrician.plant.capacityWh)) * 100 + 0.5)
        ))
        if usedGas or cost <= 0 then
            return done(true, ('Power plant refueled (+%d kWh).'):format(math.floor(addWh / 1000)))
        end
        done(true, ('Power plant refueled (+%d kWh); without %d gas cans the depot delivered for %s.'):format(
            math.floor(addWh / 1000), gasNeed, Electrician.moneyStr(cost)))
    end

    if gasNeed <= 0 then return deliver(false) end
    -- TakeItem raises an error for an item the game does not know
    local asked = pcall(TakeItem, source, 'ammoGasCan', gasNeed, function(ok) deliver(ok == true) end)
    if not asked then deliver(false) end
end

function Electrician.registerWindFeed(nodeId, substationId)
    local pos = nil
    local key = nil
    if type(nodeId) == 'table' and type(nodeId.x) == 'number' and type(nodeId.y) == 'number' and type(nodeId.z) == 'number' then
        pos = { x = nodeId.x, y = nodeId.y, z = nodeId.z }
        key = Electrician.posKey(pos)
    elseif type(nodeId) == 'string' then
        local x, y, z = nodeId:match('^(-?%d+)_(-?%d+)_(-?%d+)$')
        if x then
            pos = { x = tonumber(x), y = tonumber(y), z = tonumber(z) }
            key = nodeId
        end
    end
    if not pos or not key then return false, 'invalid wind node position' end

    local sub = substationId and Electrician.substations[substationId] or Electrician.nearestSubstation(pos)
    if not sub then return false, 'no substation available' end

    local linkId = 'wind_' .. key
    Electrician.windFeeds[key] = {
        id = linkId,
        key = key,
        pos = pos,
        substationId = sub.id,
        registeredAt = os.time(),
    }
    if Electrician.gridEnabled then
        LinkPower(linkId, pos, sub.pos, { class = 'mv_feeder' })
    end
    Electrician.log('job', ('Registered wind feed %s -> %s'):format(key, sub.label))
    return true, sub.id
end
