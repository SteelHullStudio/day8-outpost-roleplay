local core = exports['orp-core']
local players = {}
local ownDamage = {}
local treating = {}   -- [patient source] = token while a medic's /treat waits for the game
local NAME = GetCurrentResourceName()

local function native(name) return rawget(_G, name) end

local function call(name, ...)
    local fn = native(name)
    if not fn then return false end
    local ok, a, b = pcall(fn, ...)
    if not ok then print(('%s: %s'):format(name, tostring(a))) return false end
    return a, b
end

local function log(message) TriggerEvent('orp:log', 'health', message, {}) end

-- Day8's Notify returns nothing: only without it (or when it fails) the text goes to the chat instead.
local function notify(src, text, kind, seconds)
    if type(src) ~= 'number' or src <= 0 then return end
    local n = native('Notify')
    if n and pcall(n, src, text, { type = kind or 'info', seconds = seconds or 6 }) then return end
    SendChatMessage(src, text)
end

local function charId(src)
    local byChar = native('GetPlayerCharacterId')
    if byChar then return byChar(src) end
    local s = GetPlayerSteamId(src)
    return s and (s:gsub('^Steam_', '')) or nil
end

local function def(name) return Config.Conditions[name] end

local function voice(src, sound)
    if type(sound) ~= 'string' then return nil end
    local p = players[src]
    if p and p.female then return (sound:gsub('^player1', 'player2')) end
    return sound
end

local function statId(name, stat) return ('%s:%s:%s'):format(NAME, name, stat) end

local function inList(list, value)
    for _, v in ipairs(list or {}) do if v == value then return true end end
    return false
end

