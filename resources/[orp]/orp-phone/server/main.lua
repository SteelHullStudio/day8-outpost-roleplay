-- orp-phone server: phone numbers, messages, contacts, bank transfers, calls between phones, service calls and the
-- city feed.
--
-- Every character gets a phone number of its own, kept for good. Messages go to a number, so they also reach a
-- character that is not in town (they read them the next time they open the phone), and both sides keep the
-- conversation. Everything is stored in this resource's KVP: num:<char> and owner:<number> (the number book),
-- msgs:<char>, contacts:<char> and feed.

local core = exports['orp-core']

local function cfg(name, default)
    local v = Config and Config[name]
    if v == nil then return default end
    return v
end

local DEFAULT_SERVICES = {
    { id = 'police', label = 'Police' },
    { id = 'ambulance', label = 'EMS' },
    { id = 'mechanic', label = 'Mechanic' },
}

-- ---------------------------------------------------------------------------------------------------------------
-- Storage
-- ---------------------------------------------------------------------------------------------------------------
-- Day8 KVP keeps Lua tables; version 0.2 of this resource stored its inbox as a JSON string.
local function kvp(key)
    local v = GetResourceKvp(key)
    if type(v) == 'string' and v ~= '' and (v:sub(1, 1) == '[' or v:sub(1, 1) == '{') then
        local ok, t = pcall(json.decode, v)
        if ok then return t end
    end
    return v
end

local function setKvp(key, value)
    if value == nil then DeleteResourceKvp(key) else SetResourceKvp(key, value) end
end

