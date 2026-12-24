-- orp-spawn client: opens NUI spawn picker on orp:characterReady or /spawn.

local isOpen = false

AddEventHandler('orp:characterReady', function()
    TriggerServerEvent('orp-spawn:requestOpen')
end)

RegisterNetEvent('orp-spawn:open', function(locations)
    if type(locations) ~= 'table' or #locations == 0 then return end
    isOpen = true
    SetNuiFocus(true, true)
    SendNUIMessage({ action = 'open', locations = locations })
end)

RegisterNUICallback('choose', function(data, cb)
    isOpen = false
    SetNuiFocus(false, false)
    SendNUIMessage({ action = 'close' })
    TriggerServerEvent('orp-spawn:choose', data and data.id or 'last')
    if cb then cb({ ok = true }) end
end)

-- A live ensure: a player who was still picking gets the picker back (the server knows who); the wait lets the
-- page load first.
AddEventHandler('onClientResourceStart', function(name, restarted)
    if name ~= GetCurrentResourceName() or not restarted then return end
    CreateThread(function()
        Wait(1500)
        TriggerServerEvent('orp-spawn:resume')
    end)
end)

AddEventHandler('onClientResourceStop', function(name)
    if name ~= GetCurrentResourceName() or not isOpen then return end
    isOpen = false
    SetNuiFocus(false, false)
end)

-- Closes the picker page without choosing, for a page another resource opened locally to show it (a showcase).
-- A picker the server offered stays pending there: the player is still held until they choose.
AddEventHandler('orp-spawn:closePage', function()
    if not isOpen then return end
    isOpen = false
    SetNuiFocus(false, false)
    SendNUIMessage({ action = 'close' })
end)
