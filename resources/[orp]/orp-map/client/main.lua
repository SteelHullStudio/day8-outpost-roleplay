local isOpen = false
local lastLoc = { pos = { x = 0, y = 0, z = 0 }, heading = 0 }
local waypoint = nil
-- Day8 gives the page the location itself while the map is open: no script runs for a player who walks with the map
-- closed. An older Day8 has only the event.
local setNuiLocation = rawget(_G, 'SetNuiLocation')

local function closeMap()
    if not isOpen then return end
    isOpen = false
    SetNuiFocus(false, false)
    if setNuiLocation then setNuiLocation(false) end
    SendNUIMessage({ action = 'close' })
end

-- Is the player at the waypoint? Then it is cleared. Returns how far there still is to go, or nil when it is done.
local function checkWaypoint(pos)
    local dx, dz = pos.x - waypoint.x, pos.z - waypoint.z
    local left = math.sqrt(dx * dx + dz * dz) - (tonumber(Config.WaypointReachedDistance) or 20)
    if left > 0 then return left end
    waypoint = nil
    TriggerServerEvent('orp-map:clearWaypoint')
    SendNUIMessage({ action = 'waypoint', waypoint = false })
    Notify('Waypoint reached', { type = 'success' })
    return nil
end

-- Only while there is a waypoint: is the player there yet? Far away it looks once a second, close by up to ten times, so
-- that one beside the road is not missed at 200 km/h.
local watching = false
local function watchWaypoint()
    if watching or not setNuiLocation then return end
    watching = true
    CreateThread(function()
        while waypoint do
            local pos = GetEntityCoords(PlayerPedId())
            local left = pos and checkWaypoint(pos)
            Wait(left and math.max(100, math.min(1000, math.floor(left / 80 * 1000))) or 100)
        end
        watching = false
    end)
end

if not setNuiLocation then
    AddEventHandler('playerLocationChanged', function(loc)
        if type(loc) ~= 'table' or type(loc.pos) ~= 'table' then return end
        lastLoc = loc
        if isOpen then SendNUIMessage({ action = 'pos', loc = loc }) end
        if waypoint then checkWaypoint(loc.pos) end
    end)
end

RegisterNetEvent('orp-map:waypoint', function(wp)
    waypoint = wp or nil
    if waypoint then watchWaypoint() end
    SendNUIMessage({ action = 'waypoint', waypoint = wp or false })
end)

-- An ensure while the map is open: give the cursor back before this instance goes away
AddEventHandler('onClientResourceStop', function(res)
    if res == GetCurrentResourceName() then closeMap() end
end)

-- After an ensure the waypoint is only known to the server (kept on disk there): ask for it again
AddEventHandler('onClientResourceStart', function(res, restarted)
    if res == GetCurrentResourceName() and restarted then TriggerServerEvent('orp-map:resync') end
end)

RegisterCommand('+orp_map', function()
    if isOpen then closeMap() return end
    isOpen = true
    SetNuiFocus(true, true)
    if setNuiLocation then
        local me = PlayerPedId()
        local pos = GetEntityCoords(me)
        if pos then lastLoc = { pos = { x = pos.x, y = pos.y, z = pos.z }, heading = GetEntityHeading(me) or 0 } end
        setNuiLocation(true)
    end
    SendNUIMessage({ action = 'open', loc = lastLoc, waypoint = waypoint or false, tiers = Config.ShowTiers, key = Config.Key or 'M' })
end)

RegisterKeyMapping('+orp_map', 'Open the map', 'keyboard', Config.Key or 'M')

RegisterNUICallback('close', function(_, cb)
    closeMap()
    cb({ ok = true })
end)

RegisterNUICallback('setWaypoint', function(data, cb)
    local x, z = tonumber(data and data.x), tonumber(data and data.z)
    if not x or not z then cb({ ok = false }) return end
    TriggerServerEvent('orp-map:setWaypoint', x, z, tostring(data.label or 'Waypoint'))
    cb({ ok = true })
end)

RegisterNUICallback('clearWaypoint', function(_, cb)
    waypoint = nil
    TriggerServerEvent('orp-map:clearWaypoint')
    SendNUIMessage({ action = 'waypoint', waypoint = false })
    cb({ ok = true })
end)
