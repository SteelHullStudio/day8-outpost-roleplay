local core = exports['orp-core']
local locations = {}

local function reply(s, t) SendChatMessage(s, t) end
local function cur(n) return '$' .. tostring(math.floor(n)) end

local function notify(s, t, kind)
    local n = rawget(_G, 'Notify')
    if n then n(s, t, { type = kind or 'info' }) else SendChatMessage(s, t) end
end

-- A bank wins over an ATM whose zone overlaps it.
local function here(source, needBank)
    local found
    for id, loc in pairs(locations) do
        if IsPlayerInZone(source, id) then
            if loc.type == 'bank' then return loc end
            if not needBank then found = found or loc end
        end
    end
    return found
end

local function nearest(source, needBank)
    local p = GetPlayer(source)
    if not p then return nil end
    local best, bestD
    for _, loc in pairs(locations) do
        if not needBank or loc.type == 'bank' then
            local c = loc.shape.center or { x = (loc.shape.min.x + loc.shape.max.x) / 2, z = (loc.shape.min.z + loc.shape.max.z) / 2 }
            local d = math.sqrt((p.position.x - c.x) ^ 2 + (p.position.z - c.z) ^ 2)
            if not bestD or d < bestD then best, bestD = loc, d end
        end
    end
    return best, bestD
end

local function notHere(source, needBank)
    local loc, d = nearest(source, needBank)
    notify(source, loc and ('Go to a %s. Nearest: %s, about %d m away.'):format(needBank and 'bank' or 'bank or ATM', loc.label, math.floor(d))
        or 'There is no bank on this map.', 'error')
end

local function statement(player, line)
    UpdatePlayerData(player, 'statement', function(s)
        s = s or {}
        table.insert(s, 1, line)
        while #s > Config.StatementLines do table.remove(s) end
        return s
    end)
end

local function charId(player)
    if type(player) == 'string' then return (player:match('^%d+$') or player:match('^%d+#%d+$')) and player or nil end
    if type(player) ~= 'number' or player <= 0 then return nil end
    local byChar = rawget(_G, 'GetPlayerCharacterId')
    if byChar then return byChar(player) end
    local s = GetPlayerSteamId(player)
    return s and (s:gsub('^Steam_', '')) or nil
end

local function deposit(player, amount, where)
    local ok, res = core:MoveMoney(player, 'cash', 'bank', amount, 'deposit ' .. (where or ''))
    if ok then statement(charId(player), { t = os.time(), kind = 'deposit', amount = tonumber(amount), balance = res.bank, where = where }) end
    return ok, res
end

local function withdraw(player, amount, where)
    local ok, res = core:MoveMoney(player, 'bank', 'cash', amount, 'withdraw ' .. (where or ''))
    if ok then statement(charId(player), { t = os.time(), kind = 'withdraw', amount = tonumber(amount), balance = res.bank, where = where }) end
    return ok, res
end

local function nameOf(player)
    local c = core:GetCharacter(player)
    return c and c.name or nil
end

local function transfer(from, to, amount, where)
    local n = tonumber(amount)
    if not n then return false, 'bad amount' end
    local fee = math.floor(n * Config.TransferFeePercent / 100)
    if fee > 0 and (core:GetMoney(from, 'bank') or 0) < n + fee then return false, 'not enough money for the amount plus the fee' end
    local ok, err = core:TransferMoney(from, to, 'bank', n, 'bank transfer')
    if not ok then return false, err end
    if fee > 0 then core:RemoveMoney(from, 'bank', fee, 'transfer fee') end
    local fromId, toId = charId(from), charId(to)
    statement(fromId, { t = os.time(), kind = 'transfer out', amount = n, fee = fee, other = toId, name = nameOf(to), balance = core:GetMoney(fromId, 'bank'), where = where })
    statement(toId, { t = os.time(), kind = 'transfer in', amount = n, other = fromId, name = nameOf(from), balance = core:GetMoney(toId, 'bank'), where = where })
    return true, fee
end

local function amountArg(source, arg, account)
    if arg == 'all' then return core:GetMoney(source, account) end
    return tonumber(arg)
end

local function openMenu(source, m)
    local ok, r = pcall(function() return exports['orp-target']:OpenMenu(source, m) end)
    return ok and r == true
end

