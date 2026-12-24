local stashes = {}      -- [stashId] = { id, label, slots, items = { [slotIdx] = { name, count, quality, durability?, maxDurability? } } }
local stashMeta = {}    -- [stashId] = { label, slots }
local MAX_COUNT = 10000 -- GiveItem gives at most this many at once; never take more than can be given back

local function countOf(v)
    local n = tonumber(v)
    if not n or n ~= n or n < 1 or n == math.huge then return nil end
    return math.min(math.floor(n), MAX_COUNT)
end

local function saveStash(id)
    local st = stashes[id]
    if not st then return end
    local encoded = json.encode(st.items or {})
    SetResourceKvp('stash:' .. id, encoded)
    local ok, core = pcall(function() return exports['orp-core'] end)
    if ok and core and core:DbReady() then
        core:DbExecute(
            'INSERT INTO orp_stashes (id, label, data) VALUES (?, ?, ?) ON DUPLICATE KEY UPDATE label = VALUES(label), data = VALUES(data)',
            { id, st.label, encoded }
        )
    end
end

-- A label or size given later (RegisterStash, OpenStash) wins over the defaults of a first load without them.
local function loadStash(id, label, maxSlots)
    local st = stashes[id]
    if not st then
        local meta = stashMeta[id] or {}
        local items = {}
        local raw = GetResourceKvp('stash:' .. id)
        if raw and raw ~= '' then
            local ok, parsed = pcall(json.decode, raw)
            if ok and type(parsed) == 'table' then items = parsed end
        end
        st = { id = id, label = meta.label or id, slots = meta.slots or (Config.StashSlots or 24), items = items }
        stashes[id] = st
    end
    if type(label) == 'string' and label ~= '' then st.label = label end
    if tonumber(maxSlots) and tonumber(maxSlots) >= 1 then st.slots = math.floor(tonumber(maxSlots)) end
    return st
end

local opened = {}       -- [source] = { id, pos }: the stash the server opened for that player, and where it was opened

local function mayUse(source, stashId)
    local o = opened[source]
    if not o or o.id ~= stashId or stashId:sub(1, 7) == 'search:' then return false end
    local p = GetPlayer(source)
    if not p or not p.position or not o.pos then return false end
    local dx, dy, dz = p.position.x - o.pos.x, p.position.y - o.pos.y, p.position.z - o.pos.z
    return dx * dx + dy * dy + dz * dz <= (tonumber(Config.StashReach) or 8) ^ 2
end

AddEventHandler('playerDropped', function(player) if player and player.source then opened[player.source] = nil end end)

local function stashView(st)
    return { id = st.id, label = st.label, slots = st.slots, items = st.items }
end

local function openStashFor(source, stashId, label, maxSlots)
    local st = loadStash(stashId, label, maxSlots)
    local p = GetPlayer(source)
    opened[source] = { id = stashId, pos = p and p.position and { x = p.position.x, y = p.position.y, z = p.position.z } or nil }
    TriggerClientEvent('orp-inventory:openStash', source, stashView(st))
end

-- Everyone who has this stash open sees the change at once (the place it was opened from stays the same).
local function refreshStash(stashId)
    local st = stashes[stashId]
    if not st then return end
    for src, o in pairs(opened) do
        if o.id == stashId then TriggerClientEvent('orp-inventory:stash', src, stashView(st)) end
    end
end

RegisterNetEvent('orp-inventory:stashClose', function()
    local source = source
    opened[source] = nil
end)

local function lower(s) return type(s) == 'string' and s:lower() or '' end

local function byQuality(list, name)
    local out = {}
    name = lower(name)
    for _, it in ipairs(type(list) == 'table' and list or {}) do
        if type(it) == 'table' and lower(it.name) == name then
            local q = math.max(0, math.floor(tonumber(it.quality) or 0))
            out[q] = (out[q] or 0) + (tonumber(it.count) or 0)
        end
    end
    return out
end

