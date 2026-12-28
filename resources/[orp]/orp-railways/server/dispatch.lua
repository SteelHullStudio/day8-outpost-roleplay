function Railways.initConfiguredBarriers()
    for _, b in ipairs(Config.Barriers or {}) do
        if b.pos then
            local bid = Railways.d8Call('SpawnManagedBarrier', b.pos, b.yaw or 0, {
                kind = b.kind or 'road',
                name = b.name or b.id or 'Crossing',
                closed = b.closed == true,
            })
            if bid then
                Railways.barriers['b:' .. tostring(bid)] = {
                    key = 'b:' .. tostring(bid),
                    barrierId = bid,
                    markerId = nil,
                    name = b.name or b.id or ('Barrier #' .. tostring(bid)),
                    closed = b.closed == true,
                    pos = b.pos,
                }
            end
        end
    end
end

AddEventHandler('onResourceStop', function(name)
    if name ~= GetCurrentResourceName() then return end
    for _, rec in pairs(Railways.barriers) do
        if rec.barrierId then Railways.d8Call('RemoveManagedBarrier', rec.barrierId) end
    end
    local remove = rawget(_G, 'RemoveTrackMarker')
    if remove then
        for _, mid in pairs(Railways.stationMarkers) do pcall(remove, mid) end
    end
end)

function Railways.trackBarrierMarker(markerId, state)
    if not markerId then return end
    local m = GetTrackMarker(markerId)
    local key = 'm:' .. tostring(markerId)
    local rec = Railways.barriers[key]
    if not rec then
        rec = {
            key = key,
            barrierId = nil,
            markerId = markerId,
            name = (m and m.name) or ('Crossing #' .. tostring(markerId)),
            pos = m and m.position or nil,
        }
        Railways.barriers[key] = rec
    end
    rec.state = state or (m and m.state) or 'open'
    rec.closed = (rec.state == 'closed' or rec.state == 'closing')
    if m and m.name then rec.name = m.name end
end

function Railways.remoteToggleSwitch(source, pieceId, branch)
    if not Railways.isDispatcher(source) then
        return false, 'dispatcher permissions required'
    end
    local pid = tonumber(pieceId)
    if not pid then return false, 'invalid switch id' end
    local piece = GetTrackPiece(pid)
    if not piece or (piece.branches or 1) <= 1 then
        return false, 'track piece #' .. tostring(pid) .. ' is not a switch'
    end

    local nextBranch = tonumber(branch)
    if not nextBranch then
        local cur = GetSwitch(pid) or piece.branch or 1
        nextBranch = (cur % piece.branches) + 1
    end

    local ok = Railways.d8Call('SetManagedSwitch', pid, nextBranch)
    if not ok then
        ok = SetSwitch(pid, nextBranch)
    end
    if not ok then return false, 'failed to throw switch #' .. tostring(pid) end

    Railways.log('job', ('Dispatcher %s threw switch #%d to branch %d'):format(Railways.nameOf(Railways.charId(source)), pid, nextBranch))
    return true, ('Switch #%d set to branch %d.'):format(pid, nextBranch)
end

function Railways.remoteToggleBarrier(source, key, closed)
    if not Railways.isDispatcher(source) then
        return false, 'dispatcher permissions required'
    end
    local rec = Railways.barriers[tostring(key)]
    if not rec then return false, 'barrier not found' end

    local wantClosed = closed
    if wantClosed == nil then
        wantClosed = not rec.closed
    end

    local ok = false
    if rec.barrierId then
        ok = Railways.d8Call('ToggleBarrier', rec.barrierId, wantClosed) == true
    elseif rec.markerId then
        ok = SetRailBarrier(rec.markerId, wantClosed) == true
    end
    if not ok then return false, 'failed to toggle barrier' end

    rec.closed = wantClosed
    rec.state = wantClosed and 'closed' or 'open'
    Railways.log('job', ('Dispatcher %s set barrier %s to %s'):format(Railways.nameOf(Railways.charId(source)), rec.name, wantClosed and 'closed' or 'open'))
    return true, ('%s %s.'):format(rec.name, wantClosed and 'closed' or 'opened')
