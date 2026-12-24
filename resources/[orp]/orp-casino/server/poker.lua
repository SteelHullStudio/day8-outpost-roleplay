local sessions = {}

local RANKS = {
    { r = '2', v = 2 }, { r = '3', v = 3 }, { r = '4', v = 4 }, { r = '5', v = 5 },
    { r = '6', v = 6 }, { r = '7', v = 7 }, { r = '8', v = 8 }, { r = '9', v = 9 },
    { r = '10', v = 10 }, { r = 'J', v = 11 }, { r = 'Q', v = 12 }, { r = 'K', v = 13 },
    { r = 'A', v = 14 },
}
local SUITS = { 'S', 'H', 'D', 'C' }

local HAND_LABELS = {
    royal_flush = 'Royal Flush',
    straight_flush = 'Straight Flush',
    four_of_a_kind = 'Four of a Kind',
    full_house = 'Full House',
    flush = 'Flush',
    straight = 'Straight',
    three_of_a_kind = 'Three of a Kind',
    two_pair = 'Two Pair',
    jacks_or_better = 'Jacks or Better',
    none = 'No Qualifying Hand',
}

local function cfg()
    return (Config.Games and Config.Games.Poker) or {}
end

local function paytable()
    local p = cfg().Paytable
    if type(p) == 'table' then return p end
    return {
        royal_flush = 250,
        straight_flush = 50,
        four_of_a_kind = 25,
        full_house = 9,
        flush = 6,
        straight = 4,
        three_of_a_kind = 3,
        two_pair = 2,
        jacks_or_better = 1,
    }
end

