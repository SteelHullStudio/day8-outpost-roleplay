local core, dispatch = exports['orp-core'], exports['orp-dispatch']
local calls = {}
local downed = {}
local diedDown = {}   -- [character id] = time: the end of a downed state that the game reports as a death next
local lastHit = {}    -- [source] = the last hit Day8 reported: the cause when nothing killed them outright

local function native(name) return rawget(_G, name) end
local function reply(s, t) if type(s) == 'number' and s > 0 then SendChatMessage(s, t) end end

local function notify(s, t, kind, seconds)
    if type(s) ~= 'number' or s <= 0 then return end
    local n = rawget(_G, 'Notify')
    if n then n(s, t, { type = kind or 'info', seconds = seconds }) else SendChatMessage(s, t) end
end

-- The medics' call for this person ends once there is nothing left to do: revived, respawned, or gone.
local function closeDeathCall(id)
    local call = id and calls[id]
    if not call then return end
    calls[id] = nil
    pcall(function() dispatch:CloseCall(0, call) end)
end
local function cur(n) return '$' .. tostring(math.floor(n)) end

local function charId(player)
    if type(player) == 'string' then return (player:match('^%d+$') or player:match('^%d+#%d+$')) and player or nil end
    if type(player) ~= 'number' or player <= 0 then return nil end
    local byChar = rawget(_G, 'GetPlayerCharacterId')
    if byChar then return byChar(player) end
    local s = GetPlayerSteamId(player)
    return s and (s:gsub('^Steam_', '')) or nil
end

local function sourceOf(id)
    for _, p in ipairs(core:GetOnlinePlayers()) do if p.id == id then return p.source end end
    return nil
end

local function nameOf(id)
    local c = id and core:GetCharacter(id)
    return c and c.name or tostring(id)
end

local function log(message) TriggerEvent('orp:log', 'ems', message, {}) end

local function isMedicOnDuty(player)
    local id = charId(player)
    return id ~= nil and core:GetCharacter(id) ~= nil and core:GetJob(id).name == Config.Job and core:IsOnDuty(id) == true
end

local function teleport(id, pos)
    local f, src = native('SetPlayerPosition'), sourceOf(id)
    if not f or not src or not pos then return false end
    return f(src, pos) == true
end

-- What took them down, in words: for the downed screen, the death notice, the medics' call and the logs.
local DAMAGE = {
    falling = 'a fall', heat = 'fire or heat', cold = 'the cold', radiation = 'radiation', toxic = 'poison',
    disease = 'an illness', infection = 'an infection', bloodLoss = 'blood loss', electrical = 'an electric shock',
    suffocation = 'drowning', bashing = 'a blow', crushing = 'being crushed', piercing = 'a stab or a shot',
    slashing = 'a cut', explosion = 'an explosion', starvation = 'starving', dehydration = 'thirst',
}

local function creature(class)
    class = tostring(class or '')
    if class == '' then return nil end
    if class:find('^animalZombie') then return 'a zombie animal' end
    if class:find('^zombie') then return 'a zombie' end
    local animal = class:match('^animal(%u%l+)')
    if animal then return 'a ' .. animal:lower() end
    return class
end

local buffLabels
local function buffLabel(name)
    if not buffLabels then
        buffLabels = {}
        local all = native('GetGameBuffs')
        local ok, list = pcall(function() return all and all() end)
        for _, b in ipairs(ok and type(list) == 'table' and list or {}) do
            if type(b) == 'table' and b.name then buffLabels[b.name] = b.label end
        end
    end
    return buffLabels[name] or name
end

-- A game buff that wears health down without a hit (starving, dehydrated, burning ...): Config.DeathCauseBuffs, or
-- these when an older config.lua has none.
local CAUSE_BUFFS = {
    '^buffStatusHungry03$', '^buffStatusThirsty03$', '^buffIsOnFire$', '^buffRadiation', '^buffElementFreezing$',
    '^buffElementSweltering$', '^buffDrowning', '^buffInjuryBleeding$', '^buffInternalBleeding$', '^buffInfection0',
    '^buffDysentery01',
}
local function buffCause(src)
    local get = native('GetPlayerBuffs')
    local ok, list = pcall(function() return get and get(src) end)
    if not ok or type(list) ~= 'table' then return nil end
    for _, b in ipairs(list) do
        if type(b) == 'table' and b.game ~= false and not b.hidden then
            for _, pat in ipairs(Config.DeathCauseBuffs or CAUSE_BUFFS) do
                if tostring(b.name):find(pat) then return b.label or buffLabel(b.name) end
            end
        end
    end
    return nil
