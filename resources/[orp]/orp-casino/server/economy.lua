local RES = GetCurrentResourceName()

Casino = {
    jackpot = 0,
    recentWins = {},
    openPlayers = {},
    rngCounter = 0,
    games = {},
}

function Casino.seedRng()
    local t = os.time()
    local gt = rawget(_G, 'GetGameTimer')
    local ms = gt and tonumber(gt()) or 0
    math.randomseed(t * 1009 + ms + 7919)
    math.random()
    math.random()
    math.random()
end

function Casino.randInt(lo, hi)
    Casino.rngCounter = (Casino.rngCounter + 1) % 1000000
    if Casino.rngCounter == 0 then
        Casino.seedRng()
    end
    return math.random(lo, hi)
end

function Casino.randFloat()
    Casino.rngCounter = (Casino.rngCounter + 1) % 1000000
    if Casino.rngCounter == 0 then
        Casino.seedRng()
    end
    return math.random()
end

function Casino.core()
    local ok, c = pcall(function() return exports['orp-core'] end)
    return ok and c or nil
end

-- NaN passes every range check (each comparison with it is false) and a client can send it, also as the text 'nan',
-- so amounts from players and other resources become whole numbers here first
function Casino.whole(v)
    local n = tonumber(v)
    if not n or n ~= n or n == math.huge or n == -math.huge then return nil end
    return math.floor(n)
end

function Casino.charId(player)
    if type(player) == 'string' then
        return (player:match('^%d+$') or player:match('^%d+#%d+$')) and player or nil
    end
    if type(player) ~= 'number' or player <= 0 then return nil end
    local byChar = rawget(_G, 'GetPlayerCharacterId')
    if byChar then
        local cid = byChar(player)
        if cid and cid ~= '' then return tostring(cid) end
    end
    local s = GetPlayerSteamId(player)
    return s and (s:gsub('^Steam_', '')) or nil
end

function Casino.playerName(source)
    local id = Casino.charId(source)
    local c = Casino.core()
    if c and id then
        local ok, ch = pcall(function() return c:GetCharacter(id) end)
        if ok and type(ch) == 'table' and ch.name and ch.name ~= '' then
            return tostring(ch.name)
        end
    end
    local p = type(source) == 'number' and GetPlayer(source) or nil
    if p and p.name and p.name ~= '' then return tostring(p.name) end
    return tostring(id or 'Player')
end

function Casino.moneyStr(n)
    return (Config.Currency or '$') .. tostring(math.floor(tonumber(n) or 0))
end

function Casino.chipRate()
    local r = tonumber(Config.ChipRate) or 1
    if r <= 0 then r = 1 end
    return r
end

function Casino.log(category, message)
    local cat = category or 'money'
    local text = '[orp-casino] ' .. tostring(message)
    local ok = pcall(function()
        exports['orp-logs']:Log(cat, text)
    end)
    if not ok then
        TriggerEvent('orp:log', cat, text, {})
    end
end

function Casino.notify(source, text, kind)
    if type(source) ~= 'number' or source <= 0 then return end
    local n = rawget(_G, 'Notify')
    if n then
        n(source, tostring(text), { type = kind or 'info' })
    else
        SendChatMessage(source, tostring(text))
    end
end

function Casino.broadcast(text)
    local players = rawget(_G, 'GetPlayers') and GetPlayers() or {}
    for _, pid in ipairs(players) do
        SendChatMessage(pid, text)
    end
end

function Casino.broadcastJackpot()
    for src, _ in pairs(Casino.openPlayers) do
        if GetPlayer(src) then
            TriggerClientEvent('orp-casino:jackpot', src, Casino.jackpot, Casino.recentWins)
        else
            Casino.openPlayers[src] = nil
        end
    end
end

function Casino.kvpChipsKey(id)
    return 'orp_casino:chips:' .. tostring(id)
end

