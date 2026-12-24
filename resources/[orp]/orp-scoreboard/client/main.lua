local isOpen = false
local pending, asked = false, 0

local function closeBoard()
    pending = false
    if not isOpen then return end
    isOpen = false
    SetNuiFocus(false, false)
    SendNUIMessage({ action = 'close' })
end

-- The page takes the keyboard only once the server answered: a page that is not shown yet but holds the keyboard could
-- not be closed by any key.
local function toggleBoard()
    if isOpen then closeBoard() return end
    if pending then return end
    pending = true
    asked = asked + 1
    local mine = asked
    TriggerServerEvent('orp-scoreboard:request')
    SetTimeout(3000, function() if asked == mine then pending = false end end)
end

RegisterCommand('+orp_scoreboard', toggleBoard)
RegisterCommand('+orp_players', toggleBoard)

RegisterKeyMapping('+orp_scoreboard', 'Open the scoreboard', 'keyboard', Config.Key or 'F9')
RegisterKeyMapping('+orp_players', 'Open the player list', 'keyboard', Config.PlayersKey or 'I')

RegisterNetEvent('orp-scoreboard:snapshot', function(data)
    if not isOpen and not pending then return end
    pending = false
    if not isOpen then
        isOpen = true
        SetNuiFocus(true, true)
    end
    -- the page closes on the same keys as the game (while it has the keyboard, the game does not see them)
    SendNUIMessage({ action = 'open', data = data, keys = { Config.Key or 'F9', Config.PlayersKey or 'I' } })
end)

-- An ensure while the board is open: give the cursor back before this instance goes away
AddEventHandler('onClientResourceStop', function(res)
    if res == GetCurrentResourceName() then closeBoard() end
end)

RegisterNUICallback('close', function(_, cb)
    closeBoard()
    if cb then cb({ ok = true }) end
end)
