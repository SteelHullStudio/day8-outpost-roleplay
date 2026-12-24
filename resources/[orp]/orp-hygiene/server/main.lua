local core = exports['orp-core']
local NAME = GetCurrentResourceName()
local players = {}
local stinkySent = ''
local lastStinkySend = 0
local penaltyBuffMissing = false
local PENALTY_BUFF = 'buffOrpFilthy'
local PENALTY_MOD = 'orp-hygiene:filthy'

local function native(name) return rawget(_G, name) end

local function call(name, ...)
    local fn = native(name)
    if not fn then return false, 'missing native ' .. name end
    local ok, a, b = pcall(fn, ...)
    if not ok then return false, tostring(a) end
    return a, b
end

local function enabled() return Config.Enabled ~= false end

local function log(message) TriggerEvent('orp:log', 'hygiene', message, {}) end

if select(2, OrpHygiene.WashKey(Config.Wash)) then
    print("Wash.Key 'K' is the phone's key: no wash key now (/wash and the use key still work). Set another Wash.Key in config.lua.")
end

-- Day8's Notify returns nothing, so its answer says nothing about whether it was shown: chat only without it.
local function notify(src, text, kind)
    if native('Notify') then
        pcall(Notify, src, text, { type = kind or 'info', seconds = 5 })
    else
        SendChatMessage(src, text)
    end
end

local function charId(src)
    local byChar = native('GetPlayerCharacterId')
    if byChar then return byChar(src) end
    local s = GetPlayerSteamId(src)
    return s and (s:gsub('^Steam_', '')) or nil
end

local function position(src)
    local p = GetPlayer(src)
    if p and p.position and (p.position.x ~= 0 or p.position.y ~= 0 or p.position.z ~= 0) then return p.position, p.entityId end
    return nil, p and p.entityId
end

local function dist(a, b)
    local dx, dy, dz = a.x - b.x, a.y - b.y, a.z - b.z
    return math.sqrt(dx * dx + dy * dy + dz * dz)
end

-- =============================================================================
-- Value, HUD, penalty
-- =============================================================================
local function save(src, force)
    local p = players[src]
    if not p or not p.id then return end
    if not force and p.saved and math.abs(p.saved - p.value) < 0.5 then return end
    SetPlayerData(p.id, 'hygiene', math.floor(p.value * 10 + 0.5) / 10)
    p.saved = p.value
    p.savedAt = os.time()
end

local function publish(src)
    local p = players[src]
    if not p then return end
    local entry = OrpHygiene.HudEntry(p.value, Config)
    local key = entry and entry.label or ''
    if key == p.shown then return end
    p.shown = key
    TriggerClientEvent('orp-hygiene:status', src, entry, math.floor(p.value + 0.5))
end

-- p.penalty: 'buff' or 'modifier' while it is on, false while it is known to be off, nil when unknown: the game keeps
-- buffs with the player (in its save, over a reconnect, a character switch or a restart of this resource), so a
-- player may carry the buff of another character or from before; it is taken off once they stand in the world.
local function setPenalty(src, p, on)
    if p.penalty == on then return end
    local pen = Config.Penalty or {}
    if on then
        if not penaltyBuffMissing then
            local ok, why = call('AddPlayerBuff', src, PENALTY_BUFF)
            if ok then p.penalty = 'buff' return end
            if type(why) == 'string' and why:lower():find('unknown', 1, true) then
                penaltyBuffMissing = true
                print('the filthy buff is not loaded (content); using a stat modifier instead: ' .. why)
            else
                return
            end
        end
        local regen = tonumber(pen.StaminaRegen) or -0.1
        if regen ~= 0 then call('SetPlayerStatModifier', src, PENALTY_MOD, 'StaminaChangeOT', math.max(0, 1 + regen)) end
        p.penalty = 'modifier'
    else
        if p.penalty ~= 'buff' and p.penalty ~= 'modifier' then call('ClearPlayerStatModifier', src, PENALTY_MOD) end
        if p.penalty == 'modifier' then
            call('ClearPlayerStatModifier', src, PENALTY_MOD)
            p.penalty = false
        elseif penaltyBuffMissing then
            p.penalty = false
        else
            -- before the player stands in the world the game cannot take it off: it stays unknown until the spawn (a buff
            -- the game does not know is on nobody)
            local ok, why = call('RemovePlayerBuff', src, PENALTY_BUFF)
            local unknown = type(why) == 'string' and why:lower():find('unknown', 1, true) ~= nil
            if ok or unknown then p.penalty = false else p.penalty = nil end
        end
    end
end

local function changed(src)
    local p = players[src]
    if not p then return end
    publish(src)
    local below = tonumber((Config.Penalty or {}).Below) or 15
    setPenalty(src, p, p.value < below and (p.penalty or 'on') or false)
