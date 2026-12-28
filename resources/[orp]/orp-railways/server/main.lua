do
    local _, old = RailTargets.Blocks(Config.TargetBlocks)
    if #old > 0 then
        print(('TargetBlocks.%s had block names the game does not have; using the current ones. Set them in config.lua.')
            :format(table.concat(old, ' and TargetBlocks.')))
    end
end

local function sendPanel(source, tab)
    if type(source) ~= 'number' or source <= 0 or not GetPlayer(source) then return end
    local payload = Railways.buildPanelPayload(source, tab)
    Railways.panelOpen[source] = tab or Railways.panelOpen[source] or payload.tab
    TriggerClientEvent('orp-railways:showPanel', source, payload)
end

local function toggleDuty(source)
    if not Railways.hasJob(source) then
        return false, 'you must have the ' .. (Config.Job or 'railways') .. ' job (/jobs at the job centre)'
    end
    local c = Railways.core()
    if not c then return false, 'orp-core unavailable' end
    local currently = Railways.isOnDuty(source)
    local ok, err = pcall(function() return c:SetDuty(source, not currently) end)
    if not ok then return false, tostring(err) end
    local nowOn = Railways.isOnDuty(source)
    return true, nowOn and 'You are now on duty for Railways.' or 'You are now off duty.'
end

local function openContextMenu(source, title, subtitle, items)
    local ok, opened = pcall(function()
        return exports['orp-target']:OpenMenu(source, {
            title = title,
            subtitle = subtitle,
            items = items,
            checkCommands = false,
        })
    end)
    return ok and opened == true
end

local function registerInteractionsAndBlips()
    local addBlip = rawget(_G, 'AddBlip')
    for _, d in ipairs(Config.Depots or {}) do
        if d.pos then
            AddInteraction('orpr:depot:' .. d.id, {
                pos = { x = d.pos.x, y = d.pos.y + 1.0, z = d.pos.z },
                radius = 3.5,
                text = 'Press {key} for ' .. d.label,
                cooldownMs = 800,
            })
            if Config.Blips and addBlip then
                addBlip('orpr:depot:' .. d.id, {
                    pos = d.pos,
                    label = d.label,
                    sprite = Config.DepotBlipSprite or 'ui_game_symbol_wrench',
                })
            end
        end
        if d.fuelPos then
            AddInteraction('orpr:fuel:' .. d.id, {
                pos = { x = d.fuelPos.x, y = d.fuelPos.y + 1.0, z = d.fuelPos.z },
                radius = 4.0,
                text = 'Press {key} to refuel locomotive (' .. d.label .. ')',
                cooldownMs = 1000,
            })
        end
        if d.repairPos then
            AddInteraction('orpr:repair:' .. d.id, {
                pos = { x = d.repairPos.x, y = d.repairPos.y + 1.0, z = d.repairPos.z },
                radius = 4.0,
                text = 'Press {key} for locomotive maintenance (' .. d.label .. ')',
                cooldownMs = 1000,
            })
        end
    end

    for _, st in ipairs(Railways.allStations()) do
        local bp = st.boardPos or st.pos
        if bp then
            AddInteraction('orpr:station:' .. st.id, {
                pos = { x = bp.x, y = bp.y + 1.0, z = bp.z },
                radius = 3.5,
                text = 'Press {key} for ' .. st.label .. ' Station Board',
                cooldownMs = 800,
            })
            if Config.Blips and addBlip then
                addBlip('orpr:station:' .. st.id, {
                    pos = st.pos,
                    label = st.label,
                    sprite = Config.StationBlipSprite or 'ui_game_symbol_map_bed',
                })
            end
        end
        if st.fuelPos then
            AddInteraction('orpr:stfuel:' .. st.id, {
                pos = { x = st.fuelPos.x, y = st.fuelPos.y + 1.0, z = st.fuelPos.z },
                radius = 4.0,
                text = 'Press {key} to refuel locomotive (' .. st.label .. ')',
                cooldownMs = 1000,
            })
        end
    end
end

