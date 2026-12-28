-- orp-phone client: the K key and the bridge between the phone page and the server.

local isOpen = false
local openOn = nil      -- the app the next opening starts on (orp-phone:show)

local function closePhone()
    if not isOpen then return end
    isOpen = false
    SetNuiFocus(false, false)
    SendNUIMessage({ action = 'close' })
    TriggerServerEvent('orp-phone:closed')
end

RegisterCommand('+orp_phone', function()
    if isOpen then closePhone() return end
    TriggerServerEvent('orp-phone:open')
end)

RegisterKeyMapping('+orp_phone', 'Toggle smartphone', 'keyboard', Config.Key or 'K')

RegisterNetEvent('orp-phone:state', function(state, openNow)
    if openNow then
        isOpen = true
        SetNuiFocus(true, true)
    end
    if isOpen then
        -- the page closes on the same key as the game (while it has the keyboard, the game does not see the key)
        SendNUIMessage({ action = openNow and 'open' or 'sync', state = state, key = Config.Key or 'K', app = openNow and openOn or nil })
        if openNow then openOn = nil end
    end
end)

RegisterNUICallback('close', function(_, cb)
    closePhone()
    if cb then cb({ ok = true }) end
end)

-- What the page asks for goes to the server as it is; the server checks every value.
local forward = {
    sms = function(d) TriggerServerEvent('orp-phone:sms', d.to, d.text) end,
    read = function(d) TriggerServerEvent('orp-phone:read', d.peer) end,
    contact = function(d) TriggerServerEvent('orp-phone:contact', d.action, d.number, d.name) end,
    transfer = function(d) TriggerServerEvent('orp-phone:transfer', d.to, d.amount) end,
    service = function(d) TriggerServerEvent('orp-phone:callService', d.service, d.message) end,
    dial = function(d) TriggerServerEvent('orp-phone:dial', d.number) end,
    answer = function() TriggerServerEvent('orp-phone:answer') end,
    hangup = function() TriggerServerEvent('orp-phone:hangup') end,
    post = function(d) TriggerServerEvent('orp-phone:postFeed', d.text) end,
}

for name, send in pairs(forward) do
    RegisterNUICallback(name, function(d, cb)
        if type(d) == 'table' then send(d) end
        if cb then cb({ ok = true }) end
    end)
end

-- Give the cursor back when this resource stops with the phone open.
AddEventHandler('onClientResourceStop', function(name)
    if name == GetCurrentResourceName() and isOpen then
        isOpen = false
        SetNuiFocus(false, false)
    end
end)

-- Another resource in this game opens the phone, on an app if it names one ('messages', 'contacts', 'bank', 'call' (911),
-- 'feed', 'directory'): TriggerEvent('orp-phone:show', 'bank'). The server still decides whether the phone opens.
AddEventHandler('orp-phone:show', function(app)
    openOn = type(app) == 'string' and app:sub(1, 20) or nil
    if isOpen then closePhone() end
    TriggerServerEvent('orp-phone:open')
end)
