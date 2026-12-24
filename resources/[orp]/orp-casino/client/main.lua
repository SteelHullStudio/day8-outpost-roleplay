local isOpen = false

SetNuiFocus(false, false)

local function closeUi()
    if not isOpen then return end
    isOpen = false
    SetNuiFocus(false, false)
    SendNUIMessage({ action = 'close' })
    TriggerServerEvent('orp-casino:close')
end

-- other resources (and the showcase) can close the casino screen
RegisterNetEvent('orp-casino:closeUi', function() closeUi() end)

RegisterNetEvent('orp-casino:open', function(payload)
    if type(payload) ~= 'table' then return end
    payload.action = 'open'
    SendNUIMessage(payload)
    if not isOpen then
        isOpen = true
        SetNuiFocus(true, true)
    end
end)

RegisterNetEvent('orp-casino:result', function(payload)
    if type(payload) ~= 'table' then return end
    payload.action = 'result'
    SendNUIMessage(payload)
end)

RegisterNetEvent('orp-casino:jackpot', function(jackpot, recentWins)
    if not isOpen then return end
    SendNUIMessage({
        action = 'jackpot',
        jackpot = jackpot,
        recentWins = recentWins,
    })
end)

RegisterNetEvent('orp-casino:roulette', function(history)
    if not isOpen then return end
    SendNUIMessage({ action = 'roulette', history = history })
end)

RegisterNetEvent('orp-casino:targetCashier', function()
    TriggerServerEvent('orp-casino:targetOpen', 'lobby')
end)

RegisterNetEvent('orp-casino:targetSlots', function()
    TriggerServerEvent('orp-casino:targetOpen', 'slots')
end)

RegisterNetEvent('orp-casino:targetVault', function()
    TriggerServerEvent('orp-casino:targetOpen', 'vault')
end)

RegisterNUICallback('cashier', function(data, cb)
    if type(data) == 'table' then
        TriggerServerEvent('orp-casino:cashier', tostring(data.mode or ''), tonumber(data.amount) or 0, tostring(data.account or 'cash'))
    end
    cb({ ok = true })
end)

RegisterNUICallback('gameAction', function(data, cb)
    if type(data) == 'table' and type(data.game) == 'string' and type(data.subAction) == 'string' then
        TriggerServerEvent('orp-casino:gameAction', data.game, data.subAction, type(data.data) == 'table' and data.data or {})
    end
    cb({ ok = true })
end)

RegisterNUICallback('close', function(_, cb)
    closeUi()
    cb({ ok = true })
end)

-- orp-target keeps its options in a list, so adding them again after an ensure would show every option twice
local targetIds = {}

-- An ensure while the casino is open: give the cursor back and take this instance's options out of orp-target
AddEventHandler('onClientResourceStop', function(res)
    if res ~= GetCurrentResourceName() then return end
    if isOpen then
        isOpen = false
        SetNuiFocus(false, false)
    end
    pcall(function()
        local target = exports['orp-target']
        for _, id in ipairs(targetIds) do target:RemoveTarget(id) end
    end)
end)

CreateThread(function()
    Wait(3000)
    pcall(function()
        local target = exports['orp-target']
        local function addTarget(block, opt)
            targetIds[#targetIds + 1] = opt.id
            target:RemoveTarget(opt.id)
            target:AddBlockTarget(block, opt)
        end
        local blocks = Config and Config.TargetBlocks or {}
        for _, block in ipairs(blocks.Cashier or {}) do
            addTarget(block, {
                id = 'orp-casino:cashier:' .. block,
                label = 'Casino Cashier',
                icon = '$',
                event = 'orp-casino:targetCashier',
                distance = 4,
            })
        end
        for _, block in ipairs(blocks.Machines or {}) do
            addTarget(block, {
                id = 'orp-casino:slots:' .. block,
                label = 'Play Outpost Slots',
                icon = 'S',
                event = 'orp-casino:targetSlots',
                distance = 4,
            })
        end
        for _, block in ipairs(blocks.Vault or {}) do
            addTarget(block, {
                id = 'orp-casino:vault:' .. block,
                label = 'Crack The Vault',
                icon = 'V',
                event = 'orp-casino:targetVault',
                distance = 4,
            })
        end
    end)
end)
