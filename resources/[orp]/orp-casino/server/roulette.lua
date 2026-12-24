local WHEEL = {
    0, 32, 15, 19, 4, 21, 2, 25, 17, 34, 6, 27, 13, 36, 11, 30, 8, 23, 10,
    5, 24, 16, 33, 1, 20, 14, 31, 9, 22, 18, 29, 7, 28, 12, 35, 3, 26
}

local RED_SET = {
    [1] = true, [3] = true, [5] = true, [7] = true, [9] = true, [12] = true,
    [14] = true, [16] = true, [18] = true, [19] = true, [21] = true, [23] = true,
    [25] = true, [27] = true, [30] = true, [32] = true, [34] = true, [36] = true,
}

local history = {}

local function cfg()
    return (Config.Games and Config.Games.Roulette) or {}
end

local function numberColor(n)
    if n == 0 then return 'green' end
    return RED_SET[n] and 'red' or 'black'
end

local function wheelIndexOf(n)
    for i, v in ipairs(WHEEL) do
        if v == n then return i - 1 end
    end
    return 0
end

local function isValidSplit(a, b)
    if a > b then a, b = b, a end
    if a < 0 or b > 36 or a == b then return false end
    if a == 0 then return b == 1 or b == 2 or b == 3 end
    if b - a == 3 then return true end
    if b - a == 1 and (a % 3 ~= 0) then return true end
    return false
end

local function isValidCorner(nums)
    if type(nums) ~= 'table' or #nums ~= 4 then return false end
    local sorted = { tonumber(nums[1]), tonumber(nums[2]), tonumber(nums[3]), tonumber(nums[4]) }
    for i = 1, 4 do
        if not sorted[i] or sorted[i] < 1 or sorted[i] > 36 or sorted[i] ~= math.floor(sorted[i]) then
            return false
        end
    end
    table.sort(sorted)
    local a = sorted[1]
    if a % 3 == 0 or a > 32 then return false end
    return sorted[2] == a + 1 and sorted[3] == a + 3 and sorted[4] == a + 4
end

local function evaluateBet(bet, winning)
    local t = bet.type
    local amt = bet.amount
    if t == 'straight' then
        if winning == bet.value then return amt * 36 end
    elseif t == 'split' then
        if winning == bet.numbers[1] or winning == bet.numbers[2] then return amt * 18 end
    elseif t == 'street' then
        local lo = (bet.value - 1) * 3 + 1
        if winning >= lo and winning <= lo + 2 then return amt * 12 end
    elseif t == 'corner' then
        for _, n in ipairs(bet.numbers) do
            if winning == n then return amt * 9 end
        end
    elseif t == 'red' then
        if winning > 0 and RED_SET[winning] then return amt * 2 end
    elseif t == 'black' then
        if winning > 0 and not RED_SET[winning] then return amt * 2 end
    elseif t == 'even' then
        if winning > 0 and winning % 2 == 0 then return amt * 2 end
    elseif t == 'odd' then
        if winning > 0 and winning % 2 == 1 then return amt * 2 end
    elseif t == 'low' then
        if winning >= 1 and winning <= 18 then return amt * 2 end
    elseif t == 'high' then
        if winning >= 19 and winning <= 36 then return amt * 2 end
    elseif t == 'dozen' then
        local lo = (bet.value - 1) * 12 + 1
        if winning >= lo and winning <= lo + 11 then return amt * 3 end
    elseif t == 'column' then
        if winning >= 1 then
            local col = winning % 3
            if col == 0 then col = 3 end
            if col == bet.value then return amt * 3 end
        end
    end
    return 0
end

local function spotKey(b)
    if not b.numbers then return b.type .. ':' .. tostring(b.value or '') end
    local nums = {}
    for i, n in ipairs(b.numbers) do nums[i] = n end
    table.sort(nums)
    return b.type .. ':' .. table.concat(nums, ',')
end

