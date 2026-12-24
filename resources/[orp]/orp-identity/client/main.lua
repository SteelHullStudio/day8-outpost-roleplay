local Preview = rawget(_G, 'SetCharacterPreview')
local Rotate = rawget(_G, 'RotateCharacterPreview')
local Zoom = rawget(_G, 'SetCharacterPreviewZoom')
local ClearPreview = rawget(_G, 'ClearCharacterPreview')
local views = { 'body', 'chest', 'head' }
local view = 1
local previewFailed = false
local selectRect = { x = 0.6, y = 0.12, w = 0.4, h = 0.88 }

local open = false
local mustChoose = false
local waiting = {}
local looks = {}
local selected


local function stopPreview()
    view = 1
    if ClearPreview then ClearPreview() end
end

local function showLook(look, rect)
    -- a late message from the page (a click, a slot change) never brings the model back once the screen closed
    if not Preview or not open then return end
    if type(look) ~= 'table' then return stopPreview() end
    local ok, err = Preview({ male = look.male, appearance = look.appearance, clothing = look.clothing, body = look.body, rect = rect or selectRect })
    if not ok and not previewFailed then
        previewFailed = true
        print('character preview: ' .. tostring(err))
    end
end

local function remember(slots)
    looks = {}
    for _, s in pairs(slots or {}) do
        if type(s) == 'table' and s.slot and not s.empty then looks[s.slot] = s.look end
    end
end

SetNuiFocus(false, false)

local function close()
    open = false
    stopPreview()
    SendNUIMessage({ action = 'close' })
    SetNuiFocus(false, false)
end

local infoCache = {}

local function itemInfo(name)
    local hit = infoCache[name]
    if hit == nil then
        local get = rawget(_G, 'GetItemInfo')
        local ok, r = pcall(function() return get and get(name) end)
        hit = ok and r or false
        infoCache[name] = hit
    end
    return hit or nil
end

