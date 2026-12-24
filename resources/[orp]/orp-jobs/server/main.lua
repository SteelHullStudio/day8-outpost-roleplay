local core = exports['orp-core']
local routes = {}
local zones = {}
local lockerUsed = {}
local handingIn = {}    -- [character id] = the route whose crates the game is taking now

local D = Config.Deliveries
-- An older config.default.lua named the work truck vehicle4x4TruckPlaceable, which is no item of this game version, so
-- no truck appeared: a config.lua that still has exactly that name gets the right one.
if type(D.Truck) == 'table' and D.Truck.item == 'vehicle4x4TruckPlaceable' then
    D.Truck.item = 'vehicleTruck4x4Placeable'
    print("Deliveries.Truck.item 'vehicle4x4TruckPlaceable' is no item of this game; using 'vehicleTruck4x4Placeable'. Set it in config.lua.")
end
local function reply(s, t) if type(s) == 'number' and s > 0 then SendChatMessage(s, t) end end
local function cur(n) return '$' .. tostring(math.floor(n)) end
local function waitText(sec)
    sec = math.max(1, math.ceil(sec))
    if sec < 60 then return sec .. ' s' end
    return math.ceil(sec / 60) .. ' min'
end

local function charId(player)
    if type(player) == 'string' then return (player:match('^%d+$') or player:match('^%d+#%d+$')) and player or nil end
    if type(player) ~= 'number' or player <= 0 then return nil end
    local byChar = rawget(_G, 'GetPlayerCharacterId')
    if byChar then return byChar(player) end
    local s = GetPlayerSteamId(player)
    return s and (s:gsub('^Steam_', '')) or nil
end

local function sourceOf(id)
    for _, p in ipairs(core:GetOnlinePlayers()) do if p.id == id then return p.source end end
    return nil
end

local function nameOf(id)
    local c = id and core:GetCharacter(id)
    return c and c.name or tostring(id)
end

local function log(message) TriggerEvent('orp:log', 'jobs', message, {}) end

local function notify(s, t, kind)
    if type(s) ~= 'number' or s <= 0 then return end
    local n = rawget(_G, 'Notify')
    if n then n(s, t, { type = kind or 'info' }) else SendChatMessage(s, t) end
end

local function centre(shape)
    return shape.center or { x = (shape.min.x + shape.max.x) / 2, y = shape.min.y, z = (shape.min.z + shape.max.z) / 2 }
end

local function dist2d(a, b) return math.sqrt((a.x - b.x) ^ 2 + (a.z - b.z) ^ 2) end

local function hasJob(id, job) return core:GetCharacter(id) ~= nil and core:GetJob(id).name == job end

local function find(list, id) for _, x in ipairs(list) do if x.id == id then return x end end return nil end

local function routeFor(destId)
    local dest = find(D.Destinations, destId)
    if not dest then return nil end
    local d = dist2d(centre(D.Depot.shape), centre(dest.shape))
    local km = d / 1000
    return {
        dest = dest.id, label = dest.label, distance = math.floor(d),
        pay = math.floor(D.BasePay + D.PayPerKm * km),
        minSeconds = math.floor(d / D.MaxSpeed),
        limit = math.floor(D.SecondsPerKm * km + D.ExtraSeconds),
    }
end

local trucks, dropTruck = {}, {}

local function removeTruck(id)
    local eid = trucks[id]
    trucks[id] = nil
    if not eid or not rawget(_G, 'DeleteVehicle') then return end
    local v = GetVehicle(eid)
    if not v then return end
    if v.driver or #v.passengers > 0 then dropTruck[eid] = true return end
    DeleteVehicle(eid)
end

local function giveTruck(id, src)
    local t = D.Truck
    if not t or not rawget(_G, 'SpawnVehicle') then return end
    if trucks[id] and GetVehicle(trucks[id]) then return end
    local p = GetPlayer(src)
    if not p or not p.position then return end
    local n
    UpdateResourceKvp('truckCounter', function(c) n = (tonumber(c) or 0) + 1; return n end)
    local steam = (tostring(id):gsub('#.*$', ''))
    local eid, err = SpawnVehicle(t.item, { x = p.position.x + 4, y = p.position.y + 0.5, z = p.position.z }, 0,
        { owner = steam, fuel = 1000000, plate = ('%s-%03d'):format(t.platePrefix or 'JOB', n % 1000) })
    if not eid then log('work truck for ' .. nameOf(id) .. ' failed: ' .. tostring(err)) return end
    trucks[id] = eid
    notify(src, 'Your work truck is next to you', 'info')
