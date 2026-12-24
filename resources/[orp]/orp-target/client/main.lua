local blockTargets = {}
local entityTypeTargets = {}
local entityTargets = {}
local serverTypes = { player = true, vehicle = true }

local isOpen = false
local entries = {}
local activeHit = nil
local pending = nil

local function addOption(bucket, key, opt)
    if not bucket[key] then bucket[key] = {} end
    local list = bucket[key]
    -- the same id again replaces the old one, so a resource that is ensured and registers again leaves no duplicate
    if opt.id ~= nil then
        for i = #list, 1, -1 do if list[i].id == opt.id then table.remove(list, i) end end
    end
    table.insert(list, opt)
end

-- Targets live in this Lua state only. Plain ones (an id and events, no functions) are also handed to the server,
-- which gives them back after an ensure of this resource, so other resources do not have to register again.
local KEPT = { id = true, label = true, icon = true, description = true, distance = true, event = true, serverEvent = true }
local function keep(kind, key, opt)
    if type(opt.id) ~= 'string' then return end
    local plain = {}
    for k, v in pairs(opt) do
        if not KEPT[k] then
            if type(v) == 'function' then return end
        elseif type(v) == 'string' or type(v) == 'number' then
            plain[k] = v
        end
    end
    TriggerServerEvent('orp-target:keep', kind, key, plain)
end

local function removeById(bucket, id)
    for k, list in pairs(bucket) do
        for i = #list, 1, -1 do
            if list[i].id == id then table.remove(list, i) end
        end
        if #list == 0 then bucket[k] = nil end
    end
end

local function closeMenu()
    if not isOpen then return end
    isOpen = false
    activeHit = nil
    entries = {}
    SetNuiFocus(false, false)
    SendNUIMessage({ action = 'close' })
end

local function openMenu(title, subtitle, list, hit)
    if #list == 0 then return false end
    entries = list
    activeHit = hit
    local payload = {}
    local itemInfo = rawget(_G, 'GetItemInfo')
    for i, e in ipairs(list) do
        local label, iconItem = e.label, nil
        if type(e.item) == 'string' and itemInfo then
            local ok, info = pcall(itemInfo, e.item)
            if ok and type(info) == 'table' then
                if not label or label == e.item then label = info.label or label end
                iconItem = info.icon or e.item
            end
        end
        payload[i] = {
            index = i, label = label, description = e.description, right = e.right, icon = e.icon, iconItem = iconItem,
            header = e.header, disabled = e.disabled, confirm = e.confirm, inputs = e.inputs,
        }
    end
    isOpen = true
    SetNuiFocus(true, true)
    -- the page closes on the same key as the game (while it has the keyboard, the game does not see the key)
    SendNUIMessage({ action = 'open', title = title or 'Menu', subtitle = subtitle, options = payload, key = Config.Key or 'LMENU' })
    return true
end

-- An option with canInteract(hit) only shows when that says so (it runs in the resource that added the option; an
-- error or a resource that is gone hides it).
local function canShow(opt, hit)
    if opt.canInteract == nil then return true end
    if type(opt.canInteract) ~= 'function' then return false end
    local ok, show = pcall(opt.canInteract, hit)
    return ok and show ~= nil and show ~= false
end

local function collectOptions(hit)
    local out = {}
    local function pushList(list)
        if not list then return end
        for _, opt in ipairs(list) do
            local maxD = tonumber(opt.distance) or (Config.MaxDistance or 4.0)
            if (hit.distance or 0) <= maxD and canShow(opt, hit) then table.insert(out, opt) end
        end
    end
    if hit.kind == 'block' and hit.block then
        pushList(blockTargets[string.lower(hit.block)])
        pushList(blockTargets['*'])
    elseif hit.kind == 'entity' then
        if hit.entityId then pushList(entityTargets[hit.entityId]) end
        if hit.entityType then pushList(entityTypeTargets[string.lower(hit.entityType)]) end
        pushList(entityTypeTargets['*'])
    end
    return out
end

