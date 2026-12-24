local lastReport = {}
local pendingDeliveries = {}
local deliverySeq = 0
local safePlayers = {}
local pushReports

-- Day8 drops a safe mode when the resource that set it stops, so staff who were in god mode are kept on disk and put
-- back after an ensure. A key only counts while the same account is still on that source.
local function account(src) return GetPlayerSteamId(src) or GetPlayerName(src) end
local function rememberSafe(src, on)
    local key = 'safe:' .. tostring(src)
    if on then SetResourceKvp(key, tostring(account(src))) else DeleteResourceKvp(key) end
end

local COMMON_NEGATIVE_BUFFS = {
    'buffInjuryBleeding',
    'buffInjuryBleedingOne',
    'buffInjuryBleedingTwo',
    'buffLaceration',
    'buffInjuryAbrasion',
    'buffInjuryAbrasionTreated',
    'buffInjuryStunned01',
    'buffInjuryStunned02',
    'buffInjuryStunned03',
    'buffInjuryConcussion',
    'buffLegSprained',
    'buffLegBroken',
    'buffArmSprained',
    'buffArmBroken',
    'buffFatigued',
    'buffInfectionCatch',
    'buffInfectionMain',
    'buffDysenteryCatchFood',
    'buffDysenteryCatchDrink',
    'buffDysenteryMain',
    'buffIsOnFire',
    'buffRadiationPool',
    'buffNearDeathTrauma',
}

local function staffAce() return Config.StaffAce or 'orp.staff' end
local function adminAce() return Config.AdminAce or 'orp.admin' end
local function spawnAce() return Config.SpawnAce or 'orp.admin' end

local function log(category, message, meta)
    print(message)
    TriggerEvent('orp:log', category, message, type(meta) == 'table' and meta or {})
end

local function reply(source, text) SendChatMessage(source, text) end

-- Day8's Notify refuses a text over 200 characters with an error, which stops whatever sent it. fit() keeps the
-- fixed parts of a notice whole and shortens only what a player typed; notify() cuts whatever is still too long.
local NOTICE_MAX = 200
local function fit(head, typed, tail)
    head, typed, tail = tostring(head or ''), tostring(typed or ''), tostring(tail or '')
    local room = NOTICE_MAX - #head - #tail
    if #typed > room then typed = room > 3 and (typed:sub(1, room - 3) .. '...') or '' end
    return head .. typed .. tail
end

local function notify(source, text, kind)
    if type(source) ~= 'number' or source <= 0 then return end
    text = tostring(text)
    if #text > NOTICE_MAX then text = text:sub(1, NOTICE_MAX - 3) .. '...' end
    local ok = pcall(function() exports['orp-core']:Notify(source, text, kind or 'info') end)
    if not ok then
        local fn = rawget(_G, 'Notify')
        if type(fn) == 'function' then
            pcall(fn, source, text, { type = kind or 'info' })
        else
            SendChatMessage(source, text)
        end
    end
end

local function isAdmin(source)
    if source == 0 then return true end
    return IsPlayerAceAllowed(source, adminAce())
end

local function isStaff(source)
    if source == 0 then return true end
    return IsPlayerAceAllowed(source, staffAce()) or IsPlayerAceAllowed(source, adminAce())
end

local function canSpawn(source)
    if source == 0 then return true end
    return IsPlayerAceAllowed(source, spawnAce()) or IsPlayerAceAllowed(source, adminAce())
end

local function name(source)
    local p = GetPlayer(source)
    return p and p.name or ('#' .. tostring(source))
end

-- Giving to everyone at once needs Config.Give.EveryoneAce (or orp.admin) besides the right to spawn items.
local function mayGive(source, everyone)
    local g = Config.Give or {}
    if g.Enabled == false and source ~= 0 then return false end
    if not canSpawn(source) then return false end
    if not everyone or source == 0 then return true end
    return IsPlayerAceAllowed(source, g.EveryoneAce or 'orp.giveall') or IsPlayerAceAllowed(source, adminAce())
end

Give.Setup({
    may = mayGive,
    log = function(source, text, data)
        local who = source == 0 and 'console' or name(source)
        log('admin', ('%s %s'):format(who, text), data)
        local write = rawget(_G, 'LogAdminAction')
        if type(write) == 'function' then pcall(write, source, 'give', text) end
    end,
    tell = function(source, text, kind) notify(source, text, kind) end,
})

