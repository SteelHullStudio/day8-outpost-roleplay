-- orp-hygiene shared helpers: block matching, levels and the HUD line. Pure functions.

OrpHygiene = OrpHygiene or {}

local function lowerList(list)
    local out = {}
    for _, v in ipairs(type(list) == 'table' and list or {}) do
        if type(v) == 'string' and v ~= '' then out[#out + 1] = v:lower() end
    end
    return out
end

-- True when a block name is a place to wash (Config.Wash.BlockKeywords / ExcludeKeywords).
function OrpHygiene.IsWashBlock(name, wash)
    if type(name) ~= 'string' or name == '' then return false end
    wash = wash or {}
    local low = name:lower()
    for _, ex in ipairs(lowerList(wash.ExcludeKeywords)) do
        if low:find(ex, 1, true) then return false end
    end
    for _, kw in ipairs(lowerList(wash.BlockKeywords)) do
        if low:find(kw, 1, true) then return true end
    end
    return false
end

-- The key for washing at the block you look at ('' for none). An older config.default.lua had K, which is the phone's
-- key: a config.lua that still has exactly that gets no key (/wash and the use key still work). The second value says
-- that the old key was put aside.
function OrpHygiene.WashKey(wash)
    local key = type(wash) == 'table' and wash.Key or ''
    if key == 'K' then return '', true end
    return type(key) == 'string' and key or '', false
end

function OrpHygiene.Clamp(v, lo, hi)
    v = tonumber(v) or lo
    if v ~= v then return lo end
    if v < lo then return lo end
    if v > hi then return hi end
    return v
end

-- The label of the lowest level reached, or nil when hygiene is above every level.
function OrpHygiene.Label(value, levels)
    local best, bestBelow = nil, math.huge
    for _, l in ipairs(type(levels) == 'table' and levels or {}) do
        local below = tonumber(l.below)
        if below and value < below and below < bestBelow then
            best, bestBelow = l.label, below
        end
    end
    return best
end

-- The entry for the orp-hud conditions list, or nil when nothing should show.
function OrpHygiene.HudEntry(value, cfg)
    cfg = cfg or {}
    value = OrpHygiene.Clamp(value, 0, 100)
    if value >= (tonumber(cfg.ShowBelow) or 60) then return nil end
    local label = OrpHygiene.Label(value, cfg.Levels) or 'Unwashed'
    return {
        name = 'hygiene',
        -- 'Filthy · hygiene 0%': the word says how bad it is, the number is how clean you are (100% = just washed)
        label = ('%s · hygiene %d%%'):format(label, math.floor(value + 0.5)),
        kind = 'illness',
        icon = cfg.HudIcon,
        hygiene = true,
    }
end

-- Points lost in dt seconds. r = { hot = bool, exert = 0..1 }.
function OrpHygiene.Drain(dt, r, drain)
    drain = drain or {}
    r = r or {}
    local perHour = tonumber(drain.PerHour) or 20
    if r.hot then perHour = perHour + (tonumber(drain.SweatPerHour) or 0) end
    perHour = perHour + (tonumber(drain.WorkPerHour) or 0) * OrpHygiene.Clamp(r.exert, 0, 1)
    return perHour * dt / 3600
end

-- Points washed off by water in dt seconds, and the most they bring the value to.
-- r = { wet = rate|nil, sheltered = 0..1|nil, rain = 0..1|nil } (rain = the biome's, when wet is unknown).
function OrpHygiene.Washing(dt, r, cfg)
    cfg = cfg or {}
    r = r or {}
    local water, rain = cfg.Water or {}, cfg.Rain or {}
    local wet = tonumber(r.wet)
    if wet then
        if water.Washes ~= false and wet >= (tonumber(water.MinWetness) or 0.1) then
            return (tonumber(water.PerMinute) or 25) * dt / 60, tonumber(water.UpTo) or 90
        end
        if rain.Washes ~= false and wet > 0.0001 then
            return (tonumber(rain.PerMinute) or 4) * dt / 60, tonumber(rain.UpTo) or 70
        end
        return 0, 0
    end
    if rain.Washes ~= false and (tonumber(r.rain) or 0) >= (tonumber(rain.Threshold) or 0.3) then
        return (tonumber(rain.PerMinute) or 4) * dt / 60, tonumber(rain.UpTo) or 70
    end
    return 0, 0
end

-- Adds washing points without passing upTo (and never lowers a value that is already higher).
function OrpHygiene.WashTo(value, points, upTo)
    if points <= 0 or value >= upTo then return value end
    return math.min(upTo, value + points)
end
