local last = {}

RegisterNetEvent('orp-health:status', function(list)
    last = type(list) == 'table' and list or {}
    TriggerEvent('orp-hud:conditions', last)
end)

AddEventHandler('itemUsed', function(item, count, consumed)
    if type(item) == 'string' then TriggerServerEvent('orp-health:used', item, consumed ~= false) end
end)

-- Asks the server for the real status again, e.g. after a showcase or cutscene showed demo conditions on the HUD.
AddEventHandler('orp-health:refresh', function()
    TriggerServerEvent('orp-health:ready')
end)

AddEventHandler('orp-hud:ready', function()
    TriggerEvent('orp-hud:conditions', last)
end)

CreateThread(function()
    Wait(3000)
    TriggerServerEvent('orp-health:ready')
end)

-- Take our lines off the HUD when we stop, so they do not stay there frozen.
AddEventHandler('onClientResourceStop', function(name)
    if name ~= GetCurrentResourceName() then return end
    last = {}
    TriggerEvent('orp-hud:conditions', {})
end)