local function staffOnline()
    local list = {}
    for _, s in ipairs(GetPlayers()) do
        if isStaff(s) then list[#list + 1] = s end
    end
    return list
end

local function notifyStaff(text)
    for _, s in ipairs(staffOnline()) do reply(s, text) end
end

local function joinArgs(args, from)
    local parts = {}
    for i = from, #args do parts[#parts + 1] = tostring(args[i]) end
    return table.concat(parts, ' ')
end

local function coreExport()
    local ok, c = pcall(function() return exports['orp-core'] end)
    if ok and c then return c end
    return nil
end

local function healthExport()
    local ok, h = pcall(function() return exports['orp-health'] end)
    if ok and h then return h end
    return nil
end

-- exports['x'] is there for any name, running or not: only the resource state says whether d8-weather runs
local function weatherExport()
    local state = rawget(_G, 'GetResourceState')
    if type(state) == 'function' and state('d8-weather') ~= 'started' then return nil end
    local ok, w = pcall(function() return exports['d8-weather'] end)
    if ok and w then return w end
    return nil
end

local function isPlayerSafe(source)
    local fn = rawget(_G, 'IsPlayerSafe')
    if type(fn) == 'function' then
        local ok, v = pcall(fn, source)
        if ok and type(v) == 'boolean' then return v end
    end
    return safePlayers[source] == true
end

local function addReport(source, text)
    local id
    local online = type(source) == 'number' and source > 0 and GetPlayer(source) ~= nil
    local entry = {
        source = online and source or 0,
        steamId = online and GetPlayerSteamId(source) or nil,
        name = online and name(source) or 'console',
        text = text,
        time = os.time(),
    }
    UpdateResourceKvp('reports', function(r)
        r = r or { next = 1, open = {} }
        id = r.next
        r.next = r.next + 1
        entry.id = id
        r.open[tostring(id)] = entry
        local ids = {}
        for k in pairs(r.open) do ids[#ids + 1] = tonumber(k) end
        table.sort(ids)
        while #ids > Config.MaxOpenReports do r.open[tostring(table.remove(ids, 1))] = nil end
        return r
    end)
    pushReports()
    return id
end

local function claimReport(id, staffSource)
    local claimed
    local staffName = name(staffSource)
    UpdateResourceKvp('reports', function(r)
        r = r or { next = 1, open = {} }
        local rep = r.open[tostring(id)]
        if rep then
            rep.claimedBy = staffSource
            rep.claimedName = staffName
            rep.claimedAt = os.time()
            claimed = rep
        end
        return r
    end)
    if claimed then pushReports() end
    return claimed
end

local function closeReport(id)
    local closed
    UpdateResourceKvp('reports', function(r)
        r = r or { next = 1, open = {} }
        closed = r.open[tostring(id)]
        r.open[tostring(id)] = nil
        return r
    end)
    if closed then pushReports() end
    return closed
end

local function openReports()
    local r = GetResourceKvp('reports') or { open = {} }
    local list = {}
    for _, rep in pairs(r.open or {}) do list[#list + 1] = rep end
    table.sort(list, function(a, b) return a.id < b.id end)
    return list
end

-- Reports outlive the reporter's connection (and a restart): their number may belong to another player by now.
local function reporterOnline(r)
    if type(r.source) ~= 'number' or r.source <= 0 or GetPlayer(r.source) == nil then return false end
    return r.steamId == nil or GetPlayerSteamId(r.source) == r.steamId
end

local function reportListForUi()
    local list = openReports()
    local out = {}
    for _, r in ipairs(list) do
        out[#out + 1] = {
            id = r.id,
            source = r.source,
            name = r.name,
            text = r.text,
            time = r.time,
            online = reporterOnline(r),
            claimedName = r.claimedName,
        }
    end
    return out
end

pushReports = function()
    local list = reportListForUi()
    for _, s in ipairs(staffOnline()) do TriggerClientEvent('orp-admin:reports', s, list) end
end

local function tellReporter(r, id, staffSource, note)
    if not reporterOnline(r) then return end
    -- the closing note is shortened to fit the notice; the report keeps it whole
    notify(r.source, fit(('Your report #%d was handled by %s.'):format(id, name(staffSource)), note ~= '' and (' ' .. note) or ''), 'success')
end

local function playerListForUi()
    local c = coreExport()
    local out = {}
    for _, s in ipairs(GetPlayers()) do
        local p = GetPlayer(s)
        local charName, jobId, jobLabel, grade, gradeLabel, cash, bank = nil, 'unemployed', 'Unemployed', 0, '', 0, 0
        if c then
            local okC, ch = pcall(function() return c:GetCharacter(s) end)
            if okC and type(ch) == 'table' then
                charName = ch.name
                if type(ch.accounts) == 'table' then
                    cash = tonumber(ch.accounts.cash) or 0
                    bank = tonumber(ch.accounts.bank) or 0
                end
            end
            local okJ, j = pcall(function() return c:GetJob(s) end)
            if okJ and type(j) == 'table' then
                jobId = j.name or jobId
                jobLabel = j.label or jobId
                grade = tonumber(j.grade) or 0
                gradeLabel = j.gradeLabel or ''
            end
        end
        out[#out + 1] = {
            source = s,
            steamName = p and p.name or ('#' .. tostring(s)),
            charName = charName or (p and p.name) or ('#' .. tostring(s)),
            steamId = GetPlayerSteamId(s) or '',
            job = jobId,
            jobLabel = jobLabel,
            grade = grade,
            gradeLabel = gradeLabel,
            cash = cash,
            bank = bank,
            isStaff = isStaff(s),
        }
    end
    table.sort(out, function(a, b) return a.source < b.source end)
    return out
end

local function jobListForUi()
    local c = coreExport()
    local out = {}
    if not c then return out end
    local ok, jobs = pcall(function() return c:GetJobs() end)
    if not ok or type(jobs) ~= 'table' then return out end
    for id, def in pairs(jobs) do
        local grades = {}
        if type(def.grades) == 'table' then
            for g, gdef in pairs(def.grades) do
                local gn = tonumber(g)
                if gn ~= nil then
                    grades[#grades + 1] = {
                        grade = gn,
                        label = type(gdef) == 'table' and (gdef.label or ('Grade ' .. tostring(gn))) or tostring(gdef),
                    }
                end
            end
            table.sort(grades, function(a, b) return a.grade < b.grade end)
        end
        out[#out + 1] = {
            id = id,
            label = def.label or id,
            grades = grades,
        }
    end
    table.sort(out, function(a, b) return a.label < b.label end)
    return out
end

-- The weather buttons. An older config.default.lua offered cloudy and bloodmoon, which d8-weather does not have: a
-- config.lua that still has exactly that list gets the current one.
local PRESETS = { 'clear', 'rain', 'storm', 'fog', 'snow', 'blizzard', 'sandstorm' }
local OLD_PRESETS = { 'clear', 'cloudy', 'rain', 'storm', 'fog', 'snow', 'bloodmoon' }
local function sameList(a, b)
    if type(a) ~= 'table' or #a ~= #b then return false end
    for i = 1, #b do if a[i] ~= b[i] then return false end end
    return true
end
if sameList(Config.WeatherPresets, OLD_PRESETS) then
    Config.WeatherPresets = PRESETS
    print('WeatherPresets is the old list with cloudy and bloodmoon, which d8-weather does not have; using '
        .. table.concat(PRESETS, ', ') .. '. Set it in config.lua.')
end

local function weatherInfoForUi()
    local presets = {}
    for _, p in ipairs(Config.WeatherPresets or PRESETS) do
        presets[#presets + 1] = tostring(p)
    end
    return {
        available = weatherExport() ~= nil,
        presets = presets,
    }
end

local function buildPanelState(source, requestedTab)
    local perms = {
        staff = isStaff(source),
        admin = isAdmin(source),
        spawn = canSpawn(source),
        giveall = mayGive(source, true),
    }
    local tab = requestedTab
    if tab ~= 'creative' and tab ~= 'players' and tab ~= 'reports' and tab ~= 'tools' then
        tab = perms.spawn and 'creative' or 'players'
    end
    if tab == 'creative' and not perms.spawn then
        tab = 'players'
    end
    return {
        tab = tab,
        selfId = source,
        perms = perms,
        players = playerListForUi(),
        reports = reportListForUi(),
        jobs = jobListForUi(),
        weather = weatherInfoForUi(),
        selfSafe = isPlayerSafe(source),
        config = {
            pageSize = math.max(12, math.min(200, tonumber(Config.PageSize) or 72)),
            maxSpawnCount = math.max(1, tonumber(Config.MaxSpawnCount) or 10000),
            defaultBanDuration = Config.DefaultBanDuration or '7d',
        },
    }
end

local function sendPanelOpen(source, requestedTab)
    if type(source) ~= 'number' or source <= 0 or not GetPlayer(source) then return end
    if not isStaff(source) and not canSpawn(source) then
        notify(source, 'You do not have permission to open the admin menu.', 'error')
        return
    end
    TriggerClientEvent('orp-admin:open', source, buildPanelState(source, requestedTab))
end

local function sendPanelState(source)
    if type(source) ~= 'number' or source <= 0 or not GetPlayer(source) then return end
    if not isStaff(source) and not canSpawn(source) then return end
    TriggerClientEvent('orp-admin:state', source, buildPanelState(source))
end

local function sendActionResult(source, ok, message)
    if type(source) ~= 'number' or source <= 0 or not GetPlayer(source) then return end
    TriggerClientEvent('orp-admin:actionResult', source, { ok = ok == true, message = tostring(message or '') })
end

-- The game did not put the items in the bag: they go to the player's feet, and a refusal reaches whoever spawned them.
local function giveFallback(entry)
    local ok, err = GiveItem(entry.target, entry.item, entry.count, entry.quality > 0 and entry.quality or nil)
    if ok then return end
    print(('orp-admin fallback GiveItem failed (%s x%d -> #%d): %s'):format(entry.item, entry.count, entry.target, tostring(err)))
    notify(entry.admin, ('Could not give %dx %s to %s: %s'):format(entry.count, entry.item, name(entry.target), tostring(err)), 'error')
end

local function teleport(who, pos)
    local setPos = rawget(_G, 'SetPlayerPosition')
    if type(setPos) ~= 'function' then return false, 'Teleport native unavailable.' end
    local fine, ok, err = pcall(setPos, who, { x = pos.x, y = pos.y + 0.5, z = pos.z })
    if not fine then return false, tostring(ok) end
    if ok ~= true then return false, tostring(err or 'Teleport failed.') end
    return true
end

local function ban(target, reason, duration)
    local fine, ok = pcall(BanPlayer, target, reason, duration)
    if not fine then return false, tostring(ok) end
    if ok == false then return false, 'Target player is not online.' end
    return true
end

local function spawnItemForPlayer(adminSource, targetId, itemName, count, quality)
    if not canSpawn(adminSource) then
        return false, 'You do not have permission to spawn items.'
    end
    local target = tonumber(targetId) or 0
    if target == 0 then target = adminSource end
    if target <= 0 or not GetPlayer(target) then
        return false, 'Target player is not online.'
    end
    if type(itemName) ~= 'string' or itemName == '' or #itemName > 128 or not itemName:match('^[%w_%-.:]+$') then
        return false, 'Invalid item name.'
    end
    local maxCount = math.max(1, tonumber(Config.MaxSpawnCount) or 10000)
    local qty = math.floor(tonumber(count) or 1)
    if qty ~= qty or qty < 1 or qty > maxCount then
        return false, ('Count must be between 1 and %d.'):format(maxCount)
    end
    local qual = math.floor(tonumber(quality) or 0)
    if qual ~= qual or qual < 0 then qual = 0 end
    if qual > 6 then qual = 6 end

    deliverySeq = deliverySeq + 1
    local token = ('adm_%d_%d_%d'):format(os.time(), adminSource, deliverySeq)
    local entry = {
        token = token,
        target = target,
        admin = adminSource,
        item = itemName,
        count = qty,
        quality = qual,
        done = false,
    }
    pendingDeliveries[token] = entry

    TriggerClientEvent('orp-admin:deliverItem', target, token, itemName, qty, qual)

    local timeoutMs = math.max(500, tonumber(Config.DeliveryFallbackMs) or 3500)
    SetTimeout(timeoutMs, function()
        local cur = pendingDeliveries[token]
        if not cur or cur.done then return end
        cur.done = true
        pendingDeliveries[token] = nil
        if GetPlayer(cur.target) then giveFallback(cur) end
    end)

    local targetName = name(target)
    local adminName = adminSource == 0 and 'console' or name(adminSource)
    local qText = qual > 0 and (' (Q' .. tostring(qual) .. ')') or ''
    log('admin', ('%s spawned %dx %s%s for %s (#%d)'):format(adminName, qty, itemName, qText, targetName, target), {
        admin = adminSource,
        target = target,
        item = itemName,
        count = qty,
        quality = qual,
    })

    if target ~= adminSource then
        notify(target, ('Staff gave you %dx %s%s.'):format(qty, itemName, qText), 'info')
    end
    return true, ('Spawned %dx %s%s for %s.'):format(qty, itemName, qText, targetName)
end

local function healTarget(adminSource, targetId)
    local target = tonumber(targetId) or 0
    if target == 0 then target = adminSource end
    if target <= 0 or not GetPlayer(target) then return false, 'Target player is not online.' end

    TriggerClientEvent('orp-admin:clientHeal', target)

    local removeBuff = rawget(_G, 'RemovePlayerBuff')
    if type(removeBuff) == 'function' then
        for _, buff in ipairs(COMMON_NEGATIVE_BUFFS) do
            pcall(removeBuff, target, buff)
        end
    end

    local revive = rawget(_G, 'RevivePlayer')
    if type(revive) == 'function' then
        pcall(revive, target)
    end

    local h = healthExport()
    if h then
        -- orp-health gives { [name] = state }
        local okList, conds = pcall(function() return h:GetConditions(target) end)
        if okList and type(conds) == 'table' then
            for cname in pairs(conds) do
                if type(cname) == 'string' and cname ~= '' then
                    pcall(function() h:CureCondition(target, cname) end)
                end
            end
        end
    end

    log('admin', ('%s healed %s (#%d)'):format(name(adminSource), name(target), target))
    if target ~= adminSource then
        notify(target, 'You were healed by staff.', 'success')
    end
    return true, ('Healed %s.'):format(name(target))
end

local DURATION = { ['permanent'] = true }
local function isDuration(s) return type(s) == 'string' and (DURATION[s] or s:match('^%d+[mhdw]$') ~= nil) end

local function announceReport(id, source, text)
    local player = type(source) == 'number' and source > 0 and GetPlayer(source) ~= nil
    local online = #staffOnline()
    notifyStaff(('[ff8800][Report #%d][-] %s: %s'):format(id, player and ('%s (id %d)'):format(name(source), source) or 'console', text))
    log('report', ('#%d by %s (%s): %s%s'):format(id, player and name(source) or 'console', player and GetPlayerSteamId(source) or '?', text,
        online == 0 and ' (no staff online)' or ''))
end

RegisterCommand('report', function(source, args)
    local text = joinArgs(args, 1):sub(1, Config.MaxReportLength)
    if text == '' then return reply(source, 'Usage: /report <what happened>') end
    -- per Steam account: leaving and joining again does not start a new wait
    local now, who = os.time(), tostring(account(source))
    for k, t in pairs(lastReport) do
        if now - t >= Config.ReportCooldown then lastReport[k] = nil end
    end
    if lastReport[who] then
        return reply(source, ('Wait %d s before the next report.'):format(Config.ReportCooldown - (now - lastReport[who])))
    end
    lastReport[who] = now
    local id = addReport(source, text)
    reply(source, ('Report #%d sent to the staff. Thanks.'):format(id))
    announceReport(id, source, text)
end, { help = 'Sends a message to the staff', params = { { name = 'text', help = 'what happened' } } })

RegisterCommand('reports', function(source)
    local list = openReports()
    if #list == 0 then return reply(source, 'No open reports.') end
    for i = 1, math.min(10, #list) do
        local r = list[i]
        reply(source, ('#%d %s (%s): %s'):format(r.id, r.name, reporterOnline(r) and ('id ' .. tostring(r.source)) or 'offline', r.text))
    end
    if #list > 10 then reply(source, ('... and %d more'):format(#list - 10)) end
end, { ace = staffAce(), help = 'Lists open reports' })

RegisterCommand('closereport', function(source, args)
    local id = tonumber(args[1])
    if not id then return reply(source, 'Usage: /closereport <number> [note]') end
    local r = closeReport(id)
    if not r then return reply(source, ('No open report #%d.'):format(id)) end
    local note = joinArgs(args, 2)
    reply(source, ('Report #%d closed.'):format(id))
    tellReporter(r, id, source, note)
    log('admin', ('%s closed report #%d%s'):format(name(source), id, note ~= '' and (': ' .. note) or ''))
end, { ace = staffAce(), help = 'Closes a report', params = { { name = 'number' }, { name = 'note', help = 'optional' } } })

RegisterCommand('staff', function(source)
    local list = staffOnline()
    if #list == 0 then return reply(source, 'No staff online. Use /report; they see it when they join.') end
    local names = {}
    for _, s in ipairs(list) do names[#names + 1] = name(s) end
    reply(source, 'Staff online: ' .. table.concat(names, ', '))
end, { help = 'Shows which staff members are online' })

RegisterCommand('announce', function(source, args)
    local text = joinArgs(args, 1)
    if text == '' then return reply(source, 'Usage: /announce <text>') end
    SendChatMessage(-1, Config.AnnouncePrefix .. text)
    log('admin', ('%s announced: %s'):format(name(source), text))
end, { ace = staffAce(), help = 'Sends an announcement to everyone', params = { { name = 'text' } } })

RegisterCommand('kick', function(source, args)
    local target = tonumber(args[1])
    if not target or not GetPlayer(target) then return reply(source, 'Usage: /kick <player id> <reason>') end
    local reason = joinArgs(args, 2)
    if reason == '' then reason = 'Kicked by the staff' end
    local who = name(target)
    DropPlayer(target, reason)
    reply(source, ('%s kicked.'):format(who))
    log('admin', ('%s kicked %s: %s'):format(name(source), who, reason))
end, { ace = staffAce(), help = 'Kicks a player', params = { { name = 'id' }, { name = 'reason' } } })

RegisterCommand('ban', function(source, args)
    local target = tonumber(args[1])
    if not target or not GetPlayer(target) then return reply(source, 'Usage: /ban <player id> [30m|12h|7d|2w|permanent] <reason>') end
    local duration, from = Config.DefaultBanDuration, 2
    if isDuration(args[2]) then duration, from = args[2], 3 end
    local reason = joinArgs(args, from)
    if reason == '' then return reply(source, 'Give a reason: /ban <id> [duration] <reason>') end
    local who, sid = name(target), GetPlayerSteamId(target)
    local ok, err = ban(target, reason, duration)
    if not ok then return reply(source, ('Could not ban %s: %s'):format(who, err)) end
    reply(source, ('%s banned (%s).'):format(who, duration))
    log('admin', ('%s banned %s (%s) for %s: %s'):format(name(source), who, sid or '?', duration, reason))
end, { ace = adminAce(), help = 'Bans a player', params = { { name = 'id' }, { name = 'duration', help = '30m, 12h, 7d, 2w or permanent' }, { name = 'reason' } } })

RegisterCommand('unban', function(source, args)
    local sid = args[1]
    if not sid then return reply(source, 'Usage: /unban <SteamID64>') end
    local ok = UnbanIdentifier(sid)
    reply(source, ok and 'Unbanned.' or 'No ban found for that Steam id.')
    if ok then log('admin', ('%s unbanned %s'):format(name(source), sid)) end
end, { ace = adminAce(), help = 'Lifts a ban', params = { { name = 'steamid' } } })

RegisterCommand('bans', function(source)
    local bans = GetBans() or {}
    if #bans == 0 then return reply(source, 'No bans.') end
    for i = math.max(1, #bans - 4), #bans do
        local b = bans[i]
        reply(source, ('%s (%s): %s, %s'):format(b.name or '?', b.steamId or '?', b.reason or '',
            b.permanent and 'permanent' or ('until ' .. os.date('%Y-%m-%d %H:%M', tonumber(b.expires) or 0))))
    end
    reply(source, ('%d bans in total.'):format(#bans))
end, { ace = adminAce(), help = 'Shows the last bans' })

local function openCreativeCmd(source)
    if source == 0 then return reply(source, 'This command is in-game only.') end
    if not canSpawn(source) then return notify(source, 'You do not have permission to open the Creative Menu.', 'error') end
    sendPanelOpen(source, 'creative')
end

RegisterCommand('items', openCreativeCmd, { ace = spawnAce(), help = 'Opens the Creative Item Spawn Menu' })
RegisterCommand('spawnmenu', openCreativeCmd, { ace = spawnAce(), help = 'Opens the Creative Item Spawn Menu' })
RegisterCommand('cm', openCreativeCmd, { ace = spawnAce(), help = 'Opens the Creative Item Spawn Menu' })

RegisterCommand('admin', function(source, args)
    if source == 0 then return reply(source, 'This command is in-game only.') end
    if not isStaff(source) and not canSpawn(source) then
        return notify(source, 'You do not have permission to open the Staff Panel.', 'error')
    end
    local arg = type(args[1]) == 'string' and args[1]:lower() or ''
    local tab = 'players'
    if arg == 'items' or arg == 'cm' or arg == 'creative' then
        tab = 'creative'
    elseif arg == 'reports' then
        tab = 'reports'
    elseif arg == 'tools' then
        tab = 'tools'
    end
    sendPanelOpen(source, tab)
end, { ace = staffAce(), help = 'Opens the ORP Staff Panel', params = { { name = 'tab', help = 'players, reports, tools or creative' } } })

RegisterNetEvent('orp-admin:requestOpen', {
    rate = 4,
    burst = 6,
    maxBytes = 128,
    args = { 'string?' },
}, function(tab)
    local source = source
    sendPanelOpen(source, tab)
end)

RegisterNetEvent('orp-admin:requestRefresh', {
    rate = 4,
    burst = 8,
    maxBytes = 64,
    args = {},
}, function()
    local source = source
    sendPanelState(source)
end)

RegisterNetEvent('orp-admin:requestFallbackCatalog', {
    rate = 2,
    burst = 3,
    maxBytes = 64,
    args = {},
}, function()
    local source = source
    if not canSpawn(source) then return end
    TriggerClientEvent('orp-admin:fallbackCatalog', source, AdminFallback.getCatalog())
end)

RegisterNetEvent('orp-admin:spawnItem', {
    rate = 10,
    burst = 20,
    maxBytes = 512,
    args = { 'number', 'string', 'number', 'number?' },
}, function(targetId, itemName, count, quality)
    local source = source
    if targetId == -1 then
        -- Everyone: one player per tick, one line back when all have it
        local ok, msg = Give.Give(source, 'all', itemName, count, quality, function(line, fine) sendActionResult(source, fine, line) end)
        sendActionResult(source, ok, msg)
        return
    end
    local ok, msg = spawnItemForPlayer(source, targetId, itemName, count, quality)
    sendActionResult(source, ok, msg)
end)

-- /giveitem <player | all> <item> [amount] [quality], also from the server console
RegisterCommand('giveitem', function(source, args)
    if source ~= 0 and not mayGive(source, false) then notify(source, 'You may not give items.', 'error') return end
    Give.Command(source, args)
end, { ace = spawnAce(), help = 'Gives an item: /giveitem <player | all> <item> [amount] [quality]' })

RegisterNetEvent('orp-admin:deliverAck', {
    rate = 15,
    burst = 30,
    maxBytes = 256,
    args = { 'string', 'boolean' },
}, function(token, delivered)
    local source = source
    local entry = pendingDeliveries[token]
    if not entry or entry.done or entry.target ~= source then return end
    entry.done = true
    pendingDeliveries[token] = nil
    if not delivered then giveFallback(entry) end
end)

RegisterNetEvent('orp-admin:staffAction', {
    rate = 6,
    burst = 12,
    maxBytes = 1024,
    args = { 'string', 'table?' },
}, function(action, data)
    local source = source
    if not isStaff(source) then
        sendActionResult(source, false, 'Staff permission required.')
        return
    end
    data = type(data) == 'table' and data or {}
    local ok, msg = false, 'Unknown action.'

    if action == 'teleportTo' then
        local target = tonumber(data.target)
        local tp = target and GetPlayer(target)
        if not tp or type(tp.position) ~= 'table' then
            ok, msg = false, 'Target player is not online.'
        else
            local err
            ok, err = teleport(source, tp.position)
            msg = ok and ('Teleported to %s.'):format(name(target)) or err
            if ok then log('admin', ('%s teleported to %s (#%d)'):format(name(source), name(target), target)) end
        end
    elseif action == 'bring' then
        local target = tonumber(data.target)
        local me = GetPlayer(source)
        if not target or not GetPlayer(target) or not me or type(me.position) ~= 'table' then
            ok, msg = false, 'Target player is not online.'
        else
            local err
            ok, err = teleport(target, me.position)
            msg = ok and ('Brought %s to your position.'):format(name(target)) or err
            if ok then
                log('admin', ('%s brought %s (#%d)'):format(name(source), name(target), target))
                notify(target, ('You were teleported by %s.'):format(name(source)), 'info')
            end
        end
    elseif action == 'heal' then
        ok, msg = healTarget(source, tonumber(data.target) or source)
    elseif action == 'giveMoney' then
        if not isAdmin(source) then
            ok, msg = false, 'Admin permission required.'
        else
            local target = tonumber(data.target)
            local account = tostring(data.account or 'cash')
            local amount = math.floor(tonumber(data.amount) or 0)
            local c = coreExport()
            if not c then
                ok, msg = false, 'orp-core is not available.'
            elseif not target or not GetPlayer(target) then
                ok, msg = false, 'Target player is not online.'
            elseif account ~= 'cash' and account ~= 'bank' then
                ok, msg = false, 'Account must be cash or bank.'
            elseif amount < 1 or amount > 10000000 then
                ok, msg = false, 'Amount must be between 1 and 10,000,000.'
            else
                local fine, res, err = pcall(function() return c:AddMoney(target, account, amount, 'admin grant by ' .. name(source)) end)
                if fine and res then
                    ok = true
                    msg = ('Gave $%d (%s) to %s.'):format(amount, account, name(target))
                    log('admin', ('%s gave $%d %s to %s (#%d)'):format(name(source), amount, account, name(target), target))
                    notify(target, ('Staff credited $%d to your %s.'):format(amount, account), 'success')
                else
                    ok = false
                    msg = tostring(err or res or 'Failed to add money.')
                end
            end
        end
    elseif action == 'setJob' then
        if not isAdmin(source) then
            ok, msg = false, 'Admin permission required.'
        else
            local target = tonumber(data.target)
            local jobId = tostring(data.job or '')
            local grade = math.floor(tonumber(data.grade) or 0)
            local c = coreExport()
            if not c then
                ok, msg = false, 'orp-core is not available.'
            elseif not target or not GetPlayer(target) then
                ok, msg = false, 'Target player is not online.'
            elseif jobId == '' then
                ok, msg = false, 'Select a job.'
            else
                local fine, res, err = pcall(function() return c:SetJob(target, jobId, grade) end)
                if fine and res then
                    ok = true
                    msg = ('Set %s job to %s (grade %d).'):format(name(target), jobId, grade)
                    log('admin', ('%s set %s (#%d) job to %s grade %d'):format(name(source), name(target), target, jobId, grade))
                    notify(target, ('Your job was updated to %s (grade %d).'):format(jobId, grade), 'info')
                else
                    ok = false
                    msg = tostring(err or res or 'Failed to set job.')
                end
            end
        end
    elseif action == 'kick' then
        local target = tonumber(data.target)
        local reason = tostring(data.reason or ''):sub(1, 200)
        if reason == '' then reason = 'Kicked by the staff' end
        if not target or not GetPlayer(target) then
            ok, msg = false, 'Target player is not online.'
        else
            local who = name(target)
            DropPlayer(target, reason)
            ok = true
            msg = ('%s kicked.'):format(who)
            log('admin', ('%s kicked %s: %s'):format(name(source), who, reason))
        end
    elseif action == 'ban' then
        if not isAdmin(source) then
            ok, msg = false, 'Admin permission required.'
        else
            local target = tonumber(data.target)
            local duration = tostring(data.duration or Config.DefaultBanDuration or '7d')
            local reason = tostring(data.reason or ''):sub(1, 200)
            if not target or not GetPlayer(target) then
                ok, msg = false, 'Target player is not online.'
            elseif not isDuration(duration) then
                ok, msg = false, 'Invalid ban duration.'
            elseif reason == '' then
                ok, msg = false, 'Ban reason is required.'
            else
                local who, sid = name(target), GetPlayerSteamId(target)
                local err
                ok, err = ban(target, reason, duration)
                msg = ok and ('%s banned (%s).'):format(who, duration) or ('Could not ban %s: %s'):format(who, err)
                if ok then log('admin', ('%s banned %s (%s) for %s: %s'):format(name(source), who, sid or '?', duration, reason)) end
            end
        end
    elseif action == 'claimReport' then
        local id = tonumber(data.reportId)
        local r = id and claimReport(id, source)
        if not r then
            ok, msg = false, 'Report not found.'
        else
            ok = true
            msg = ('Claimed report #%d.'):format(id)
            notifyStaff(('[ff8800][Report #%d][-] claimed by %s.'):format(id, name(source)))
            log('admin', ('%s claimed report #%d'):format(name(source), id))
        end
    elseif action == 'resolveReport' then
        local id = tonumber(data.reportId)
        local note = tostring(data.note or ''):sub(1, 200)
        local r = id and closeReport(id)
        if not r then
            ok, msg = false, 'Report not found.'
        else
            ok = true
            msg = ('Report #%d resolved.'):format(id)
            tellReporter(r, id, source, note)
            log('admin', ('%s closed report #%d%s'):format(name(source), id, note ~= '' and (': ' .. note) or ''))
        end
    elseif action == 'tpReport' then
        local id = tonumber(data.reportId)
        local list = openReports()
        local found
        for _, r in ipairs(list) do
            if r.id == id then found = r; break end
        end
        local tp = found and reporterOnline(found) and GetPlayer(found.source)
        if not found then
            ok, msg = false, 'Report not found.'
        elseif not tp or type(tp.position) ~= 'table' then
            ok, msg = false, 'Reporter is not online.'
        else
            local err
            ok, err = teleport(source, tp.position)
            msg = ok and ('Teleported to %s (report #%d).'):format(found.name, id) or err
            if ok then log('admin', ('%s teleported to report #%d (%s)'):format(name(source), id, found.name)) end
        end
    elseif action == 'announce' then
        local text = tostring(data.text or ''):sub(1, 300)
        if text == '' then
            ok, msg = false, 'Enter an announcement message.'
        else
            SendChatMessage(-1, (Config.AnnouncePrefix or '[ff8800]Announcement:[-] ') .. text)
            ok = true
            msg = 'Announcement sent.'
            log('admin', ('%s announced: %s'):format(name(source), text))
        end
    elseif action == 'toggleSafe' then
        local setSafe = rawget(_G, 'SetPlayerSafe')
        if type(setSafe) ~= 'function' then
            ok, msg = false, 'SetPlayerSafe is not available on this core.'
        else
            local nextOn
            if data.on ~= nil then nextOn = data.on == true else nextOn = not isPlayerSafe(source) end
            local fine, res, err = pcall(setSafe, source, nextOn)
            if fine and res ~= false then
                safePlayers[source] = nextOn
                rememberSafe(source, nextOn)
                ok = true
                msg = nextOn and 'Safe / God mode enabled.' or 'Safe / God mode disabled.'
                log('admin', ('%s %s safe mode'):format(name(source), nextOn and 'enabled' or 'disabled'))
            else
                ok = false
                msg = tostring(fine and (err or 'Safe mode could not be changed.') or res)
            end
        end
    elseif action == 'setWeather' then
        if not isAdmin(source) then
            ok, msg = false, 'Admin permission required.'
        else
            local preset = tostring(data.preset or ''):sub(1, 32)
            local w = weatherExport()
            if not w then
                ok, msg = false, 'd8-weather is not running.'
            elseif preset == '' or preset == 'auto' or preset == 'reset' then
                local fine, res, err = pcall(function() return w:ResetWeather('all') end)
                ok = fine and res ~= false
                msg = ok and 'Weather reset to automatic.' or ('Failed to reset weather: %s'):format(tostring(fine and err or res))
                if ok then log('admin', ('%s reset weather to automatic'):format(name(source))) end
            else
                local fine, res, err = pcall(function() return w:ApplyPreset('all', preset) end)
                ok = fine and res ~= false
                msg = ok and ('Weather set to %s.'):format(preset) or ('Failed to set weather: %s'):format(tostring(fine and err or res))
                if ok then log('admin', ('%s set weather preset to %s'):format(name(source), preset)) end
            end
        end
    end

    sendActionResult(source, ok, msg)
    sendPanelState(source)
end)

-- Staff hear the number of open reports at their first spawn after a join, and at a later spawn (a teleport, a
-- respawn) only when there are more than they were told last; a new report reaches them live (announceReport).
local reportsTold = {}

AddEventHandler('playerSpawned', function(player)
    local src = player.source
    if not isStaff(src) then return end
    local n = #openReports()
    local last = reportsTold[src]
    reportsTold[src] = n
    if n > 0 and (last == nil or n > last) then reply(src, ('[ff8800]%d open report(s).[-] /reports to see them.'):format(n)) end
end)

AddEventHandler('playerDropped', function(player)
    reportsTold[player.source] = nil
    safePlayers[player.source] = nil
    rememberSafe(player.source, false)
    for tok, entry in pairs(pendingDeliveries) do
        if entry.target == player.source then
            entry.done = true
            pendingDeliveries[tok] = nil
        end
    end
end)

AddEventHandler('onResourceStart', function(res)
    if res ~= GetCurrentResourceName() then return end
    local keep = {}
    for _, s in ipairs(GetPlayers() or {}) do keep[tostring(s)] = tostring(account(tonumber(s) or s)) end
    local setSafe = rawget(_G, 'SetPlayerSafe')
    for _, key in ipairs(GetResourceKvpKeys('safe:') or {}) do
        local s = key:match('^safe:(%d+)$')
        local src = tonumber(s)
        if src and keep[s] and keep[s] == tostring(GetResourceKvp(key)) and isStaff(src) and type(setSafe) == 'function'
            and pcall(setSafe, src, true) then
            safePlayers[src] = true
        else
            DeleteResourceKvp(key)
        end
    end
end)

exports('GetOpenReports', openReports)
exports('AddReport', function(source, text)
    text = tostring(text):sub(1, Config.MaxReportLength)
    local id = addReport(source, text)
    announceReport(id, source, text)
    return id
end)
exports('CloseReport', closeReport)
exports('ClaimReport', claimReport)
exports('IsStaff', isStaff)
exports('IsAdmin', isAdmin)
exports('CanSpawn', canSpawn)
exports('SpawnItemForPlayer', spawnItemForPlayer)
