local isOpen = false
-- the keys that were bound (set further down), sent to the page so it closes on them too
local panelKey, dispatchKey

SetNuiFocus(false, false)

-- Closes whatever opened the page (also a page another resource showed directly); the server is told only when it
-- opened the panel itself.
local function closePanel()
    local wasOpen = isOpen
    isOpen = false
    SetNuiFocus(false, false)
    SendNUIMessage({ action = 'close' })
    if wasOpen then TriggerServerEvent('orp-railways:closePanel') end
end

RegisterNetEvent('orp-railways:showPanel', function(payload)
    if type(payload) ~= 'table' then return end
    payload.action = 'show'
    -- the page has the keyboard while it is open, so the game never sees the panel's keys: the page closes on them
    local keys = {}
    if panelKey then keys[#keys + 1] = panelKey end
    if dispatchKey then keys[#keys + 1] = dispatchKey end
    payload.keys = keys
    SendNUIMessage(payload)
    if not isOpen then
        isOpen = true
        SetNuiFocus(true, true)
    end
end)

-- GPS: orp-map keeps the waypoint (the map, the compass and the minimap show it); Day8 has no SetWaypoint of its own.
RegisterNetEvent('orp-railways:waypoint', function(pos, label)
    if type(pos) ~= 'table' or type(pos.x) ~= 'number' or type(pos.z) ~= 'number' then return end
    TriggerServerEvent('orp-map:setWaypoint', pos.x, pos.z, tostring(label or 'Rail Destination'))
end)

RegisterNetEvent('orp-railways:targetBoard', function()
    TriggerServerEvent('orp-railways:targetAction', 'board')
end)

RegisterNetEvent('orp-railways:targetFuel', function()
    TriggerServerEvent('orp-railways:targetAction', 'fuel')
end)

RegisterNUICallback('action', function(data, cb)
    if type(data) == 'table' and type(data.action) == 'string' then
        TriggerServerEvent('orp-railways:action', data.action, data.data)
    end
    cb({ ok = true })
end)

RegisterNUICallback('close', function(_, cb)
    closePanel()
    cb({ ok = true })
end)

-- A key runs a client command only, so each key has its own client command that asks the server; the server still
-- checks who may (the dispatch console needs a dispatcher). Day8 cannot bind F1, F8 or Escape: a refused key costs
-- only that key and a line in the log, never the rest of this file (/railpanel and /raildispatch still work).
local RESERVED = { F1 = true, F8 = true, ESCAPE = true, ESC = true }
local function bindKey(command, chat, label, key, onPress)
    key = type(key) == 'string' and key:match('^%s*(.-)%s*$') or ''
    if key == '' then return nil end
    if RESERVED[key:upper()] then
        print(('%s: Day8 cannot bind %s (set another key in config.lua); %s still works'):format(label, key, chat))
        return nil
    end
    RegisterCommand(command, onPress)
    local ok, err = pcall(RegisterKeyMapping, command, label, 'keyboard', key)
    if not ok then
        print(('%s: key %s refused (%s); %s still works'):format(label, key, tostring(err), chat))
        return nil
    end
    return key
end

panelKey = bindKey('+orp_railpanel', '/railpanel', 'Open Outpost Railways panel', Config and Config.PanelKey, function()
    if isOpen then closePanel() else TriggerServerEvent('orp-railways:openPanel') end
end)
dispatchKey = bindKey('+orp_raildispatch', '/raildispatch', 'Open Rail Dispatch console', Config and Config.DispatchKey, function()
    if isOpen then closePanel() else TriggerServerEvent('orp-railways:openPanel', 'dispatch') end
end)

CreateThread(function()
    Wait(3000)
    pcall(function()
        local target = exports['orp-target']
        local blocks = RailTargets.Blocks(Config and Config.TargetBlocks)
        for _, block in ipairs(blocks.StationBoard or {}) do
            target:AddBlockTarget(block, {
                id = 'orp-railways:board:' .. block,
                label = 'Rail Freight Board',
                icon = 'R',
                event = 'orp-railways:targetBoard',
                distance = 5,
            })
        end
        for _, block in ipairs(blocks.FuelPump or {}) do
            target:AddBlockTarget(block, {
                id = 'orp-railways:fuel:' .. block,
                label = 'Refuel Locomotive',
                icon = 'F',
                event = 'orp-railways:targetFuel',
                distance = 6,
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
AddEventHandler('orp-railways:close', function() closePanel() end)
