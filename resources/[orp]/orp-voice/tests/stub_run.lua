-- Runs orp-voice's server and client scripts with Day8's voice natives faked: job radios on duty and what takes them
-- (off duty, downed, dead, cuffed, another character), the dispatch channel, phone calls, whisper/normal/shout, the HUD
-- sign at most four times a second, and a server without voice (switched off, or a Day8Core without it).
-- Other resources are called the way Day8 calls exports (a new proxy for each exports['res']).
-- usage: luajit tests/stub_run.lua <orp-voice folder>   (LuaJIT or Lua 5.1: uses setfenv)
local dir = assert(arg[1], 'usage: luajit tests/stub_run.lua <orp-voice folder>')
local unpack = unpack or table.unpack
local passes, failures = 0, 0
local function check(ok, what)
    if ok then passes = passes + 1; print('PASS ' .. what) else failures = failures + 1; print('FAIL ' .. what) end
end

local function baseEnv(W)
    local S = { pairs = pairs, ipairs = ipairs, next = next, type = type, tostring = tostring, tonumber = tonumber, math = math,
        string = string, table = setmetatable({ unpack = unpack }, { __index = table }), os = os, pcall = pcall, error = error,
        select = select, rawget = rawget, setmetatable = setmetatable, unpack = unpack }
    S._G = S
    S.print = function(...)
        local t = {}
        for i = 1, select('#', ...) do t[#t + 1] = tostring((select(i, ...))) end
        W.prints[#W.prints + 1] = table.concat(t, ' ')
    end
    S.GetGameTimer = function() return W.now end
    S.SetTimeout = function(ms, fn) W.timers[#W.timers + 1] = { at = W.now + ms, fn = fn } end
    S.AddEventHandler = function(name, fn) W.handlers[name] = W.handlers[name] or {}; table.insert(W.handlers[name], fn) end
    S.RegisterNetEvent = function(name, fn) W.netHandlers[name] = fn end
    S.TriggerEvent = function(name, ...)
        W.events[#W.events + 1] = { name = name, args = { ... }, at = W.now }
        for _, fn in ipairs(W.handlers[name] or {}) do fn(...) end
    end
    local cfgEnv = {}
    local cf = assert(loadfile(dir .. '/config.default.lua'))
    setfenv(cf, cfgEnv); cf()
    S.Config = cfgEnv.Config
    return S
end

local function runTimers(W, ms)
    local stop = W.now + ms
    while true do
        table.sort(W.timers, function(a, b) return a.at < b.at end)
        local t = W.timers[1]
        if not t or t.at > stop then break end
        table.remove(W.timers, 1)
        W.now = math.max(W.now, t.at)
        t.fn()
    end
    W.now = stop
end

local function newServer(opts)
    opts = opts or {}
    local W = { players = {}, chars = {}, jobs = {}, duty = {}, cuffed = {}, downed = {}, items = {}, channels = {}, ranges = {},
        prints = {}, toClient = {}, notes = {}, handlers = {}, netHandlers = {}, events = {}, timers = {}, now = 0,
        voice = opts.voice ~= false, others = {}, activeCalls = {} }
    local S = baseEnv(W)
    S.GetCurrentResourceName = function() return 'orp-voice' end
    S.GetPlayer = function(src) return W.players[src] and { source = src } or nil end
    S.GetPlayers = function() local t = {} for s in pairs(W.players) do t[#t + 1] = s end table.sort(t) return t end
    S.GetPlayerCharacterId = function(src) return W.chars[src] end
    S.Notify = function(src, text) W.notes[#W.notes + 1] = { src = src, text = text } end
    S.TriggerClientEvent = function(name, src, ...)
        W.toClient[#W.toClient + 1] = { name = name, src = src, args = { ... }, n = select('#', ...) }
    end
    S.IsPlayerDowned = function(src) return W.downed[src] == true end
    S.GetItemCount = function(src, _, cb) cb(W.items[src] or 0, 'game') end
    if opts.natives ~= false then
        S.IsVoiceEnabled = function() return W.voice end
        S.AddPlayerToVoiceChannel = function(src, ch)
            if not W.voice then return false, 'Voice has to be on' end
            W.channels[ch] = W.channels[ch] or {}
            W.channels[ch][src] = true
            return true
        end
        S.RemovePlayerFromVoiceChannel = function(src, ch)
            local c = W.channels[ch]
            if not c or not c[src] then return false end
            c[src] = nil
            if not next(c) then W.channels[ch] = nil end
            return true
        end
        S.SetPlayerVoiceRange = function(src, m) W.ranges[src] = m return true end
    end
    -- other resources as their own scripts define their exports (no self argument), called the Day8 way
    W.others['orp-core'] = {
        GetJob = function(p) return type(p) == 'number' and { name = W.jobs[p] or 'unemployed' } or { name = 'unemployed' } end,
        IsOnDuty = function(p) return type(p) == 'number' and W.duty[p] == true end,
    }
    W.others['orp-police'] = { IsCuffed = function(p) return type(p) == 'number' and W.cuffed[p] == true end }
    W.others['orp-phone'] = { GetActiveCalls = function() return W.activeCalls end }
    local function day8Proxy(res)
        local proxy = {}
        return setmetatable(proxy, { __index = function(_, fn)
            return function(...)
                local n, args = select('#', ...), { ... }
                local t = W.others[res]
                if not t or not t[fn] then error(("no running resource '%s' (for export %s)"):format(res, fn)) end
                return t[fn](unpack(args, (n > 0 and args[1] == proxy) and 2 or 1, n))
            end
        end })
    end
    W.exports = {}
    S.exports = setmetatable({}, { __index = function(_, res) return day8Proxy(res) end, __call = function(_, name, fn) W.exports[name] = fn end })
    if opts.config then opts.config(S.Config) end
    local f = assert(loadfile(dir .. '/server/main.lua'))
    setfenv(f, S); f()
    function W.emit(name, ...) S.TriggerEvent(name, ...) end
    function W.start() W.emit('onResourceStart', 'orp-voice') end
    function W.run(ms) runTimers(W, ms) end
    function W.join(src) W.players[src] = true W.chars[src] = '7656119800000000' .. src W.emit('orp:playerLoaded', src) end
    function W.leave(src) W.emit('playerDropped', { source = src }) W.players[src] = nil end
    function W.duty_(src, job, on) W.jobs[src] = job W.duty[src] = on W.emit('orp:dutyChanged', W.chars[src], job, on) end
    function W.net(src, name, ...) S.source = src W.netHandlers[name](...) end
    function W.on(src)
        local t = {}
        for ch, m in pairs(W.channels) do if m[src] then t[#t + 1] = ch end end
        table.sort(t)
        return table.concat(t, ',')
    end
    function W.lastTo(src, name)
        for i = #W.toClient, 1, -1 do
            local e = W.toClient[i]
            if e.src == src and e.name == name then return e end
        end
    end
    function W.noted(src, pat)
        for i = #W.notes, 1, -1 do if W.notes[i].src == src and W.notes[i].text:find(pat) then return W.notes[i].text end end
    end
    return W
end

-- 1. job radios: on duty, the job's channel, and dispatch for police and EMS
do
    local W = newServer()
    W.start()
    check(#W.prints == 1 and W.prints[1]:find('voice is on', 1, true), 'start: one line in the log, voice is on')
    for src = 1, 4 do W.join(src) end
    W.duty_(1, 'police', true)
    W.duty_(2, 'ambulance', true)
    W.duty_(3, 'mechanic', true)
    W.duty_(4, 'trucker', true)
    check(W.on(1) == 'orp:dispatch,orp:police', 'radio: police on duty hear police and dispatch')
    check(W.on(2) == 'orp:ambulance,orp:dispatch', 'radio: EMS on duty hear EMS and dispatch')
    check(W.on(3) == 'orp:mechanic', 'radio: a mechanic on duty hears the mechanics only')
    check(W.on(4) == '', 'radio: a trucker gets no radio')
    local told = W.lastTo(1, 'orp-voice:radio')
    check(told and #told.args[1] == 2 and told.args[1][1].label == 'Police' and told.args[1][2].label == 'Dispatch',
        'radio: the officer\'s game is told its channels, own job first')
    check(W.noted(1, '^Radio on: Police, Dispatch'), 'radio: and the officer is told')
    W.duty_(1, 'police', false)
    check(W.on(1) == '' and W.noted(1, '^Radio off'), 'radio: off duty, no radio')
end

-- 2. downed, dead, cuffed: no radio; back up, respawned, uncuffed: the radio again
do
    local W = newServer()
    W.start()
    W.join(1)
    W.duty_(1, 'ambulance', true)
    W.downed[1] = true
    W.emit('playerDowned', { source = 1 })
    check(W.on(1) == '', 'down: a downed medic has no radio')
    W.downed[1] = nil
    W.emit('playerRevived', { source = 1 })
    check(W.on(1) == 'orp:ambulance,orp:dispatch', 'down: revived, the radio is back')
    W.emit('playerDied', { source = 1 })
    check(W.on(1) == '', 'dead: no radio')
    W.emit('playerSpawned', { source = 1 }, 'Respawn')
    check(W.on(1) == 'orp:ambulance,orp:dispatch', 'dead: respawned and still on duty, the radio is back')
    W.cuffed[1] = true
    W.emit('orp-police:cuffChanged', 1, true, W.chars[1])
    check(W.on(1) == '', 'cuffed: no radio')
    W.cuffed[1] = nil
    W.emit('orp-police:cuffChanged', 1, false, W.chars[1])
    check(W.on(1) == 'orp:ambulance,orp:dispatch', 'cuffed: uncuffed, the radio is back')
    W.emit('orp:playerUnloaded', 1, W.chars[1])
    check(W.on(1) == '', 'another character: the radio goes with the medic')
end

-- 3. phone calls: both callers on a channel of their own until the call ends or one of them leaves
do
    local W = newServer()
    W.start()
    W.join(1) W.join(2) W.join(3)
    W.emit('orp-phone:callStarted', 5, 1, 2)
    check(W.on(1) == 'orp:call:5' and W.on(2) == 'orp:call:5' and W.on(3) == '', 'call: the two callers share a channel, nobody else')
    local c = W.lastTo(2, 'orp-voice:call')
    check(c and c.args[1] and c.args[1].channel == 'orp:call:5', 'call: their games put the radio key on the call')
    W.emit('orp-phone:callEnded', 5, 1, 2, 'hangup')
    c = W.lastTo(1, 'orp-voice:call')
    check(W.on(1) == '' and W.on(2) == '' and c and c.args[1] == nil, 'call: hung up, both are off it and told')
    W.emit('orp-phone:callStarted', 6, 1, 3)
    W.leave(3)
    check(W.on(1) == '', 'call: the other leaves, the call channel is gone')
    -- an officer on the phone keeps hearing the radio
    W.duty_(1, 'police', true)
    W.emit('orp-phone:callStarted', 7, 1, 2)
    check(W.on(1) == 'orp:call:7,orp:dispatch,orp:police', 'call: an officer on the phone still hears the radio')
end

-- 4. whisper, normal, shout on one key
do
    local W = newServer()
    W.start()
    W.join(1)
    W.net(1, 'orp-voice:range')
    check(W.ranges[1] == 40 and W.lastTo(1, 'orp-voice:range').args[1].label == 'Shout', 'range: normal -> shout, 40 m')
    W.net(1, 'orp-voice:range')
    check(W.ranges[1] == 40, 'range: a second press within 200 ms is not a step')
    W.run(300)
    W.net(1, 'orp-voice:range')
    check(W.ranges[1] == 3 and W.lastTo(1, 'orp-voice:range').args[1].label == 'Whisper', 'range: shout -> whisper, 3 m')
    W.run(300)
    W.net(1, 'orp-voice:range')
    check(W.ranges[1] == nil and W.lastTo(1, 'orp-voice:range').args[1].label == 'Normal', 'range: whisper -> normal, the server\'s own range')
    W.run(300)
    W.net(1, 'orp-voice:range')
    W.emit('orp:playerUnloaded', 1, W.chars[1])
    check(W.ranges[1] == nil and W.lastTo(1, 'orp-voice:range').args[1].label == 'Normal', 'range: another character starts at normal')
end

-- 5. voice switched off on the server: silent, one line; switched on later: one line, and the radios come
do
    local W = newServer({ voice = false })
    W.start()
    check(#W.prints == 1 and W.prints[1]:find('voice is off', 1, true), 'no voice: one line in the log')
    W.join(1)
    W.duty_(1, 'police', true)
    W.emit('orp-phone:callStarted', 8, 1, 1)
    W.net(1, 'orp-voice:range')
    check(next(W.channels) == nil and W.ranges[1] == nil, 'no voice: no channel, no range')
    check(W.exports.CallsAvailable() == false and W.exports.IsActive() == false, 'no voice: orp-phone is told calls are not there')
    check(W.noted(1, 'Radio') == nil, 'no voice: no radio messages either')
    W.voice = true
    W.run(16000)
    check(#W.prints == 2 and W.prints[2]:find('voice is on', 1, true), 'switched on: one more line')
    check(W.on(1) == 'orp:dispatch,orp:police', 'switched on: the officer on duty gets the radio')
    W.voice = false
    W.run(16000)
    check(#W.prints == 3 and W.on(1) == '', 'switched off again: one line, the radio is gone')
end

-- 6. a Day8Core without voice: one line, nothing else happens, nothing breaks
do
    local W = newServer({ natives = false })
    W.start()
    check(#W.prints == 1 and W.prints[1]:find('no voice in this Day8Core', 1, true), 'old core: one line in the log')
    local ok, err = pcall(function()
        W.join(1)
        W.duty_(1, 'police', true)
        W.emit('orp-phone:callStarted', 9, 1, 1)
        W.net(1, 'orp-voice:range')
        W.emit('playerDowned', { source = 1 })
        W.run(60000)
    end)
    check(ok, 'old core: duty, calls, keys and downs go on without errors (' .. tostring(err) .. ')')
    check(#W.prints == 1 and #W.toClient == 0, 'old core: nothing more in the log, nothing sent to players')
end

-- 7. a radio item, when the server owner names one
do
    local W = newServer({ config = function(c) c.Radio.Item = 'orpRadio' end })
    W.start()
    W.join(1)
    W.duty_(1, 'police', true)
    check(W.on(1) == '', 'item: without the radio item, no radio')
    W.items[1] = 1
    W.run(11000)
    check(W.on(1) == 'orp:dispatch,orp:police', 'item: with it in the bag, the radio comes')
    W.items[1] = 0
    W.run(11000)
    check(W.on(1) == '', 'item: given away, the radio goes')
end

-- 8. the client: the radio key's channel, and the HUD sign at most four times a second
local function newClient(opts)
    opts = opts or {}
    local W = { prints = {}, handlers = {}, netHandlers = {}, events = {}, timers = {}, now = 1000, toServer = {}, commands = {},
        keys = {}, talkOn = nil, notes = {} }
    local S = baseEnv(W)
    S.GetCurrentResourceName = function() return 'orp-voice' end
    S.TriggerServerEvent = function(name, ...) W.toServer[#W.toServer + 1] = { name = name, args = { ... } } end
    S.RegisterCommand = function(name, fn) W.commands[name] = fn end
    S.RegisterKeyMapping = function(cmd, desc, mapper, key) W.keys[#W.keys + 1] = { cmd = cmd, key = key } return true end
    S.Notify = function(text) W.notes[#W.notes + 1] = text end
    if opts.voice ~= false then
        W.state = { available = true, on = true, talking = false, silenced = false, range = 20, channels = {} }
        S.GetVoiceState = function() return W.state end
        S.SetVoiceRadioChannel = function(ch) W.talkOn = ch return true end
        S.PlayerPedId = function() return 171 end
    end
    local f = assert(loadfile(dir .. '/client/main.lua'))
    setfenv(f, S); f()
    function W.emit(name, ...) S.TriggerEvent(name, ...) end
    function W.net(name, ...) W.netHandlers[name](...) end
    function W.run(ms) runTimers(W, ms) end
    function W.signs()
        local t = {}
        for _, e in ipairs(W.events) do if e.name == 'orp-hud:voice' then t[#t + 1] = e end end
        return t
    end
    return W
end

do
    local C = newClient()
    C.emit('onClientResourceStart', 'orp-voice', false)
    check(C.toServer[1] and C.toServer[1].name == 'orp-voice:ready', 'client: asks the server for its state on start')
    check(#C.keys == 1 and C.keys[1].key == 'SEMICOLON', 'client: one key for the range, on ; unless the owner changes it')
    C.net('orp-voice:state', { on = true, range = { id = 'normal', label = 'Normal' } })
    C.net('orp-voice:radio', { { id = 'orp:police', label = 'Police' }, { id = 'orp:dispatch', label = 'Dispatch' } })
    check(C.talkOn == 'orp:police', 'client: the radio key talks on the job channel')
    C.commands.radiochannel()
    check(C.talkOn == 'orp:dispatch', 'client: /radiochannel switches it to dispatch')
    C.net('orp-voice:call', { channel = 'orp:call:5' })
    check(C.talkOn == 'orp:call:5', 'client: a phone call takes the radio key')
    C.net('orp-voice:call', nil)
    check(C.talkOn == 'orp:dispatch', 'client: hung up, back on the channel the player chose')
    C.run(1000)
    local before = #C.signs()
    -- talking on and off 20 times in one second
    for i = 1, 20 do
        C.emit('voiceTalking', 171, i % 2 == 1, nil)
        C.run(50)
    end
    local during = #C.signs() - before
    check(during <= 4, ('client: 20 changes in a second give at most 4 HUD signs (%d)'):format(during))
    C.run(1000)
    local last = C.signs()[#C.signs()].args[1]
    check(last.shown and last.talking == false and last.range == 'Normal' and last.metres == 20 and last.radio == 'Dispatch',
        'client: the last sign shows the last state (not talking, Normal 20 m, on Dispatch)')
    local n = #C.signs()
    C.emit('voiceStateChanged', C.state)
    C.run(1000)
    check(#C.signs() == n, 'client: nothing changed, no new sign')
    C.emit('voiceTalking', 999, true, nil)
    C.run(1000)
    check(#C.signs() == n, 'client: another player talking is not this player\'s sign')
    C.emit('voiceTalking', 171, true, 'orp:dispatch')
    C.run(1000)
    last = C.signs()[#C.signs()].args[1]
    check(last.talking and last.onRadio, 'client: talking on the radio shows as radio')
end

do
    local C = newClient({ voice = false })
    C.emit('onClientResourceStart', 'orp-voice', false)
    check(#C.keys == 0 and #C.toServer == 0, 'client without voice: no key, nothing sent')
end

print(('%d passed, %d failed'):format(passes, failures))
os.exit(failures == 0 and 0 or 1)
