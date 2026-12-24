local function activeFaultCount()
    local n = 0
    for _, f in pairs(Electrician.faults) do
        if f.status ~= 'resolved' then n = n + 1 end
    end
    return n
end

Electrician.countActiveFaults = activeFaultCount

local function findActiveFaultAt(kind, targetId)
    for _, f in pairs(Electrician.faults) do
        if f.status ~= 'resolved' and f.kind == kind and f.targetId == targetId then
            return f
        end
    end
    return nil
end

local function faultBlipId(id)
    return 'orpe:fault:' .. tostring(id)
end

local function clearFaultWorldMarkers(id)
    local rmInt = Electrician.native('RemoveInteraction')
    local rmBlip = Electrician.native('RemoveBlip')
    if rmInt then pcall(rmInt, faultBlipId(id)) end
    if rmBlip then pcall(rmBlip, faultBlipId(id)) end
end

local function addFaultWorldMarkers(fault)
    AddInteraction(faultBlipId(fault.id), {
        pos = { x = fault.pos.x, y = fault.pos.y + 1.0, z = fault.pos.z },
        radius = (Config.Faults and Config.Faults.RepairDistance) or 6.0,
        text = 'Press {key} to repair: ' .. fault.label,
        cooldownMs = 1000,
    })
    local addBlip = Electrician.native('AddBlip')
    if Config.Blips and addBlip then
        pcall(addBlip, faultBlipId(fault.id), {
            pos = fault.pos,
            label = 'Grid Fault: ' .. fault.label,
            icon = Config.FaultBlipSprite or 'ui_game_symbol_exclamation',
        })
    end
end

function Electrician.createFault(spec)
    if type(spec) ~= 'table' or not spec.pos then return nil end
    if spec.targetId and findActiveFaultAt(spec.kind, spec.targetId) then
        return nil
    end
    local cfgTypes = Config.Faults and Config.Faults.Types or {}
    local tdef = cfgTypes[spec.kind] or {}
    local id = Electrician.nextFaultId
    Electrician.nextFaultId = id + 1

    local fault = {
        id = id,
        kind = spec.kind or 'substation_fuse',
        label = spec.label or tdef.label or 'Grid Fault',
        description = spec.description or tdef.description or 'Inspect and repair the electrical fault.',
        district = spec.district or 'Navezgane',
        targetId = spec.targetId,
        pos = { x = spec.pos.x, y = spec.pos.y, z = spec.pos.z },
        fromPos = spec.fromPos,
        reward = tonumber(spec.reward) or tonumber(tdef.reward) or 250,
        repairItem = spec.repairItem ~= nil and spec.repairItem or tdef.repairItem,
        repairItemCount = tonumber(spec.repairItemCount) or tonumber(tdef.repairItemCount) or 0,
        status = 'open',
        claimedBy = nil,
        claimedName = nil,
        createdAt = os.time(),
    }
    Electrician.faults[id] = fault

    if Electrician.gridEnabled and spec.tripNode then
        local setSw = Electrician.native('SetPowerSwitch')
        if setSw then pcall(setSw, fault.pos, false) end
        fault.tripped = true
        if fault.targetId and Electrician.substations[fault.targetId] then
            Electrician.substations[fault.targetId].tripped = true
        end
    end

    addFaultWorldMarkers(fault)

    Electrician.notifyElectricians(('GRID ALERT [%s]: %s — open %s for GPS.'):format(fault.district, fault.label, Electrician.tabletHint()), 'warning')
    Electrician.log('job', ('Fault #%d created (%s at %s)'):format(id, fault.label, fault.district))
    TriggerEvent('orp-electrician:faultCreated', id, fault)
    Electrician.faultsChanged()
    if spec.causesOutage then
        TriggerEvent('orp-electrician:gridOutage', {
            faultId = id,
            substationId = fault.targetId,
            district = fault.district,
            reason = fault.kind,
        })
    end
    return fault
end

