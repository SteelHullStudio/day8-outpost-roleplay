local core = exports['orp-core']
local calls, nextId = {}, 1
local lastCall = {}

local function reply(s, t) if type(s) == 'number' and s > 0 then SendChatMessage(s, t) end end

-- Day8's Notify refuses a text over 200 characters with an error, which stops whatever sent it. fit() keeps the
-- fixed parts of a notice whole and shortens only what a player typed; notify() cuts whatever is still too long.
local NOTICE_MAX = 200
local function fit(head, typed, tail)
    head, typed, tail = tostring(head or ''), tostring(typed or ''), tostring(tail or '')
    local room = NOTICE_MAX - #head - #tail
    if #typed > room then typed = room > 3 and (typed:sub(1, room - 3) .. '...') or '' end
    return head .. typed .. tail
end

local function notify(s, t, kind)
    if type(s) ~= 'number' or s <= 0 then return end
    t = tostring(t)
    if #t > NOTICE_MAX then t = t:sub(1, NOTICE_MAX - 3) .. '...' end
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
    for _, p in ipairs(core:GetOnlinePlayers()) do if p.id == id then return p.source end end
    return nil
end

local function nameOf(id)
    local c = id and core:GetCharacter(id)
    return c and c.name or tostring(id or 'unknown')
end

local function bearing(from, to)
    local dx, dz = to.x - from.x, to.z - from.z
    local names = { 'N', 'NE', 'E', 'SE', 'S', 'SW', 'W', 'NW' }
    local a = math.deg((math.atan2 or math.atan)(dx, dz)) % 360
    return names[math.floor((a + 22.5) / 45) % 8 + 1], math.floor(math.sqrt(dx * dx + dz * dz))
end

local function whereFrom(source, pos)
    local me = GetPlayer(source)
    if not me or not pos then return '' end
    local dir, d = bearing(me.position, pos)
    return (' %d m %s'):format(d, dir)
end

local function callBlip(c)
    local add = rawget(_G, 'AddBlip')
    if not add or not Config.CallBlips or not c.pos then return end
    local ok, err = pcall(add, 'call_' .. c.id, {
        pos = c.pos, icon = Config.CallBlipIcons[c.kind] or Config.CallBlipIcons.default,
        label = ('#%d %s'):format(c.id, c.message:sub(1, 40)), visibleTo = core:GetPlayersOnDuty(c.job),
    })
    if not ok then print('call blip: ' .. tostring(err)) end
end

local function dropBlip(id)
    local remove = rawget(_G, 'RemoveBlip')
    if remove then pcall(remove, 'call_' .. id) end
end

