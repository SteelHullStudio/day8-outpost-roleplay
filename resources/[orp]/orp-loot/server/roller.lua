OrpLoot = OrpLoot or {}
local R = {}
OrpLoot.Roller = R

local random, floor, min, max = math.random, math.floor, math.min, math.max

local CATEGORY_OF_ABUNDANCE = {
    Food = 'food', Drinks = 'drinks', Ammo = 'ammo', Meds = 'medical', Resources = 'resources', Armor = 'armor',
    Melee = 'melee', Ranged = 'ranged', Dukes = 'dukes', Magazines = 'magazines', Books = 'books',
}

local settings = {
    abundance = 1, categories = {}, maxTier = 6, treasureMapChance = 1, sandbox = {}, events = {},
    perk = nil, cvar = nil, questTags = nil,
}
local compiledGroups, compiledContainers = {}, {}
local probCache = {}
local version = 0

local function range(v, dmin, dmax)
    if v == nil then return dmin, dmax end
    local t = type(v)
    if t == 'number' then return v, v end
    if t == 'table' then
        local a = tonumber(v[1])
        local b = tonumber(v[2] or v[1])
        return a or dmin, b or a or dmax
    end
    if v == 'all' then return -1, -1 end
    local a, b = tostring(v):match('^%s*([%-%d%.]+)%s*,%s*([%-%d%.]+)%s*$')
    if a then return tonumber(a), tonumber(b) end
    local n = tonumber(v)
    if n then return n, n end
    return dmin, dmax
end
R.range = range

local function truthy(v)
    return v == true or v == 'true' or v == 1
end

