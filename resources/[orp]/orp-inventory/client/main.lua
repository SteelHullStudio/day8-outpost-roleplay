local isOpen = false
-- Day8 gives the page the stats itself while the inventory is open; an older Day8 has only the event
local setNuiStats = rawget(_G, 'SetNuiStats')
local activeStash = nil
local infoCache = {}
local loot = nil          -- the open container while the ORP loot window shows: { target, label, kind }
local beltActive = false  -- the ORP toolbelt bar replaces the game's
local hudShown = true     -- orp-hud's /hud and the character screen hide the bar too
local lastBelt = nil
local lastVehicle = nil

local function itemWeight(name)
    local w = Config.Weights and Config.Weights[name]
    return tonumber(w) or (Config.DefaultItemWeight or 0.25)
end

local function itemInfo(name)
    local hit = infoCache[name]
    if hit == nil then
        hit = GetItemInfo(name) or false
        infoCache[name] = hit
    end
    return hit or nil
end

local function buildSlots(sparseMap, size)
    local out, weight = {}, 0
    local n = tonumber(size) or 0
    sparseMap = type(sparseMap) == 'table' and sparseMap or {}
    for i = 1, n do
        local s = sparseMap[tostring(i)] or sparseMap[i]
        if s and s.name and s.count and s.count > 0 then
            local w = itemWeight(s.name) * s.count
            local info = itemInfo(s.name)
            weight = weight + w
            out[i] = {
                slot = i,
                name = s.name,
                label = s.label or s.name,
                icon = s.icon or s.name,
                tint = s.tint,
                count = s.count,
                stack = s.stack or 1,
                quality = s.quality,
                uses = s.uses,
                weight = math.floor(w * 100 + 0.5) / 100,
                unit = itemWeight(s.name),
                group = info and info.group or nil,
                description = info and info.description or nil,
            }
        else
            out[i] = { slot = i, empty = true }
        end
    end
    return out, weight
end

local function buildEquipment(eq)
    local out, weight = {}, 0
    for part, s in pairs(type(eq) == 'table' and eq or {}) do
        if type(s) == 'table' and s.name then
            local info = itemInfo(s.name)
            local w = itemWeight(s.name)
            weight = weight + w
            out[part] = {
                part = part,
                name = s.name,
                label = s.label or s.name,
                icon = s.icon or s.name,
                count = 1,
                quality = s.quality,
                uses = s.uses,
                locked = s.locked,
                unit = w,
                group = info and info.group or nil,
                description = info and info.description or nil,
            }
        end
    end
    return out, weight
end

local function stats()
    local fn = rawget(_G, 'GetPlayerStats')
    local ok, s = pcall(function() return fn and fn() end)
    return ok and s or nil
end

local function pushInventory()
    local inv = GetLocalInventory()
    if not inv then return end
    local belt, w1 = buildSlots(inv.belt, inv.beltSize or 10)
    local bag, w2 = buildSlots(inv.bag, inv.bagSize or 45)
    local equipment, w3 = buildEquipment(inv.equipment)
    SendNUIMessage({
        action = 'sync',
        belt = belt,
        bag = bag,
        equipment = equipment,
        held = inv.held or 1,
        weight = math.floor((w1 + w2 + w3) * 100 + 0.5) / 100,
        maxWeight = Config.MaxWeight or 45.0,
        stash = activeStash or false,
        stats = stats(),
    })
end

-- ---- toolbelt bar (needs Day8Core with GetToolbelt) ----

local function hud(part, on)
    local fn = rawget(_G, 'SetHudComponentVisible')
    if fn then pcall(fn, part, on) end
end

local function pushBelt(tb)
    if type(tb) ~= 'table' then return end
    lastBelt = tb
    local slots = {}
    local size = tonumber(tb.size) or 10
    for i = 1, size do
        local s = type(tb.slots) == 'table' and (tb.slots[tostring(i)] or tb.slots[i]) or nil
        if s and s.name then
            slots[i] = { slot = i, name = s.name, label = s.label or s.name, icon = s.icon or s.name, tint = s.tint, count = s.count,
                quality = s.quality, uses = s.uses }
        else
            slots[i] = { slot = i, empty = true }
        end
    end
    SendNUIMessage({ action = 'toolbelt', slots = slots, selected = tb.selected, held = tb.held, ammo = tb.ammo or false })
    -- in a vehicle the game's item stats show the vehicle (fuel, health): those stay the game's
    local inVehicle = tb.vehicle == true
    if inVehicle ~= lastVehicle then
        lastVehicle = inVehicle
        hud('itemStats', inVehicle)
    end