local function bankMenu(source, loc)
    local cash, bank = math.floor(core:GetMoney(source, 'cash') or 0), math.floor(core:GetMoney(source, 'bank') or 0)
    local isBank = loc.type == 'bank'
    local maxW = isBank and bank or math.min(bank, Config.AtmMaxWithdraw)
    local items = {
        { label = 'Deposit', icon = '+', description = 'Cash into your account', command = 'deposit {amount}', disabled = cash < 1,
          inputs = { { name = 'amount', label = 'Amount', type = 'number', min = 1, max = math.max(1, cash), default = cash } } },
        { label = 'Deposit all cash', icon = '+', right = cur(cash), command = 'deposit all', disabled = cash < 1 },
        { label = 'Withdraw', icon = '-', command = 'withdraw {amount}', disabled = maxW < 1,
          description = not isBank and ('An ATM gives at most %s at a time'):format(cur(Config.AtmMaxWithdraw)) or 'Cash from your account',
          inputs = { { name = 'amount', label = 'Amount', type = 'number', min = 1, max = math.max(1, maxW) } } },
    }
    if isBank then
        items[#items + 1] = { label = 'Withdraw everything', icon = '-', right = cur(bank), command = 'withdraw all', disabled = bank < 1,
            confirm = ('Take all %s out of the bank?'):format(cur(bank)) }
        items[#items + 1] = { label = 'Transfer', icon = '>', command = 'transfer {id} {amount}', disabled = bank < 1,
            description = Config.TransferFeePercent > 0 and ('Fee %s%%'):format(tostring(Config.TransferFeePercent)) or 'To another player',
            inputs = { { name = 'id', label = 'Player id', type = 'number', min = 1, max = 100000 },
                       { name = 'amount', label = 'Amount', type = 'number', min = 1, max = math.max(1, bank) } } }
        items[#items + 1] = { label = 'Statement', icon = '?', command = 'statement', description = 'Your last transactions' }
    end
    return openMenu(source, { title = loc.label, subtitle = ('Cash %s, bank %s'):format(cur(cash), cur(bank)), items = items })
end

RegisterCommand('deposit', function(source, args)
    local loc = here(source)
    if not loc then return notHere(source) end
    local n = amountArg(source, args[1], 'cash')
    if args[1] == 'all' and (n or 0) <= 0 then return notify(source, 'You have no cash to deposit.', 'error') end
    if not n or n <= 0 then return notify(source, 'Usage: /deposit <amount|all>', 'error') end
    local ok, res = deposit(source, n, loc.id)
    notify(source, ok and ('Deposited %s. Bank %s, cash %s.'):format(cur(n), cur(res.bank), cur(res.cash)) or ('Not deposited: ' .. tostring(res)), ok and 'success' or 'error')
end, { help = 'Puts cash in the bank (at a bank or ATM)', params = { { name = 'amount', help = 'a number or all' } } })

RegisterCommand('withdraw', function(source, args)
    local loc = here(source)
    if not loc then return notHere(source) end
    local n = amountArg(source, args[1], 'bank')
    if args[1] == 'all' and (n or 0) <= 0 then return notify(source, 'Your bank account is empty.', 'error') end
    if not n or n <= 0 then return notify(source, 'Usage: /withdraw <amount|all>', 'error') end
    if loc.type == 'atm' and n > Config.AtmMaxWithdraw then
        if args[1] ~= 'all' then
            return notify(source, ('An ATM gives at most %s at a time; the bank has no limit.'):format(cur(Config.AtmMaxWithdraw)), 'error')
        end
        n = Config.AtmMaxWithdraw
    end
    local ok, res = withdraw(source, n, loc.id)
    notify(source, ok and ('Withdrew %s. Bank %s, cash %s.'):format(cur(n), cur(res.bank), cur(res.cash)) or ('Not withdrawn: ' .. tostring(res)), ok and 'success' or 'error')
end, { help = 'Takes cash from the bank (at a bank or ATM)', params = { { name = 'amount', help = 'a number or all' } } })

RegisterCommand('transfer', function(source, args)
    local loc = here(source, true)
    if not loc then return notHere(source, true) end
    local target, n = tonumber(args[1]), tonumber(args[2])
    if not target or not GetPlayer(target) or target == source or not n then return notify(source, 'Usage: /transfer <player id> <amount>', 'error') end
    local ok, res = transfer(source, target, n, loc.id)
    if not ok then return notify(source, 'Not transferred: ' .. tostring(res), 'error') end
    notify(source, ('Transferred %s to %s%s.'):format(cur(n), nameOf(target) or ('player ' .. target), res > 0 and (' (fee ' .. cur(res) .. ')') or ''), 'success')
    notify(target, ('You received %s from %s on your bank account.'):format(cur(n), nameOf(source) or 'someone'), 'success')
end, { help = 'Sends bank money to another player (at a bank)', params = { { name = 'id' }, { name = 'amount' } } })

RegisterCommand('statement', function(source)
    if not here(source, true) then return notHere(source, true) end
    local s = GetPlayerData(source, 'statement') or {}
    if #s == 0 then return notify(source, 'Your statement is empty.') end
    local lines = {}
    for i = 1, math.min(20, #s) do
        local l = s[i]
        lines[#lines + 1] = { label = ('%s %s'):format(l.kind, cur(l.amount)),
            description = os.date('%d-%m %H:%M', l.t) .. (l.name and (', ' .. l.name) or '') .. ((l.fee or 0) > 0 and (', fee ' .. cur(l.fee)) or ''),
            right = cur(l.balance or 0), disabled = true }
    end
    if openMenu(source, { title = 'Statement', subtitle = 'Your last transactions, newest first', items = lines }) then return end
    for i = 1, math.min(8, #s) do
        local l = s[i]
        reply(source, ('%s %s %s%s -> %s'):format(os.date('%d-%m %H:%M', l.t), l.kind, cur(l.amount), l.name and (' (' .. l.name .. ')') or '', cur(l.balance or 0)))
    end
end, { help = 'Your last bank transactions (at a bank)' })

AddEventHandler('zoneEnter', function(player, zone)
    local loc = locations[zone]
    if not loc or rawget(_G, 'AddInteraction') then return end
    reply(player.source, loc.type == 'bank'
        and ('[ffd200]%s[-]: /deposit, /withdraw, /transfer, /statement'):format(loc.label)
        or ('[ffd200]%s[-]: /deposit, /withdraw (max %s)'):format(loc.label, cur(Config.AtmMaxWithdraw)))
end)

AddEventHandler('interactionPressed', function(player, id)
    local loc = type(id) == 'string' and locations[id:match('^bank_(.+)$') or '']
    if not loc then return end
    local s = player.source
    if bankMenu(s, loc) then return end
    notify(s, ('%s: cash %s, bank %s'):format(loc.label, cur(core:GetMoney(s, 'cash')), cur(core:GetMoney(s, 'bank'))))
    reply(s, loc.type == 'bank' and '/deposit <amount|all>, /withdraw <amount|all>, /transfer <id> <amount>, /statement'
        or ('/deposit <amount|all>, /withdraw <amount|all> (max %s)'):format(cur(Config.AtmMaxWithdraw)))
end)

AddEventHandler('onResourceStart', function(name)
    if name ~= GetCurrentResourceName() then return end
    local n = 0
    local add = rawget(_G, 'AddInteraction')
    for _, loc in ipairs(Config.Locations) do
        AddZone(loc.id, loc.shape)
        locations[loc.id] = loc
        n = n + 1
        local pos = loc.point or loc.shape.center
        if add and pos then
            local mk = rawget(_G, 'AddMarker') if mk then mk('bank_' .. loc.id, { pos = { x = (pos).x, y = (pos).y - (loc.point and 0.95 or 0), z = (pos).z }, type = 'cylinder', color = { r = 227, g = 84, b = 26, a = 90 } }) end
            add('bank_' .. loc.id, { pos = pos, radius = loc.type == 'bank' and 3 or 2.5, text = loc.type == 'bank' and 'Press {key} to use the bank' or 'Press {key} to use the ATM' })
        end
    end
    print(('%d bank locations'):format(n))
end)

exports('Deposit', deposit)
exports('Withdraw', withdraw)
exports('Transfer', transfer)
exports('GetStatement', function(player) return GetPlayerData(charId(player), 'statement') or {} end)
exports('GetLocations', function() return Config.Locations end)
exports('ClearStatement', function(player)
    local id = charId(player)
    if not id then return false end
    DeletePlayerData(id, 'statement')
    return true
end)

AddEventHandler('orp:characterDeleted', function(id) DeletePlayerData(id, 'statement') end)

local function blipPos(point, shape)
    if point then return point end
    if not shape then return nil end
    if shape.type == 'sphere' then return shape.center end
    if shape.type == 'box' then
        return { x = (shape.min.x + shape.max.x) / 2, y = (shape.min.y + shape.max.y) / 2, z = (shape.min.z + shape.max.z) / 2 }
    end
    return nil
end

local function blip(id, point, shape, icon, label)
    local add = rawget(_G, 'AddBlip')
    local pos = blipPos(point, shape)
    if not add or Config.Blips == false or not pos then return end
    local ok, err = pcall(add, id, { pos = pos, icon = icon, label = label })
    if not ok then print(('blip %s: %s'):format(id, tostring(err))) end
end

AddEventHandler('onResourceStart', function(name)
    if name ~= GetCurrentResourceName() then return end
    for _, loc in ipairs(Config.Locations) do
        if loc.type == 'bank' then blip(loc.id, loc.point, loc.shape, 'ui_game_symbol_coin', loc.label) end
    end
end)
