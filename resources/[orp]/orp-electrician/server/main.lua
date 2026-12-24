local TABS = { grid = true, faults = true, workshop = true, customers = true }

local function buildPayload(source, tab, invCounts)
    local job = Electrician.getJob(source)
    local isElec = Electrician.hasJob(source)
    local onDuty = Electrician.isOnDuty(source)
    local staff = Electrician.isStaff(source)
    local activeTab = tab
    if not TABS[activeTab] then
        activeTab = (isElec or staff) and 'grid' or 'faults'
    end

    local orderTypes = {}
    for k, v in pairs(Config.WorkOrders and Config.WorkOrders.Types or {}) do
        orderTypes[#orderTypes + 1] = { id = k, label = v.label, suggestedFee = v.suggestedFee or 350 }
    end
    table.sort(orderTypes, function(a, b) return a.label < b.label end)

    local tiers = {}
    for k, v in pairs(Config.BreakerTiers or {}) do
        tiers[#tiers + 1] = { id = k, label = v.label, watts = v.watts, upgradeCost = v.upgradeCost or 0, minGrade = v.minGrade or 1 }
    end
    table.sort(tiers, function(a, b) return a.watts < b.watts end)

    return {
        tab = activeTab,
        currency = Config.Currency or '$',
        player = {
            charId = Electrician.charId(source),
            isElectrician = isElec,
            onDuty = onDuty,
            grade = job.grade or 0,
            gradeLabel = job.gradeLabel or job.label or 'Citizen',
            canControlGrid = Electrician.canControlGrid(source),
            canControlProperty = Electrician.canControlProperty(source),
            nearWorkshop = Electrician.nearWorkshop(source),
            crafting = Electrician.craftingBusy[source] ~= nil,
        },
        grid = Electrician.getGridStatus(),
        faults = Electrician.getActiveFaults(),
        workOrders = Electrician.getOpenWorkOrders(),
        workshop = Electrician.buildWorkshopList(source, invCounts),
        customers = (isElec or staff) and Electrician.getCustomerList() or {},
        orderTypes = orderTypes,
        breakerTiers = tiers,
    }
end

-- An open shows the tablet on a tab. A refresh (opts.refresh) only updates a tablet that is still open, also when it
-- was closed while the update was on its way (the inventory is asked first), and keeps the tab the page shows;
-- opts.live marks one pushed by somebody else's change (a new fault, a claim).
local function sendPanel(source, tab, opts)
    if type(source) ~= 'number' or source <= 0 or not GetPlayer(source) then return end
    local refresh = type(opts) == 'table' and opts.refresh == true
    if refresh and not Electrician.panelOpen[source] then return end
    Electrician.withInventoryCounts(source, function(counts)
        if not GetPlayer(source) then return end
        local shown = Electrician.panelOpen[source]
        if refresh and not shown then return end
        local payload = buildPayload(source, refresh and shown or tab or shown, counts)
        payload.refresh = refresh or nil
        payload.live = (refresh and opts.live == true) or nil
        Electrician.panelOpen[source] = payload.tab
        TriggerClientEvent('orp-electrician:showPanel', source, payload)
    end)
end

local function refreshPanel(source) sendPanel(source, nil, { refresh = true }) end

function Electrician.faultsChanged(except)
    for src, tab in pairs(Electrician.panelOpen) do
        if tab == 'faults' and src ~= except then sendPanel(src, nil, { refresh = true, live = true }) end
    end
end

local function tell(source)
    return function(ok, msg) Electrician.notify(source, msg, ok and 'success' or 'error') end
end

local function toggleDuty(source)
    if not Electrician.hasJob(source) then
        return false, 'You must have the ' .. (Config.Job or 'electrician') .. ' job (/jobs at the Job Centre).'
    end
    local c = Electrician.core()
    if not c then return false, 'orp-core unavailable' end
    local currently = Electrician.isOnDuty(source)
    local ok, err = pcall(function() return c:SetDuty(source, not currently) end)
    if not ok then return false, tostring(err) end
    local nowOn = Electrician.isOnDuty(source)
    return true, nowOn and 'You are now on duty for City Power.' or 'You are now off duty.'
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
    local addBlip = Electrician.native('AddBlip')

    if Electrician.plant and Electrician.plant.pos then
        local p = Electrician.plant.pos
        AddInteraction('orpe:plant', {
            pos = { x = p.x, y = p.y + 1.0, z = p.z },
            radius = 4.0,
            text = 'Press {key} for ' .. Electrician.plant.label,
            cooldownMs = 800,
        })
        if Config.Blips and addBlip then
            pcall(addBlip, 'orpe:plant', {
                pos = p,
                label = Electrician.plant.label,
                icon = Config.PlantBlipSprite or 'ui_game_symbol_electric_generator',
            })
        end
    end

    if Config.Workshop and Config.Workshop.pos then
        local w = Config.Workshop
        AddInteraction('orpe:workshop', {
            pos = { x = w.pos.x, y = w.pos.y + 1.0, z = w.pos.z },
            radius = w.radius or 3.5,
            text = 'Press {key} for ' .. w.label,
            cooldownMs = 800,
        })
        if Config.Blips and addBlip then
            pcall(addBlip, 'orpe:workshop', {
                pos = w.pos,
                label = w.label,
                icon = Config.WorkshopBlipSprite or 'ui_game_symbol_wrench',
            })
        end
    end

    if Config.PartsCounter and Config.PartsCounter.pos then
        local c = Config.PartsCounter
        AddInteraction('orpe:counter', {
            pos = { x = c.pos.x, y = c.pos.y + 1.0, z = c.pos.z },
            radius = c.radius or 3.5,
            text = 'Press {key} for ' .. c.label,
            cooldownMs = 800,
        })
        if Config.Blips and addBlip then
            pcall(addBlip, 'orpe:counter', {
                pos = c.pos,
                label = c.label,
                icon = Config.CounterBlipSprite or 'ui_game_symbol_lightbulb',
            })
        end
    end

    for _, sub in pairs(Electrician.substations) do
        AddInteraction('orpe:sub:' .. sub.id, {
            pos = { x = sub.pos.x, y = sub.pos.y + 1.0, z = sub.pos.z },
            radius = 3.5,
            text = 'Press {key} to inspect ' .. sub.label,
            cooldownMs = 800,
        })
        if Config.Blips and addBlip then
            pcall(addBlip, 'orpe:sub:' .. sub.id, {
                pos = sub.pos,
                label = sub.label,
                icon = Config.SubstationBlipSprite or 'ui_game_symbol_electric_generator',
            })
        end
    end
end

CreateThread(function()
    Wait(400)
    Electrician.loadAll()
    Electrician.initGrid()
    Electrician.restoreFaults()
    Electrician.initPropertyConnections()
    registerInteractionsAndBlips()

    local faultInterval = math.max(30, tonumber(Config.Faults and Config.Faults.CheckIntervalSeconds) or 180)
    local ticksPerFault = math.max(1, math.floor(faultInterval / 5))
    local tick = 0

    while true do
        Wait(5000)
        tick = tick + 1
        if tick % 6 == 0 then
            Electrician.saveAll(false)
        end
        if tick % ticksPerFault == 0 then
            pcall(Electrician.maybeGenerateFault)
        end
        if tick % 12 == 0 and Electrician.plant then
            local status = Electrician.getGridStatus()
            local thresh = (Config.PowerPlant and Config.PowerPlant.lowFuelThreshold) or 0.20
            if status.plant and status.plant.fuelPercent <= math.floor(thresh * 100) then
                Electrician.createFault({
                    kind = 'low_plant_fuel',
                    targetId = Electrician.plant.id,
                    district = 'Power Plant',
                    pos = Electrician.plant.pos,
                })
            end
        end
        for src, tab in pairs(Electrician.panelOpen) do
            if GetPlayer(src) then
                if tab == 'grid' then
                    sendPanel(src, nil, { refresh = true })
                end
            else
                Electrician.panelOpen[src] = nil
            end
        end
    end
end)

AddEventHandler('powerBreakerTripped', function(pos)
    pcall(Electrician.handlePowerBreakerTripped, pos)
end)

AddEventHandler('powerSourceEmpty', function(pos)
    pcall(Electrician.handlePowerSourceEmpty, pos)
end)

AddEventHandler('powerPartChanged', function(part)
    pcall(Electrician.handlePowerPartChanged, part)
end)

-- A claim holds while its electrician plays: leaving or a character switch lets the faults and orders go.
AddEventHandler('playerDropped', function(player)
    if player and player.source then
        Electrician.panelOpen[player.source] = nil
        Electrician.craftingBusy[player.source] = nil
        Electrician.releaseClaims(Electrician.charId(player.source))
    end
end)

AddEventHandler('playerCharacterChanged', function(player, _, oldId)
    if player and player.source then Electrician.panelOpen[player.source] = nil end
    Electrician.releaseClaims(oldId)
end)

AddEventHandler('interactionPressed', function(player, id)
    if not player or not player.source or type(id) ~= 'string' then return end
    local src = player.source

    if id == 'orpe:plant' then
        if not openContextMenu(src, Electrician.plant.label, 'Municipal generation & fuel intake', {
            { label = 'Open Grid Monitor', description = 'View live plant output, substations, and load', command = 'elecpanel grid' },
            { label = 'Refuel Power Plant', description = 'Deliver gas cans or depot fuel to reserves', command = 'elecref' },
            { label = 'Toggle Electrician Duty', description = 'Clock on or off duty', command = 'elecduty' },
        }) then
            sendPanel(src, 'grid')
        end
        return
    end

    if id == 'orpe:workshop' then
        if not openContextMenu(src, Config.Workshop.label, 'Grade-gated electrical manufacturing', {
            { label = 'Open Electrical Workshop', description = 'Craft tools, switches, relays, lights, and power banks', command = 'elecpanel workshop' },
            { label = 'Toggle Electrician Duty', description = 'Clock on or off duty', command = 'elecduty' },
        }) then
            sendPanel(src, 'workshop')
        end
        return
    end

    if id == 'orpe:counter' then
        if not openContextMenu(src, Config.PartsCounter.label, 'Citizen work orders & customer service', {
            { label = 'Submit / View Work Orders', description = 'Request panel install, breaker upgrade, or grid hookup', command = 'elecpanel faults' },
            { label = 'Open Electrician Tablet', description = 'Grid status, faults, workshop, and customers', command = 'elecpanel grid' },
        }) then
            sendPanel(src, 'faults')
        end
        return
    end

    local subId = id:match('^orpe:sub:(.+)$')
    if subId then
        local sub = Electrician.substations[subId]
        if not openContextMenu(src, sub and sub.label or 'Substation', 'High-voltage distribution substation', {
            { label = 'Open Grid Monitor', description = 'Inspect load, breakers, and remote controls', command = 'elecpanel grid' },
            { label = 'Repair Nearest Fault', description = 'Reset tripped fuse or feeder at this site', command = 'elecfix' },
            { label = 'Inspect Customers & Meters', description = 'Property connections and breaker tiers', command = 'elecpanel customers' },
        }) then
            sendPanel(src, 'grid')
        end
        return
    end

    local faultId = id:match('^orpe:fault:(%d+)$')
    if faultId then
        Electrician.repairFault(src, tonumber(faultId), tell(src))
        return
    end
end)

RegisterNetEvent('orp-electrician:openPanel', {
    rate = 3,
    burst = 5,
    maxBytes = 128,
    args = { 'string?' },
}, function(tab)
    local source = source
    sendPanel(source, tab)
end)

RegisterNetEvent('orp-electrician:closePanel', {
    rate = 5,
    burst = 8,
    maxBytes = 64,
}, function()
    local source = source
    Electrician.panelOpen[source] = nil
end)

RegisterNetEvent('orp-electrician:targetAction', {
    rate = 4,
    burst = 6,
    maxBytes = 128,
    args = { 'string' },
}, function(kind)
    local source = source
    if kind == 'workshop' then
        sendPanel(source, 'workshop')
    elseif kind == 'grid' then
        sendPanel(source, 'grid')
    elseif kind == 'faults' then
        sendPanel(source, 'faults')
    elseif kind == 'repair' then
        Electrician.repairNearestFault(source, tell(source))
    end
end)

RegisterNetEvent('orp-electrician:action', {
    rate = 6,
    burst = 10,
    maxBytes = 1024,
    args = { 'string', 'table?' },
}, function(action, data)
    local source = source
    data = type(data) == 'table' and data or {}
    local ok, msg = false, 'unknown action'

    -- the answer to an action is a refresh: the page stays on its tab, and a tablet closed meanwhile stays closed
    local function answer(aOk, aMsg)
        if aMsg then Electrician.notify(source, aMsg, aOk and 'success' or 'error') end
        refreshPanel(source)
    end

    if action == 'tab' then
        -- the page tells which tab it shows (grid refreshes and live faults go by it); a closed tablet stays closed
        if Electrician.panelOpen[source] and TABS[data.tab] then
            Electrician.panelOpen[source] = data.tab
            if data.tab == 'workshop' then refreshPanel(source) end -- the inventory counts of now
        end
        return
    elseif action == 'refresh' then
        if Electrician.panelOpen[source] and TABS[data.tab] then Electrician.panelOpen[source] = data.tab end
        refreshPanel(source)
        return
    elseif action == 'toggleDuty' then
        ok, msg = toggleDuty(source)
    elseif action == 'refuelPlant' then
        return Electrician.refuelPowerPlant(source, answer)
    elseif action == 'togglePlant' then
        ok, msg = Electrician.togglePlant(source, data.on == true)
    elseif action == 'toggleSubstation' then
        ok, msg = Electrician.toggleSubstation(source, data.substationId, data.on == true)
    elseif action == 'waypoint' then
        ok, msg = Electrician.sendWaypoint(source, data.pos, data.label)
    elseif action == 'claimFault' then
        ok, msg = Electrician.claimFault(source, data.faultId)
    elseif action == 'repairFault' then
        return Electrician.repairFault(source, data.faultId, answer)
    elseif action == 'createOrder' then
        local p = GetPlayer(source)
        local order, err = Electrician.createWorkOrder({
            type = data.type,
            notes = data.notes,
            fee = data.fee,
            requesterId = Electrician.charId(source),
            pos = p and p.position or nil,
            source = source,
        })
        if order then
            ok, msg = true, ('Work order #%d submitted to City Power.'):format(order.id)
        else
            ok, msg = false, tostring(err)
        end
    elseif action == 'claimOrder' then
        ok, msg = Electrician.claimWorkOrder(source, data.orderId)
    elseif action == 'completeOrder' then
        ok, msg = Electrician.completeWorkOrder(source, data.orderId)
    elseif action == 'cancelOrder' then
        ok, msg = Electrician.cancelWorkOrder(source, data.orderId)
    elseif action == 'craft' then
        Electrician.craftRecipe(source, data.recipeId, answer)
        refreshPanel(source) -- shows the craft as busy
        return
    elseif action == 'setBreakerTier' then
        ok, msg = Electrician.setPropertyBreakerTier(data.propId, data.tier, source)
    elseif action == 'setConnection' then
        ok, msg = Electrician.setPropertyConnection(source, data.propId, data.connected == true)
    elseif action == 'setShutoff' then
        ok, msg = Electrician.setPropertyShutoff(source, data.propId, data.cut == true)
    elseif action == 'billCustomer' then
        ok, msg = Electrician.billPropertyCustomer(source, data.propId, data.amount, data.reason)
    end

    answer(ok, msg)
end)

RegisterCommand('elecpanel', function(source, args)
    if source <= 0 then return end
    local tab = type(args) == 'table' and args[1] or nil
    sendPanel(source, tab)
end, false)

RegisterCommand('elecduty', function(source)
    if source <= 0 then return end
    local ok, msg = toggleDuty(source)
    Electrician.notify(source, msg, ok and 'success' or 'error')
end, false)

RegisterCommand('elecfix', function(source)
    if source <= 0 then return end
    Electrician.repairNearestFault(source, tell(source))
end, false)

RegisterCommand('elecref', function(source)
    if source <= 0 then return end
    Electrician.refuelPowerPlant(source, tell(source))
end, false)

RegisterCommand('elecorder', function(source, args)
    if source <= 0 then return end
    local orderType = type(args) == 'table' and args[1] or 'install_panel'
    local notes = type(args) == 'table' and #args > 1 and table.concat(args, ' ', 2) or nil
    local p = GetPlayer(source)
    local order, err = Electrician.createWorkOrder({
        type = orderType,
        notes = notes,
        requesterId = Electrician.charId(source),
        pos = p and p.position or nil,
        source = source,
    })
    if order then
        Electrician.notify(source, ('Submitted electrical work order #%d (%s).'):format(order.id, order.typeLabel), 'success')
    else
        Electrician.notify(source, 'Could not submit work order: ' .. tostring(err), 'error')
    end
end, false)

exports('GetGridStatus', function()
    return Electrician.getGridStatus()
end)

exports('GetSubstations', function()
    return Electrician.getSubstations()
end)

exports('CreateWorkOrder', function(spec)
    return Electrician.createWorkOrder(spec)
end)

exports('GetActiveFaults', function()
    return Electrician.getActiveFaults()
end)

exports('GetPropertyBreakerTier', function(propId)
    return Electrician.getPropertyBreakerTier(propId)
end)

exports('SetPropertyBreakerTier', function(propId, tier)
    return Electrician.setPropertyBreakerTier(propId, tier, nil)
end)

-- true while City Power holds a property's devices off (disconnected from the grid, or its service shut off). orp-power
-- asks this when an electricity bill is paid: it then switches nothing back on, and reconnecting does it here.
exports('IsPropertyOff', function(propId)
    local rec = Electrician.properties[propId]
    return Electrician.gridEnabled == true and rec ~= nil and (rec.connected == false or rec.cut == true)
end)

exports('RegisterWindFeed', function(nodeId, substationId)
    return Electrician.registerWindFeed(nodeId, substationId)
end)