end

local function set(src, value)
    local p = players[src]
    if not p then return false end
    p.value = OrpHygiene.Clamp(value, 0, 100)
    changed(src)
    return true
end

local function load(src)
    if not enabled() then return end
    local id = charId(src)
    if not id then return end
    local old = players[src]
    if old and old.id == id then publish(src) return end
    if old then
        save(src, true)
        setPenalty(src, old, false)
    end
    local saved = tonumber(GetPlayerData(id, 'hygiene'))
    players[src] = {
        id = id,
        value = OrpHygiene.Clamp(saved or Config.Start or 100, 0, 100),
        saved = saved,
        savedAt = os.time(),
        report = {},
        notified = {},
        penalty = nil,
    }
    changed(src)
end

-- =============================================================================
-- Washing at a block
-- =============================================================================
-- The wash lasts until the soap question is answered too (TakeItem answers later): a press meanwhile starts no second
-- wash and takes no second soap.
local function finishWash(src, w)
    local p = players[src]
    if not p or p.washing ~= w then return end
    local wash = Config.Wash or {}
    local pos = position(src)
    if not pos or dist(pos, w.pos) > (tonumber(wash.Distance) or 3.5) + 1.5 then
        p.washing = nil
        notify(src, 'You stopped washing.', 'error')
        return
    end
    local soap = Config.Soap or {}
    local items = type(soap.Items) == 'table' and soap.Items or {}
    local restore, bonus = tonumber(wash.Restore) or 60, tonumber(soap.Bonus) or 0
    local upTo = tonumber(wash.UpTo) or 100
    local function done(withSoap)
        local cur = players[src]
        if cur ~= p or p.washing ~= w then return end
        p.washing = nil
        local points = restore + (withSoap and bonus or 0)
        p.value = OrpHygiene.WashTo(p.value, points, upTo)
        p.lastWash = os.time()
        changed(src)
        save(src)
        notify(src, withSoap and ('Washed with soap: hygiene %d%%'):format(math.floor(p.value + 0.5))
            or ('Washed: hygiene %d%%'):format(math.floor(p.value + 0.5)), 'success')
    end
    local function trySoap(i)
        local item = items[i]
        if not item then return done(false) end
        local ok = pcall(TakeItem, src, item, 1, function(took)
            if took then done(true) else trySoap(i + 1) end
        end)
        if not ok then trySoap(i + 1) end
    end
    -- soap only when it adds something: a wash that gets you as clean as it can on its own keeps the soap
    if bonus <= 0 or OrpHygiene.WashTo(p.value, restore, upTo) >= OrpHygiene.WashTo(p.value, restore + bonus, upTo) then
        return done(false)
    end
    trySoap(1)
end

local function startWash(src, x, y, z, knownName)
    if not enabled() then return false end
    local p = players[src]
    if not p then return false end
    local wash = Config.Wash or {}
    local bx, by, bz = math.floor(x), math.floor(y), math.floor(z)
    local block = call('GetBlock', bx, by, bz)
    local name = (type(block) == 'table' and block.name) or knownName
    if not OrpHygiene.IsWashBlock(name, wash) then return false end
    local center = { x = bx + 0.5, y = by + 0.5, z = bz + 0.5 }
    local pos = position(src)
    if not pos or dist(pos, center) > (tonumber(wash.Distance) or 3.5) + 1 then
        notify(src, 'Move closer to wash.', 'error')
        return true
    end
    if p.washing then
        notify(src, 'You are already washing.', 'info')
        return true
    end
    local now = os.time()
    if p.lastWash and now - p.lastWash < (tonumber(wash.Cooldown) or 10) then
        notify(src, 'You just washed.', 'info')
        return true
    end
    local seconds = math.max(1, tonumber(wash.Seconds) or 6)
    local w = { pos = center }
    p.washing = w
    notify(src, 'Washing...', 'info')
    if type(wash.Sound) == 'string' and wash.Sound ~= '' then call('PlayPlayerSound', src, wash.Sound, { nearby = true }) end
    SetTimeout(math.floor(seconds * 1000), function() finishWash(src, w) end)
    return true
end

RegisterNetEvent('orp-hygiene:wash', {
    rate = 2,
    burst = 4,
    maxBytes = 128,
    args = { 'number', 'number', 'number' },
}, function(x, y, z)
    local source = source
    if not startWash(source, x, y, z, nil) then notify(source, 'You cannot wash here.', 'info') end
end)

AddEventHandler('blockActivated', function(player, block)
    if not enabled() then return end
    local wash = Config.Wash or {}
    if wash.OnActivate == false or type(player) ~= 'table' or type(block) ~= 'table' then return end
    if not OrpHygiene.IsWashBlock(block.name, wash) then return end
    if startWash(player.source, block.x, block.y, block.z, block.name) and wash.KeepVanillaActivate == false then
        return true
    end
end)