function Electrician.claimFault(source, faultId)
    if not Electrician.isOnDuty(source) and not Electrician.isStaff(source) then
        return false, 'Clock on duty as an electrician first.'
    end
    local f = Electrician.faults[tonumber(faultId)]
    if not f or f.status == 'resolved' then return false, 'fault not found' end
    local cid = Electrician.charId(source)
    if Electrician.claimedByOther(f, cid) and not Electrician.isStaff(source) then
        return false, 'Already claimed by ' .. tostring(f.claimedName or f.claimedBy)
    end
    f.claimedBy = cid
    f.claimedName = Electrician.nameOf(cid)
    f.status = 'claimed'
    Electrician.faultsChanged(source)
    if Electrician.sendWaypoint(source, f.pos, f.label) then
        return true, ('Claimed fault #%d: GPS set to %s.'):format(f.id, f.district)
    end
    return true, ('Claimed fault #%d in %s.'):format(f.id, f.district)
end

-- done(ok, message) is called once, when the parts were taken (TakeItem answers later) or the repair was refused.
function Electrician.repairFault(source, faultId, done)
    done = done or function() end
    local staff = Electrician.isStaff(source)
    if not Electrician.isOnDuty(source) and not staff then
        return done(false, 'Clock on duty as an electrician to perform repairs.')
    end
    local f = Electrician.faults[tonumber(faultId)]
    if not f or f.status == 'resolved' then return done(false, 'fault already resolved') end
    local cid = Electrician.charId(source)
    if not staff and Electrician.claimedByOther(f, cid) then
        return done(false, ('Fault #%d is claimed by %s.'):format(f.id, tostring(f.claimedName or f.claimedBy)))
    end
    local p = GetPlayer(source)
    local maxDist = (Config.Faults and Config.Faults.RepairDistance) or 8.0
    if not staff and (not p or not p.position or Electrician.dist3(p.position, f.pos) > maxDist + 2.0) then
        return done(false, 'You must be at the fault site to repair it.')
    end

    if f.kind == 'low_plant_fuel' then
        return Electrician.refuelPowerPlant(source, done)
    end
    -- one repair at a time per fault: a second press while the game takes the parts is refused
    if f.repairing then return done(false, ('Fault #%d is being repaired already.'):format(f.id)) end
    local need = (not staff and f.repairItem and (tonumber(f.repairItemCount) or 0) > 0) and tonumber(f.repairItemCount) or 0

    local function complete()
        f.repairing = nil
        if f.status == 'resolved' then
            -- resolved in the meantime: the parts go back
            if need > 0 then pcall(GiveItem, source, f.repairItem, need) end
            return done(false, 'fault already resolved')
        end
        if Electrician.gridEnabled then
            local resetW = Electrician.native('ResetPowerWire')
            local setSw = Electrician.native('SetPowerSwitch')
            if resetW and f.fromPos then
                pcall(resetW, f.fromPos, f.pos)
            end
            if setSw then
                pcall(setSw, f.pos, true)
            end
        end

        if f.targetId and Electrician.substations[f.targetId] then
            Electrician.substations[f.targetId].tripped = false
            Electrician.substations[f.targetId].on = true
        end
        if f.targetId and Electrician.transformers[f.targetId] then
            Electrician.transformers[f.targetId].tripped = false
            Electrician.transformers[f.targetId].condition = 100
            Electrician.markDirty('grid')
        end

        f.status = 'resolved'
        f.resolvedAt = os.time()
        f.resolvedBy = cid
        clearFaultWorldMarkers(f.id)

        Electrician.payElectrician(cid, f.reward, 'Grid repair: ' .. f.label)
        local actor = Electrician.nameOf(cid)
        Electrician.log('job', ('%s resolved fault #%d (%s, %s) — paid %s'):format(actor, f.id, f.label, f.district, Electrician.moneyStr(f.reward)))
        Electrician.notifyElectricians(('GRID RESTORED: %s resolved %s in %s.'):format(actor, f.label, f.district), 'success')
        TriggerEvent('orp-electrician:faultResolved', f.id, f.resolvedBy, f)
        Electrician.faultsChanged(source)
        done(true, ('Fault repaired! Earned %s.'):format(Electrician.moneyStr(f.reward)))
    end

    if need == 0 then return complete() end
    f.repairing = source
    -- TakeItem raises an error for an item the game does not know
    local asked, err = pcall(TakeItem, source, f.repairItem, need, function(ok)
        if not ok then
            f.repairing = nil
            return done(false, ('Need %dx %s to complete this repair.'):format(need, f.repairItem))
        end
        complete()
    end)
    if not asked then
        f.repairing = nil
        done(false, 'Not repaired: ' .. tostring(err))
    end