local function normalizeBet(raw, minBet, maxBet)
    if type(raw) ~= 'table' or type(raw.type) ~= 'string' then return nil, 'invalid bet format' end
    local amt = Casino.whole(raw.amount) or 0
    if amt < minBet or amt > maxBet then
        return nil, ('Each bet must be between %d and %d chips.'):format(minBet, maxBet)
    end
    local t = raw.type
    if t == 'straight' then
        local v = tonumber(raw.value)
        if not v or v < 0 or v > 36 or v ~= math.floor(v) then return nil, 'invalid straight number' end
        return { type = t, value = v, amount = amt }
    elseif t == 'split' then
        local nums = raw.numbers
        if type(nums) ~= 'table' or #nums ~= 2 then return nil, 'invalid split' end
        local a, b = math.floor(tonumber(nums[1]) or -1), math.floor(tonumber(nums[2]) or -1)
        if not isValidSplit(a, b) then return nil, 'invalid split pair' end
        return { type = t, numbers = { a, b }, amount = amt }
    elseif t == 'street' then
        local v = tonumber(raw.value)
        if not v or v < 1 or v > 12 or v ~= math.floor(v) then return nil, 'invalid street' end
        return { type = t, value = v, amount = amt }
    elseif t == 'corner' then
        if not isValidCorner(raw.numbers) then return nil, 'invalid corner' end
        return {
            type = t,
            numbers = {
                math.floor(tonumber(raw.numbers[1])),
                math.floor(tonumber(raw.numbers[2])),
                math.floor(tonumber(raw.numbers[3])),
                math.floor(tonumber(raw.numbers[4])),
            },
            amount = amt,
        }
    elseif t == 'dozen' or t == 'column' then
        local v = tonumber(raw.value)
        if not v or v < 1 or v > 3 or v ~= math.floor(v) then return nil, 'invalid ' .. t end
        return { type = t, value = v, amount = amt }
    elseif t == 'red' or t == 'black' or t == 'even' or t == 'odd' or t == 'low' or t == 'high' then
        return { type = t, amount = amt }
    end
    return nil, 'unknown bet type'
end

Casino.games.roulette = {
    getState = function()
        local c = cfg()
        return {
            wheel = WHEEL,
            history = history,
            minBet = c.MinBet or 10,
            maxBet = c.MaxBet or 2500,
            maxTotalBet = c.MaxTotalBet or 10000,
        }
    end,

    handle = function(source, subAction, data)
        local c = cfg()
        if subAction ~= 'spin' then
            return false, 'Unknown roulette action.'
        end
        local rawBets = data.bets
        if type(rawBets) ~= 'table' or #rawBets == 0 then
            return false, 'Place at least one bet on the board.'
        end
        if #rawBets > 40 then
            return false, 'Too many bets on one spin.'
        end

        local minBet = c.MinBet or 10
        local maxBet = c.MaxBet or 2500
        local maxTotal = c.MaxTotalBet or 10000
        local clean = {}
        local totalBet = 0
        local perSpot = {}

        for _, rb in ipairs(rawBets) do
            local nb, err = normalizeBet(rb, minBet, maxBet)
            if not nb then return false, err end
            -- the limit is per spot: two bets on one number are one bet
            local spot = spotKey(nb)
            perSpot[spot] = (perSpot[spot] or 0) + nb.amount
            if perSpot[spot] > maxBet then
                return false, ('At most %d chips on one spot.'):format(maxBet)
            end
            clean[#clean + 1] = nb
            totalBet = totalBet + nb.amount
        end

        if totalBet > maxTotal then
            return false, ('Total board bet cannot exceed %d chips.'):format(maxTotal)
        end

        local okRem = Casino.removeChips(source, totalBet, 'roulette spin')
        if not okRem then return false, 'Not enough chips.' end
        Casino.recordTurnover(totalBet)

        local winning = Casino.randInt(0, 36)
        local color = numberColor(winning)
        local wheelIndex = wheelIndexOf(winning)

        local totalPayout = 0
        for _, b in ipairs(clean) do
            totalPayout = totalPayout + evaluateBet(b, winning)
        end

        if totalPayout > 0 then
            Casino.addChips(source, totalPayout, 'roulette win')
        end

        table.insert(history, 1, { number = winning, color = color })
        local hLimit = tonumber(c.HistoryLimit) or 16
        while #history > hLimit do
            table.remove(history)
        end
        -- the history belongs to the table: the others at the casino see the new number now, the spinner with the result
        for src in pairs(Casino.openPlayers) do
            if src ~= source then TriggerClientEvent('orp-casino:roulette', src, history) end
        end

        local net = totalPayout - totalBet
        local msg = totalPayout > 0
            and ('Ball landed on %d (%s). Won %d chips!'):format(winning, color:upper(), totalPayout)
            or ('Ball landed on %d (%s). No win.'):format(winning, color:upper())

        if net > 0 then
            Casino.recordBigWin(source, 'Roulette', totalPayout, totalBet, ('Number %d %s'):format(winning, color:upper()), false)
        end

        return true, msg, {
            number = winning,
            color = color,
            wheelIndex = wheelIndex,
            totalBet = totalBet,
            payout = totalPayout,
            net = net,
            history = history,
        }
    end,

    cleanup = function() end,
}
