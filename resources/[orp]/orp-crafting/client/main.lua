-- orp-crafting client: displays workbench recipes with real item labels/icons and craft progress bar.

local isOpen = false

local function enrichPayload(payload)
    if type(payload) ~= 'table' then return payload end
    for _, r in ipairs(payload.recipes or {}) do
        local info = GetItemInfo(r.item)
        if info then
            r.icon = info.icon or r.item
            if not r.label or r.label == r.item then r.label = info.label or r.item end
        else
            r.icon = r.item
        end
        for _, ing in ipairs(r.ingredients or {}) do
            local ii = GetItemInfo(ing.item)
            ing.label = (ii and ii.label) or ing.item
            ing.icon = (ii and ii.icon) or ing.item
        end
    end
    return payload
end

-- Closes whatever opened the page (also a page another resource showed directly).
local function closeUi()
    isOpen = false
    SetNuiFocus(false, false)
    SendNUIMessage({ action = 'close' })
end

RegisterNetEvent('orp-crafting:open', function(payload)
    isOpen = true
    SetNuiFocus(true, true)
    SendNUIMessage({ action = 'open', station = enrichPayload(payload) })
end)

RegisterNetEvent('orp-crafting:refresh', function(payload)
    if isOpen then
        SendNUIMessage({ action = 'refresh', station = enrichPayload(payload) })
    end
end)

RegisterNetEvent('orp-crafting:progress', function(label, ms)
    if isOpen then
        SendNUIMessage({ action = 'progress', label = label, ms = ms })
    end
end)

RegisterNUICallback('craft', function(d, cb)
    if d and d.stationId and d.recipeId then
        TriggerServerEvent('orp-crafting:craft', d.stationId, d.recipeId)
    end
    if cb then cb({ ok = true }) end
end)

RegisterNUICallback('close', function(_, cb)
    closeUi()
    if cb then cb({ ok = true }) end
end)

-- A restart mid-use must not leave the cursor captured by a page that is gone.
AddEventHandler('onClientResourceStop', function(name)
    if name == GetCurrentResourceName() then closeUi() end
end)

-- Another resource (a showcase, a cutscene) can close the bench like Escape does.
AddEventHandler('orp-crafting:close', function() closeUi() end)
