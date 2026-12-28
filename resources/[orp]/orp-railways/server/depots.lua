local function ensureDepotRecord(depotId)
    local rec = Railways.depots[depotId]
    if not rec then
        rec = { slots = {} }
        Railways.depots[depotId] = rec
    end
    if type(rec.slots) ~= 'table' then rec.slots = {} end
    return rec
end

local function pruneExpiredRentals(depotId)
    local rec = Railways.depots[depotId]
    if not rec or type(rec.slots) ~= 'table' then return end
    local now = os.time()
    local changed = false
    for idx, slot in pairs(rec.slots) do
        if type(slot) == 'table' and slot.mode == 'rent' and slot.expiresAt and slot.expiresAt <= now then
            rec.slots[idx] = nil
            changed = true
        end
    end
    if changed then Railways.markDirty('depots') end
end

local function checkVehicleRequirements(source, def)
    if not def then return false, 'unknown rolling stock type' end
    local j = Railways.getJob(source)
    local minG = tonumber(def.minGrade) or 0
    if minG > 0 and not (j.name == (Config.Job or 'railways') and (j.boss or (j.grade or 0) >= minG)) then
        return false, ('requires %s grade %d or higher'):format(Config.Job or 'railways', minG)
    end
    if def.escortPermit then
        local esc = Config.Licenses and Config.Licenses.Escort
        if esc and esc.requiredForArmed and not Railways.hasLicense(source, esc.id) and not j.boss then
            return false, 'requires an ' .. (esc.label or 'Armored rail escort permit')
        end
    end
    return true
end

function Railways.getDepotOwner(depotId)
    pruneExpiredRentals(depotId)
    local rec = Railways.depots[depotId]
    if not rec or type(rec.slots) ~= 'table' then return nil end
    local owners = {}
    for idx, slot in pairs(rec.slots) do
        if type(slot) == 'table' and slot.owner then
            owners[idx] = {
                owner = slot.owner,
                ownerName = slot.ownerName or Railways.nameOf(slot.owner),
                mode = slot.mode,
                expiresAt = slot.expiresAt,
            }
        end
    end
    return owners
end

function Railways.playerHasDepotSlot(charId, depotId)
    pruneExpiredRentals(depotId)
    local rec = Railways.depots[depotId]
    if not rec or type(rec.slots) ~= 'table' then return nil end
    for idx, slot in pairs(rec.slots) do
        if type(slot) == 'table' and slot.owner == charId then
            return idx, slot
        end
    end
    return nil
end

function Railways.rentOrBuyDepotSlot(source, depotId, mode)
    local id = Railways.charId(source)
    if not id then return false, 'unknown character' end
    local cfg = Railways.getDepot(depotId)
    if not cfg then return false, 'unknown depot' end
    if mode ~= 'rent' and mode ~= 'buy' then return false, 'invalid mode' end

    pruneExpiredRentals(depotId)
    local rec = ensureDepotRecord(depotId)
    local existingIdx, existingSlot = Railways.playerHasDepotSlot(id, depotId)

    if mode == 'rent' then
        local price = cfg.rentPrice or 1200
        local hours = cfg.rentHours or 24
        if existingSlot then
            if existingSlot.mode == 'buy' then return false, 'you already own a slot at this depot' end
            local ok, err = Railways.chargePlayer(source, price, 'depot rent extend ' .. depotId, true)
            if not ok then return false, err end
            local base = math.max(os.time(), existingSlot.expiresAt or os.time())
            existingSlot.expiresAt = base + hours * 3600
            Railways.markDirty('depots')
            Railways.log('money', ('%s extended depot slot #%s at %s for %s'):format(Railways.nameOf(id), tostring(existingIdx), depotId, Railways.moneyStr(price)))
            return true, ('Extended depot slot #%s by %d hours.'):format(tostring(existingIdx), hours)
        end

        local freeIdx = nil
        for i = 1, (cfg.slots or 4) do
            if not rec.slots[i] then freeIdx = i; break end
        end
        if not freeIdx then return false, 'no free slots at this depot' end

        local ok, err = Railways.chargePlayer(source, price, 'depot rent ' .. depotId, true)
        if not ok then return false, err end

        rec.slots[freeIdx] = {
            owner = id,
            ownerName = Railways.nameOf(id),
            mode = 'rent',
            since = os.time(),
            expiresAt = os.time() + hours * 3600,
        }
        Railways.markDirty('depots')
        Railways.log('money', ('%s rented slot #%d at %s for %s'):format(Railways.nameOf(id), freeIdx, depotId, Railways.moneyStr(price)))
        return true, ('Rented slot #%d at %s for %s.'):format(freeIdx, cfg.label, Railways.moneyStr(price))
    end

    local buyPrice = cfg.buyPrice or 25000
    if existingSlot and existingSlot.mode == 'buy' then
        return false, 'you already own a slot at this depot'
    end

    local targetIdx = existingIdx
    if not targetIdx then
        for i = 1, (cfg.slots or 4) do
            if not rec.slots[i] then targetIdx = i; break end
        end
    end
    if not targetIdx then return false, 'no free slots at this depot' end

    local ok, err = Railways.chargePlayer(source, buyPrice, 'depot buy ' .. depotId, true)
    if not ok then return false, err end

    rec.slots[targetIdx] = {
        owner = id,
        ownerName = Railways.nameOf(id),
        mode = 'buy',
        since = os.time(),
        expiresAt = nil,
    }
    Railways.markDirty('depots')
    Railways.log('money', ('%s bought slot #%d at %s for %s'):format(Railways.nameOf(id), targetIdx, depotId, Railways.moneyStr(buyPrice)))
    return true, ('Purchased slot #%d at %s for %s.'):format(targetIdx, cfg.label, Railways.moneyStr(buyPrice))
