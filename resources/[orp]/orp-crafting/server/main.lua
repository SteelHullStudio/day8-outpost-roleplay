local core = exports['orp-core']
local stationById = {}
local craftingBusy = {}

-- A craft in progress (ingredients already taken, result not given yet) is also kept on disk, so a restart of this
-- resource does not swallow the ingredients: on start the player gets the result, or the ingredients back.
local function crafter(source)
    local byChar = rawget(_G, 'GetPlayerCharacterId')
    return byChar and byChar(source) or GetPlayerSteamId(source)
end
local function saveCraft(source, rec)
    local key = 'craft:' .. tostring(source)
    if rec then rec.who = tostring(crafter(source)); SetResourceKvp(key, rec) else DeleteResourceKvp(key) end
end

-- What a player is still owed: the result of a paid craft, or the ingredients of one that could not finish, when they
-- left (or switched character) during the craft or were not in town over a restart. Given once they stand in the world.
local function owe(who, list)
    if not who or type(list) ~= 'table' or #list == 0 then return end
    UpdateResourceKvp('owed:' .. tostring(who), function(o)
        o = type(o) == 'table' and o or {}
        for _, it in ipairs(list) do
            if type(it) == 'table' and type(it.item) == 'string' then
                o[#o + 1] = { item = it.item, count = tonumber(it.count) or 1, label = it.label,
                    quality = it.quality, durability = it.durability, maxDurability = it.maxDurability }
            end
        end
        return o
    end)
end

-- Gives back what was taken, with its own quality and wear.
local function giveAgain(source, it)
    local wear = nil
    if it.durability or it.maxDurability then wear = { durability = it.durability, maxDurability = it.maxDurability } end
    return GiveItem(source, it.item, it.count or 1, it.quality, wear)
end

