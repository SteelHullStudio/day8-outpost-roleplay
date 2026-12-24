local SYMBOLS = {
    { id = 'vault',   label = 'Outpost Vault',  weight = 2,  mult3 = 0  },
    { id = 'wild',    label = 'Rad Wild',       weight = 3,  mult3 = 50 },
    { id = 'scatter', label = 'Supply Drop',    weight = 4,  mult3 = 12 },
    { id = 'duke',    label = 'Duke Coin',      weight = 6,  mult3 = 25 },
    { id = 'wrench',  label = 'Salvage Wrench', weight = 8,  mult3 = 15 },
    { id = 'medkit',  label = 'First Aid Kit',  weight = 10, mult3 = 10 },
    { id = 'ammo',    label = '7.62 Ammo',      weight = 13, mult3 = 6  },
    { id = 'scrap',   label = 'Scrap Metal',    weight = 16, mult3 = 4  },
}

local TOTAL_WEIGHT = 0
for _, s in ipairs(SYMBOLS) do
    TOTAL_WEIGHT = TOTAL_WEIGHT + s.weight
end

local MULT_BY_ID = {}
for _, s in ipairs(SYMBOLS) do
    MULT_BY_ID[s.id] = s.mult3
end

local function cfg()
    return (Config.Games and Config.Games.Slots) or {}
end

-- Free spins belong to the character who won them and are kept on disk: leaving, a character switch or a restart
-- neither loses them nor hands them to another character
local function freeKey(id)
    return 'orp_casino:freespins:' .. tostring(id)
end

local function getFree(source)
    local id = Casino.charId(source)
    local fs = id and GetResourceKvp(freeKey(id))
    if type(fs) ~= 'table' then return nil end
    local count, bet = Casino.whole(fs.count) or 0, Casino.whole(fs.bet) or 0
    if count <= 0 or bet <= 0 then return nil end
    return { count = count, bet = bet }
end

local function setFree(source, fs)
    local id = Casino.charId(source)
    if not id then return end
    SetResourceKvp(freeKey(id), (fs and fs.count > 0) and { count = fs.count, bet = fs.bet } or nil)
end

local function rollSymbol()
    local r = Casino.randInt(1, TOTAL_WEIGHT)
    local acc = 0
    for _, s in ipairs(SYMBOLS) do
        acc = acc + s.weight
        if r <= acc then return s.id end
    end
    return 'scrap'
end

