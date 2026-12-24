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

local function checkWaypoint(pos)
    local dx, dz = pos.x - waypoint.x, pos.z - waypoint.z
    local reach = tonumber(Config.WaypointReachedDistance) or 20
    if dx * dx + dz * dz <= reach * reach then
        waypoint = nil
        TriggerServerEvent('orp-map:clearWaypoint')
        SendNUIMessage({ action = 'waypoint', waypoint = false })
        Notify('Waypoint reached', { type = 'success' })
    end
end

-- Only while there is a waypoint: is the player there yet?
local watching = false
local function watchWaypoint()
    if watching or not setNuiLocation then return end
    watching = true
    CreateThread(function()
        while waypoint do
            local pos = GetEntityCoords(PlayerPedId())
            if pos then checkWaypoint(pos) end
            Wait(150)   -- 6 m at 140 km/h: one that lies beside the road is not driven past unseen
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
