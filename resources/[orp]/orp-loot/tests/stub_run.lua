-- Runs orp-loot's server scripts (data, roller, system, main) against stub loot natives: the loot handler, zones,
-- rules, hooks, overrides, refill rules, job caches and /loot.
-- usage: luajit tests/stub_run.lua <path to resources/[orp]/orp-loot>   (LuaJIT or Lua 5.1: uses setfenv)
local dir = assert(arg[1], 'usage: luajit tests/stub_run.lua <orp-loot folder>')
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

local function load(path, env)
    local f = assert(loadfile(dir .. path))
    setfenv(f, env)
    f()
end

-- The game's container blocks the tests point at ORP's containers.
local BLOCKS = {
    cntGunSafeWhite = 'gunSafe', cntCupboardWhite = 'cupboard', cntOven = 'oven', cntOvenBroken = 'ovenNOPOP',
    cntMailbox = 'mailbox', cntPOBox = 'PObox', cntCashRegister = 'cashRegister',
}

-- opts: config (settings over config.default.lua), kvp (the store of an earlier run: an ensure), noDirect (a Day8Core
-- without the direct layer), gameRoll (what RollGameLoot answers)
local function newWorld(opts)
    opts = opts or {}
    local W = { kvp = opts.kvp or {}, cmds = {}, events = {}, exports = {}, chat = {}, printed = {}, respawn = {}, blockLists = {}, gameRolls = 0 }
    local S = { pairs = pairs, ipairs = ipairs, next = next, type = type, tostring = tostring, tonumber = tonumber, math = math,
        string = string, table = table, os = os, pcall = pcall, error = error, select = select, rawget = rawget, setmetatable = setmetatable,
        unpack = unpack }
    S._G = S
    S.print = function(...)
        local t = {}
        for i = 1, select('#', ...) do t[i] = tostring((select(i, ...))) end
        W.printed[#W.printed + 1] = table.concat(t, ' ')
    end
    S.GetResourceKvp = function(k) return deepcopy(W.kvp[k]) end
    S.SetResourceKvp = function(k, v) W.kvp[k] = deepcopy(v) end
    S.UpdateResourceKvp = function(k, fn) W.kvp[k] = deepcopy(fn(deepcopy(W.kvp[k]))) return deepcopy(W.kvp[k]) end
    S.GetGameLootSettings = function()
        return { abundance = 1, categories = {}, maxTier = 6, treasureMapChance = 1, respawnDays = 7 }
    end
    S.SetLootMode = function(mode) W.mode = mode return true end
    S.GetLootMode = function() return W.mode or 'vanilla', 'resource orp-loot' end
    S.RegisterLootHandler = function(fn) W.handler = fn return true end
    S.SetLootRespawn = function(target, hours, o)
        if hours == nil then W.respawn[target] = nil return true end
        W.respawn[target] = { hours = hours, emptyOnly = o and o.emptyOnly, playersBlock = o and o.playersBlock }
        return true
    end
    S.RollGameLoot = function()
        W.gameRolls = W.gameRolls + 1
        return deepcopy(opts.gameRoll or { { name = 'drugJailBreakers', count = 1, quality = 6 } })
    end
    S.GetWorldTime = function() return 1, W.hour or 12, 0 end
    if not opts.noDirect then
        S.RegisterLootGroup = function() return true end
        S.RegisterLootContainer = function() return true end
        S.GetLootContainerBlocks = function() return deepcopy(BLOCKS) end
        S.SetBlockLootList = function(blocks, name)
            for _, b in ipairs(blocks) do W.blockLists[b] = name end
            return #blocks
        end
    end
    S.SendChatMessage = function(src, text) W.chat[#W.chat + 1] = { src = src, text = text } end
    S.RegisterCommand = function(name, fn) W.cmds[name] = fn end
    S.AddEventHandler = function(name, fn) W.events[name] = W.events[name] or {}; table.insert(W.events[name], fn) end
    S.GetCurrentResourceName = function() return 'orp-loot' end
    local core = {
        GetJob = function(_, src) return { name = W.job or 'unemployed' } end,
        IsOnDuty = function(_, src) return W.onDuty == true end,
    }
    S.exports = setmetatable({}, {
        __index = function(_, res) if res == 'orp-core' then return core end error('no running resource ' .. tostring(res)) end,
        __call = function(_, name, fn) W.exports[name] = fn end,
    })
    local cfgEnv = {}
    local cf = assert(loadfile(dir .. '/config.default.lua'))
    setfenv(cf, cfgEnv); cf()
    S.Config = cfgEnv.Config
    for k, v in pairs(opts.config or {}) do S.Config[k] = v end
    for _, f in ipairs({ 'caches', 'containers', 'groups', 'items', 'system', 'templates' }) do load('/data/' .. f .. '.lua', S) end
    for _, f in ipairs({ 'roller', 'system', 'main' }) do load('/server/' .. f .. '.lua', S) end
    math.randomseed(7)
    for _, fn in ipairs(W.events.onResourceStart or {}) do fn('orp-loot') end

    W.S = S
    -- the loot handler, as Day8 asks it on a container's first open
    function W.open(list, extra)
        local c = { kind = 'container', lootList = list, position = { x = 500, y = 60, z = 500 }, slots = 72, lootStage = 50 }
        for k, v in pairs(extra or {}) do c[k] = v end
        return W.handler(c, { source = 1, name = 'Alice' })
    end
    function W.stop(name) for _, fn in ipairs(W.events.onResourceStop or {}) do fn(name) end end
    function W.cmd(src, name, ...) W.cmds[name](src, { ... }) end
    function W.said(pat)
        for _, l in ipairs(W.printed) do if l:find(pat, 1, true) then return true end end
        return false
    end
    return W
end

local function total(items, name)
    local n = 0
    for _, it in ipairs(type(items) == 'table' and items or {}) do if it.name == name then n = n + it.count end end
    return n
end

-- 1. the handler: the game rolls ORP's containers when nothing changes them; safe zones and categories leave them empty
do
    local W = newWorld({ config = {
        Zones = { spawn = { center = { x = 0, y = 60, z = 0 }, radius = 50 } }, SafeZones = { 'spawn' },
        Categories = { valuables = false },
    } })
    check(W.mode == 'day8' and W.handler ~= nil and W.blockLists.cntGunSafeWhite == 'orpValuablesGunSafe', 'start: day8 mode, the handler, the blocks on ORP\'s containers')
    check(W.open('orpKitchenCupboard') == nil, 'handler: nothing changes the roll, so the game rolls ORP\'s container')
    check(W.open('orpKitchenCupboard', { position = { x = 10, y = 60, z = 10 } }) == false, 'handler: empty in a safe zone')
    check(W.open('orpValuablesGunSafe') == false, 'handler: a category switched off stays empty')
end

-- 2. zones written as the config describes them, { x, y, z }, work and never break the handler
do
    local W = newWorld({ config = {
        Zones = { spawn = { center = { 0, 60, 0 }, radius = 50 }, mall = { min = { 100, 0, 100 }, max = { 200, 255, 200 } } },
        SafeZones = { 'spawn', 'mall' },
    } })
    local ok1, r1 = pcall(W.open, 'orpKitchenCupboard', { position = { x = 10, y = 60, z = 10 } })
    local ok2, r2 = pcall(W.open, 'orpKitchenCupboard', { position = { x = 150, y = 60, z = 150 } })
    local ok3, r3 = pcall(W.open, 'orpKitchenCupboard')
    check(ok1 and r1 == false and ok2 and r2 == false, 'zones: a sphere and a box written as { x, y, z } lists are safe zones')
    check(ok3 and r3 == nil, 'zones: outside them the roll goes on')
end

-- 3. every OnAfterRoll hook gets its turn, each with the list the one before returned
do
    local W = newWorld()
    W.exports.OnAfterRoll(function(ctx, items) items[#items + 1] = { name = 'casinoCoin', count = 25 } return items end, 'orp-casino')
    W.exports.OnAfterRoll(function(ctx, items) items[#items + 1] = { name = 'oldCash', count = 3 } return items end, 'orp-heist')
    local items = W.open('orpKitchenOvenNoPop')
    check(total(items, 'casinoCoin') == 25 and total(items, 'oldCash') == 3, 'hooks: two after-roll hooks both add their items')
    local id = W.exports.OnBeforeRoll(function() return false end, 'orp-event')
    check(W.open('orpKitchenCupboard') == false, 'hooks: a before-roll hook can leave a container empty')
    W.stop('orp-event')
    check(W.exports.RemoveHook(id) == false, 'hooks: a hook goes when its resource stops')
end

-- 4. a rule of a resource goes when that resource stops, so its restart adds it once, not twice
do
    local W = newWorld()
    local rule = { when = { containers = { 'ovenNOPOP' } }, add = { { item = 'casinoCoin', count = 5 } } }
    W.exports.AddRule(rule, 'orp-event')
    check(total(W.open('orpKitchenOvenNoPop'), 'casinoCoin') == 5, 'rules: a rule adds its loot')
    W.stop('orp-event')
    W.exports.AddRule(rule, 'orp-event')
    check(total(W.open('orpKitchenOvenNoPop'), 'casinoCoin') == 5, 'rules: after an ensure of its resource the rule counts once')
    local id = W.exports.AddRule(rule)
    W.stop('orp-event')
    check(total(W.open('orpKitchenOvenNoPop'), 'casinoCoin') == 5 and W.exports.RemoveRule(id) == true, 'rules: a rule without a resource stays until RemoveRule')
end

-- 5. ids stay unique over an ensure of orp-loot, so an old id never removes another resource's hook or rule
do
    local W1 = newWorld()
    local a = W1.exports.OnBeforeRoll(function() end, 'orp-a')
    local W2 = newWorld({ kvp = W1.kvp })
    local b = W2.exports.OnAfterRoll(function() end, 'orp-b')
    check(a ~= nil and b ~= nil and a ~= b, 'ids: a hook after an ensure gets an id never handed out before')
    check(W2.exports.RemoveHook(a) == false and W2.exports.RemoveHook(b) == true, 'ids: the old id removes nothing of the new run')
end

-- 6. a refill rule set by an override goes with the override
do
    local W = newWorld()
    W.exports.SetOverride('containers', 'gunSafe', { respawnHours = 0 })
    check(W.respawn.gunSafe and W.respawn.gunSafe.hours == 0 and W.respawn.orpValuablesGunSafe and W.respawn.orpValuablesGunSafe.hours == 0,
        'refill: an override sets the rule on the game\'s list and on its ORP container')
    W.exports.SetOverride('containers', 'gunSafe', nil)
    check(W.respawn.gunSafe == nil and W.respawn.orpValuablesGunSafe == nil, 'refill: removing the override removes its refill rule')
    W.exports.SetOverride('containers', 'gunSafe', { respawnHours = 48 })
    W.exports.SetOverride('containers', 'gunSafe', { abundance = 2 })
    check(W.respawn.gunSafe == nil and W.respawn.orpValuablesGunSafe == nil, 'refill: an override without respawnHours leaves the game\'s refill')
end

-- 7. RespawnOnlyWhenEmpty and RespawnBlockedByPlayers work without RespawnHours (with the game's refill days)
do
    local W = newWorld({ config = { RespawnOnlyWhenEmpty = false } })
    local r = W.respawn['*']
    check(r and r.hours == 7 * 24 and r.emptyOnly == false and r.playersBlock == true, 'refill: RespawnOnlyWhenEmpty = false applies with the game\'s refill days')
    local W2 = newWorld()
    check(W2.respawn['*'] == nil, 'refill: the default is the game\'s own refill, no rule')
    local W3 = newWorld({ config = { RespawnHours = 12, RespawnBlockedByPlayers = false } })
    check(W3.respawn['*'] and W3.respawn['*'].hours == 12 and W3.respawn['*'].playersBlock == false, 'refill: RespawnHours sets the rule for every container')
end

-- 8. a job cache follows the settings: Items, MaxQuality; without settings the game rolls it
do
    local W = newWorld({ config = { Items = { drugJailBreakers = false } } })
    local found = 0
    for _ = 1, 40 do found = found + total(W.exports.RollCache('orpCachePolice', 50, 1), 'drugJailBreakers') end
    check(found == 0 and W.gameRolls == 0, 'caches: Items = false holds in a job cache too')
    local W2 = newWorld({ config = { MaxQuality = 2 } })
    local maxQ, n = 0, 0
    for _ = 1, 40 do
        for _, it in ipairs(W2.exports.RollCache('orpCachePolice', 200, 1) or {}) do maxQ = math.max(maxQ, it.quality or 0); n = n + 1 end
    end
    check(n > 0 and maxQ <= 2 and W2.gameRolls == 0, 'caches: MaxQuality holds in a job cache')
    local W3 = newWorld()
    local items = W3.exports.RollCache('orpCachePolice', 50, 1)
    check(W3.gameRolls == 1 and total(items, 'drugJailBreakers') == 1, 'caches: without settings the game rolls the cache')
    check(W3.exports.RollCache('orpNoSuchCache', 50, 1) == nil, 'caches: an unknown cache is refused')
    local W4 = newWorld({ config = { Mode = 'vanilla', Items = { drugJailBreakers = false } } })
    W4.exports.RollCache('orpCachePolice', 50, 1)
    check(W4.gameRolls == 1, 'caches: in vanilla mode the game rolls the cache, as every container')
end

-- 9. without the direct layer the job caches and ORP's containers roll in Lua
do
    local W = newWorld({ noDirect = true })
    local filled = 0
    for _ = 1, 5 do
        local items = W.exports.RollCache('orpCachePolice', 50, 1)
        if type(items) == 'table' and #items > 0 then filled = filled + 1 end
    end
    check(filled == 5 and W.gameRolls == 0, 'caches: rolled in Lua without the direct layer')
    check(type(W.exports.Roll('orpKitchenCupboard', 50)) == 'table', 'Roll: ORP\'s containers roll in Lua without the direct layer')
end

-- 10. categories work on the game's lists when ORP's containers are not registered
do
    local W = newWorld({ config = { System = false, Categories = { kitchen = false } } })
    check(W.open('cupboard') == false, 'categories: the game\'s cupboard is kitchen when System = false')
    local W2 = newWorld({ noDirect = true, config = { Categories = { kitchen = false } } })
    check(W2.open('cupboard') == false, 'categories: also without the direct layer')
    check(type(W2.open('gunSafe')) == 'table', 'categories: other categories still roll')
end

-- 11. bad input from other resources and admins: no Lua errors
do
    local W = newWorld({ config = { Containers = { cupboard = { use = 'oven' }, oven = { use = 'cupboard' } } } })
    local ok1 = pcall(W.exports.RollFor, {}, nil)
    local ok2 = pcall(W.open, 'orpKitchenCupboard')
    local ok3, items = pcall(W.exports.Roll, 'orpCachePolice', 0 / 0)
    local ok4 = pcall(W.cmd, 1, 'loot', 'roll', 'orpCachePolice', 'nan')
    local ok5 = pcall(W.cmd, 1, 'loot', 'roll', 'orpCachePolice', 'inf')
    check(ok1, 'RollFor: a container without a loot list is no error')
    check(ok2, 'overrides: containers that use each other are no endless loop')
    check(ok3 and type(items) == 'table', 'Roll: a loot stage that is not a number rolls at stage 1')
    check(ok4 and ok5 and #W.chat >= 2 and W.chat[#W.chat].text:find('at loot stage 10:', 1, true),
        '/loot roll: a loot stage that is not a number rolls at the default stage')
end

-- 12. /loot roll: a long roll comes in lines the chat takes (500 characters)
do
    local bonus = {}
    for i = 1, 40 do bonus[i] = { item = ('resourceTestItemNumber%02d'):format(i), count = 1 } end
    local W = newWorld({ config = { Containers = { orpValuablesGunSafe = { count = 0, bonus = bonus } } } })
    W.cmd(1, 'loot', 'roll', 'orpValuablesGunSafe', '50')
    local all, short = {}, true
    for _, m in ipairs(W.chat) do
        if #m.text > 500 then short = false end
        all[#all + 1] = m.text
    end
    local text = table.concat(all, '\n')
    check(short and #W.chat > 1, '/loot roll: no line longer than 500 characters')
    check(text:find('resourceTestItemNumber01', 1, true) and text:find('resourceTestItemNumber40', 1, true), '/loot roll: every item is shown')
end

-- 13. names in the settings that are no loot container or group are reported at start
do
    local W = newWorld({ config = { Containers = { cntGunSafe = { respawnHours = 0 }, gunSafe = { abundance = 2 } }, Groups = { groupNoSuchGroup = false } } })
    check(W.said('Containers: cntGunSafe ') and W.said('Groups: groupNoSuchGroup '), 'start: unknown container and group names are reported')
    check(not W.said('Containers: gunSafe '), 'start: known names are not')
end

print(('%d passed, %d failed'):format(passes, failures))
os.exit(failures == 0 and 0 or 1)