-- How worn an item is, as TakeItem tells it and GiveItem takes it; nil when it is not known or does not wear.
local function wearOf(it)
    if not it.durability and not it.maxDurability then return nil end
    return { durability = it.durability, maxDurability = it.maxDurability }
end

-- What Day8Core (0.7.218 or newer) says TakeItem took, as parts; nil when it does not say.
local function takenParts(items)
    if type(items) ~= 'table' or #items == 0 then return nil end
    local parts, plain = {}, {}
    for _, it in ipairs(items) do
        local q, wear = math.max(0, math.floor(tonumber(it.quality) or 0)), wearOf(it)
        if wear then
            parts[#parts + 1] = { q = q, n = it.count, wear = wear }
        elseif plain[q] then
            plain[q].n = plain[q].n + it.count
        else
            plain[q] = { q = q, n = it.count }
            parts[#parts + 1] = plain[q]
        end
    end
    return parts
end

-- An older TakeItem does not say which stacks it took: the inventory before and after does, so a weapon keeps its quality.
local function takenByQuality(before, after, taken)
    local parts, sum = {}, 0
    for q, n in pairs(before) do
        local d = n - (after[q] or 0)
        if d > 0 then parts[#parts + 1] = { q = q, n = d }; sum = sum + d end
    end
    if sum ~= taken then
        local bestQ, bestN = 0, -1
        for q, n in pairs(before) do if n > bestN then bestQ, bestN = q, n end end
        return { { q = bestQ, n = taken } }
    end
    table.sort(parts, function(a, b) return a.q < b.q end)
    return parts
end

-- Items without quality stack onto the same item; an item with quality or wear (weapons, tools) gets a slot of its own.
local function place(st, name, parts)
    local left = {}
    for _, p in ipairs(parts) do
        local n = p.n
        local wear = p.wear or {}
        if p.q <= 0 and not p.wear then
            for i = 1, st.slots do
                local s = st.items[tostring(i)]
                if s and s.name == name and (tonumber(s.quality) or 0) <= 0 and not wearOf(s) then
                    s.count = (s.count or 0) + n
                    n = 0
                    break
                end
            end
        end
        while n > 0 do
            local free = nil
            for i = 1, st.slots do
                if not st.items[tostring(i)] then free = tostring(i) break end
            end
            if not free then break end
            local c = (p.q > 0 or p.wear) and 1 or n
            st.items[free] = { name = name, count = c, quality = p.q, durability = wear.durability, maxDurability = wear.maxDurability }
            n = n - c
        end
        if n > 0 then left[#left + 1] = { q = p.q, n = n, wear = p.wear } end
    end
    return left
end

-- Takes count of an item from a player; cb(parts) with what was taken per quality and wear, or cb(nil, why).
local function takeItem(source, itemName, count, cb)
    GetInventory(source, function(before)
        local had = byQuality(before, itemName)
        local called = pcall(TakeItem, source, itemName, count, function(ok, taken, items)
            if not ok then
                -- the game never hands over an item with mods attached; say so instead of "not enough"
                local have = 0
                for _, n in pairs(had) do have = have + n end
                if have >= count and tostring(taken):find('^not enough') then return cb(nil, 'items with mods attached stay in your bag') end
                return cb(nil, taken)
            end
            taken = tonumber(taken) or count
            local told = takenParts(items)
            if told then return cb(told) end
            GetInventory(source, function(after) cb(takenByQuality(had, byQuality(after, itemName), taken)) end)
        end)
        if not called then cb(nil, 'that item cannot be moved') end
    end)
end

-- Returns the parts that could not be given, and why.
local function giveParts(source, itemName, parts)
    local failed, err = {}, nil
    for _, p in ipairs(parts) do
        local ok, why = GiveItem(source, itemName, p.n, p.q, p.wear)
        if not ok then failed[#failed + 1] = p; err = why end
    end
    return failed, err
end

local function total(parts)
    local n = 0
    for _, p in ipairs(parts) do n = n + p.n end
    return n
end

RegisterNetEvent('orp-inventory:stashPut', function(stashId, itemName, count)
    local source = source
    count = countOf(count)
    if type(stashId) ~= 'string' or type(itemName) ~= 'string' or not count or not mayUse(source, stashId) then return end
    takeItem(source, itemName, count, function(parts, why)
        if not parts then
            why = tostring(why or '')
            Notify(source, (why == '' or why:find('^not enough')) and 'You do not have enough of that item.' or ('Not stored: ' .. why), { type = 'error' })
            return
        end
        if not mayUse(source, stashId) then
            giveParts(source, itemName, parts)
            return
        end
        local st = loadStash(stashId)
        local left = place(st, itemName, parts)
        giveParts(source, itemName, left)
        if #left > 0 then Notify(source, 'The stash is full.', { type = 'error' }) end
        saveStash(stashId)
        refreshStash(stashId)
    end)
end)

RegisterNetEvent('orp-inventory:stashTake', function(stashId, slotKey, count)
    local source = source
    count = countOf(count)
    if type(stashId) ~= 'string' or not slotKey or not count or not mayUse(source, stashId) then return end
    local st = loadStash(stashId)
    local k = tostring(slotKey)
    local entry = st.items[k]
    if not entry or (entry.count or 0) <= 0 then
        Notify(source, 'That is no longer in the stash.', { type = 'error' })
        TriggerClientEvent('orp-inventory:stash', source, stashView(st))
        return
    end
    local take = math.min(count, entry.count)
    local ok, err = GiveItem(source, entry.name, take, entry.quality or 0, wearOf(entry))
    if not ok then
        Notify(source, 'Could not take item: ' .. tostring(err), { type = 'error' })
        return
    end
    entry.count = entry.count - take
    if entry.count <= 0 then st.items[k] = nil end
    saveStash(stashId)
    refreshStash(stashId)
end)

RegisterNetEvent('orp-inventory:give', function(itemName, count)
    local source = source
    count = countOf(count)
    if type(itemName) ~= 'string' or not count then return end
    local me = GetPlayer(source)
    if not me or not me.position then return end
    local maxD = tonumber(Config.GiveDistance) or 4.0
    local nearest, bestDist = nil, maxD * maxD
    for _, pid in ipairs(GetPlayers()) do
        if pid ~= source then
            local other = GetPlayer(pid)
            if other and other.position then
                local dx = other.position.x - me.position.x
                local dy = other.position.y - me.position.y
                local dz = other.position.z - me.position.z
                local dSq = dx * dx + dy * dy + dz * dz
                if dSq <= bestDist then bestDist = dSq; nearest = other end
            end
        end
    end
    if not nearest then
        Notify(source, 'No player nearby to give items to.', { type = 'info' })
        return
    end
    takeItem(source, itemName, count, function(parts, why)
        if not parts then
            why = tostring(why or '')
            Notify(source, (why == '' or why:find('^not enough')) and 'You do not have that item.' or ('Not given: ' .. why), { type = 'error' })
            return
        end
        local failed, err = parts, 'that player left'
        if GetPlayer(nearest.source) then failed, err = giveParts(nearest.source, itemName, parts) end
        if #failed > 0 then
            giveParts(source, itemName, failed)
            Notify(source, 'Transfer failed: ' .. tostring(err), { type = 'error' })
        end
        local given = total(parts) - total(failed)
        if given <= 0 then return end
        Notify(source, string.format('Gave %dx %s to %s', given, itemName, nearest.name), { type = 'success' })
        Notify(nearest.source, string.format('Received %dx %s from %s', given, itemName, me.name), { type = 'success' })
    end)
end)

RegisterNetEvent('orp-inventory:requestSearch', function(hit)
    local source = source
    if type(hit) ~= 'table' or not hit.entityId then return end
    local okCore, core = pcall(function() return exports['orp-core'] end)
    local isPolice = false
    if okCore and core then
        local job = core:GetJob(source)
        isPolice = job and job.name == 'police' and core:IsOnDuty(source)
    end
    local targetPlayer = nil
    for _, pid in ipairs(GetPlayers()) do
        local p = GetPlayer(pid)
        if p and p.entityId == hit.entityId then targetPlayer = p; break end
    end
    if not targetPlayer or targetPlayer.source == source then return end
    local me = GetPlayer(source)
    if not me or not me.position or not targetPlayer.position then return end
    local dx, dy, dz = me.position.x - targetPlayer.position.x, me.position.y - targetPlayer.position.y, me.position.z - targetPlayer.position.z
    if dx * dx + dy * dy + dz * dz > (tonumber(Config.SearchReach) or 3.0) ^ 2 then return Notify(source, 'Too far away to search.', { type = 'error' }) end
    if not isPolice and not IsPlayerDowned(targetPlayer.source) then
        Notify(source, 'You can only search downed players or while on police duty.', { type = 'error' })
        return
    end
    GetInventory(targetPlayer.source, function(list)
        local items, idx = {}, 1
        for _, it in ipairs(list or {}) do
            if it.name and (it.count or 0) > 0 then
                items[tostring(idx)] = { name = it.name, count = it.count, quality = it.quality or 0, durability = it.durability }
                idx = idx + 1
            end
        end
        Notify(targetPlayer.source, (GetPlayerName(source) or 'Someone') .. ' is searching your pockets.', { type = 'info' })
        TriggerClientEvent('orp-inventory:openStash', source, {
            id = 'search:' .. tostring(targetPlayer.source),
            label = 'Search: ' .. targetPlayer.name,
            slots = math.max(16, idx),
            readOnly = true,
            items = items,
        })
    end)
end)

-- A client started by a live ensure asks whether its player already plays a character (orp-identity knows).
RegisterNetEvent('orp-inventory:resume', function()
    local source = source
    local ok, chosen = pcall(function() return exports['orp-identity']:HasChosen(source) end)
    TriggerClientEvent('orp-inventory:resume', source, (not ok) or chosen == true)
end)

exports('RegisterStash', function(stashId, label, maxSlots)
    stashMeta[stashId] = { label = label or stashId, slots = maxSlots or (Config.StashSlots or 24) }
    if stashes[stashId] then loadStash(stashId, label, maxSlots) end
end)

exports('OpenStash', function(source, stashId, label, maxSlots)
    openStashFor(source, stashId, label, maxSlots)
end)

exports('GetStash', function(stashId)
    return loadStash(stashId)
end)

-- ---- ORP loot window: the game opens the container (its lock: one player at a time), the server moves the items ----

local looting = {}   -- [source] = { target = { x, y, z } | entityId, busy = bool }

local function lootTarget(t)
    if type(t) == 'number' and t >= 0 and t == math.floor(t) then return t end
    if type(t) == 'table' and tonumber(t.x) and tonumber(t.y) and tonumber(t.z) then
        return { x = math.floor(tonumber(t.x)), y = math.floor(tonumber(t.y)), z = math.floor(tonumber(t.z)) }
    end
    return nil
end

local function lootNear(source, c)
    local p = GetPlayer(source)
    if not p or not p.position or type(c) ~= 'table' or type(c.position) ~= 'table' then return false end
    local dx, dy, dz = p.position.x - c.position.x, p.position.y - c.position.y, p.position.z - c.position.z
    return dx * dx + dy * dy + dz * dz <= (tonumber(Config.LootReach) or 8.0) ^ 2
end

-- Reads the container again (the server's own copy); closes the window when the player no longer has it open or walked away.
local function readLoot(source)
    local l = looting[source]
    if not l then return nil end
    local c = GetContainer(l.target)
    if not c or c.openBy ~= source or not lootNear(source, c) then
        looting[source] = nil
        TriggerClientEvent('orp-inventory:lootGone', source, not c and 'The container is gone.' or nil)
        return nil
    end
    return c
end

local function sendLoot(source, note)
    local c = readLoot(source)
    if not c then return nil end
    TriggerClientEvent('orp-inventory:loot', source, {
        label = c.label, kind = c.kind, slots = c.slots, size = c.size, items = c.items,
    }, note)
    return c
end

local function lootReady(source)
    local l = looting[source]
    if not l or l.busy then return nil end
    return l
end

local function lootDone(source, l)
    return function(ok, detail)
        l.busy = false
        if looting[source] ~= l then return end
        sendLoot(source, (not ok) and tostring(detail) or nil)
    end
end

RegisterNetEvent('orp-inventory:lootOpen', function(target)
    local source = source
    if not rawget(_G, 'GetContainer') then return end
    local t = lootTarget(target)
    if not t then return end
    local c = GetContainer(t)
    -- only what the game itself opened for this player (it holds the game's lock)
    if not c or c.openBy ~= source then return end
    looting[source] = { target = t, busy = false }
    sendLoot(source)
end)

RegisterNetEvent('orp-inventory:lootClose', function()
    local source = source
    looting[source] = nil
end)

RegisterNetEvent('orp-inventory:lootTake', function(slot, count, name)
    local source = source
    local l = lootReady(source)
    slot = math.floor(tonumber(slot) or 0)
    if not l or slot < 1 then return end
    if not readLoot(source) then return end
    l.busy = true
    TakeFromContainer(source, l.target, slot, {
        count = math.max(0, math.floor(tonumber(count) or 0)),
        name = type(name) == 'string' and name or nil,
    }, lootDone(source, l))
end)

RegisterNetEvent('orp-inventory:lootPut', function(area, slot, count, toSlot, name)
    local source = source
    local l = lootReady(source)
    slot = math.floor(tonumber(slot) or 0)
    if not l or (area ~= 'bag' and area ~= 'belt') or slot < 1 then return end
    if not readLoot(source) then return end
    l.busy = true
    PutIntoContainer(source, l.target, area, slot, {
        count = math.max(0, math.floor(tonumber(count) or 0)),
        toSlot = math.max(0, math.floor(tonumber(toSlot) or 0)),
        name = type(name) == 'string' and name or nil,
    }, lootDone(source, l))
end)

RegisterNetEvent('orp-inventory:lootMove', function(from, to, count)
    local source = source
    local l = lootReady(source)
    from, to = math.floor(tonumber(from) or 0), math.floor(tonumber(to) or 0)
    if not l or from < 1 or to < 1 then return end
    if not readLoot(source) then return end
    local ok, err = MoveContainerSlot(source, l.target, from, to, math.max(0, math.floor(tonumber(count) or 0)))
    sendLoot(source, (not ok) and tostring(err) or nil)
end)

-- Everything, one stack after the other (one move at a time); stops at the first one that does not fit.
-- closeAfter (the R key): the window closes when everything was taken; if something did not fit it stays open with why.
RegisterNetEvent('orp-inventory:lootTakeAll', function(closeAfter)
    local source = source
    closeAfter = closeAfter == true
    local l = lootReady(source)
    if not l then return end
    local c = readLoot(source)
    if not c then return end
    local queue = {}
    for _, it in ipairs(c.items or {}) do queue[#queue + 1] = { slot = it.slot, name = it.name } end
    table.sort(queue, function(a, b) return a.slot < b.slot end)
    local i = 0
    local function step(ok, detail)
        if i > 0 then
            if looting[source] ~= l then l.busy = false return end
            if not ok then
                l.busy = false
                sendLoot(source, tostring(detail))
                return
            end
        end
        i = i + 1
        local it = queue[i]
        if not it then
            l.busy = false
            if closeAfter then
                looting[source] = nil
                TriggerClientEvent('orp-inventory:lootGone', source)
            else
                sendLoot(source)
            end
            return
        end
        TakeFromContainer(source, l.target, it.slot, { name = it.name }, step)
    end
    l.busy = true
    step(true)
end)

AddEventHandler('playerDropped', function(player)
    if player and player.source then looting[player.source] = nil end
end)