CreateThread(function()
    Wait(250)
    for _ = 1, 120 do
        local ok, ready = pcall(function() return exports['d8-rails']:IsReady() end)
        if not ok or ready ~= false then break end
        Wait(250)
    end
    Railways.loadAll()
    Railways.registerStationMarkers()
    Railways.initConfiguredBarriers()
    Railways.seedAutoContracts()
    registerInteractionsAndBlips()

    local tick = 0
    while true do
        Wait(2000)
        tick = tick + 1
        if tick % 3 == 0 then
            Railways.syncFleet()
            for tid in pairs(Railways.activeTrains) do Railways.saveConditions(tid) end
            Railways.saveAll(false)
            Railways.registerStationMarkers()
        end
        if tick % 30 == 0 then
            Railways.seedAutoContracts()
        end
        for src, tab in pairs(Railways.panelOpen) do
            if GetPlayer(src) then
                if tab == 'dispatch' then
                    sendPanel(src, tab)
                end
            else
                Railways.panelOpen[src] = nil
            end
        end
    end
end)

AddEventHandler('trainArrived', function(trainId, markerId, name)
    local stationId = Railways.stationByMarker[markerId]
    if not stationId and type(name) == 'string' then
        for _, st in ipairs(Railways.allStations()) do
            if st.label == name or st.id == name then
                stationId = st.id
                break
            end
        end
    end
    if stationId then
        Railways.settleArrival(trainId, stationId, nil)
    end
end)

AddEventHandler('trainCollided', function(trainId, other, kmh)
    local speed = math.abs(tonumber(kmh) or 0)
    if speed <= ((Config.Maintenance and Config.Maintenance.CouplingSpeedKmh) or 8) then return end
    local perKmh = (Config.Maintenance and Config.Maintenance.CollisionWearPerKmh) or 1.2
    Railways.applyTrainWear(trainId, speed * perKmh, 'collision')
    if tonumber(other) and other > 0 then Railways.applyTrainWear(other, speed * perKmh, 'collision') end
    if speed >= 12 then
        Railways.log('job', ('Train #%d collision at %d km/h (condition %.0f%%)'):format(trainId, math.floor(speed), Railways.trainCondition[trainId] or 100))
        Railways.broadcastDispatchAlert(('Train #%d reported collision at %d km/h.'):format(trainId, math.floor(speed)))
    end
end)

AddEventHandler('trainDerailed', function(trainId, kmh)
    local wear = (Config.Maintenance and Config.Maintenance.DerailWear) or 18.0
    Railways.applyTrainWear(trainId, wear, 'derailment')
    Railways.log('job', ('Train #%d derailed at %d km/h (condition %.0f%%)'):format(trainId, math.floor(kmh or 0), Railways.trainCondition[trainId] or 100))
    Railways.broadcastDispatchAlert(('Train #%d derailed at %d km/h!'):format(trainId, math.floor(kmh or 0)))
end)

AddEventHandler('railBarrierChanged', function(markerId, state)
    Railways.trackBarrierMarker(markerId, state)
end)

AddEventHandler('d8-rails:driverEntered', function(source, trainId)
    local drvLic = Config.Licenses and Config.Licenses.Driver
    if drvLic and drvLic.requiredForDriving and not Railways.hasLicense(source, drvLic.id) then
        Railways.notify(source, 'Notice: You do not hold a ' .. (drvLic.label or 'train driver licence') .. '. Purchase one at any rail depot.', 'warning')
    end
    local cond = Railways.trainCondition[trainId]
    if cond and cond <= ((Config.Maintenance and Config.Maintenance.WarningThreshold) or 35) then
        Railways.notify(source, ('Train #%d condition is %.0f%%. Visit a depot for maintenance.'):format(trainId, cond), 'warning')
    end
end)

AddEventHandler('d8-rails:passengerEntered', function(source, trainId, carIndex)
    Railways.setCrewMember(trainId, 'passenger', source, true, carIndex)
end)

AddEventHandler('d8-rails:passengerExited', function(source, trainId)
    Railways.setCrewMember(trainId, 'passenger', source, false)
end)

AddEventHandler('d8-rails:gunnerEntered', function(source, trainId, carIndex)
    Railways.setCrewMember(trainId, 'gunner', source, true, carIndex)
end)

AddEventHandler('d8-rails:gunnerExited', function(source, trainId)
    Railways.setCrewMember(trainId, 'gunner', source, false)
end)

