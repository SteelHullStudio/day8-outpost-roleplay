OrpLoot = OrpLoot or {}
local Roller = OrpLoot.Roller
local System = OrpLoot.System

local runtime = { items = {}, groups = {}, containers = {} }
local noHooks = {}
local extraRules, ruleOwner, hooksBefore, hooksAfter = {}, {}, {}, {}
local respawnRules = {}
local lootMode
local stats = { rolls = 0, stacks = 0, empty = 0, safe = 0, unknown = 0, hookErrors = 0, byGame = 0, byKind = {} }
local globalNeutral = false

local function native(name)
    return rawget(_G, name)
end

-- Ids go on over an ensure of orp-loot, so an id from before it never names a hook or rule added after it.
local function newId()
    return UpdateResourceKvp('nextId', function(n) return (tonumber(n) or 0) + 1 end)
end

local function stageOf(v, default)
    local n = tonumber(v)
    if not n or n ~= n or n == math.huge or n == -math.huge then return default end
    return math.floor(n)
end

local function merged(base, extra)
    local out = {}
    for k, v in pairs(base or {}) do out[k] = v end
    for k, v in pairs(extra or {}) do out[k] = v end
    return out
end

local function configure()
    local s = { abundance = 1, categories = {}, maxTier = 6, treasureMapChance = 1 }
    local gameSettings = native('GetGameLootSettings')
    if Config.UseGameSettings ~= false and gameSettings then
        local ok, gs = pcall(gameSettings)
        if ok and type(gs) == 'table' then
            s.abundance = tonumber(gs.abundance) or 1
            s.categories = type(gs.categories) == 'table' and gs.categories or {}
            s.maxTier = tonumber(gs.maxTier) or 6
            s.treasureMapChance = tonumber(gs.treasureMapChance) or 1
        end
    end
    s.abundance = s.abundance * (tonumber(Config.Abundance) or 1)
    local cats = {}
    for k, v in pairs(s.categories) do cats[k] = v end
    for k, v in pairs(Config.AbundanceByKind or {}) do cats[k] = (tonumber(cats[k]) or 1) * (tonumber(v) or 1) end
    s.categories = cats
    local mq = tonumber(Config.MaxQuality)
    if mq then s.maxTier = math.max(1, math.min(s.maxTier < 0 and 6 or s.maxTier, mq)) end
    s.sandbox = Config.Sandbox or {}
    s.events = Config.Events or {}
    local ls = Config.LootStage or {}
    globalNeutral = Config.UseGameSettings ~= false and (tonumber(Config.Abundance) or 1) == 1 and next(Config.AbundanceByKind or {}) == nil
        and (mq == nil or mq >= 6) and (tonumber(ls.Scale) or 1) == 1 and (tonumber(ls.Bonus) or 0) == 0
        and (tonumber(ls.Min) or 1) <= 1 and (tonumber(ls.Max) or 10000) >= 10000
        and next(Config.Items or {}) == nil and next(Config.Groups or {}) == nil
        and next(runtime.items) == nil and next(runtime.groups) == nil
    local containers = merged(Config.Containers, runtime.containers)
    for list, orp in pairs(System.listOwner) do
        if containers[list] ~= nil and containers[orp] == nil then containers[orp] = containers[list] end
    end
    Roller.configure(s, {
        items = merged(Config.Items, runtime.items),
        groups = merged(Config.Groups, runtime.groups),
        containers = containers,
    })
end

-- A position as { x = 1, y = 2, z = 3 } or { 1, 2, 3 }
local function xyz(v)
    if type(v) ~= 'table' then return nil end
    return tonumber(v.x or v[1]), tonumber(v.y or v[2]), tonumber(v.z or v[3])
end

local function zoneHas(zone, p)
    local px, py, pz = xyz(p)
    if type(zone) ~= 'table' or not (px and py and pz) then return false end
    if zone.center and zone.radius then
        local cx, cy, cz = xyz(zone.center)
        local r = tonumber(zone.radius)
        if not (cx and cy and cz and r) then return false end
        local dx, dy, dz = px - cx, py - cy, pz - cz
        return dx * dx + dy * dy + dz * dz <= r * r
    end
    if zone.min and zone.max then
        local ax, ay, az = xyz(zone.min)
        local bx, by, bz = xyz(zone.max)
        if not (ax and ay and az and bx and by and bz) then return false end
        return px >= ax and px <= bx and py >= ay and py <= by and pz >= az and pz <= bz
    end
    return false
end

local function inZone(name, p)
    return zoneHas((Config.Zones or {})[name], p)
end

