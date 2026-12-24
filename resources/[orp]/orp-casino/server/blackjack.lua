local sessions = {}

local RANKS = { 'A', '2', '3', '4', '5', '6', '7', '8', '9', '10', 'J', 'Q', 'K' }
local SUITS = { 'S', 'H', 'D', 'C' }

local function cfg()
    return (Config.Games and Config.Games.Blackjack) or {}
end

local function cardPoints(rank)
    if rank == 'A' then return 11 end
    if rank == 'K' or rank == 'Q' or rank == 'J' then return 10 end
    return tonumber(rank) or 0
end

local function splitValue(rank)
    if rank == 'A' then return 11 end
    if rank == 'K' or rank == 'Q' or rank == 'J' or rank == '10' then return 10 end
    return tonumber(rank) or 0
end

local function buildShoe(decks)
    local shoe = {}
    local n = math.max(1, math.min(8, math.floor(tonumber(decks) or 6)))
    for _ = 1, n do
        for _, s in ipairs(SUITS) do
            for _, r in ipairs(RANKS) do
                shoe[#shoe + 1] = { r = r, s = s }
            end
        end
    end
    for i = #shoe, 2, -1 do
        local j = Casino.randInt(1, i)
        shoe[i], shoe[j] = shoe[j], shoe[i]
    end
    return shoe
end

local function drawCard(sess)
    if not sess.shoe or #sess.shoe < 52 then
        sess.shoe = buildShoe(cfg().Decks or 6)
    end
    return table.remove(sess.shoe)
end

local function handValue(cards)
    local total = 0
    local aces = 0
    for _, c in ipairs(cards) do
        local p = cardPoints(c.r)
        total = total + p
        if c.r == 'A' then aces = aces + 1 end
    end
    while total > 21 and aces > 0 do
        total = total - 10
        aces = aces - 1
    end
    return total, aces > 0
end

local function isNatural(cards)
    if #cards ~= 2 then return false end
    local v = handValue(cards)
    return v == 21
end

-- A hand belongs to the character who paid for it: it waits for them when they leave or switch character
local function getSession(source)
    local key = Casino.charId(source) or source
    local s = sessions[key]
    if not s then
        s = {
            shoe = buildShoe(cfg().Decks or 6),
            phase = 'idle',
            hands = {},
            activeHand = 1,
            dealer = {},
            lastBet = 0,
            lastPayout = 0,
            message = 'Place your bet to deal.',
        }
        sessions[key] = s
    end
    return s
end

local function canSplit(sess, source)
    if sess.phase ~= 'player' then return false end
    if cfg().AllowSplit == false then return false end
    if #sess.hands ~= 1 then return false end
    local h = sess.hands[1]
    if not h or #h.cards ~= 2 then return false end
    if splitValue(h.cards[1].r) ~= splitValue(h.cards[2].r) then return false end
    return Casino.getChips(source) >= h.bet
end

local function canDouble(sess, source)
    if sess.phase ~= 'player' then return false end
    if cfg().AllowDouble == false then return false end
    local h = sess.hands[sess.activeHand]
    if not h or #h.cards ~= 2 then return false end
    return Casino.getChips(source) >= h.bet
end

local function snapshot(sess, source)
    local dealerCards = {}
    local dealerTotal = 0
    if sess.phase == 'player' and #sess.dealer >= 2 then
        dealerCards[1] = sess.dealer[1]
        dealerCards[2] = { hidden = true }
        dealerTotal = handValue({ sess.dealer[1] })
    else
        for i, c in ipairs(sess.dealer) do
            dealerCards[i] = c
        end
        dealerTotal = handValue(sess.dealer)
    end

    local handsOut = {}
    for i, h in ipairs(sess.hands) do
        local v, soft = handValue(h.cards)
        handsOut[i] = {
            cards = h.cards,
            bet = h.bet,
            total = v,
            soft = soft,
            status = h.status,
            payout = h.payout or 0,
        }
    end

    return {
        phase = sess.phase,
        hands = handsOut,
        activeHand = sess.activeHand,
        dealer = dealerCards,
        dealerTotal = dealerTotal,
        canDouble = canDouble(sess, source),
        canSplit = canSplit(sess, source),
        lastBet = sess.lastBet,
        lastPayout = sess.lastPayout,
        message = sess.message,
        minBet = cfg().MinBet or 25,
        maxBet = cfg().MaxBet or 5000,
    }
end

local function finishRound(sess, source)
    local anyLive = false
    for _, h in ipairs(sess.hands) do
        local v = handValue(h.cards)
        if v <= 21 then anyLive = true end
    end

    if anyLive then
        local hitSoft17 = cfg().DealerHitsSoft17 == true
        while true do
            local dv, dSoft = handValue(sess.dealer)
            if dv < 17 or (dv == 17 and dSoft and hitSoft17) then
                sess.dealer[#sess.dealer + 1] = drawCard(sess)
            else
                break
            end
        end
    end

    local dv = handValue(sess.dealer)
    local totalPayout = 0
    local totalBet = 0
    local wins, pushes, losses = 0, 0, 0

    for _, h in ipairs(sess.hands) do
        totalBet = totalBet + h.bet
        local pv = handValue(h.cards)
        if pv > 21 then
            h.status = 'bust'
            h.payout = 0
            losses = losses + 1
        elseif dv > 21 or pv > dv then
            h.status = 'win'
            h.payout = h.bet * 2
            totalPayout = totalPayout + h.payout
            wins = wins + 1
        elseif pv == dv then
            h.status = 'push'
            h.payout = h.bet
            totalPayout = totalPayout + h.payout
            pushes = pushes + 1
        else
            h.status = 'lose'
            h.payout = 0
            losses = losses + 1
        end
    end

    if totalPayout > 0 then
        Casino.addChips(source, totalPayout, 'blackjack win')
    end

    sess.phase = 'done'
    sess.lastPayout = totalPayout
    if wins > 0 and losses == 0 and pushes == 0 then
        sess.message = ('You win %d chips!'):format(totalPayout)
    elseif wins > 0 then
        sess.message = ('Split result: %d won, %d push, %d lost (+%d chips).'):format(wins, pushes, losses, totalPayout)
    elseif pushes > 0 and losses == 0 then
        sess.message = ('Push! %d chips returned.'):format(totalPayout)
    else
        sess.message = ('Dealer wins with %d.'):format(dv)
    end

    if totalPayout > totalBet then
        Casino.recordBigWin(source, 'Blackjack', totalPayout, totalBet, 'Blackjack Win', false)
    end
end

local function advanceHand(sess, source)
    if sess.activeHand < #sess.hands then
        sess.activeHand = sess.activeHand + 1
        local h = sess.hands[sess.activeHand]
        if handValue(h.cards) >= 21 then
            advanceHand(sess, source)
        end
    else
        finishRound(sess, source)
    end
end

Casino.games.blackjack = {
    getState = function(source)
        return snapshot(getSession(source), source)
    end,

    handle = function(source, subAction, data)
        local sess = getSession(source)
        local c = cfg()

        if subAction == 'deal' then
            if sess.phase == 'player' then
                return false, 'Finish the active hand first.', snapshot(sess, source)
            end
            local bet, err = Casino.validateBet(data.bet, c.MinBet or 25, c.MaxBet or 5000)
            if not bet then return false, err, snapshot(sess, source) end

            local okRem = Casino.removeChips(source, bet, 'blackjack bet')
            if not okRem then return false, 'Not enough chips.', snapshot(sess, source) end
            Casino.recordTurnover(bet)

            local p1, d1, p2, d2 = drawCard(sess), drawCard(sess), drawCard(sess), drawCard(sess)
            sess.hands = { { cards = { p1, p2 }, bet = bet, status = 'playing', payout = 0 } }
            sess.activeHand = 1
            sess.dealer = { d1, d2 }
            sess.lastBet = bet
            sess.lastPayout = 0
            sess.phase = 'player'
            sess.message = 'Your move: Hit, Stand, Double or Split.'

            local pNat = isNatural(sess.hands[1].cards)
            local dNat = isNatural(sess.dealer)
            if pNat or dNat then
                sess.phase = 'done'
                if pNat and dNat then
                    sess.hands[1].status = 'push'
                    sess.hands[1].payout = bet
                    sess.lastPayout = bet
                    Casino.addChips(source, bet, 'blackjack push')
                    sess.message = 'Both have Blackjack! Push.'
                elseif pNat then
                    local mult = tonumber(c.NaturalPayout) or 1.5
                    local payout = bet + math.floor(bet * mult)
                    sess.hands[1].status = 'blackjack'
                    sess.hands[1].payout = payout
                    sess.lastPayout = payout
                    Casino.addChips(source, payout, 'blackjack natural')
                    sess.message = ('BLACKJACK! You win %d chips!'):format(payout)
                    Casino.recordBigWin(source, 'Blackjack', payout, bet, 'Natural Blackjack 3:2', false)
                else
                    sess.hands[1].status = 'lose'
                    sess.hands[1].payout = 0
                    sess.message = 'Dealer has Blackjack.'
                end
            end
            return true, sess.message, snapshot(sess, source)

        elseif subAction == 'hit' then
            if sess.phase ~= 'player' then
                return false, 'No active hand.', snapshot(sess, source)
            end
            local h = sess.hands[sess.activeHand]
            h.cards[#h.cards + 1] = drawCard(sess)
            local v = handValue(h.cards)
            if v > 21 then
                h.status = 'bust'
                sess.message = ('Hand %d busted (%d).'):format(sess.activeHand, v)
                advanceHand(sess, source)
            elseif v == 21 then
                h.status = 'stand'
                sess.message = '21!'
                advanceHand(sess, source)
            else
                sess.message = ('Total: %d. Hit or Stand.'):format(v)
            end
            return true, sess.message, snapshot(sess, source)

        elseif subAction == 'stand' then
            if sess.phase ~= 'player' then
                return false, 'No active hand.', snapshot(sess, source)
            end
            local h = sess.hands[sess.activeHand]
            h.status = 'stand'
            advanceHand(sess, source)
            return true, sess.message, snapshot(sess, source)

        elseif subAction == 'double' then
            if not canDouble(sess, source) then
                return false, 'Cannot double down right now.', snapshot(sess, source)
            end
            local h = sess.hands[sess.activeHand]
            local okRem = Casino.removeChips(source, h.bet, 'blackjack double')
            if not okRem then return false, 'Not enough chips to double.', snapshot(sess, source) end
            Casino.recordTurnover(h.bet)
            h.bet = h.bet * 2
            h.cards[#h.cards + 1] = drawCard(sess)
            local v = handValue(h.cards)
            h.status = v > 21 and 'bust' or 'stand'
            advanceHand(sess, source)
            return true, sess.message, snapshot(sess, source)

        elseif subAction == 'split' then
            if not canSplit(sess, source) then
                return false, 'Cannot split this hand.', snapshot(sess, source)
            end
            local h = sess.hands[1]
            local okRem = Casino.removeChips(source, h.bet, 'blackjack split')
            if not okRem then return false, 'Not enough chips to split.', snapshot(sess, source) end
            Casino.recordTurnover(h.bet)
            local c1, c2 = h.cards[1], h.cards[2]
            sess.hands = {
                { cards = { c1, drawCard(sess) }, bet = h.bet, status = 'playing', payout = 0 },
                { cards = { c2, drawCard(sess) }, bet = h.bet, status = 'playing', payout = 0 },
            }
            sess.activeHand = 1
            sess.message = 'Hand split! Playing Hand 1.'
            if handValue(sess.hands[1].cards) == 21 then
                sess.hands[1].status = 'stand'
                advanceHand(sess, source)
            end
            return true, sess.message, snapshot(sess, source)
        end

        return false, 'Unknown blackjack action.', snapshot(sess, source)
    end,

    -- the character left or switched: a finished table is let go, an open hand stays (all: the character is deleted)
    cleanup = function(id, all)
        local sess = sessions[id]
        if sess and (all or sess.phase ~= 'player') then sessions[id] = nil end
    end,

    -- Chips still on the table in unfinished hands, per character (bets are only settled when the dealer plays)
    openStakes = function()
        local out = {}
        for id, sess in pairs(sessions) do
            if sess.phase == 'player' then
                local sum = 0
                for _, h in ipairs(sess.hands) do sum = sum + (tonumber(h.bet) or 0) end
                out[id] = sum
            end
        end
        return out
    end,
}
