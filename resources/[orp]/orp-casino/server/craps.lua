local sessions = {}

local function cfg()
    return (Config.Games and Config.Games.Craps) or {}
end

-- Bets belong to the character who placed them: they wait for them when they leave or switch character
local function getSession(source)
    local key = Casino.charId(source) or source
    local s = sessions[key]
    if not s then
        s = {
            point = nil,
            bets = {
                pass = 0,
                dontPass = 0,
                come = 0,
                field = 0,
            },
            comePoints = {},
            lastDice = { 0, 0 },
            lastSum = 0,
            lastPayout = 0,
            message = 'Place a Pass, Don\'t Pass, or Field bet and Roll.',
        }
        sessions[key] = s
    end
    return s
end

local function totalActiveBet(sess)
    local sum = (sess.bets.pass or 0) + (sess.bets.dontPass or 0) + (sess.bets.come or 0) + (sess.bets.field or 0)
    for _, amt in pairs(sess.comePoints) do
        sum = sum + amt
    end
    return sum
end

local function snapshot(sess)
    local c = cfg()
    local cpOut = {}
    for pt, amt in pairs(sess.comePoints) do
        cpOut[#cpOut + 1] = { point = pt, amount = amt }
    end
    table.sort(cpOut, function(a, b) return a.point < b.point end)
    return {
        point = sess.point,
        bets = {
            pass = sess.bets.pass,
            dontPass = sess.bets.dontPass,
            come = sess.bets.come,
            field = sess.bets.field,
        },
        comePoints = cpOut,
        totalBet = totalActiveBet(sess),
        lastDice = sess.lastDice,
        lastSum = sess.lastSum,
        lastPayout = sess.lastPayout,
        message = sess.message,
        minBet = c.MinBet or 25,
        maxBet = c.MaxBet or 5000,
        maxTotalBet = c.MaxTotalBet or 10000,
    }
end

Casino.games.craps = {
    getState = function(source)
        return snapshot(getSession(source))
    end,

    handle = function(source, subAction, data)
        local sess = getSession(source)
        local c = cfg()
        local minBet = c.MinBet or 25
        local maxBet = c.MaxBet or 5000
        local maxTotal = c.MaxTotalBet or 10000

        if subAction == 'bet' then
            local kind = tostring(data.kind or '')
            if kind ~= 'pass' and kind ~= 'dontPass' and kind ~= 'come' and kind ~= 'field' then
                return false, 'Invalid craps bet type.', snapshot(sess)
            end
            if (kind == 'pass' or kind == 'dontPass') and sess.point ~= nil then
                return false, 'Pass / Don\'t Pass bets can only be placed on the come-out roll.', snapshot(sess)
            end
            if kind == 'come' and sess.point == nil then
                return false, 'Come bets can only be placed after a Point is established.', snapshot(sess)
            end

            local amt, err = Casino.validateBet(data.amount, minBet, maxBet)
            if not amt then return false, err, snapshot(sess) end

            if (sess.bets[kind] or 0) + amt > maxBet then
                return false, ('Max bet on %s is %d chips.'):format(kind, maxBet), snapshot(sess)
            end
            if totalActiveBet(sess) + amt > maxTotal then
                return false, ('Total table bets cannot exceed %d chips.'):format(maxTotal), snapshot(sess)
            end

            local okRem = Casino.removeChips(source, amt, 'craps bet')
            if not okRem then return false, 'Not enough chips.', snapshot(sess) end

            sess.bets[kind] = (sess.bets[kind] or 0) + amt
            sess.message = ('Placed %d chips on %s.'):format(amt, kind)
            return true, sess.message, snapshot(sess)

        elseif subAction == 'clear' then
            local refund = 0
            if sess.point == nil then
                refund = refund + sess.bets.pass + sess.bets.dontPass
                sess.bets.pass = 0
                sess.bets.dontPass = 0
            end
            refund = refund + sess.bets.come + sess.bets.field
            sess.bets.come = 0
            sess.bets.field = 0
            if refund > 0 then
                Casino.addChips(source, refund, 'craps clear')
                sess.message = ('Returned %d chips from removable bets.'):format(refund)
            else
                sess.message = 'No removable bets to clear.'
            end
            return true, sess.message, snapshot(sess)

        elseif subAction == 'roll' then
            if totalActiveBet(sess) <= 0 then
                return false, 'Place at least one bet before rolling.', snapshot(sess)
            end

            local d1 = Casino.randInt(1, 6)
            local d2 = Casino.randInt(1, 6)
            local sum = d1 + d2
            sess.lastDice = { d1, d2 }
            sess.lastSum = sum

            local payout = 0
            local stakedResolved = 0
            local notes = {}

            if sess.bets.field > 0 then
                local fb = sess.bets.field
                sess.bets.field = 0
                stakedResolved = stakedResolved + fb
                if sum == 2 then
                    payout = payout + fb * 3
                    notes[#notes + 1] = ('Field 2x (+%d)'):format(fb * 3)
                elseif sum == 12 then
                    payout = payout + fb * 4
                    notes[#notes + 1] = ('Field 3x (+%d)'):format(fb * 4)
                elseif sum == 3 or sum == 4 or sum == 9 or sum == 10 or sum == 11 then
                    payout = payout + fb * 2
                    notes[#notes + 1] = ('Field win (+%d)'):format(fb * 2)
                else
                    notes[#notes + 1] = 'Field lost'
                end
            end

            -- a come point stays up after the shooter's point is made, so it is decided on come-out rolls too
            if sum == 7 then
                for _, amt in pairs(sess.comePoints) do
                    stakedResolved = stakedResolved + amt
                end
                if next(sess.comePoints) then notes[#notes + 1] = 'Come points lost' end
                sess.comePoints = {}
            elseif sess.comePoints[sum] then
                local amt = sess.comePoints[sum]
                sess.comePoints[sum] = nil
                stakedResolved = stakedResolved + amt
                payout = payout + amt * 2
                notes[#notes + 1] = ('Come %d hits (+%d)'):format(sum, amt * 2)
            end

            if sess.point == nil then
                if sum == 7 or sum == 11 then
                    if sess.bets.pass > 0 then
                        local b = sess.bets.pass
                        sess.bets.pass = 0
                        stakedResolved = stakedResolved + b
                        payout = payout + b * 2
                        notes[#notes + 1] = ('Pass Line wins (+%d)'):format(b * 2)
                    end
                    if sess.bets.dontPass > 0 then
                        stakedResolved = stakedResolved + sess.bets.dontPass
                        sess.bets.dontPass = 0
                        notes[#notes + 1] = 'Don\'t Pass lost'
                    end
                elseif sum == 2 or sum == 3 or sum == 12 then
                    if sess.bets.pass > 0 then
                        stakedResolved = stakedResolved + sess.bets.pass
                        sess.bets.pass = 0
                        notes[#notes + 1] = 'Pass Line craps out'
                    end
                    if sess.bets.dontPass > 0 then
                        local b = sess.bets.dontPass
                        sess.bets.dontPass = 0
                        stakedResolved = stakedResolved + b
                        if sum == 12 then
                            payout = payout + b
                            notes[#notes + 1] = 'Don\'t Pass push (12)'
                        else
                            payout = payout + b * 2
                            notes[#notes + 1] = ('Don\'t Pass wins (+%d)'):format(b * 2)
                        end
                    end
                else
                    if sess.bets.pass > 0 or sess.bets.dontPass > 0 then
                        sess.point = sum
                        notes[#notes + 1] = ('Point is now %d'):format(sum)
                    end
                end
            else
                if sum == 7 then
                    if sess.bets.come > 0 then
                        local cb = sess.bets.come
                        sess.bets.come = 0
                        stakedResolved = stakedResolved + cb
                        payout = payout + cb * 2
                        notes[#notes + 1] = ('Come wins on 7 (+%d)'):format(cb * 2)
                    end
                    if sess.bets.pass > 0 then
                        stakedResolved = stakedResolved + sess.bets.pass
                        sess.bets.pass = 0
                        notes[#notes + 1] = 'Seven out! Pass lost'
                    end
                    if sess.bets.dontPass > 0 then
                        local b = sess.bets.dontPass
                        sess.bets.dontPass = 0
                        stakedResolved = stakedResolved + b
                        payout = payout + b * 2
                        notes[#notes + 1] = ('Seven out! Don\'t Pass wins (+%d)'):format(b * 2)
                    end
                    sess.point = nil
                else
                    if sess.bets.come > 0 then
                        local cb = sess.bets.come
                        sess.bets.come = 0
                        if sum == 11 then
                            stakedResolved = stakedResolved + cb
                            payout = payout + cb * 2
                            notes[#notes + 1] = ('Come wins on 11 (+%d)'):format(cb * 2)
                        elseif sum == 2 or sum == 3 or sum == 12 then
                            stakedResolved = stakedResolved + cb
                            notes[#notes + 1] = 'Come craps out'
                        else
                            sess.comePoints[sum] = (sess.comePoints[sum] or 0) + cb
                            notes[#notes + 1] = ('Come moves to %d'):format(sum)
                        end
                    end
                    if sum == sess.point then
                        if sess.bets.pass > 0 then
                            local b = sess.bets.pass
                            sess.bets.pass = 0
                            stakedResolved = stakedResolved + b
                            payout = payout + b * 2
                            notes[#notes + 1] = ('Point %d made! Pass wins (+%d)'):format(sum, b * 2)
                        end
                        if sess.bets.dontPass > 0 then
                            stakedResolved = stakedResolved + sess.bets.dontPass
                            sess.bets.dontPass = 0
                            notes[#notes + 1] = ('Point %d made! Don\'t Pass lost'):format(sum)
                        end
                        sess.point = nil
                    end
                end
            end

            -- the house cut counts once a bet is decided: a bet taken back down with Clear was never wagered
            Casino.recordTurnover(stakedResolved)
            if payout > 0 then
                Casino.addChips(source, payout, 'craps win')
                if payout > stakedResolved then
                    Casino.recordBigWin(source, 'Craps', payout, math.max(1, stakedResolved), ('Rolled %d'):format(sum), false)
                end
            end

            sess.lastPayout = payout
            local summary = #notes > 0 and table.concat(notes, ' | ') or 'Roll again.'
            sess.message = ('Rolled %d + %d = %d. %s'):format(d1, d2, sum, summary)
            return true, sess.message, snapshot(sess)
        end

        return false, 'Unknown craps action.', snapshot(sess)
    end,

    cleanup = function(id, all)
        local sess = sessions[id]
        if sess and (all or totalActiveBet(sess) <= 0) then sessions[id] = nil end
    end,

    openStakes = function()
        local out = {}
        for id, sess in pairs(sessions) do
            local sum = totalActiveBet(sess)
            if sum > 0 then out[id] = sum end
        end
        return out
    end,
}
