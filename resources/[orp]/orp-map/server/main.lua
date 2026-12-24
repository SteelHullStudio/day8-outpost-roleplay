local waypoints = {}

local function blipId(source) return 'wp:' .. source end

-- Waypoints are also kept on disk so an ensure does not wipe them. A key only counts while the same account is still
-- on that source: after a disconnect or a server restart it is thrown away.
local function account(src) return GetPlayerSteamId(src) or GetPlayerName(src) end

local function clear(source, tell)
    if waypoints[source] then
        RemoveBlip(blipId(source))
        waypoints[source] = nil
    end
    DeleteResourceKvp('wp:' .. tostring(source))
    -- every screen of that player that shows the waypoint (the map, orp-minimap) hears that it is gone
    if tell then TriggerClientEvent('orp-map:waypoint', source, false) end
end

local function addWaypointBlip(source, wp)
    AddBlip(blipId(source), {
        pos = { x = wp.x, y = wp.y, z = wp.z },
        icon = 'ui_game_symbol_map_waypoint_set',
        label = wp.label,
        color = { r = 227, g = 84, b = 26 },
        visibleTo = { source },
    })
end

RegisterNetEvent('orp-map:setWaypoint', function(x, z, label)
    local source = source
    x, z = tonumber(x), tonumber(z)
    if not x or not z or x ~= x or z ~= z then return end
    local info = GetMapInfo()
    if x < info.minX or x > info.maxX or z < info.minZ or z > info.maxZ then return end
    label = tostring(label or 'Waypoint'):sub(1, 60)
    local y = GetTerrainHeight(x, z)
    waypoints[source] = { x = x, y = y, z = z, label = label }
    addWaypointBlip(source, waypoints[source])
    SetResourceKvp('wp:' .. tostring(source), { account = tostring(account(source)), x = x, y = y, z = z, label = label })
    TriggerClientEvent('orp-map:waypoint', source, waypoints[source])
end)

RegisterNetEvent('orp-map:clearWaypoint', function()
    local source = source
    clear(source, true)
end)

RegisterNetEvent('orp-map:resync', function()
    local source = source
    if waypoints[source] then TriggerClientEvent('orp-map:waypoint', source, waypoints[source]) end
end)

AddEventHandler('onResourceStart', function(name)
    if name ~= GetCurrentResourceName() then return end
    local keep = {}
    for _, s in ipairs(GetPlayers() or {}) do keep[tostring(s)] = tostring(account(tonumber(s) or s)) end
    for _, key in ipairs(GetResourceKvpKeys('wp:') or {}) do
        local s = key:match('^wp:(%d+)$')
        local wp = GetResourceKvp(key)
        if s and keep[s] and type(wp) == 'table' and keep[s] == tostring(wp.account) and tonumber(wp.x) and tonumber(wp.z) then
            local src = tonumber(s)
            waypoints[src] = { x = tonumber(wp.x), y = tonumber(wp.y) or 0, z = tonumber(wp.z), label = tostring(wp.label or 'Waypoint') }
            addWaypointBlip(src, waypoints[src])
        else
            DeleteResourceKvp(key)
        end
    end
end)

AddEventHandler('playerDropped', function(player)
    clear(type(player) == 'table' and player.source or player)
end)
