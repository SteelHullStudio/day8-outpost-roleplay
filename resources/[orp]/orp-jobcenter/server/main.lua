local core = exports['orp-core']
local locations = {}
local offers = {}

local function reply(s, t) if type(s) == 'number' and s > 0 then SendChatMessage(s, t) end end

local function notify(s, t, kind)
    if type(s) ~= 'number' or s <= 0 then return end
    local n = rawget(_G, 'Notify')
    if n then n(s, t, { type = kind or 'info' }) else SendChatMessage(s, t) end
end

local function charId(player)
    if type(player) == 'string' then return (player:match('^%d+$') or player:match('^%d+#%d+$')) and player or nil end
    if type(player) ~= 'number' or player <= 0 then return nil end
    local byChar = rawget(_G, 'GetPlayerCharacterId')
    if byChar then return byChar(player) end
    local s = GetPlayerSteamId(player)
    return s and (s:gsub('^Steam_', '')) or nil
end

local function sourceOf(id)
    for _, p in ipairs(core:GetOnlinePlayers()) do
        if p.id == id then return p.source end
    end
    return nil
end

local function nameOf(id)
    local c = core:GetCharacter(id)
    return c and c.name or id
end

local function jobs() return core:GetJobs() end

local function gradeOf(job, grade)
    local j, n = jobs()[job], tonumber(grade)
    if not j or not n then return nil end
    return j.grades[n] or j.grades[tostring(n)]
end

local function publicJob(job)
    for _, p in ipairs(Config.PublicJobs) do
        if p.job == job then return p end
    end
    return nil
end

local function staffKey(job) return 'staff:' .. job end

local function indexAdd(job, id)
    if not job or job == Config.QuitJob.job then return end
    UpdateResourceKvp(staffKey(job), function(t) t = t or {}; t['s' .. id] = true; return t end)
end

local function indexRemove(job, id)
    if not job or job == Config.QuitJob.job then return end
    UpdateResourceKvp(staffKey(job), function(t)
        if t == nil then return nil end
        t['s' .. id] = nil
        return t
    end)
end

AddEventHandler('orp:characterDeleted', function(id)
    offers[id] = nil
    DeletePlayerData(id, 'jobcenter')
end)

AddEventHandler('orp:jobChanged', function(player, job, grade, oldJob)
    local id = charId(player)
    if not id then return end
    if oldJob and oldJob ~= job then indexRemove(oldJob, id) end
    indexAdd(job, id)
end)