-- =============================================================================
-- Reports from the player's game: wetness, exertion, temperature
-- =============================================================================
RegisterNetEvent('orp-hygiene:report', {
    rate = 1,
    burst = 3,
    maxBytes = 256,
    args = { 'table' },
}, function(r)
    local p = players[source]
    if not p then return end
    p.report = {
        wet = r.wet ~= nil and OrpHygiene.Clamp(r.wet, 0, 1) or nil,
        exert = OrpHygiene.Clamp(r.exert, 0, 1),
        temp = r.temp ~= nil and OrpHygiene.Clamp(r.temp, -100, 200) or nil,
        at = os.time(),
    }
end)

RegisterNetEvent('orp-hygiene:ready', function()
    local source = source
    if not enabled() then
        TriggerClientEvent('orp-hygiene:status', source, nil, nil)
        return
    end
    if players[source] then
        players[source].shown = nil
        publish(source)
    else
        load(source)
    end
end)

AddEventHandler('playerDamaged', function(player, hit)
    if not enabled() or type(player) ~= 'table' or type(hit) ~= 'table' then return end
    local p = players[player.source]
    if not p then return end
    local drain = Config.Drain or {}
    local types = drain.BloodTypes or {}
    local match = false
    for _, t in ipairs(types) do if t == hit.type then match = true break end end
    if not match then return end
    local loss = math.min(tonumber(drain.BloodMax) or 8, (tonumber(hit.amount) or 0) * (tonumber(drain.BloodPerDamage) or 0.4))
    if loss > 0 then set(player.source, p.value - loss) end
end)

-- =============================================================================
-- The round: drain, rain and water, smell
-- =============================================================================
local function stinkyAt(p)
    return p.value < (tonumber((Config.Stink or {}).Below) or 30)
end

local function rainAt(pos, cache)
    local biome = call('GetBiomeAt', pos.x, pos.z)
    if type(biome) ~= 'string' then return 0 end
    if cache[biome] == nil then
        local w = call('GetBiomeWeather', biome)
        cache[biome] = type(w) == 'table' and tonumber(w.rain) or 0
    end
    return cache[biome]
end

local function tickPlayer(src, p, dt, now, rainCache)
    local r = p.report or {}
    local fresh = r.at and now - r.at <= math.max(30, 3 * (Config.TickSeconds or 10))
    local drain = Config.Drain or {}
    local hot = fresh and r.temp ~= nil and r.temp > (tonumber(drain.SweatAboveF) or 85)
    local before = p.value
    local v = p.value - OrpHygiene.Drain(dt, { hot = hot, exert = fresh and r.exert or 0 }, drain)
    local pos = position(src)
    local wetInfo = { wet = fresh and r.wet or nil }
    if wetInfo.wet == nil and pos then wetInfo.rain = rainAt(pos, rainCache) end
    local points, upTo = OrpHygiene.Washing(dt, wetInfo, Config)
    v = OrpHygiene.WashTo(math.max(0, v), points, upTo)
    p.value = OrpHygiene.Clamp(v, 0, 100)
    if math.floor(before) ~= math.floor(p.value) or (before < 100 and p.value >= 100) then changed(src) end
    if now - (p.savedAt or 0) >= (tonumber(Config.SaveSeconds) or 60) then
        save(src)
        p.savedAt = now
    end
end

