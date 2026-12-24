-- Runs orp-trader's server script against stub natives and a fake orp-core: buying, selling, prices, robberies.
-- usage: luajit tests/stub_run.lua <path to resources/[orp]/orp-trader>   (LuaJIT or Lua 5.1: uses setfenv)
local dir = assert(arg[1], 'usage: luajit tests/stub_run.lua <orp-trader folder>')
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

local NOW = 1767787200   -- a fixed day, so the daily deal does not change under the tests

-- store: the resource's KVP of an earlier run (an ensure); before(W) runs before onResourceStart
local function newWorld(store, before)
    local W = { kvp = store or {}, pdata = {}, players = {}, chars = {}, money = {}, jobs = {}, onDuty = {}, licences = {},
        items = {}, unknown = {}, inZone = {}, notes = {}, chat = {}, cmds = {}, events = {}, exports = {}, pendingTakes = {},
        timers = {}, calls = {}, menus = {}, fired = {}, now = NOW }
    local S = { pairs = pairs, ipairs = ipairs, next = next, type = type, tostring = tostring, tonumber = tonumber, string = string,
        table = table, pcall = pcall, error = error, print = function() end, select = select, rawget = rawget }
    S.math = setmetatable({ random = function(a) return a end }, { __index = math })
    S.os = setmetatable({ time = function() return W.now end, date = function(f, t) return os.date(f, t or W.now) end }, { __index = os })
    S._G = S
    local function idOf(p) if type(p) == 'number' then return W.chars[p] end return p end
    S.GetResourceKvp = function(k) return deepcopy(W.kvp[k]) end
    S.SetResourceKvp = function(k, v) W.kvp[k] = deepcopy(v) end
    S.DeleteResourceKvp = function(k) W.kvp[k] = nil end
    S.UpdateResourceKvp = function(k, fn) W.kvp[k] = deepcopy(fn(deepcopy(W.kvp[k]))) return deepcopy(W.kvp[k]) end
    S.GetResourceKvpKeys = function(prefix)
        local t = {}
        for k in pairs(W.kvp) do if k:sub(1, #prefix) == prefix then t[#t + 1] = k end end
        return t
    end
    S.GetPlayerData = function(p, k) local id = assert(idOf(p), 'no such player') return deepcopy((W.pdata[id] or {})[k]) end
    S.UpdatePlayerData = function(p, k, fn)
        local id = assert(idOf(p), 'no such player')
        W.pdata[id] = W.pdata[id] or {}
        W.pdata[id][k] = deepcopy(fn(deepcopy(W.pdata[id][k])))
        return deepcopy(W.pdata[id][k])
    end
    S.DeletePlayerData = function(p, k) local id = idOf(p) if W.pdata[id] then W.pdata[id][k] = nil end end
    S.GetPlayerCharacterId = function(src) return W.players[src] and W.chars[src] or nil end
    S.GetPlayerSteamId = function(src) return W.players[src] and ('Steam_' .. W.chars[src]:gsub('#.*$', '')) or nil end
    S.GetPlayerName = function(src) return W.players[src] and W.players[src].name or nil end
    S.GetPlayer = function(src) local p = W.players[src] return p and deepcopy(p) or nil end
    S.IsPlayerInZone = function(src, zone) return W.players[src] ~= nil and W.inZone[src] == zone end
    S.AddZone = function() end
    S.Notify = function(src, text, opts) W.notes[#W.notes + 1] = { src = src, text = text, type = opts and opts.type } end
    S.SendChatMessage = function(src, text) W.chat[#W.chat + 1] = { src = src, text = text } end
    S.RegisterCommand = function(name, fn) W.cmds[name] = fn end
    S.AddEventHandler = function(name, fn) W.events[name] = W.events[name] or {}; table.insert(W.events[name], fn) end
    S.TriggerEvent = function(name, ...) W.fired[#W.fired + 1] = { name = name, args = { ... } } end
    S.SetTimeout = function(_, fn) W.timers[#W.timers + 1] = fn return #W.timers end
    S.GetCurrentResourceName = function() return 'orp-trader' end
    -- items as the game has them: GiveItem 1..10000, TakeItem a whole number and a known item, else a Lua error
    S.GiveItem = function(src, item, count)
        if W.unknown[item] then return false, "unknown item '" .. item .. "'" end
        assert(type(count) == 'number' and count >= 1 and count <= 10000 and count == math.floor(count), 'GiveItem: count 1..10000')
        W.items[src] = W.items[src] or {}
        W.items[src][item] = (W.items[src][item] or 0) + count
        return true
    end
    S.TakeItem = function(src, item, count, cb)
        if W.unknown[item] then error("unknown item '" .. item .. "'") end
        if type(count) ~= 'number' or count < 1 or count > 1000000 or count ~= math.floor(count) then error('TakeItem: count must be a whole number') end
        -- the game answers later: the test decides when (W.flush, or by hand)
        W.pendingTakes[#W.pendingTakes + 1] = { src = src, item = item, count = count, cb = cb }
    end
    S.GetItemCount = function(src, item, cb)
        if W.unknown[item] then error("unknown item '" .. item .. "'") end
        cb((W.items[src] or {})[item] or 0, 'game')
    end
    S.GetInventory = function(src, cb)
        local list = {}
        for name, n in pairs(W.items[src] or {}) do if n > 0 then list[#list + 1] = { name = name, count = n, quality = 1 } end end
        cb(list, 'game')
    end
    local function amountOf(n)
        n = tonumber(n)
        if not n or n ~= n or n <= 0 or n ~= math.floor(n) then return nil end
        return n
    end
    local core = {
        GetOnlinePlayers = function() local t = {} for src, id in pairs(W.chars) do if W.players[src] then t[#t + 1] = { source = src, id = id } end end return t end,
        GetCharacter = function(_, p) local id = idOf(p) return id and W.money[id] and { name = 'Char ' .. id } or nil end,
        GetMoney = function(_, p, acc) local m = W.money[idOf(p)] return m and (m[acc or 'cash'] or 0) or nil end,
        AddMoney = function(_, p, acc, n)
            local id, a = idOf(p), amountOf(n)
            if not a then return false, 'amount must be a whole number above 0' end
            if not id or not W.money[id] then return false, 'unknown player' end
            W.money[id][acc] = (W.money[id][acc] or 0) + a
            return true, W.money[id][acc]
        end,
        RemoveMoney = function(_, p, acc, n)
            local id, a = idOf(p), amountOf(n)
            if not a then return false, 'amount must be a whole number above 0' end
            if not id or not W.money[id] then return false, 'unknown player' end
            if (W.money[id][acc] or 0) < a then return false, 'not enough money' end
            W.money[id][acc] = W.money[id][acc] - a
            return true, W.money[id][acc]
        end,
        GetJob = function(_, p) local j = W.jobs[idOf(p)] or 'unemployed' return { name = j, label = j } end,
        IsOnDuty = function(_, p) return W.onDuty[idOf(p)] == true end,
        HasLicense = function(_, p, kind) return (W.licences[idOf(p)] or {})[kind] == true end,
        GetPlayersOnDuty = function(_, job)
            local t = {}
            for src, id in pairs(W.chars) do if W.players[src] and W.jobs[id] == job and W.onDuty[id] then t[#t + 1] = src end end
            return t
        end,
    }
    local dispatch = { AddCall = function(_, ...) W.calls[#W.calls + 1] = { ... } return #W.calls end }
    S.exports = setmetatable({}, {
        __index = function(_, res)
            if res == 'orp-core' then return core end
            if res == 'orp-dispatch' then return dispatch end
            if res == 'orp-target' and W.target then return W.target end
            error('no running resource ' .. tostring(res))
        end,
        __call = function(_, name, fn) W.exports[name] = fn end,
    })
    local cfgEnv = {}
    local cf = assert(loadfile(dir .. '/config.default.lua'))
    setfenv(cf, cfgEnv); cf()
    cfgEnv.Config.DealPercent = 0
    S.Config = cfgEnv.Config
    local f = assert(loadfile(dir .. '/server/main.lua'))
    setfenv(f, S); f()

    function W.join(src, id, money, job)
        W.players[src] = { source = src, name = 'P' .. src, position = { x = 0, y = 0, z = 0 } }
        W.chars[src] = id
        W.money[id] = { cash = money and money.cash or 0, bank = money and money.bank or 0, black = money and money.black or 0 }
        W.jobs[id] = job
    end
    function W.leave(src)
        local p = W.players[src]
        W.players[src] = nil
        for _, fn in ipairs(W.events.playerDropped or {}) do fn(p, 'disconnect') end
    end
    function W.cmd(src, name, ...) W.cmds[name](src, { ... }) end
    -- the game answers every TakeItem that is waiting
    function W.flush()
        while #W.pendingTakes > 0 do
            local t = table.remove(W.pendingTakes, 1)
            local have = (W.items[t.src] or {})[t.item] or 0
            if not W.players[t.src] then t.cb(false, 'the player left')
            elseif have < t.count then t.cb(false, 'not enough ' .. t.item)
            else W.items[t.src][t.item] = have - t.count; t.cb(true, t.count) end
        end
    end
    function W.sell(src, item, count) W.cmd(src, 'sell', item, count) W.flush() end
    -- runs the timers that are due, n rounds (one round = every timer set until now, 5 s for a robbery)
    function W.tick(n)
        for _ = 1, n or 1 do
            local due = W.timers
            W.timers = {}
            W.now = W.now + 5
            for _, fn in ipairs(due) do fn() end
        end
    end
    function W.has(src, item) return ((W.items[src] or {})[item] or 0) end
    function W.noted(src, pat, kind)
        for _, n in ipairs(W.notes) do
            if n.src == src and n.text:find(pat, 1, true) and (kind == nil or n.type == kind) then return true end
        end
        return false
    end
    if before then before(W) end
    for _, fn in ipairs(W.events.onResourceStart or {}) do fn('orp-trader', store ~= nil) end
    W.S = S
    return W
end

-- 1. buying: the price of a full shelf, the money taken, the goods given, the stock down
do
    local W = newWorld()
    W.join(1, '111', { cash = 1000 })
    W.inZone[1] = 'shop_trader_bob'
    W.cmd(1, 'buy', '1', '1')                              -- Bob's first item: the fire axe, 450, full shelf 5
    check(W.money['111'].cash == 595 and W.has(1, 'meleeToolAxeT1IronFireaxe') == 1, 'buy: a full shelf costs PriceAtFull x the price')
    check(W.noted(1, 'Bought meleeToolAxeT1IronFireaxe x1 for $405 (cash)', 'success'), 'buy: told as a notification')
    check(W.exports.GetStock('trader_bob').meleeToolAxeT1IronFireaxe == 4, 'buy: the stock goes down')
    W.cmd(1, 'buy', '1', '9')
    check(W.noted(1, 'only 4 in stock', 'error') and W.money['111'].cash == 595, 'buy: not more than the stock')
end

-- 2. a legal shop takes cash or bank, never black money (the black market only takes black money)
do
    local W = newWorld()
    W.join(1, '111', { black = 5000 })
    W.inZone[1] = 'shop_trader_bob'
    W.cmd(1, 'buy', '1', '1', 'black')
    check(W.money['111'].black == 5000 and W.has(1, 'meleeToolAxeT1IronFireaxe') == 0, 'buy: a legal shop does not take black money')
    check(W.noted(1, 'Not bought', 'error'), 'buy: refused with a reason')
    W.inZone[1] = 'shop_blackmarket'
    W.cmd(1, 'buy', 'drugSteroids', '1', 'cash')
    check(W.money['111'].black < 5000 and W.has(1, 'drugSteroids') == 1, 'buy: the black market takes black money')
end

-- 3. a big purchase or sale moves the price piece by piece: buying a shelf empty and selling it back makes no money
do
    local W = newWorld()
    W.join(1, '111', { cash = 100000 }, 'police')
    W.onDuty['111'] = true                                   -- police -20% at Liberty Arms
    W.licences['111'] = { weapon = true }
    W.items[1] = { gunHandgunT1Pistol = 3 }
    W.inZone[1] = 'shop_store_guns'
    W.sell(1, 'gunHandgunT1Pistol', '3')                     -- the shelf of 3 goes to 6, above full
    local before = W.money['111'].cash
    for _ = 1, 3 do
        W.cmd(1, 'buy', 'gunHandgunT1Pistol', '6')
        W.sell(1, 'gunHandgunT1Pistol', '6')
    end
    check(W.has(1, 'gunHandgunT1Pistol') == 0 and W.money['111'].cash < before, 'prices: buying the shelf empty and selling it back costs money')
    local W2 = newWorld()
    W2.join(1, '111', { cash = 1000 })
    W2.inZone[1] = 'shop_trader_bob'
    W2.cmd(1, 'buy', '1', '2')                               -- 405 at a full shelf of 5, then 450 at 4 of 5
    check(W2.money['111'].cash == 1000 - 405 - 450, 'prices: the second piece costs what the shelf asks after the first')
    W2.exports.ChangeStock('trader_bob', 'resourceWood', -500)  -- 1500 of 2000: wood (3) fetches $1 a piece up to 1790
    W2.items[1] = { resourceWood = 2000 }
    W2.sell(1, 'resourceWood', '2000')
    check(W2.has(1, 'resourceWood') == 1709 and W2.money['111'].cash == 145 + 291, 'prices: a sale stops where a piece would fetch nothing')
end

-- 4. selling: the job buyers pay into the bank up to the daily cap; a second press waits for the first
do
    local W = newWorld()
    W.join(1, '111', {}, 'lumberjack')
    W.items[1] = { resourceWood = 9000 }
    W.inZone[1] = 'shop_lumberyard'
    W.cmd(1, 'sell', 'resourceWood', '2000')
    W.cmd(1, 'sell', 'resourceWood', '2000')
    check(W.noted(1, 'Sale already in progress', 'error') and #W.pendingTakes == 1, 'sell: a second press waits for the first')
    W.flush()
    check(W.money['111'].bank == 2000 and W.noted(1, 'Sold resourceWood x2000 for $2000 (bank)', 'success'), 'sell: a job buyer pays into the bank')
    for _ = 1, 3 do W.sell(1, 'resourceWood', '2000') end
    check(W.money['111'].bank == 5000 and W.has(1, 'resourceWood') == 4000, 'sell: the daily cap stops at BuyerDailyCap')
    check(W.noted(1, 'you sold the most for today', 'error'), 'sell: the cap is told')
    W.join(2, '222', {}, 'farmer')
    W.items[2] = { resourceWood = 10 }
    W.inZone[2] = 'shop_lumberyard'
    W.sell(2, 'resourceWood', '10')
    check(W.money['222'].bank == 0 and W.has(2, 'resourceWood') == 10, 'sell: a buyer only buys from its job')
end

-- 5. counts that are not a whole number, zero, negative, NaN or huge
do
    local W = newWorld()
    W.join(1, '111', { cash = 100000 })
    W.items[1] = { foodCanChili = 60 }
    W.inZone[1] = 'shop_trader_bob'
    for _, c in ipairs({ '1.5', '-3', '0', 'nan', 'inf', '1e400', '501' }) do W.cmd(1, 'buy', 'foodCanChili', c) end
    check(W.money['111'].cash == 100000 and W.has(1, 'foodCanChili') == 60, 'buy: fractions, zero, negative, NaN and huge counts are refused')
    for _, c in ipairs({ '1.5', '-3', '0', 'nan' }) do W.sell(1, 'foodCanChili', c) end
    check(W.money['111'].cash == 100000 and W.has(1, 'foodCanChili') == 60, 'sell: fractions, zero, negative and NaN are refused')
    W.sell(1, 'foodCanChili', 'inf')
    check(W.has(1, 'foodCanChili') == 35 and W.money['111'].cash > 100000, 'sell: a huge count sells what the shelf takes (25 of a full 25, up to 2x)')
    W.sell(1, 'foodCanChili', 'all')
    check(W.noted(1, 'the shop has enough of that', 'error') and W.has(1, 'foodCanChili') == 35, 'sell: a full shelf takes no more')
end

-- 6. an item name the game does not know (a catalog from another game version) does not block the next sale
do
    local W = newWorld()
    W.join(1, '111', {})
    W.unknown.foodCanChili = true
    W.items[1] = { foodCanBeef = 2 }
    W.inZone[1] = 'shop_trader_bob'
    pcall(W.cmd, 1, 'sell', 'foodCanChili', '1')
    pcall(W.cmd, 1, 'sell', 'foodCanChili', 'all')
    W.flush()
    W.sell(1, 'foodCanBeef', '1')
    check(W.money['111'].cash > 0 and W.has(1, 'foodCanBeef') == 1, 'sell: a failed sale of an unknown item does not leave the sale locked')
    check(W.noted(1, 'Not sold', 'error'), 'sell: the unknown item is told')
end

-- 7. the game answers TakeItem just as the seller leaves: the money still reaches the character that sold
do
    local W = newWorld()
    W.join(1, '111', {})
    W.items[1] = { foodCanBeef = 5 }
    W.inZone[1] = 'shop_trader_bob'
    W.cmd(1, 'sell', 'foodCanBeef', '5')
    local take = table.remove(W.pendingTakes, 1)
    W.items[1].foodCanBeef = 0                               -- the game took them ...
    W.players[1] = nil                                       -- ... and the player was gone when the answer came
    pcall(take.cb, true, 5)
    check(W.money['111'].cash > 0, 'sell: the payout reaches the character that sold, also when the answer comes after leaving')
    W.join(2, '222', {}, 'lumberjack')
    W.items[2] = { resourceWood = 100 }
    W.inZone[2] = 'shop_lumberyard'
    W.cmd(2, 'sell', 'resourceWood', '100')
    take = table.remove(W.pendingTakes, 1)
    W.items[2].resourceWood = 0
    W.players[2] = nil
    pcall(take.cb, true, 100)
    check(W.money['222'].bank == 100, 'sell: the same for a job buyer (bank and daily cap)')
end

-- 8. a robbery: the alarm, the take once, and an ensure in the middle does not pay twice
do
    local W = newWorld()
    W.join(1, '111', {}); W.join(2, '222', {}, 'police'); W.join(3, '333', {}, 'police')
    W.onDuty['222'], W.onDuty['333'] = true, true
    W.inZone[1] = 'shop_store_bakery'
    W.cmd(1, 'robstore')
    check(#W.calls == 1 and W.noted(1, 'Robbing Station Street Bakery', 'error'), 'robbery: started, the police get an alarm')
    W.cmd(1, 'robstore')
    check(W.noted(1, 'already being robbed', 'error'), 'robbery: one at a time per store')
    W.tick(10)
    -- ensure: the resource starts again with its KVP, the robber still inside
    local W2 = newWorld(W.kvp, function(W2)
        W2.now = W.now
        W2.join(1, '111', {}); W2.join(2, '222', {}, 'police'); W2.join(3, '333', {}, 'police')
        W2.onDuty['222'], W2.onDuty['333'] = true, true
        W2.inZone[1] = 'shop_store_bakery'
    end)
    W2.tick(20)
    check(W2.money['111'].black == 800 and W2.noted(1, 'You got black $800', 'success'), 'robbery: goes on after an ensure and pays')
    W2.tick(20)
    check(W2.money['111'].black == 800 and W2.kvp['robbery:store_bakery'] == nil, 'robbery: pays once')
    W2.cmd(1, 'robstore')
    check(W2.noted(1, 'robbed not long ago', 'error'), 'robbery: the cooldown survives the ensure')
end

-- 9. leaving the store fails the robbery
do
    local W = newWorld()
    W.join(1, '111', {}); W.join(2, '222', {}, 'police'); W.join(3, '333', {}, 'police')
    W.onDuty['222'], W.onDuty['333'] = true, true
    W.inZone[1] = 'shop_store_bakery'
    W.cmd(1, 'robstore')
    W.tick(2)
    W.inZone[1] = nil
    W.tick(30)
    check(W.money['111'].black == 0 and W.noted(1, 'You left: the robbery failed.', 'error'), 'robbery: leaving fails it')
end

print(('%d passed, %d failed'):format(passes, failures))
os.exit(failures == 0 and 0 or 1)