end

function Electrician.resolveFaultsByKind(kind, source)
    local changed = false
    for _, f in pairs(Electrician.faults) do
        if f.status ~= 'resolved' and f.kind == kind then
            changed = true
            f.status = 'resolved'
            f.resolvedAt = os.time()
            f.resolvedBy = source and Electrician.charId(source) or 'system'
            clearFaultWorldMarkers(f.id)
            TriggerEvent('orp-electrician:faultResolved', f.id, f.resolvedBy, f)
        end
    end
    if changed then Electrician.faultsChanged() end
end

function Electrician.repairNearestFault(source, done)
    done = done or function() end
    local p = GetPlayer(source)
    if not p or not p.position then return done(false, 'position unavailable') end
    local best, bestDist = nil, 999999
    for _, f in pairs(Electrician.faults) do
        if f.status ~= 'resolved' then
            local d = Electrician.dist3(p.position, f.pos)
            if d < bestDist then
                best = f
                bestDist = d
            end
        end
    end
    if not best then return done(false, 'no active grid faults') end
    local maxDist = (Config.Faults and Config.Faults.RepairDistance) or 8.0
    if bestDist > maxDist + 2.0 and not Electrician.isStaff(source) then
        return done(false, ('Nearest fault (%s) is %dm away.'):format(best.label, math.floor(bestDist)))
    end
    return Electrician.repairFault(source, best.id, done)
end

function Electrician.getActiveFaults()
    local list = {}
    for _, f in pairs(Electrician.faults) do
        if f.status ~= 'resolved' then
            list[#list + 1] = {
                id = f.id,
                kind = f.kind,
                label = f.label,
                description = f.description,
                district = f.district,
                targetId = f.targetId,
                pos = f.pos,
                reward = f.reward,
                repairItem = f.repairItem,
                repairItemCount = f.repairItemCount,
                status = f.status,
                claimedBy = f.claimedBy,
                claimedName = f.claimedName,
                createdAt = f.createdAt,
            }
        end
    end
    table.sort(list, function(a, b) return a.id < b.id end)
    return list
end

