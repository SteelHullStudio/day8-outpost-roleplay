-- Runs orp-inventory's server script against stub natives: stashes, giving, the loot window's guards.
-- usage: luajit tests/stub_run.lua <path to resources/[orp]/orp-inventory>   (LuaJIT or Lua 5.1: uses setfenv)
local dir = assert(arg[1], 'usage: luajit tests/stub_run.lua <orp-inventory folder>')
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

-- json: a string token per encoded value is enough to check what is kept over a restart
local blobs, nextBlob = {}, 0
local json = {
    encode = function(v) nextBlob = nextBlob + 1; local k = 'json#' .. nextBlob; blobs[k] = deepcopy(v); return k end,
    decode = function(s) return deepcopy(blobs[s]) end,
}

local telling = false -- a Day8Core whose TakeItem tells what it took, with wear
local function newWorld(store)
    local W = { kvp = store or {}, players = {}, bags = {}, notes = {}, sent = {}, handlers = {}, events = {}, exports = {}, given = {} }
    local S = { pairs = pairs, ipairs = ipairs, next = next, type = type, tostring = tostring, tonumber = tonumber, math = math,
        string = string, table = table, os = os, pcall = pcall, error = error, print = function() end, select = select, rawget = rawget }
    S._G = S
    S.json = json
    S.GetResourceKvp = function(k) return deepcopy(W.kvp[k]) end
    S.SetResourceKvp = function(k, v) W.kvp[k] = deepcopy(v) end
    S.GetPlayers = function() local t = {} for s in pairs(W.players) do t[#t + 1] = s end table.sort(t) return t end
    S.GetPlayer = function(src) local p = W.players[src] return p and deepcopy(p) or nil end
    S.GetPlayerName = function(src) return W.players[src] and W.players[src].name end
    S.IsPlayerDowned = function(src) return W.players[src] and W.players[src].downed == true end
    S.Notify = function(src, text, opts) W.notes[#W.notes + 1] = { src = src, text = text, type = opts and opts.type } end
    S.TriggerClientEvent = function(name, src, ...) W.sent[#W.sent + 1] = { name = name, src = src, args = { ... } } end
    S.RegisterNetEvent = function(name, fn) W.handlers[name] = fn end
    S.AddEventHandler = function(name, fn) W.events[name] = W.events[name] or {}; table.insert(W.events[name], fn) end
    -- the bag: a list of stacks; TakeItem takes from the first stacks of that name, as the game does
    S.GetInventory = function(src, cb) cb(deepcopy(W.bags[src] or {}), 'game') end
    S.TakeItem = function(src, name, count, cb)
        if name == 'notAnItem' then error('TakeItem: unknown item') end
        if count < 1 or count > 1000000 or count ~= math.floor(count) then error('TakeItem: count must be a whole number from 1 to 1000000') end
        local bag, have = W.bags[src] or {}, 0
        for _, it in ipairs(bag) do if it.name:lower() == name:lower() and not it.mods then have = have + it.count end end
        if have < count then return cb(false, 'not enough ' .. name) end
        local left, items = count, {}
        for i = 1, #bag do
            local it = bag[i]
            if left > 0 and it.name:lower() == name:lower() and not it.mods then
                local t = math.min(left, it.count)
                it.count = it.count - t
                left = left - t
                if t > 0 then items[#items + 1] = { name = it.name, count = t, quality = it.quality, durability = it.durability, maxDurability = it.maxDurability } end
            end
        end
        for i = #bag, 1, -1 do if bag[i].count <= 0 then table.remove(bag, i) end end
        if telling then cb(true, count, items) else cb(true, count) end
    end
    S.GiveItem = function(src, name, count, quality, wear)
        count = count or 1
        if count < 1 or count > 10000 then return false, 'count must be 1..10000' end
        if not W.players[src] then return false, 'no such player' end
        quality = math.max(1, math.min(6, quality or 1))
        W.bags[src] = W.bags[src] or {}
        table.insert(W.bags[src], { name = name, count = count, quality = quality, durability = wear and wear.durability, maxDurability = wear and wear.maxDurability })
        W.given[#W.given + 1] = { src = src, name = name, count = count, quality = quality }
        return true
    end
    local core = { DbReady = function() return false end, GetJob = function() return { name = 'unemployed' } end, IsOnDuty = function() return false end }
    S.exports = setmetatable({}, {
        __index = function(_, res)
            if res == 'orp-core' then return core end
            if res == 'orp-identity' then return { HasChosen = function() return true end } end
            error('no running resource ' .. tostring(res))
        end,
        __call = function(_, name, fn) W.exports[name] = fn end,
    })
    local cfgEnv = {}
    local cf = assert(loadfile(dir .. '/config.default.lua'))
    setfenv(cf, cfgEnv); cf()
    S.Config = cfgEnv.Config
    local f = assert(loadfile(dir .. '/server/main.lua'))
    setfenv(f, S); f()

    function W.join(src, name, pos) W.players[src] = { source = src, name = name, entityId = 100 + src, position = pos or { x = 0, y = 0, z = 0 } } end
    function W.move(src, pos) W.players[src].position = pos end
    function W.fire(src, name, ...) S.source = src; W.handlers[name](...) end
    function W.noted(src, pat)
        for _, n in ipairs(W.notes) do if n.src == src and n.text:find(pat, 1, true) then return true end end
        return false
    end
    function W.lastSent(src, name)
        for i = #W.sent, 1, -1 do
            local e = W.sent[i]
            if e.name == name and e.src == src then return e.args[1], i end
        end
    end
    function W.count(src, name, q)
        local n = 0
        for _, it in ipairs(W.bags[src] or {}) do if it.name == name and (q == nil or it.quality == q) then n = n + it.count end end
        return n
    end
    return W
end

local function slots(st)
    local out = {}
    for k, v in pairs(st.items) do out[#out + 1] = { slot = tonumber(k), name = v.name, count = v.count, quality = v.quality } end
    table.sort(out, function(a, b) return a.slot < b.slot end)
    return out
end

-- 1. a weapon keeps its quality in a stash; stackable items stack; a stash is kept over a restart
do
    local W = newWorld()
    W.join(1, 'Alice')
    W.bags[1] = { { name = 'gunHandgunT1Pistol', count = 1, quality = 2 }, { name = 'gunHandgunT1Pistol', count = 1, quality = 6 },
        { name = 'foodCanChili', count = 5, quality = 0 } }
    W.exports.OpenStash(1, 'house:1', 'House storage', 30)
    local open = W.lastSent(1, 'orp-inventory:openStash')
    check(open and open.label == 'House storage' and open.slots == 30, 'stash: opens with its label and size')
    W.fire(1, 'orp-inventory:stashPut', 'house:1', 'gunHandgunT1Pistol', 1)
    W.fire(1, 'orp-inventory:stashPut', 'house:1', 'gunHandgunT1Pistol', 1)
    W.fire(1, 'orp-inventory:stashPut', 'house:1', 'foodCanChili', 2)
    W.fire(1, 'orp-inventory:stashPut', 'house:1', 'foodCanChili', 3)
    local s = slots(W.exports.GetStash('house:1'))
    check(#s == 3 and s[1].quality == 2 and s[2].quality == 6 and s[1].count == 1, 'stash: each weapon keeps its own quality and slot')
    check(s[3].name == 'foodCanChili' and s[3].count == 5, 'stash: food stacks onto the same item')
    W.fire(1, 'orp-inventory:stashTake', 'house:1', '2', 1)
    check(W.count(1, 'gunHandgunT1Pistol', 6) == 1, 'stash: the quality 6 pistol comes back as quality 6')
    -- restart: a new world on the same disk
    local W2 = newWorld(W.kvp)
    W2.join(1, 'Alice')
    W2.exports.OpenStash(1, 'house:1', 'House storage', 30)
    local s2 = slots(W2.exports.GetStash('house:1'))
    check(#s2 == 2 and s2[1].quality == 2 and s2[2].count == 5, 'stash: kept over a restart')
end

-- 2. two players on one stash: both windows follow every change; an emptied slot says so
do
    local W = newWorld()
    W.join(1, 'Alice'); W.join(2, 'Bob', { x = 1, y = 0, z = 0 })
    W.bags[1] = { { name = 'foodCanChili', count = 4, quality = 0 } }
    W.exports.OpenStash(1, 'gang:1', 'Gang stash', 10)
    W.exports.OpenStash(2, 'gang:1', 'Gang stash', 10)
    local _, before = W.lastSent(2, 'orp-inventory:stash')
    W.fire(1, 'orp-inventory:stashPut', 'gang:1', 'foodCanChili', 4)
    local seen, at = W.lastSent(2, 'orp-inventory:stash')
    check(seen and at ~= before and seen.items['1'] and seen.items['1'].count == 4, 'live: the other player sees the put at once')
    W.fire(2, 'orp-inventory:stashTake', 'gang:1', '1', 4)
    local seenA = W.lastSent(1, 'orp-inventory:stash')
    check(seenA and seenA.items['1'] == nil and W.count(2, 'foodCanChili') == 4, 'live: the first player sees the take at once')
    W.fire(1, 'orp-inventory:stashTake', 'gang:1', '1', 4)
    check(W.noted(1, 'no longer in the stash'), 'live: taking what is gone tells why')
    W.fire(2, 'orp-inventory:stashClose')
    local n = #W.sent
    W.bags[1] = { { name = 'foodCanChili', count = 1, quality = 0 } }
    W.fire(1, 'orp-inventory:stashPut', 'gang:1', 'foodCanChili', 1)
    local after = 0
    for i = n + 1, #W.sent do if W.sent[i].src == 2 then after = after + 1 end end
    check(after == 0, 'live: a closed window gets nothing more')
    W.fire(2, 'orp-inventory:stashTake', 'gang:1', '1', 1)
    check(W.count(2, 'foodCanChili') == 4, 'stash: a closed stash cannot be used')
end

-- 3. reach: the place the stash was opened from stays the anchor
do
    local W = newWorld()
    W.join(1, 'Alice')
    W.bags[1] = { { name = 'foodCanChili', count = 3, quality = 0 } }
    W.exports.OpenStash(1, 's', 'Stash', 10)
    W.move(1, { x = 6, y = 0, z = 0 })
    W.fire(1, 'orp-inventory:stashPut', 's', 'foodCanChili', 1)
    W.move(1, { x = 12, y = 0, z = 0 })
    W.fire(1, 'orp-inventory:stashPut', 's', 'foodCanChili', 1)
    local s = slots(W.exports.GetStash('s'))
    check(#s == 1 and s[1].count == 1, 'reach: walking away step by step does not carry the stash along')
end

-- 4. label and size given later win over a first load without them; a full stash gives back
do
    local W = newWorld()
    W.join(1, 'Alice')
    W.exports.GetStash('locker:7')
    W.exports.OpenStash(1, 'locker:7', 'Police locker', 2)
    local open = W.lastSent(1, 'orp-inventory:openStash')
    check(open.label == 'Police locker' and open.slots == 2, 'stash: OpenStash sets the label and size after GetStash')
    W.bags[1] = { { name = 'gunHandgunT1Pistol', count = 1, quality = 3 }, { name = 'gunHandgunT1Pistol', count = 1, quality = 4 },
        { name = 'gunHandgunT1Pistol', count = 1, quality = 5 } }
    W.fire(1, 'orp-inventory:stashPut', 'locker:7', 'gunHandgunT1Pistol', 3)
    check(#slots(W.exports.GetStash('locker:7')) == 2 and W.count(1, 'gunHandgunT1Pistol', 5) == 1 and W.noted(1, 'stash is full'),
        'stash: what does not fit comes back with its quality')
end

-- 5. counts from the client are checked; an unknown item is refused with a message
do
    local W = newWorld()
    W.join(1, 'Alice'); W.join(2, 'Bob', { x = 1, y = 0, z = 0 })
    W.bags[1] = { { name = 'ammo9mmBulletBall', count = 20000, quality = 0 } }
    W.fire(1, 'orp-inventory:give', 'ammo9mmBulletBall', 1e9)
    check(W.count(2, 'ammo9mmBulletBall') == 10000 and W.count(1, 'ammo9mmBulletBall') == 10000, 'give: at most 10000 at once, nothing lost')
    local ok = pcall(W.fire, 1, 'orp-inventory:give', 'ammo9mmBulletBall', 0 / 0)
    check(ok and W.count(2, 'ammo9mmBulletBall') == 10000, 'give: a count that is not a number is ignored')
    W.exports.OpenStash(1, 'x', 'X', 5)
    W.fire(1, 'orp-inventory:stashPut', 'x', 'notAnItem', 1)
    check(W.noted(1, 'Not stored: that item cannot be moved'), 'stash: an unknown item is refused with a message')
end

-- 6. a weapon with mods attached stays in the bag, with the reason
do
    local W = newWorld()
    W.join(1, 'Alice')
    W.bags[1] = { { name = 'gunHandgunT1Pistol', count = 1, quality = 4, mods = true } }
    W.exports.OpenStash(1, 'm', 'M', 5)
    W.fire(1, 'orp-inventory:stashPut', 'm', 'gunHandgunT1Pistol', 1)
    check(W.noted(1, 'mods attached') and W.count(1, 'gunHandgunT1Pistol') == 1, 'stash: a modded weapon stays in the bag, with the reason')
end

-- 7. giving keeps the quality
do
    local W = newWorld()
    W.join(1, 'Alice'); W.join(2, 'Bob', { x = 1, y = 0, z = 0 })
    W.bags[1] = { { name = 'gunRifleT1HuntingRifle', count = 1, quality = 5 } }
    W.fire(1, 'orp-inventory:give', 'gunRifleT1HuntingRifle', 1)
    check(W.count(2, 'gunRifleT1HuntingRifle', 5) == 1 and W.noted(2, 'Received 1x'), 'give: the rifle arrives with its quality')
end

-- 8. with a Day8Core that tells what it took: wear is kept in a stash, over a restart, and when giving
do
    telling = true
    local gun = 'gunHandgunT1Pistol'
    local function bag(W, src) local o = {} for _, it in ipairs(W.bags[src] or {}) do o[#o + 1] = ('%s %d Q%s %s %s'):format(it.name:sub(1, 3), it.count, tostring(it.quality), tostring(it.durability), tostring(it.maxDurability)) end return table.concat(o, '; ') end
    local W = newWorld()
    W.join(1, 'Alice'); W.join(2, 'Bob', { x = 1, y = 0, z = 0 })
    W.bags[1] = { { name = gun, count = 1, quality = 3, durability = 0.4 }, { name = gun, count = 1, quality = 3, durability = 0.9, maxDurability = 0.7 },
        { name = 'foodCanChili', count = 2, quality = 0 }, { name = 'foodCanChili', count = 3, quality = 0 } }
    W.exports.OpenStash(1, 'w', 'W', 3)
    W.fire(1, 'orp-inventory:stashPut', 'w', gun, 2)
    W.fire(1, 'orp-inventory:stashPut', 'w', 'foodCanChili', 5)
    local st = W.exports.GetStash('w').items
    check(st['1'].durability == 0.4 and st['2'].durability == 0.9 and st['2'].maxDurability == 0.7 and st['3'].count == 5 and st['3'].durability == nil, 'wear: each pistol keeps its own, food stacks')
    local W2 = newWorld(W.kvp)
    W2.join(1, 'Alice')
    W2.exports.OpenStash(1, 'w', 'W', 3)
    W2.fire(1, 'orp-inventory:stashTake', 'w', '2', 1); W2.fire(1, 'orp-inventory:stashTake', 'w', '1', 1)
    check(bag(W2, 1) == 'gun 1 Q3 0.9 0.7; gun 1 Q3 0.4 nil', 'wear: taken out after a restart as it went in (' .. bag(W2, 1) .. ')')
    W.bags[1] = { { name = gun, count = 1, quality = 5, durability = 0.2 } }
    W.fire(1, 'orp-inventory:stashPut', 'w', gun, 1)
    check(bag(W, 1) == 'gun 1 Q5 0.2 nil' and W.noted(1, 'stash is full'), 'wear: from a full stash it comes back as worn as it was')
    W.fire(1, 'orp-inventory:give', gun, 1)
    check(bag(W, 2) == 'gun 1 Q5 0.2 nil', 'wear: giving to a player does not repair (' .. bag(W, 2) .. ')')
    telling = false
end

print(('%d passed, %d failed'):format(passes, failures))
os.exit(failures == 0 and 0 or 1)