end

function Railways.remoteRerailTrain(source, trainId)
    if not Railways.isDispatcher(source) then
        return false, 'dispatcher permissions required'
    end
    local tid = tonumber(trainId)
    local live = tid and GetTrain(tid)
    if not live then return false, 'train not found' end
    if not live.derailed then return false, 'train #' .. tostring(tid) .. ' is not derailed' end
    local ok = RerailTrain(tid)
    if not ok then return false, 'failed to rerail train #' .. tostring(tid) end
    local drv = Railways.d8Call('GetTrainDriver', tid)
    if drv then
        Railways.notify(drv, ('Dispatch rerailed Train #%d.'):format(tid), 'success')
    end
    Railways.log('job', ('Dispatcher %s rerailed Train #%d'):format(Railways.nameOf(Railways.charId(source)), tid))
    return true, ('Rerailed Train #%d.'):format(tid)
end

function Railways.remoteEmergencyStop(source, trainId)
    if not Railways.isDispatcher(source) then
        return false, 'dispatcher permissions required'
    end
    local tid = tonumber(trainId)
    local live = tid and GetTrain(tid)
    if not live then return false, 'train not found' end
    SetTrainControl(tid, { throttle = 0, brake = 1, handbrake = true, cruiseKmh = false })
    local drv = Railways.d8Call('GetTrainDriver', tid)
    if drv then
        Railways.notify(drv, ('EMERGENCY STOP ordered by Rail Dispatch on Train #%d!'):format(tid), 'error')
    end
    Railways.log('job', ('Dispatcher %s triggered emergency stop on Train #%d'):format(Railways.nameOf(Railways.charId(source)), tid))
    return true, ('Emergency brake applied to Train #%d.'):format(tid)
end