-- Remembers what TakeItem took. items (Day8Core 0.7.218 or newer) tells quality and wear per stack; without it only the
-- item and the count are known.
local function remember(taken, ing, items)
    if type(items) ~= 'table' or #items == 0 then
        taken[#taken + 1] = { item = ing.item, count = ing.count }
        return
    end
    local plain
    for _, it in ipairs(items) do
        local quality = (tonumber(it.quality) or 0) > 0 and it.quality or nil
        if quality or it.durability or it.maxDurability then
            taken[#taken + 1] = { item = ing.item, count = it.count, quality = quality, durability = it.durability, maxDurability = it.maxDurability }
        elseif plain then
            plain.count = plain.count + it.count
        else
            plain = { item = ing.item, count = it.count }
            taken[#taken + 1] = plain
        end
    end
end

local function spawnWaiting(source)
    local ok, yes = pcall(function() return exports['orp-spawn']:IsWaiting(source) end)
    return ok and yes == true
end

local function deliverOwed(source)
    if not GetPlayer(source) or spawnWaiting(source) then return end
    local who = crafter(source)
    local key = who and ('owed:' .. tostring(who))
    local list = key and GetResourceKvp(key)
    if type(list) ~= 'table' or #list == 0 then return end
    DeleteResourceKvp(key)
    local left = {}
    for _, it in ipairs(list) do
        if giveAgain(source, it) then
            Notify(source, string.format('From the workbench: %dx %s', it.count or 1, it.label or it.item), { type = 'success' })
        else
            left[#left + 1] = it
        end
    end
    owe(who, left)
end

AddEventHandler('orp-spawn:spawned', function(src) deliverOwed(src) end)
AddEventHandler('orp:playerLoaded', function(src) SetTimeout(10000, function() deliverOwed(src) end) end)

local function canUseStation(source, st)
    if not st.job then return true end
    local job = core:GetJob(source)
    return job and job.name == st.job and core:IsOnDuty(source)
end

local function nearStation(source, st)
    if not st.pos then return true end
    local p = GetPlayer(source)
    if not p or not p.position then return false end
    local reach = (st.radius or 3.0) + 2.0
    local dx, dy, dz = p.position.x - st.pos.x, p.position.y - (st.pos.y or p.position.y), p.position.z - st.pos.z
    return dx * dx + dy * dy + dz * dz <= reach * reach
end

local function buildStationPayload(st, counts)
    local recipes = {}
    for i, r in ipairs(st.recipes or {}) do
        local ings = {}
        local canCraft = true
        for j, ing in ipairs(r.ingredients or {}) do
            local have = counts[string.lower(ing.item)] or 0
            if have < ing.count then canCraft = false end
            ings[j] = { item = ing.item, need = ing.count, have = have }
        end
        recipes[i] = {
            id = r.id,
            item = r.item,
            label = r.label or r.item,
            count = r.count or 1,
            timeMs = r.timeMs or 3000,
            ingredients = ings,
            canCraft = canCraft,
        }
    end
    return { id = st.id, label = st.label, recipes = recipes }
end

local function withPayload(source, st, done)
    GetInventory(source, function(items)
        local counts = {}
        for _, it in ipairs(items or {}) do
            local key = string.lower(it.name or '')
            counts[key] = (counts[key] or 0) + (it.count or 0)
        end
        done(buildStationPayload(st, counts))
    end)
end

local function sendStation(source, st, event)
    withPayload(source, st, function(payload) TriggerClientEvent(event, source, payload) end)
end

local function openStation(source, st)
    if not canUseStation(source, st) then
        Notify(source, 'Requires on-duty job: ' .. tostring(st.job), { type = 'error' })
        return
    end
    sendStation(source, st, 'orp-crafting:open')
end

-- Settles crafts the previous run did not finish: a fully paid craft gives its result, a half-paid one refunds.
local function settleCrafts(restarted)
    local online = {}
    if restarted then
        for _, src in ipairs(GetPlayers() or {}) do online[tostring(src)] = tostring(crafter(src)) end
    end
    for _, key in ipairs(GetResourceKvpKeys('craft:') or {}) do
        local src, rec = key:match('^craft:(%d+)$'), GetResourceKvp(key)
        DeleteResourceKvp(key)
        if src and type(rec) == 'table' and online[src] and online[src] == rec.who then
            local source = tonumber(src)
            local ok = rec.item and GiveItem(source, rec.item, rec.count or 1)
            if ok then
                Notify(source, string.format('Crafted %dx %s', rec.count or 1, rec.label or rec.item), { type = 'success' })
            else
                for _, prev in ipairs(rec.taken or {}) do giveAgain(source, prev) end
            end
        elseif type(rec) == 'table' and rec.who then
            -- not in town any more (or a server start): the result, or the ingredients, wait for them
            owe(rec.who, rec.item and { { item = rec.item, count = rec.count or 1, label = rec.label } } or rec.taken)
        end
    end
end

AddEventHandler('onResourceStart', function(name, restarted)
    if name ~= GetCurrentResourceName() then return end
    settleCrafts(restarted == true)
    for _, st in ipairs(Config.Stations or {}) do
        stationById[st.id] = st
        if st.pos then
            local mk = rawget(_G, 'AddMarker')
            if mk then
                mk('craft:' .. st.id, {
                    pos = { x = st.pos.x, y = st.pos.y - 0.95, z = st.pos.z },
                    type = 'cylinder',
                    color = { r = 227, g = 84, b = 26, a = 90 },
                })
            end
            AddInteraction('craft:' .. st.id, { pos = st.pos, radius = st.radius or 3.0, text = 'Press {key} to open ' .. st.label })
            if st.blip then
                AddBlip('craft:' .. st.id, { pos = st.pos, icon = st.blip, label = st.label })
            end
        end
    end
end)

AddEventHandler('interactionPressed', function(player, id)
    if type(id) ~= 'string' or id:sub(1, 6) ~= 'craft:' then return end
    local st = stationById[id:sub(7)]
    if st and player and player.source then openStation(player.source, st) end
end)

AddEventHandler('playerDropped', function(player)
    if player and player.source then craftingBusy[player.source] = nil end
end)

RegisterNetEvent('orp-crafting:craft', function(stationId, recipeId)
    local source = source
    if craftingBusy[source] then
        Notify(source, 'Already crafting an item.', { type = 'info' })
        return
    end
    local st = stationById[stationId]
    if not st or not canUseStation(source, st) or not nearStation(source, st) then return end
    local recipe = nil
    for _, r in ipairs(st.recipes or {}) do
        if r.id == recipeId then recipe = r; break end
    end
    if not recipe then return end
    craftingBusy[source] = true
    local ingredients = recipe.ingredients or {}
    local taken = {}
    local who = crafter(source)
    local function here() return GetPlayer(source) ~= nil and crafter(source) == who end

    local function giveBack()
        saveCraft(source, nil)
        if not here() then return owe(who, taken) end
        for _, prev in ipairs(taken) do giveAgain(source, prev) end
    end

    local function finish()
        local ms = tonumber(recipe.timeMs) or 3000
        TriggerClientEvent('orp-crafting:progress', source, recipe.label or recipe.item, ms)
        saveCraft(source, { taken = taken, item = recipe.item, count = recipe.count or 1, label = recipe.label })
        SetTimeout(ms, function()
            craftingBusy[source] = nil
            if not here() then
                saveCraft(source, nil)
                owe(who, { { item = recipe.item, count = recipe.count or 1, label = recipe.label } })
                return
            end
            local ok, err = GiveItem(source, recipe.item, recipe.count or 1)
            if not ok then
                giveBack()
                Notify(source, 'Crafting failed: ' .. tostring(err), { type = 'error' })
            else
                saveCraft(source, nil)
                Notify(source, string.format('Crafted %dx %s', recipe.count or 1, recipe.label or recipe.item), { type = 'success' })
            end
            sendStation(source, st, 'orp-crafting:refresh')
        end)
    end

    local function take(i)
        local ing = ingredients[i]
        if not ing then return finish() end
        TakeItem(source, ing.item, ing.count, function(ok, _, items)
            if not ok then
                giveBack()
                craftingBusy[source] = nil
                Notify(source, 'Missing ingredient: ' .. ing.item, { type = 'error' })
                sendStation(source, st, 'orp-crafting:refresh')
                return
            end
            remember(taken, ing, items)
            saveCraft(source, { taken = taken })
            take(i + 1)
        end)
    end

    take(1)
end)

exports('OpenStation', function(source, stationId)
    local st = stationById[stationId]
    if st then openStation(source, st) end
end)