local function evaluateReels(r1, r2, r3, bet, source)
    local c = cfg()
    local reels = { r1, r2, r3 }

    local scatters = 0
    local wilds = 0
    local vaults = 0
    for _, s in ipairs(reels) do
        if s == 'scatter' then scatters = scatters + 1 end
        if s == 'wild' then wilds = wilds + 1 end
        if s == 'vault' then vaults = vaults + 1 end
    end

    if vaults == 3 then
        local minFull = tonumber(c.JackpotFullMinBet) or 50
        local share = bet >= minFull and 100 or 20
        local won = Casino.awardJackpot(source, share, 'Outpost Slots', bet, share == 100 and 'TRIPLE VAULT JACKPOT' or 'MINI VAULT JACKPOT')
        return won, share == 100 and 'TRIPLE VAULT PROGRESSIVE JACKPOT!' or 'TRIPLE VAULT MINI JACKPOT (20%)!', 0, true
    end

    if scatters == 3 then
        return bet * 12, 'SUPPLY DROP x3! 12x + 3 Free Spins!', 3, false
    elseif scatters == 2 then
        return bet * 2, 'SUPPLY DROP x2! 2x + 1 Free Spin!', 1, false
    end

    if wilds == 3 then
        return bet * 50, 'TRIPLE RAD WILD! 50x!', 0, false
    end

    local nonWild = {}
    for _, s in ipairs(reels) do
        if s ~= 'wild' then nonWild[#nonWild + 1] = s end
    end

    if #nonWild == 1 and nonWild[1] ~= 'scatter' and nonWild[1] ~= 'vault' then
        local m = MULT_BY_ID[nonWild[1]] or 4
        return bet * m, ('WILD LINE (%s)! %dx!'):format(nonWild[1]:upper(), m), 0, false
    end

    if #nonWild == 2 and nonWild[1] == nonWild[2] and nonWild[1] ~= 'scatter' and nonWild[1] ~= 'vault' then
        local m = MULT_BY_ID[nonWild[1]] or 4
        return bet * m, ('WILD TRIPLE (%s)! %dx!'):format(nonWild[1]:upper(), m), 0, false
    end

    if r1 == r2 and r2 == r3 and r1 ~= 'scatter' and r1 ~= 'vault' then
        local m = MULT_BY_ID[r1] or 4
        return bet * m, ('TRIPLE %s! %dx!'):format(r1:upper(), m), 0, false
    end

    if wilds == 2 then
        return bet * 5, 'DOUBLE RAD WILD! 5x!', 0, false
    end

    if vaults == 2 then
        return bet * 3, 'DOUBLE VAULT! 3x!', 0, false
    end

    local counts = {}
    for _, s in ipairs(reels) do
        counts[s] = (counts[s] or 0) + 1
    end
    if (counts.duke or 0) == 2 then
        return bet * 2, 'DOUBLE DUKE COIN! 2x!', 0, false
    end
    if (counts.scrap or 0) == 2 then
        return math.floor(bet * 1.5), 'DOUBLE SCRAP! 1.5x!', 0, false
    end

    return 0, 'No match. Spin again!', 0, false
end

Casino.games.slots = {
    getState = function(source)
        local c = cfg()
        local fs = getFree(source)
        return {
            jackpot = Casino.getJackpot(),
            minBet = c.MinBet or 10,
            maxBet = c.MaxBet or 1000,
            jackpotFullMinBet = c.JackpotFullMinBet or 50,
            freeSpins = fs and fs.count or 0,
            freeSpinBet = fs and fs.bet or 0,
        }
    end,

    handle = function(source, subAction, data)
        if subAction ~= 'spin' then
            return false, 'Unknown slots action.'
        end
        local c = cfg()
        local fs = getFree(source)
        local usedFree = false
        local bet = 0

        if fs then
            usedFree = true
            bet = fs.bet
            fs.count = fs.count - 1
            setFree(source, fs)
        else
            local err
            bet, err = Casino.validateBet(data.bet, c.MinBet or 10, c.MaxBet or 1000)
            if not bet then return false, err end

            local okRem = Casino.removeChips(source, bet, 'slots spin')
            if not okRem then return false, 'Not enough chips.' end
            Casino.recordTurnover(bet)

            local contribPct = tonumber(c.JackpotContributionPercent) or 4
            local contrib = math.max(1, math.floor(bet * contribPct / 100))
            Casino.addJackpot(contrib)
        end

        local r1, r2, r3 = rollSymbol(), rollSymbol(), rollSymbol()
        local payout, winLabel, bonusFree, isJackpot = evaluateReels(r1, r2, r3, bet, source)

        if not isJackpot and payout > 0 then
            Casino.addChips(source, payout, 'slots win')
            if payout > bet then
                Casino.recordBigWin(source, 'Outpost Slots', payout, bet, winLabel, false)
            end
        end

        if bonusFree > 0 then
            local cur = getFree(source)
            if cur then
                cur.count = cur.count + bonusFree
                cur.bet = math.max(cur.bet, bet)
            else
                cur = { count = bonusFree, bet = bet }
            end
            setFree(source, cur)
        end

        local curFs = getFree(source)
        return true, winLabel, {
            reels = { r1, r2, r3 },
            bet = bet,
            usedFreeSpin = usedFree,
            payout = payout,
            winLabel = winLabel,
            isJackpot = isJackpot,
            jackpot = Casino.getJackpot(),
            freeSpins = curFs and curFs.count or 0,
            freeSpinBet = curFs and curFs.bet or 0,
        }
    end,

    cleanup = function(id, all)
        if all then DeleteResourceKvp(freeKey(id)) end
    end,
}