end

local function startDelivery(player, destId)
    local id = charId(player)
    if not id or not hasJob(id, D.Job) then return false, 'only for truckers (/jobs)' end
    local old = routes[id]
    if old and not handingIn[id] and os.time() - (old.startedAt or 0) > (old.limit or 0) then routes[id] = nil; old = nil end
    if old then return false, 'you already have a route (/route)' end
    local last = GetPlayerData(id, 'lastRoute')
    if last and os.time() - last < D.CooldownMinutes * 60 then
        return false, 'the next route is ready in ' .. waitText(D.CooldownMinutes * 60 - (os.time() - last))
    end
    if not destId then
        local pick = D.Destinations[math.random(#D.Destinations)]
        destId = pick.id
    end
    local r = routeFor(destId)
    if not r then return false, 'unknown destination' end
    local src = sourceOf(id)
    if not src then return false, 'the trucker must be online to load the cargo' end
    local given, err = GiveItem(src, D.CargoItem, D.CargoCount)
    if not given then return false, 'could not load the cargo: ' .. tostring(err) end
    r.startedAt = os.time()
    routes[id] = r
    giveTruck(id, src)
    SetPlayerData(id, 'lastRoute', r.startedAt)
    return true, r
end

local function settle(player, r, now)
    local id = charId(player)
    if not id or not r then return false, 'no route' end
    now = now or os.time()
    local took = now - r.startedAt
    if took < r.minSeconds then
        log(('%s delivered %s in %d s, faster than possible (%d s)'):format(nameOf(id), r.dest, took, r.minSeconds))
        return false, 'that was faster than any vehicle; the delivery is refused'
    end
    if took > r.limit then return false, ('too late (limit %d min)'):format(math.floor(r.limit / 60)) end
    core:AddMoney(id, 'bank', r.pay, 'delivery ' .. r.dest)
    local share = math.floor(r.pay * D.SocietyPercent / 100)
    if share > 0 then core:AddSocietyMoney(D.Job, share, 'delivery ' .. r.dest) end
    log(('%s delivered to %s: %d m in %d s, %s'):format(nameOf(id), r.dest, r.distance, took, cur(r.pay)))
    TriggerEvent('orp:deliveryDone', id, r.dest, r.distance, took, r.pay)
    return true, r.pay
end

local function takeFromLocker(player, lockerId, index)
    local id = charId(player)
    local l = find(Config.Lockers, lockerId)
    if not l then return false, 'unknown locker' end
    if not id or not hasJob(id, l.job) or not core:IsOnDuty(id) then return false, ('only for %s on duty'):format(l.job) end
    local s = l.items[tonumber(index)]
    if not s then return false, 'no such item (/locker)' end
    local k = lockerId .. id
    if lockerUsed[k] and os.time() - lockerUsed[k] < Config.LockerCooldownMinutes * 60 then
        return false, 'the locker is yours again in ' .. waitText(Config.LockerCooldownMinutes * 60 - (os.time() - lockerUsed[k]))
    end
    local src = sourceOf(id)
    if not src then return false, 'must be online' end
    local ok, err = core:RemoveSocietyMoney(l.job, s.cost, 'locker ' .. s.item)
    if not ok then return false, 'the job account cannot pay (' .. tostring(err) .. ')' end
    local given, gerr = GiveItem(src, s.item, s.count)
    if not given then
        core:AddSocietyMoney(l.job, s.cost, 'locker refund')
        return false, tostring(gerr)
    end
    lockerUsed[k] = os.time()
    log(('%s took %s x%d from %s'):format(nameOf(id), s.item, s.count, lockerId))
    return true, s
end

local function zoneOf(source, kind)
    for zid, z in pairs(zones) do
        if z.kind == kind and IsPlayerInZone(source, zid) then return z.def end
    end
    return nil
end

local function bearingText(source, shape)
    local p = GetPlayer(source)
    if not p then return '' end
    local c = centre(shape)
    local dx, dz = c.x - p.position.x, c.z - p.position.z
    local names = { 'N', 'NE', 'E', 'SE', 'S', 'SW', 'W', 'NW' }
    local a = math.deg((math.atan2 or math.atan)(dx, dz)) % 360
    return ('%d m %s'):format(math.floor(math.sqrt(dx * dx + dz * dz)), names[math.floor((a + 22.5) / 45) % 8 + 1])
end

local refreshPoints

local function doStart(source)
    if not zoneOf(source, 'depot') then return notify(source, ('Routes start at the %s, %s.'):format(D.Depot.label, bearingText(source, D.Depot.shape)), 'error') end
    local ok, r = startDelivery(source)
    refreshPoints()
    if not ok then return notify(source, 'No route: ' .. tostring(r), 'error') end
    notify(source, ('Route: %d cargo crates to %s, %d m. Pay %s. Time limit %d min. /route'):format(
        D.CargoCount, r.label, r.distance, cur(r.pay), math.floor(r.limit / 60)), 'success')
end

RegisterCommand('startdelivery', doStart, { help = 'Starts a delivery (truckers, at the depot)' })

RegisterCommand('route', function(source)
    local r = routes[charId(source)]
    if not r then return notify(source, 'No route. /startdelivery at the depot.', 'error') end
    local dest = find(D.Destinations, r.dest)
    local left = r.startedAt + r.limit - os.time()
    if left <= 0 then return notify(source, ('Too late for %s. /canceldelivery, or start a new route at the depot.'):format(r.label), 'error') end
    notify(source, ('%s: %s, %d min left, pay %s.'):format(r.label, bearingText(source, dest.shape), math.max(0, math.floor(left / 60)), cur(r.pay)))
end, { help = 'Where your delivery goes' })

-- One hand-in at a time: a second press while the game takes the crates must not pay the route twice.
local function doDeliver(source)
    local id = charId(source)
    local r = id and routes[id]
    if not r then return notify(source, 'No route. /startdelivery at the depot.', 'error') end
    local here = zoneOf(source, 'dest')
    if not here or here.id ~= r.dest then return notify(source, ('This is not %s (%s).'):format(r.label, bearingText(source, find(D.Destinations, r.dest).shape)), 'error') end
    if handingIn[id] then return end
    handingIn[id] = r
    TakeItem(source, D.CargoItem, D.CargoCount, function(taken, why)
        handingIn[id] = nil
        if routes[id] ~= r then return end
        if not taken then return notify(source, ('Bring all %d cargo crates (%s).'):format(D.CargoCount, tostring(why)), 'error') end
        routes[id] = nil
        refreshPoints()
        local ok, res = settle(id, r)
        notify(source, ok and ('Delivered. %s on your bank.'):format(cur(res)) or ('Not paid: ' .. tostring(res)), ok and 'success' or 'error')
    end)
end

RegisterCommand('deliver', doDeliver, { help = 'Hands in the cargo at the destination' })

RegisterCommand('canceldelivery', function(source)
    local id = charId(source)
    if not id or not routes[id] then return notify(source, 'No route.', 'error') end
    if handingIn[id] then return notify(source, 'The crates are being handed in.', 'error') end
    routes[id] = nil
    refreshPoints()
    notify(source, 'Route cancelled. The crates are worthless now.')
end, { help = 'Cancels your delivery' })

local function doLocker(source, args)
    local l = zoneOf(source, 'locker')
    if not l then return notify(source, 'Not at a job locker.', 'error') end
    if not args[1] then
        local items = {}
        for i, it in ipairs(l.items) do
            items[#items + 1] = { item = it.item, label = it.item, right = cur(it.cost), description = ('x%d, paid by the job account'):format(it.count),
                command = 'locker ' .. i }
        end
        local ok, r = pcall(function() return exports['orp-target']:OpenMenu(source, { title = l.label, subtitle = l.job .. ' on duty', items = items }) end)
        if ok and r == true then return end
        reply(source, ('[ffd200]%s[-] (%s on duty, paid by the job account): /locker <number>'):format(l.label, l.job))
        for i, s in ipairs(l.items) do reply(source, ('%d. %s x%d, %s'):format(i, s.item, s.count, cur(s.cost))) end
        return
    end
    local ok, res = takeFromLocker(source, l.id, args[1])
    notify(source, ok and ('%s x%d is at your feet.'):format(res.item, res.count) or ('Not taken: ' .. tostring(res)), ok and 'success' or 'error')
end

RegisterCommand('locker', doLocker, { help = 'A job locker: list or take supplies', params = { { name = 'number', help = 'optional' } } })

refreshPoints = function()
    local set = rawget(_G, 'SetInteractionVisibleTo')
    if not set then return end
    local sm = rawget(_G, 'SetMarkerVisibleTo') or function() end
    set('jobs_depot', core:GetPlayersWithJob(D.Job))
    sm('jobs_depot', core:GetPlayersWithJob(D.Job))
    for _, d in ipairs(D.Destinations) do
        local list = {}
        for id, r in pairs(routes) do
            local src = r.dest == d.id and sourceOf(id)
            if src then list[#list + 1] = src end
        end
        set('jobs_dest_' .. d.id, list)
        sm('jobs_dest_' .. d.id, list)
    end
    for _, l in ipairs(Config.Lockers) do
        set('jobs_locker_' .. l.id, core:GetPlayersWithJob(l.job))
        sm('jobs_locker_' .. l.id, core:GetPlayersWithJob(l.job))
    end
end

AddEventHandler('interactionPressed', function(player, id)
    if type(id) ~= 'string' then return end
    if id == 'jobs_depot' then doStart(player.source)
    elseif id:match('^jobs_dest_') then doDeliver(player.source)
    elseif id:match('^jobs_locker_') then doLocker(player.source, {}) end
end)
AddEventHandler('orp:jobChanged', function() SetTimeout(100, refreshPoints) end)
AddEventHandler('orp:playerLoaded', function() SetTimeout(100, refreshPoints) end)

AddEventHandler('zoneEnter', function(player, zone)
    local z = zones[zone]
    if not z or rawget(_G, 'AddInteraction') then return end
    local s = player.source
    if z.kind == 'depot' and hasJob(charId(s), D.Job) then
        reply(s, ('[ffd200]%s[-]: /startdelivery'):format(z.def.label))
    elseif z.kind == 'dest' then
        local r = routes[charId(s)]
        if r and r.dest == z.def.id then reply(s, ('[ffd200]%s[-]: /deliver'):format(z.def.label)) end
    elseif z.kind == 'locker' and hasJob(charId(s), z.def.job) then
        reply(s, ('[ffd200]%s[-]: /locker'):format(z.def.label))
    end
end)

-- The end of a shift: a trucker who leaves the server or switches to another character loses the route, and the
-- work truck goes (once whoever sits in it has stepped out).
local function endShift(id)
    if not id then return end
    if routes[id] then routes[id] = nil SetTimeout(100, refreshPoints) end
    removeTruck(id)
end

AddEventHandler('playerDropped', function(player) endShift(charId(player.source)) end)

-- orp-core: a character leaves the world, also when the player switches to another of their characters
AddEventHandler('orp:playerUnloaded', function(_, id) endShift(id) end)

AddEventHandler('orp:jobChanged', function(player)
    local id = charId(player)
    if id and trucks[id] and not hasJob(id, D.Job) then removeTruck(id) end
end)

AddEventHandler('vehicleExited', function(player, vehicle)
    if not vehicle or not dropTruck[vehicle.entityId] then return end
    local v = GetVehicle(vehicle.entityId)
    if v and not v.driver and #v.passengers == 0 then dropTruck[vehicle.entityId] = nil DeleteVehicle(vehicle.entityId) end
end)

AddEventHandler('orp:characterDeleted', function(id)
    routes[id] = nil
    DeletePlayerData(id, 'lastRoute')
end)

-- Running routes, work trucks and locker cooldowns only live in memory. They are put on disk when this resource
-- stops and taken back after an ensure, so a trucker keeps the route he carries the cargo for and his truck is not
-- left behind in the world. After a server start they are thrown away.
AddEventHandler('onResourceStop', function(name)
    if name ~= GetCurrentResourceName() then return end
    local drop = {}
    for eid in pairs(dropTruck) do drop[tostring(eid)] = true end   -- string keys: a sparse number-keyed table is no JSON
    SetResourceKvp('live', { routes = routes, trucks = trucks, dropTruck = drop, lockerUsed = lockerUsed })
end)

local function restore(live)
    if type(live) ~= 'table' then return end
    for id, r in pairs(live.routes or {}) do
        if type(r) == 'table' and sourceOf(id) then routes[id] = r end
    end
    for eid in pairs(live.dropTruck or {}) do
        if tonumber(eid) then dropTruck[tonumber(eid)] = true end
    end
    for id, eid in pairs(live.trucks or {}) do
        trucks[id] = tonumber(eid)
        if not trucks[id] or not sourceOf(id) or not hasJob(id, D.Job) then removeTruck(id) end
    end
    for k, t in pairs(live.lockerUsed or {}) do
        if tonumber(t) and os.time() - t < Config.LockerCooldownMinutes * 60 then lockerUsed[k] = tonumber(t) end
    end
end

AddEventHandler('onResourceStart', function(name, restarted)
    if name ~= GetCurrentResourceName() then return end
    local live = GetResourceKvp('live')
    DeleteResourceKvp('live')
    if restarted then restore(live) end
    local function add(zid, kind, def) AddZone(zid, def.shape) zones[zid] = { kind = kind, def = def } end
    add('jobs_' .. D.Depot.id, 'depot', D.Depot)
    for _, d in ipairs(D.Destinations) do add('jobs_' .. d.id, 'dest', d) end
    for _, l in ipairs(Config.Lockers) do add('jobs_locker_' .. l.id, 'locker', l) end
    local addI = rawget(_G, 'AddInteraction')
    if addI then
        local function pointOf(def) return def.point or def.shape.center end
        addI('jobs_depot', { pos = pointOf(D.Depot), radius = 6, text = 'Press {key} to load a delivery', visibleTo = {} })
        local mk = rawget(_G, 'AddMarker') if mk then mk('jobs_depot', { pos = pointOf(D.Depot), type = 'cylinder', color = { r = 227, g = 84, b = 26, a = 90 }, size = { x = 4, y = 0.4, z = 4 }, visibleTo = {} }) end
        for _, d in ipairs(D.Destinations) do
            addI('jobs_dest_' .. d.id, { pos = pointOf(d), radius = 8, text = 'Press {key} to hand in the cargo', visibleTo = {} })
            local mk = rawget(_G, 'AddMarker') if mk then mk('jobs_dest_' .. d.id, { pos = pointOf(d), type = 'arrow', color = { r = 227, g = 84, b = 26, a = 90 }, rotate = true, bob = true, drawDistance = 120, visibleTo = {} }) end
        end
        for _, l in ipairs(Config.Lockers) do
            local p = pointOf(l)
            if p then
                addI('jobs_locker_' .. l.id, { pos = p, radius = 2.5, text = 'Press {key} to open the ' .. l.label, visibleTo = {} })
                local mk = rawget(_G, 'AddMarker') if mk then mk('jobs_locker_' .. l.id, { pos = { x = (p).x, y = (p).y - 0.95, z = (p).z }, type = 'cylinder', color = { r = 70, g = 140, b = 230, a = 90 }, visibleTo = {} }) end
            end
        end
        SetTimeout(500, refreshPoints)
    end
    local jobs, missing = core:GetJobs(), {}
    for _, j in ipairs({ D.Job }) do if not jobs[j] then missing[#missing + 1] = j end end
    for _, l in ipairs(Config.Lockers) do if not jobs[l.job] then missing[#missing + 1] = l.job end end
    print(('%d destinations, %d lockers%s'):format(#D.Destinations, #Config.Lockers,
        #missing > 0 and ('; jobs missing in orp-core: ' .. table.concat(missing, ', ')) or ''))
end)

exports('GetRoute', function(destId) return routeFor(destId) end)
exports('StartDelivery', startDelivery)
exports('GetActiveRoute', function(player) local id = charId(player) return id and routes[id] or nil end)
exports('SettleDelivery', function(player, destId, startedAt, now)
    local r = routeFor(destId)
    if not r then return false, 'unknown destination' end
    r.startedAt = startedAt
    return settle(player, r, now)
end)
exports('TakeFromLocker', takeFromLocker)