end

local function showBelt()
    SendNUIMessage({ action = 'toolbeltShown', shown = beltActive and hudShown and not isOpen and not loot })
end

local function startToolbelt()
    if Config.Toolbelt == false then return end
    if not (rawget(_G, 'GetToolbelt') and rawget(_G, 'SetHudComponentVisible')) then
        print('[orp-inventory] this Day8Core has no toolbelt natives: the game\'s toolbelt stays')
        return
    end
    beltActive = true
    hud('toolbelt', false)
    hud('itemStats', false)
    lastVehicle = false
    local ok, tb = pcall(GetToolbelt)
    if ok then pushBelt(tb) end
    showBelt()
    TriggerEvent('orp-inventory:toolbelt', true)
end

exports('HasToolbelt', function() return beltActive end)

AddEventHandler('toolbeltChanged', function(tb)
    if beltActive then pushBelt(tb) end
end)

AddEventHandler('orp-hud:visible', function(shown)
    hudShown = shown ~= false
    showBelt()
end)

AddEventHandler('orp:characterSelecting', function()
    hudShown = false
    showBelt()
end)

AddEventHandler('orp:characterReady', function()
    hudShown = true
    showBelt()
end)

local function openInventory(stash)
    activeStash = stash
    if not isOpen then
        isOpen = true
        SetNuiFocus(true, true)
        hud('toolbelt', false)
    end
    pushInventory()
    -- the page closes on the same key as the game (while it has the keyboard, the game does not see the key)
    SendNUIMessage({ action = 'open', key = Config.Key or 'TAB' })
    if setNuiStats then setNuiStats(true) end
    showBelt()
end

local function closeInventory()
    if not isOpen then return end
    isOpen = false
    if activeStash then TriggerServerEvent('orp-inventory:stashClose') end
    activeStash = nil
    SetNuiFocus(false, false)
    if setNuiStats then setNuiStats(false) end
    hud('toolbelt', not beltActive)
    SendNUIMessage({ action = 'close' })
    showBelt()
end

-- ---- loot window (needs Day8Core with SetContainerWindowReplaced) ----

local function playerSide()
    local inv = GetLocalInventory()
    if not inv then return nil end
    local belt, w1 = buildSlots(inv.belt, inv.beltSize or 10)
    local bag, w2 = buildSlots(inv.bag, inv.bagSize or 45)
    local _, w3 = buildEquipment(inv.equipment)
    return {
        belt = belt, bag = bag, held = inv.held or 1,
        weight = math.floor((w1 + w2 + w3) * 100 + 0.5) / 100,
        maxWeight = Config.MaxWeight or 45.0,
    }
end

local function containerSlots(c)
    local list, used = {}, 0
    local n = math.max(1, math.min(500, tonumber(c.slots) or 0))
    local byslot = {}
    for _, it in pairs(type(c.items) == 'table' and c.items or {}) do
        if type(it) == 'table' and it.name and tonumber(it.slot) then byslot[tonumber(it.slot)] = it end
    end
    for i = 1, n do
        local it = byslot[i]
        if it then
            used = used + 1
            local info = itemInfo(it.name)
            list[i] = {
                slot = i, name = it.name, count = it.count, quality = it.quality, uses = it.durability,
                label = info and info.label or it.name, icon = info and info.icon or it.name,
                group = info and info.group or nil, description = info and info.description or nil,
                unit = itemWeight(it.name),
            }
        else
            list[i] = { slot = i, empty = true }
        end
    end
    return list, used, n
end

local function pushLoot(c, note)
    if not loot then return end
    local msg = { action = 'loot', player = playerSide(), note = note }
    if type(c) == 'table' then
        local slots, used, n = containerSlots(c)
        if c.label and c.label ~= '' then loot.label = c.label end
        local cols = type(c.size) == 'table' and tonumber(c.size.x) or nil
        msg.container = { label = loot.label or 'Container', kind = c.kind or loot.kind, slots = slots, used = used, size = n, columns = cols }
    end
    SendNUIMessage(msg)
end

local function closeLoot(fromGame)
    if not loot then return end
    loot = nil
    SetNuiFocus(false, false)
    SendNUIMessage({ action = 'lootClose' })
    if not fromGame then
        local fn = rawget(_G, 'CloseContainer')
        if fn then pcall(fn) end
    end
    TriggerServerEvent('orp-inventory:lootClose')
    showBelt()
end

local function startLoot()
    if Config.LootWindow == false then return end
    local fn = rawget(_G, 'SetContainerWindowReplaced')
    if not fn then
        print('[orp-inventory] this Day8Core cannot replace the loot window: the game\'s stays')
        return
    end
    fn(true)
