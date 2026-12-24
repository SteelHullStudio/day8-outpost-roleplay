local open = false
local key = nil
-- The wire tool: whether it is in the hand, and the power blocks around that the server sent while it is
local TOOL = Config.Tool
local holding = not TOOL
local near, nearAt = {}, nil

SetNuiFocus(false, false)

local function text(k) return type(Config.Text) == 'table' and Config.Text[k] or k end

local function keyOf(p) return ('%d_%d_%d'):format(math.floor(p.x), math.floor(p.y), math.floor(p.z)) end

local function setHolding(on)
    if not TOOL or on == holding then return end
    holding = on
    near, nearAt = {}, nil
    TriggerServerEvent('orp-power:holding', on)
end

local function isTool(state) return type(state) == 'table' and state.name == TOOL end

if TOOL then
    AddEventHandler('activeItemChanged', function(state) setHolding(isTool(state)) end)
    -- the server's list of the power blocks around (ToolReach); walking on, a new one halfway. The first location
    -- after taking the tool marks where the list was made.
    RegisterNetEvent('orp-power:near', function(keys)
        near = {}
        if not holding then return end
        for _, k in ipairs(type(keys) == 'table' and keys or {}) do near[k] = true end
    end)
    AddEventHandler('playerLocationChanged', function(l)
        if not holding then return end
        local pos = type(l) == 'table' and l.pos or nil
        if type(pos) ~= 'table' or type(pos.x) ~= 'number' or type(pos.z) ~= 'number' then return end
        if not nearAt then
            nearAt = { x = pos.x, z = pos.z }
            return
        end
        local half = (tonumber(Config.ToolReach) or 24) / 2
        if (pos.x - nearAt.x) ^ 2 + (pos.z - nearAt.z) ^ 2 > half * half then
            nearAt = { x = pos.x, z = pos.z }
            TriggerServerEvent('orp-power:nearAgain')
        end
    end)
end

local function clearHover()
    local rm = rawget(_G, 'RemoveMarker')
    if rm then rm('hover') end
end

local function close()
    if not open then return end
    open = false
    clearHover()
    SetNuiFocus(false, false)
    SendNUIMessage({ action = 'close' })
    TriggerServerEvent('orp-power:close')
end

local function aim()
    if open then close() return end
    if not holding then
        Notify(text('NeedTool'), { type = 'info' })
        return
    end
    local target = rawget(_G, 'GetAimTarget')
    local hit = target and target(6)
    if not hit or hit.kind ~= 'block' or not hit.blockPos then
        Notify('Aim at a relay to open its electrical panel.', { type = 'info' })
        return
    end
    TriggerServerEvent('orp-power:open', hit.blockPos)
end

RegisterNetEvent('orp-power:show', function(payload)
    if type(payload) ~= 'table' then return end
    -- an update that crossed closing the panel must not open it again
    if payload.refresh and not open then return end
    key = payload.key
    payload.action = 'show'
    -- the page has the keyboard while it is open, so the game never sees the panel's key: the page closes on it
    payload.closeKey = Config.Key
    SendNUIMessage(payload)
    if not open then
        open = true
        SetNuiFocus(true, true)
    end
end)

RegisterNetEvent('orp-power:target', function(hit)
    if type(hit) == 'table' and hit.blockPos then TriggerServerEvent('orp-power:open', hit.blockPos) end
end)

RegisterNUICallback('action', function(d, cb)
    if key and type(d) == 'table' and type(d.action) == 'string' then
        TriggerServerEvent('orp-power:action', key, d.action, d.data)
    end
    cb({ ok = true })
end)

RegisterNUICallback('hover', function(d, cb)
    clearHover()
    local add = rawget(_G, 'AddMarker')
    if add and type(d) == 'table' and type(d.x) == 'number' then
        add('hover', { pos = { x = d.x + 0.5, y = d.y + 1.2, z = d.z + 0.5 }, type = 'chevron', color = { r = 226, g = 57, b = 61, a = 220 }, drawDistance = 40 })
    end
    cb({ ok = true })
end)

RegisterNUICallback('close', function(_, cb)
    close()
    cb({ ok = true })
end)

RegisterCommand('powerpanel', aim, false)
if Config.Key then RegisterKeyMapping('powerpanel', 'Open the electrical panel you aim at', 'keyboard', Config.Key) end

local panelBlock = {}
for _, block in ipairs(Config.PanelBlocks or {}) do panelBlock[string.lower(block)] = true end

-- With the tool: the panel on a relay, and on every power block around (the server finds the panel it belongs to).
-- Options with a function are not kept by orp-target over its own ensure: they are added again when it starts.
local function addTargets()
    pcall(function()
        local target = exports['orp-target']
        for _, block in ipairs(Config.PanelBlocks or {}) do
            local opt = { id = 'orp-power:' .. block, label = text('PanelOption'), icon = '⚡', event = 'orp-power:target', distance = 5 }
            if TOOL then opt.canInteract = function() return holding end end
            target:AddBlockTarget(block, opt)
        end
        if TOOL then
            target:AddGlobalBlockOption({
                id = 'orp-power:settings', label = text('SettingsOption'), icon = '⚡', event = 'orp-power:target', distance = 5,
                canInteract = function(hit)
                    return holding and hit and hit.blockPos ~= nil and near[keyOf(hit.blockPos)] == true
                        and not panelBlock[string.lower(tostring(hit.block or ''))]
                end,
            })
        end
    end)
end

CreateThread(function()
    Wait(3000)
    addTargets()
    if TOOL then
        local state = rawget(_G, 'GetActiveItemState')
        local ok, held = false, nil
        if state then ok, held = pcall(state) end
        setHolding(ok and isTool(held))
    end
end)

AddEventHandler('onClientResourceStart', function(name)
    if name == 'orp-target' then addTargets() end
end)

-- A restart with the panel open must not leave the cursor captured by a page that is gone.
AddEventHandler('onClientResourceStop', function(name)
    if name == GetCurrentResourceName() and open then
        open = false
        SetNuiFocus(false, false)
    end
end)