end

function Railways.releaseDepotSlot(source, depotId)
    local id = Railways.charId(source)
    if not id then return false, 'unknown character' end
    local cfg = Railways.getDepot(depotId)
    if not cfg then return false, 'unknown depot' end
    local idx, slot = Railways.playerHasDepotSlot(id, depotId)
    if not idx or not slot then return false, 'you have no slot at this depot' end

    for _, unit in pairs(Railways.fleet) do
        if unit.owner == id and unit.depotId == depotId and unit.spawnedTrainId then
            return false, 'store your active train at this depot first'
        end
    end

    local refund = 0
    if slot.mode == 'buy' then
        refund = math.floor((cfg.buyPrice or 25000) * ((Config.RollingStock and Config.RollingStock.SellRefundPercent or 60) / 100))
        if refund > 0 then
            Railways.payPlayer(source, refund, 'depot sell ' .. depotId, 0)
        end
    end
    Railways.depots[depotId].slots[idx] = nil
    Railways.markDirty('depots')
    Railways.log('money', ('%s released slot #%d at %s (refund %s)'):format(Railways.nameOf(id), idx, depotId, Railways.moneyStr(refund)))
    return true, refund > 0 and ('Sold depot slot for %s.'):format(Railways.moneyStr(refund)) or 'Released rented depot slot.'
end

