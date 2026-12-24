local open = false
local key = nil

SetNuiFocus(false, false)

local function clearHover()
    local rm = rawget(_G, 'RemoveMarker')
    if rm then rm('hover') end
end

local function close()
    if not open then return end
    open = false
    clearHover()
    SetNuiFocus(false, false)
    SendNUIMessage({ action = 'close' })
    TriggerServerEvent('orp-power:close')
end

local function aim()
    if open then close() return end
    local target = rawget(_G, 'GetAimTarget')
    local hit = target and target(6)
    if not hit or hit.kind ~= 'block' or not hit.blockPos then
        Notify('Aim at a relay to open its electrical panel.', { type = 'info' })
        return
    end
    TriggerServerEvent('orp-power:open', hit.blockPos)
end

RegisterNetEvent('orp-power:show', function(payload)
    if type(payload) ~= 'table' then return end
    -- an update that crossed closing the panel must not open it again
    if payload.refresh and not open then return end
    key = payload.key
    payload.action = 'show'
    -- the page has the keyboard while it is open, so the game never sees the panel's key: the page closes on it
    payload.closeKey = Config.Key
    SendNUIMessage(payload)
    if not open then
        open = true
        SetNuiFocus(true, true)
    end
end)

RegisterNetEvent('orp-power:target', function(hit)
    if type(hit) == 'table' and hit.blockPos then TriggerServerEvent('orp-power:open', hit.blockPos) end
end)

RegisterNUICallback('action', function(d, cb)
    if key and type(d) == 'table' and type(d.action) == 'string' then
        TriggerServerEvent('orp-power:action', key, d.action, d.data)
    end
    cb({ ok = true })
end)

RegisterNUICallback('hover', function(d, cb)
    clearHover()
    local add = rawget(_G, 'AddMarker')
    if add and type(d) == 'table' and type(d.x) == 'number' then
        add('hover', { pos = { x = d.x + 0.5, y = d.y + 1.2, z = d.z + 0.5 }, type = 'chevron', color = { r = 226, g = 57, b = 61, a = 220 }, drawDistance = 40 })
    end
    cb({ ok = true })
end)

RegisterNUICallback('close', function(_, cb)
    close()
    cb({ ok = true })
end)

RegisterCommand('powerpanel', aim, false)
if Config.Key then RegisterKeyMapping('powerpanel', 'Open the electrical panel you aim at', 'keyboard', Config.Key) end

CreateThread(function()
    Wait(3000)
    pcall(function()
        local target = exports['orp-target']
        for _, block in ipairs(Config.PanelBlocks or {}) do
            target:AddBlockTarget(block, { id = 'orp-power:' .. block, label = 'Electrical panel', icon = '⚡', event = 'orp-power:target', distance = 5 })
        end
    end)
end)

-- A restart with the panel open must not leave the cursor captured by a page that is gone.
AddEventHandler('onClientResourceStop', function(name)
    if name == GetCurrentResourceName() and open then
        open = false
        SetNuiFocus(false, false)
    end
end)