function Casino.getChips(player)
    local id = Casino.charId(player)
    if not id then return 0 end
    local n = Casino.whole(GetResourceKvp(Casino.kvpChipsKey(id))) or 0
    if n < 0 then n = 0 end
    return n
end

function Casino.setChips(player, amount)
    local id = Casino.charId(player)
    if not id then return false, 'unknown character' end
    local n = Casino.whole(amount)
    if not n then return false, 'invalid amount' end
    if n < 0 then n = 0 end
    SetResourceKvp(Casino.kvpChipsKey(id), n)
    return true, n
end

function Casino.addChips(player, amount, reason)
    local n = Casino.whole(amount) or 0
    if n <= 0 then return false, 'invalid amount' end
    local cur = Casino.getChips(player)
    local ok, total = Casino.setChips(player, cur + n)
    if not ok then return false, total end
    if reason and n >= ((Config.Limits and Config.Limits.BigWinLogThreshold) or 2000) then
        Casino.log('money', ('%s +%d chips (%s) -> %d'):format(Casino.playerName(player), n, tostring(reason), total))
    end
    return true, total
end

function Casino.removeChips(player, amount, reason)
    local n = Casino.whole(amount) or 0
    if n <= 0 then return false, 'invalid amount' end
    local cur = Casino.getChips(player)
    if cur < n then return false, 'not enough chips' end
    local ok, total = Casino.setChips(player, cur - n)
    if not ok then return false, total end
    return true, total
end

function Casino.getBalances(source)
    local c = Casino.core()
    local cash, bank = 0, 0
    if c then
        local ok1, v1 = pcall(function() return c:GetMoney(source, 'cash') end)
        if ok1 and type(v1) == 'number' then cash = math.floor(v1) end
        local ok2, v2 = pcall(function() return c:GetMoney(source, 'bank') end)
        if ok2 and type(v2) == 'number' then bank = math.floor(v2) end
    end
    return {
        chips = Casino.getChips(source),
        cash = cash,
        bank = bank,
    }
end

function Casino.recordTurnover(betAmount)
    local limits = Config.Limits or {}
    local job = limits.SocietyJob
    local pct = tonumber(limits.SocietyCutPercent) or 0
    if not job or job == '' or pct <= 0 then return end
    local cut = math.floor((tonumber(betAmount) or 0) * pct / 100)
    if cut <= 0 then return end
    local c = Casino.core()
    if c then
        pcall(function() c:AddSocietyMoney(job, cut, 'casino house cut') end)
    end
end

function Casino.buyChips(source, amount, account)
    local n = Casino.whole(amount) or 0
    local maxBuy = (Config.Limits and Config.Limits.MaxBuyChips) or 250000
    if n <= 0 or n > maxBuy then
        return false, ('Enter between 1 and %d chips.'):format(maxBuy)
    end
    local acct = (account == 'bank') and 'bank' or 'cash'
    -- rounded up here and down on a cash-out: with a chip rate like 2.5, single chips bought for 2 and cashed out
    -- together for 2.5 each would make money
    local cost = math.ceil(n * Casino.chipRate() - 1e-9)
    if cost <= 0 then return false, 'invalid amount' end

    local c = Casino.core()
    if not c then return false, 'orp-core unavailable' end
    local ok, res = pcall(function()
        return c:RemoveMoney(source, acct, cost, 'casino buy chips')
    end)
    if not ok or res ~= true then
        return false, ('Not enough %s (%s needed).'):format(acct, Casino.moneyStr(cost))
    end

    local okAdd, newChips = Casino.addChips(source, n, 'buy chips')
    if not okAdd then
        pcall(function() c:AddMoney(source, acct, cost, 'casino buy refund') end)
        return false, 'failed to credit chips'
    end

    if cost >= ((Config.Limits and Config.Limits.CashoutLogThreshold) or 5000) then
        Casino.log('money', ('%s bought %d chips for %s (%s). Balance: %d'):format(
            Casino.playerName(source), n, Casino.moneyStr(cost), acct, newChips))
    end
    return true, ('Bought %d chips for %s (%s).'):format(n, Casino.moneyStr(cost), acct)