function Railways.buyTrainConsist(source, depotId, cartCount, label, locoType, wagonType)
    local id = Railways.charId(source)
    if not id then return false, 'unknown character' end
    local cfg = Railways.getDepot(depotId)
    if not cfg then return false, 'unknown depot' end
    local slotIdx = Railways.playerHasDepotSlot(id, depotId)
    if not slotIdx then return false, 'rent or buy a slot at this depot first' end

    local rs = Config.RollingStock or {}
    local maxCarts = rs.MaxCartsPerTrain or 8
    cartCount = math.max(0, math.min(maxCarts, math.floor(tonumber(cartCount) or 0)))

    local locoKey = type(locoType) == 'string' and locoType ~= '' and locoType or 'shunter'
    local locoDef = Railways.locoDef(locoKey)
    if not locoDef or locoDef.type ~= locoKey then return false, 'unknown locomotive type' end
    local okL, errL = checkVehicleRequirements(source, locoDef)
    if not okL then return false, errL end

    local wagonKey = type(wagonType) == 'string' and wagonType ~= '' and wagonType or 'minecart'
    local wagonDef = nil
    if cartCount > 0 then
        wagonDef = Railways.wagonDef(wagonKey)
        if not wagonDef then return false, 'unknown wagon type' end
        local okW, errW = checkVehicleRequirements(source, wagonDef)
        if not okW then return false, errW end
    end

    local cost = (locoDef.price or rs.ShunterPrice or 12000) + cartCount * ((wagonDef and wagonDef.price) or rs.MineCartPrice or 2500)
    local ok, err = Railways.chargePlayer(source, cost, 'buy train consist', true)
    if not ok then return false, err end

    local consist = { locoDef.type }
    for _ = 1, cartCount do
        consist[#consist + 1] = wagonDef.type
    end

    local fid = Railways.nextFleetId
    Railways.nextFleetId = fid + 1
    local cleanLabel = type(label) == 'string' and label:gsub('%c', ''):sub(1, 32) or ''
    if cleanLabel == '' then
        cleanLabel = ('%s #%d'):format(locoDef.label or 'Unit', fid)
    end

    local maxFuel = tonumber(locoDef.maxFuel) or 1000
    local startFuel = tonumber(locoDef.startFuel) or math.floor(maxFuel * 0.5)

    Railways.fleet[fid] = {
        id = fid,
        owner = id,
        ownerName = Railways.nameOf(id),
        depotId = depotId,
        label = cleanLabel,
        consist = consist,
        fuel = startFuel,
        maxFuel = maxFuel,
        condition = 100.0,
        spawnedTrainId = nil,
    }
    Railways.markDirty('fleet')
    Railways.log('money', ('%s bought consist #%d (%s: %s) at %s for %s'):format(
        Railways.nameOf(id), fid, cleanLabel, Railways.consistSummary(consist), depotId, Railways.moneyStr(cost)))
    return true, ('Purchased %s (%s) for %s.'):format(cleanLabel, Railways.consistSummary(consist), Railways.moneyStr(cost))
end

function Railways.cartKeys(unit)
    local keys = {}
    for i, ty in ipairs(unit.consist or {}) do
        keys[i] = Railways.isStorageCarType(ty) and ('orp-railways:%d:%d'):format(unit.id, i) or false
    end
    return keys
end

local function cargoIn(key)
    local items = key and Railways.d8Call('GetStorageByKey', key)
    return type(items) == 'table' and next(items) ~= nil
end

function Railways.modifyConsistCarts(source, fleetId, delta, wagonType)
    local id = Railways.charId(source)
    local unit = Railways.fleet[tonumber(fleetId)]
    if not id or not unit or unit.owner ~= id then return false, 'you do not own this train' end
    if unit.spawnedTrainId then return false, 'store the train in the depot before changing wagons' end

    local rs = Config.RollingStock or {}
    local maxCarts = rs.MaxCartsPerTrain or 8
    local currentCarts = math.max(0, #unit.consist - 1)
    if delta > 0 then
        if currentCarts >= maxCarts then return false, 'maximum wagons reached' end
        local key = type(wagonType) == 'string' and wagonType ~= '' and wagonType or 'minecart'
        local def = Railways.wagonDef(key)
        if not def then return false, 'unknown wagon type' end
        local okReq, errReq = checkVehicleRequirements(source, def)
        if not okReq then return false, errReq end
        local price = def.price or rs.MineCartPrice or 2500
        local ok, err = Railways.chargePlayer(source, price, 'buy rail wagon ' .. def.type, true)
        if not ok then return false, err end
        unit.consist[#unit.consist + 1] = def.type
        Railways.markDirty('fleet')
        return true, ('Added %s for %s.'):format(def.label or def.type, Railways.moneyStr(price))
    elseif delta < 0 then
        if currentCarts <= 0 then return false, 'no wagons to remove' end
        if cargoIn(Railways.cartKeys(unit)[#unit.consist]) then return false, 'the last wagon still holds cargo: take the train out and empty it first' end
        local removedType = table.remove(unit.consist, #unit.consist)
        local def = Railways.wagonDef(removedType)
        local basePrice = (def and def.price) or rs.MineCartPrice or 2500
        local refund = math.floor(basePrice * ((rs.SellRefundPercent or 60) / 100))
        if refund > 0 then Railways.payPlayer(source, refund, 'sell rail wagon ' .. tostring(removedType), 0) end
        Railways.markDirty('fleet')
        return true, ('Removed %s (refund %s).'):format((def and def.label) or tostring(removedType), Railways.moneyStr(refund))
    end
    return false, 'invalid wagon change'
end

function Railways.sellConsist(source, fleetId)
    local id = Railways.charId(source)
    local unit = Railways.fleet[tonumber(fleetId)]
    if not id or not unit or unit.owner ~= id then return false, 'you do not own this train' end
    if unit.spawnedTrainId then return false, 'store the train in the depot before selling it' end
    for _, key in ipairs(Railways.cartKeys(unit)) do
        if cargoIn(key) then
            return false, 'empty all wagon storage before selling this consist'
        end
    end
    local rs = Config.RollingStock or {}
    local total = 0
    for i, ty in ipairs(unit.consist or {}) do
        if i == 1 then
            local ld = Railways.locoDef(ty)
            total = total + ((ld and ld.price) or rs.ShunterPrice or 12000)
        else
            local wd = Railways.wagonDef(ty)
            total = total + ((wd and wd.price) or rs.MineCartPrice or 2500)
        end
    end
    local refund = math.floor(total * ((rs.SellRefundPercent or 60) / 100))
    local label = unit.label
    Railways.fleet[tonumber(fleetId)] = nil
    Railways.markDirty('fleet')
    if refund > 0 then
        Railways.payPlayer(source, refund, 'sell train consist', 0)
    end
    Railways.log('money', ('%s sold consist #%s (%s) for %s'):format(Railways.nameOf(id), tostring(fleetId), tostring(label), Railways.moneyStr(refund)))
    return true, ('Sold %s for %s.'):format(tostring(label), Railways.moneyStr(refund))
end

function Railways.spawnFleetTrain(source, fleetId)
    local id = Railways.charId(source)
    local unit = Railways.fleet[tonumber(fleetId)]
    if not id or not unit or unit.owner ~= id then return false, 'you do not own this train' end
    local out = Railways.syncFleet()[unit.id]
    if unit.spawnedTrainId then
        return false, 'train is already out on the network (#' .. tostring(unit.spawnedTrainId) .. ')'
    end

    local drvLic = Config.Licenses and Config.Licenses.Driver
    if drvLic and drvLic.requiredForDriving and not Railways.hasLicense(source, drvLic.id) then
        return false, 'you need a ' .. (drvLic.label or 'train driver licence') .. ' to operate locomotives'
    end

    local depot = Railways.getDepot(unit.depotId)
    if not depot then return false, 'depot not found' end
    local sp = depot.spawnPos or depot.pos
    local radius = (Config.RollingStock and Config.RollingStock.SpawnTrackRadius) or 20.0
    local tp = FindTrack(vector3(sp.x, sp.y, sp.z), radius)
    if not tp then
        return false, 'no railway track found near ' .. depot.label .. ' spawn point'
    end

    if out and #out.cars > 0 then
        local ids = {}
        for _, c in ipairs(out.cars) do
            if Railways.carHoldsItems(c) then
                return false, ('a wagon of this train still stands on the track with cargo (train #%d); empty it first'):format(c.train)
            end
            ids[#ids + 1] = c.id
        end
        local ok, why = Railways.d8Call('RemoveManagedCars', ids)
        if not ok then return false, tostring(why or 'could not bring back a wagon that was left behind') end
    end

    local ld = Railways.locoDef(unit.consist and unit.consist[1] or 'shunter')
    local maxFuel = unit.maxFuel or (ld and ld.maxFuel) or 1000
    unit.maxFuel = maxFuel

    local tid, err = Railways.d8Call('SpawnManagedTrain', unit.consist, tp, {
        owner = GetPlayerSteamId(source),
        fuel = math.min(maxFuel, unit.fuel or math.floor(maxFuel * 0.5)),
        maxFuel = maxFuel,
        handbrake = true,
        persist = false,
        storageKeys = Railways.cartKeys(unit),
        reuse = false,
        meta = {
            orpFleetId = unit.id,
            depotId = unit.depotId,
            ownerCharId = id,
            label = unit.label,
        },
    })
    if not tid then
        return false, tostring(err or 'failed to spawn train')
    end

    Railways.trainCondition[tid] = unit.condition or 100.0
    Railways.syncFleet()
    local live = GetTrain(tid)
    if live and live.front then
        Railways.trainLastPos[tid] = { x = live.front.x, y = live.front.y, z = live.front.z }
    end
    Railways.markDirty('fleet')
    Railways.log('job', ('%s spawned %s (%s, train #%d) at %s'):format(
        Railways.nameOf(id), unit.label, Railways.consistSummary(unit.consist), tid, depot.label))
    local loaded = 0
    for _, key in ipairs(Railways.cartKeys(unit)) do if cargoIn(key) then loaded = loaded + 1 end end
    local note = loaded > 0 and (' %d wagon(s) still hold their cargo.'):format(loaded) or ''
    return true, ('Spawned %s as Train #%d.'):format(unit.label, tid) .. note, tid
end

function Railways.storeFleetTrain(source, fleetId)
    local id = Railways.charId(source)
    local unit = Railways.fleet[tonumber(fleetId)]
    if not id or not unit or unit.owner ~= id then return false, 'you do not own this train' end
    local here = Railways.syncFleet()[unit.id]
    local tid = unit.spawnedTrainId
    if not tid or not here then return false, 'train is already stored' end
    local driver = Railways.d8Call('GetTrainDriver', tid)
    if driver and driver ~= source then return false, 'someone else is driving it' end

    local depot = Railways.getDepot(unit.depotId)
    local live = GetTrain(tid)
    if live and math.abs(tonumber(live.speedKmh) or 0) > 2 then return false, 'bring the train to a stop first' end
    local ids, left, locos = {}, 0, 0
    local at = live and live.front
    for _, c in ipairs(live and live.cars or {}) do if c.loco then locos = locos + 1 end end
    for _, c in ipairs(here.cars) do
        if c.train == tid then
            if Railways.carHoldsItems(c) then return false, 'unload the wagons before you store the train' end
            ids[#ids + 1] = c.id
            if c.loco then at = GetTrainCarPosition(tid, c.index) or at end
        else
            left = left + 1
        end
    end
    if at and depot then
        local sp = depot.spawnPos or depot.pos
        local maxRange = (Config.RollingStock and Config.RollingStock.StoreRange) or 35.0
        if Railways.dist3(at, sp) > maxRange then
            return false, ('bring Train #%d within %d m of %s to store it'):format(tid, math.floor(maxRange), depot.label)
        end
    end

    local fuel = Railways.d8Call('GetTrainFuel', tid)
    if type(fuel) == 'number' then unit.fuel = math.min(unit.maxFuel or 1000, fuel / math.max(1, locos)) end
    Railways.saveConditions(tid)

    local ok, why = Railways.d8Call('RemoveManagedCars', ids)
    Railways.syncFleet()
    if not ok or unit.spawnedTrainId then return false, tostring(why or 'could not store the train') end
    Railways.markDirty('fleet')
    local note = left > 0 and (' %d wagon(s) stayed behind on the track and come back when you take it out again.'):format(left) or ''
    return true, ('Stored %s in %s.'):format(unit.label, depot and depot.label or unit.depotId) .. note
end

local function ownUnitHere(source)
    local id, p = Railways.charId(source), GetPlayer(source)
    if not id or not p or not p.position then return nil end
    local best, bestD = nil, 20.0
    for fid, here in pairs(Railways.fleetOnTrack()) do
        local unit = Railways.fleet[fid]
        if unit and unit.owner == id then
            for _, c in ipairs(here.cars) do
                local at = GetTrainCarPosition(c.train, c.index)
                local d = at and Railways.dist3(p.position, at)
                if d and d < bestD then best, bestD = unit, d end
            end
        end
    end
    return best
end

local function lentNames(unit)
    local names = {}
    for id, name in pairs(type(unit.lent) == 'table' and unit.lent or {}) do names[#names + 1] = type(name) == 'string' and name or id end
    table.sort(names)
    return names
end

function Railways.lendTrain(source, who)
    local unit = ownUnitHere(source)
    if not unit then return false, 'stand next to your own train' end
    if who == '' then
        local names = lentNames(unit)
        return true, #names > 0 and ('%s is lent to: %s. /railunlend <player> ends it.'):format(unit.label, table.concat(names, ', '))
            or ('%s is lent to nobody. /raillend <player> lets someone drive it.'):format(unit.label)
    end
    local want, hit, many = who:lower(), nil, false
    for _, src in ipairs(GetPlayers() or {}) do
        local id, p = Railways.charId(src), GetPlayer(src)
        local names = { id and Railways.nameOf(id):lower() or '', p and p.name and p.name:lower() or '' }
        if src == tonumber(who) or names[1] == want or names[2] == want then hit, many = src, false break end
        if names[1]:find(want, 1, true) or names[2]:find(want, 1, true) then many = hit ~= nil hit = src end
    end
    if many then return false, 'more than one player has that in their name' end
    local id = hit and Railways.charId(hit)
    if not id then return false, 'no such player here now' end
    if id == unit.owner then return false, 'it is yours already' end
    unit.lent = type(unit.lent) == 'table' and unit.lent or {}
    unit.lent[id] = Railways.nameOf(id)
    Railways.markDirty('fleet')
    Railways.notify(hit, ('%s lends you %s: you may drive it.'):format(Railways.nameOf(unit.owner), unit.label), 'success')
    return true, ('%s may now drive %s.'):format(unit.lent[id], unit.label)
end

function Railways.unlendTrain(source, who)
    local unit = ownUnitHere(source)
    if not unit then return false, 'stand next to your own train' end
    local want, ended = who:lower(), {}
    for id, name in pairs(type(unit.lent) == 'table' and unit.lent or {}) do
        if want == '' or tostring(name):lower():find(want, 1, true) then ended[#ended + 1] = id end
    end
    if #ended == 0 then return false, ('%s is not lent to them'):format(unit.label) end
    for _, id in ipairs(ended) do unit.lent[id] = nil end
    if next(unit.lent) == nil then unit.lent = nil end
    Railways.markDirty('fleet')
    return true, ('%s is no longer lent to %d player(s).'):format(unit.label, #ended)
end

function Railways.carHoldsItems(car)
    if not Railways.isStorageCarType(car.type) then return false end
    local items = Railways.d8Call('GetCartStorage', car.train, car.index)
    return type(items) == 'table' and next(items) ~= nil
end

function Railways.findNearestTrainForPlayer(source, maxRange)
    local p = GetPlayer(source)
    if not p or not p.position then return nil end
    local bestTid, bestD = nil, maxRange or 25.0
    for _, tid in ipairs(GetTrains() or {}) do
        local drv = Railways.d8Call('GetTrainDriver', tid)
        if drv == source then return tid, 0 end
        local live = GetTrain(tid)
        for i, c in ipairs(live and live.cars or {}) do
            local cp = c.loco and GetTrainCarPosition(tid, i)
            local d = cp and Railways.dist3(p.position, cp)
            if d and d < bestD then bestTid, bestD = tid, d end
        end
    end
    return bestTid, bestD
end

function Railways.nearFuelPump(pos)
    local range = (Config.Fuel and Config.Fuel.PumpRange) or 25.0
    for _, d in ipairs(Config.Depots or {}) do
        if d.fuelPos and Railways.dist3(pos, d.fuelPos) <= range then return d.label end
    end
    for _, st in ipairs(Railways.allStations()) do
        if st.fuelPos and Railways.dist3(pos, st.fuelPos) <= range then return st.label end
    end
    return nil
end

function Railways.nearRepairBay(pos)
    local range = (Config.Maintenance and Config.Maintenance.RepairRange) or 30.0
    for _, d in ipairs(Config.Depots or {}) do
        local rp = d.repairPos or d.pos
        if rp and Railways.dist3(pos, rp) <= range then return d.label end
    end
    return nil
end

function Railways.refuelTrainPaid(source, trainId, units)
    local p = GetPlayer(source)
    if not p or not p.position then return false, 'player position unavailable' end
    local tid = tonumber(trainId) or Railways.findNearestTrainForPlayer(source, (Config.Fuel and Config.Fuel.PumpRange) or 25.0)
    if not tid then return false, 'no locomotive nearby' end

    local live = GetTrain(tid)
    if not live or not live.front then return false, 'train not found' end
    local pumpLabel = Railways.nearFuelPump(live.front) or Railways.nearFuelPump(p.position)
    if not pumpLabel then return false, 'move locomotive near a depot or station fuel pump' end

    local curFuel, maxFuel = Railways.d8Call('GetTrainFuel', tid)
    if type(curFuel) ~= 'number' then return false, 'could not read locomotive fuel' end
    maxFuel = tonumber(maxFuel) or 1000
    local missing = math.max(0, maxFuel - curFuel)
    if missing < 1 then return false, 'fuel tank is already full' end

    local want
    if units == 'full' then
        want = missing
    else
        want = tonumber(units)
        if not want or want <= 0 then
            want = math.min(missing, (Config.Fuel and Config.Fuel.DefaultRefuelUnits) or 250)
        else
            want = math.min(missing, want)
        end
    end
    want = math.ceil(want)
    local pricePer = (Config.Fuel and Config.Fuel.PricePerUnit) or 2
    local cost = math.max(1, math.floor(want * pricePer))

    local ok, err = Railways.chargePlayer(source, cost, 'rail refuel', Config.Fuel and Config.Fuel.UseBankFirst ~= false)
    if not ok then return false, err end

    local newFuel = math.min(maxFuel, curFuel + want)
    Railways.d8Call('SetTrainFuel', tid, newFuel)
    Railways.saveConditions(tid)

    Railways.log('money', ('%s refuelled Train #%d (+%d units) at %s for %s'):format(Railways.nameOf(Railways.charId(source)), tid, want, pumpLabel, Railways.moneyStr(cost)))
    return true, ('Refuelled Train #%d (+%d units, now %d/%d) for %s.'):format(tid, want, math.floor(newFuel), math.floor(maxFuel), Railways.moneyStr(cost))
end

function Railways.repairTrainPaid(source, trainId)
    local p = GetPlayer(source)
    if not p or not p.position then return false, 'player position unavailable' end
    local tid = tonumber(trainId) or Railways.findNearestTrainForPlayer(source, (Config.Maintenance and Config.Maintenance.RepairRange) or 30.0)
    if not tid then return false, 'no locomotive nearby' end

    local live = GetTrain(tid)
    if not live or not live.front then return false, 'train not found' end
    local bayLabel = Railways.nearRepairBay(live.front) or Railways.nearRepairBay(p.position)
    if not bayLabel then return false, 'move locomotive near a depot maintenance bay' end

    local cond = Railways.trainCondition[tid] or 100.0
    local damage = math.max(0, 100.0 - cond)
    if damage < 1.0 then return false, 'locomotive is already in top condition' end

    local costPer = (Config.Maintenance and Config.Maintenance.RepairCostPerPercent) or 35
    damage = 0
    for _, c in ipairs(live.cars or {}) do
        if c.loco and c.id then damage = damage + math.max(0, 100.0 - (Railways.carCondition[c.id] or 100.0)) end
    end
    local cost = math.max(10, math.floor(damage * costPer))
    local ok, err = Railways.chargePlayer(source, cost, 'rail maintenance', true)
    if not ok then return false, err end

    Railways.trainCondition[tid] = 100.0
    Railways.saveConditions(tid)

    if live.derailed then
        RerailTrain(tid)
    end

    Railways.log('money', ('%s repaired Train #%d (+%.0f%%) at %s for %s'):format(Railways.nameOf(Railways.charId(source)), tid, damage, bayLabel, Railways.moneyStr(cost)))
    return true, ('Serviced Train #%d to 100%% condition for %s.'):format(tid, Railways.moneyStr(cost))
end

function Railways.applyTrainWear(trainId, amount, reason)
    if not trainId or (amount or 0) <= 0 then return end
    -- d8-rails already took what a blow costs off the same health
    if reason ~= 'distance' and Railways.d8Health() then return Railways.saveConditions(trainId) end
    local cur = Railways.trainCondition[trainId]
    if cur == nil then cur = 100.0 end
    local live, nextCond = GetTrain(trainId), nil
    for _, c in ipairs(live and live.cars or {}) do
        if c.loco and c.id then
            local ld = Railways.locoDef(c.type)
            local scale = (reason == 'distance' and ld and tonumber(ld.wearScale)) or 1.0
            local now = Railways.carCondition[c.id] or 100.0
            local v = math.max(0.0, now - amount * scale)
            -- a burnt out one is towed along: it has nothing left to wear, and any health given to it would undo the wreck
            if now > 0 then Railways.carCondition[c.id] = v end
            nextCond = math.min(nextCond or v, v)
        end
    end
    if not nextCond then return end
    Railways.saveConditions(trainId)

    local warnAt = (Config.Maintenance and Config.Maintenance.WarningThreshold) or 35
    local breakAt = (Config.Maintenance and Config.Maintenance.BreakdownThreshold) or 5
    local drv = Railways.d8Call('GetTrainDriver', trainId)
    if nextCond <= breakAt then
        SetTrainControl(trainId, { throttle = 0, brake = 1, handbrake = true, cruiseKmh = false })
        if drv and cur > breakAt then
            Railways.notify(drv, ('Train #%d broke down (%.0f%% condition)! Repair at a depot.'):format(trainId, nextCond), 'error')
        end
        if cur > breakAt and Railways.broadcastDispatchAlert then
            Railways.broadcastDispatchAlert(('Train #%d mechanical breakdown (%s, %.0f%%).'):format(trainId, tostring(reason or 'wear'), nextCond))
        end
    elseif nextCond <= warnAt and cur > warnAt and drv then
        Railways.notify(drv, ('Train #%d condition low (%.0f%%). Schedule depot maintenance.'):format(trainId, nextCond), 'warning')
    end
end

function Railways.buyLicense(source, which)
    local licCfg = nil
    if which == 'driver' then
        licCfg = Config.Licenses and Config.Licenses.Driver
    elseif which == 'escort' then
        licCfg = Config.Licenses and Config.Licenses.Escort
    elseif which == 'dispatcher' then
        licCfg = Config.Licenses and Config.Licenses.Dispatcher
    end
    if not licCfg then return false, 'unknown licence type' end

    if (which == 'dispatcher' or which == 'escort') and licCfg.minGrade then
        local j = Railways.getJob(source)
        if j.name ~= (Config.Job or 'railways') or (not j.boss and (j.grade or 0) < licCfg.minGrade) then
            return false, ('requires %s grade %d or higher'):format(Config.Job or 'railways', licCfg.minGrade)
        end
    end

    if Railways.hasLicense(source, licCfg.id) then
        return false, 'you already hold this licence'
    end

    local cost = licCfg.cost or 1500
    local ok, err = Railways.chargePlayer(source, cost, 'licence ' .. licCfg.id, true)
    if not ok then return false, err end

    local gok, gerr = Railways.grantLicense(source, licCfg.id, 'depot_office')
    if not gok then
        Railways.payPlayer(source, cost, 'licence refund', 0)
        return false, gerr
    end

    Railways.log('job', ('%s purchased %s for %s'):format(Railways.nameOf(Railways.charId(source)), licCfg.label, Railways.moneyStr(cost)))
    return true, ('Issued %s for %s.'):format(licCfg.label, Railways.moneyStr(cost))
end

CreateThread(function()
    while true do
        Wait(2000)
        local wearPerKm = (Config.Maintenance and Config.Maintenance.WearPerKm) or 3.5
        local breakAt = (Config.Maintenance and Config.Maintenance.BreakdownThreshold) or 5
        for _, tid in ipairs(GetTrains() or {}) do
            local live = GetTrain(tid)
            if live and live.front then
                if Railways.trainCondition[tid] == nil then
                    Railways.trainCondition[tid] = 100.0
                end
                local prev = Railways.trainLastPos[tid]
                if prev then
                    local moved = Railways.dist3(prev, live.front)
                    if moved > 0.5 and moved < 200.0 then
                        Railways.applyTrainWear(tid, (moved / 1000.0) * wearPerKm, 'distance')
                    end
                end
                Railways.trainLastPos[tid] = { x = live.front.x, y = live.front.y, z = live.front.z }
                if (Railways.trainCondition[tid] or 100.0) <= breakAt and ((live.throttle or 0) > 0.05 or (live.cruiseKmh and live.cruiseKmh > 0)) then
                    SetTrainControl(tid, { throttle = 0, brake = 1, handbrake = true, cruiseKmh = false })
                end
            end
        end
    end
end)