AddEventHandler('d8-rails:trainDeleted', function(trainId)
    Railways.trainLastPos[trainId] = nil
    Railways.trainCrew[trainId] = nil
    Railways.syncFleet()
end)

local function trainsChanged(a, b)
    Railways.trainLastPos[a], Railways.trainLastPos[b] = nil, nil
    CreateThread(function()
        Wait(0)
        Railways.syncFleet()
        Railways.followTrains(a, b)
    end)
end
AddEventHandler('trainCoupled', function(trainId, joinedId) trainsChanged(trainId, joinedId) end)
AddEventHandler('trainUncoupled', function(trainId, newTrainId) trainsChanged(trainId, newTrainId) end)

AddEventHandler('playerDropped', function(player)
    if player and player.source then
        Railways.panelOpen[player.source] = nil
        Railways.alertCooldown[player.source] = nil
        Railways.clearCrewForPlayer(player.source)
    end
end)

AddEventHandler('interactionPressed', function(player, id)
    if not player or not player.source or type(id) ~= 'string' then return end
    local src = player.source

    local depotId = id:match('^orpr:depot:(.+)$')
    if depotId then
        local d = Railways.getDepot(depotId)
        if not openContextMenu(src, d and d.label or 'Rail Depot', 'Depot office & rolling stock', {
            { label = 'Open Depot & Fleet Panel', description = 'Rent/buy slots, build consists, spawn or store trains', command = 'railpanel depot' },
            { label = 'Toggle Railways Duty', description = 'Clock on or off duty', command = 'railduty' },
            { label = 'Refuel Nearest Locomotive', description = 'Paid refuel at depot pump', command = 'railrefuel' },
            { label = 'Service & Repair Locomotive', description = 'Restore locomotive condition to 100%', command = 'railrepair' },
            { label = 'Open Licences & Career', description = 'Driver, escort permit, dispatcher licence & stats', command = 'railpanel licences' },
        }) then
            sendPanel(src, 'depot')
        end
        return
    end

    local stationId = id:match('^orpr:station:(.+)$')
    if stationId then
        local st = Railways.getStation(stationId)
        if not openContextMenu(src, st and st.label or 'Station Board', 'Freight, passenger service & timetable', {
            { label = 'Open Freight & Routes Board', description = 'Browse contracts, armed convoys and scheduled routes', command = 'railpanel contracts' },
            { label = 'Buy Passenger Rail Ticket', description = 'Ride passenger coaches and railbuses across the network', command = 'railticket' },
            { label = 'Unload / Check-In Stop', description = 'Settle active contract or route stop here', command = 'raildeliver' },
            { label = 'Open Dispatch Console', description = 'Live traffic, switches, barriers, rerail & alerts', command = 'raildispatch' },
        }) then
            sendPanel(src, 'contracts')
        end
        return
    end

    if id:match('^orpr:fuel:') or id:match('^orpr:stfuel:') then
        local ok, msg = Railways.refuelTrainPaid(src, nil, nil)
        Railways.notify(src, msg, ok and 'success' or 'error')
        return
    end

    if id:match('^orpr:repair:') then
        local ok, msg = Railways.repairTrainPaid(src, nil)
        Railways.notify(src, msg, ok and 'success' or 'error')
        return
    end
end)

RegisterNetEvent('orp-railways:openPanel', {
    rate = 3,
    burst = 5,
    maxBytes = 128,
    args = { 'string?' },
}, function(tab)
    local source = source
    if tab == 'dispatch' and not Railways.isDispatcher(source) then
        Railways.notify(source, 'Dispatcher clearance required.', 'error')
        return
    end
    sendPanel(source, tab)
end)

RegisterNetEvent('orp-railways:closePanel', {
    rate = 5,
    burst = 8,
    maxBytes = 64,
}, function()
    local source = source
    Railways.panelOpen[source] = nil
end)

RegisterNetEvent('orp-railways:targetAction', {
    rate = 4,
    burst = 6,
    maxBytes = 128,
    args = { 'string' },
}, function(kind)
    local source = source
    if kind == 'fuel' then
        local ok, msg = Railways.refuelTrainPaid(source, nil, nil)
        Railways.notify(source, msg, ok and 'success' or 'error')
    elseif kind == 'board' then
        sendPanel(source, 'contracts')
    elseif kind == 'dispatch' then
        if not Railways.isDispatcher(source) then
            Railways.notify(source, 'Dispatcher clearance required.', 'error')
            return
        end
        sendPanel(source, 'dispatch')
    end
end)