local function shuffledDeck()
    local deck = {}
    for _, s in ipairs(SUITS) do
        for _, rk in ipairs(RANKS) do
            deck[#deck + 1] = { r = rk.r, v = rk.v, s = s }
        end
    end
    for i = #deck, 2, -1 do
        local j = Casino.randInt(1, i)
        deck[i], deck[j] = deck[j], deck[i]
    end
    return deck
end

local function evaluateHand(cards)
    if type(cards) ~= 'table' or #cards ~= 5 then return 'none' end
    local counts = {}
    local vals = {}
    local suits = {}
    for i = 1, 5 do
        local c = cards[i]
        counts[c.v] = (counts[c.v] or 0) + 1
        vals[i] = c.v
        suits[c.s] = (suits[c.s] or 0) + 1
    end
    table.sort(vals)

    local isFlush = false
    for _, cnt in pairs(suits) do
        if cnt == 5 then isFlush = true end
    end

    local unique = 0
    local groups = {}
    local pairHigh = 0
    for v, cnt in pairs(counts) do
        unique = unique + 1
        groups[#groups + 1] = cnt
        if cnt == 2 and v > pairHigh then pairHigh = v end
    end
    table.sort(groups, function(a, b) return a > b end)

    local isStraight = false
    local isRoyal = false
    if unique == 5 then
        if vals[5] - vals[1] == 4 then
            isStraight = true
            if vals[1] == 10 and vals[5] == 14 then isRoyal = true end
        elseif vals[1] == 2 and vals[2] == 3 and vals[3] == 4 and vals[4] == 5 and vals[5] == 14 then
            isStraight = true
        end
    end

    if isFlush and isRoyal then return 'royal_flush' end
    if isFlush and isStraight then return 'straight_flush' end
    if groups[1] == 4 then return 'four_of_a_kind' end
    if groups[1] == 3 and groups[2] == 2 then return 'full_house' end
    if isFlush then return 'flush' end
    if isStraight then return 'straight' end
    if groups[1] == 3 then return 'three_of_a_kind' end
    if groups[1] == 2 and groups[2] == 2 then return 'two_pair' end
    if groups[1] == 2 and pairHigh >= 11 then return 'jacks_or_better' end
    return 'none'
end

-- A hand belongs to the character who paid for it: it waits for them when they leave or switch character
local function getSession(source)
    local key = Casino.charId(source) or source
    local s = sessions[key]
    if not s then
        s = {
            phase = 'idle',
            deck = {},
            hand = {},
            held = { false, false, false, false, false },
            bet = 0,
            lastRank = 'none',
            lastLabel = '',
            lastPayout = 0,
            message = 'Place a bet and Deal 5 cards.',
        }
        sessions[key] = s
    end
    return s
end

local function snapshot(sess)
    local c = cfg()
    local cardsOut = {}
    for i, card in ipairs(sess.hand) do
        cardsOut[i] = { r = card.r, s = card.s }
    end
    return {
        phase = sess.phase,
        hand = cardsOut,
        held = sess.held,
        bet = sess.bet,
        rank = sess.lastRank,
        rankLabel = sess.lastLabel,
        payout = sess.lastPayout,
        message = sess.message,
        paytable = paytable(),
        minBet = c.MinBet or 25,
        maxBet = c.MaxBet or 2500,
    }
end

Casino.games.poker = {
    getState = function(source)
        return snapshot(getSession(source))
    end,

    handle = function(source, subAction, data)
        local sess = getSession(source)
        local c = cfg()

        if subAction == 'deal' then
            if sess.phase == 'draw' then
                return false, 'Complete your draw first.', snapshot(sess)
            end
            local bet, err = Casino.validateBet(data.bet, c.MinBet or 25, c.MaxBet or 2500)
            if not bet then return false, err, snapshot(sess) end

            local okRem = Casino.removeChips(source, bet, 'poker deal')
            if not okRem then return false, 'Not enough chips.', snapshot(sess) end
            Casino.recordTurnover(bet)

            sess.deck = shuffledDeck()
            sess.hand = {}
            for i = 1, 5 do
                sess.hand[i] = table.remove(sess.deck)
            end
            sess.held = { false, false, false, false, false }
            sess.bet = bet
            sess.phase = 'draw'
            sess.lastRank = evaluateHand(sess.hand)
            sess.lastLabel = HAND_LABELS[sess.lastRank] or ''
            sess.lastPayout = 0
            sess.message = 'Select cards to HOLD, then press Draw.'
            return true, sess.message, snapshot(sess)

        elseif subAction == 'draw' then
            if sess.phase ~= 'draw' then
                return false, 'Deal a hand first.', snapshot(sess)
            end
            local reqHolds = type(data.holds) == 'table' and data.holds or {}
            local newHeld = {}
            for i = 1, 5 do
                local h = reqHolds[i] == true
                newHeld[i] = h
                if not h then
                    sess.hand[i] = table.remove(sess.deck)
                end
            end
            sess.held = newHeld
            local rank = evaluateHand(sess.hand)
            local pt = paytable()
            local mult = tonumber(pt[rank]) or 0
            local payout = math.floor(sess.bet * mult)

            if payout > 0 then
                Casino.addChips(source, payout, 'poker win')
            end

            sess.phase = 'done'
            sess.lastRank = rank
            sess.lastLabel = HAND_LABELS[rank] or 'No Qualifying Hand'
            sess.lastPayout = payout
            if payout > 0 then
                sess.message = ('%s! You win %d chips (%dx)!'):format(sess.lastLabel, payout, mult)
                if payout > sess.bet then
                    Casino.recordBigWin(source, '5-Card Draw Poker', payout, sess.bet, sess.lastLabel, false)
                end
            else
                sess.message = 'No qualifying hand. Deal again!'
            end
            return true, sess.message, snapshot(sess)
        end

        return false, 'Unknown poker action.', snapshot(sess)
    end,

    cleanup = function(id, all)
        local sess = sessions[id]
        if sess and (all or sess.phase ~= 'draw') then sessions[id] = nil end
    end,

    openStakes = function()
        local out = {}
        for id, sess in pairs(sessions) do
            if sess.phase == 'draw' then out[id] = tonumber(sess.bet) or 0 end
        end
        return out
    end,
}