local function oneOf(want, have)
    if want == nil then return true end
    if have == nil then return false end
    if type(want) ~= 'table' then want = { want } end
    have = tostring(have):lower()
    for _, w in ipairs(want) do
        if tostring(w):lower() == have then return true end
    end
    return false
end

local function jobOf(ctx)
    if ctx.job == nil then
        ctx.job, ctx.onDuty = false, false
        if ctx.source then
            local ok, core = pcall(function() return exports['orp-core'] end)
            if ok and core then
                local okJob, job = pcall(function() return core:GetJob(ctx.source) end)
                if okJob and type(job) == 'table' then ctx.job = job.name or false end
                local okDuty, duty = pcall(function() return core:IsOnDuty(ctx.source) end)
                ctx.onDuty = okDuty and duty == true
            end
        end
    end
    return ctx.job, ctx.onDuty
end

local function hourNow(ctx)
    if ctx.hour == nil then
        local f = native('GetWorldTime')
        local ok, _, hour = false, nil, nil
        if f then ok, _, hour = pcall(f) end
        ctx.hour = ok and tonumber(hour) or 12
    end
    return ctx.hour
end

local function ruleHolds(when, ctx)
    if type(when) ~= 'table' then return true end
    if when.kind ~= nil and not oneOf(when.kind, ctx.kind) then return false end
    if when.containers ~= nil and not oneOf(when.containers, ctx.lootList) then
        local any = false
        for _, l in ipairs(ctx.gameLists or {}) do
            if oneOf(when.containers, l) then any = true break end
        end
        if not any then return false end
    end
    if when.biome ~= nil and not oneOf(when.biome, ctx.biome or ctx.playerBiome) then return false end
    if when.poiTier ~= nil then
        local lo, hi = Roller.range(when.poiTier, 0, 99)
        local tier = tonumber(ctx.poiTier) or 0
        if tier < lo or tier > hi then return false end
    end
    if when.poi ~= nil then
        local name = (ctx.poiName or '') .. '|' .. (ctx.poi or '')
        local pats = type(when.poi) == 'table' and when.poi or { when.poi }
        local any = false
        for _, pat in ipairs(pats) do
            local ok, found = pcall(string.find, name:lower(), tostring(pat):lower())
            if ok and found then any = true break end
        end
        if not any then return false end
    end
    if when.zone ~= nil then
        local zones = type(when.zone) == 'table' and when.zone or { when.zone }
        local any = false
        for _, z in ipairs(zones) do if inZone(z, ctx.position) then any = true break end end
        if not any then return false end
    end
    if when.hours ~= nil then
        local from, to = Roller.range(when.hours, 0, 24)
        local h = hourNow(ctx)
        local inside = from <= to and (h >= from and h < to) or (from > to and (h >= from or h < to))
        if not inside then return false end
    end
    if when.job ~= nil or when.onDuty ~= nil then
        local job, duty = jobOf(ctx)
        if when.job ~= nil and not oneOf(when.job, job or nil) then return false end
        if when.onDuty ~= nil and when.onDuty ~= duty then return false end
    end
    return true
end