RegisterNetEvent('orp-railways:action', {
    rate = 6,
    burst = 10,
    maxBytes = 1024,
    args = { 'string', 'table?' },
}, function(action, data)
    local source = source
    data = type(data) == 'table' and data or {}
    local ok, msg = false, 'unknown action'
    local nextTab = Railways.panelOpen[source]

    if action == 'refresh' then
        sendPanel(source, data.tab or nextTab)
        return
    elseif action == 'toggleDuty' then
        ok, msg = toggleDuty(source)
    elseif action == 'acceptContract' then
        ok, msg = Railways.acceptContract(source, data.contractId, data.trainId)
        nextTab = 'contracts'
    elseif action == 'cancelContract' then
        ok, msg = Railways.cancelContract(source, data.contractId)
        nextTab = 'contracts'
    elseif action == 'deliver' then
        ok, msg = Railways.deliverAtCurrentStation(source)
        nextTab = 'contracts'
    elseif action == 'startRoute' then
        ok, msg = Railways.startScheduledRoute(source, data.routeId, data.trainId)
        nextTab = 'contracts'
    elseif action == 'cancelRoute' then
        ok, msg = Railways.cancelScheduledRoute(source)
        nextTab = 'contracts'
    elseif action == 'buyTicket' then
        ok, msg = Railways.buyPassengerTicket(source)
        nextTab = 'contracts'
    elseif action == 'rentDepot' then
        ok, msg = Railways.rentOrBuyDepotSlot(source, data.depotId, 'rent')
        nextTab = 'depot'
    elseif action == 'buyDepot' then
        ok, msg = Railways.rentOrBuyDepotSlot(source, data.depotId, 'buy')
        nextTab = 'depot'
    elseif action == 'releaseDepot' then
        ok, msg = Railways.releaseDepotSlot(source, data.depotId)
        nextTab = 'depot'
    elseif action == 'buyConsist' then
        ok, msg = Railways.buyTrainConsist(source, data.depotId, data.carts, data.label, data.locoType, data.wagonType)
        nextTab = 'depot'
    elseif action == 'addCart' or action == 'addWagon' then
        ok, msg = Railways.modifyConsistCarts(source, data.fleetId, 1, data.wagonType)
        nextTab = 'depot'
    elseif action == 'removeCart' or action == 'removeWagon' then
        ok, msg = Railways.modifyConsistCarts(source, data.fleetId, -1)
        nextTab = 'depot'
    elseif action == 'sellConsist' then
        ok, msg = Railways.sellConsist(source, data.fleetId)
        nextTab = 'depot'
    elseif action == 'spawnTrain' then
        ok, msg = Railways.spawnFleetTrain(source, data.fleetId)
        nextTab = 'depot'
    elseif action == 'storeTrain' then
        ok, msg = Railways.storeFleetTrain(source, data.fleetId)
        nextTab = 'depot'
    elseif action == 'refuel' then
        ok, msg = Railways.refuelTrainPaid(source, data.trainId, data.units)
        nextTab = 'depot'
    elseif action == 'repair' then
        ok, msg = Railways.repairTrainPaid(source, data.trainId)
        nextTab = 'depot'
    elseif action == 'buyLicense' then
        ok, msg = Railways.buyLicense(source, data.which)
        nextTab = 'licences'
    elseif action == 'toggleSwitch' then
        ok, msg = Railways.remoteToggleSwitch(source, data.pieceId, data.branch)
        nextTab = 'dispatch'
    elseif action == 'toggleBarrier' then
        ok, msg = Railways.remoteToggleBarrier(source, data.key, data.closed)
        nextTab = 'dispatch'
    elseif action == 'rerailTrain' then
        ok, msg = Railways.remoteRerailTrain(source, data.trainId)
        nextTab = 'dispatch'
    elseif action == 'emergencyStop' then
        ok, msg = Railways.remoteEmergencyStop(source, data.trainId)
        nextTab = 'dispatch'
    elseif action == 'sendAlert' then
        ok, msg = Railways.broadcastDispatchAlert(data.message, source)
        nextTab = 'dispatch'
    end

    if msg then
        Railways.notify(source, msg, ok and 'success' or 'error')
    end
    sendPanel(source, nextTab)
end)