function Railways.broadcastDispatchAlert(message, senderSource)
    local text = tostring(message or ''):gsub('%c', ' '):sub(1, 160)
    if text == '' then return false, 'alert message is empty' end

    if senderSource then
        if not Railways.isDispatcher(senderSource) then
            return false, 'dispatcher permissions required'
        end
        local now = os.time()
        local cd = (Config.Dispatcher and Config.Dispatcher.AlertCooldownSeconds) or 10
        if Railways.alertCooldown[senderSource] and (now - Railways.alertCooldown[senderSource]) < cd then
            return false, 'wait a moment before sending another alert'
        end
        Railways.alertCooldown[senderSource] = now
    end

    local c = Railways.core()
    local recipients = {}
    if c then
        local ok, list = pcall(function() return c:GetPlayersOnDuty(Config.Job or 'railways') end)
        if ok and type(list) == 'table' then recipients = list end
    end
    for _, src in ipairs(recipients) do
        Railways.notify(src, '[Rail Dispatch] ' .. text, 'warning')
    end
    if senderSource then
        Railways.log('job', ('Dispatch alert by %s: %s'):format(Railways.nameOf(Railways.charId(senderSource)), text))
    end
    return true, ('Sent alert to %d on-duty staff.'):format(#recipients)
end

local function assignmentLabelForTrain(tid)
    for _, c in pairs(Railways.contracts) do
        if c.status == 'active' and c.trainId == tid then
            return ('Freight #%d -> %s'):format(c.id, c.destinationLabel or c.destination)
        end
    end
    for _, rt in pairs(Railways.driverRoutes) do
        if rt.trainId == tid then
            return ('Route: %s (%d/%d)'):format(rt.label, rt.legIndex or 1, #(rt.stations or {}))
        end
    end
    return nil
end

function Railways.buildPanelPayload(source, tab)
    local id = Railways.charId(source)
    local job = Railways.getJob(source)
    local isEmp = job.name == (Config.Job or 'railways')
    local onDuty = isEmp and Railways.isOnDuty(source) or false
    local isDisp = Railways.isDispatcher(source)

    local drvLicCfg = Config.Licenses and Config.Licenses.Driver or { id = 'rail_driver', label = 'Train driver licence', cost = 1500 }
    local escLicCfg = Config.Licenses and Config.Licenses.Escort or { id = 'rail_escort', label = 'Armored rail escort permit', cost = 2500, minGrade = 2 }
    local dispLicCfg = Config.Licenses and Config.Licenses.Dispatcher or { id = 'rail_dispatcher', label = 'Rail dispatcher licence', cost = 3500, minGrade = 2 }

    local depotsOut = {}
    for _, d in ipairs(Config.Depots or {}) do
        local owners = Railways.getDepotOwner(d.id) or {}
        local used = 0
        local mySlot = nil
        for idx, slot in pairs(owners) do
            used = used + 1
            if slot.owner == id then
                mySlot = { index = idx, mode = slot.mode, expiresAt = slot.expiresAt }
            end
        end
        depotsOut[#depotsOut + 1] = {
            id = d.id,
            label = d.label,
            slots = d.slots or 4,
            usedSlots = used,
            rentPrice = d.rentPrice or 1200,
            rentHours = d.rentHours or 24,
            buyPrice = d.buyPrice or 25000,
            mySlot = mySlot,
        }
    end

    local myFleet = {}
    for _, u in pairs(Railways.fleet) do
        if u.owner == id then
            local liveFuel = u.fuel or 500
            local liveMaxFuel = u.maxFuel or 1000
            local liveCond = u.condition or 100
            if u.spawnedTrainId then
                local f, mf = Railways.d8Call('GetTrainFuel', u.spawnedTrainId)
                if type(f) == 'number' then liveFuel = f end
                if type(mf) == 'number' then liveMaxFuel = mf end
                if Railways.trainCondition[u.spawnedTrainId] ~= nil then
                    liveCond = Railways.trainCondition[u.spawnedTrainId]
                end
            end
            myFleet[#myFleet + 1] = {
                id = u.id,
                depotId = u.depotId,
                label = u.label,
                consist = u.consist,
                summary = Railways.consistSummary(u.consist),
                carts = math.max(0, #(u.consist or {}) - 1),
                fuel = math.floor(liveFuel),
                maxFuel = math.floor(liveMaxFuel),
                condition = math.floor(liveCond),
                spawnedTrainId = u.spawnedTrainId,
            }
        end
    end
    table.sort(myFleet, function(a, b) return a.id < b.id end)

    local trainsOut = {}
    for _, tid in ipairs(GetTrains() or {}) do
        local st = Railways.d8Call('GetTrainState', tid) or GetTrain(tid)
        if st then
            local drvSrc = st.driver or Railways.d8Call('GetTrainDriver', tid)
            local drvName = drvSrc and Railways.nameOf(Railways.charId(drvSrc)) or nil
            local gunners, passengers = Railways.getTrainCrew(tid)
            trainsOut[#trainsOut + 1] = {
                id = tid,
                speedKmh = math.floor(math.abs(st.speedKmh or 0) + 0.5),
                cars = st.cars and #st.cars or 1,
                summary = Railways.consistSummary(st.cars),
                fuel = math.floor(st.fuel or 0),
                maxFuel = math.floor(st.maxFuel or 1000),
                condition = math.floor(Railways.trainCondition[tid] or 100),
                derailed = st.derailed == true,
                driver = drvName,
                gunners = #gunners,
                passengers = #passengers,
                assignment = assignmentLabelForTrain(tid),
                x = st.front and math.floor(st.front.x) or 0,
                z = st.front and math.floor(st.front.z) or 0,
            }
        end
    end
    table.sort(trainsOut, function(a, b) return a.id < b.id end)

    local switchesOut = {}
    local barriersOut = {}
    if isDisp then
        for _, pid in ipairs(GetTrackPieces() or {}) do
            local piece = GetTrackPiece(pid)
            if piece and (piece.branches or 1) > 1 then
                switchesOut[#switchesOut + 1] = {
                    id = pid,
                    name = piece.name or ('Switch #' .. tostring(pid)),
                    branch = GetSwitch(pid) or piece.branch or 1,
                    branches = piece.branches,
                    x = piece.position and math.floor(piece.position.x) or 0,
                    z = piece.position and math.floor(piece.position.z) or 0,
                }
            end
        end
        table.sort(switchesOut, function(a, b) return a.id < b.id end)

        for _, b in pairs(Railways.barriers) do
            if b.markerId then
                local m = GetTrackMarker(b.markerId)
                if m then
                    b.state = m.state
                    b.closed = (m.state == 'closed' or m.state == 'closing')
                end
            end
            barriersOut[#barriersOut + 1] = {
                key = b.key,
                name = b.name,
                closed = b.closed == true,
                state = b.state or (b.closed and 'closed' or 'open'),
            }
        end
        table.sort(barriersOut, function(a, b) return a.key < b.key end)
    end

    local nearestTid = Railways.findNearestTrainForPlayer(source, 30.0)
    local p = GetPlayer(source)
    local nearPump = p and p.position and (Railways.nearFuelPump(p.position) ~= nil) or false
    local nearRepair = p and p.position and (Railways.nearRepairBay(p.position) ~= nil) or false
    local stats = Railways.getStats(id)
    local now = os.time()
    local tkt = id and Railways.tickets[id]
    local ticketLeft = (tkt and tkt.expiresAt and tkt.expiresAt > now) and math.ceil((tkt.expiresAt - now) / 60) or 0

    return {
        tab = tab or (isDisp and 'dispatch' or 'contracts'),
        now = now,
        currency = Config.Currency or '$',
        player = {
            name = Railways.nameOf(id),
            job = job.name,
            jobLabel = job.label,
            grade = job.grade or 0,
            gradeLabel = job.gradeLabel or '',
            isEmployee = isEmp,
            onDuty = onDuty,
            isDispatcher = isDisp,
            hasDriverLicense = Railways.hasLicense(source, drvLicCfg.id),
            hasEscortLicense = Railways.hasLicense(source, escLicCfg.id),
            hasDispatcherLicense = Railways.hasLicense(source, dispLicCfg.id),
            nearestTrainId = nearestTid,
            nearFuelPump = nearPump,
            nearRepairBay = nearRepair,
            ticketMinutesLeft = ticketLeft,
            streakBonusPct = Railways.streakBonusPercent(id),
        },
        stats = stats,
        licenses = {
            driver = { label = drvLicCfg.label, cost = drvLicCfg.cost or 1500 },
            escort = { label = escLicCfg.label, cost = escLicCfg.cost or 2500, minGrade = escLicCfg.minGrade or 2 },
            dispatcher = { label = dispLicCfg.label, cost = dispLicCfg.cost or 3500, minGrade = dispLicCfg.minGrade or 2 },
        },
        catalog = {
            locomotives = Railways.locoCatalog(),
            wagons = Railways.wagonCatalog(),
        },
        prices = {
            shunter = (Config.RollingStock and Config.RollingStock.ShunterPrice) or 12000,
            minecart = (Config.RollingStock and Config.RollingStock.MineCartPrice) or 2500,
            maxCarts = (Config.RollingStock and Config.RollingStock.MaxCartsPerTrain) or 8,
            fuelPerUnit = (Config.Fuel and Config.Fuel.PricePerUnit) or 2,
            repairPerPct = (Config.Maintenance and Config.Maintenance.RepairCostPerPercent) or 35,
            ticketPrice = (Config.Crew and Config.Crew.TicketPrice) or 75,
        },
        contracts = Railways.getPublicContracts(),
        activeContract = Railways.getActiveContractForDriver(id),
        activeRoute = Railways.driverRoutes[id],
        routes = Config.Routes or {},
        stations = Railways.allStations(),
        depots = depotsOut,
        fleet = myFleet,
        trains = trainsOut,
        switches = switchesOut,
        barriers = barriersOut,
    }
end