local function smell(now, positions)
    local s = Config.Stink or {}
    local radius = tonumber(s.Radius) or 5
    local cooldown = tonumber(s.NotifySeconds) or 300
    local ids = {}
    for src, p in pairs(players) do
        if stinkyAt(p) then
            local pos, entityId = positions[src], nil
            local pl = GetPlayer(src)
            entityId = pl and pl.entityId
            if entityId and entityId >= 0 then ids[#ids + 1] = entityId end
            if pos then
                for other, opos in pairs(positions) do
                    if other ~= src and dist(pos, opos) <= radius then
                        local key = tostring(src)
                        local op = players[other]
                        local seen = op and op.notified[key]
                        if op and (not seen or now - seen >= cooldown) then
                            op.notified[key] = now
                            if type(s.NotifyText) == 'string' and s.NotifyText ~= '' then notify(other, s.NotifyText, 'info') end
                        end
                    end
                end
            end
            local remind = tonumber(s.RemindSeconds) or 600
            if remind > 0 and (not p.reminded or now - p.reminded >= remind) then
                p.reminded = now
                if type(s.RemindText) == 'string' and s.RemindText ~= '' then notify(src, s.RemindText, 'info') end
            end
        end
    end
    table.sort(ids)
    local key = table.concat(ids, ',')
    if key ~= stinkySent or now - lastStinkySend >= 30 then
        stinkySent, lastStinkySend = key, now
        TriggerClientEvent('orp-hygiene:stinky', -1, ids)
    end
end

local lastTick = os.clock()
local function tick()
    local now = os.time()
    local clock = os.clock()
    local dt = math.max(0, math.min(120, clock - lastTick))
    lastTick = clock
    if enabled() then
        local rainCache, positions = {}, {}
        for src, p in pairs(players) do
            local ok, err = pcall(tickPlayer, src, p, dt, now, rainCache)
            if not ok then print('tick: ' .. tostring(err)) end
            positions[src] = position(src)
        end
        local ok, err = pcall(smell, now, positions)
        if not ok then print('smell: ' .. tostring(err)) end
    end
    SetTimeout(math.floor(math.max(2, tonumber(Config.TickSeconds) or 10) * 1000), tick)
end

-- =============================================================================
-- Lifecycle
-- =============================================================================
AddEventHandler('orp:playerLoaded', function(src) load(src) end)

AddEventHandler('playerSpawned', function(player)
    local src = type(player) == 'table' and player.source or player
    if not src then return end
    local p = players[src]
    if not p then
        -- hygiene off (or no character): a filthy buff the game kept from before goes
        if not enabled() then call('RemovePlayerBuff', src, PENALTY_BUFF) end
        return
    end
    -- The filthy buff goes on death and the game may keep one from another character: set it as it applies now.
    p.penalty = nil
    changed(src)
end)

AddEventHandler('playerDropped', function(player)
    local src = type(player) == 'table' and player.source or player
    if not src or not players[src] then return end
    save(src, true)
    players[src] = nil
    for _, p in pairs(players) do p.notified[tostring(src)] = nil end
end)

AddEventHandler('onResourceStart', function(name)
    if name ~= NAME then return end
    if not enabled() then
        print('hygiene is switched off (Config.Enabled = false)')
        TriggerClientEvent('orp-hygiene:status', -1, nil, nil)
        return
    end
    if not native('GetLocalPlayerCVar') then
        -- Only a hint: the check is in the players' games, this is the server's Day8Core.
        print('players need Day8Core with GetLocalPlayerCVar to wash by swimming; rain then counts by biome')
    end
    for _, p in ipairs(core:GetOnlinePlayers()) do load(p.source) end
    SetTimeout(math.floor(math.max(2, tonumber(Config.TickSeconds) or 10) * 1000), tick)
end)

AddEventHandler('onResourceStop', function(name)
    if name ~= NAME then return end
    for src, p in pairs(players) do
        save(src, true)
        setPenalty(src, p, false)
    end
    TriggerClientEvent('orp-hygiene:stinky', -1, {})
end)

-- =============================================================================
-- Commands
-- =============================================================================
RegisterCommand('hygiene', function(source)
    if source <= 0 then return end
    local p = players[source]
    if not p then return notify(source, enabled() and 'Hygiene: not loaded yet' or 'Hygiene is off on this server', 'info') end
    local label = OrpHygiene.Label(p.value, Config.Levels) or 'Clean'
    notify(source, ('Hygiene: %d%% (%s)'):format(math.floor(p.value + 0.5), label), 'info')
end, { help = 'How clean you are' })

RegisterCommand('sethygiene', function(source, args)
    local target, value = tonumber(args[1] or ''), tonumber(args[2] or '')
    if not target or not value or not players[target] then
        if source > 0 then notify(source, 'Usage: /sethygiene <player id> <0-100>', 'error') end
        return
    end
    set(target, value)
    save(target, true)
    log(('%s set hygiene of %s to %d'):format(tostring(source), tostring(players[target].id), value))
    if source > 0 then notify(source, ('Hygiene of %d: %d%%'):format(target, math.floor(players[target].value + 0.5)), 'success') end
end, true)

-- =============================================================================
-- Exports
-- =============================================================================
exports('GetHygiene', function(src)
    local p = players[tonumber(src) or -1]
    return p and math.floor(p.value * 10 + 0.5) / 10 or nil
end)
exports('SetHygiene', function(src, value) return set(tonumber(src) or -1, value) end)
exports('AddHygiene', function(src, delta)
    src = tonumber(src) or -1
    local p = players[src]
    if not p then return false end
    return set(src, p.value + (tonumber(delta) or 0))
end)
exports('Wash', function(src, points)
    src = tonumber(src) or -1
    local p = players[src]
    if not p then return false end
    p.value = OrpHygiene.WashTo(p.value, tonumber(points) or (Config.Wash or {}).Restore or 60, 100)
    changed(src)
    return true
end)
exports('IsSmelly', function(src)
    local p = players[tonumber(src) or -1]
    return p ~= nil and stinkyAt(p)
end)