local function list(v)
    if type(v) ~= 'table' then return {} end
    local out = {}
    for _, x in ipairs(v) do out[#out + 1] = x end
    return out
end

local function trim(s)
    return (tostring(s or ''):gsub('^%s+', ''):gsub('%s+$', ''))
end

-- ---------------------------------------------------------------------------------------------------------------
-- Who
-- ---------------------------------------------------------------------------------------------------------------
-- The character a player plays now (one player can have several characters, each with its own phone).
local function charId(source)
    local byChar = rawget(_G, 'GetPlayerCharacterId')
    local id = byChar and byChar(source) or GetPlayerSteamId(source)
    if id == nil or id == '' then return nil end
    return tostring(id)
end

local function sourceOfChar(cid)
    if not cid then return nil end
    for _, pid in ipairs(GetPlayers()) do
        if charId(pid) == cid then return pid end
    end
    return nil
end

local function characterName(source)
    local ch = core:GetCharacter(source)
    return (ch and ch.name) or GetPlayerName(source) or 'Citizen'
end

-- ---------------------------------------------------------------------------------------------------------------
-- Numbers: 555-0000 to 555-9999 is 9000 numbers (1000 to 9999), one per character for good
-- ---------------------------------------------------------------------------------------------------------------
local function normalize(number)
    local digits = tostring(number or ''):gsub('%D', '')
    if #digits == 7 and digits:sub(1, 3) == '555' then digits = digits:sub(4) end
    if #digits ~= 4 or tonumber(digits) < 1000 then return nil end
    return '555-' .. digits
end

-- Version 0.2 derived the number from the character id; it stays the first choice, so a number people know stays.
local function firstChoice(cid)
    local hash = 0
    for i = 1, #cid do hash = (hash * 31 + string.byte(cid, i)) % 900000 end
    return (hash % 9000) + 1000
end

local function numberOf(cid)
    if not cid then return nil end
    local known = kvp('num:' .. cid)
    if type(known) == 'string' and known ~= '' then return known end
    local start = firstChoice(cid)
    for k = 0, 8999 do
        local candidate = string.format('555-%04d', ((start - 1000 + k) % 9000) + 1000)
        local owner = kvp('owner:' .. candidate)
        if owner == nil or owner == '' or owner == cid then
            setKvp('owner:' .. candidate, cid)
            setKvp('num:' .. cid, candidate)
            return candidate
        end
    end
    return nil   -- every number is taken
end

local function ownerOf(number)
    number = normalize(number)
    if not number then return nil end
    local cid = kvp('owner:' .. number)
    if type(cid) == 'string' and cid ~= '' then return cid end
    return nil
end

-- ---------------------------------------------------------------------------------------------------------------
-- Messages and contacts
-- ---------------------------------------------------------------------------------------------------------------
local function messages(cid) return list(kvp('msgs:' .. cid)) end

local function saveMessages(cid, msgs)
    local cap = math.max(20, tonumber(cfg('MessagesKept', 150)) or 150)
    while #msgs > cap do table.remove(msgs, 1) end
    setKvp('msgs:' .. cid, msgs)
end

local function contacts(cid) return list(kvp('contacts:' .. cid)) end

local function contactBook(cid)
    local book = {}
    for _, c in ipairs(contacts(cid)) do if c.number then book[c.number] = c.name end end
    return book
end

-- The game's clock, for message times: "D12 17:30".
local function clock()
    local day, hour, minute = GetWorldTime()
    return { day = tonumber(day) or 1, hour = tonumber(hour) or 0, minute = tonumber(minute) or 0 }
end

local function clockText()
    local c = clock()
    return string.format('D%d %02d:%02d', c.day, c.hour, c.minute)
end

-- Version 0.2 kept received texts in sms:<char> (sender name, no number): they become one conversation.
local function migrate(cid)
    local old = kvp('sms:' .. cid)
    if type(old) ~= 'table' then return end
    local msgs = messages(cid)
    for _, m in ipairs(old) do
        table.insert(msgs, 1, { peer = 'old:' .. tostring(m.from or 'Unknown'), name = tostring(m.from or 'Unknown'), dir = 'in',
            text = tostring(m.text or ''), at = 0, time = tostring(m.time or ''), read = true })
    end
    saveMessages(cid, msgs)
    setKvp('sms:' .. cid, nil)
end

-- ---------------------------------------------------------------------------------------------------------------
-- The feed
-- ---------------------------------------------------------------------------------------------------------------
local feedPosts = list(kvp('feed'))

local function saveFeed()
    local cap = tonumber(cfg('FeedMaxPosts', 25)) or 25
    while #feedPosts > cap do table.remove(feedPosts) end
    setKvp('feed', feedPosts)
end

-- ---------------------------------------------------------------------------------------------------------------
-- State for the phone
-- ---------------------------------------------------------------------------------------------------------------
local openBy = {}   -- source -> true while that player's phone is open
local calls, callOf, lastCallId = {}, {}, 0   -- calls between phones: id -> call, source -> id (see Calls below)

-- Calls need Day8's voice through orp-voice; without it the phone offers none.
local function voiceCalls()
    local ok, r = pcall(function() local e = exports['orp-voice'] return e:CallsAvailable() end)
    return ok and r == true
end

local function peerOf(c, src) if c.from == src then return c.to end return c.from end

local function callView(src)
    local c = calls[callOf[src] or -1]
    if not c then return nil end
    return { state = c.state, incoming = c.to == src, number = c.numbers[peerOf(c, src)] }
end

local function services()
    local out, jobs = {}, core:GetJobs() or {}
    for _, s in ipairs(cfg('Services', DEFAULT_SERVICES)) do
        if s.id and jobs[s.id] then
            out[#out + 1] = { id = s.id, label = s.label or s.id, onDuty = #(core:GetPlayersOnDuty(s.id) or {}) }
        end
    end
    return out
end

local function buildState(source)
    local cid = charId(source)
    if cid then migrate(cid) end
    local job = core:GetJob(source) or {}
    local directory = {}
    if cfg('PublicDirectory', true) == true then
        for _, pid in ipairs(GetPlayers()) do
            local ocid = pid ~= source and charId(pid)
            if ocid then directory[#directory + 1] = { name = characterName(pid), number = numberOf(ocid) } end
        end
        table.sort(directory, function(a, b) return a.name:lower() < b.name:lower() end)
    end
    return {
        me = { name = characterName(source), number = numberOf(cid) or '—', job = job.label or 'Unemployed', onDuty = core:IsOnDuty(source) == true },
        cash = core:GetMoney(source, 'cash') or 0,
        bank = core:GetMoney(source, 'bank') or 0,
        messages = cid and messages(cid) or {},
        contacts = cid and contacts(cid) or {},
        directory = directory,
        directoryOn = cfg('PublicDirectory', true) == true,
        feed = feedPosts,
        services = services(),
        calls = voiceCalls(),
        call = callView(source),
        clock = clock(),
        limits = { text = 200, post = 180, contacts = tonumber(cfg('ContactsMax', 100)) or 100 },
    }
end

-- A phone that is open shows changes at once; a closed one learns them at the next open.
local function refresh(source)
    if source and openBy[source] then TriggerClientEvent('orp-phone:state', source, buildState(source), false) end
end

local function refreshAll()
    for src in pairs(openBy) do refresh(src) end
end

-- ---------------------------------------------------------------------------------------------------------------
-- Pacing and the phone item
-- ---------------------------------------------------------------------------------------------------------------
local lastAt = {}

local function tooSoon(src, what, seconds)
    local key = what .. ':' .. tostring(src)
    local now = os.time()
    if lastAt[key] and now - lastAt[key] < (tonumber(seconds) or 0) then return true end
    lastAt[key] = now
    return false
end

local function withPhone(source, done)
    if cfg('RequirePhoneItem', false) ~= true then return done(true) end
    GetItemCount(source, cfg('PhoneItem', 'resourceElectricParts'), function(n) done((n or 0) > 0) end)
end

-- ---------------------------------------------------------------------------------------------------------------
-- Messages between characters, and from services (the bank, dispatch, a job)
-- ---------------------------------------------------------------------------------------------------------------
local function deliver(toCid, entry, notifyText)
    local theirs = messages(toCid)
    theirs[#theirs + 1] = entry
    saveMessages(toCid, theirs)
    local target = sourceOfChar(toCid)
    if target then
        if notifyText then Notify(target, notifyText, { type = 'info' }) end
        refresh(target)
    end
end

RegisterNetEvent('orp-phone:open', function()
    local source = source
    withPhone(source, function(has)
        if not has then
            Notify(source, 'You need a phone first.', { type = 'error' })
            return
        end
        openBy[source] = true
        TriggerClientEvent('orp-phone:state', source, buildState(source), true)
    end)
end)

RegisterNetEvent('orp-phone:closed', function()
    openBy[source] = nil
end)

RegisterNetEvent('orp-phone:sms', function(to, text)
    local source = source
    if tooSoon(source, 'sms', cfg('SmsCooldownSec', 2)) then
        return Notify(source, 'Wait a moment before the next message.', { type = 'info' })
    end
    local cid = charId(source)
    if not cid then return end
    local number = normalize(to)
    text = trim(text)
    if not number then return Notify(source, 'That is not a phone number (555-1234).', { type = 'error' }) end
    if text == '' or #text > 200 then return end
    local mine = numberOf(cid)
    local toCid = ownerOf(number)
    if not toCid then return Notify(source, 'No phone has the number ' .. number .. '.', { type = 'error' }) end
    if toCid == cid then return Notify(source, 'That is your own number.', { type = 'error' }) end
    local now, at = clockText(), os.time()
    local msgs = messages(cid)
    msgs[#msgs + 1] = { peer = number, dir = 'out', text = text, at = at, time = now, read = true }
    saveMessages(cid, msgs)
    local book = contactBook(toCid)
    deliver(toCid, { peer = mine, dir = 'in', text = text, at = at, time = now, read = false },
        ('Message from %s: %s'):format(book[mine] or mine, text:sub(1, 60)))
    refresh(source)
end)

RegisterNetEvent('orp-phone:read', function(peer)
    local source = source
    local cid = charId(source)
    if not cid or type(peer) ~= 'string' or #peer > 64 then return end
    local msgs, changed = messages(cid), false
    for _, m in ipairs(msgs) do
        if m.peer == peer and m.dir == 'in' and not m.read then m.read = true; changed = true end
    end
    if changed then saveMessages(cid, msgs); refresh(source) end
end)

RegisterNetEvent('orp-phone:contact', function(action, number, name)
    local source = source
    local cid = charId(source)
    if not cid then return end
    number = normalize(number)
    if not number then return Notify(source, 'That is not a phone number (555-1234).', { type = 'error' }) end
    local book = contacts(cid)
    for i = #book, 1, -1 do if book[i].number == number then table.remove(book, i) end end
    if action == 'save' then
        name = trim(name):sub(1, 32)
        if name == '' then return Notify(source, 'Give the contact a name.', { type = 'error' }) end
        if #book >= (tonumber(cfg('ContactsMax', 100)) or 100) then return Notify(source, 'Your contact list is full.', { type = 'error' }) end
        book[#book + 1] = { number = number, name = name }
        table.sort(book, function(a, b) return a.name:lower() < b.name:lower() end)
    elseif action ~= 'delete' then
        return
    end
    setKvp('contacts:' .. cid, book)
    refresh(source)
end)

-- ---------------------------------------------------------------------------------------------------------------
-- Bank transfers (to a number; the receiver must be in town, so the bank can book it on their account)
-- ---------------------------------------------------------------------------------------------------------------
RegisterNetEvent('orp-phone:transfer', function(to, amount)
    local source = source
    if tooSoon(source, 'transfer', cfg('TransferCooldownSec', 5)) then
        return Notify(source, 'Wait a moment before the next transfer.', { type = 'info' })
    end
    local cid = charId(source)
    if not cid then return end
    local number = normalize(to)
    amount = math.floor(tonumber(amount) or 0)
    if not number or amount <= 0 then return Notify(source, 'Enter a phone number and an amount.', { type = 'error' }) end
    local max = tonumber(cfg('MaxTransfer', 100000)) or 100000
    if amount > max then return Notify(source, ('One transfer is at most $%d.'):format(max), { type = 'error' }) end
    local toCid = ownerOf(number)
    if not toCid then return Notify(source, 'No account belongs to ' .. number .. '.', { type = 'error' }) end
    if toCid == cid then return Notify(source, 'That is your own number.', { type = 'error' }) end
    local target = sourceOfChar(toCid)
    if not target then return Notify(source, 'The receiver has to be in town for a bank transfer.', { type = 'error' }) end
    local ok, err = core:TransferMoney(source, target, 'bank', amount, 'phone transfer')
    if not ok then return Notify(source, 'Transfer failed: ' .. tostring(err), { type = 'error' }) end
    local mine = numberOf(cid)
    local now, at = clockText(), os.time()
    local msgs = messages(cid)
    msgs[#msgs + 1] = { peer = number, dir = 'out', money = amount, text = ('Sent $%d'):format(amount), at = at, time = now, read = true }
    saveMessages(cid, msgs)
    local book = contactBook(toCid)
    deliver(toCid, { peer = mine, dir = 'in', money = amount, text = ('Received $%d'):format(amount), at = at, time = now, read = false },
        ('You received $%d from %s.'):format(amount, book[mine] or mine))
    Notify(source, ('Sent $%d to %s.'):format(amount, number), { type = 'success' })
    refresh(source)
end)

-- ---------------------------------------------------------------------------------------------------------------
-- Calls between phones. A call rings for RingSeconds; once answered, orp-voice puts the two callers on a channel of
-- their own until one hangs up, goes down, dies, is cuffed, switches character or leaves. Only who calls whom is
-- kept, while the call lasts: nothing about it is stored, and nothing that is said.
-- ---------------------------------------------------------------------------------------------------------------
local function restrained(src)
    local downed = rawget(_G, 'IsPlayerDowned')
    if downed then
        local ok, d = pcall(downed, src)
        if ok and d == true then return 'down' end
    end
    local ok, c = pcall(function() local e = exports['orp-police'] return e:IsCuffed(src) end)
    if ok and c == true then return 'cuffed' end
    return nil
end

local function nameFor(src, number)
    local cid = charId(src)
    return (cid and contactBook(cid)[number]) or number or 'Unknown'
end

-- What the other side hears when a call ends; nil: nothing to say.
local function endText(reason, c, p, by)
    local other = nameFor(p, c.numbers[peerOf(c, p)])
    if reason == 'noanswer' then
        return p == c.from and 'No answer.' or ('Missed call from %s.'):format(other)
    elseif p == by then
        return nil
    elseif reason == 'declined' then
        return 'Call declined.'
    elseif reason == 'cancelled' then
        return ('Missed call from %s.'):format(other)
    elseif reason == 'hangup' then
        return 'Call ended.'
    elseif reason == 'novoice' then
        return 'The call dropped: no voice on this server right now.'
    end
    return 'The call dropped.'
end

local function endCall(id, reason, by)
    local c = calls[id]
    if not c then return end
    calls[id] = nil
    for _, p in ipairs({ c.from, c.to }) do if callOf[p] == id then callOf[p] = nil end end
    if c.state == 'active' then TriggerEvent('orp-phone:callEnded', id, c.from, c.to, reason) end
    for _, p in ipairs({ c.from, c.to }) do
        if GetPlayer(p) then
            local text = endText(reason, c, p, by)
            if text then Notify(p, text, { type = 'info' }) end
            refresh(p)
        end
    end
end

local function endCallOf(src, reason)
    if callOf[src] then endCall(callOf[src], reason, src) end
end

RegisterNetEvent('orp-phone:dial', function(number)
    local source = source
    if not voiceCalls() then return Notify(source, 'Calls need voice on this server.', { type = 'error' }) end
    if tooSoon(source, 'dial', 3) then return Notify(source, 'Wait a moment before you call again.', { type = 'info' }) end
    local cid = charId(source)
    if not cid then return end
    number = normalize(number)
    if not number then return Notify(source, 'That is not a phone number (555-1234).', { type = 'error' }) end
    if callOf[source] then return Notify(source, 'You are already on the phone.', { type = 'error' }) end
    local why = restrained(source)
    if why then return Notify(source, why == 'down' and 'Not while you are down.' or 'Not while you are cuffed.', { type = 'error' }) end
    local toCid = ownerOf(number)
    if not toCid then return Notify(source, 'No phone has the number ' .. number .. '.', { type = 'error' }) end
    if toCid == cid then return Notify(source, 'That is your own number.', { type = 'error' }) end
    local target = sourceOfChar(toCid)
    if not target or restrained(target) then return Notify(source, 'No answer.', { type = 'info' }) end
    if callOf[target] then return Notify(source, nameFor(source, number) .. ' is busy.', { type = 'info' }) end
    withPhone(source, function(has)
        if not has then return Notify(source, 'You need a phone first.', { type = 'error' }) end
        withPhone(target, function(theirs)
            if not GetPlayer(source) then return end   -- the caller left while the phones were looked up
            if not theirs or not GetPlayer(target) then return Notify(source, 'No answer.', { type = 'info' }) end
            if callOf[source] or callOf[target] then return Notify(source, nameFor(source, number) .. ' is busy.', { type = 'info' }) end
            lastCallId = lastCallId + 1
            local id, mine = lastCallId, numberOf(cid)
            calls[id] = { id = id, from = source, to = target, state = 'ringing', numbers = { [source] = mine, [target] = number } }
            callOf[source], callOf[target] = id, id
            Notify(target, ('%s is calling: open your phone to answer, or /answer and /hangup.'):format(nameFor(target, mine)), { type = 'info' })
            refresh(source)
            refresh(target)
            SetTimeout(math.max(5, tonumber(cfg('RingSeconds', 25)) or 25) * 1000, function()
                local c = calls[id]
                if c and c.state == 'ringing' then endCall(id, 'noanswer') end
            end)
        end)
    end)
end)

local function answer(source)
    local id = callOf[source]
    local c = id and calls[id]
    if not c or c.state ~= 'ringing' or c.to ~= source then return Notify(source, 'Nobody is calling you.', { type = 'info' }) end
    if not voiceCalls() then return endCall(id, 'novoice') end
    c.state = 'active'
    TriggerEvent('orp-phone:callStarted', id, c.from, c.to)
    for _, p in ipairs({ c.from, c.to }) do
        Notify(p, 'On the phone: hold the radio key to talk. Hang up on the phone or with /hangup.', { type = 'success' })
        refresh(p)
    end
end

local function hangup(source)
    local id = callOf[source]
    local c = id and calls[id]
    if not c then return Notify(source, 'You are not on the phone.', { type = 'info' }) end
    endCall(id, c.state == 'active' and 'hangup' or (c.to == source and 'declined' or 'cancelled'), source)
end

RegisterNetEvent('orp-phone:answer', function() answer(source) end)
RegisterNetEvent('orp-phone:hangup', function() hangup(source) end)
RegisterCommand('answer', function(source) if source and source > 0 then answer(source) end end, { help = 'Answers the phone when it rings' })
RegisterCommand('hangup', function(source) if source and source > 0 then hangup(source) end end, { help = 'Ends or declines a phone call' })

-- A call ends when one of the two goes down, dies, is cuffed, plays another character or leaves.
AddEventHandler('playerDowned', function(player) if player and player.source then endCallOf(player.source, 'down') end end)
AddEventHandler('playerDied', function(player) if player and player.source then endCallOf(player.source, 'down') end end)
AddEventHandler('orp-police:cuffChanged', function(src, cuffed) if cuffed and type(src) == 'number' then endCallOf(src, 'cuffed') end end)
AddEventHandler('orp:playerUnloaded', function(src) endCallOf(src, 'left') end)
AddEventHandler('orp-voice:changed', function(on)
    if not on then for id in pairs(calls) do endCall(id, 'novoice') end end
    refreshAll()
end)
AddEventHandler('onResourceStop', function(name)
    if name ~= 'orp-voice' then return end
    for id in pairs(calls) do endCall(id, 'novoice') end
    refreshAll()
end)

-- ---------------------------------------------------------------------------------------------------------------
-- Service calls and the feed
-- ---------------------------------------------------------------------------------------------------------------
RegisterNetEvent('orp-phone:callService', function(service, message)
    local source = source
    service = tostring(service or ''):sub(1, 32)
    message = trim(tostring(message or ''):sub(1, 200))
    if message == '' then message = 'Assistance requested' end
    local known
    for _, s in ipairs(services()) do if s.id == service then known = s end end
    if not known then return Notify(source, 'That service is not available here.', { type = 'error' }) end
    if tooSoon(source, 'call', cfg('CallCooldownSec', 30)) then return Notify(source, 'You just called; wait a little.', { type = 'info' }) end
    local p = GetPlayer(source)
    local caller = characterName(source)
    local okDisp, dispatch = pcall(function() return exports['orp-dispatch'] end)
    local sent = false
    if okDisp and dispatch then
        sent = pcall(function() dispatch:AddCall(service, source, message, p and p.position or nil) end)
    end
    if not sent then
        for _, pid in ipairs(core:GetPlayersOnDuty(service) or {}) do
            Notify(pid, string.format('[%s CALL] %s: %s', string.upper(service), caller, message), { type = 'info' })
        end
    end
    if known.onDuty == 0 then
        Notify(source, ('Call sent to %s. Nobody is on duty right now; your call waits.'):format(known.label), { type = 'info' })
    else
        Notify(source, ('Call sent to %s (%d on duty).'):format(known.label, known.onDuty), { type = 'success' })
    end
end)

RegisterNetEvent('orp-phone:postFeed', function(text)
    local source = source
    text = trim(text)
    if text == '' or #text > 180 then return end
    if tooSoon(source, 'post', cfg('PostCooldownSec', 15)) then
        return Notify(source, 'Please wait a moment before posting again.', { type = 'info' })
    end
    local cid = charId(source)
    table.insert(feedPosts, 1, { author = characterName(source), number = numberOf(cid), text = text, time = clockText(), at = os.time() })
    saveFeed()
    refreshAll()
end)

AddEventHandler('playerDropped', function(player)
    local src = type(player) == 'table' and player.source or player
    if not src then return end
    openBy[src] = nil
    endCallOf(src, 'left')
    for _, what in ipairs({ 'sms', 'call', 'dial', 'transfer', 'post' }) do lastAt[what .. ':' .. tostring(src)] = nil end
end)

-- ---------------------------------------------------------------------------------------------------------------
-- For other resources
-- ---------------------------------------------------------------------------------------------------------------
-- Calls that are answered and still going: { { id, a = source, b = source }, ... } (orp-voice after a restart).
exports('GetActiveCalls', function()
    local out = {}
    for id, c in pairs(calls) do if c.state == 'active' then out[#out + 1] = { id = id, a = c.from, b = c.to } end end
    return out
end)
-- A player's call: { state = 'ringing'|'active', incoming, number } or nil.
exports('GetCall', function(source) return callView(tonumber(source) or -1) end)
-- The phone number of a player's current character (nil without a character).
exports('GetPhoneNumber', function(source) return numberOf(charId(source)) end)
-- The online player who has a number, or nil.
exports('GetPlayerByNumber', function(number) return sourceOfChar(ownerOf(number)) end)
-- A message from a service ('Bank', 'Dispatch', a job) to a player (server id) or a number; it reaches offline
-- characters too. Returns true, or false and why.
exports('SendText', function(to, from, text)
    text = trim(text):sub(1, 400)
    from = trim(from):sub(1, 32)
    if text == '' or from == '' then return false, 'empty message' end
    local toCid = type(to) == 'number' and charId(to) or ownerOf(to)
    if not toCid then return false, 'no such phone' end
    deliver(toCid, { peer = 'svc:' .. from, name = from, dir = 'in', text = text, at = os.time(), time = clockText(), read = false },
        ('Message from %s: %s'):format(from, text:sub(1, 60)))
    return true
end)