local function describeKits(kits)
    if type(kits) ~= 'table' or type(kits.packs) ~= 'table' then return nil end
    local packs = {}
    for _, p in ipairs(kits.packs) do
        local items = {}
        for _, it in ipairs(p.items or {}) do
            local info = itemInfo(it.name)
            items[#items + 1] = {
                name = it.name, count = it.count,
                quality = (info and info.quality) and (it.quality or 1) or nil,
                label = info and info.label or it.name, icon = info and info.icon or it.name,
                description = info and info.description or nil, group = info and info.group or nil,
                stack = info and info.stack or nil, unknown = info == nil and rawget(_G, 'GetItemInfo') ~= nil or nil,
            }
        end
        packs[#packs + 1] = { id = p.id, label = p.label, description = p.description, suits = p.suits, money = p.money, items = items }
    end
    return { packs = packs, claimed = kits.claimed or {} }
end

RegisterNetEvent('orp-identity:kit', function(pack)
    if type(pack) ~= 'table' or type(pack.items) ~= 'table' then return end
    local add = rawget(_G, 'AddLocalItem')
    local failed = {}
    for i, it in ipairs(pack.items) do
        local ok = false
        if add then
            local fine, r = pcall(add, it.name, it.count, it.quality)
            ok = fine and r == true
        end
        if not ok then failed[#failed + 1] = i end
    end
    TriggerServerEvent('orp-identity:kitFallback', failed)
    local money = (tonumber(pack.money) or 0) > 0 and (' and $%d cash'):format(pack.money) or ''
    Notify(('Your %s starter kit is in your backpack%s.'):format(pack.label or '', money), { type = 'success', seconds = 6 })
end)

-- Readouts of other resources that do not know about the character screen stay away while it is open
-- (orp-hud, orp-minimap and orp-weather listen to these events themselves).
local function otherHuds(show)
    pcall(function() exports['d8-weight']:SetHudVisible(show, 'orp-identity') end)
end
AddEventHandler('orp:characterSelecting', function() otherHuds(false) end)
AddEventHandler('orp:characterReady', function() otherHuds(true) end)

-- An ensure while the screen is open: give the cursor back at once (the new instance opens the screen again when
-- the player still has to choose; a player who chose stays in the game, the server remembers that).
AddEventHandler('onClientResourceStop', function(name)
    if name ~= GetCurrentResourceName() or not open then return end
    open = false
    stopPreview()
    SetNuiFocus(false, false)
end)

RegisterNetEvent('orp-identity:open', function(payload)
    open = true
    payload.kits = describeKits(payload.kits)
    TriggerEvent('orp:characterSelecting')
    mustChoose = payload.mustChoose == true
    remember(payload.slots)
    selected = payload.selected
    payload.action = 'open'
    payload.liveModel = Preview ~= nil
    SendNUIMessage(payload)
end)

-- The loading screen (orp-loadscreen, loadscreen_manual_shutdown) waits for this: it goes the moment the character
-- screen has drawn, so a joining player goes from the loading screen straight to the characters.
local function loadingScreenDone()
    local f = rawget(_G, 'ShutdownLoadingScreen')
    if f then pcall(f) end
end

RegisterNetEvent('orp-identity:reply', function(name, result)
    local cb = waiting[name]
    waiting[name] = nil
    if cb then cb(result) end
    if not result.ok then return end
    if name == 'create' or name == 'play' then
        mustChoose = false
        close()
        loadingScreenDone()
        TriggerEvent('orp:characterReady')
    elseif name == 'delete' and result.slots then
        remember(result.slots)
        SendNUIMessage({ action = 'slots', slots = result.slots })
        showLook(selected and looks[selected])
    end
end)

RegisterNUICallback('shown', function(_, cb)
    cb({ ok = true })
    if open then SetNuiFocus(true, true) end
    loadingScreenDone()
end)

RegisterNUICallback('escape', function(_, cb)
    cb({ ok = true })
    if mustChoose then
        Notify('Choose or create a character first.', { type = 'info', seconds = 4 })
        return
    end
    close()
    TriggerServerEvent('orp-identity:closed')
    TriggerEvent('orp:characterReady')
    Notify('Type /character to open the character screen again.', { type = 'info', seconds = 6 })
end)

RegisterNUICallback('create', function(data, cb)
    waiting.create = cb
    TriggerServerEvent('orp-identity:create', data)
end)

RegisterNUICallback('play', function(data, cb)
    waiting.play = cb
    TriggerServerEvent('orp-identity:play', data.slot)
end)

RegisterNUICallback('delete', function(data, cb)
    waiting.delete = cb
    TriggerServerEvent('orp-identity:delete', data.slot)
end)

RegisterNUICallback('selectSlot', function(data, cb)
    cb({ ok = true })
    selected = tonumber(data.slot)
    view = 1
    showLook(selected and looks[selected])
end)

RegisterNUICallback('preview', function(data, cb)
    cb({ ok = true })
    showLook(data, data.rect)
end)

RegisterNUICallback('rotate', function(data, cb)
    cb({ ok = true })
    if Rotate and type(data.delta) == 'number' then Rotate(data.delta) end
end)

RegisterNUICallback('zoom', function(data, cb)
    cb({ ok = true })
    if not Zoom or type(data.delta) ~= 'number' then return end
    view = math.max(1, math.min(#views, view + (data.delta < 0 and 1 or -1)))
    Zoom(views[view])
end)

RegisterNUICallback('creating', function(_, cb)
    cb({ ok = true })
    view = 1
end)

RegisterNUICallback('cancelCreate', function(_, cb)
    cb({ ok = true })
    view = 1
    showLook(selected and looks[selected])
end)

RegisterNetEvent('orp-identity:noScreen', function()
    TriggerEvent('orp:characterReady')
end)

RegisterCommand('character', function()
    TriggerServerEvent('orp-identity:menu')
end)

RegisterNUICallback('ready', function(_, cb)
    cb({ ok = true })
    TriggerServerEvent('orp-identity:ready')
end)

CreateThread(function()
    Wait(2000)
    TriggerServerEvent('orp-identity:ready')
end)