-- Open calls are kept on disk so an ensure of this resource does not lose them (responders, ids other resources hold).
local function save()
    local list = {}
    for _, c in pairs(calls) do list[#list + 1] = c end
    SetResourceKvp('calls', json.encode({ nextId = nextId, calls = list }))
end

local function expire()
    local now, changed = os.time(), false
    for id, c in pairs(calls) do
        if now - c.t > Config.CallMinutes * 60 then calls[id] = nil; dropBlip(id); changed = true end
    end
    if changed then save() end
end

do
    local raw = GetResourceKvp('calls')
    local ok, data = pcall(json.decode, raw or '')
    if ok and type(data) == 'table' then
        nextId = math.max(nextId, tonumber(data.nextId) or 1)
        for _, c in ipairs(type(data.calls) == 'table' and data.calls or {}) do
            if type(c) == 'table' and tonumber(c.id) then
                c.id = tonumber(c.id)
                c.responders = type(c.responders) == 'table' and c.responders or {}
                calls[c.id] = c
            end
        end
        expire()
        for _, c in pairs(calls) do callBlip(c) end
    end
end

-- Who sees a call's blip follows who is on duty: someone who goes on duty later sees the open calls, someone who goes
-- off duty (or leaves) no longer does.
local refreshPending = false
local function refreshBlips()
    refreshPending = false
    local set = rawget(_G, 'SetBlipVisibleTo')
    if not set or not Config.CallBlips then return end
    for _, c in pairs(calls) do
        if c.pos then pcall(set, 'call_' .. c.id, core:GetPlayersOnDuty(c.job)) end
    end
end
local function refreshSoon()
    if refreshPending then return end
    refreshPending = true
    SetTimeout(200, refreshBlips)
end
AddEventHandler('orp:dutyChanged', refreshSoon)
AddEventHandler('orp:jobChanged', refreshSoon)
AddEventHandler('orp:playerLoaded', refreshSoon)
AddEventHandler('playerDropped', refreshSoon)

-- Expired calls also leave the map when nobody asks for the list.
local function sweep()
    expire()
    SetTimeout(60000, sweep)
end
SetTimeout(60000, sweep)

local function jobLabel(job)
    local j = core:GetJobs()[job]
    return j and j.label or job
end

local function addCall(job, caller, message, pos, kind)
    if not core:GetJobs()[job] then return false, 'unknown job ' .. tostring(job) end
    expire()
    local open = 0
    for _, c in pairs(calls) do if c.job == job then open = open + 1 end end
    if open >= Config.MaxCalls then return false, 'too many open calls' end
    local id = charId(caller)
    if not pos and type(caller) == 'number' then local p = GetPlayer(caller) pos = p and p.position end
    local n = nextId
    nextId = nextId + 1
    local c = { id = n, job = job, t = os.time(), caller = id, callerName = id and nameOf(id) or 'alarm',
                message = tostring(message or ''):sub(1, 160), pos = pos, kind = kind or 'call', responders = {} }
    calls[n] = c
    save()
    callBlip(c)
    local receivers = core:GetPlayersOnDuty(job)
    for _, src in ipairs(receivers) do
        if src ~= caller then
            -- the notice shortens the message to fit; the call keeps it as it was typed
            notify(src, fit(('%s #%d %s:%s '):format(c.kind, n, c.callerName, whereFrom(src, pos)), c.message,
                (' (/respond %d)'):format(n)), 'error')
        end
    end
    TriggerEvent('orp:dispatchCall', job, c)
    TriggerEvent('orp:log', 'dispatch', ('%s call #%d to %s by %s: %s'):format(c.kind, n, job, c.callerName, c.message), {})
    return true, n, #receivers
end

local function getCalls(job)
    expire()
    local list = {}
    for _, c in pairs(calls) do if not job or c.job == job then list[#list + 1] = c end end
    table.sort(list, function(a, b) return a.id > b.id end)
    return list
end

local function mayHandle(player, c)
    local id = charId(player)
    return id and c and core:GetJob(id).name == c.job and core:IsOnDuty(id)
end

local function respond(player, callId)
    local c = calls[tonumber(callId)]
    if not c then return false, 'no such call' end
    if not mayHandle(player, c) then return false, 'not your job, or you are off duty' end
    local id = charId(player)
    for _, r in ipairs(c.responders) do if r == id then return false, 'already responding' end end
    table.insert(c.responders, id)
    save()
    notify(c.caller and sourceOf(c.caller), ('%s %s is on the way.'):format(jobLabel(c.job), nameOf(id)), 'success')
    return true, c
end

local function closeCall(player, callId)
    local c = calls[tonumber(callId)]
    if not c then return false, 'no such call' end
    if player ~= 0 and not mayHandle(player, c) then return false, 'not your job, or you are off duty' end
    calls[c.id] = nil
    save()
    dropBlip(c.id)
    return true
end

local function moveCall(callId, pos)
    local c = calls[tonumber(callId)]
    if not c or type(pos) ~= 'table' or not tonumber(pos.x) or not tonumber(pos.z) then return false, 'no such call' end
    c.pos = { x = tonumber(pos.x), y = tonumber(pos.y) or 0, z = tonumber(pos.z) }
    save()
    callBlip(c)
    TriggerEvent('orp:dispatchMoved', c.job, c)
    return true
end

for _, cc in ipairs(Config.CallCommands) do
    RegisterCommand(cc.command, function(source, args)
        local id = charId(source)
        if id and lastCall[id] and os.time() - lastCall[id] < Config.CallCooldown then
            return notify(source, ('Wait %d s before calling again.'):format(Config.CallCooldown - (os.time() - lastCall[id])), 'error')
        end
        local msg = table.concat(args, ' ')
        if msg == '' then return notify(source, ('Usage: /%s <what is happening>'):format(cc.command), 'error') end
        if #core:GetPlayersOnDuty(cc.job) == 0 then return notify(source, ('No %s available right now.'):format(cc.label), 'error') end
        local ok, n, count = addCall(cc.job, source, msg, nil, cc.command)
        if not ok then return notify(source, 'Call failed: ' .. tostring(n), 'error') end
        if id then lastCall[id] = os.time() end
        notify(source, ('Your call #%d went to %d %s.'):format(n, count, cc.label), 'success')
    end, { help = cc.help or ('Calls ' .. cc.label), params = { { name = 'message' } } })
end

RegisterCommand('calls', function(source)
    local j = core:GetJob(source)
    if not core:IsOnDuty(source) then return notify(source, 'Only on duty.', 'error') end
    local list = getCalls(j.name)
    if #list == 0 then return notify(source, 'No open calls.') end
    for i, c in ipairs(list) do
        if i > 8 then break end
        reply(source, ('#%d %s %s %s:%s %s (%d responding)'):format(c.id, os.date('%H:%M', c.t), c.kind, c.callerName, whereFrom(source, c.pos), c.message, #c.responders))
    end
end, { help = 'Open calls for your job (on duty)' })

RegisterCommand('respond', function(source, args)
    local ok, c = respond(source, args[1])
    if not ok then return notify(source, 'Not responding: ' .. tostring(c) .. ' (/calls)', 'error') end
    notify(source, c.pos and ('Call #%d:%s, at (%d, %d).'):format(c.id, whereFrom(source, c.pos), math.floor(c.pos.x), math.floor(c.pos.z))
        or ('Responding to call #%d.'):format(c.id), 'success')
    for _, src in ipairs(core:GetPlayersOnDuty(c.job)) do
        if src ~= source then notify(src, ('%s responds to #%d.'):format(nameOf(charId(source)), c.id)) end
    end
end, { help = 'Responds to a call (on duty)', params = { { name = 'call' } } })

RegisterCommand('closecall', function(source, args)
    local ok, err = closeCall(source, args[1])
    notify(source, ok and 'Call closed.' or ('Not closed: ' .. tostring(err)), ok and 'success' or 'error')
end, { help = 'Closes a call of your job (on duty)', params = { { name = 'call' } } })

RegisterCommand('panic', function(source)
    local j = core:GetJob(source)
    if not Config.PanicJobs[j.name] or not core:IsOnDuty(source) then return notify(source, 'Only for emergency services on duty.', 'error') end
    -- the same cooldown as a call: one officer cannot fill every job's call list
    local id = charId(source)
    if id and lastCall[id] and os.time() - lastCall[id] < Config.CallCooldown then
        return notify(source, ('Wait %d s before the next alert.'):format(Config.CallCooldown - (os.time() - lastCall[id])), 'error')
    end
    for _, job in ipairs(Config.PanicAlerts) do addCall(job, source, ('PANIC: %s %s needs help'):format(j.label, nameOf(charId(source))), nil, 'PANIC') end
    if id then lastCall[id] = os.time() end
    notify(source, 'Panic sent.', 'success')
end, { help = 'Alerts police and EMS on duty to your position' })

AddEventHandler('onResourceStart', function(name)
    if name ~= GetCurrentResourceName() then return end
    local cmds = {}
    for _, cc in ipairs(Config.CallCommands) do cmds[#cmds + 1] = '/' .. cc.command .. '>' .. cc.job end
    print('call commands: ' .. table.concat(cmds, ' '))
end)

exports('AddCall', addCall)
exports('GetCalls', getCalls)
exports('Respond', respond)
exports('CloseCall', closeCall)
exports('MoveCall', moveCall)