RegisterCommand('railpanel', function(source, args)
    if source <= 0 then return end
    local tab = type(args) == 'table' and args[1] or nil
    if tab == 'dispatch' and not Railways.isDispatcher(source) then
        Railways.notify(source, 'Dispatcher clearance required.', 'error')
        return
    end
    sendPanel(source, tab)
end, false)

RegisterCommand('raildispatch', function(source)
    if source <= 0 then return end
    if not Railways.isDispatcher(source) then
        Railways.notify(source, 'Dispatcher clearance required.', 'error')
        return
    end
    sendPanel(source, 'dispatch')
end, false)

RegisterCommand('railduty', function(source)
    if source <= 0 then return end
    local ok, msg = toggleDuty(source)
    Railways.notify(source, msg, ok and 'success' or 'error')
end, false)

RegisterCommand('railticket', function(source)
    if source <= 0 then return end
    local ok, msg = Railways.buyPassengerTicket(source)
    Railways.notify(source, msg, ok and 'success' or 'error')
end, false)

RegisterCommand('railrefuel', function(source, args)
    if source <= 0 then return end
    local raw = type(args) == 'table' and args[1] or nil
    local units = raw == 'full' and 'full' or tonumber(raw)
    local ok, msg = Railways.refuelTrainPaid(source, nil, units)
    Railways.notify(source, msg, ok and 'success' or 'error')
end, false)

RegisterCommand('railrepair', function(source)
    if source <= 0 then return end
    local ok, msg = Railways.repairTrainPaid(source, nil)
    Railways.notify(source, msg, ok and 'success' or 'error')
end, false)

RegisterCommand('raildeliver', function(source)
    if source <= 0 then return end
    local ok, msg = Railways.deliverAtCurrentStation(source)
    Railways.notify(source, msg, ok and 'success' or 'error')
end, false)

local function resolveLicenseCfg(which)
    if which == 'dispatcher' then return Config.Licenses and Config.Licenses.Dispatcher end
    if which == 'escort' then return Config.Licenses and Config.Licenses.Escort end
    return Config.Licenses and Config.Licenses.Driver
end

RegisterCommand('railgrantlicence', function(source, args)
    if source > 0 and not Railways.isSupervisor(source) then
        Railways.notify(source, 'Supervisor or staff permission required.', 'error')
        return
    end
    local target = tonumber(args and args[1])
    local which = tostring(args and args[2] or 'driver')
    if not target or not GetPlayer(target) then
        if source > 0 then Railways.notify(source, 'Usage: /railgrantlicence <playerId> <driver|escort|dispatcher>', 'info') end
        return
    end
    local licCfg = resolveLicenseCfg(which)
    if not licCfg then return end
    local ok, err = Railways.grantLicense(target, licCfg.id, source > 0 and Railways.nameOf(Railways.charId(source)) or 'console')
    if ok then
        Railways.notify(target, 'You have been granted a ' .. licCfg.label .. '.', 'success')
        if source > 0 then Railways.notify(source, 'Granted ' .. licCfg.label .. ' to player #' .. target .. '.', 'success') end
    else
        if source > 0 then Railways.notify(source, 'Failed: ' .. tostring(err), 'error') end
    end
end, false)

RegisterCommand('railrevokelicence', function(source, args)
    if source > 0 and not Railways.isSupervisor(source) then
        Railways.notify(source, 'Supervisor or staff permission required.', 'error')
        return
    end
    local target = tonumber(args and args[1])
    local which = tostring(args and args[2] or 'driver')
    if not target or not GetPlayer(target) then
        if source > 0 then Railways.notify(source, 'Usage: /railrevokelicence <playerId> <driver|escort|dispatcher>', 'info') end
        return
    end
    local licCfg = resolveLicenseCfg(which)
    if not licCfg then return end
    local ok, err = Railways.revokeLicense(target, licCfg.id, source > 0 and Railways.nameOf(Railways.charId(source)) or 'console')
    if ok then
        Railways.notify(target, 'Your ' .. licCfg.label .. ' has been revoked.', 'warning')
        if source > 0 then Railways.notify(source, 'Revoked ' .. licCfg.label .. ' from player #' .. target .. '.', 'success') end
    else
        if source > 0 then Railways.notify(source, 'Failed: ' .. tostring(err), 'error') end
    end
end, false)

