local isOpen = false

-- The tablet's key. Day8 cannot bind F1 (its console), F8 or Escape: a config.lua that still has the old F8 gets the
-- default key instead. A key Day8 refuses anyway costs only the key (see below), never the rest of this file.
local RESERVED = { F1 = true, F8 = true, ESCAPE = true, ESC = true }
local panelKey = Config and Config.PanelKey
panelKey = type(panelKey) == 'string' and panelKey:match('^%s*(.-)%s*$') or ''
if panelKey == '' then
    panelKey = nil
elseif RESERVED[panelKey:upper()] then
    print(('PanelKey %s cannot be bound in Day8; using F10 (set another PanelKey in config.lua)'):format(panelKey))
    panelKey = 'F10'
end

SetNuiFocus(false, false)

-- Closes whatever opened the page (also a page another resource showed directly): it must always be possible to get
-- the tablet off the screen. The server is told only when it opened the panel itself.
local function closePanel()
    local wasOpen = isOpen
    isOpen = false
    SetNuiFocus(false, false)
    SendNUIMessage({ action = 'close' })
    if wasOpen then TriggerServerEvent('orp-electrician:closePanel') end
end

-- Item names as the player's own game shows them ("Electrical Parts"), each looked up once.
local labels = {}
local function itemLabel(name)
    if type(name) ~= 'string' then return nil end
    if labels[name] == nil then
        local info = rawget(_G, 'GetItemInfo') and GetItemInfo(name)
        labels[name] = info and info.label or name
    end
    return labels[name]
end

RegisterNetEvent('orp-electrician:showPanel', function(payload)
    if type(payload) ~= 'table' then return end
    -- an update that crossed closing the tablet must not open it again
    if payload.refresh and not isOpen then return end
    payload.action = 'show'
    for _, f in pairs(payload.faults or {}) do f.repairItemLabel = itemLabel(f.repairItem) end
    for _, r in pairs(payload.workshop or {}) do
        for _, i in pairs(r.ingredients or {}) do i.label = i.label or itemLabel(i.item or i.name) end
    end
    -- the page has the keyboard while it is open, so the game never sees the tablet's key: the page closes on it
    payload.key = panelKey
    SendNUIMessage(payload)
    if not isOpen then
        isOpen = true
        SetNuiFocus(true, true)
    end
end)

-- GPS: orp-map keeps the waypoint (the map, the compass and the minimap show it); the server only sends one while
-- orp-map runs.
RegisterNetEvent('orp-electrician:waypoint', function(pos, label, viaMap)
    if not viaMap or type(pos) ~= 'table' or type(pos.x) ~= 'number' or type(pos.z) ~= 'number' then return end
    TriggerServerEvent('orp-map:setWaypoint', pos.x, pos.z, tostring(label or 'Electrical Site'))
end)

RegisterNetEvent('orp-electrician:craftProgress', function(label, ms)
    SendNUIMessage({ action = 'craftProgress', label = tostring(label or 'Item'), ms = tonumber(ms) or 3000 })
end)

RegisterNetEvent('orp-electrician:targetGrid', function()
    TriggerServerEvent('orp-electrician:targetAction', 'grid')
end)

RegisterNetEvent('orp-electrician:targetWorkshop', function()
    TriggerServerEvent('orp-electrician:targetAction', 'workshop')
end)

RegisterNetEvent('orp-electrician:targetRepair', function()
    TriggerServerEvent('orp-electrician:targetAction', 'repair')
end)

RegisterNUICallback('action', function(data, cb)
    if type(data) == 'table' and type(data.action) == 'string' then
        TriggerServerEvent('orp-electrician:action', data.action, data.data)
    end
    cb({ ok = true })
end)

RegisterNUICallback('close', function(_, cb)
    closePanel()
    cb({ ok = true })
end)

-- The key opens the tablet (the server decides what it shows) and closes it again.
if panelKey then
    RegisterCommand('+orp_elecpanel', function()
        if isOpen then closePanel() else TriggerServerEvent('orp-electrician:openPanel') end
    end)
    local ok, err = pcall(RegisterKeyMapping, '+orp_elecpanel', 'Open the electrician tablet', 'keyboard', panelKey)
    if not ok then
        print(('PanelKey %s refused (%s): no key for the tablet, /elecpanel still opens it'):format(panelKey, tostring(err)))
        panelKey = nil
    end
end

CreateThread(function()
    Wait(3000)
    pcall(function()
        local target = exports['orp-target']
        local blocks = Config and Config.TargetBlocks or {}
        for _, block in ipairs(blocks.Relay or {}) do
            target:AddBlockTarget(block, {
                id = 'orp-electrician:grid:' .. block,
                label = 'Grid Monitor',
                icon = 'E',
                event = 'orp-electrician:targetGrid',
                distance = 5,
            })
        end
        for _, block in ipairs(blocks.Generator or {}) do
            target:AddBlockTarget(block, {
                id = 'orp-electrician:repair:' .. block,
                label = 'Inspect / Repair Grid',
                icon = 'R',
                event = 'orp-electrician:targetRepair',
                distance = 5,
            })
        end
        for _, block in ipairs(blocks.Workbench or {}) do
            target:AddBlockTarget(block, {
                id = 'orp-electrician:workshop:' .. block,
                label = 'Electrical Workshop',
                icon = 'W',
                event = 'orp-electrician:targetWorkshop',
                distance = 5,
            })
        end
    end)
end)

AddEventHandler('onClientResourceStop', function(name)
    if name ~= GetCurrentResourceName() or not isOpen then return end
    isOpen = false
    SetNuiFocus(false, false)
end)

-- Another resource (a showcase, a cutscene) can close the panel like Escape does.
AddEventHandler('orp-electrician:close', function() closePanel() end)
