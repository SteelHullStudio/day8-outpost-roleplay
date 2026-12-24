-- Runs orp-dispatch's server script against stub natives and a fake orp-core: calls, blips, cooldowns, expiry.
-- usage: luajit tests/stub_run.lua <path to resources/[orp]/orp-dispatch>   (LuaJIT or Lua 5.1: uses setfenv)
local dir = assert(arg[1], 'usage: luajit tests/stub_run.lua <orp-dispatch folder>')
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

local blobs, nextBlob = {}, 0
local json = {
    encode = function(v) nextBlob = nextBlob + 1; local k = 'json#' .. nextBlob; blobs[k] = deepcopy(v); return k end,
    decode = function(s) if blobs[s] == nil then error('bad json') end return deepcopy(blobs[s]) end,
}

local function newWorld(store)
    local W = { kvp = store or {}, players = {}, chars = {}, jobs = {}, duty = {}, notes = {}, chat = {}, cmds = {}, events = {}, exports = {}, timers = {}, blips = {} }
    local S = { pairs = pairs, ipairs = ipairs, next = next, type = type, tostring = tostring, tonumber = tonumber, math = math, string = string,
        table = table, os = os, pcall = pcall, error = error, print = function() end, select = select, rawget = rawget }
    S._G = S
    S.json = json
    local function idOf(p) if type(p) == 'number' then return W.chars[p] end return p end
    S.GetResourceKvp = function(k) return deepcopy(W.kvp[k]) end
    S.SetResourceKvp = function(k, v) W.kvp[k] = deepcopy(v) end
    S.GetPlayerCharacterId = function(src) return W.chars[src] end
    S.GetPlayer = function(src) return W.players[src] and deepcopy(W.players[src]) or nil end
    S.Notify = function(src, text, opts) if #tostring(text) > 200 then error('Notify: text longer than 200 characters') end W.notes[#W.notes + 1] = { src = src, text = text, type = opts and opts.type } end
    S.SendChatMessage = function(src, text) W.chat[#W.chat + 1] = { src = src, text = text } end
    S.RegisterCommand = function(name, fn) W.cmds[name] = fn end
    S.AddEventHandler = function(name, fn) W.events[name] = W.events[name] or {}; table.insert(W.events[name], fn) end
    S.TriggerEvent = function() end
    S.SetTimeout = function(ms, fn) W.timers[#W.timers + 1] = fn end
    S.GetCurrentResourceName = function() return 'orp-dispatch' end
    S.AddBlip = function(id, o) W.blips[id] = { visibleTo = deepcopy(o.visibleTo), pos = o.pos } end
    S.RemoveBlip = function(id) W.blips[id] = nil return true end
    S.SetBlipVisibleTo = function(id, list) if W.blips[id] then W.blips[id].visibleTo = deepcopy(list) end end
    local JOBS = { police = { label = 'Police' }, ambulance = { label = 'EMS' }, mechanic = { label = 'Mechanic' }, taxi = { label = 'Taxi' }, unemployed = { label = 'Unemployed' } }
    local core = {
        GetOnlinePlayers = function() local t = {} for src, id in pairs(W.chars) do t[#t + 1] = { source = src, id = id } end return t end,
        GetCharacter = function(_, p) local id = idOf(p) return id and W.jobs[id] and { name = 'Char ' .. id } or nil end,
        GetJob = function(_, p) local j = W.jobs[idOf(p)] or 'unemployed' return { name = j, label = JOBS[j].label } end,
        GetJobs = function() return deepcopy(JOBS) end,
        IsOnDuty = function(_, p) return W.duty[idOf(p)] == true end,
        GetPlayersOnDuty = function(_, job)
            local t = {}
            for src, id in pairs(W.chars) do if W.players[src] and W.duty[id] and W.jobs[id] == job then t[#t + 1] = src end end
            table.sort(t)
            return t
        end,
    }
    S.exports = setmetatable({}, {
        __index = function(_, res) if res == 'orp-core' then return core end error('no running resource ' .. tostring(res)) end,
        __call = function(_, name, fn) W.exports[name] = fn end,
    })
    local cfgEnv = {}
    local cf = assert(loadfile(dir .. '/config.default.lua'))
    setfenv(cf, cfgEnv); cf()
    S.Config = cfgEnv.Config
    local f = assert(loadfile(dir .. '/server/main.lua'))
    setfenv(f, S); f()
    function W.join(src, id, job) W.players[src] = { source = src, position = { x = src * 10, y = 0, z = 0 } } W.chars[src] = id W.jobs[id] = job or 'unemployed' end
    function W.cmd(src, name, ...) W.cmds[name](src, { ... }) end
    function W.fire(name, ...) for _, fn in ipairs(W.events[name] or {}) do fn(...) end end
    function W.runTimers() local list = W.timers W.timers = {} for _, fn in ipairs(list) do fn() end end
    function W.clock(sec) os.time = function() return sec end end
    function W.noted(src, pat, kind)
        for _, n in ipairs(W.notes) do
            if n.src == src and n.text:find(pat, 1, true) and (kind == nil or n.type == kind) then return true end
        end
        return false
    end
    return W
end

local function has(list, x) for _, v in ipairs(list or {}) do if v == x then return true end end return false end

-- 1. a call: officers on duty get it as a notification, the caller hears who comes
do
    local W = newWorld()
    W.clock(1000)
    W.join(1, '1001', 'police'); W.join(2, '2002')
    W.duty['1001'] = true
    W.cmd(2, '911', 'robbery', 'at', 'the', 'bank')
    check(W.noted(1, '911 #1 Char 2002:', 'error') and W.noted(2, 'Your call #1 went to 1 Police', 'success'), 'call: the officer and the caller are told')
    W.cmd(1, 'respond', '1')
    check(W.noted(2, 'Police Char 1001 is on the way', 'success') and W.noted(1, 'Call #1:', 'success'), 'respond: both told')
    W.cmd(2, '911', 'again')
    check(W.noted(2, 'before calling again', 'error'), 'call: the cooldown says how long')
end

-- 1b. a long call (Day8's Notify refuses over 200 characters): the officer still gets a notice that ends in
-- /respond, the caller is answered, the call keeps the message as before and the cooldown applies
do
    local W = newWorld()
    W.clock(1000)
    -- a long character name, so the notice with the message as stored (160 characters) is over 200
    W.join(1, '1001', 'police'); W.join(2, '2002000000000000000000000000000002')
    W.duty['1001'] = true
    local words = {}
    for i = 1, 40 do words[i] = 'word' .. i end
    W.cmd(2, '911', unpack(words))
    local officer
    for _, n in ipairs(W.notes) do if n.src == 1 and n.text:find('911 #1', 1, true) then officer = n.text end end
    check(officer ~= nil and #officer <= 200 and officer:sub(-12) == '(/respond 1)', 'long call: the officer gets a notice of at most 200 characters ending in /respond')
    check(W.noted(2, 'Your call #1 went to 1 Police', 'success'), 'long call: the caller is answered')
    local calls = W.exports.GetCalls('police')
    check(#calls == 1 and #calls[1].message == 160, 'long call: the call keeps the message as stored before')
    W.cmd(2, '911', 'again')
    check(W.noted(2, 'before calling again', 'error'), 'long call: the cooldown applies')
end

-- 2. the blip of an open call follows who is on duty
do
    local W = newWorld()
    W.clock(1000)
    W.join(1, '1001', 'police'); W.join(2, '2002'); W.join(3, '3003', 'police')
    W.duty['1001'] = true
    W.cmd(2, '911', 'help')
    check(has(W.blips.call_1.visibleTo, 1) and not has(W.blips.call_1.visibleTo, 3), 'blip: the officer on duty sees it')
    W.duty['3003'] = true
    W.fire('orp:dutyChanged', '3003', 'police', true); W.runTimers()
    check(has(W.blips.call_1.visibleTo, 3), 'blip: an officer who goes on duty later sees it too')
    W.duty['1001'] = nil
    W.fire('orp:dutyChanged', '1001', 'police', false); W.runTimers()
    check(not has(W.blips.call_1.visibleTo, 1), 'blip: an officer who goes off duty no longer sees it')
end

-- 3. an expired call leaves the map without anyone asking for the list
do
    local W = newWorld()
    W.clock(1000)
    W.join(1, '1001', 'police'); W.join(2, '2002')
    W.duty['1001'] = true
    W.cmd(2, '911', 'help')
    W.clock(1000 + 31 * 60)
    W.runTimers()
    check(W.blips.call_1 == nil and #W.exports.GetCalls('police') == 0, 'expiry: the blip goes after CallMinutes')
end

-- 4. panic has the call cooldown too; calls survive an ensure with their numbers
do
    local W = newWorld()
    W.clock(1000)
    W.join(1, '1001', 'police'); W.join(2, '2002', 'ambulance')
    W.duty['1001'] = true; W.duty['2002'] = true
    W.cmd(1, 'panic')
    W.cmd(1, 'panic')
    check(#W.exports.GetCalls('police') == 1 and W.noted(1, 'before the next alert', 'error'), 'panic: not twice in a row')
    local W2 = newWorld(W.kvp)
    W2.join(1, '1001', 'police'); W2.join(2, '2002', 'ambulance')
    W2.duty['1001'] = true
    local ok, n = W2.exports.AddCall('police', 2, 'next', { x = 1, y = 2, z = 3 })
    check(#W2.exports.GetCalls('police') == 2 and n == 3, 'ensure: open calls and the numbering are kept')
end

print(('%d passed, %d failed'):format(passes, failures))
os.exit(failures == 0 and 0 or 1)