end

function Casino.cashoutChips(source, amount, account)
    local n = Casino.whole(amount) or 0
    local maxOut = (Config.Limits and Config.Limits.MaxCashoutChips) or 250000
    if n <= 0 or n > maxOut then
        return false, ('Enter between 1 and %d chips.'):format(maxOut)
    end
    local acct = (account == 'bank') and 'bank' or 'cash'
    local cur = Casino.getChips(source)
    if cur < n then
        return false, 'Not enough chips.'
    end

    local c = Casino.core()
    if not c then return false, 'orp-core unavailable' end

    local gross = math.floor(n * Casino.chipRate() + 1e-9)
    local feePct = math.max(0, math.min(25, tonumber(Config.Limits and Config.Limits.CashoutFeePercent) or 0))
    local fee = math.floor(gross * feePct / 100)
    local payout = math.max(0, gross - fee)

    local okRem, newChips = Casino.removeChips(source, n, 'cashout chips')
    if not okRem then return false, 'Not enough chips.' end

    local okPay, resPay = pcall(function()
        return c:AddMoney(source, acct, payout, 'casino cashout')
    end)
    if not okPay or resPay ~= true then
        Casino.addChips(source, n, 'cashout refund')
        return false, 'failed to pay out money'
    end

    if fee > 0 and Config.Limits and Config.Limits.SocietyJob and Config.Limits.SocietyJob ~= '' then
        pcall(function() c:AddSocietyMoney(Config.Limits.SocietyJob, fee, 'casino cashout fee') end)
    end

    if payout >= ((Config.Limits and Config.Limits.CashoutLogThreshold) or 5000) then
        Casino.log('money', ('%s cashed out %d chips -> %s (%s, fee %s). Remaining chips: %d'):format(
            Casino.playerName(source), n, Casino.moneyStr(payout), acct, Casino.moneyStr(fee), newChips))
    end

    return true, ('Cashed out %d chips for %s (%s)%s.'):format(
        n, Casino.moneyStr(payout), acct, fee > 0 and (' after ' .. Casino.moneyStr(fee) .. ' fee') or '')
end

function Casino.jackpotSeed()
    return math.max(1000, math.floor(tonumber(Config.Games and Config.Games.Slots and Config.Games.Slots.JackpotSeed) or 10000))
end

function Casino.loadState()
    local jp = Casino.whole(GetResourceKvp('orp_casino:jackpot'))
    if not jp or jp < Casino.jackpotSeed() then
        jp = Casino.jackpotSeed()
        SetResourceKvp('orp_casino:jackpot', jp)
    end
    Casino.jackpot = math.floor(jp)

    local wins = GetResourceKvp('orp_casino:recent_wins')
    if type(wins) == 'table' then
        Casino.recentWins = wins
    else
        Casino.recentWins = {}
    end
end

function Casino.saveJackpot()
    SetResourceKvp('orp_casino:jackpot', math.floor(Casino.jackpot))
end

function Casino.getJackpot()
    return math.floor(Casino.jackpot)
end

function Casino.addJackpot(amount)
    local n = Casino.whole(amount) or 0
    if n <= 0 then return Casino.jackpot end
    local cap = math.floor(tonumber(Config.Games and Config.Games.Slots and Config.Games.Slots.MaxJackpot) or 1000000)
    Casino.jackpot = math.min(cap, Casino.jackpot + n)
    Casino.saveJackpot()
    Casino.broadcastJackpot()
    return Casino.jackpot
end

function Casino.awardJackpot(source, sharePercent, game, bet, label)
    local pct = math.max(1, math.min(100, tonumber(sharePercent) or 100))
    local pool = math.floor(Casino.jackpot)
    local won = math.floor(pool * pct / 100)
    if won <= 0 then return 0 end

    if pct >= 100 then
        Casino.jackpot = Casino.jackpotSeed()
    else
        Casino.jackpot = math.max(Casino.jackpotSeed(), pool - won)
    end
    Casino.saveJackpot()
    Casino.addChips(source, won, 'progressive jackpot')
    Casino.recordBigWin(source, game, won, bet, label or 'PROGRESSIVE JACKPOT', true)
    Casino.broadcastJackpot()
    return won