local function list(v)
    if v == nil then return nil end
    if type(v) == 'table' then return #v > 0 and v or nil end
    local out = {}
    for part in tostring(v):gmatch('[^,]+') do
        local s = part:match('^%s*(.-)%s*$')
        if s ~= '' then out[#out + 1] = s end
    end
    return #out > 0 and out or nil
end

local function roundEven(x)
    local f = floor(x)
    local d = x - f
    if d > 0.5 then return f + 1 end
    if d < 0.5 then return f end
    return (f % 2 == 0) and f or f + 1
end

local function spawnCount(lo, hi, abundance)
    if lo < 0 then return -1 end
    local n = (lo - 0.49) + random() * ((hi + 0.49) - (lo - 0.49))
    if n < lo then n = lo end
    if n > hi then n = hi end
    n = n * abundance
    local whole = floor(n)
    if random() < n - whole then whole = whole + 1 end
    return whole
end
R.spawnCount = spawnCount

local function categoryScale(cat)
    if cat == nil then return -1 end
    local v = settings.categories[cat]
    if v == nil then return 1 end
    return v
end

local function countFromSandbox(group, lo, hi, abundance)
    local m = group and group.abundance and categoryScale(group.abundance) or -1
    if m >= 0 then abundance = abundance * m end
    return spawnCount(lo, hi, abundance), m >= 0
end

local function countFromTags(itemName, n)
    local info = LootData.items and LootData.items[itemName]
    local m = info and info.cat and categoryScale(info.cat) or 1
    if m == 0 then return 0 end
    if m == 1 then return n end
    return spawnCount(n, n, m)
end

local function compare(op, a, b)
    op = op or 'Equals'
    if op == 'Equals' or op == 'EQ' or op == 'E' then return a == b end
    if op == 'NotEquals' or op == 'NEQ' or op == 'NE' then return a ~= b end
    if op == 'Less' or op == 'LessThan' or op == 'LT' then return a < b end
    if op == 'Greater' or op == 'GreaterThan' or op == 'GT' then return a > b end
    if op == 'LessOrEqual' or op == 'LessThanOrEqualTo' or op == 'LTE' then return a <= b end
    if op == 'GreaterOrEqual' or op == 'GreaterThanOrEqualTo' or op == 'GTE' then return a >= b end
    return true
end

local function playerValue(st, name)
    if name:sub(1, 1) == '@' then
        local cvar = name:sub(2)
        local f = settings.cvar
        return (f and tonumber(f(st.ctx, cvar))) or 0
    end
    return tonumber(name) or 0
end

local function requirementMet(req, st)
    local class = req.class
    if class == 'Biome' then
        local biome = st.ctx and (st.ctx.playerBiome or st.ctx.biome)
        if not biome then return false end
        biome = biome:lower()
        for _, b in ipairs(req.biomes) do if b:lower() == biome then return true end end
        return false
    elseif class == 'Progression' then
        local f = settings.perk
        local level = (f and tonumber(f(st.ctx, req.name))) or 0
        return compare(req.operation, level, tonumber(req.value) or 0)
    elseif class == 'CVar' then
        local f = settings.cvar
        local v = (f and tonumber(f(st.ctx, req.cvar))) or 0
        return compare(req.operation, v, tonumber(req.value) or 0)
    elseif class == 'QuestTags' then
        local f = settings.questTags
        return f ~= nil and f(st.ctx, req.quest_tags) == true
    elseif class == 'RandomRoll' then
        local lo, hi = range(req.min_max, 0, 1)
        local roll = lo + (hi - lo) * random()
        return compare(req.operation, roll, playerValue(st, tostring(req.value or '0')))
    elseif class == 'SandboxOption' then
        local v = settings.sandbox[req.option]
        if v == nil then v = 1 end
        return compare(req.operation, tonumber(v) or 0, tonumber(req.value) or 0)
    end
    return true
end

local function needsMet(e, st)
    if e.cond then
        local name = e.cond:match("^%s*event%(%s*'([%w_]+)'%s*%)%s*$")
        if not (name and settings.events[name]) then return false end
    end
    local reqs = e.reqs
    if reqs then
        for i = 1, #reqs do
            if not requirementMet(reqs[i], st) then return false end
        end
    end
    return true
end

local function templateProb(name, ls)
    local cache = probCache[name]
    if not cache then
        cache = {}
        probCache[name] = cache
    end
    local p = cache[ls]
    if p == nil then
        p = false
        local rows = LootData.probTemplates and LootData.probTemplates[name]
        if rows then
            for i = 1, #rows do
                local row = rows[i]
                local lo, hi = range(row.level, -1, -1)
                if lo <= ls and hi >= ls then
                    p = tonumber(row.prob) or 1
                    break
                end
            end
        end
        cache[ls] = p
    end
    return p
end

local function baseProbability(e, ls)
    local p
    if e.tmpl then p = templateProb(e.tmpl, ls) end
    if not p then p = e.prob end
    if e.treasure then p = p * settings.treasureMapChance end
    if e.scale then p = p * e.scale end
    return p
end

local function probability(e, st)
    if st.blocked and st.blocked[e.key] then return 0 end
    if e.dynamic then
        if not needsMet(e, st) then return 0 end
        return baseProbability(e, st.ls)
    end
    local pc = e.pc
    local p = pc[st.ls]
    if p == nil then
        p = baseProbability(e, st.ls)
        pc[st.ls] = p
    end
    return p
end

local function listTotal(items, st)
    if items.dynamic or st.blocked then
        local total = 0
        for i = 1, #items do
            local e = items[i]
            if not e.force then total = total + probability(e, st) end
        end
        return total
    end
    local totals = items.totals
    local t = totals[st.ls]
    if t == nil then
        t = 0
        for i = 1, #items do
            local e = items[i]
            if not e.force then t = t + probability(e, st) end
        end
        totals[st.ls] = t
    end
    return t
end

local compileGroup

local function compileEntries(src, parent, where, overrides)
    local out = {}
    for i = 1, #(src or {}) do
        local s = src[i]
        local name = s.item or s.name
        local itemRule = name and overrides.items[name]
        if s.group or name then
            if itemRule ~= false then
                local e = {
                    key = s.group or name, group = s.group, item = s.group == nil and name or nil, prob = tonumber(s.prob) or 1,
                    force = truthy(s.force_prob), tmpl = s.loot_prob_template, lscm = tonumber(s.loot_stage_count_mod) or 0,
                    mods = list(s.mods), modChance = tonumber(s.mod_chance) or 1, durable = s.random_durability ~= nil and not truthy(s.random_durability),
                    cond = s.condition, parent = parent,
                }
                local info = e.item and LootData.items and LootData.items[e.item]
                if info and info.single then e.min, e.max = 1, 1 else e.min, e.max = range(s.count, 1, 1) end
                if parent then e.qmin, e.qmax = parent.qmin, parent.qmax else e.qmin, e.qmax = -1, -1 end
                if s.quality ~= nil then e.qmin, e.qmax = range(s.quality, e.qmin, e.qmax) end
                e.treasure = info and info.treasure or nil
                if s.requirements then
                    e.reqs = {}
                    for _, r in ipairs(s.requirements) do
                        local copy = {}
                        for k, v in pairs(r) do copy[k] = v end
                        if r.biomes then copy.biomes = list(r.biomes) or {} end
                        e.reqs[#e.reqs + 1] = copy
                    end
                end
                if type(itemRule) == 'table' then
                    if itemRule.prob ~= nil then e.prob = tonumber(itemRule.prob) or e.prob; e.tmpl = nil end
                    if itemRule.probScale ~= nil then e.scale = tonumber(itemRule.probScale) end
                    if itemRule.count ~= nil then e.min, e.max = range(itemRule.count, e.min, e.max) end
                    if itemRule.countScale ~= nil then
                        local f = tonumber(itemRule.countScale) or 1
                        e.min, e.max = floor(e.min * f + 0.5), floor(e.max * f + 0.5)
                    end
                    if itemRule.quality ~= nil then e.qmin, e.qmax = range(itemRule.quality, e.qmin, e.qmax) end
                end
                e.dynamic = (e.reqs ~= nil or e.cond ~= nil) or nil
                e.pc = {}
                if not (e.group and overrides.groups[e.group] == false) then out[#out + 1] = e end
            end
        end
    end
    return out
end

local function applyListOverride(entries, rule, parent, where, overrides)
    if type(rule) ~= 'table' then return entries end
    if rule.items then entries = compileEntries(rule.items, parent, where, overrides) end
    if rule.remove then
        local drop = {}
        for _, n in ipairs(rule.remove) do drop[n] = true end
        local kept = {}
        for _, e in ipairs(entries) do if not drop[e.key] then kept[#kept + 1] = e end end
        entries = kept
    end
    if rule.add then
        for _, e in ipairs(compileEntries(rule.add, parent, where, overrides)) do entries[#entries + 1] = e end
    end
    return entries
end

local function finishList(entries)
    entries.totals = {}
    for i = 1, #entries do
        if entries[i].dynamic then entries.dynamic = true break end
    end
    return entries
end

function compileGroup(name)
    local g = compiledGroups[name]
    if g ~= nil then return g or nil end
    local src = LootData.groups and LootData.groups[name]
    local overrides = R.overrides
    local rule = overrides.groups[name]
    if not src or rule == false then
        compiledGroups[name] = false
        return nil
    end
    g = { name = name, abundance = CATEGORY_OF_ABUNDANCE[src.abundance_type or ''], qt = src.loot_quality_template, mods = list(src.mods), modChance = tonumber(src.mod_chance) or 1 }
    g.min, g.max = range(src.count, 1, 1)
    g.lmin, g.lmax = range(src.level, 0, 10000)
    g.qmin, g.qmax = range(src.quality, -1, -1)
    if type(rule) == 'table' and rule.count ~= nil then g.min, g.max = range(rule.count, g.min, g.max) end
    compiledGroups[name] = g
    g.items = finishList(applyListOverride(compileEntries(src.items, g, 'group ' .. name, overrides), rule, g, 'group ' .. name, overrides))
    return g
end
R.group = compileGroup

local function compileContainer(name)
    local c = compiledContainers[name]
    if c ~= nil then return c or nil end
    local src = LootData.containers and LootData.containers[name]
    local overrides = R.overrides
    local rule = overrides.containers[name]
    if type(rule) == 'table' and rule.use and rule.use ~= name then
        -- false while it is built, so containers that use each other in a circle end up unknown
        compiledContainers[name] = false
        c = compileContainer(rule.use)
        compiledContainers[name] = c or false
        return c
    end
    if not src then
        compiledContainers[name] = false
        return nil
    end
    c = {
        name = name, qt = src.loot_quality_template, unique = truthy(src.unique_items),
        empty = rule == false,
    }
    c.min, c.max = range(src.count, 1, 1)
    local sx, sy = range(src.size, 3, 3)
    c.slots = sx * sy
    if type(rule) == 'table' then
        if rule.count ~= nil then c.min, c.max = range(rule.count, c.min, c.max) end
        c.abundance = tonumber(rule.abundance)
        if type(rule.bonus) == 'table' then
            c.bonus = finishList(compileEntries(rule.bonus, nil, 'container ' .. name, overrides))
            for _, e in ipairs(c.bonus) do e.force = true end
        end
    end
    c.items = finishList(applyListOverride(compileEntries(src.items, nil, 'container ' .. name, overrides), rule, nil, 'container ' .. name, overrides))
    compiledContainers[name] = c
    return c
end
R.container = compileContainer

local spawnFromList

local function spawnItem(e, count, st)
    local name = e.item
    if count < 1 then return false end
    local info = LootData.items and LootData.items[name]
    if not (info and info.single) then
        local existing = st.byName[name]
        if existing then
            existing.count = existing.count + count
            return true
        end
    end
    if st.slotsLeft < 1 then return false end
    local qmin, qmax = e.qmin, e.qmax
    local qt = st.qt
    if qt == nil or qt == '' or (e.parent and e.parent.qt ~= nil) then qt = e.parent and e.parent.qt end
    local bands = qt and qt ~= '' and LootData.qualityTemplates and LootData.qualityTemplates[qt]
    if bands then
        local found = false
        for i = 1, #bands do
            random()
            local band = bands[i]
            qmin, qmax = range(band.default_quality, -1, -1)
            local lo, hi = range(band.level, 0, 1)
            if lo <= st.ls and hi >= st.ls then
                local rows = band.loot or {}
                for j = 1, #rows do
                    if random() <= (tonumber(rows[j].prob) or 1) then
                        qmin, qmax = range(rows[j].quality, qmin, qmax)
                        found = true
                        break
                    end
                end
                if found then break end
            end
        end
    end
    local mods, chance = e.mods, e.modChance
    if e.parent and e.parent.mods then mods, chance = e.parent.mods, e.parent.modChance end
    if qmin <= -1 then qmin, qmax = 1, 6 end
    if settings.maxTier ~= -1 and qmax > settings.maxTier then qmax = settings.maxTier end
    if qmin > qmax then qmin = qmax end
    local out = { name = name, count = count, quality = max(1, qmin + floor(random() * (qmax - qmin + 1))) }
    if mods then out.mods = mods; out.modChance = chance end
    if e.durable then out.durability = 1 end
    st.list[#st.list + 1] = out
    st.byName[name] = out
    st.slotsLeft = st.slotsLeft - 1
    return true
end

local function spawnFromGroup(g, n, abundance, st, sandboxUsed)
    local any = false
    for _ = 1, n do
        if st.slotsLeft <= 0 then break end
        if sandboxUsed then
            any = spawnFromList(g.items, spawnCount(g.min, g.max, 1), abundance, st, true) or any
        else
            local c, used = countFromSandbox(g, g.min, g.max, 1)
            any = spawnFromList(g.items, c, abundance, st, used) or any
        end
    end
    return any
end

local function spawnAll(items, abundance, st)
    local any = false
    for i = 1, #items do
        local e = items[i]
        if needsMet(e, st) and not (st.blocked and st.blocked[e.key]) then
            if not e.force or random() <= probability(e, st) then
                local g = e.group and compileGroup(e.group)
                local n, used = countFromSandbox(g, e.min, e.max, e.group and 1 or abundance)
                if e.group then
                    if g and g.lmin <= st.ls and g.lmax >= st.ls then any = spawnFromGroup(g, n, abundance, st, used) or any end
                else
                    if not st.ignoreAbundance then n = countFromTags(e.item, n) end
                    any = spawnItem(e, n, st) or any
                end
            end
        end
    end
    return any
end

function spawnFromList(items, num, abundance, st, sandboxUsed)
    if num < 1 then
        if num == -1 then return spawnAll(items, abundance, st) end
        return false
    end
    local total = listTotal(items, st)
    if total == 0 then return false end
    local picked = {}
    local any = false
    for _ = 1, num do
        local acc = 0
        local r = random()
        for k = 1, #items do
            local e = items[k]
            if not (picked[k] and (e.force or st.unique)) then
                local p = probability(e, st)
                local hit
                if e.force then hit = random() <= p else
                    acc = acc + p / total
                    hit = r <= acc
                end
                if hit then
                    picked[k] = true
                    if st.unique then total = total - p end
                    local used = sandboxUsed
                    local g = e.group and compileGroup(e.group)
                    local ab = e.group and 1 or abundance
                    local n
                    if not sandboxUsed then n, used = countFromSandbox(g, e.min, e.max, ab) else n = spawnCount(e.min, e.max, ab) end
                    n = n + roundEven(n * (e.lscm * st.ls))
                    local ok = false
                    if e.group then
                        if g and g.lmin <= st.ls and g.lmax >= st.ls then ok = spawnFromGroup(g, n, abundance, st, used) end
                    else
                        if not st.ignoreAbundance and not sandboxUsed then n = countFromTags(e.item, n) end
                        ok = spawnItem(e, n, st)
                    end
                    any = any or ok
                    break
                end
            end
        end
    end
    return any
end

local function newState(ls, slots, ctx)
    return { ls = ls, slotsLeft = slots, list = {}, byName = {}, ctx = ctx }
end

function R.rollContainer(name, ls, opts)
    opts = opts or {}
    local c = compileContainer(name)
    if not c then return nil end
    if c.empty then return {} end
    local G = settings.abundance * (opts.abundance or 1) * (c.abundance or 1)
    if G <= 0 then return {} end
    local slots = min(opts.slots or c.slots, c.slots)
    local st = newState(floor(ls), slots, opts.ctx)
    st.qt, st.unique, st.ignoreAbundance, st.blocked = c.qt, c.unique, false, opts.blocked
    local down, up = 1, 1
    if G <= 1 then down = G else up = G end
    local n = min(spawnCount(c.min, c.max, up), slots)
    spawnFromList(c.items, n, down, st, false)
    if c.bonus then spawnAll(c.bonus, down, st) end
    return st.list
end

function R.rollGroup(name, ls, opts)
    opts = opts or {}
    local g = compileGroup(name)
    if not g then return nil end
    local G = settings.abundance * (opts.abundance or 1)
    local st = newState(floor(ls), opts.slots or 100, opts.ctx)
    st.blocked = opts.blocked
    local down = G <= 1 and G or 1
    local entry = { key = name, group = name, min = 1, max = 1, prob = 1, lscm = 0, modChance = 1, qmin = -1, qmax = -1, pc = {} }
    spawnFromList(finishList({ entry }), 1, down, st, false)
    return st.list
end

function R.rollEntries(entries, ls, opts)
    opts = opts or {}
    local st = newState(floor(ls), opts.slots or 100, opts.ctx)
    st.blocked = opts.blocked
    local compiled = finishList(compileEntries(entries, nil, 'extra', R.overrides))
    for _, e in ipairs(compiled) do e.force = true end
    spawnAll(compiled, settings.abundance * (opts.abundance or 1), st)
    return st.list
end

function R.configure(s, overrides)
    for k, v in pairs(s or {}) do settings[k] = v end
    R.overrides = overrides or { items = {}, groups = {}, containers = {} }
    R.overrides.items = R.overrides.items or {}
    R.overrides.groups = R.overrides.groups or {}
    R.overrides.containers = R.overrides.containers or {}
    compiledGroups, compiledContainers, probCache = {}, {}, {}
    version = version + 1
end

function R.settings() return settings end
function R.version() return version end

R.configure({}, nil)