end

AddEventHandler('containerOpened', function(c)
    if type(c) ~= 'table' or c.target == nil then return end
    if isOpen then closeInventory() end
    loot = { target = c.target, label = c.label, kind = c.kind }
    SetNuiFocus(true, true)
    pushLoot(c)   -- the game's copy at once; the server's own follows
    showBelt()
    TriggerServerEvent('orp-inventory:lootOpen', c.target)
end)

AddEventHandler('containerClosed', function()
    closeLoot(true)
end)

RegisterNetEvent('orp-inventory:loot', function(c, note)
    if loot then pushLoot(c, note) end
end)

RegisterNetEvent('orp-inventory:lootGone', function(why)
    if not loot then return end
    if why then SendNUIMessage({ action = 'lootNote', note = why }) end
    closeLoot(false)
end)

local function slotRef(area, slot)
    return { area = tostring(area or 'bag'), slot = tonumber(slot) or 1 }
end

RegisterCommand('+orp_inventory', function()
    if isOpen then closeInventory() else openInventory(nil) end
end)

RegisterKeyMapping('+orp_inventory', 'Open the inventory', 'keyboard', Config.Key or 'TAB')

AddEventHandler('inventoryChanged', function()
    if isOpen then pushInventory() end
    if loot then pushLoot(nil) end
end)

AddEventHandler('itemPickedUp', function()
    if isOpen then pushInventory() end
end)

AddEventHandler('itemUsed', function()
    if isOpen then pushInventory() end
end)

if not setNuiStats then AddEventHandler('playerStatsChanged', function(s)
    if isOpen then SendNUIMessage({ action = 'stats', stats = s }) end
end) end

local function decorate(stash)
    if type(stash) == 'table' and type(stash.items) == 'table' then
        for _, entry in pairs(stash.items) do
            if type(entry) == 'table' and entry.name then
                local info = itemInfo(entry.name)
                entry.label = info and info.label or entry.name
                entry.icon = info and info.icon or entry.name
                entry.description = info and info.description or nil
                entry.unit = itemWeight(entry.name)
                entry.uses = entry.uses or entry.durability -- the wear bar, as in the bag
            end
        end
    end
    return stash
end

RegisterNetEvent('orp-inventory:openStash', function(stash)
    if loot then closeLoot(false) end
    openInventory(decorate(stash))
end)

-- The stash changed (this player or another one who has it open too): only an open window on that stash follows.
RegisterNetEvent('orp-inventory:stash', function(stash)
    if not isOpen or type(stash) ~= 'table' or not activeStash or activeStash.id ~= stash.id then return end
    activeStash = decorate(stash)
    pushInventory()
end)

CreateThread(function()
    Wait(500)
    startToolbelt()
    startLoot()
    local ok = pcall(function()
        exports['orp-target']:AddEntityTypeTarget('player', {
            id = 'orp-inventory:searchPlayer',
            label = 'Search pockets',
            icon = 'search',
            distance = 3.0,
            serverEvent = 'orp-inventory:requestSearch',
        })
    end)
    if not ok then print('orp-target is not running: searching players is off') end
end)

-- Live ensure: the player may still be on the character screen (or already playing); keep the bar hidden until the
-- server says which, instead of assuming a fresh join where orp:characterSelecting would follow.
AddEventHandler('onClientResourceStart', function(name, restarted)
    if name ~= GetCurrentResourceName() or not restarted then return end
    hudShown = false
    showBelt()
    TriggerServerEvent('orp-inventory:resume')
end)

RegisterNetEvent('orp-inventory:resume', function(chosen)
    hudShown = chosen == true
    showBelt()
end)

-- The page and its focus go with the resource; also hand an open container back to the game so its lock is freed,
-- and tell orp-hud the game's toolbelt is back (Day8 restores the vanilla HUD parts we hid).
AddEventHandler('onClientResourceStop', function(name)
    if name ~= GetCurrentResourceName() then return end
    local focused = isOpen or loot ~= nil
    if loot then
        loot = nil
        local fn = rawget(_G, 'CloseContainer')
        if fn then pcall(fn) end
    end
    isOpen = false
    if focused then SetNuiFocus(false, false) end
    if beltActive then
        beltActive = false
        TriggerEvent('orp-inventory:toolbelt', false)
    end
end)

RegisterNUICallback('close', function(_, cb)
    closeInventory()
    cb({ ok = true })
end)