end

function Casino.recordBigWin(source, game, payout, bet, label, isJackpot)
    local p = math.floor(tonumber(payout) or 0)
    local b = math.floor(tonumber(bet) or 0)
    local limits = Config.Limits or {}
    local logThreshold = tonumber(limits.BigWinLogThreshold) or 2000
    local bcThreshold = tonumber(limits.BigWinBroadcastThreshold) or 5000

    if not isJackpot and p < logThreshold then return end

    local name = Casino.playerName(source)
    local entry = {
        player = name,
        game = tostring(game or 'casino'),
        payout = p,
        bet = b,
        label = tostring(label or 'Big Win'),
        jackpot = isJackpot == true,
        time = os.date('%H:%M'),
    }

    table.insert(Casino.recentWins, 1, entry)
    local maxWins = tonumber(limits.RecentWinsLimit) or 15
    while #Casino.recentWins > maxWins do
        table.remove(Casino.recentWins)
    end
    SetResourceKvp('orp_casino:recent_wins', Casino.recentWins)

    Casino.log('money', ('%s won %d chips on %s (%s, bet %d)%s'):format(
        name, p, entry.game, entry.label, b, isJackpot and ' [JACKPOT]' or ''))

    TriggerEvent('orp-casino:bigWin', {
        source = source,
        charId = Casino.charId(source),
        player = name,
        game = entry.game,
        payout = p,
        bet = b,
        label = entry.label,
        jackpot = isJackpot == true,
    })

    if isJackpot then
        Casino.broadcast(('[ffd200][%s][-] %s hit the PROGRESSIVE JACKPOT on %s for %d chips!'):format(
            Config.CasinoName or 'Casino', name, entry.game, p))
    elseif p >= bcThreshold then
        Casino.broadcast(('[ffd200][%s][-] %s won %d chips on %s (%s)!'):format(
            Config.CasinoName or 'Casino', name, p, entry.game, entry.label))
    end

    Casino.broadcastJackpot()
end

function Casino.validateBet(bet, minBet, maxBet)
    local n = Casino.whole(bet)
    local lo = math.max(1, math.floor(tonumber(minBet) or (Config.Limits and Config.Limits.MinBet) or 10))
    local hi = math.max(lo, math.floor(tonumber(maxBet) or (Config.Limits and Config.Limits.MaxBet) or 5000))
    if not n or n < lo or n > hi then
        return nil, ('Bet must be between %d and %d chips.'):format(lo, hi)
    end
    return n
end

function Casino.isAtCasino(source)
    local loc = Config.Location
    if not loc then return true end
    if loc.id and rawget(_G, 'IsPlayerInZone') then
        local ok, inside = pcall(IsPlayerInZone, source, loc.id)
        if ok and inside == true then return true end
    end
    local p = GetPlayer(source)
    if not p or not p.position or not loc.pos then return false end
    local dx = p.position.x - loc.pos.x
    local dz = p.position.z - loc.pos.z
    local r = (loc.shape and loc.shape.radius) or 35
    return (dx * dx + dz * dz) <= ((r + 5) * (r + 5))
end

-- A new character in the same slot gets the same id: nothing of the old one may come back to it
AddEventHandler('orp:characterDeleted', function(id)
    if id then
        SetResourceKvp(Casino.kvpChipsKey(id), 0)
        for _, g in pairs(Casino.games) do
            if g.cleanup then g.cleanup(id, true) end
        end
    end
end)

AddEventHandler('onResourceStop', function(name)
    if name ~= RES then return end
    Casino.saveJackpot()
    SetResourceKvp('orp_casino:recent_wins', Casino.recentWins)
end)
