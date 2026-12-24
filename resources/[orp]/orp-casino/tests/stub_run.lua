-- Runs orp-casino's server scripts against stub natives and a fake orp-core: chips, the cashier, the games, leaving,
-- character switches and restarts.
-- usage: luajit tests/stub_run.lua <path to resources/[orp]/orp-casino>   (LuaJIT or Lua 5.1: uses setfenv)
local dir = assert(arg[1], 'usage: luajit tests/stub_run.lua <orp-casino folder>')
local passes, failures = 0, 0
local function check(ok, what)
    if ok then passes = passes + 1; print('PASS ' .. what) else failures = failures + 1; print('FAIL ' .. what) end
end

local function deepcopy(v)
    if type(v) ~= 'table' then return v end
    local o = {}
    for k, x in pairs(v) do o[deepcopy(k)] = deepcopy(x) end
    return o
end

local SCRIPTS = { 'economy', 'blackjack', 'roulette', 'slots', 'poker', 'craps', 'vault', 'main' }

-- A sandbox with the resource's server scripts; boot() again on the same world is an ensure (the disk stays).
local function boot(W)
    W.events, W.net, W.cmds = {}, {}, {}
    local S = { pairs = pairs, ipairs = ipairs, next = next, type = type, tostring = tostring, tonumber = tonumber,
        math = math, string = string, table = table, os = os, pcall = pcall, error = error, print = function() end,
        select = select, rawget = rawget, setmetatable = setmetatable, unpack = unpack }
    S._G = S
    local function idOf(p) if type(p) == 'number' then return W.chars[p] end return p end
    S.GetResourceKvp = function(k) return deepcopy(W.kvp[k]) end
    S.SetResourceKvp = function(k, v) W.kvp[k] = deepcopy(v) end
    S.UpdateResourceKvp = function(k, fn) W.kvp[k] = deepcopy(fn(deepcopy(W.kvp[k]))) return deepcopy(W.kvp[k]) end
    S.DeleteResourceKvp = function(k) W.kvp[k] = nil end
    S.GetResourceKvpKeys = function(prefix)
        local t = {}
        for k in pairs(W.kvp) do if not prefix or k:sub(1, #prefix) == prefix then t[#t + 1] = k end end
        table.sort(t)
        return t
    end
    S.GetPlayers = function() local t = {} for src in pairs(W.players) do t[#t + 1] = src end table.sort(t) return t end
    S.GetPlayer = function(src) local p = W.players[src] return p and deepcopy(p) or nil end
    S.GetPlayerCharacterId = function(src) return W.chars[src] end
    S.GetPlayerSteamId = function(src) return W.chars[src] and ('Steam_' .. W.chars[src]:gsub('#.*', '')) or nil end
    S.IsPlayerInZone = function(src, zone) return W.inZone[src] == zone end
    S.AddZone = function() end
    S.AddBlip = function() end
    S.AddInteraction = function() end
    S.AddMarker = function() end
    S.Notify = function(src, text, opts) W.notes[#W.notes + 1] = { src = src, text = text, type = opts and opts.type } end
    S.SendChatMessage = function(src, text) W.chat[#W.chat + 1] = { src = src, text = text } end
    S.RegisterCommand = function(name, fn) W.cmds[name] = fn end
    S.AddEventHandler = function(name, fn) W.events[name] = W.events[name] or {}; table.insert(W.events[name], fn) end
    S.RegisterNetEvent = function(name, opts, fn) if type(opts) == 'function' then fn = opts end W.net[name] = fn end
    S.TriggerClientEvent = function(name, src, ...) W.sent[#W.sent + 1] = { name = name, src = src, args = deepcopy({ ... }) } end
    S.TriggerEvent = function(name, ...) W.fired[#W.fired + 1] = { name = name, args = deepcopy({ ... }) } end
    S.GetCurrentResourceName = function() return 'orp-casino' end
    S.GetGameTimer = function() return 1000 end
    local function amountOf(n)
        n = tonumber(n)
        if not n or n ~= n or n <= 0 or n ~= math.floor(n) then return nil end
        return n
    end
    local core = {
        GetMoney = function(_, p, acc) local m = W.money[idOf(p)] return m and (m[acc] or 0) or nil end,
        AddMoney = function(_, p, acc, n)
            n = amountOf(n)
            local m = W.money[idOf(p)]
            if not n then return false, 'amount must be a whole number above 0' end
            if not m then return false, 'no character' end
            m[acc] = (m[acc] or 0) + n
            return true, m[acc]
        end,
        RemoveMoney = function(_, p, acc, n)
            n = amountOf(n)
            local m = W.money[idOf(p)]
            if not n then return false, 'amount must be a whole number above 0' end
            if not m or (m[acc] or 0) < n then return false, 'not enough money' end
            m[acc] = m[acc] - n
            return true, m[acc]
        end,
        GetCharacter = function(_, p)
            local id = idOf(p)
            return id and W.names[id] and { name = W.names[id] } or nil
        end,
        AddSocietyMoney = function(_, job, n) W.society[job] = (W.society[job] or 0) + n return true end,
    }
    S.exports = setmetatable({}, {
        __index = function(_, res)
            if res == 'orp-core' then return core end
            if res == 'orp-target' then return { OpenMenu = function(_, src, m) W.menus[#W.menus + 1] = { src = src, menu = m } return true end } end
            error('no running resource ' .. tostring(res))
        end,
        __call = function(_, name, fn) W.exports[name] = fn end,
    })
    local cfgEnv = {}
    local cf = assert(loadfile(dir .. '/config.default.lua'))
    setfenv(cf, cfgEnv); cf()
    if W.configure then W.configure(cfgEnv.Config) end
    S.Config = cfgEnv.Config
    for _, name in ipairs(SCRIPTS) do
        local f = assert(loadfile(dir .. '/server/' .. name .. '.lua'))
        setfenv(f, S); f()
    end
    -- dice and cards: scripted values first, else the highest one (a shuffle that leaves the cards in order)
    S.Casino.randInt = function(lo, hi) return table.remove(W.rolls, 1) or hi end
    S.Casino.randFloat = function() return table.remove(W.floats, 1) or 0.99 end
    W.S = S
    for _, fn in ipairs(W.events.onResourceStart or {}) do fn('orp-casino', W.booted) end
    W.booted = true
end

local function newWorld(configure)
    local W = { kvp = {}, players = {}, chars = {}, names = {}, money = {}, society = {}, inZone = {}, notes = {}, chat = {},
        sent = {}, fired = {}, exports = {}, menus = {}, rolls = {}, floats = {}, configure = configure }
    boot(W)
    function W.join(src, cid, name, cash, bank)
        W.players[src] = { source = src, name = name or ('P' .. src), position = { x = 0, y = 0, z = 0 } }
        W.chars[src] = cid
        W.names[cid] = name or ('P' .. src)
        W.money[cid] = W.money[cid] or { cash = cash or 0, bank = bank or 0 }
    end
    function W.leave(src)
        for _, fn in ipairs(W.events.playerDropped or {}) do fn(deepcopy(W.players[src]), 'Disconnected') end
        W.players[src], W.chars[src] = nil, nil
    end
    function W.switch(src, cid)
        local old = W.chars[src]
        W.chars[src] = cid
        W.names[cid] = W.names[cid] or ('Alt ' .. src)
        W.money[cid] = W.money[cid] or { cash = 0, bank = 0 }
        for _, fn in ipairs(W.events.playerCharacterChanged or {}) do fn(deepcopy(W.players[src]), cid, old) end
    end
    function W.ensure()
        for _, fn in ipairs(W.events.onResourceStop or {}) do fn('orp-casino') end
        boot(W)
    end
    function W.give(cid, n) W.kvp['orp_casino:chips:' .. cid] = n end
    function W.chips(cid) return W.kvp['orp_casino:chips:' .. cid] or 0 end
    function W.netAs(src, name, ...)
        W.S.source = src
        W.net[name](...)
        W.S.source = nil
    end
    function W.last(src, name)
        for i = #W.sent, 1, -1 do
            local m = W.sent[i]
            if m.src == src and m.name == name then return m.args[1], m end
        end
    end
    function W.open(src, tab) W.cmds.casino(src, { tab }) return W.last(src, 'orp-casino:open') end
    function W.act(src, game, sub, data)
        local before = #W.sent
        W.netAs(src, 'orp-casino:gameAction', game, sub, data)
        return #W.sent > before and W.last(src, 'orp-casino:result') or nil
    end
    function W.cashier(src, mode, amount, acct)
        local before = #W.sent
        W.netAs(src, 'orp-casino:cashier', mode, amount, acct)
        return #W.sent > before and W.last(src, 'orp-casino:result') or nil
    end
    function W.noted(src, pat, kind)
        for _, n in ipairs(W.notes) do
            if n.src == src and n.text:find(pat, 1, true) and (kind == nil or n.type == kind) then return true end
        end
        return false
    end
    return W
end

-- 1. the cashier: chips for cash or bank, and back
do
    local W = newWorld()
    W.join(1, '111', 'Alice Adams', 2000, 5000)
    W.open(1)
    local r = W.cashier(1, 'buy', 500, 'cash')
    check(r.ok and W.chips('111') == 500 and W.money['111'].cash == 1500 and r.balances.chips == 500, 'cashier: buys chips with cash')
    r = W.cashier(1, 'cashout', 200, 'bank')
    check(r.ok and W.chips('111') == 300 and W.money['111'].bank == 5200, 'cashier: cashes chips out to the bank')
    r = W.cashier(1, 'cashout', 301, 'cash')
    check(not r.ok and W.chips('111') == 300 and W.money['111'].cash == 1500, 'cashier: not more than the chips there are')
    r = W.cashier(1, 'buy', 1.9, 'cash')
    check(r.ok and W.chips('111') == 301 and W.money['111'].cash == 1499, 'cashier: a fraction counts as the whole chips below it')
end

-- 2. NaN and infinity from a modified client pass every range check unless they are refused first
do
    local W = newWorld()
    W.join(1, '111', 'Alice', 1000, 0)
    W.give('111', 1000)
    W.open(1)
    local nan = 0 / 0
    local cases = {
        { 'slots', 'spin', { bet = nan } },
        { 'slots', 'spin', { bet = 'NaN' } },
        { 'slots', 'spin', { bet = 'inf' } },
        { 'blackjack', 'deal', { bet = nan } },
        { 'poker', 'deal', { bet = 'nan' } },
        { 'vault', 'start', { bet = nan } },
        { 'craps', 'bet', { kind = 'field', amount = nan } },
        { 'roulette', 'spin', { bets = { { type = 'red', amount = nan } } } },
    }
    for _, c in ipairs(cases) do
        local r = W.act(1, c[1], c[2], c[3])
        check(r and r.ok == false and W.chips('111') == 1000, ('NaN: %s %s with %s is refused, the chips stay 1000'):format(c[1], c[2], tostring(c[3].bet or c[3].amount or 'nan')))
    end
    check(W.S.Casino.getJackpot() == 10000 and W.kvp['orp_casino:jackpot'] == 10000, 'NaN: the shared jackpot is still a number')
    local r = W.cashier(1, 'cashout', nan, 'cash')
    check(r and r.ok == false and W.chips('111') == 1000 and W.money['111'].cash == 1000, 'NaN: a cash-out of NaN chips is refused')
    r = W.cashier(1, 'buy', nan, 'cash')
    check(r and r.ok == false and W.chips('111') == 1000 and W.money['111'].cash == 1000, 'NaN: buying NaN chips is refused')
    check(not W.exports.AddChips(1, nan, 'test') and not W.exports.AddChips(1, math.huge, 'test') and W.chips('111') == 1000,
        'NaN: the AddChips export refuses NaN and infinity')
    check(not W.exports.RemoveChips(1, nan, 'test') and W.chips('111') == 1000, 'NaN: the RemoveChips export refuses NaN')
    W.netAs(1, 'orp-casino:gameAction', 'vault', 'start', { bet = 100 })
    local r2 = W.act(1, 'vault', 'pick', { dial = nan })
    check(r2 and r2.ok == false and r2.state.stage == 0, 'NaN: a vault dial of NaN is refused')
end

-- 3. a chip rate with a fraction: chips bought one at a time never cost less than they pay out together
do
    local W = newWorld(function(C) C.ChipRate = 2.5 end)
    W.join(1, '111', 'Alice', 100, 0)
    W.open(1)
    W.cashier(1, 'buy', 1, 'cash')
    W.cashier(1, 'buy', 1, 'cash')
    W.cashier(1, 'cashout', 2, 'cash')
    check(W.chips('111') == 0 and W.money['111'].cash <= 100, 'rate 2.5: two single chips cost at least what two pay out')
    local W2 = newWorld(function(C) C.ChipRate = 0.5 end)
    W2.join(1, '111', 'Alice', 100, 0)
    W2.open(1)
    W2.cashier(1, 'buy', 3, 'cash')
    W2.cashier(1, 'cashout', 2, 'cash')
    check(W2.money['111'].cash + W2.chips('111') * 0.5 <= 100, 'rate 0.5: no chip for free from buying 3 and cashing out 2')
end

-- 4. a character switch: rounds and free spins stay with the character who paid for them
do
    local W = newWorld()
    W.join(1, '111', 'Alice', 0, 0)
    W.give('111', 5000)
    W.open(1)
    W.act(1, 'craps', 'bet', { kind = 'field', amount = 1000 })
    W.act(1, 'vault', 'start', { bet = 200 })
    W.act(1, 'vault', 'pick', { dial = 1 })
    W.rolls = { 6, 6, 6 }
    W.act(1, 'slots', 'spin', { bet = 100 })
    local afterSpin = W.chips('111')
    check(W.last(1, 'orp-casino:result').state.freeSpins == 3, 'switch: three supply drops give three free spins')
    W.switch(1, '111#2')
    W.give('111#2', 500)
    W.act(1, 'craps', 'clear')
    W.act(1, 'vault', 'cashout')
    check(W.chips('111#2') == 500, 'switch: the second character cannot take the first one\'s bets or vault haul')
    local r = W.act(1, 'slots', 'spin', { bet = 10 })
    check(r.state.usedFreeSpin == false and r.state.freeSpins == 0, 'switch: the first character\'s free spins do not move along')
    W.switch(1, '111')
    W.act(1, 'craps', 'clear')
    check(W.chips('111') == afterSpin + 1000, 'switch: back on the first character the field bet can be taken down')
    r = W.act(1, 'vault', 'cashout')
    check(r.ok and W.chips('111') == afterSpin + 1000 + 270, 'switch: and the vault run cashes out for 1.35x')
    r = W.act(1, 'slots', 'spin', {})
    check(r.state.usedFreeSpin == true and r.state.freeSpins == 2, 'switch: the free spins are still there')
end

-- 5. leaving mid-round: the round waits for the character; an ensure meanwhile gives the stake back
do
    local W = newWorld()
    W.join(1, '111', 'Alice', 0, 0)
    W.give('111', 1000)
    W.open(1, 'blackjack')
    W.act(1, 'blackjack', 'deal', { bet = 100 })            -- cards in order: 20 against the dealer's 20
    check(W.chips('111') == 900, 'leave: the bet is taken')
    W.leave(1)
    W.join(1, '111', 'Alice')
    local p = W.open(1, 'blackjack')
    check(p.games.blackjack.phase == 'player', 'leave: back in town the hand is still open')
    local r = W.act(1, 'blackjack', 'stand')
    check(r.ok and W.chips('111') == 1000, 'leave: and is played out (a push: the bet comes back)')

    W.rolls = { 6, 6, 6 }
    W.act(1, 'slots', 'spin', { bet = 100 })
    W.act(1, 'vault', 'start', { bet = 100 })
    W.act(1, 'vault', 'pick', { dial = 2 })
    local before = W.chips('111')
    W.leave(1)
    W.ensure()
    check(W.chips('111') == before + 135, 'leave: an ensure while away pays out the vault haul to the character')
    W.join(1, '111', 'Alice')
    p = W.open(1, 'slots')
    check(p.games.slots.freeSpins == 3 and p.games.vault.phase ~= 'cracking', 'leave: the free spins are kept, the vault run is closed')
end

-- 6. an ensure with players at the tables: open stakes come back once, free spins and the jackpot stay
do
    local W = newWorld()
    W.join(1, '111', 'Alice', 0, 0)
    W.give('111', 1000)
    W.open(1)
    W.act(1, 'poker', 'deal', { bet = 50 })
    W.act(1, 'craps', 'bet', { kind = 'pass', amount = 100 })
    W.rolls = { 6, 6, 6 }
    W.act(1, 'slots', 'spin', { bet = 100 })
    local jp = W.S.Casino.getJackpot()
    local before = W.chips('111')
    W.ensure()
    check(W.chips('111') == before + 150 and W.noted(1, '150 chips from your open round', 'info'), 'ensure: poker and craps stakes come back, told')
    local p = W.open(1)
    check(p.games.slots.freeSpins == 3 and p.games.poker.phase ~= 'draw' and W.S.Casino.getJackpot() == jp, 'ensure: free spins and the jackpot kept')
    W.ensure()
    check(W.chips('111') == before + 150, 'ensure: a second ensure pays nothing twice')
end

-- 7. craps: a come point made before the shooter's point is decided on the next come-out rolls too
do
    local W = newWorld()
    W.join(1, '111', 'Alice', 0, 0)
    W.give('111', 1000)
    W.open(1, 'craps')
    W.act(1, 'craps', 'bet', { kind = 'pass', amount = 100 })
    W.rolls = { 3, 3 } W.act(1, 'craps', 'roll')               -- point 6
    W.act(1, 'craps', 'bet', { kind = 'come', amount = 100 })
    W.rolls = { 4, 4 } W.act(1, 'craps', 'roll')               -- the come bet moves to 8
    W.rolls = { 2, 4 } local r = W.act(1, 'craps', 'roll')     -- point made: pass wins
    check(r.state.point == nil and W.chips('111') == 1000 and r.state.totalBet == 100, 'craps: point made, the come point on 8 stays')
    W.rolls = { 5, 3 } r = W.act(1, 'craps', 'roll')           -- come-out roll of 8
    check(W.chips('111') == 1200 and r.state.totalBet == 0, 'craps: an 8 on the come-out pays the come point on 8')
    W.act(1, 'craps', 'bet', { kind = 'pass', amount = 100 })
    W.rolls = { 2, 2 } W.act(1, 'craps', 'roll')               -- point 4
    W.act(1, 'craps', 'bet', { kind = 'come', amount = 100 })
    W.rolls = { 4, 5 } W.act(1, 'craps', 'roll')               -- come to 9
    W.rolls = { 1, 3 } W.act(1, 'craps', 'roll')               -- point 4 made
    W.rolls = { 3, 4 } r = W.act(1, 'craps', 'roll')           -- a 7 on the come-out
    check(r.state.totalBet == 0 and W.chips('111') == 1200, 'craps: a 7 on the come-out takes the come point (nothing stays on the table)')
end

-- 8. the house cut for the society: only from bets that were decided, not from bets taken back down
do
    local W = newWorld(function(C) C.Limits.SocietyJob = 'casino' C.Limits.SocietyCutPercent = 10 end)
    W.join(1, '111', 'Alice', 0, 0)
    W.give('111', 5000)
    W.open(1, 'craps')
    for _ = 1, 3 do
        W.act(1, 'craps', 'bet', { kind = 'field', amount = 1000 })
        W.act(1, 'craps', 'clear')
    end
    check((W.society.casino or 0) == 0 and W.chips('111') == 5000, 'society: craps bets taken back down pay no cut')
    W.act(1, 'craps', 'bet', { kind = 'field', amount = 1000 })
    W.rolls = { 3, 4 } W.act(1, 'craps', 'roll')
    check(W.society.casino == 100, 'society: a decided craps bet pays the cut')
    W.act(1, 'slots', 'spin', { bet = 100 })
    check(W.society.casino == 110, 'society: a slots spin pays it at once')
end

-- 9. roulette: bets on one spot count together against the bet limit; the other players see the new number
do
    local W = newWorld()
    W.join(1, '111', 'Alice', 0, 0)
    W.join(2, '222', 'Bob', 0, 0)
    W.give('111', 10000)
    W.open(1, 'roulette')
    W.open(2, 'roulette')
    local r = W.act(1, 'roulette', 'spin', { bets = { { type = 'straight', value = 17, amount = 2500 }, { type = 'straight', value = 17, amount = 2500 } } })
    check(r.ok == false and W.chips('111') == 10000, 'roulette: two bets of 2500 on 17 are one bet of 5000 (above 2500)')
    r = W.act(1, 'roulette', 'spin', { bets = { { type = 'split', numbers = { 17, 20 }, amount = 2000 }, { type = 'split', numbers = { 20, 17 }, amount = 1000 } } })
    check(r.ok == false and W.chips('111') == 10000, 'roulette: a split counts the same both ways round')
    W.rolls = { 17 }
    r = W.act(1, 'roulette', 'spin', { bets = { { type = 'straight', value = 17, amount = 100 }, { type = 'red', amount = 100 } } })
    check(r.ok and r.state.number == 17 and W.chips('111') == 10000 - 200 + 3600, 'roulette: 17 pays the straight 36x, red loses (17 is black)')
    local h = W.last(2, 'orp-casino:roulette')
    check(h and h[1] and h[1].number == 17, 'roulette: the other player at the table gets the new number at once')
    check(W.last(1, 'orp-casino:roulette') == nil, 'roulette: the player who spun gets it with the result, after the wheel stops')
end

-- 10. CommandRequireLocation: every way in checks it; actions need the screen the server opened
do
    local W = newWorld(function(C) C.CommandRequireLocation = true end)
    W.join(1, '111', 'Alice', 0, 0)
    W.give('111', 1000)
    W.cmds.casino(1, { 'slots' })
    check(W.last(1, 'orp-casino:open') == nil and W.noted(1, 'You must be at', 'error'), 'location: /casino away from the casino is refused')
    W.netAs(1, 'orp-casino:targetOpen', 'slots')
    check(W.last(1, 'orp-casino:open') == nil, 'location: a Left Alt option away from the casino does not open it')
    local r = W.act(1, 'slots', 'spin', { bet = 10 })
    check(r and r.ok == false and W.chips('111') == 1000, 'location: no spin without the casino screen open')
    r = W.cashier(1, 'cashout', 100, 'cash')
    check(r and r.ok == false and W.chips('111') == 1000, 'location: no cashier without the casino screen open')
    W.inZone[1] = 'navezgane_casino'
    W.netAs(1, 'orp-casino:targetOpen', 'slots')
    check(W.last(1, 'orp-casino:open') ~= nil, 'location: at the casino it opens')
    r = W.act(1, 'slots', 'spin', { bet = 10 })
    check(r.ok and W.chips('111') ~= 1000, 'location: and the games play')
    W.netAs(1, 'orp-casino:close')
    r = W.act(1, 'slots', 'spin', { bet = 10 })
    check(r.ok == false, 'location: closed again, no more spins')
end

-- 11. games: blackjack natural, the vault, poker (cards in order: a royal flush) and the jackpot over a restart
do
    local W = newWorld()
    W.join(1, '111', 'Alice', 0, 0)
    W.give('111', 10000)
    W.open(1)
    local r = W.act(1, 'poker', 'deal', { bet = 25 })
    r = W.act(1, 'poker', 'draw', { holds = { true, true, true, true, true } })
    check(r.ok and r.state.rank == 'royal_flush' and W.chips('111') == 10000 - 25 + 6250, 'poker: a royal flush pays 250x')
    r = W.act(1, 'vault', 'start', { bet = 100 })
    W.floats = { 0.1 }
    r = W.act(1, 'vault', 'pick', { dial = 3 })
    check(r.ok and r.state.tripped and W.chips('111') == 10000 - 25 + 6250 - 100, 'vault: the alarm takes the stake')
    W.act(1, 'slots', 'spin', { bet = 1000 })
    local jp = W.S.Casino.getJackpot()
    check(jp == 10000 + 40 + 3, 'jackpot: 4% of a slots bet and 3% of a vault stake go in')
    W.ensure()
    check(W.S.Casino.getJackpot() == jp, 'jackpot: kept over an ensure')
end

-- 12. a deleted character: chips, open rounds and free spins go with it (a new character in that slot starts empty)
do
    local W = newWorld()
    W.join(1, '111', 'Alice', 0, 0)
    W.give('111#2', 1000)
    W.switch(1, '111#2')
    W.open(1)
    W.act(1, 'craps', 'bet', { kind = 'pass', amount = 100 })
    W.rolls = { 6, 6, 6 }
    W.act(1, 'slots', 'spin', { bet = 100 })
    W.switch(1, '111')
    for _, fn in ipairs(W.events['orp:characterDeleted'] or {}) do fn('111#2') end
    W.ensure()
    W.switch(1, '111#2')
    local p = W.open(1)
    check(W.chips('111#2') == 0 and p.games.slots.freeSpins == 0 and p.games.craps.totalBet == 0, 'deleted: nothing comes back to the slot')
end

print(('%d passed, %d failed'):format(passes, failures))
os.exit(failures == 0 and 0 or 1)