local function startsWithAny(text, list)
    if type(text) ~= 'string' then return false end
    for _, p in ipairs(list or {}) do if text:sub(1, #p) == p then return true end end
    return false
end

-- What helps against a condition, for the notifications: the config's help text, or the cure items by name.
local function itemWords(item)
    local s = tostring(item):gsub('^medical', ''):gsub('^drug', ''):gsub('^drinkJar', ''):gsub('^drink', ''):gsub('^food', '')
    s = s:gsub('(%l)(%u)', '%1 %2'):lower()
    return s
end

local function helpOf(name)
    local d = def(name)
    if type(d.help) == 'string' and d.help ~= '' then return d.help end
    local words = {}
    for _, item in ipairs(d.cures or {}) do words[#words + 1] = itemWords(item) end
    if #words == 0 then return '' end
    return 'Helps: ' .. table.concat(words, ', ') .. '.'
end

-- Does this condition take health now (the HUD marks it, the reminders name it)?
local function hurtsNow(name, c)
    local d = def(name)
    if name == 'infection' then return (c.stage or 0) >= (d.damageFromStage or 99) and (d.damage or 1) > 0 end
    if name == 'bleeding' then return (d.damage or 1) > 0 end
    return (d.damage or 0) > 0 or (d.vomitDamage or 0) > 0
end

local function labelOf(name, c)
    local d = def(name)
    if name == 'infection' and c and c.stage then return ('%s (stage %d)'):format(d.label, c.stage) end
    return d.label
end

local function statsOf(name, c)
    local d = def(name)
    if name == 'infection' then
        local s = math.max(0, 1 - (d.staminaPerStage or 0) * (c.stage or 1))
        return { stamina = s }
    end
    if c.treated and d.treatedStats then return d.treatedStats end
    return d.stats or {}
end

local function screenOf(name, c)
    local d = def(name)
    if not d.screen then return nil, 0 end
    if name == 'infection' then return d.screen, math.min(1, (d.strengthPerStage or 0.15) * (c.stage or 1)) end
    if c.treated and d.treatedScreen ~= nil then return d.screen, d.treatedScreen end
    return d.screen, d.strength or 0.5
end

-- The symptoms that last (stat multipliers, screen effect, looping sound). Only what the player's game accepted is
-- remembered: a player who is not in the world yet gets them when they spawn (playerSpawned below).
local function applyLasting(src, name, c)
    local d = def(name)
    local applied = c.applied or {}
    for stat in pairs(applied.stats or {}) do call('ClearPlayerStatModifier', src, statId(name, stat)) end
    local stats = {}
    for stat, mult in pairs(statsOf(name, c)) do
        if mult ~= 1 and call('SetPlayerStatModifier', src, statId(name, stat), stat, mult) == true then stats[stat] = true end
    end
    local screen, strength = screenOf(name, c)
    local shown = nil
    if screen and strength > 0 then
        if call('PlayPlayerScreenEffect', src, screen, strength, 0, 2) == true then shown = screen end
    elseif applied.screen then
        call('StopPlayerScreenEffect', src, applied.screen, 2)
    end
    local loop = applied.loop
    if d.loopSound and not loop and call('PlayPlayerSound', src, d.loopSound, { loop = true }) == true then loop = d.loopSound end
    c.applied = { stats = stats, screen = shown, loop = loop }
end

local function clearLasting(src, name, c)
    local applied = c.applied or {}
    for stat in pairs(applied.stats or {}) do call('ClearPlayerStatModifier', src, statId(name, stat)) end
    if applied.screen then
        local still = false
        for other, oc in pairs(players[src] and players[src].c or {}) do
            if other ~= name and oc.applied and oc.applied.screen == applied.screen then still = true end
        end
        if not still then call('StopPlayerScreenEffect', src, applied.screen, 2) end
    end
    if applied.loop then call('StopPlayerSound', src, applied.loop) end
    c.applied = nil
end

-- Kept per character, with every clock as seconds left: time offline does not count, a relog or an ensure goes on
-- where it was (the infection's next stage included).
local function snapshot(p)
    local now = os.time()
    local function rel(t) return t and math.max(0, t - now) or nil end
    local out = {}
    for name, c in pairs(p.c) do
        out[name] = { stage = c.stage, left = c.left, treated = c.treated, cast = c.cast,
            pausedUntil = rel(c.pausedUntil), curing = rel(c.curing), nextStage = rel(c.nextStage) }
    end
    return out
end

local function save(src)
    local p = players[src]
    if p and p.id then SetPlayerData(p.id, 'conditions', snapshot(p)) end
end

-- What the HUD shows of a time left (orp-hud: whole minutes, then seconds), so the list is sent again when that changes.
local function shownLeft(left)
    if not left or left <= 0 then return '' end
    local m = math.floor(math.floor(left) / 60)
    if m > 0 then return m .. 'm' end
    return math.ceil(math.floor(left)) .. 's'
end

local function listOf(p)
    local list = {}
    for name, c in pairs(p.c) do
        local d = def(name)
        list[#list + 1] = {
            name = name, label = d.label, kind = d.kind, icon = d.icon, stage = c.stage,
            maxStage = d.maxStage, left = c.left and c.left > 0 and math.floor(c.left) or nil, treated = c.treated == true,
            hurts = hurtsNow(name, c) or nil,
        }
    end
    table.sort(list, function(a, b) return a.label < b.label end)
    return list
end

local function signature(list)
    local parts = {}
    for _, e in ipairs(list) do
        parts[#parts + 1] = table.concat({ e.name, tostring(e.stage), shownLeft(e.left), tostring(e.treated), tostring(e.hurts) }, ':')
    end
    return table.concat(parts, '|')
end

local function publish(src)
    local p = players[src]
    if not p then return end
    local list = listOf(p)
    p.shown = signature(list)
    TriggerClientEvent('orp-health:status', src, list)
end

local function remind(src, p, name, c)
    local every = tonumber(Config.RemindSeconds) or 45
    if every <= 0 then return end
    p.reminded = p.reminded or {}
    local now = os.time()
    if p.reminded[name] and now - p.reminded[name] < every then return end
    p.reminded[name] = now
    notify(src, ('%s takes your health. %s'):format(labelOf(name, c), helpOf(name)), 'error', 8)
end

-- Health taken by a condition. Not from a downed player: orp-ems counts their time on the downed screen, and more
-- damage would end it early without a word.
local function hurt(src, amount, kind, name)
    amount = math.floor(amount or 0)
    if amount < 1 then return end
    if call('IsPlayerDowned', src) == true then return end
    local p = players[src]
    local c = p and name and p.c[name]
    ownDamage[src] = { until_ = os.clock() + 3, kind = kind or 'bloodLoss' }
    call('DamagePlayer', src, amount, kind or 'bloodLoss')
    if c then
        p.harm = { label = labelOf(name, c), t = os.time() }
        remind(src, p, name, c)
    end
end

local function remove(src, name, why)
    local p = players[src]
    local c = p and p.c[name]
    if not c then return false end
    clearLasting(src, name, c)
    p.c[name] = nil
    if p.reminded then p.reminded[name] = nil end
    save(src)
    publish(src)
    if why then notify(src, ('%s: %s'):format(def(name).label, why), 'success') end
    TriggerEvent('orp-health:changed', src, name, false)
    return true
end

local function add(src, name, opts)
    local d = def(name)
    local p = players[src]
    if not d or not p then return false, 'unknown condition or player' end
    opts = opts or {}
    local c = p.c[name]
    if c then
        if name == 'infection' then return true, 'already infected' end
        if d.seconds and d.seconds > 0 then c.left = math.max(c.left or 0, d.seconds) end
        if name == 'sprain' and opts.worse and def('fracture') then remove(src, 'sprain') return add(src, 'fracture') end
        save(src)
        publish(src)
        return true
    end
    if name == 'sprain' and p.c.fracture then return true, 'already broken' end
    if name == 'fracture' and p.c.sprain then remove(src, 'sprain') end
    c = { stage = name == 'infection' and 1 or nil, since = os.time(), left = (d.seconds or 0) > 0 and d.seconds or nil }
    if opts.restore then
        for k, v in pairs(opts.restore) do c[k] = v end
        if c.pausedUntil then c.pausedUntil = os.time() + c.pausedUntil end
        if c.curing then c.curing = os.time() + c.curing end
        if c.nextStage then c.nextStage = os.time() + c.nextStage end
    end
    if name == 'infection' and not c.nextStage then c.nextStage = os.time() + (d.stageSeconds or 600) end
    p.c[name] = c
    applyLasting(src, name, c)
    if not opts.restore then
        if name == 'fracture' then call('RagdollPlayer', src, d.fallSeconds or 1.5) end
        if name == 'concussion' then call('RagdollPlayer', src, d.dizzySeconds or 2) end
        local pain = voice(src, d.painSound or 'player1painlg')
        if pain then call('PlayPlayerSound', src, pain, { nearby = true }) end
        local harm = type(d.harm) == 'string' and d.harm ~= '' and (d.harm .. ' ') or ''
        notify(src, ('%s: %s%s'):format(d.label, harm, helpOf(name)), 'error', 10)
        log(('%s: %s'):format(tostring(p.id), name))
        save(src)
    end
    publish(src)
    TriggerEvent('orp-health:changed', src, name, true)
    return true
end

local function stage(src, c, to)
    local d = def('infection')
    to = math.max(0, math.min(d.maxStage or 4, to))
    if to == 0 then return remove(src, 'infection', 'cured') end
    if to == c.stage then return end
    local worse = to > c.stage
    c.stage = to
    c.nextStage = os.time() + (d.stageSeconds or 600)
    applyLasting(src, 'infection', c)
    save(src)
    publish(src)
    if worse then
        local hurts = to >= (d.damageFromStage or 99)
        notify(src, ('Infection: stage %d of %d%s. %s'):format(to, d.maxStage or 4, hurts and ', it takes your health now' or '', helpOf('infection')), 'error', 10)
    end
end

-- Would this item change anything about this condition? Nothing is used (or taken from a medic) for nothing.
local function helps(name, c, item)
    local d = def(name)
    if not c or not d or not inList(d.cures, item) then return false end
    if name == 'sprain' or name == 'concussion' then return not c.treated end
    if name == 'fracture' then
        if item == 'medicalPlasterCast' then return not c.cast end
        return not c.treated
    end
    if name == 'infection' then
        if item == 'drugAntibiotics' then return not c.curing end
        return true   -- herbal antibiotics: one stage less, and a pause
    end
    return true       -- bleeding, dysentery, food poisoning end with any of their cures
end

local function treat(src, name, item)
    local p = players[src]
    local c = p and p.c[name]
    local d = def(name)
    if not helps(name, c, item) then return false end
    if name == 'bleeding' or name == 'dysentery' or name == 'foodPoisoning' then
        remove(src, name, 'treated')
    elseif name == 'sprain' then
        c.treated = true
        c.left = math.max(10, (c.left or d.seconds or 300) * (d.treatedSeconds or 0.5))
        applyLasting(src, name, c)
        notify(src, 'Sprained leg: splinted', 'success')
    elseif name == 'fracture' then
        local cast = item == 'medicalPlasterCast'
        local seconds = cast and (d.castSeconds or d.healSeconds) or d.healSeconds
        c.treated = true
        if cast then c.cast = true end
        c.left = math.min(c.left and c.left > 0 and c.left or math.huge, seconds or 900)
        applyLasting(src, name, c)
        notify(src, cast and 'Broken leg: in a cast' or 'Broken leg: splinted', 'success')
    elseif name == 'concussion' then
        c.treated = true
        applyLasting(src, name, c)
        notify(src, 'Concussion: the painkillers help', 'success')
    elseif name == 'infection' then
        if item == 'drugAntibiotics' then
            c.curing = os.time() + (d.cureSeconds or 120)
            c.treated = true
            notify(src, 'Infection: the antibiotics start to work', 'success')
        else
            c.pausedUntil = os.time() + (d.herbalPauseSeconds or 600)
            c.treated = true
            notify(src, 'Infection: the herbal antibiotics slow it down', 'success')
            stage(src, c, c.stage - 1)
            if not p.c.infection then return true end
        end
    else
        return false
    end
    if p.c[name] then save(src) publish(src) end
    log(('%s: %s treated with %s'):format(tostring(p.id), name, item))
    return true
end

local function treatWithItem(src, item)
    local p = players[src]
    if not p then return false end
    local done = false
    local names = {}
    for name in pairs(p.c) do names[#names + 1] = name end
    for _, name in ipairs(names) do
        if treat(src, name, item) then done = true end
    end
    return done
end

local function catch(src, name, chance)
    if chance and math.random() > chance then return false end
    return add(src, name)
end

local function onHit(src, hit)
    local p = players[src]
    if not p or type(hit) ~= 'table' then return end
    local own = ownDamage[src]
    if own and os.clock() < own.until_ and hit.type == own.kind then return end
    local amount, kind, part = tonumber(hit.amount) or 0, hit.type, tostring(hit.bodyPart or '')
    local causes = Config.Causes
    local legs = part:find('Leg') ~= nil or part:find('leg') ~= nil or part:find('Foot') ~= nil
    local head = part:find('Head') ~= nil or part:find('head') ~= nil
    local b = causes.bleeding
    if b and inList(b.types, kind) and amount >= (b.minDamage or 0) then
        catch(src, 'bleeding', hit.critical and b.critical or b.chance)
    end
    local f = causes.fall
    if f and kind == 'falling' and amount >= (f.minDamage or 0) then
        if amount >= (f.breakDamage or math.huge) and math.random() <= (f.breakChance or 0) then add(src, 'fracture')
        else catch(src, 'sprain', f.chance) end
    end
    local l = causes.legHit
    if l and legs and inList(l.types, kind) and amount >= (l.minDamage or 0) then catch(src, 'fracture', l.chance) end
    local h = causes.headHit
    if h and head and inList(h.types, kind) and (amount >= (h.minDamage or 0) or hit.critical) then
        catch(src, 'concussion', hit.critical and h.critical or h.chance)
    end
    local i = causes.infection
    if i and not hit.attackerIsPlayer and startsWithAny(hit.attackerClass, i.attackers) then
        catch(src, 'infection', hit.critical and i.critical or i.chance)
    end
end

local function tickOne(src, name, c, dt, now)
    local d = def(name)
    if c.left then
        c.left = c.left - dt
        if c.left <= 0 then remove(src, name, 'gone') return end
    end
    if name == 'infection' then
        if c.curing and now >= c.curing then remove(src, name, 'cured') return end
        if not c.curing and now >= (c.nextStage or now) and not (c.pausedUntil and now < c.pausedUntil) then
            if c.stage < (d.maxStage or 4) then stage(src, c, c.stage + 1) else c.nextStage = now + (d.stageSeconds or 600) end
        end
        if c.stage >= (d.damageFromStage or 99) then
            c.acc = (c.acc or 0) + dt
            if c.acc >= (d.damageEvery or 8) then c.acc = 0 hurt(src, d.damage or 1, 'disease', name) end
        end
        if d.coughChance and math.random() < d.coughChance * c.stage / 2 then call('PlayPlayerSound', src, voice(src, d.coughSound), { nearby = true }) end
    end
    if name == 'bleeding' then
        c.acc = (c.acc or 0) + dt
        if c.acc >= (d.damageEvery or 4) then c.acc = 0 hurt(src, d.damage or 1, 'bloodLoss', name) end
    end
    if d.painChance and math.random() < d.painChance then call('PlayPlayerSound', src, voice(src, d.painSound), { nearby = true }) end
    if name == 'fracture' and not c.treated and d.fallChance and math.random() < d.fallChance then call('RagdollPlayer', src, d.fallSeconds or 1.5) end
    if name == 'concussion' and not c.treated and d.dizzyChance and math.random() < d.dizzyChance then call('RagdollPlayer', src, d.dizzySeconds or 2) end
    if d.vomitChance and math.random() < d.vomitChance then
        call('PlayPlayerSound', src, voice(src, d.vomitSound), { nearby = true })
        hurt(src, d.vomitDamage or 0, 'toxic', name)
    end
end

local function tickPlayer(src, p, dt)
    local now = os.time()
    local names = {}
    for name in pairs(p.c) do names[#names + 1] = name end
    for _, name in ipairs(names) do
        local c = p.c[name]
        if c then tickOne(src, name, c, dt, now) end
    end
    if players[src] == p and signature(listOf(p)) ~= p.shown then publish(src) end
end

local lastTick = os.clock()
local function tick()
    local now = os.clock()
    local dt = math.max(0, now - lastTick)
    lastTick = now
    local list = {}
    for src, p in pairs(players) do list[#list + 1] = { src, p } end
    for _, e in ipairs(list) do
        local src, p = e[1], e[2]
        if players[src] == p and next(p.c) then
            local ok, err = pcall(tickPlayer, src, p, dt)
            if not ok then print('tick: ' .. tostring(err)) end
        end
    end
    SetTimeout(math.floor((Config.TickSeconds or 2) * 1000), tick)
end

local function isFemale(id, char)
    if type(char) == 'table' then
        if type(char.info) == 'table' and char.info.male == false then return true end
        if char.male == false then return true end
    end
    local ok, look = pcall(function() return exports['orp-identity']:GetLook(id) end)
    return ok and type(look) == 'table' and look.male == false
end

-- A character is loaded (joining, another character chosen, an ensure). The one played until now is saved first,
-- with the time it had left, and its symptoms go; the next one's come back.
local function load(src, char)
    local id = charId(src)
    if not id then return end
    local old = players[src]
    if old then
        save(src)
        for name, c in pairs(old.c) do clearLasting(src, name, c) end
    end
    players[src] = { id = id, c = {}, female = isFemale(id, char) }
    local saved = GetPlayerData(id, 'conditions')
    if type(saved) == 'table' then
        for name, c in pairs(saved) do if def(name) and type(c) == 'table' then add(src, name, { restore = c }) end end
    end
    publish(src)
end

-- In the world again (joined, respawned): the lasting symptoms are put on again, the looping sound once.
local function reapply(src)
    local p = players[src]
    if not p then return end
    for name, c in pairs(p.c) do
        local a = c.applied
        if a and a.loop then call('StopPlayerSound', src, a.loop) a.loop = nil end
        applyLasting(src, name, c)
    end
end

local function clearAll(src, why)
    local p = players[src]
    if not p then return end
    local names = {}
    for name in pairs(p.c) do names[#names + 1] = name end
    for _, name in ipairs(names) do remove(src, name, nil) end
    if why then save(src) end
end

local function distance(a, b)
    local pa, pb = GetPlayer(a), GetPlayer(b)
    if not pa or not pb or not pa.position or not pb.position then return math.huge end
    local dx, dy, dz = pa.position.x - pb.position.x, pa.position.y - pb.position.y, pa.position.z - pb.position.z
    return math.sqrt(dx * dx + dy * dy + dz * dz)
end

local function isMedic(src)
    return core:GetCharacter(src) ~= nil and core:GetJob(src).name == Config.MedicJob and core:IsOnDuty(src) == true
end

local function describe(src)
    local p = players[src]
    if not p or not next(p.c) then return 'healthy' end
    local parts = {}
    for name, c in pairs(p.c) do
        local d = def(name)
        local s = d.label
        if c.stage then s = s .. ' ' .. c.stage end
        if c.treated then s = s .. ' (treated)' end
        parts[#parts + 1] = s
    end
    table.sort(parts)
    return table.concat(parts, ', ')
end

-- The patient pays in whole dollars, and the EMS account gets only what was really paid.
local function settle(target)
    local fee = math.floor(tonumber(Config.TreatFee) or 0)
    fee = math.min(fee, math.floor(tonumber(core:GetMoney(target, 'bank')) or 0))
    if fee <= 0 then return 0 end
    if not core:RemoveMoney(target, 'bank', fee, 'treatment') then return 0 end
    core:AddSocietyMoney(Config.MedicJob, fee, 'treatment')
    notify(target, ('Medical treatment: $%d from your bank.'):format(fee), 'info')
    return fee
end

-- For each condition, the cure items that would still change something, the strongest first.
local function usefulCures(p)
    local plan = {}
    local names = {}
    for name in pairs(p.c) do names[#names + 1] = name end
    table.sort(names)
    for _, name in ipairs(names) do
        local d, c = def(name), p.c[name]
        local items = {}
        for k = #d.cures, 1, -1 do
            if helps(name, c, d.cures[k]) then items[#items + 1] = d.cures[k] end
        end
        if #items > 0 then plan[#plan + 1] = { name = name, items = items } end
    end
    return plan
end

local function medicTreat(medic, target)
    if not isMedic(medic) then return false, 'Only for EMS on duty.' end
    if not players[target] then return false, 'Unknown patient.' end
    if distance(medic, target) > (Config.TreatDistance or 4) then return false, 'Too far away.' end
    local p = players[target]
    if not next(p.c) then return false, 'The patient is healthy.' end
    if treating[target] then return false, 'The patient is being treated already.' end
    local plan = usefulCures(p)
    if #plan == 0 then return false, 'Everything is treated already.' end
    if not Config.MedicNeedsItems then
        for _, step in ipairs(plan) do treat(target, step.name, step.items[1]) end
        settle(target)
        notify(medic, ('Treated: patient now %s'):format(describe(target)), 'success')
        return true, describe(target)
    end
    local token = {}
    treating[target] = token
    SetTimeout(30000, function() if treating[target] == token then treating[target] = nil end end)
    local function finish(any)
        if treating[target] == token then treating[target] = nil end
        if any then settle(target) end
        notify(medic, any and ('Treated: patient now %s'):format(describe(target)) or 'You carry nothing that helps.', any and 'success' or 'error')
    end
    local function nextOne(i, any)
        local step = plan[i]
        if not step then return finish(any) end
        local function try(k)
            local item = step.items[k]
            local pt = players[target]
            if not item or pt ~= p or not helps(step.name, p.c[step.name], item) then return nextOne(i + 1, any) end
            TakeItem(medic, item, 1, function(ok)
                if ok and players[target] == p and treat(target, step.name, item) then return nextOne(i + 1, true) end
                if ok then GiveItem(medic, item, 1) end
                try(k + 1)
            end)
        end
        try(1)
    end
    nextOne(1, false)
    return true, 'treating'
end

RegisterNetEvent('orp-health:used', function(item, consumed)
    local source = source
    local p = players[source]
    if not p or type(item) ~= 'string' or consumed == false then return end
    local now = os.clock()
    if p.lastUse and now - p.lastUse < 0.5 then return end
    p.lastUse = now
    treatWithItem(source, item)
    local f = Config.Causes.food and Config.Causes.food[item]
    if f and def(f.illness) then catch(source, f.illness, f.chance) end
end)

RegisterNetEvent('orp-health:ready', function()
    local source = source
    if not players[source] then load(source, core:GetCharacter(source)) else publish(source) end
end)

AddEventHandler('playerDamaged', function(player, hit)
    if player and players[player.source] then onHit(player.source, hit) end
end)

AddEventHandler('orp:playerLoaded', function(src, char) load(src, char) end)

AddEventHandler('playerSpawned', function(player)
    if player and players[player.source] then reapply(player.source) end
end)

AddEventHandler('playerDied', function(player)
    if Config.ClearOnDeath and player then clearAll(player.source, true) end
end)

AddEventHandler('playerDropped', function(player)
    local src = player and player.source
    if not src then return end
    treating[src] = nil
    if not players[src] then return end
    save(src)
    players[src], ownDamage[src] = nil, nil
end)

RegisterCommand('health', function(source)
    if source <= 0 then return end
    notify(source, 'You: ' .. describe(source), 'info', 8)
end, { help = 'Your injuries and illnesses' })

RegisterCommand('diagnose', function(source, args)
    local target = tonumber(args[1] or '')
    if not isMedic(source) then return notify(source, 'Only for EMS on duty.', 'error') end
    if not target or not players[target] then return notify(source, 'Usage: /diagnose <player id>', 'error') end
    if distance(source, target) > (Config.TreatDistance or 4) then return notify(source, 'Too far away.', 'error') end
    notify(source, ('Patient %d: %s'):format(target, describe(target)), 'info', 8)
end, { help = 'EMS: what is wrong with a patient' })

RegisterCommand('treat', function(source, args)
    local target = tonumber(args[1] or '')
    if not target then return notify(source, 'Usage: /treat <player id>', 'error') end
    local ok, msg = medicTreat(source, target)
    if not ok then notify(source, msg, 'error') end
end, { help = 'EMS: treat a patient with the items you carry' })

RegisterCommand('cure', function(source, args)
    -- staff: take away every injury and illness (yourself, or a player by id)
    local target = tonumber(args[1] or '') or source
    if target <= 0 or not players[target] then
        if source > 0 then notify(source, 'Usage: /cure [player id]', 'error') end
        return
    end
    clearAll(target, true)
    publish(target)
    if source > 0 then notify(source, target == source and 'You are cured.' or ('Player %d is cured.'):format(target), 'success') end
    if target ~= source then notify(target, 'A staff member cured you.', 'success') end
end, true)

AddEventHandler('onResourceStart', function(name)
    if name ~= NAME then return end
    if Config.ReplaceGameConditions then
        local fn = native('SetWorldSystem')
        local ok = fn and pcall(fn, 'injuries', false) and pcall(fn, 'illnesses', false)
        if not ok then print('the game\'s own injuries cannot be switched off by this Day8Core; both run side by side') end
    end
    local missing = {}
    for _, n in ipairs({ 'RagdollPlayer', 'DamagePlayer', 'PlayPlayerScreenEffect', 'PlayPlayerSound', 'SetPlayerStatModifier' }) do
        if not native(n) then missing[#missing + 1] = n end
    end
    if #missing > 0 then print('waiting for Day8 natives: ' .. table.concat(missing, ', ') .. ' (symptoms are partly missing until then)') end
    for _, p in ipairs(core:GetOnlinePlayers()) do load(p.source, core:GetCharacter(p.source)) end
    SetTimeout(math.floor((Config.TickSeconds or 2) * 1000), tick)
end)

AddEventHandler('onResourceStop', function(name)
    if name ~= NAME then return end
    for src in pairs(players) do save(src) end
    if Config.ReplaceGameConditions then
        call('ResetWorldSystem', 'injuries')
        call('ResetWorldSystem', 'illnesses')
    end
end)

exports('GetConditions', function(src)
    local p = players[src]
    if not p then return nil end
    return snapshot(p)
end)
exports('HasCondition', function(src, name) return players[src] ~= nil and players[src].c[name] ~= nil end)
exports('AddCondition', function(src, name) return add(src, name) end)
exports('CureCondition', function(src, name) return remove(src, name, 'cured') end)
exports('TreatWithItem', treatWithItem)
exports('Treat', medicTreat)
exports('Describe', describe)
-- What of orp-health took this player's health last, within the given seconds (default 15): for a death cause.
exports('GetLastHarm', function(src, seconds)
    local p = players[src]
    local h = p and p.harm
    if not h or os.time() - h.t > (tonumber(seconds) or 15) then return nil end
    return h.label
end)