end

-- The killer when there is one; otherwise the last hit (orp-health names its own: it hurts without an attacker),
-- then a buff that takes health.
local function causeOf(src, killer)
    if type(killer) == 'table' then
        if killer.isPlayer then return 'player ' .. tostring(killer.name or '?') end
        local c = creature(killer.class or killer.name)
        if c then return c end
    end
    local h = lastHit[src]
    if h and os.time() - h.t > 15 then h = nil end
    if h and h.isPlayer then return 'another player' end
    if h and creature(h.class) then return creature(h.class) end
    local ok, harm = pcall(function() return exports['orp-health']:GetLastHarm(src, 15) end)
    if ok and type(harm) == 'string' and harm ~= '' then return harm end
    if h and h.buff then return buffLabel(h.buff) end
    if h and h.type then return DAMAGE[h.type] or tostring(h.type) end
    return buffCause(src) or 'unknown'
end

-- Named at the death itself too: the game's own death screen cannot show it, so a notification and a chat line
-- (which stays) say what it was.
local function tellDeath(src, cause)
    local text = ('You died: %s.'):format(cause or 'unknown')
    notify(src, text, 'error', 15)
    if rawget(_G, 'Notify') then SendChatMessage(src, text) end
end

local function reportDeath(player, pos, cause)
    local id = charId(player)
    if not id or not core:GetCharacter(id) then return false, 'unknown player' end
    SetPlayerData(id, 'lastDeath', { t = os.time(), pos = pos, cause = cause or 'unknown', billed = false })
    log(('%s died (%s)%s'):format(nameOf(id), cause or 'unknown', pos and (' at %d, %d'):format(math.floor(pos.x), math.floor(pos.z)) or ''))
    if not Config.DeathAlert then return true, 0 end
    local ok, callId, count = dispatch:AddCall(Config.Job, id, ('Person down (%s)'):format(cause or 'unknown'), pos, 'down')
    if ok then calls[id] = callId end
    return true, ok and count or 0
end

local function chargeRespawn(player)
    local id = charId(player)
    if not id or not core:GetCharacter(id) then return false, 'unknown player' end
    local d = GetPlayerData(id, 'lastDeath')
    if not d then return false, 'no death to bill' end
    if d.billed or d.revivedBy then return false, 'already settled' end
    local fee = math.min(Config.RespawnFee, core:GetMoney(id, 'bank'))
    if fee > 0 then
        core:RemoveMoney(id, 'bank', fee, 'hospital bill')
        core:AddSocietyMoney(Config.Job, fee, 'hospital bill')
    end
    d.billed, d.fee = true, fee
    SetPlayerData(id, 'lastDeath', d)
    return true, fee
end