RegisterNUICallback('move', function(d, cb)
    local ok, why = false, 'bad request'
    if type(d) == 'table' then
        ok, why = MoveInventoryItem(slotRef(d.fromArea, d.fromSlot), slotRef(d.toArea, d.toSlot), tonumber(d.count) or 0)
        pushInventory()
    end
    cb({ ok = ok == true, error = (ok ~= true) and why or nil })
end)

RegisterNUICallback('drop', function(d, cb)
    local ok, why = false, 'bad request'
    if type(d) == 'table' then
        ok, why = DropInventoryItem(slotRef(d.area, d.slot), tonumber(d.count) or 0)
        pushInventory()
    end
    cb({ ok = ok == true, error = (ok ~= true) and why or nil })
end)

RegisterNUICallback('equip', function(d, cb)
    local ok, why = false, 'bad request'
    if type(d) == 'table' then
        ok, why = EquipInventoryItem(slotRef(d.area, d.slot))
        pushInventory()
    end
    cb({ ok = ok == true, error = (ok ~= true) and why or nil })
end)

RegisterNUICallback('unequip', function(d, cb)
    local ok, why = false, 'bad request'
    if type(d) == 'table' and d.part then
        if d.toArea then ok, why = UnequipItem(tostring(d.part), slotRef(d.toArea, d.toSlot))
        else ok, why = UnequipItem(tostring(d.part)) end
        pushInventory()
    end
    cb({ ok = ok == true, error = (ok ~= true) and why or nil })
end)

RegisterNUICallback('sort', function(_, cb)
    local ok, why = SortLocalInventory()
    pushInventory()
    cb({ ok = ok == true, error = (ok ~= true) and why or nil })
end)

RegisterNUICallback('give', function(d, cb)
    if type(d) == 'table' and d.name then
        TriggerServerEvent('orp-inventory:give', d.name, tonumber(d.count) or 1)
    end
    cb({ ok = true })
end)

RegisterNUICallback('stashPut', function(d, cb)
    if activeStash and type(d) == 'table' and d.name then
        TriggerServerEvent('orp-inventory:stashPut', activeStash.id, d.name, tonumber(d.count) or 1)
    end
    cb({ ok = true })
end)

RegisterNUICallback('stashTake', function(d, cb)
    if activeStash and type(d) == 'table' and d.slotKey then
        TriggerServerEvent('orp-inventory:stashTake', activeStash.id, tostring(d.slotKey), tonumber(d.count) or 1)
    end
    cb({ ok = true })
end)

-- ---- loot window callbacks: every move goes to the server ----

local function whole(v, min, max)
    v = math.floor(tonumber(v) or 0)
    if v < min or v > max then return nil end
    return v
end

RegisterNUICallback('lootClose', function(_, cb)
    closeLoot(false)
    cb({ ok = true })
end)

RegisterNUICallback('lootTake', function(d, cb)
    if loot and type(d) == 'table' and whole(d.slot, 1, 10000) then
        TriggerServerEvent('orp-inventory:lootTake', whole(d.slot, 1, 10000), whole(d.count, 0, 1000000) or 0, type(d.name) == 'string' and d.name or nil)
    end
    cb({ ok = true })
end)

RegisterNUICallback('lootTakeAll', function(d, cb)
    if loot then TriggerServerEvent('orp-inventory:lootTakeAll', type(d) == 'table' and d.close == true) end
    cb({ ok = true })
end)

RegisterNUICallback('lootPut', function(d, cb)
    if loot and type(d) == 'table' and (d.area == 'bag' or d.area == 'belt') and whole(d.slot, 1, 1000) then
        TriggerServerEvent('orp-inventory:lootPut', d.area, whole(d.slot, 1, 1000), whole(d.count, 0, 1000000) or 0,
            whole(d.toSlot, 0, 10000) or 0, type(d.name) == 'string' and d.name or nil)
    end
    cb({ ok = true })
end)

RegisterNUICallback('lootMove', function(d, cb)
    if loot and type(d) == 'table' and whole(d.from, 1, 10000) and whole(d.to, 1, 10000) then
        TriggerServerEvent('orp-inventory:lootMove', whole(d.from, 1, 10000), whole(d.to, 1, 10000), whole(d.count, 0, 1000000) or 0)
    end
    cb({ ok = true })
end)

RegisterNUICallback('selectSlot', function(d, cb)
    local fn = rawget(_G, 'SelectToolbeltSlot')
    if fn and type(d) == 'table' and whole(d.slot, 1, 100) then pcall(fn, whole(d.slot, 1, 100)) end
    cb({ ok = true })
end)
