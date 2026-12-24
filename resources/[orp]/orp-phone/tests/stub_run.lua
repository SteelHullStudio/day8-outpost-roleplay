-- Runs orp-phone's server script against stub natives and a fake orp-core.
-- usage: luajit tests/stub_run.lua <path to resources/[orp]/orp-phone>   (LuaJIT or Lua 5.1: uses setfenv)
local dir = assert(arg[1], 'usage: luajit tests/stub_run.lua <orp-phone folder>')
local passes, failures = 0, 0
local function check(ok, what)
    if ok then passes = passes + 1; print('PASS ' .. what) else failures = failures + 1; print('FAIL ' .. what) end
end

local function deepcopy(v)
    if type(v) ~= 'table' then return v end
    local o = {}
    for k, x in pairs(v) do o[deepcopy(k)] = deepcopy(x) end
    return o
end

-- A tiny JSON decoder for the 0.2 inbox string (arrays of flat objects with string values).
local function jsonDecode(s)
    local out = {}
    for obj in s:gmatch('{(.-)}') do
        local t = {}
        for k, v in obj:gmatch('"(%w+)"%s*:%s*"(.-)"') do t[k] = v end
        out[#out + 1] = t
    end
    return out
end

local function newWorld(store, opts)
    opts = opts or {}
    local W = { kvp = store or {}, online = {}, chars = {}, names = {}, money = {}, onDuty = {}, notes = {}, sent = {},
        handlers = {}, events = {}, exports = {}, time = { 12, 17, 30 }, timers = {}, cmds = {}, fired = {}, downed = {},
        cuffed = {}, voice = opts.voice, gone = {}, items = {}, pendingItems = nil }
    local S = { pairs = pairs, ipairs = ipairs, next = next, type = type, tostring = tostring, tonumber = tonumber, math = math,
        string = string, table = table, os = os, pcall = pcall, error = error, print = function() end, select = select, rawget = rawget }
    S._G = S
    S.json = { decode = jsonDecode, encode = function() return '' end }
    S.GetResourceKvp = function(k) return deepcopy(W.kvp[k]) end
    S.SetResourceKvp = function(k, v) W.kvp[k] = deepcopy(v) end
    S.DeleteResourceKvp = function(k) W.kvp[k] = nil end
    S.GetPlayers = function() local t = {} for _, s in ipairs(W.online) do t[#t + 1] = s end return t end
    S.GetPlayerCharacterId = function(src) return W.chars[src] end
    S.GetPlayerSteamId = function(src) return 'steam' .. src end
    S.GetPlayerName = function(src) return W.names[src] end
    S.GetPlayer = function(src)
        if W.gone[src] then return nil end
        return { source = src, name = W.names[src], position = { x = 1, y = 2, z = 3 } }
    end
    S.GetWorldTime = function() return W.time[1], W.time[2], W.time[3] end
    S.Notify = function(src, text, opts) W.notes[#W.notes + 1] = { src = src, text = text, type = opts and opts.type } end
    S.TriggerClientEvent = function(name, src, ...) W.sent[#W.sent + 1] = { name = name, src = src, args = { ... } } end
    S.RegisterNetEvent = function(name, fn) W.handlers[name] = fn end
    S.AddEventHandler = function(name, fn) W.events[name] = fn end
    -- items: W.items[src]; with W.pendingItems a list, the answer waits until the test runs it (as the game answers later)
    S.GetItemCount = function(src, item, cb)
        if W.pendingItems then W.pendingItems[#W.pendingItems + 1] = function() cb(W.items[src] or 0) end else cb(W.items[src] or 0) end
    end
    S.SetTimeout = function(ms, fn) W.timers[#W.timers + 1] = { ms = ms, fn = fn } end
    S.RegisterCommand = function(name, fn) W.cmds[name] = fn end
    S.TriggerEvent = function(name, ...) W.fired[#W.fired + 1] = { name = name, args = { ... } } end
    S.IsPlayerDowned = function(src) return W.downed[src] == true end
    -- orp-voice and orp-police as Day8 calls them with e:Fn(...): the proxy itself comes first
    local voice = { CallsAvailable = function() return W.voice == true end }
    local police = { IsCuffed = function(_, src) return W.cuffed[src] == true end }
    local core = {
        GetCharacter = function(_, src) return W.names[src] and { name = W.names[src] } or nil end,
        GetJob = function() return { label = 'Unemployed' } end,
        IsOnDuty = function() return false end,
        GetMoney = function(_, src, acc) return (W.money[src] or {})[acc] or 0 end,
        TransferMoney = function(_, from, to, acc, amount)
            local f = W.money[from] or {}
            if (f[acc] or 0) < amount then return false, 'not enough money' end
            f[acc] = f[acc] - amount
            W.money[to] = W.money[to] or {}
            W.money[to][acc] = (W.money[to][acc] or 0) + amount
            return true
        end,
        GetJobs = function() return { police = {}, ambulance = {}, mechanic = {}, taxi = {} } end,
        GetPlayersOnDuty = function(_, id) return W.onDuty[id] or {} end,
    }
    S.exports = setmetatable({}, {
        __index = function(_, res)
            if res == 'orp-core' then return core end
            if res == 'orp-dispatch' then error('no running resource orp-dispatch') end
            if res == 'orp-voice' and W.voice ~= nil then return voice end
            if res == 'orp-police' then return police end
            return nil
        end,
        __call = function(_, name, fn) W.exports[name] = fn end,
    })
    local cfgEnv = {}
    local cf = assert(loadfile(dir .. '/config.default.lua'))
    setfenv(cf, cfgEnv); cf()
    S.Config = cfgEnv.Config
    W.cfg = S.Config
    local f = assert(loadfile(dir .. '/server/main.lua'))
    setfenv(f, S); f()

    function W.join(src, cid, name, bank)
        W.online[#W.online + 1] = src
        W.chars[src] = cid; W.names[src] = name
        W.money[src] = { bank = bank or 1000, cash = 50 }
    end
    function W.leave(src)
        for i, s in ipairs(W.online) do if s == src then table.remove(W.online, i) break end end
        W.events.playerDropped({ source = src })
        W.gone[src] = true
    end
    function W.answerItems()
        while W.pendingItems and #W.pendingItems > 0 do table.remove(W.pendingItems, 1)() end
    end
    function W.fire(src, name, ...)
        S.source = src
        W.handlers[name](...)
    end
    function W.lastState(src)
        for i = #W.sent, 1, -1 do
            local e = W.sent[i]
            if e.name == 'orp-phone:state' and e.src == src then return e.args[1], e.args[2] end
        end
    end
    function W.noted(src, pat)
        for _, n in ipairs(W.notes) do if n.src == src and n.text:find(pat, 1, true) then return true end end
        return false
    end
    function W.msgs(cid) return W.kvp['msgs:' .. cid] or {} end
    function W.firedLast(name)
        for i = #W.fired, 1, -1 do if W.fired[i].name == name then return W.fired[i].args end end
    end
    function W.runTimers() local list = W.timers W.timers = {} for _, t in ipairs(list) do t.fn() end end
    function W.clock(sec) os.time = function() return sec end end
    W.clock(1000)
    return W
end

-- the same first choice as the server (version 0.2's number)
local function firstChoice(cid)
    local hash = 0
    for i = 1, #cid do hash = (hash * 31 + string.byte(cid, i)) % 900000 end
    return (hash % 9000) + 1000
end

-- 1. numbers: one per character, kept, the 0.2 number first, never twice
do
    local W = newWorld()
    W.join(1, 'charA', 'Alice Adams'); W.join(2, 'charB', 'Bob Brown')
    W.fire(1, 'orp-phone:open')
    local st, openNow = W.lastState(1)
    check(st and openNow == true and st.me.number == string.format('555-%04d', firstChoice('charA')), 'numbers: the first number is the one 0.2 showed')
    W.fire(1, 'orp-phone:open')
    check(W.lastState(1).me.number == st.me.number, 'numbers: the same number at the next open')
    check(W.kvp['owner:' .. st.me.number] == 'charA', 'numbers: the number book knows the owner')
    -- another character whose first choice is taken gets the next free number
    local W2 = newWorld()
    W2.kvp['owner:' .. string.format('555-%04d', firstChoice('charC'))] = 'someoneElse'
    W2.join(3, 'charC', 'Carl'); W2.fire(3, 'orp-phone:open')
    local n = W2.lastState(3).me.number
    check(n ~= string.format('555-%04d', firstChoice('charC')) and W2.kvp['owner:' .. n] == 'charC', 'numbers: a taken number is never given twice')
    local dirList = W.lastState(1).directory
    check(type(dirList) == 'table' and #dirList == 1 and dirList[1].name == 'Bob Brown', 'numbers: the directory lists the others in town')
end

-- 2. messages: online and offline, both sides keep the conversation, unread and read
do
    local W = newWorld()
    W.join(1, 'charA', 'Alice'); W.join(2, 'charB', 'Bob')
    W.fire(1, 'orp-phone:open'); W.fire(2, 'orp-phone:open')
    local na, nb = W.lastState(1).me.number, W.lastState(2).me.number
    W.fire(1, 'orp-phone:sms', nb, '  hello Bob  ')
    local a, b = W.msgs('charA'), W.msgs('charB')
    check(#a == 1 and a[1].dir == 'out' and a[1].peer == nb and a[1].text == 'hello Bob', 'sms: the sender keeps the sent message')
    check(#b == 1 and b[1].dir == 'in' and b[1].peer == na and b[1].read == false, 'sms: the receiver gets it unread')
    check(W.noted(2, 'Message from ' .. na), 'sms: the receiver is told')
    local bs, bOpen = W.lastState(2)
    check(bOpen == false and #bs.messages == 1, 'sms: an open phone updates at once')
    W.fire(2, 'orp-phone:read', na)
    check(W.msgs('charB')[1].read == true, 'sms: read marks the conversation read')
    W.clock(1003)
    W.leave(2)
    W.fire(1, 'orp-phone:sms', nb, 'are you there?')
    check(#W.msgs('charB') == 2, 'sms: a text reaches a character who is not in town')
    W.clock(1006)
    W.fire(1, 'orp-phone:sms', '555-0001', 'x')
    check(W.noted(1, 'not a phone number'), 'sms: 555-0001 is no number')
    W.clock(1009)
    W.fire(1, 'orp-phone:sms', '555-9999', 'x')
    check(W.noted(1, 'No phone has the number 555-9999'), 'sms: an unknown number is refused')
    W.clock(1012)
    W.fire(1, 'orp-phone:sms', na, 'me')
    check(W.noted(1, 'your own number'), 'sms: texting yourself is refused')
    W.fire(1, 'orp-phone:sms', nb, 'again')
    check(W.noted(1, 'Wait a moment'), 'sms: two texts in a row are paced')
end

-- 3. contacts
do
    local W = newWorld()
    W.join(1, 'charA', 'Alice')
    W.fire(1, 'orp-phone:open')
    W.fire(1, 'orp-phone:contact', 'save', '5551234', '  Zed  ')
    W.fire(1, 'orp-phone:contact', 'save', '555-2345', 'amy')
    local c = W.kvp['contacts:charA']
    check(c and #c == 2 and c[1].name == 'amy' and c[2].number == '555-1234' and c[2].name == 'Zed', 'contacts: saved, sorted by name, numbers written 555-1234')
    W.fire(1, 'orp-phone:contact', 'save', '555-1234', 'Zed Z')
    check(#W.kvp['contacts:charA'] == 2, 'contacts: saving a number again renames it')
    W.fire(1, 'orp-phone:contact', 'save', '555-3456', '   ')
    check(W.noted(1, 'Give the contact a name') and #W.kvp['contacts:charA'] == 2, 'contacts: a contact needs a name')
    W.fire(1, 'orp-phone:contact', 'delete', '555-2345')
    check(#W.kvp['contacts:charA'] == 1, 'contacts: delete')
end

-- 4. bank transfers to a number
do
    local W = newWorld()
    W.join(1, 'charA', 'Alice', 500); W.join(2, 'charB', 'Bob', 0)
    W.fire(1, 'orp-phone:open'); W.fire(2, 'orp-phone:open')
    local nb = W.lastState(2).me.number
    W.fire(1, 'orp-phone:transfer', nb, '120.9')
    check(W.money[1].bank == 380 and W.money[2].bank == 120, 'transfer: $120 moves from bank to bank')
    local a, b = W.msgs('charA'), W.msgs('charB')
    check(a[#a].money == 120 and b[#b].money == 120 and b[#b].dir == 'in', 'transfer: both conversations show it')
    W.clock(1010)
    W.fire(1, 'orp-phone:transfer', nb, 1000)
    check(W.noted(1, 'Transfer failed') and W.money[2].bank == 120, 'transfer: not more than the account holds')
    W.clock(1020)
    W.leave(2)
    W.fire(1, 'orp-phone:transfer', nb, 10)
    check(W.noted(1, 'has to be in town'), 'transfer: the receiver must be in town')
    W.clock(1030)
    W.fire(1, 'orp-phone:transfer', nb, 1e9)
    check(W.noted(1, 'at most'), 'transfer: one transfer has a maximum')
end

-- 5. the feed survives a restart; 0.2 texts become one old conversation
do
    local W = newWorld()
    W.join(1, 'charA', 'Alice')
    W.fire(1, 'orp-phone:open')
    W.fire(1, 'orp-phone:postFeed', 'Selling a truck')
    local W2 = newWorld(W.kvp)
    W2.join(1, 'charA', 'Alice'); W2.fire(1, 'orp-phone:open')
    local feed = W2.lastState(1).feed
    check(#feed == 1 and feed[1].text == 'Selling a truck' and feed[1].author == 'Alice', 'feed: posts are kept after a restart')
    local W3 = newWorld({ ['sms:charA'] = '[{"from":"Old Pal","text":"hi there","time":"10:00"}]' })
    W3.join(1, 'charA', 'Alice'); W3.fire(1, 'orp-phone:open')
    local m = W3.msgs('charA')
    check(#m == 1 and m[1].peer == 'old:Old Pal' and m[1].text == 'hi there' and W3.kvp['sms:charA'] == nil, 'migration: 0.2 texts are kept as an old conversation')
end

-- 6. service calls and the exports
do
    local W = newWorld()
    W.join(1, 'charA', 'Alice'); W.join(2, 'charB', 'Officer Bob')
    W.onDuty.police = { 2 }
    W.fire(1, 'orp-phone:callService', 'taxi', 'x')
    check(W.noted(1, 'not available'), 'call: a job that is not a 911 service is refused')
    W.fire(1, 'orp-phone:callService', 'police', 'robbery at the bank')
    check(W.noted(2, '[POLICE CALL] Alice: robbery at the bank') and W.noted(1, '1 on duty'), 'call: without orp-dispatch the officers on duty are told')
    W.fire(2, 'orp-phone:open')
    local nb = W.lastState(2).me.number
    check(W.exports.GetPhoneNumber(2) == nb and W.exports.GetPlayerByNumber(nb) == 2, 'exports: number of a player and player of a number')
    local ok = W.exports.SendText(nb, 'Bank', 'Your loan is due')
    local m = W.msgs('charB')
    check(ok == true and m[#m].peer == 'svc:Bank' and m[#m].read == false, 'exports: SendText leaves a service message')
end

-- 7. calls between phones: only with voice; ring, answer, hang up; a call ends when one goes down, is cuffed, plays
--    another character or leaves; nothing about a call is stored
do
    local W = newWorld()
    W.join(1, 'charA', 'Ann Lee')
    W.join(2, 'charB', 'Bob Ray')
    W.fire(1, 'orp-phone:open')
    W.fire(2, 'orp-phone:open')
    local numB = W.lastState(2).me.number
    check(W.lastState(1).calls == false, 'calls: without orp-voice the phone offers no calls')
    W.fire(1, 'orp-phone:dial', numB)
    check(W.noted(1, 'Calls need voice on this server.') and not W.firedLast('orp-phone:callStarted') and W.lastState(2).call == nil,
        'calls: without voice a dial does nothing but say so')
end
do
    local W = newWorld(nil, { voice = true })
    W.join(1, 'charA', 'Ann Lee')
    W.join(2, 'charB', 'Bob Ray')
    W.join(3, 'charC', 'Cy Doe')
    for src = 1, 3 do W.fire(src, 'orp-phone:open') end
    local numA, numB = W.lastState(1).me.number, W.lastState(2).me.number
    check(W.lastState(1).calls == true, 'calls: with voice the phone offers calls')
    W.fire(1, 'orp-phone:dial', numB)
    local a, b = W.lastState(1), W.lastState(2)
    check(a.call and a.call.state == 'ringing' and a.call.incoming == false and a.call.number == numB, 'calls: the caller sees Calling')
    check(b.call and b.call.state == 'ringing' and b.call.incoming == true and b.call.number == numA and W.noted(2, 'is calling'),
        'calls: the other phone rings, with a notification')
    W.clock(1010)
    W.fire(3, 'orp-phone:dial', numB)
    check(W.noted(3, 'is busy'), 'calls: a phone that rings is busy for a third')
    W.fire(2, 'orp-phone:answer')
    local started = W.firedLast('orp-phone:callStarted')
    check(started and started[2] == 1 and started[3] == 2, 'calls: answered, orp-voice is told who talks with whom')
    check(W.lastState(1).call.state == 'active' and W.lastState(2).call.state == 'active', 'calls: both phones show the call')
    local active = W.exports.GetActiveCalls()
    check(#active == 1 and active[1].a == 1 and active[1].b == 2, 'calls: GetActiveCalls has it (for orp-voice after a restart)')
    W.fire(1, 'orp-phone:hangup')
    local ended = W.firedLast('orp-phone:callEnded')
    check(ended and ended[4] == 'hangup' and W.noted(2, 'Call ended.') and W.lastState(2).call == nil and W.lastState(1).call == nil,
        'calls: hung up, the other is told and both phones are free')
    -- no answer
    W.clock(1020)
    W.fire(1, 'orp-phone:dial', numB)
    W.runTimers()
    check(W.noted(1, 'No answer.') and W.noted(2, 'Missed call from') and W.lastState(2).call == nil, 'calls: not answered in time, a missed call')
    -- what ends a call
    local function connect(t)
        W.clock(t)
        W.fire(1, 'orp-phone:dial', numB)
        W.fire(2, 'orp-phone:answer')
        return W.lastState(1).call and W.lastState(1).call.state == 'active'
    end
    check(connect(1030), 'calls: connected again')
    W.downed[2] = true
    W.events.playerDowned({ source = 2 })
    ended = W.firedLast('orp-phone:callEnded')
    check(ended and ended[4] == 'down' and W.noted(1, 'The call dropped.'), 'calls: the other goes down, the call drops')
    W.clock(1040)
    W.fire(2, 'orp-phone:dial', numA)
    check(W.noted(2, 'Not while you are down.'), 'calls: a downed player cannot call')
    W.downed[2] = nil
    check(connect(1050), 'calls: up again, connected')
    W.cuffed[2] = true
    W.events['orp-police:cuffChanged'](2, true, 'charB')
    check(W.firedLast('orp-phone:callEnded')[4] == 'cuffed', 'calls: cuffed, the call drops')
    W.clock(1060)
    W.fire(1, 'orp-phone:dial', numB)
    check(W.noted(1, 'No answer.') and W.lastState(2).call == nil, 'calls: a cuffed player cannot be called')
    W.cuffed[2] = nil
    check(connect(1070), 'calls: uncuffed, connected')
    W.events['orp:playerUnloaded'](2, 'charB')
    check(W.firedLast('orp-phone:callEnded')[4] == 'left', 'calls: another character, the call drops')
    check(connect(1080), 'calls: connected once more')
    W.events['orp-voice:changed'](false)
    check(W.firedLast('orp-phone:callEnded')[4] == 'novoice' and W.noted(1, 'no voice on this server right now'), 'calls: voice switched off, the call drops')
    W.voice = true
    check(connect(1090), 'calls: and the last one')
    W.leave(2)
    check(W.firedLast('orp-phone:callEnded')[4] == 'left' and W.lastState(1).call == nil, 'calls: the other leaves, the call ends')
    local kept = false
    for k in pairs(W.kvp) do if k:find('call') then kept = true end end
    local log = 0
    for _, n in ipairs(W.fired) do if n.name == 'orp:log' then log = log + 1 end end
    check(not kept and log == 0, 'calls: nothing about a call is stored or logged')
    check(W.cmds.answer ~= nil and W.cmds.hangup ~= nil, 'calls: /answer and /hangup for a phone that is put away')
end

-- 8. with a phone item: the game answers later; a caller who leaves meanwhile leaves no call behind
do
    local W = newWorld(nil, { voice = true })
    W.cfg.RequirePhoneItem = true
    W.items = { [1] = 1, [2] = 1 }
    W.join(1, 'charA', 'Ann Lee')
    W.join(2, 'charB', 'Bob Ray')
    local numB = W.exports.GetPhoneNumber(2)
    W.pendingItems = {}
    W.fire(1, 'orp-phone:dial', numB)
    W.answerItems()
    check(W.exports.GetCall(2) ~= nil and W.exports.GetCall(2).state == 'ringing', 'phone item: both have one, the call rings')
    W.fire(1, 'orp-phone:hangup')
    W.clock(1100)
    W.notes = {}
    W.fire(1, 'orp-phone:dial', numB)
    table.remove(W.pendingItems, 1)()   -- the caller's phone is found ...
    W.leave(1)                          -- ... the caller leaves before the other phone is
    W.answerItems()
    check(W.exports.GetCall(2) == nil and not W.noted(2, 'is calling'), 'phone item: a caller who left meanwhile leaves no call ringing')
    W.items[2] = 0
    W.join(3, 'charC', 'Cy Doe')
    W.items[3] = 1
    W.clock(1200)
    W.fire(3, 'orp-phone:dial', numB)
    W.answerItems()
    check(W.exports.GetCall(2) == nil and W.noted(3, 'No answer.'), 'phone item: a phone without its item does not ring')
end

print(('%d passed, %d failed'):format(passes, failures))
os.exit(failures == 0 and 0 or 1)