local function allRules()
    if next(extraRules) == nil then return Config.Rules or noHooks end
    local list = {}
    for _, r in ipairs(Config.Rules or {}) do list[#list + 1] = r end
    for _, r in pairs(extraRules) do list[#list + 1] = r end
    return list
end

local function inTown(p)
    for _, z in ipairs(Config.Towns or {}) do
        if inZone(z, p) then return true end
    end
    return false
end

local function plan(ctx)
    local p = { abundance = 1, lsScale = (Config.LootStage or {}).Scale or 1, lsBonus = (Config.LootStage or {}).Bonus or 0, extra = {} }
    for _, z in ipairs(Config.SafeZones or {}) do
        if inZone(z, ctx.position) then
            p.safe = true
            return p
        end
    end
    local cat = System.categoryOf[ctx.lootList]
    local byCat = cat and (Config.Categories or {})[cat]
    if byCat == false then
        p.empty = true
        return p
    end
    if tonumber(byCat) then p.abundance = p.abundance * tonumber(byCat) end
    if next(Config.Towns or {}) ~= nil then
        if inTown(ctx.position) then
            ctx.town = true
            p.abundance = p.abundance * (tonumber(Config.TownAbundance) or 1)
            if type(Config.TownBlocked) == 'table' and #Config.TownBlocked > 0 then
                p.blocked = p.blocked or {}
                for _, n in ipairs(Config.TownBlocked) do p.blocked[n] = true end
            end
        else
            p.abundance = p.abundance * (tonumber(Config.WildAbundance) or 1)
        end
    end
    for _, rule in ipairs(allRules()) do
        if ruleHolds(rule.when, ctx) then
            if rule.empty then p.empty = true end
            if rule.abundance then p.abundance = p.abundance * (tonumber(rule.abundance) or 1) end
            if rule.lootStageScale then p.lsScale = p.lsScale * (tonumber(rule.lootStageScale) or 1) end
            if rule.lootStageBonus then p.lsBonus = p.lsBonus + (tonumber(rule.lootStageBonus) or 0) end
            if rule.chance then p.chance = (p.chance or 1) * (tonumber(rule.chance) or 1) end
            if type(rule.remove) == 'table' then
                p.blocked = p.blocked or {}
                for _, n in ipairs(rule.remove) do p.blocked[n] = true end
            end
            if type(rule.add) == 'table' then
                for _, e in ipairs(rule.add) do p.extra[#p.extra + 1] = e end
            end
        end
    end
    return p
end

local function lootStage(base, p)
    local cfg = Config.LootStage or {}
    local ls = math.floor((tonumber(base) or 1) * p.lsScale + p.lsBonus)
    return math.max(tonumber(cfg.Min) or 1, math.min(tonumber(cfg.Max) or 10000, ls))
end

local function callHook(h, ...)
    local ok, r = pcall(h.fn, ...)
    if ok then return r end
    stats.hookErrors = stats.hookErrors + 1
    print(('a loot hook of %s failed: %s'):format(tostring(h.owner), tostring(r)))
    if tostring(r):find('no longer valid', 1, true) then hooksBefore[h.id], hooksAfter[h.id] = nil, nil end
    return nil
end

local function sortedHooks(t)
    if next(t) == nil then return noHooks end
    local list = {}
    for id, h in pairs(t) do list[#list + 1] = { id = id, fn = h.fn, owner = h.owner } end
    table.sort(list, function(a, b) return a.id < b.id end)
    return list
end

local function runBefore(ctx)
    for _, h in ipairs(sortedHooks(hooksBefore)) do
        local r = callHook(h, ctx)
        if r ~= nil then return r end
    end
    return nil
end

-- Every after-roll hook gets the list the one before it returned.
local function runAfter(ctx, items)
    for _, h in ipairs(sortedHooks(hooksAfter)) do
        local r = callHook(h, ctx, items)
        if type(r) == 'table' then items = r elseif r == false then items = {} end
    end
    return items
end

local function gameCanRoll(list, p)
    if not System.active or not globalNeutral then return false end
    if p.abundance ~= 1 or p.lsScale ~= 1 or p.lsBonus ~= 0 or p.blocked or #p.extra > 0 then return false end
    if Roller.overrides and Roller.overrides.containers[list] ~= nil then return false end
    if next(hooksBefore) ~= nil or next(hooksAfter) ~= nil then return false end
    return true
end

local function roll(container, player)
    local list = container.lootList
    if type(list) ~= 'string' or not Roller.container(list) then
        stats.unknown = stats.unknown + 1
        if Config.Unknown == 'empty' then return false end
        return nil
    end
    local ctx = {
        kind = container.kind, lootList = list, block = container.block, entityClass = container.entityClass, position = container.position,
        slots = container.slots, lootStage = container.lootStage, gameStage = container.gameStage, biome = container.biome,
        playerBiome = container.playerBiome, poi = container.poi, poiName = container.poiName, poiTier = container.poiTier,
        source = player and player.source or nil, playerName = player and player.name or nil,
        gameLists = (LootSystem.containers and LootSystem.containers[list] or {}).lists,
    }
    local p = plan(ctx)
    if p.safe then
        stats.safe = stats.safe + 1
        return false
    end
    if p.empty or (p.chance and math.random() >= p.chance) then
        stats.empty = stats.empty + 1
        return false
    end
    if gameCanRoll(list, p) then
        stats.byGame = stats.byGame + 1
        return nil
    end
    ctx.lootStage = lootStage(container.lootStage, p)
    local replaced = runBefore(ctx)
    if replaced == false then
        stats.empty = stats.empty + 1
        return false
    end
    local items
    if type(replaced) == 'table' then
        items = replaced
    else
        items = Roller.rollContainer(list, ctx.lootStage, { slots = container.slots, abundance = p.abundance, blocked = p.blocked, ctx = ctx }) or {}
        if #p.extra > 0 then
            for _, it in ipairs(Roller.rollEntries(p.extra, ctx.lootStage, { abundance = p.abundance, ctx = ctx })) do items[#items + 1] = it end
        end
    end
    items = runAfter(ctx, items)
    stats.rolls = stats.rolls + 1
    stats.stacks = stats.stacks + #items
    stats.byKind[ctx.kind or '?'] = (stats.byKind[ctx.kind or '?'] or 0) + 1
    if #items == 0 then stats.empty = stats.empty + 1 end
    return items
end

local function gameRespawnHours()
    local f = native('GetGameLootSettings')
    local ok, gs = false, nil
    if f then ok, gs = pcall(f) end
    local days = ok and type(gs) == 'table' and tonumber(gs.respawnDays)
    return days and days > 0 and days * 24 or nil
end

-- Sets the refill rules again and removes the ones it set before that no longer apply (an override taken back).
local function applyRespawn()
    local set = native('SetLootRespawn')
    if not set then return end
    local opts = { emptyOnly = Config.RespawnOnlyWhenEmpty ~= false, playersBlock = Config.RespawnBlockedByPlayers ~= false }
    local want = {}
    want['*'] = tonumber(Config.RespawnHours)
    if not want['*'] and not (opts.emptyOnly and opts.playersBlock) then want['*'] = gameRespawnHours() end
    local rules = merged(Config.Containers, runtime.containers)
    for name, rule in pairs(rules) do
        local hours = type(rule) == 'table' and tonumber(rule.respawnHours)
        if hours then
            want[name] = hours
            local orp = System.listOwner[name]
            if orp and not (type(rules[orp]) == 'table' and tonumber(rules[orp].respawnHours)) then want[orp] = hours end
        end
    end
    for name in pairs(respawnRules) do
        if want[name] == nil then pcall(set, name, nil) end
    end
    for name, hours in pairs(want) do pcall(set, name, hours, opts) end
    respawnRules = want
end

local function checkNames()
    for name in pairs(Config.Groups or {}) do
        if not (LootData.groups or {})[name] then
            print(('Groups: %s is no loot group (see data/groups.lua and data/caches.lua)'):format(tostring(name)))
        end
    end
    for name in pairs(Config.Containers or {}) do
        if not (LootData.containers or {})[name] then
            print(('Containers: %s is no loot container (see data/containers.lua and data/system.lua)'):format(tostring(name)))
        end
    end
end

local function start()
    local ok, why = System.register()
    configure()
    checkNames()
    if ok then
        print('own container system: ' .. System.describe())
        for _, p in ipairs(System.problems) do print('  ' .. p) end
    else
        print(('own container system not registered (%s): the game\'s containers, rolled in Lua'):format(tostring(why)))
    end
    local mode = Config.Mode or 'day8'
    local setMode = native('SetLootMode')
    if not setMode then
        print('this Day8Core has no loot natives (SetLootMode): update Day8Core; the game keeps its own loot')
        return
    end
    local ok, err = pcall(setMode, mode)
    if not ok then
        print(('Mode %s: %s; using day8'):format(tostring(mode), tostring(err)))
        mode = 'day8'
        setMode(mode)
    end
    lootMode = mode
    if mode == 'day8' then RegisterLootHandler(roll) end
    applyRespawn()
    local nc, ng = 0, 0
    for _ in pairs(LootData.containers or {}) do nc = nc + 1 end
    for _ in pairs(LootData.groups or {}) do ng = ng + 1 end
    print(('loot %s: %d containers, %d groups'):format(mode, nc, ng))
end

AddEventHandler('onResourceStart', function(name)
    if name ~= GetCurrentResourceName() then return end
    start()
end)

exports('Roll', function(name, stage, opts)
    opts = type(opts) == 'table' and opts or {}
    local items = Roller.rollContainer(tostring(name), stageOf(stage, 1), { slots = tonumber(opts.slots), abundance = tonumber(opts.abundance) })
    if items == nil then return nil, 'no loot container ' .. tostring(name) end
    return items
end)

exports('RollGroup', function(name, stage, opts)
    opts = type(opts) == 'table' and opts or {}
    local items = Roller.rollGroup(tostring(name), stageOf(stage, 1), { slots = tonumber(opts.slots), abundance = tonumber(opts.abundance) })
    if items == nil then return nil, 'no loot group ' .. tostring(name) end
    return items
end)

exports('RollFor', function(container, player)
    container = container or {}
    local items = roll(container, player)
    if items == nil and System.active and rawget(_G, 'RollGameLoot') and type(container.lootList) == 'string' then
        items = RollGameLoot(container.lootList, stageOf(container.lootStage, 1), { player = player and player.source or nil })
    end
    return items
end)

-- The settings hold for the job caches too: the game rolls a cache only when nothing would change its roll.
exports('RollCache', function(name, stage, source)
    if not System.caches[name] and not (LootSystem.caches or {})[name] then return nil, 'no job cache ' .. tostring(name) end
    stage = stageOf(stage, 1)
    local byGame = lootMode ~= 'day8' or (globalNeutral and Roller.overrides.containers[name] == nil)
    if System.caches[name] and rawget(_G, 'RollGameLoot') and byGame then
        return RollGameLoot(name, stage, { player = source })
    end
    return Roller.rollContainer(name, stage, {})
end)

exports('GetSystem', function()
    local containers = {}
    for name, def in pairs(LootSystem.containers or {}) do containers[name] = { category = def.category, lists = def.lists } end
    local caches = {}
    for name, def in pairs(LootSystem.caches or {}) do caches[name] = { job = def.job } end
    return { active = System.active, categories = LootSystem.categories, containers = containers, caches = caches, summary = System.describe() }
end)

exports('GetContainer', function(name) return LootData.containers and LootData.containers[name] end)
exports('GetGroup', function(name) return LootData.groups and LootData.groups[name] end)

exports('SetOverride', function(kind, name, value)
    if runtime[kind] == nil or type(name) ~= 'string' then return false, 'kind is items, groups or containers' end
    runtime[kind][name] = value
    configure()
    if kind == 'containers' then applyRespawn() end
    return true
end)

exports('AddRule', function(rule, resource)
    if type(rule) ~= 'table' then return nil end
    local id = newId()
    extraRules[id], ruleOwner[id] = rule, resource
    return id
end)

exports('RemoveRule', function(id)
    local had = extraRules[id] ~= nil
    extraRules[id], ruleOwner[id] = nil, nil
    return had
end)

exports('OnBeforeRoll', function(fn, resource)
    if type(fn) ~= 'function' then return nil end
    local id = newId()
    hooksBefore[id] = { fn = fn, owner = resource or 'export' }
    return id
end)

exports('OnAfterRoll', function(fn, resource)
    if type(fn) ~= 'function' then return nil end
    local id = newId()
    hooksAfter[id] = { fn = fn, owner = resource or 'export' }
    return id
end)

exports('RemoveHook', function(id)
    local had = hooksBefore[id] ~= nil or hooksAfter[id] ~= nil
    hooksBefore[id], hooksAfter[id] = nil, nil
    return had
end)

exports('Stats', function()
    local out = {}
    for k, v in pairs(stats) do out[k] = v end
    return out
end)

AddEventHandler('onResourceStop', function(name)
    for id, h in pairs(hooksBefore) do if h.owner == name then hooksBefore[id] = nil end end
    for id, h in pairs(hooksAfter) do if h.owner == name then hooksAfter[id] = nil end end
    for id, owner in pairs(ruleOwner) do if owner == name then extraRules[id], ruleOwner[id] = nil, nil end end
end)

local function say(source, text)
    if source and source > 0 then SendChatMessage(source, text) else print(text) end
end

RegisterCommand('loot', function(source, args)
    local verb = args[1] or 'stats'
    if verb == 'roll' and args[2] then
        local stage = stageOf(args[3], 10)
        local items = Roller.rollContainer(args[2], stage, {}) or Roller.rollGroup(args[2], stage, {})
        if not items then return say(source, 'No loot container or group ' .. args[2]) end
        local parts = {}
        for _, it in ipairs(items) do parts[#parts + 1] = ('%dx %s%s'):format(it.count, it.name, it.quality and (' q' .. it.quality) or '') end
        if #parts == 0 then parts[1] = 'nothing' end
        -- a chat line takes 500 characters
        local line = ('%s at loot stage %d:'):format(args[2], stage)
        for i, part in ipairs(parts) do
            local piece = (i > 1 and ', ' or ' ') .. part
            if #line + #piece > 500 then
                say(source, line)
                line = part
            else
                line = line .. piece
            end
        end
        say(source, line)
    else
        local mode, by = 'unknown', ''
        if native('GetLootMode') then mode, by = GetLootMode() end
        say(source, ('loot %s (%s): %d rolls in Lua, %d left to the game, %d stacks, %d empty, %d in safe zones, %d unknown lists, %d hook errors'):format(
            mode, by, stats.rolls, stats.byGame, stats.stacks, stats.empty, stats.safe, stats.unknown, stats.hookErrors))
        say(source, 'own containers: ' .. (System.active and System.describe() or 'not registered'))
    end
end, { ace = Config.AdminAce or 'orp.admin', help = 'loot statistics, or /loot roll <container> [loot stage]' })
