local visible = Config.VisibleByDefault ~= false
local ready = Config.WaitForCharacter == false
local zooms = type(Config.Zooms) == 'table' and #Config.Zooms > 0 and Config.Zooms or { 0.75, 1.0, 1.35, 1.8 }
local zoomIdx = math.max(1, math.min(#zooms, tonumber(Config.DefaultZoom) or 2))
local warned = false

local function shown() return visible and ready end

-- What the page shows now: { x, z, heading, voxels }. A tick that would change none of it is not sent: the page
-- redraws the whole map for every tick, and a player who stands still would cost five redraws a second for nothing.
local onPage = nil
local setNuiPlace = type(rawget(_G, 'GetRadarChanges')) == 'function' and rawget(_G, 'SetNuiPlace') or nil

local function applyShown()
    onPage = nil   -- shown again (or the page loaded again): the next tick sends everything
    if setNuiPlace then setNuiPlace(shown(), math.max(100, tonumber(Config.RefreshMs) or 200)) end
    SendNUIMessage({ action = shown() and 'show' or 'hide' })
end

local function sendConfig()
    SendNUIMessage({
        action = 'config',
        width = tonumber(Config.Width) or 25,
        height = tonumber(Config.Height) or 20,
        offsetX = tonumber(Config.OffsetX) or 0,
        offsetY = tonumber(Config.OffsetY) or 0,
        followConditions = Config.FollowConditions ~= false,
        rotate = Config.Rotate ~= false,
        blips = Config.ShowBlips ~= false,
        waypoint = Config.ShowWaypoint ~= false,
        zoom = zooms[zoomIdx],
    })
    applyShown()
end

-- only the players and hostiles the settings ask for, and only what the page draws of them
local function dotsOf(entities)
    local keep = {}
    for _, e in ipairs(entities or {}) do
        if (e.isPlayer and Config.ShowPlayers ~= false) or (e.hostile and Config.ShowHostiles == true) then
            keep[#keep + 1] = { x = e.x, z = e.z, player = e.isPlayer == true }
        end
    end
    return keep
end

local function scan()
    local fn = rawget(_G, 'GetRadarVoxels')
    if not fn then
        if not warned then
            warned = true
            print('[orp-minimap] GetRadarVoxels is missing: no terrain on the map (needs Day8Core 0.7.156 or newer)')
        end
        return nil
    end
    local ok, v = pcall(fn, tonumber(Config.VoxelRadius) or 28, 1)
    if not ok or type(v) ~= 'table' then return nil end
    v.entities = dotsOf(v.entities)
    return v
end

-- the same dots of players and zombies
local function sameDots(a, b)
    local ea, eb = a.entities or {}, b.entities or {}
    if #ea ~= #eb then return false end
    for i = 1, #ea do
        local x, y = ea[i], eb[i]
        if x.player ~= y.player or math.abs((x.x or 0) - (y.x or 0)) > 0.1 or math.abs((x.z or 0) - (y.z or 0)) > 0.1 then return false end
    end
    return true
end

-- the same terrain slice the page draws (levels[1]): the same block in the middle, and cell by cell only when asked,
-- as that is a loop over some 3,000 cells
local function sameTerrain(a, b, cellByCell)
    if a.cx ~= b.cx or a.cy ~= b.cy or a.cz ~= b.cz or a.size ~= b.size then return false end
    if not cellByCell then return true end
    local la, lb = type(a.levels) == 'table' and a.levels[1], type(b.levels) == 'table' and b.levels[1]
    if type(la) ~= 'table' or type(lb) ~= 'table' or #la ~= #lb then return la == lb end
    for i = 1, #la do if la[i] ~= lb[i] then return false end end
    return true
end

-- What changed around the player since the last look (Day8Core 0.7.232): the table for the page, or nil when there is
-- nothing new. whole: everything, for a page that has nothing yet. Without this native the whole area is read and
-- compared on every look (GetRadarVoxels), as before.
local radarChanges = rawget(_G, 'GetRadarChanges')
if type(radarChanges) ~= 'function' then radarChanges = nil end
local wantWhole, changesSent = true, 0   -- changesSent goes along with every tick: the page sees that it missed one

local function lookAround(radius, levels, whole)
    whole = whole or wantWhole
    local ok, d = pcall(radarChanges, radius, levels, whole)
    if not ok or type(d) ~= 'table' then
        if whole then wantWhole = true end
        return nil
    end
    if d.full then wantWhole = false end
    return d
end

-- What of the changes the page has to know: nil when none of it shows on the map.
local shownNow = { entities = {} }
local function news(d)
    if not d then return nil end
    local dots = d.entities and dotsOf(d.entities)
    if dots and not d.full and sameDots({ entities = dots }, shownNow) then dots = nil end
    if not d.full and not d.changes and not dots and d.cx == shownNow.cx and d.cy == shownNow.cy and d.cz == shownNow.cz then return nil end
    shownNow.cx, shownNow.cy, shownNow.cz = d.cx, d.cy, d.cz
    if dots then shownNow.entities = dots end
    d.entities = dots
    changesSent = changesSent + 1
    return d
end

AddEventHandler('orp:characterSelecting', function()
    ready = false
    applyShown()
end)

AddEventHandler('orp:characterReady', function()
    ready = true
    applyShown()
end)

-- The server's answer to orp-minimap:ready when the character was chosen before this instance started (an ensure).
RegisterNetEvent('orp-minimap:resume', function()
    if ready then return end
    ready = true
    applyShown()
end)

-- orp-hud lists the injuries and illnesses (orp-health, orp-hygiene) and the game's buffs that take health above the
-- vitals, and the minimap sits above that list. orp-hud says how many lines it shows; only from an older orp-hud,
-- which does not, the list it is sent is counted here.
local hudCounts = false
AddEventHandler('orp-hud:conditionsShown', function(n)
    hudCounts = true
    SendNUIMessage({ action = 'conditions', count = tonumber(n) or 0 })
end)

AddEventHandler('orp-hud:conditions', function(list)
    if hudCounts then return end
    local n = 0
    if type(list) == 'table' then for _ in pairs(list) do n = n + 1 end end
    SendNUIMessage({ action = 'conditions', count = n })
end)

RegisterNetEvent('orp-map:waypoint', function(wp)
    SendNUIMessage({ action = 'waypoint', waypoint = type(wp) == 'table' and { x = wp.x, z = wp.z } or false })
end)

-- After an ensure of this resource the waypoint is only known to orp-map (it answers with orp-map:waypoint).
AddEventHandler('onClientResourceStart', function(name, restarted)
    if name == GetCurrentResourceName() and restarted then TriggerServerEvent('orp-map:resync') end
end)

local function toggle()
    visible = not visible
    applyShown()
end

local function zoom(step)
    zoomIdx = math.max(1, math.min(#zooms, zoomIdx + step))
    SendNUIMessage({ action = 'zoom', zoom = zooms[zoomIdx] })
end

RegisterCommand('minimap', toggle, false)
RegisterCommand('+orp_minimap', function() if not IsNuiFocused() then toggle() end end, false)
RegisterCommand('+orp_minimap_in', function() if not IsNuiFocused() then zoom(1) end end, false)
RegisterCommand('+orp_minimap_out', function() if not IsNuiFocused() then zoom(-1) end end, false)
RegisterKeyMapping('+orp_minimap', 'Show or hide the minimap', 'keyboard', Config.ToggleKey or 'N')
RegisterKeyMapping('+orp_minimap_in', 'Minimap zoom in', 'keyboard', Config.ZoomInKey or 'EQUALS')
RegisterKeyMapping('+orp_minimap_out', 'Minimap zoom out', 'keyboard', Config.ZoomOutKey or 'MINUS')

RegisterNUICallback('ready', function(_, cb)
    cb({ ok = true })
    sendConfig()
end)

-- The page missed a message.
RegisterNUICallback('blocks', function(_, cb)
    cb({ ok = true })
    wantWhole = true
end)

exports('SetMinimapVisible', function(on)
    visible = on == true
    applyShown()
end)

exports('IsMinimapVisible', function() return shown() end)

-- Where the player is: x, z, heading, false while the page has them there already, nil without a player.
local function whereNow()
    local ped = PlayerPedId()
    local pos = ped and GetEntityCoords(ped)
    if not pos then return nil end
    local heading = GetEntityHeading(ped) or 0
    if onPage and math.abs(pos.x - onPage.x) <= 0.05 and math.abs(pos.z - onPage.z) <= 0.05 and math.abs(heading - onPage.heading) <= 0.5 then
        return false
    end
    return pos.x, pos.z, heading
end

local INTERVAL, RADIUS = math.max(100, tonumber(Config.RefreshMs) or 200), tonumber(Config.VoxelRadius) or 28

-- Day8 gives the page the place itself (SetNuiPlace): the script only looks for new blocks and dots, and a player who
-- stands still costs one answer (false) each time.
local function blocksOnly()
    while true do
        Wait(INTERVAL * 2)
        if visible and ready then
            local ok, d = pcall(radarChanges, RADIUS, 1, wantWhole or not onPage)
            if ok and d then
                if d.full then wantWhole = false end
                onPage = true
                d = news(d)
                if d then SendNUIMessage({ action = 'tick', blocks = d, number = changesSent }) end
            end
        end
    end
end

CreateThread(function()
    Wait(1000)
    sendConfig()
    if not ready then TriggerServerEvent('orp-minimap:ready') end
    local tick, cellsAt = 0, -1000
    if setNuiPlace then return blocksOnly() end
    while true do
        Wait(INTERVAL)
        if visible and ready then
            local x, z, heading = whereNow()   -- x: false when the page has the player there already, nil without a player
            if x ~= nil then
                tick = tick + 1
                -- terrain every second tick keeps the scan cheap; a new block in the middle or a moved dot is seen at
                -- once, a door or a block that changes elsewhere within a second
                local voxels, blocks = nil, nil
                if radarChanges then
                    if tick % 2 == 1 or wantWhole or not onPage then
                        blocks = lookAround(RADIUS, 1, not onPage)
                        if blocks then blocks = news(blocks) end
                    end
                elseif tick % 2 == 1 then
                    voxels = scan()
                end
                local newTerrain = false
                if voxels then
                    local had = onPage and onPage.voxels
                    if type(had) ~= 'table' then
                        newTerrain = true
                    else
                        local now = GetGameTimer()
                        local cellByCell = now - cellsAt >= 1000
                        if cellByCell then cellsAt = now end
                        newTerrain = not sameDots(voxels, had) or not sameTerrain(voxels, had, cellByCell)
                    end
                end
                if x or newTerrain or blocks then
                    if not onPage then onPage = {} end
                    if x then onPage.x, onPage.z, onPage.heading = x, z, heading end
                    if newTerrain then onPage.voxels = voxels end
                    SendNUIMessage({
                        action = 'tick', x = onPage.x, z = onPage.z, heading = onPage.heading,
                        voxels = newTerrain and voxels or nil, blocks = blocks, number = radarChanges and changesSent or nil,
                    })
                end
            end
        end
    end
end)