local function employees(job)
    local t = GetResourceKvp(staffKey(job)) or {}
    local list, stale = {}, {}
    for key in pairs(t) do
        local id = key:sub(2)
        local j = core:GetCharacter(id) and core:GetJob(id)
        if j and j.name == job then
            list[#list + 1] = { id = id, name = nameOf(id), grade = j.grade, gradeLabel = j.gradeLabel, source = sourceOf(id) }
        else
            stale[#stale + 1] = key
        end
    end
    if #stale > 0 then
        UpdateResourceKvp(staffKey(job), function(s)
            if s == nil then return nil end
            for _, k in ipairs(stale) do s[k] = nil end
            return s
        end)
    end
    table.sort(list, function(a, b) if a.grade ~= b.grade then return a.grade > b.grade end return a.name < b.name end)
    return list
end

local function cooldownLeft(id)
    local d = GetPlayerData(id, 'jobcenter')
    if not d or not d.taken then return 0 end
    return math.max(0, d.taken + Config.ChangeCooldownMinutes * 60 - os.time())
end

local function takeJob(player, job)
    local id = charId(player)
    if not id or not core:GetCharacter(id) then return false, 'no character' end
    local p = publicJob(job)
    if not p then return false, 'not a job you can take here; that job hires through its boss' end
    if not gradeOf(p.job, p.grade) then return false, 'this job does not exist on this server' end
    local cur = core:GetJob(id)
    if cur.name == p.job then return false, 'you already work as ' .. cur.label end
    if cur.name ~= Config.QuitJob.job and not publicJob(cur.name) then
        return false, ('you work as %s; /quitjob first'):format(cur.label)
    end
    local left = cooldownLeft(id)
    if left > 0 then return false, ('you can take a new job in %d min'):format(math.ceil(left / 60)) end
    local ok, err = core:SetJob(id, p.job, p.grade, 'job centre')
    if not ok then return false, err end
    SetPlayerData(id, 'jobcenter', { taken = os.time(), job = p.job })
    return true
end

local function quitJob(player)
    local id = charId(player)
    if not id or not core:GetCharacter(id) then return false, 'no character' end
    local cur = core:GetJob(id)
    if cur.name == Config.QuitJob.job then return false, 'you have no job to quit' end
    offers[id] = nil
    return core:SetJob(id, Config.QuitJob.job, Config.QuitJob.grade, 'quit')
end

local function bossOf(player)
    local id = charId(player)
    if not id or not core:GetCharacter(id) then return nil end
    local j = core:GetJob(id)
    if not j.boss then return nil end
    return { id = id, job = j.name, grade = j.grade, label = j.label }
end

local function employeeOf(boss, target)
    local b = bossOf(boss)
    if not b then return nil, nil, 'only a boss can do that' end
    local id = charId(target)
    if not id or not core:GetCharacter(id) then return nil, nil, 'unknown player' end
    if id == b.id then return nil, nil, 'not yourself' end
    local j = core:GetJob(id)
    if j.name ~= b.job then return nil, nil, 'not one of your employees' end
    if j.grade >= b.grade then return nil, nil, 'only for employees below your own grade' end
    return b, id, j
end

local function offerJob(boss, target, grade)
    local b = bossOf(boss)
    if not b then return false, 'only a boss can hire' end
    grade = tonumber(grade) or 0
    local g = gradeOf(b.job, grade)
    if not g then return false, 'that grade does not exist' end
    if grade >= b.grade then return false, 'you can only hire below your own grade' end
    local id = charId(target)
    if not id or not core:GetCharacter(id) then return false, 'unknown player' end
    if id == b.id then return false, 'not yourself' end
    if core:GetJob(id).name == b.job then return false, 'already works for you; use /promote or /demote' end
    offers[id] = { job = b.job, grade = grade, from = b.id, expires = os.time() + Config.OfferSeconds }
    return true, { job = b.job, label = b.label, grade = grade, gradeLabel = g.label }
end

local function acceptOffer(player)
    local id = charId(player)
    local o = id and offers[id]
    if not o then return false, 'you have no job offer' end
    offers[id] = nil
    if os.time() > o.expires then return false, 'the offer has expired' end
    local b = bossOf(o.from)
    if not b or b.job ~= o.job or o.grade >= b.grade then return false, 'the boss can no longer hire you' end
    local ok, err = core:SetJob(id, o.job, o.grade, 'hired by ' .. o.from)
    if not ok then return false, err end
    return true, o
end

local function declineOffer(player)
    local id = charId(player)
    local o = id and offers[id]
    if not o then return false, 'you have no job offer' end
    offers[id] = nil
    return true, o
end

local function fire(boss, target)
    local b, id, err = employeeOf(boss, target)
    if not b then return false, err end
    offers[id] = nil
    local ok, e = core:SetJob(id, Config.QuitJob.job, Config.QuitJob.grade, 'fired by ' .. b.id)
    if not ok then return false, e end
    return true, id
end

local function changeGrade(boss, target, step)
    local b, id, j = employeeOf(boss, target)
    if not b then return false, j end
    local new = j.grade + step
    local g = gradeOf(b.job, new)
    if not g then return false, step > 0 and 'there is no higher grade' or 'already at the lowest grade' end
    if new >= b.grade then return false, 'you can only promote up to below your own grade' end
    local ok, e = core:SetJob(id, b.job, new, (step > 0 and 'promoted by ' or 'demoted by ') .. b.id)
    if not ok then return false, e end
    return true, { id = id, grade = new, gradeLabel = g.label }
end

local function inCentre(source)
    for id in pairs(locations) do
        if IsPlayerInZone(source, id) then return true end
    end
    return false
end

local function centreHint(source)
    local p, best, bestD = GetPlayer(source), nil, nil
    if p then
        for _, loc in pairs(locations) do
            local c = loc.shape.center or { x = (loc.shape.min.x + loc.shape.max.x) / 2, z = (loc.shape.min.z + loc.shape.max.z) / 2 }
            local d = math.sqrt((p.position.x - c.x) ^ 2 + (p.position.z - c.z) ^ 2)
            if not bestD or d < bestD then best, bestD = loc, d end
        end
    end
    notify(source, best and ('Go to the %s, about %d m away.'):format(best.label, math.floor(bestD)) or 'There is no job centre on this map.', 'error')
end

local function targetArg(arg)
    if not arg then return nil end
    if (arg:match('^%d+$') and #arg >= 15) or arg:match('^%d+#%d+$') then return arg end
    local n = tonumber(arg)
    if n and GetPlayer(n) then return n end
    return nil
end

local function listJobs(source)
    reply(source, '[ffd200]Jobs at the job centre[-] (/takejob <job>):')
    for _, p in ipairs(Config.PublicJobs) do
        local def, g = jobs()[p.job], gradeOf(p.job, p.grade)
        if def and g then reply(source, ('%s (%s, $%d per paycheck): %s'):format(p.job, def.label, g.salary or 0, p.description or '')) end
    end
    local hiring = {}
    for name, def in pairs(jobs()) do
        if not publicJob(name) and name ~= Config.QuitJob.job then hiring[#hiring + 1] = def.label end
    end
    table.sort(hiring)
    if #hiring > 0 then reply(source, 'Hired by their boss: ' .. table.concat(hiring, ', ')) end
end

RegisterCommand('jobs', listJobs, { help = 'Lists the jobs you can take at the job centre' })

RegisterCommand('takejob', function(source, args)
    if not args[1] then return notify(source, 'Usage: /takejob <job> (see /jobs)', 'error') end
    if not inCentre(source) then return centreHint(source) end
    local ok, err = takeJob(source, args[1]:lower())
    if not ok then return notify(source, 'Not hired: ' .. tostring(err), 'error') end
    local j = core:GetJob(source)
    notify(source, ('You now work as %s, %s. /job shows your salary.'):format(j.label, j.gradeLabel), 'success')
end, { help = 'Takes a job (at the job centre)', params = { { name = 'job', help = 'see /jobs' } } })

RegisterCommand('quitjob', function(source)
    local old = core:GetJob(source)
    local ok, err = quitJob(source)
    notify(source, ok and ('You quit your job as %s.'):format(old.label) or ('Not quit: ' .. tostring(err)), ok and 'success' or 'error')
end, { help = 'Quits your job' })

RegisterCommand('hire', function(source, args)
    local target = targetArg(args[1])
    if not target or type(target) ~= 'number' then return notify(source, 'Usage: /hire <player id> [grade] (the player must be online)', 'error') end
    local ok, res = offerJob(source, target, args[2])
    if not ok then return notify(source, 'Not offered: ' .. tostring(res), 'error') end
    local b = GetPlayer(source)
    notify(source, ('Offer sent: %s, %s. It stays open %d s.'):format(res.label, res.gradeLabel, Config.OfferSeconds), 'success')
    notify(target, ('%s offers you a job as %s, %s. /acceptjob or /declinejob'):format(
        nameOf(charId(source)) or (b and b.name) or 'A boss', res.label, res.gradeLabel))
end, { help = 'Offers a player a job in your company (bosses)', params = { { name = 'id' }, { name = 'grade', help = 'optional, default 0' } } })

RegisterCommand('acceptjob', function(source)
    local ok, res = acceptOffer(source)
    if not ok then return notify(source, 'Not hired: ' .. tostring(res), 'error') end
    local j = core:GetJob(source)
    notify(source, ('You now work as %s, %s.'):format(j.label, j.gradeLabel), 'success')
    notify(sourceOf(res.from), ('%s accepted your job offer.'):format(nameOf(charId(source))), 'success')
end, { help = 'Accepts a job offer from a boss' })

RegisterCommand('declinejob', function(source)
    local ok, res = declineOffer(source)
    if not ok then return notify(source, 'Not declined: ' .. tostring(res), 'error') end
    notify(source, 'Offer declined.')
    notify(sourceOf(res.from), ('%s declined your job offer.'):format(nameOf(charId(source))))
end, { help = 'Declines a job offer' })

RegisterCommand('fire', function(source, args)
    local target = targetArg(args[1])
    if not target then return notify(source, 'Usage: /fire <player id or SteamID64> (see /employees)', 'error') end
    local ok, res = fire(source, target)
    if not ok then return notify(source, 'Not fired: ' .. tostring(res), 'error') end
    notify(source, ('%s no longer works for you.'):format(nameOf(res)), 'success')
    notify(sourceOf(res), 'You have been fired.', 'error')
end, { help = 'Fires an employee below your grade (bosses)', params = { { name = 'id' } } })

local function gradeCommand(step)
    return function(source, args)
        local target = targetArg(args[1])
        if not target then return notify(source, ('Usage: /%s <player id or SteamID64>'):format(step > 0 and 'promote' or 'demote'), 'error') end
        local ok, res = changeGrade(source, target, step)
        if not ok then return notify(source, 'Not changed: ' .. tostring(res), 'error') end
        notify(source, ('%s is now %s.'):format(nameOf(res.id), res.gradeLabel), 'success')
        notify(sourceOf(res.id), ('You have been %s to %s.'):format(step > 0 and 'promoted' or 'demoted', res.gradeLabel), step > 0 and 'success' or 'info')
    end
end
RegisterCommand('promote', gradeCommand(1), { help = 'Promotes an employee one grade (bosses)', params = { { name = 'id' } } })
RegisterCommand('demote', gradeCommand(-1), { help = 'Demotes an employee one grade (bosses)', params = { { name = 'id' } } })

RegisterCommand('employees', function(source)
    local b = bossOf(source)
    if not b then return notify(source, 'Only a boss can see the employee list.', 'error') end
    local list = employees(b.job)
    reply(source, ('[ffd200]%s[-]: %d employees'):format(b.label, #list))
    for _, e in ipairs(list) do
        reply(source, ('%s, %s, %s'):format(e.name, e.gradeLabel, e.source and ('online, id ' .. e.source) or ('offline, ' .. e.id)))
    end
end, { help = 'Lists the employees of your company (bosses)' })

AddEventHandler('zoneEnter', function(player, zone)
    local loc = locations[zone]
    if not loc or rawget(_G, 'AddInteraction') then return end
    reply(player.source, ('[ffd200]%s[-]: /jobs, /takejob <job>, /quitjob'):format(loc.label))
end)

local function centreMenu(source, loc)
    local mine = core:GetJob(source)
    local cid = charId(source)
    local wait = cid and cooldownLeft(cid) or 0
    -- a job a boss hired you for is quit first; the job centre does not swap it for a public one
    local hired = mine and mine.name ~= Config.QuitJob.job and not publicJob(mine.name)
    local items = {}
    for _, p in ipairs(Config.PublicJobs) do
        local def, g = jobs()[p.job], gradeOf(p.job, p.grade)
        if def and g then
            local current = mine and mine.name == p.job
            local blocked = not current and (hired or wait > 0)
            items[#items + 1] = { label = def.label, icon = current and '*' or nil, right = ('$%d'):format(g.salary or 0),
                description = current and 'Your job now' or (hired and ('Quit your job as %s first'):format(mine.label))
                    or (wait > 0 and ('You can take a new job in %d min'):format(math.ceil(wait / 60))) or (p.description or ''),
                disabled = (current or blocked) or nil,
                command = 'takejob ' .. p.job, confirm = not current and mine and mine.name ~= Config.QuitJob.job and ('Leave your job as %s?'):format(mine.label) or nil }
        end
    end
    if mine and mine.name ~= Config.QuitJob.job then
        items[#items + 1] = { label = 'Quit my job', icon = 'x', description = mine.label .. ', ' .. (mine.gradeLabel or ''),
            command = 'quitjob', confirm = ('Quit your job as %s?'):format(mine.label) }
    end
    local ok, r = pcall(function()
        return exports['orp-target']:OpenMenu(source, { title = loc.label or 'Job centre',
            subtitle = wait > 0 and ('You can take a new job in %d min'):format(math.ceil(wait / 60)) or 'Salary per paycheck; other jobs hire through their boss',
            items = items })
    end)
    return ok and r == true
end

AddEventHandler('interactionPressed', function(player, id)
    local loc = type(id) == 'string' and locations[id:match('^jc_(.+)$') or '']
    if not loc then return end
    if not centreMenu(player.source, loc) then listJobs(player.source) end
end)

-- Open job offers only live in memory: put on disk when this resource stops and taken back after an ensure.
AddEventHandler('onResourceStop', function(name)
    if name ~= GetCurrentResourceName() then return end
    SetResourceKvp('offers', offers)
end)

AddEventHandler('onResourceStart', function(name, restarted)
    if name ~= GetCurrentResourceName() then return end
    local kept = GetResourceKvp('offers')
    DeleteResourceKvp('offers')
    if restarted and type(kept) == 'table' then
        for id, o in pairs(kept) do
            if type(o) == 'table' and tonumber(o.expires) and o.expires > os.time() then offers[id] = o end
        end
    end
    local add = rawget(_G, 'AddInteraction')
    for _, loc in ipairs(Config.Locations) do
        AddZone(loc.id, loc.shape)
        locations[loc.id] = loc
        local pos = loc.point or loc.shape.center
        if add and pos then
            add('jc_' .. loc.id, { pos = pos, radius = 3, text = 'Press {key} to see the jobs' })
            local mk = rawget(_G, 'AddMarker') if mk then mk('jc_' .. loc.id, { pos = { x = (pos).x, y = (pos).y - 0.95, z = (pos).z }, type = 'cylinder', color = { r = 227, g = 84, b = 26, a = 90 } }) end
        end
    end
    for _, p in ipairs(core:GetOnlinePlayers()) do indexAdd(core:GetJob(p.id).name, p.id) end
    local missing = {}
    for _, p in ipairs(Config.PublicJobs) do
        if not gradeOf(p.job, p.grade) then missing[#missing + 1] = p.job end
    end
    print(('%d public jobs%s'):format(#Config.PublicJobs, #missing > 0 and (', not in orp-core: ' .. table.concat(missing, ', ')) or ''))
end)

exports('TakeJob', takeJob)
exports('QuitJob', quitJob)
exports('OfferJob', offerJob)
exports('AcceptOffer', acceptOffer)
exports('DeclineOffer', declineOffer)
exports('Fire', fire)
exports('Promote', function(boss, target) return changeGrade(boss, target, 1) end)
exports('Demote', function(boss, target) return changeGrade(boss, target, -1) end)
exports('GetEmployees', employees)
exports('GetPublicJobs', function() return Config.PublicJobs end)
exports('GetCooldown', function(player) local id = charId(player) return id and cooldownLeft(id) or 0 end)
exports('ResetCooldown', function(player)
    local id = charId(player)
    if not id then return false end
    DeletePlayerData(id, 'jobcenter')
    return true
end)

local function blipPos(point, shape)
    if point then return point end
    if not shape then return nil end
    if shape.type == 'sphere' then return shape.center end
    if shape.type == 'box' then
        return { x = (shape.min.x + shape.max.x) / 2, y = (shape.min.y + shape.max.y) / 2, z = (shape.min.z + shape.max.z) / 2 }
    end
    return nil
end

local function blip(id, point, shape, icon, label)
    local add = rawget(_G, 'AddBlip')
    local pos = blipPos(point, shape)
    if not add or Config.Blips == false or not pos then return end
    local ok, err = pcall(add, id, { pos = pos, icon = icon, label = label })
    if not ok then print(('blip %s: %s'):format(id, tostring(err))) end
end

AddEventHandler('onResourceStart', function(name)
    if name ~= GetCurrentResourceName() then return end
    for _, loc in ipairs(Config.Locations) do blip(loc.id, loc.point, loc.shape, 'ui_game_symbol_barter', loc.label) end
end)