local function downedScreen(src, d)
    local set = native('SetDownedScreen')
    local medics = #core:GetPlayersOnDuty(Config.Job)
    local canGo = os.time() >= d.t + Config.BleedOutSeconds
    local lines = {}
    if d.cause then lines[#lines + 1] = 'Cause: ' .. d.cause end
    lines[#lines + 1] = medics > 0 and ('%d medic%s on duty got your position.'):format(medics, medics == 1 and '' or 's') or 'No medics are on duty.'
    lines[#lines + 1] = canGo and 'Hold E to respawn at the hospital.' or 'Wait for EMS.'
    if set then
        set(src, { title = 'You are down', lines = lines,
            timer = canGo and (d.t + Config.MaxDownedSeconds - os.time()) or (d.t + Config.BleedOutSeconds - os.time()),
            timerText = canGo and 'You die in {t}' or 'Respawn possible in {t}' })
    else
        local n = native('Notify')
        local text = 'You are down. ' .. table.concat(lines, ' ')
        if n then n(src, text, { type = 'error', seconds = 10 }) else reply(src, text) end
    end
end

-- Who lies downed is also kept on disk, so an ensure of this resource does not leave them without revive, respawn
-- prompt or bleed-out. An entry only counts while the same account is still on that source and still downed.
local function account(src) return tostring(GetPlayerSteamId(src) or GetPlayerName(src)) end
local function saveDowned(id)
    local d = downed[id]
    if not d then return DeleteResourceKvp('downed:' .. id) end
    SetResourceKvp('downed:' .. id, { t = d.t, src = d.src, pos = d.pos, call = calls[id], account = account(d.src), cause = d.cause })
end

local function clearDowned(id, src)
    local d = downed[id]
    downed[id] = nil
    if d then DeleteResourceKvp('downed:' .. id) end
    if not d then return end
    closeDeathCall(id)
    local clr, ri = native('ClearDownedScreen'), native('RemoveInteraction')
    src = src or d.src
    if src and clr then clr(src) end
    if ri then ri('ems_respawn_' .. tostring(d.src)) end
end

-- Is this still the same person lying down? The game has the last word: whoever is back on their feet by any other
-- way than a medic here is let go, never killed by a timer or a command that is still about their last fall.
local function stillDown(id, d)
    if not d or downed[id] ~= d then return false end
    local isDowned = native('IsPlayerDowned')
    if isDowned and isDowned(d.src) ~= true then clearDowned(id) return false end
    return true
end

local function giveUp(id)
    local d = downed[id]
    if not stillDown(id, d) then return false, 'not downed' end
    if os.time() < d.t + Config.BleedOutSeconds then return false, ('wait %d s for EMS'):format(d.t + Config.BleedOutSeconds - os.time()) end
    local kill = native('KillPlayer')
    if not kill then return false, 'Day8 cannot do this yet' end
    local src = d.src
    clearDowned(id)
    diedDown[id] = os.time()
    kill(src)
    return true
end

local function revive(medic, target)
    local m, t = charId(medic), charId(target)
    if not isMedicOnDuty(m) then return false, 'only for EMS on duty' end
    if not t or t == m then return false, 'not yourself' end
    if not downed[t] then return false, 'not downed' end
    local f, src = native('RevivePlayer'), sourceOf(t)
    if not f then return false, 'Day8 cannot revive players yet' end
    if not src or f(src, Config.ReviveHealth) ~= true then return false, 'revive failed' end
    clearDowned(t, src)
    local fee = math.min(Config.ReviveFee, core:GetMoney(t, 'bank'))
    if fee > 0 then
        core:RemoveMoney(t, 'bank', fee, 'revive')
        core:AddSocietyMoney(Config.Job, fee, 'revive')
    end
    local d = GetPlayerData(t, 'lastDeath') or { t = os.time() }
    d.revivedBy, d.fee = m, fee
    SetPlayerData(t, 'lastDeath', d)
    log(('%s revived %s'):format(nameOf(m), nameOf(t)))
    return true, fee
end

local function takeSupplies(medic, index)
    local id = charId(medic)
    if not isMedicOnDuty(id) then return false, 'only for EMS on duty' end
    local s = Config.Supplies[tonumber(index)]
    if not s then return false, 'no such supply (/supplies)' end
    local last = tonumber(GetResourceKvp('supplied:' .. id))
    if last and os.time() - last < Config.SupplyCooldownMinutes * 60 then
        return false, ('wait %d min'):format(math.ceil((last + Config.SupplyCooldownMinutes * 60 - os.time()) / 60))
    end
    local src = sourceOf(id)
    if not src then return false, 'the medic must be online' end
    local ok, err = core:RemoveSocietyMoney(Config.Job, s.cost, 'supplies ' .. s.item)
    if not ok then return false, 'the EMS account cannot pay (' .. tostring(err) .. ')' end
    local given, gerr = GiveItem(src, s.item, s.count)
    if not given then
        core:AddSocietyMoney(Config.Job, s.cost, 'supplies refund')
        return false, 'could not give the items: ' .. tostring(gerr)
    end
    -- on disk, so a restart does not reset the cooldown
    SetResourceKvp('supplied:' .. id, os.time())
    log(('%s took %s x%d (%s)'):format(nameOf(id), s.item, s.count, cur(s.cost)))
    return true, s
end

local function targetArg(arg)
    local n = tonumber(arg or '')
    if n and GetPlayer(n) then return n end
    return nil
end

local function distance(a, b)
    local pa, pb = GetPlayer(a), GetPlayer(b)
    if not pa or not pb then return math.huge end
    local dx, dy, dz = pa.position.x - pb.position.x, pa.position.y - pb.position.y, pa.position.z - pb.position.z
    return math.sqrt(dx * dx + dy * dy + dz * dz)
end

RegisterCommand('medics', function(source)
    notify(source, ('EMS on duty: %d'):format(#core:GetPlayersOnDuty(Config.Job)))
end, { help = 'How many medics are on duty' })

local function showSupplies(source)
    if not isMedicOnDuty(source) then return notify(source, 'Only for EMS on duty.', 'error') end
    if IsPlayerInZone(source, Config.Hospital.id) then
        local items = {}
        for i, it in ipairs(Config.Supplies) do
            items[#items + 1] = { item = it.item, label = it.item, right = cur(it.cost), description = ('x%d, paid by the EMS account'):format(it.count),
                command = 'takesupplies ' .. i }
        end
        local ok, r = pcall(function() return exports['orp-target']:OpenMenu(source, { title = 'Medical supplies', subtitle = Config.Hospital.label, items = items }) end)
        if ok and r == true then return end
    end
    reply(source, ('[ffd200]Supplies[-] (at the %s, /takesupplies <number>, paid by the EMS account):'):format(Config.Hospital.label))
    for i, s in ipairs(Config.Supplies) do reply(source, ('%d. %s x%d, %s'):format(i, s.item, s.count, cur(s.cost))) end
end

RegisterCommand('supplies', showSupplies, { help = 'Medical supplies medics can take (EMS on duty)' })

local function refreshSupplyPoint()
    local set = native('SetInteractionVisibleTo')
    if set then set('ems_supplies', core:GetPlayersWithJob(Config.Job)) end
    local sm = native('SetMarkerVisibleTo')
    if sm then sm('ems_supplies', core:GetPlayersWithJob(Config.Job)) end
end

AddEventHandler('interactionPressed', function(player, id)
    if id == 'ems_supplies' then showSupplies(player.source) end
end)
AddEventHandler('orp:jobChanged', function() SetTimeout(100, refreshSupplyPoint) end)
AddEventHandler('orp:playerLoaded', function() SetTimeout(100, refreshSupplyPoint) end)

RegisterCommand('takesupplies', function(source, args)
    if not IsPlayerInZone(source, Config.Hospital.id) then return notify(source, 'Only at the ' .. Config.Hospital.label .. '.', 'error') end
    local ok, res = takeSupplies(source, args[1])
    notify(source, ok and ('%s x%d is at your feet.'):format(res.item, res.count) or ('Not taken: ' .. tostring(res)), ok and 'success' or 'error')
end, { help = 'Takes medical supplies (EMS on duty, at the hospital)', params = { { name = 'number', help = 'see /supplies' } } })

RegisterCommand('revive', function(source, args)
    local target = targetArg(args[1])
    if not target then return notify(source, 'Usage: /revive <player id>', 'error') end
    if distance(source, target) > Config.ReviveDistance then return notify(source, 'Too far away.', 'error') end
    local ok, res = revive(source, target)
    if not ok then return notify(source, 'Not revived: ' .. tostring(res), 'error') end
    notify(source, ('%s is revived.'):format(nameOf(charId(target))), 'success')
    notify(target, ('You have been revived.%s'):format(res > 0 and (' Treatment: ' .. cur(res) .. '.') or ''), 'success')
end, { help = 'Revives a downed player next to you (EMS on duty)', params = { { name = 'id' } } })

RegisterCommand('giveup', function(source)
    local ok, err = giveUp(charId(source))
    if not ok then notify(source, 'Not now: ' .. tostring(err), 'error') end
end, { help = 'Respawns at the hospital when downed (after the wait)' })

AddEventHandler('interactionPressed', function(player, iid)
    if iid == 'ems_respawn_' .. tostring(player.source) then giveUp(charId(player.source)) end
end)

-- A death at the end of a downed state (given up, bled out, or more damage) was reported when the player went down.
AddEventHandler('playerDied', function(player, killer)
    local src = player.source
    local id = charId(src)
    if not id then return end
    local ours = diedDown[id] ~= nil and os.time() - diedDown[id] < 30   -- bled out or gave up: told already
    local wasDown = downed[id] ~= nil or ours
    diedDown[id] = nil
    clearDowned(id, src)
    if wasDown then
        if not ours then tellDeath(src, causeOf(src, killer)) end   -- finished off while down
        return
    end
    closeDeathCall(id)
    local cause = causeOf(src, killer)
    tellDeath(src, cause)
    local ok, count = reportDeath(src, player.position, cause)
    if ok and Config.DeathAlert then
        notify(player.source, count > 0 and ('%d medics on duty got your position.'):format(count) or 'No medics are on duty.', count > 0 and 'info' or 'error')
    end
end)

-- Raised for every hit: only what the cause needs is kept.
AddEventHandler('playerDamaged', function(player, hit)
    if type(player) ~= 'table' or type(hit) ~= 'table' or not player.source then return end
    lastHit[player.source] = { t = os.time(), type = hit.type, class = hit.attackerClass, isPlayer = hit.attackerIsPlayer == true, buff = hit.buff }
end)

AddEventHandler('playerDownedMoved', function(player, pos)
    local id = charId(player.source)
    local call = id and calls[id]
    if not call or not downed[id] then return end
    downed[id].pos = pos
    dispatch:MoveCall(call, pos)
end)

-- The bleed-out prompt and the final death, counted from when the player went down (also after a restart).
local function armDowned(id, d)
    local src = d.src
    SetTimeout(math.max(100, (d.t + Config.BleedOutSeconds - os.time()) * 1000), function()
        if not stillDown(id, d) then return end
        local addI = native('AddInteraction')
        if addI then
            local p = GetPlayer(src)
            addI('ems_respawn_' .. src, { pos = p and p.position or d.pos, radius = 3, text = 'Hold {key} to respawn at the hospital', holdMs = 3000, allowDowned = true, visibleTo = { src } })
        end
        downedScreen(src, d)
    end)
    SetTimeout(math.max(100, (d.t + Config.MaxDownedSeconds - os.time()) * 1000), function()
        if not stillDown(id, d) then return end
        local kill = native('KillPlayer')
        clearDowned(id)
        if kill then
            diedDown[id] = os.time()
            notify(src, 'You bled out: nobody helped you in time.', 'error')
            kill(src)
        end
    end)
end

AddEventHandler('playerDowned', function(player, killer)
    local id, src = charId(player.source), player.source
    if not id then return end
    local d = { t = os.time(), pos = player.position, src = src, token = {}, cause = causeOf(src, killer) }
    closeDeathCall(id)   -- going down again before the last call was closed: the medics keep one call per person
    downed[id] = d
    local extend = native('SetDownedTimeout')
    if extend then extend(src, Config.MaxDownedSeconds + 30) end
    reportDeath(src, player.position, d.cause)
    saveDowned(id)
    downedScreen(src, d)
    armDowned(id, d)
end)

-- Back on their feet, whoever did it: a medic here, staff (the heal of orp-admin) or another resource. Without this the
-- bleed-out kept counting and killed a healthy player ten minutes after their fall.
AddEventHandler('playerRevived', function(player)
    local id = charId(player.source)
    if not id or not downed[id] then return end
    clearDowned(id, player.source)
    local d = GetPlayerData(id, 'lastDeath')
    if d and not d.billed and not d.revivedBy then
        d.revivedBy = 'other'   -- a medic's own revive writes their name here
        SetPlayerData(id, 'lastDeath', d)
    end
end)

-- A death always ends at the hospital. During play that happens right at the respawn. A player who joins dead (their
-- save says so) or who left while downed is settled once their character is chosen: through orp-spawn (which then
-- offers only the hospital) or, without it, here.
local chosen, deadOnJoin = {}, {}
local PENDING = 'hospitalPending'

local function spawnMenuTakesOver()
    local ok, yes = pcall(function() return exports['orp-spawn']:HandlesSpawn() end)
    return ok and yes == true
end

local function hospitalRespawn(src, fresh)
    local id = charId(src)
    if not id or not core:GetCharacter(id) then return false, 'unknown player' end
    clearDowned(id, src)
    DeletePlayerData(id, PENDING)
    if fresh then
        -- the death happened while the server could not see it: record one so the bill and the logs have it
        local d = GetPlayerData(id, 'lastDeath')
        if not d or d.billed or d.revivedBy then SetPlayerData(id, 'lastDeath', { t = os.time(), cause = 'unknown', billed = false }) end
    end
    closeDeathCall(id)
    if Config.RespawnAtHospital then teleport(id, Config.RespawnPoint) end
    local ok, fee = chargeRespawn(id)
    if ok and fee > 0 then notify(src, ('Hospital bill: %s from your bank.'):format(cur(fee))) end
    return true, Config.RespawnPoint
end

-- Has this player picked their character (orp-identity)? Without orp-identity every player has.
local function hasChosen(src)
    if chosen[src] then return true end
    local ok, yes = pcall(function() return exports['orp-identity']:HasChosen(src) end)
    if not ok then return true end
    if yes == true then chosen[src] = true end
    return yes == true
end

local function needsHospital(src)
    if deadOnJoin[src] then return true end
    local id = charId(src)
    return id ~= nil and GetPlayerData(id, PENDING) == true
end

AddEventHandler('playerRespawned', function(player)
    local src = player.source
    if not hasChosen(src) then deadOnJoin[src] = true return end
    hospitalRespawn(src, false)
end)

AddEventHandler('orp:characterChosen', function(src)
    chosen[src] = true
    local id = charId(src)
    if not id then return end
    if deadOnJoin[src] then
        deadOnJoin[src] = nil
        SetPlayerData(id, PENDING, true)
        log(('%s joined dead: to the hospital'):format(nameOf(id)))
    end
    if GetPlayerData(id, PENDING) ~= true or spawnMenuTakesOver() then return end
    SetTimeout(1500, function() if GetPlayer(src) and needsHospital(src) then hospitalRespawn(src, true) end end)
end)

AddEventHandler('playerDropped', function(player)
    local src = player.source
    local id = charId(src)
    if id and downed[id] then SetPlayerData(id, PENDING, true) end   -- left while down: counts as dead
    if id then clearDowned(id, src) closeDeathCall(id) diedDown[id] = nil end
    chosen[src], deadOnJoin[src], lastHit[src] = nil, nil, nil
end)

AddEventHandler('orp:characterDeleted', function(id)
    clearDowned(id)
    DeleteResourceKvp('supplied:' .. id)
    DeletePlayerData(id, 'lastDeath')
end)

AddEventHandler('onResourceStart', function(name, restarted)
    if name ~= GetCurrentResourceName() then return end
    AddZone(Config.Hospital.id, Config.Hospital.shape)
    -- after an ensure, pick the downed players up again; after a server start nobody is downed any more
    local isDowned = native('IsPlayerDowned')
    for _, key in ipairs(GetResourceKvpKeys('downed:') or {}) do
        local id, s = key:sub(8), GetResourceKvp(key)
        local src = type(s) == 'table' and tonumber(s.src) or nil
        if restarted and src and GetPlayer(src) and tostring(charId(src)) == id and account(src) == s.account
            and (not isDowned or isDowned(src) == true) then
            local d = { t = tonumber(s.t) or os.time(), pos = s.pos, src = src, token = {}, cause = type(s.cause) == 'string' and s.cause or nil }
            downed[id], calls[id] = d, s.call
            downedScreen(src, d)
            armDowned(id, d)
        else
            DeleteResourceKvp(key)
        end
    end
    for _, key in ipairs(GetResourceKvpKeys('supplied:') or {}) do
        local t = tonumber(GetResourceKvp(key))
        if not t or os.time() - t >= Config.SupplyCooldownMinutes * 60 then DeleteResourceKvp(key) end
    end
    local add = native('AddInteraction')
    if add and Config.Hospital.SupplyPoint then
        add('ems_supplies', { pos = Config.Hospital.SupplyPoint, radius = 2.5, text = 'Press {key} for medical supplies', visibleTo = {} })
        local mk = rawget(_G, 'AddMarker') if mk then mk('ems_supplies', { pos = { x = (Config.Hospital.SupplyPoint).x, y = (Config.Hospital.SupplyPoint).y - 0.95, z = (Config.Hospital.SupplyPoint).z }, type = 'cylinder', color = { r = 70, g = 140, b = 230, a = 90 }, visibleTo = {} }) end
        SetTimeout(500, refreshSupplyPoint)
    end
    local missing = {}
    for _, n in ipairs({ 'SetPlayerPosition', 'RevivePlayer', 'KillPlayer' }) do
        if not native(n) then missing[#missing + 1] = n end
    end
    print(#missing == 0 and 'ready, with hospital respawn and revives'
        or ('ready; waiting for Day8 natives %s (deaths are vanilla deaths with an alert and a bill until then)'):format(table.concat(missing, ', ')))
end)

exports('IsDowned', function(player) local id = charId(player) return id ~= nil and downed[id] ~= nil end)
exports('Revive', revive)
exports('ReportDeath', reportDeath)
exports('ChargeRespawn', chargeRespawn)
exports('NeedsHospital', needsHospital)
exports('HospitalRespawn', function(src) return hospitalRespawn(src, true) end)
exports('GetRespawnPoint', function() return Config.RespawnPoint end)
exports('GetLastDeath', function(player) local id = charId(player) return id and GetPlayerData(id, 'lastDeath') or nil end)
exports('TakeSupplies', takeSupplies)
exports('GetSupplies', function() return Config.Supplies end)
