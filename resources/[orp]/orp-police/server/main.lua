local core = exports['orp-core']
local escaped = {}

local function native(name) return rawget(_G, name) end

local function reply(s, t) if type(s) == 'number' and s > 0 then SendChatMessage(s, t) end end

local function notify(s, t, kind)
    if type(s) ~= 'number' or s <= 0 then return end
    local n = rawget(_G, 'Notify')
    if n then n(s, t, { type = kind or 'info' }) else SendChatMessage(s, t) end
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
    for _, p in ipairs(core:GetOnlinePlayers()) do
        if p.id == id then return p.source end
    end
    return nil
end

local function nameOf(id)
    local c = core:GetCharacter(id)
    return c and c.name or tostring(id)
end

local function isPoliceJob(job)
    for _, j in ipairs(Config.PoliceJobs) do if j == job then return true end end
    return false
end

local function isPolice(player)
    local id = charId(player)
    return id ~= nil and core:GetCharacter(id) ~= nil and isPoliceJob(core:GetJob(id).name)
end

local function onDuty(player)
    local id = charId(player)
    return id ~= nil and isPolice(id) and core:IsOnDuty(id) == true
end

local function onDutySources()
    local list = {}
    for _, job in ipairs(Config.PoliceJobs) do
        for _, src in ipairs(core:GetPlayersOnDuty(job)) do list[#list + 1] = src end
    end
    return list
end

local function log(message, data) TriggerEvent('orp:log', 'police', message, data or {}) end

local function record(id, kind, detail, officer)
    UpdatePlayerData(id, 'record', function(r)
        r = r or {}
        table.insert(r, 1, { t = os.time(), kind = kind, detail = detail or '', by = officer })
        while #r > Config.RecordLines do table.remove(r) end
        return r
    end)
end

local function tellPolice(text)
    for _, src in ipairs(onDutySources()) do notify(src, text, 'error') end
end

local function distance(a, b)
    local pa, pb = GetPlayer(a), GetPlayer(b)
    if not pa or not pb then return math.huge end
    local dx, dy, dz = pa.position.x - pb.position.x, pa.position.y - pb.position.y, pa.position.z - pb.position.z
    return math.sqrt(dx * dx + dy * dy + dz * dz)
end

local function teleport(id, pos)
    local f, src = native('SetPlayerPosition'), sourceOf(id)
    if not f or not src or not pos then return false end
    local ok = f(src, pos)
    return ok == true
end

local function setCuffBuff(id, on)
    local src = sourceOf(id)
    if not src then return false end
    local f = native(on and 'AddPlayerBuff' or 'RemovePlayerBuff')
    if not f then return false end
    return f(src, Config.CuffBuff) == true
end

local function setDuty(player, on)
    if not isPolice(player) then return false, 'only police can go on duty' end
    return core:SetDuty(charId(player), on)
end

local function onDutyList()
    local list = {}
    for _, src in ipairs(onDutySources()) do
        local id = charId(src)
        list[#list + 1] = { id = id, name = nameOf(id), source = src }
    end
    return list
end

local function countOnDuty() return #onDutySources() end

local function officerCheck(officer, target)
    local o = charId(officer)
    if not o or not onDuty(o) then return nil, nil, 'only for police on duty' end
    local t = charId(target)
    if not t or not core:GetCharacter(t) then return nil, nil, 'unknown player' end
    if t == o then return nil, nil, 'not yourself' end
    return o, t
end

local function isCuffed(player)
    local id = charId(player)
    return id ~= nil and GetPlayerData(id, 'cuffed') ~= nil
end

-- orp-police:cuffChanged (source or nil when not in town, cuffed, character id): for radios, phone calls and the like
local function cuffChanged(id, cuffed) TriggerEvent('orp-police:cuffChanged', sourceOf(id), cuffed, id) end

local function cuff(officer, target)
    local o, t, err = officerCheck(officer, target)
    if not o then return false, err end
    if isCuffed(t) then return false, 'already cuffed' end
    SetPlayerData(t, 'cuffed', { by = o, t = os.time() })
    setCuffBuff(t, true)
    record(t, 'cuffed', '', o)
    cuffChanged(t, true)
    return true
end

local function uncuff(officer, target)
    local o, t, err = officerCheck(officer, target)
    if not o then return false, err end
    if not isCuffed(t) then return false, 'not cuffed' end
    DeletePlayerData(t, 'cuffed')
    setCuffBuff(t, false)
    record(t, 'uncuffed', '', o)
    cuffChanged(t, false)
    return true
end

local function getFines(player)
    local id = charId(player)
    return id and (GetPlayerData(id, 'fines') or {}) or {}
end

local function fine(officer, target, amount, reason)
    local o, t, err = officerCheck(officer, target)
    if not o then return false, err end
    local n = tonumber(amount)
    if not n or n <= 0 or n ~= math.floor(n) then return false, 'amount must be a whole number above 0' end
    if n > Config.MaxFine then return false, 'the highest fine is ' .. cur(Config.MaxFine) end
    reason = tostring(reason or ''):sub(1, 120)
    if reason == '' then return false, 'give a reason' end
    local fid
    UpdateResourceKvp('nextFine', function(v) fid = (tonumber(v) or 0) + 1; return fid end)
    UpdatePlayerData(t, 'fines', function(f)
        f = f or {}
        f[#f + 1] = { id = fid, amount = n, reason = reason, by = o, t = os.time() }
        return f
    end)
    record(t, 'fine', ('#%d %s: %s'):format(fid, cur(n), reason), o)
    log(('%s fined %s %s (#%d): %s'):format(nameOf(o), nameOf(t), cur(n), fid, reason))
    return true, fid
end

local function takeFine(id, fid)
    local taken
    UpdatePlayerData(id, 'fines', function(f)
        if f == nil then return nil end
        for i, x in ipairs(f) do
            if x.id == fid then taken = x; table.remove(f, i); break end
        end
        return f
    end)
    return taken
end

local function payOne(id, fid)
    local f
    for _, x in ipairs(getFines(id)) do if x.id == fid then f = x end end
    if not f then return false, 'no unpaid fine #' .. tostring(fid) end
    local ok, err = core:RemoveMoney(id, 'bank', f.amount, 'fine #' .. fid)
    if not ok then return false, 'not enough money on the bank (' .. tostring(err) .. ')' end
    if not takeFine(id, fid) then
        core:AddMoney(id, 'bank', f.amount, 'fine #' .. fid .. ' refund')
        return false, 'already paid'
    end
    if Config.FineSociety then core:AddSocietyMoney(Config.FineSociety, f.amount, 'fine #' .. fid) end
    record(id, 'paid', ('#%d %s'):format(fid, cur(f.amount)))
    return true, f.amount
end

local function payFine(player, which)
    local id = charId(player)
    if not id then return false, 'unknown player' end
    if which ~= 'all' then return payOne(id, tonumber(which)) end
    local list, total = getFines(id), 0
    if #list == 0 then return false, 'no unpaid fines' end
    for _, f in ipairs(list) do total = total + f.amount end
    if core:GetMoney(id, 'bank') < total then return false, ('not enough money on the bank for %s'):format(cur(total)) end
    local paid = 0
    for _, f in ipairs(list) do
        local ok, n = payOne(id, f.id)
        if ok then paid = paid + n end
    end
    return true, paid
end

local function cancelFine(officer, target, fid)
    local o, t, err = officerCheck(officer, target)
    if not o then return false, err end
    local f = takeFine(t, tonumber(fid))
    if not f then return false, 'no unpaid fine #' .. tostring(fid) end
    record(t, 'cancelled', ('#%d %s'):format(f.id, cur(f.amount)), o)
    return true
end

local function getJail(player)
    local id = charId(player)
    return id and GetPlayerData(id, 'jail') or nil
end

local function jail(officer, target, minutes, reason)
    local o, t, err = officerCheck(officer, target)
    if not o then return false, err end
    local m = tonumber(minutes)
    if not m or m < 1 or m ~= math.floor(m) then return false, 'minutes must be a whole number of at least 1' end
    if m > Config.MaxJailMinutes then return false, ('at most %d minutes'):format(Config.MaxJailMinutes) end
    if getJail(t) then return false, 'already in jail' end
    reason = tostring(reason or ''):sub(1, 120)
    if reason == '' then return false, 'give a reason' end
    SetPlayerData(t, 'jail', { remaining = m * 60, total = m * 60, reason = reason, by = o, t = os.time() })
    if isCuffed(t) then DeletePlayerData(t, 'cuffed'); setCuffBuff(t, false); cuffChanged(t, false) end
    escaped[t] = nil
    teleport(t, Config.JailCell)
    record(t, 'jail', ('%d min: %s'):format(m, reason), o)
    log(('%s jailed %s for %d min: %s'):format(nameOf(o), nameOf(t), m, reason))
    return true
end

local function release(player, reason, officer)
    local id = charId(player)
    if not id or not getJail(id) then return false, 'not in jail' end
    DeletePlayerData(id, 'jail')
    escaped[id] = nil
    teleport(id, Config.ReleasePoint)
    record(id, 'release', reason or '', officer)
    notify(sourceOf(id), 'You are free to go.', 'success')
    return true
end

local function jailTick()
    for _, p in ipairs(core:GetOnlinePlayers()) do
        local done = false
        -- only who is in jail: writing every player's empty jail field each minute changed nothing
        if getJail(p.id) ~= nil then
            UpdatePlayerData(p.id, 'jail', function(j)
                if j == nil then return nil end
                j.remaining = math.max(0, (j.remaining or 0) - 60)
                done = j.remaining == 0
                return j
            end)
        end
        if done then release(p.id, 'time served') end
    end
    SetTimeout(60000, jailTick)
end

local function inZone(source, zone) return IsPlayerInZone(source, zone) end

local function targetArg(arg)
    if not arg then return nil end
    if (arg:match('^%d+$') and #arg >= 15) or arg:match('^%d+#%d+$') then return arg end
    local n = tonumber(arg)
    if n and GetPlayer(n) then return n end
    return nil
end

local function near(source, target, metres)
    if type(target) ~= 'number' then return false end
    return distance(source, target) <= metres
end

RegisterCommand('cops', function(source)
    notify(source, ('Police on duty: %d'):format(countOnDuty()))
end, { help = 'How many police are on duty' })

local function suspectCommand(fn, okText, usage)
    return function(source, args)
        local target = targetArg(args[1])
        if type(target) ~= 'number' then return notify(source, usage, 'error') end
        if not near(source, target, Config.InteractDistance) then return notify(source, 'Too far away.', 'error') end
        local ok, err = fn(source, target)
        if not ok then return notify(source, 'Not done: ' .. tostring(err), 'error') end
        notify(source, okText[1]:format(GetPlayerName(target) or target), 'success')
        notify(target, okText[2], okText[3])
    end
end

RegisterCommand('cuff', suspectCommand(cuff, { '%s is cuffed.', 'You have been cuffed.', 'error' }, 'Usage: /cuff <player id>'),
    { help = 'Cuffs a player next to you (police on duty)', params = { { name = 'id' } } })
RegisterCommand('uncuff', suspectCommand(uncuff, { '%s is uncuffed.', 'Your cuffs are off.', 'success' }, 'Usage: /uncuff <player id>'),
    { help = 'Removes cuffs (police on duty)', params = { { name = 'id' } } })

RegisterCommand('search', function(source, args)
    local target = targetArg(args[1])
    if type(target) ~= 'number' then return notify(source, 'Usage: /search <player id>', 'error') end
    local o, t, err = officerCheck(source, target)
    if not o then return notify(source, 'Not done: ' .. err, 'error') end
    if not near(source, target, Config.InteractDistance) then return notify(source, 'Too far away.', 'error') end
    if Config.SearchNeedsCuffs and not isCuffed(t) then return notify(source, 'Cuff them first.', 'error') end
    notify(target, 'You are being searched.')
    GetInventory(target, function(items, from)
        if not items then return notify(source, 'Search failed: ' .. tostring(from), 'error') end
        if #items == 0 then return notify(source, 'Nothing found.') end
        reply(source, ('[ffd200]Search of %s[-] (%d stacks):'):format(nameOf(t), #items))
        for _, it in ipairs(items) do
            reply(source, ('%s x%d%s'):format(it.name, it.count, (it.quality or 0) > 0 and (' q' .. it.quality) or ''))
        end
        record(t, 'searched', '', o)
    end)
end, { help = 'Searches a cuffed player next to you (police on duty)', params = { { name = 'id' } } })

RegisterCommand('confiscate', function(source, args)
    local target, item, count = targetArg(args[1]), args[2], tonumber(args[3] or '1')
    if type(target) ~= 'number' or not item or not count or count < 1 or count ~= math.floor(count) or count > 10000 then
        return notify(source, 'Usage: /confiscate <player id> <item> [count]', 'error')
    end
    local o, t, err = officerCheck(source, target)
    if not o then return notify(source, 'Not done: ' .. err, 'error') end
    if not near(source, target, Config.InteractDistance) then return notify(source, 'Too far away.', 'error') end
    if not isCuffed(t) then return notify(source, 'Cuff them first.', 'error') end
    local ok, perr = pcall(TakeItem, target, item, count, function(taken, r)
        if not taken then return notify(source, 'Not taken: ' .. tostring(r), 'error') end
        UpdateResourceKvp('evidence', function(e)
            e = e or {}
            table.insert(e, 1, { t = os.time(), item = item, count = count, from = t, by = o })
            while #e > 200 do table.remove(e) end
            return e
        end)
        record(t, 'confiscated', ('%s x%d'):format(item, count), o)
        notify(source, ('Confiscated %s x%d into evidence.'):format(item, count), 'success')
        notify(target, ('The police took %s x%d.'):format(item, count), 'error')
    end)
    if not ok then notify(source, 'Not taken: ' .. tostring(perr), 'error') end
end, { help = 'Takes items from a cuffed player into evidence (police on duty)', params = { { name = 'id' }, { name = 'item' }, { name = 'count' } } })

RegisterCommand('fine', function(source, args)
    local target = targetArg(args[1])
    if type(target) ~= 'number' or not args[2] then return notify(source, 'Usage: /fine <player id> <amount> <reason>', 'error') end
    if not near(source, target, Config.FineDistance) then return notify(source, 'Too far away.', 'error') end
    local ok, res = fine(source, target, args[2], table.concat(args, ' ', 3))
    if not ok then return notify(source, 'Not fined: ' .. tostring(res), 'error') end
    notify(source, ('Fine #%d of %s written for %s.'):format(res, cur(tonumber(args[2])), GetPlayerName(target) or target), 'success')
    notify(target, ('You got fine #%d of %s. /fines, /payfine %d'):format(res, cur(tonumber(args[2])), res), 'error')
end, { help = 'Writes a fine (police on duty)', params = { { name = 'id' }, { name = 'amount' }, { name = 'reason' } } })

RegisterCommand('fines', function(source)
    local list = getFines(source)
    if #list == 0 then return notify(source, 'You have no unpaid fines.') end
    for _, f in ipairs(list) do reply(source, ('#%d %s: %s'):format(f.id, cur(f.amount), f.reason)) end
    reply(source, '/payfine <number> or /payfine all (paid from your bank)')
end, { help = 'Your unpaid fines' })

RegisterCommand('payfine', function(source, args)
    if not args[1] then return notify(source, 'Usage: /payfine <number|all>', 'error') end
    local ok, res = payFine(source, args[1] == 'all' and 'all' or tonumber(args[1]))
    notify(source, ok and ('Paid %s.'):format(cur(res)) or ('Not paid: ' .. tostring(res)), ok and 'success' or 'error')
end, { help = 'Pays a fine from your bank', params = { { name = 'number', help = 'fine number or all' } } })

RegisterCommand('cancelfine', function(source, args)
    local target = targetArg(args[1])
    if not target or not tonumber(args[2] or '') then return notify(source, 'Usage: /cancelfine <player id or SteamID64> <fine number>', 'error') end
    local ok, err = cancelFine(source, target, args[2])
    notify(source, ok and 'Fine cancelled.' or ('Not cancelled: ' .. tostring(err)), ok and 'success' or 'error')
    if ok then notify(type(target) == 'number' and target or sourceOf(target), ('Fine #%s was cancelled.'):format(tostring(args[2])), 'success') end
end, { help = 'Cancels a wrong fine (police on duty)', params = { { name = 'id' }, { name = 'number' } } })

RegisterCommand('jail', function(source, args)
    local target = targetArg(args[1])
    if type(target) ~= 'number' or not args[2] then return notify(source, 'Usage: /jail <player id> <minutes> <reason>', 'error') end
    if not near(source, target, Config.InteractDistance) then return notify(source, 'Too far away.', 'error') end
    if not inZone(target, Config.Jail.id) then return notify(source, 'Bring them to the ' .. Config.Jail.label .. ' first.', 'error') end
    local ok, err = jail(source, target, args[2], table.concat(args, ' ', 3))
    if not ok then return notify(source, 'Not jailed: ' .. tostring(err), 'error') end
    notify(source, ('%s is jailed for %s min.'):format(GetPlayerName(target) or target, args[2]), 'success')
    notify(target, ('You are jailed for %s minutes. Time only counts while you are online. /jailtime'):format(args[2]), 'error')
end, { help = 'Jails a player at the jail (police on duty)', params = { { name = 'id' }, { name = 'minutes' }, { name = 'reason' } } })

RegisterCommand('unjail', function(source, args)
    local target = targetArg(args[1])
    if not target then return notify(source, 'Usage: /unjail <player id or SteamID64>', 'error') end
    if not onDuty(source) and not IsPlayerAceAllowed(source, 'orp.admin') then return notify(source, 'Only for police on duty.', 'error') end
    local ok, err = release(target, 'released by ' .. tostring(charId(source)), charId(source))
    notify(source, ok and 'Released.' or ('Not released: ' .. tostring(err)), ok and 'success' or 'error')
end, { help = 'Releases a prisoner (police on duty)', params = { { name = 'id' } } })

local function licenseCommand(give)
    return function(source, args)
        local target, kind = targetArg(args[1]), args[2]
        if not target or not kind then return notify(source, ('Usage: /%s <player id or SteamID64> <%s>'):format(give and 'givelicense' or 'revokelicense', 'weapon|driver|hunting'), 'error') end
        if not onDuty(source) or core:GetJob(source).grade < Config.LicenseGrade then
            return notify(source, ('Only police on duty from grade %d.'):format(Config.LicenseGrade), 'error')
        end
        if not Config.PoliceLicenses[kind] then return notify(source, 'Police do not hand out that licence.', 'error') end
        local fn = give and core.AddLicense or core.RemoveLicense
        local ok, err = fn(core, target, kind, charId(source))
        if not ok then return notify(source, 'Not done: ' .. tostring(err), 'error') end
        record(charId(target), give and 'licence' or 'revoked', kind, charId(source))
        notify(source, ('%s licence %s for %s.'):format(kind, give and 'issued' or 'revoked', nameOf(charId(target))), 'success')
        notify(type(target) == 'number' and target or sourceOf(target), ('Your %s licence was %s.'):format(kind, give and 'issued' or 'revoked'), give and 'success' or 'error')
    end
end
RegisterCommand('givelicense', licenseCommand(true), { help = 'Issues a licence (police on duty)', params = { { name = 'id' }, { name = 'licence' } } })
RegisterCommand('revokelicense', licenseCommand(false), { help = 'Revokes a licence (police on duty)', params = { { name = 'id' }, { name = 'licence' } } })

RegisterCommand('jailtime', function(source)
    local j = getJail(source)
    notify(source, j and ('%d min left: %s'):format(math.ceil(j.remaining / 60), j.reason) or 'You are not in jail.')
end, { help = 'Your time left in jail' })

RegisterCommand('records', function(source, args)
    local target = targetArg(args[1])
    if not target then return notify(source, 'Usage: /records <player id or SteamID64>', 'error') end
    if not onDuty(source) then return notify(source, 'Only for police on duty.', 'error') end
    local id = charId(target)
    if not id or not core:GetCharacter(id) then return notify(source, 'Unknown player.', 'error') end
    local fines, j = getFines(id), getJail(id)
    local owed = 0
    for _, f in ipairs(fines) do owed = owed + f.amount end
    reply(source, ('[ffd200]%s[-]: %d unpaid fines (%s)%s%s'):format(nameOf(id), #fines, cur(owed),
        j and (', in jail ' .. math.ceil(j.remaining / 60) .. ' min') or '', isCuffed(id) and ', cuffed' or ''))
    local lic = {}
    for _, l in ipairs(core:GetLicenses(id)) do lic[#lic + 1] = l.kind end
    if #lic > 0 then reply(source, 'Licences: ' .. table.concat(lic, ', ')) end
    for i, r in ipairs(GetPlayerData(id, 'record') or {}) do
        if i > 8 then break end
        reply(source, ('%s %s %s'):format(os.date('%d-%m %H:%M', r.t), r.kind, r.detail))
    end
end, { help = 'A player\'s police record (police on duty)', params = { { name = 'id' } } })

AddEventHandler('zoneExit', function(player, zone)
    if zone ~= Config.Jail.id then return end
    local id = charId(player.source)
    if not id or not getJail(id) or escaped[id] then return end
    if teleport(id, Config.JailCell) then return notify(player.source, 'You cannot leave the jail.', 'error') end
    escaped[id] = true
    record(id, 'escape', '')
    log(nameOf(id) .. ' left the jail')
    tellPolice(('%s escaped from the jail!'):format(nameOf(id)))
end)

AddEventHandler('zoneEnter', function(player, zone)
    if zone == Config.Jail.id then
        local id = charId(player.source)
        if id then escaped[id] = nil end
    end
end)

AddEventHandler('orp:playerLoaded', function(source)
    local id = charId(source)
    if not id then return end
    local j = GetPlayerData(id, 'jail')
    if j then
        teleport(id, Config.JailCell)
        notify(source, ('You are in jail: %d min left. %s'):format(math.ceil(j.remaining / 60),
            native('SetPlayerPosition') and '' or 'Go back to the ' .. Config.Jail.label .. '.'), 'error')
    end
    -- the cuff buff lives in the player's game, not with the character: another character of the same player is not cuffed
    if GetPlayerData(id, 'cuffed') then
        setCuffBuff(id, true)
        notify(source, 'You are still cuffed.', 'error')
    else
        setCuffBuff(id, false)
    end
    local fines = GetPlayerData(id, 'fines') or {}
    if #fines > 0 then notify(source, ('You have %d unpaid fines. /fines'):format(#fines)) end
end)

AddEventHandler('playerDropped', function(player)
    local id = charId(player.source)
    if not id then return end
    if GetPlayerData(id, 'cuffed') then log(nameOf(id) .. ' left the server while cuffed') end
end)

AddEventHandler('orp:characterDeleted', function(id)
    for _, k in ipairs({ 'fines', 'jail', 'cuffed', 'record' }) do DeletePlayerData(id, k) end
end)

AddEventHandler('onResourceStart', function(name)
    if name ~= GetCurrentResourceName() then return end
    AddZone(Config.Jail.id, Config.Jail.shape)
    SetTimeout(60000, jailTick)
    local missing = {}
    for _, n in ipairs({ 'SetPlayerPosition', 'AddPlayerBuff', 'RemovePlayerBuff' }) do
        if not native(n) then missing[#missing + 1] = n end
    end
    print(#missing == 0 and 'ready, with teleport and cuff buff'
        or ('ready; waiting for Day8 natives %s (jail and cuffs are RP state until then)'):format(table.concat(missing, ', ')))
end)

exports('IsPolice', isPolice)
exports('SetDuty', setDuty)
exports('IsOnDuty', onDuty)
exports('GetOnDuty', onDutyList)
exports('CountOnDuty', countOnDuty)
exports('Cuff', cuff)
exports('Uncuff', uncuff)
exports('IsCuffed', isCuffed)
exports('Fine', fine)
exports('GetFines', getFines)
exports('PayFine', payFine)
exports('CancelFine', cancelFine)
exports('Jail', jail)
exports('Release', function(player, reason) return release(player, reason or 'released') end)
exports('GetJail', getJail)
exports('GetJailPoints', function() return { cell = Config.JailCell, release = Config.ReleasePoint, zone = Config.Jail.id } end)
exports('GetRecord', function(player) local id = charId(player) return id and (GetPlayerData(id, 'record') or {}) or {} end)
