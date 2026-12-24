-- Voice in the town, played through the real server files together (tests/world.lua is the server, with Day8's voice
-- natives): a medic and a police officer go on duty and get their radios, call each other's phone, and lose the call
-- and the radio when one goes down or is cuffed; voice is switched off and on again, orp-voice stops; and a server
-- whose core has no voice, or has it switched off, keeps phones and jobs as they were.
-- usage: luajit tests/voice_test.lua <resources/[orp] folder>   (LuaJIT or Lua 5.1: uses setfenv)
local root = assert(arg[1], 'usage: luajit tests/voice_test.lua <resources/[orp] folder>')
local World = dofile(root .. '/tests/world.lua')

local passes, failures = 0, 0
local function check(ok, what)
    if ok then passes = passes + 1; print('PASS ' .. what) else failures = failures + 1; print('FAIL ' .. what) end
end

local ORDER = { 'orp-core', 'orp-bank', 'orp-billing', 'orp-dispatch', 'orp-ems', 'orp-identity', 'orp-inventory', 'orp-police',
    'orp-phone', 'orp-spawn', 'orp-voice' }
local MEDIC, COP = 1, 2
local STEAM = { [MEDIC] = '76561198000000301', [COP] = '76561198000000302' }

local function town(opts)
    local W = World.new(root, ORDER, opts)
    local seen = 0
    local function clean(label)
        local fresh = {}
        for i = seen + 1, #W.errors do fresh[#fresh + 1] = W.errors[i] end
        seen = #W.errors
        for _, e in ipairs(fresh) do print('  error: ' .. e:gsub('\n', '\n    ')) end
        check(#fresh == 0, label .. ': no script errors')
    end
    local function voiceLog()
        local t = {}
        for _, l in ipairs(W.log) do if l:find('^orp%-voice: ') then t[#t + 1] = l end end
        return t
    end
    -- a character of an earlier evening, last seen at the duty point of the job
    local function enter(src, first, last, job)
        local point = W.config('orp-core').Jobs[job].duty.point
        W.pdata['orp-core'] = W.pdata['orp-core'] or {}
        W.pdata['orp-core'][STEAM[src]] = { character = { v = 1, name = first .. ' ' .. last, firstname = first, lastname = last,
            dob = '1990-04-12', job = { name = job, grade = 1 }, accounts = { cash = 100, bank = 3000, black = 0 }, created = W.clock() - 86400 } }
        W.kvp['orp-identity'].names = W.kvp['orp-identity'].names or {}
        W.kvp['orp-identity'].names[(first .. ' ' .. last):lower()] = STEAM[src]
        W.kvp['orp-spawn']['lastpos:' .. STEAM[src]] = World.json.encode({ x = point.x, y = point.y, z = point.z + 3 })
        W.saved[STEAM[src]] = { x = point.x, y = point.y, z = point.z + 3 }
        W.join(src, STEAM[src], first)
        W.run(3000)
        W.send(src, 'orp-identity:play', 1)
        W.run(1000)
        W.send(src, 'orp-spawn:choose', 'last')
        W.run(4000)
        W.moveTo(src, { x = point.x, y = point.y, z = point.z })
    end
    local function duty(src, job)
        local point = W.config('orp-core').Jobs[job].duty.point
        W.moveTo(src, { x = point.x, y = point.y, z = point.z })
        W.press(src, 'orp-core', 'duty_' .. job)
        W.run(500)
        return W.export('orp-core', 'IsOnDuty', src) == true
    end
    return W, clean, voiceLog, enter, duty
end

local function phoneState(W, src)
    W.send(src, 'orp-phone:open')
    W.run(300)
    local s = W.client(src).phone
    W.send(src, 'orp-phone:closed')
    W.run(300)
    return s or {}
end

local function inCall(W, src)
    return (' ' .. W.channelsOf(src) .. ' '):find(' orp:call:%d+ ') ~= nil
end

-- ---------------------------------------------------------------------------------------------------------------
-- 1. voice on
-- ---------------------------------------------------------------------------------------------------------------
do
    print('== voice on')
    local W, clean, voiceLog, enter, duty = town({ voice = true })
    clean('start')
    local log = voiceLog()
    check(#log == 1 and log[1]:find('voice is on', 1, true) ~= nil, 'start: one line in the server log, voice is on')

    enter(MEDIC, 'Mia', 'Kowalski', 'ambulance')
    enter(COP, 'Dan', 'Hart', 'police')
    clean('two players come in')
    check(W.channelsOf(MEDIC) == '' and W.channelsOf(COP) == '', 'off duty: no radio')

    -- radios on duty
    check(duty(MEDIC, 'ambulance') and duty(COP, 'police'), 'both go on duty')
    check(W.channelsOf(MEDIC) == 'orp:ambulance orp:dispatch', 'the medic is on the EMS and the dispatch channel')
    check(W.channelsOf(COP) == 'orp:dispatch orp:police', 'the officer is on the police and the dispatch channel')
    check(W.noted(MEDIC, '^Radio on: EMS, Dispatch%.') ~= nil and W.noted(COP, '^Radio on: Police, Dispatch%.') ~= nil,
        'both are told which radio they have')
    local radio = W.client(MEDIC).got['orp-voice:radio']
    check(radio and radio[1] and radio[1][1] and radio[1][1].id == 'orp:ambulance', 'the medic\'s game knows the channels for the radio key')
    clean('radios')

    -- the range key: shout, whisper, normal
    local steps = {}
    for _ = 1, 3 do
        W.send(COP, 'orp-voice:range')
        W.run(400)
        local r = W.voice.range[COP]
        steps[#steps + 1] = r and r.m or 'normal'
    end
    check(table.concat(steps, ' ') == '40 3 normal', 'the range key goes shout, whisper and back to normal (' .. table.concat(steps, ' ') .. ')')

    -- a phone call between the two
    local phone = phoneState(W, COP)
    check(phone.calls == true, 'the phone offers calls')
    local medicNumber = W.export('orp-phone', 'GetPhoneNumber', MEDIC)
    local function call()
        W.run(3500)   -- the phone takes one dial per 3 seconds
        W.clearNotes(MEDIC)
        W.send(COP, 'orp-phone:dial', medicNumber)
        W.run(500)
        local rang = W.noted(MEDIC, 'is calling') ~= nil
        W.send(MEDIC, 'orp-phone:answer')
        W.run(500)
        return rang and inCall(W, MEDIC) and inCall(W, COP)
    end
    check(call(), 'the medic\'s phone rings, she answers, both are on a call channel')
    local got = W.client(COP).got['orp-voice:call']
    check(got and type(got[1]) == 'table' and got[1].channel and got[1].channel:find('^orp:call:') ~= nil, 'the officer\'s game knows the call channel')
    check(W.channelsOf(COP):find('orp:police', 1, true) ~= nil, 'the radio stays on during a call')
    clean('a call')

    -- down: the call drops, the medic's radio goes, the officer keeps his
    W.clearNotes(COP)
    W.down(MEDIC)
    W.run(500)
    check(not inCall(W, COP) and W.noted(COP, '^The call dropped%.') ~= nil, 'the medic goes down: the call drops')
    check(W.channelsOf(MEDIC) == '', 'downed: no radio')
    check(W.channelsOf(COP) == 'orp:dispatch orp:police', 'the officer keeps his radio')
    W.res['orp-ems'].env.RevivePlayer(MEDIC)
    W.run(1000)
    local onDuty = W.export('orp-core', 'IsOnDuty', MEDIC) == true
    check(W.channelsOf(MEDIC) == (onDuty and 'orp:ambulance orp:dispatch' or ''), 'revived: the radio follows duty again')
    clean('down and revived')

    -- cuffed: the call drops, no radio; uncuffed: the radio is back
    if not onDuty then duty(MEDIC, 'ambulance') end
    check(call(), 'a second call')
    local mp = W.players[MEDIC].position
    W.moveTo(COP, { x = mp.x + 1, y = mp.y, z = mp.z })
    W.command(COP, 'cuff ' .. MEDIC)
    W.run(500)
    check(W.export('orp-police', 'IsCuffed', MEDIC) == true, 'the officer cuffs the medic')
    check(not inCall(W, MEDIC) and not inCall(W, COP), 'cuffed: the call drops')
    check(W.channelsOf(MEDIC) == '', 'cuffed: no radio')
    W.run(3500)
    W.clearNotes(COP)
    W.send(COP, 'orp-phone:dial', medicNumber)
    W.run(500)
    check(not inCall(W, COP) and W.noted(COP, '^No answer%.') ~= nil, 'a cuffed player cannot be called')
    W.command(COP, 'uncuff ' .. MEDIC)
    W.run(500)
    check(W.channelsOf(MEDIC) == 'orp:ambulance orp:dispatch', 'uncuffed: the radio is back')
    clean('cuffs')

    -- off duty: no radio
    W.clearNotes(COP)
    check(not duty(COP, 'police'), 'the officer goes off duty')
    check(W.channelsOf(COP) == '' and W.noted(COP, '^Radio off%.') ~= nil, 'off duty: the radio is off')
    check(W.channelsOf(MEDIC) == 'orp:ambulance orp:dispatch', 'the medic keeps hers')

    -- hung up
    check(call(), 'a third call')
    W.send(MEDIC, 'orp-phone:hangup')
    W.run(500)
    check(not inCall(W, MEDIC) and not inCall(W, COP) and W.noted(COP, '^Call ended%.') ~= nil, 'hung up: both are off the call channel')
    clean('off duty and hung up')

    -- the owner switches voice off and on again without a restart
    check(call(), 'a fourth call')
    local before = #voiceLog()
    W.voice.on = false
    W.run(16000)
    log = voiceLog()
    check(#log == before + 1 and log[#log]:find('voice is off', 1, true) ~= nil, 'voice off: one line in the server log')
    check(W.channelsOf(MEDIC) == '' and W.channelsOf(COP) == '', 'voice off: nobody is on a channel')
    check(W.noted(COP, 'no voice on this server right now') ~= nil, 'voice off: the call drops and the phone says why')
    check(phoneState(W, COP).calls == false, 'voice off: the phone offers no calls')
    check(duty(COP, 'police'), 'voice off: duty works as before')
    W.voice.on = true
    W.run(16000)
    log = voiceLog()
    check(#log == before + 2 and log[#log]:find('voice is on', 1, true) ~= nil, 'voice on again: one line in the server log')
    check(W.channelsOf(MEDIC) == 'orp:ambulance orp:dispatch' and W.channelsOf(COP) == 'orp:dispatch orp:police', 'voice on again: the radios are back')
    check(phoneState(W, COP).calls == true, 'voice on again: the phone offers calls')
    clean('voice off and on')

    -- orp-voice stops: Day8 undoes its channels, the phone stops offering calls
    check(call(), 'a fifth call')
    W.stop('orp-voice')
    W.run(500)
    check(W.channelsOf(MEDIC) == '' and W.channelsOf(COP) == '', 'orp-voice stops: nobody is left on a channel')
    check(phoneState(W, MEDIC).calls == false and W.export('orp-phone', 'GetCall', MEDIC) == nil, 'orp-voice stops: no call left, no Call buttons')
    clean('orp-voice stops')

    local kept = 0
    for _ in pairs(W.kvp['orp-voice'] or {}) do kept = kept + 1 end
    for _ in pairs(W.pdata['orp-voice'] or {}) do kept = kept + 1 end
    for k in pairs(W.kvp['orp-phone'] or {}) do if k:find('call') then kept = kept + 1 end end
    check(kept == 0, 'nothing about radios or calls is stored')
end

-- ---------------------------------------------------------------------------------------------------------------
-- 2. an older core without voice, and a core with voice switched off
-- ---------------------------------------------------------------------------------------------------------------
for _, case in ipairs({ { label = 'no voice in the core', voice = nil, line = 'no voice in this Day8Core' },
    { label = 'voice switched off', voice = false, line = 'voice is off on this server' } }) do
    print('== ' .. case.label)
    local W, clean, voiceLog, enter, duty = town({ voice = case.voice })
    clean(case.label .. ': start')
    local log = voiceLog()
    check(#log == 1 and log[1]:find(case.line, 1, true) ~= nil, case.label .. ': one line in the server log')
    enter(MEDIC, 'Mia', 'Kowalski', 'ambulance')
    enter(COP, 'Dan', 'Hart', 'police')
    check(duty(MEDIC, 'ambulance') and duty(COP, 'police'), case.label .. ': duty works as before')
    check(W.channelsOf(MEDIC) == '' and W.noted(MEDIC, '^Radio') == nil and W.client(MEDIC).got['orp-voice:radio'] == nil,
        case.label .. ': no radio and nothing said about one')
    check(phoneState(W, COP).calls == false, case.label .. ': the phone offers no calls')
    W.send(COP, 'orp-phone:dial', W.export('orp-phone', 'GetPhoneNumber', MEDIC))
    W.run(500)
    check(W.noted(COP, '^Calls need voice') ~= nil and W.noted(MEDIC, 'is calling') == nil, case.label .. ': a call does not ring')
    W.send(COP, 'orp-phone:sms', W.export('orp-phone', 'GetPhoneNumber', MEDIC), 'on my way')
    W.run(500)
    check(W.noted(MEDIC, '^Message from') ~= nil, case.label .. ': texts work as before')
    check(#voiceLog() == 1, case.label .. ': nothing more in the log')
    clean(case.label)
end

print(('%d passed, %d failed'):format(passes, failures))
if failures > 0 then os.exit(1) end