function Electrician.maybeGenerateFault()
    if not (Config.Faults and Config.Faults.Enabled) then return end
    if #Electrician.getOnlineElectricians(true) == 0 then return end
    if activeFaultCount() >= (Config.Faults.MaxActive or 4) then return end
    if math.random() > (Config.Faults.ChancePerCheck or 0.45) then return end

    local candidates = {}
    for _, sub in pairs(Electrician.substations) do
        candidates[#candidates + 1] = {
            kind = 'substation_fuse',
            targetId = sub.id,
            district = sub.district,
            pos = sub.pos,
            fromPos = Electrician.plant and Electrician.plant.pos or nil,
            tripNode = true,
            causesOutage = true,
        }
    end
    for _, xf in pairs(Electrician.transformers) do
        local sub = Electrician.substations[xf.substation]
        candidates[#candidates + 1] = {
            kind = 'transformer_overheat',
            targetId = xf.id,
            district = sub and sub.district or 'Distribution',
            pos = xf.pos,
            fromPos = sub and sub.pos or nil,
            tripNode = false,
            causesOutage = false,
        }
        candidates[#candidates + 1] = {
            kind = 'downed_feeder',
            targetId = xf.id,
            district = sub and sub.district or 'Feeder Line',
            pos = xf.pos,
            fromPos = sub and sub.pos or nil,
            tripNode = true,
            causesOutage = false,
        }
    end
    for _, sl in pairs(Electrician.streetlights) do
        local sub = Electrician.substations[sl.substation]
        candidates[#candidates + 1] = {
            kind = 'streetlight_relay',
            targetId = sl.id,
            district = sub and sub.district or 'Streetlights',
            pos = sl.pos,
            fromPos = sub and sub.pos or nil,
            tripNode = true,
            causesOutage = false,
        }
    end
    if #candidates == 0 then return end
    local pick = candidates[math.random(1, #candidates)]
    Electrician.createFault(pick)
end

function Electrician.handlePowerBreakerTripped(pos)
    if type(pos) ~= 'table' then return end
    local key = Electrician.posKey(pos)
    for _, sub in pairs(Electrician.substations) do
        if Electrician.posKey(sub.pos) == key then
            sub.tripped = true
            Electrician.createFault({
                kind = 'substation_fuse',
                targetId = sub.id,
                district = sub.district,
                pos = sub.pos,
                fromPos = Electrician.plant and Electrician.plant.pos or nil,
                causesOutage = true,
            })
            return
        end
    end
    for _, xf in pairs(Electrician.transformers) do
        if Electrician.posKey(xf.pos) == key then
            xf.tripped = true
            local sub = Electrician.substations[xf.substation]
            Electrician.createFault({
                kind = 'downed_feeder',
                targetId = xf.id,
                district = sub and sub.district or 'Feeder',
                pos = xf.pos,
                fromPos = sub and sub.pos or nil,
            })
            return
        end
    end
end

function Electrician.handlePowerSourceEmpty(pos)
    if type(pos) ~= 'table' or not Electrician.plant then return end
    if Electrician.posKey(pos) == Electrician.posKey(Electrician.plant.pos) then
        Electrician.plant.storedWh = 0
        Electrician.markDirty('grid')
        Electrician.createFault({
            kind = 'low_plant_fuel',
            targetId = Electrician.plant.id,
            district = 'Power Plant',
            pos = Electrician.plant.pos,
            causesOutage = true,
        })
    end
end

function Electrician.handlePowerPartChanged(part)
    if type(part) ~= 'table' then return end
    if part.shedding == true then
        Electrician.notifyElectricians(('GRID BROWNOUT: Serving %dW of %dW demand — check load in %s.'):format(
            math.floor(part.served or 0), math.floor(part.demand or 0), Electrician.tabletHint()
        ), 'warning')
    end
end

function Electrician.createWorkOrder(spec)
    if type(spec) ~= 'table' then return nil, 'invalid work order' end
    local openCount = 0
    local citizenCount = 0
    for _, o in pairs(Electrician.workOrders) do
        if o.status == 'open' or o.status == 'claimed' then
            openCount = openCount + 1
            if spec.requesterId and o.requesterId == spec.requesterId then
                citizenCount = citizenCount + 1
            end
        end
    end
    local maxOpen = (Config.WorkOrders and Config.WorkOrders.MaxOpen) or 20
    local maxPer = (Config.WorkOrders and Config.WorkOrders.MaxPerCitizen) or 3
    if openCount >= maxOpen then return nil, 'work order queue is full' end
    if spec.requesterId and citizenCount >= maxPer then return nil, 'you already have the maximum open work orders' end

    local types = Config.WorkOrders and Config.WorkOrders.Types or {}
    -- an unknown type (or none, or a table from a client) becomes the default type
    local typeId = type(spec.type) == 'string' and types[spec.type] and spec.type or nil
    if not typeId and types.install_panel then typeId = 'install_panel' end
    if not typeId then
        for k in pairs(types) do if not typeId or tostring(k) < tostring(typeId) then typeId = k end end
    end
    local tdef = typeId and types[typeId] or { label = 'Electrical Service', suggestedFee = 350 }
    -- the fee the customer agrees to: what the invoice will ask, so nan, infinity, a negative or a huge fee is refused
    local fee
    if spec.fee == nil then
        fee = tonumber(tdef.suggestedFee) or tonumber(Config.WorkOrders and Config.WorkOrders.DefaultFee) or 350
    else
        local maxFee = tonumber(Config.WorkOrders and Config.WorkOrders.MaxFee) or 15000
        fee = Electrician.whole(spec.fee)
        if not fee or fee < 0 or fee > maxFee then
            return nil, ('the fee must be between %s and %s'):format(Electrician.moneyStr(0), Electrician.moneyStr(maxFee))
        end
    end
    local id = Electrician.nextOrderId
    Electrician.nextOrderId = id + 1

    local order = {
        id = id,
        type = typeId or 'install_panel',
        typeLabel = tdef.label or 'Electrical Service',
        requesterId = spec.requesterId,
        requesterName = spec.requesterName or (spec.requesterId and Electrician.nameOf(spec.requesterId)) or 'City Dispatch',
        propertyId = spec.propertyId,
        notes = Electrician.cleanText(spec.notes, 140, tdef.label),
        pos = spec.pos,
        fee = math.max(0, math.floor(fee)),
        status = 'open',
        claimedBy = nil,
        claimedName = nil,
        createdAt = os.time(),
    }
    Electrician.workOrders[id] = order
    Electrician.markDirty('workOrders')

    Electrician.notifyElectricians(('NEW WORK ORDER #%d: %s (%s) — %s'):format(
        id, order.typeLabel, order.requesterName, Electrician.moneyStr(order.fee)
    ), 'info')
    Electrician.log('job', ('Work order #%d submitted by %s: %s'):format(id, order.requesterName, order.typeLabel))
    Electrician.faultsChanged(spec.source)
    return order
end

function Electrician.claimWorkOrder(source, orderId)
    if not Electrician.isOnDuty(source) and not Electrician.isStaff(source) then
        return false, 'Clock on duty as an electrician to claim work orders.'
    end
    local o = Electrician.workOrders[tonumber(orderId)]
    if not o or o.status == 'completed' or o.status == 'cancelled' then return false, 'work order unavailable' end
    local cid = Electrician.charId(source)
    if Electrician.claimedByOther(o, cid) and not Electrician.isStaff(source) then
        return false, 'Already claimed by ' .. tostring(o.claimedName or o.claimedBy)
    end
    o.claimedBy = cid
    o.claimedName = Electrician.nameOf(cid)
    o.status = 'claimed'
    Electrician.markDirty('workOrders')
    Electrician.faultsChanged(source)
    if o.pos then
        Electrician.sendWaypoint(source, o.pos, 'Work Order #' .. o.id)
    end
    local reqSrc = o.requesterId and Electrician.sourceOf(o.requesterId) or nil
    if reqSrc then
        Electrician.notify(reqSrc, ('Electrician %s accepted your work order #%d.'):format(o.claimedName, o.id), 'info')
    end
    return true, ('Claimed work order #%d.'):format(o.id)
end

-- The invoice is the fee the order was made with (what the customer agreed to), never an amount from the page.
function Electrician.completeWorkOrder(source, orderId)
    if not Electrician.isOnDuty(source) and not Electrician.isStaff(source) then
        return false, 'Clock on duty as an electrician.'
    end
    local o = Electrician.workOrders[tonumber(orderId)]
    if not o or o.status == 'completed' or o.status == 'cancelled' then return false, 'work order unavailable' end
    local cid = Electrician.charId(source)
    if Electrician.claimedByOther(o, cid) and not Electrician.isStaff(source) then
        return false, 'This work order is claimed by another electrician.'
    end

    local amount = math.max(0, math.floor(tonumber(o.fee) or 0))
    local reason = ('Work Order #%d: %s'):format(o.id, o.typeLabel)
    local billedMsg = ''
    if amount > 0 and o.requesterId == cid then
        -- one's own order pays nothing: the city does not pay for it, and nobody can invoice themselves
        billedMsg = ' It was your own order: nobody pays for it.'
    elseif amount > 0 and o.requesterId then
        if Electrician.resourceStarted('orp-billing') then
            local b = Electrician.billing()
            local ok, sent, res = pcall(function() return b:SendBill(source, o.requesterId, amount, reason) end)
            if not ok then return false, 'Invoice not sent: ' .. tostring(sent) end
            if sent ~= true then return false, 'Invoice not sent: ' .. tostring(res or 'refused') end
            billedMsg = (' Invoice of %s sent to %s.'):format(Electrician.moneyStr(amount), o.requesterName)
            local reqSrc = Electrician.sourceOf(o.requesterId)
            if reqSrc then
                Electrician.notify(reqSrc, ('Electrical invoice #%s (%s): %s. Use /bills to pay.'):format(tostring(res), Electrician.moneyStr(amount), reason), 'info')
            end
        else
            -- without orp-billing the customer pays the fee of their own order directly; the electrician and the
            -- society share it (no money is made)
            local okCharge, err = Electrician.chargePlayer(o.requesterId, amount, 'Electrical work order #' .. o.id)
            if okCharge then
                Electrician.payElectrician(cid, amount, 'Work order #' .. o.id, true)
                billedMsg = (' %s paid %s.'):format(o.requesterName, Electrician.moneyStr(amount))
            else
                billedMsg = (' %s could not pay %s (%s).'):format(o.requesterName, Electrician.moneyStr(amount), tostring(err))
            end
        end
    elseif amount > 0 then
        -- an order of the city (made by another resource, without a requester): the city pays
        Electrician.payElectrician(cid, amount, 'City work order #' .. o.id)
        billedMsg = (' Paid %s.'):format(Electrician.moneyStr(amount))
    end

    o.status = 'completed'
    o.completedAt = os.time()
    o.completedBy = cid
    Electrician.markDirty('workOrders')

    local reqSrc = o.requesterId and Electrician.sourceOf(o.requesterId) or nil
    if reqSrc then
        Electrician.notify(reqSrc, ('Work order #%d (%s) has been completed.'):format(o.id, o.typeLabel), 'success')
    end
    Electrician.log('job', ('%s completed work order #%d (%s)'):format(Electrician.nameOf(cid), o.id, o.typeLabel))
    TriggerEvent('orp-electrician:workOrderCompleted', o.id, cid, o)
    Electrician.faultsChanged(source)
    return true, ('Work order #%d completed.%s'):format(o.id, billedMsg)
end

function Electrician.cancelWorkOrder(source, orderId)
    local o = Electrician.workOrders[tonumber(orderId)]
    if not o or o.status == 'completed' or o.status == 'cancelled' then return false, 'work order unavailable' end
    local cid = Electrician.charId(source)
    local isOwner = o.requesterId == cid
    local isBoss = Electrician.canControlGrid(source)
    if not isOwner and not isBoss then
        return false, 'Only the requester or Grid Chief can cancel this work order.'
    end
    o.status = 'cancelled'
    Electrician.markDirty('workOrders')
    Electrician.faultsChanged(source)
    return true, ('Work order #%d cancelled.'):format(o.id)
end

function Electrician.getOpenWorkOrders()
    local list = {}
    for _, o in pairs(Electrician.workOrders) do
        if o.status == 'open' or o.status == 'claimed' then
            list[#list + 1] = o
        end
    end
    table.sort(list, function(a, b) return a.id < b.id end)
    return list
end

-- Open faults kept through an ensure (state.lua saves them on stop): back on the map, claims kept, and a node the
-- fault had switched off goes off again (the grid was rebuilt switched on).
function Electrician.restoreFaults()
    local saved = Electrician.savedFaults
    Electrician.savedFaults = nil
    if type(saved) ~= 'table' or type(saved.items) ~= 'table' then return end
    local setSw = Electrician.native('SetPowerSwitch')
    for _, f in pairs(saved.items) do
        local id = type(f) == 'table' and tonumber(f.id) or nil
        if id and f.status ~= 'resolved' and type(f.pos) == 'table' and not Electrician.faults[id] then
            f.id = id
            f.repairing = nil
            Electrician.faults[id] = f
            Electrician.nextFaultId = math.max(Electrician.nextFaultId, id + 1)
            if f.tripped and Electrician.gridEnabled then
                if setSw then pcall(setSw, f.pos, false) end
                if f.targetId and Electrician.substations[f.targetId] then
                    Electrician.substations[f.targetId].tripped = true
                end
            end
            addFaultWorldMarkers(f)
        end
    end
    Electrician.nextFaultId = math.max(Electrician.nextFaultId, tonumber(saved.nextId) or 1)
end