local function localEntries(opts)
    local list = {}
    for _, o in ipairs(opts) do
        list[#list + 1] = { label = o.label or 'Interact', icon = o.icon, description = o.description, opt = o }
    end
    return list
end

local function hitTitle(hit)
    if hit.name and hit.name ~= '' then return hit.name end
    return hit.block or hit.entityType or 'Target'
end

RegisterCommand('+orp_target', function()
    if isOpen then closeMenu() return end
    local aimFn = rawget(_G, 'GetAimTarget')
    if not aimFn then return end
    local hit = aimFn(Config.MaxDistance or 4.0)
    if not hit then return end
    local list = localEntries(collectOptions(hit))
    if hit.kind == 'entity' and hit.entityId and serverTypes[hit.entityType or ''] then
        pending = { entityId = hit.entityId, hit = hit, list = list, at = GetGameTimer() }
        TriggerServerEvent('orp-target:entity', { entityId = hit.entityId, entityType = hit.entityType })
        return
    end
    openMenu(hitTitle(hit), nil, list, hit)
end)
RegisterCommand('-orp_target', function() end)

RegisterKeyMapping('+orp_target', 'Inspect / interact with target', 'keyboard', Config.Key or 'LMENU')

RegisterNetEvent('orp-target:entityMenu', function(entityId, title, subtitle, items)
    local p = pending
    if not p or p.entityId ~= entityId or GetGameTimer() - p.at > 5000 or isOpen then return end
    pending = nil
    local list = {}
    for _, e in ipairs(p.list) do list[#list + 1] = e end
    for _, it in ipairs(type(items) == 'table' and items or {}) do
        if type(it) == 'table' then list[#list + 1] = it end
    end
    openMenu(title or hitTitle(p.hit), subtitle, list, p.hit)
end)

RegisterNetEvent('orp-target:menu', function(menu)
    if type(menu) ~= 'table' then return end
    if isOpen then closeMenu() end
    openMenu(menu.title, menu.subtitle, type(menu.items) == 'table' and menu.items or {}, nil)
end)

RegisterNetEvent('orp-target:closeMenu', function() closeMenu() end)

local function inputValue(input, raw)
    if input.type == 'number' then
        local n = tonumber(raw)
        if not n or n ~= n then return nil end
        n = math.floor(n)
        if input.min and n < input.min then return nil end
        if input.max and n > input.max then return nil end
        return tostring(n)
    elseif input.type == 'select' then
        for _, o in ipairs(input.options or {}) do
            if o.value == raw then return o.value end
        end
        return nil
    end
    local s = tostring(raw or ''):gsub('%c', ' '):gsub('^%s+', ''):gsub('%s+$', '')
    if s == '' then return nil end
    local max = tonumber(input.maxLength) or 80
    if #s > max then s = s:sub(1, max) end
    return s
end

local function runCommand(e, values)
    local vals = {}
    for _, input in ipairs(e.inputs or {}) do
        local v = inputValue(input, type(values) == 'table' and values[input.name] or nil)
        if not v then
            Notify(('%s: fill in %s'):format(e.label or 'Menu', string.lower(input.label or input.name)), { type = 'error' })
            return
        end
        vals[input.name] = v
    end
    local line = e.command:gsub('{([%w_]+)}', function(k) return vals[k] or '' end)
    line = line:gsub('%s+$', '')
    local send = rawget(_G, 'SendChatLine')
    if not send then return end
    local ok, why = send('/' .. line)
    if ok == false and why then Notify(tostring(why), { type = 'error' }) end
end

RegisterNUICallback('select', function(data, cb)
    local idx = tonumber(data and data.index)
    local hit = activeHit
    local e = idx and entries[idx] or nil
    closeMenu()
    if e and not e.disabled and not e.header then
        if e.opt then
            local opt = e.opt
            if type(opt.action) == 'function' then
                pcall(opt.action, hit)
            elseif type(opt.event) == 'string' then
                TriggerEvent(opt.event, hit)
            elseif type(opt.serverEvent) == 'string' then
                TriggerServerEvent(opt.serverEvent, hit)
            end
        elseif type(e.action) == 'function' then
            pcall(e.action, data and data.values)
        elseif type(e.event) == 'string' then
            TriggerEvent(e.event, data and data.values)
        elseif type(e.serverEvent) == 'string' then
            TriggerServerEvent(e.serverEvent, data and data.values)
        elseif type(e.command) == 'string' and e.command ~= '' then
            runCommand(e, data and data.values)
        end
    end
    if cb then cb({ ok = true }) end
end)

RegisterNUICallback('close', function(_, cb)
    closeMenu()
    if cb then cb({ ok = true }) end
end)

exports('AddBlockTarget', function(blockName, opt)
    if type(blockName) ~= 'string' or type(opt) ~= 'table' then return false end
    addOption(blockTargets, string.lower(blockName), opt)
    keep('block', string.lower(blockName), opt)
    return true
end)

-- An option on every block, for a resource that knows by its own rules which blocks it works on (every chair and bed,
-- every crop): canInteract(hit) says when it shows. opt = { id = '<resource>:<name>' (the same id again replaces it;
-- dropped when that resource stops), label, icon, description, distance, canInteract = function(hit) -> true,
-- action = function(hit) | event = 'name' | serverEvent = 'name' }. hit is GetAimTarget's block hit
-- ({ kind = 'block', block, name, distance, pos, blockPos }). Options with functions are not kept over an ensure of
-- orp-target: add them again on onClientResourceStart('orp-target').
exports('AddGlobalBlockOption', function(opt)
    if type(opt) ~= 'table' then return false end
    addOption(blockTargets, '*', opt)
    keep('block', '*', opt)
    return true
end)

exports('AddEntityTypeTarget', function(entityType, opt)
    if type(entityType) ~= 'string' or type(opt) ~= 'table' then return false end
    addOption(entityTypeTargets, string.lower(entityType), opt)
    keep('entityType', string.lower(entityType), opt)
    return true
end)

exports('AddEntityTarget', function(entityId, opt)
    if type(entityId) ~= 'number' or type(opt) ~= 'table' then return false end
    addOption(entityTargets, entityId, opt)
    return true
end)

exports('RemoveTarget', function(id)
    if not id then return end
    removeById(blockTargets, id)
    removeById(entityTypeTargets, id)
    removeById(entityTargets, id)
    if type(id) == 'string' then TriggerServerEvent('orp-target:forget', id) end
end)

RegisterNetEvent('orp-target:restore', function(list)
    for _, t in ipairs(type(list) == 'table' and list or {}) do
        local bucket = t.kind == 'block' and blockTargets or t.kind == 'entityType' and entityTypeTargets or nil
        if bucket and type(t.key) == 'string' and type(t.opt) == 'table' then addOption(bucket, t.key, t.opt) end
    end
end)

AddEventHandler('onClientResourceStart', function(name, restarted)
    if name == GetCurrentResourceName() and restarted then TriggerServerEvent('orp-target:restore') end
end)

AddEventHandler('onClientResourceStop', function(name)
    if name == GetCurrentResourceName() then
        -- give the cursor back when this resource stops with the menu open
        if isOpen then isOpen = false SetNuiFocus(false, false) end
        return
    end
    -- targets of a resource that stops would fire events into nothing; by convention their ids start with its name
    local prefix = name .. ':'
    for _, bucket in ipairs({ blockTargets, entityTypeTargets, entityTargets }) do
        for k, list in pairs(bucket) do
            for i = #list, 1, -1 do
                if type(list[i].id) == 'string' and list[i].id:sub(1, #prefix) == prefix then table.remove(list, i) end
            end
            if #list == 0 then bucket[k] = nil end
        end
    end
end)

exports('OpenMenu', function(menu)
    if type(menu) ~= 'table' or type(menu.items) ~= 'table' then return false end
    if isOpen then closeMenu() end
    return openMenu(menu.title, menu.subtitle, menu.items, nil)
end)

exports('CloseMenu', closeMenu)