exports('CreateFreightContract', function(spec)
    return Railways.createFreightContract(spec)
end)

exports('CancelFreightContract', function(contractId)
    local c = Railways.contracts[tonumber(contractId)]
    if not c then return false end
    if c.status == 'active' then Railways.clearContractFreight(c) end
    Railways.contracts[c.id] = nil
    Railways.markDirty('contracts')
    return true
end)

exports('GetActiveContracts', function()
    return Railways.getPublicContracts()
end)

exports('GetStations', function()
    return Railways.allStations()
end)

exports('GetRoutes', function()
    return Config.Routes or {}
end)

exports('GetDepots', function()
    return Config.Depots or {}
end)

exports('GetDepotOwner', function(depotId)
    return Railways.getDepotOwner(depotId)
end)

exports('GetTrainCondition', function(trainId)
    return Railways.trainCondition[tonumber(trainId)] or 100.0
end)

exports('GetDriverStats', function(player)
    return Railways.getStats(Railways.charId(player))
end)

exports('HasValidTicket', function(player)
    local id = Railways.charId(player)
    local t = id and Railways.tickets[id]
    return t ~= nil and t.expiresAt ~= nil and t.expiresAt > os.time()
end)

exports('CanDriveTrain', function(player)
    local lic = Config.Licenses and Config.Licenses.Driver
    if not lic or not lic.requiredForDriving or Railways.hasLicense(player, lic.id) then return true end
    local key = type(Config.PanelKey) == 'string' and (', ' .. Config.PanelKey) or ''
    return false, (lic.label or 'Train driver licence') .. ' needed (buy at a rail depot' .. key .. ')'
end)

exports('CanUseRailCar', function(player, car, action)
    car = type(car) == 'table' and car or {}
    local unit = type(car.meta) == 'table' and Railways.fleet[tonumber(car.meta.orpFleetId)] or nil
    local name = unit and (Railways.nameOf(unit.owner) or unit.ownerName) or nil
    local ace = rawget(_G, 'IsPlayerAceAllowed')
    if ace and ace(player, 'command.railgrantlicence') then return true, name end
    if action ~= 'drive' then return nil, name end
    local id = Railways.charId(player)
    if unit and id and (unit.owner == id or (type(unit.lent) == 'table' and unit.lent[id])) then return true, name end
    if (Config.Driving or {}).RailwayStaffOnDuty ~= false and Railways.isOnDuty(player) then return true, name end
    return nil, name
end)

RegisterCommand('raillend', function(source, args)
    if source <= 0 then return end
    local ok, msg = Railways.lendTrain(source, table.concat(type(args) == 'table' and args or {}, ' '))
    Railways.notify(source, msg, ok and 'success' or 'error')
end, false)

RegisterCommand('railunlend', function(source, args)
    if source <= 0 then return end
    local ok, msg = Railways.unlendTrain(source, table.concat(type(args) == 'table' and args or {}, ' '))
    Railways.notify(source, msg, ok and 'success' or 'error')
end, false)

exports('HasDriverLicense', function(player)
    local lic = Config.Licenses and Config.Licenses.Driver
    return lic ~= nil and Railways.hasLicense(player, lic.id)
end)

exports('HasEscortLicense', function(player)
    local lic = Config.Licenses and Config.Licenses.Escort
    return lic ~= nil and Railways.hasLicense(player, lic.id)
end)

exports('HasDispatcherLicense', function(player)
    local lic = Config.Licenses and Config.Licenses.Dispatcher
    return lic ~= nil and Railways.hasLicense(player, lic.id)
end)

exports('IsDispatcher', function(player)
    return Railways.isDispatcher(player)
end)

exports('SendDispatchAlert', function(message)
    return Railways.broadcastDispatchAlert(message, nil)
end)
