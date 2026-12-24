-- Runs orp-scoreboard's server and client scripts against stub natives: the board opens, closes and never holds the
-- keyboard while it is not shown.
-- usage: luajit tests/stub_run.lua <path to resources/[orp]/orp-scoreboard>   (LuaJIT or Lua 5.1: uses setfenv)
local dir = assert(arg[1], 'usage: luajit tests/stub_run.lua <orp-scoreboard folder>')
local passes, failures = 0, 0
local function check(ok, what)
    if ok then passes = passes + 1; print('PASS ' .. what) else failures = failures + 1; print('FAIL ' .. what) end
end

local function base()
    local S = { pairs = pairs, ipairs = ipairs, next = next, type = type, tostring = tostring, tonumber = tonumber, math = math, string = string,
        table = table, os = os, pcall = pcall, error = error, print = function() end, select = select, rawget = rawget }
    S._G = S
    local cfgEnv = {}
    local cf = assert(loadfile(dir .. '/config.default.lua'))
    setfenv(cf, cfgEnv); cf()
    S.Config = cfgEnv.Config
    return S
end

-- one server and one client, wired together; the server answers right away, a timer the test runs
local function newWorld()
    local W = { now = 0, toClient = {}, nui = {}, focus = false, timers = {}, cmds = {}, net = {}, nuiCb = {}, events = {}, sevents = {}, shandlers = {} }
    local SV = base()
    SV.GetGameTimer = function() return W.now end
    SV.GetPlayers = function() return { 1, 2 } end
    SV.GetPlayerName = function(src) return 'P' .. src end
    SV.GetConvar = function(_, d) return d end
    SV.GetConvarInt = function(_, d) return d end
    SV.AddEventHandler = function(name, fn) W.sevents[name] = fn end
    SV.RegisterNetEvent = function(name, fn) W.shandlers[name] = fn end
    SV.TriggerClientEvent = function(name, src, ...) if W.net[name] then W.net[name](...) end end
    local core = {
        GetPlayersOnDuty = function() return {} end,
        GetCharacter = function(_, p) return { name = 'Char ' .. p } end,
        GetJob = function() return { label = 'Unemployed' } end,
        IsOnDuty = function() return false end,
    }
    SV.exports = setmetatable({}, { __index = function(_, res) if res == 'orp-core' then return core end error('no ' .. res) end })
    local fs = assert(loadfile(dir .. '/server/main.lua'))
    setfenv(fs, SV); fs()
    W.serverAnswers = true

    local CL = base()
    CL.SetNuiFocus = function(on) W.focus = on end
    CL.SendNUIMessage = function(m) W.nui[#W.nui + 1] = m end
    CL.TriggerServerEvent = function(name, ...)
        if not W.serverAnswers then return end
        SV.source = 1
        W.shandlers[name](...)
    end
    CL.RegisterCommand = function(name, fn) W.cmds[name] = fn end
    CL.RegisterKeyMapping = function() end
    CL.RegisterNetEvent = function(name, fn) W.net[name] = fn end
    CL.RegisterNUICallback = function(name, fn) W.nuiCb[name] = fn end
    CL.AddEventHandler = function(name, fn) W.events[name] = fn end
    CL.SetTimeout = function(ms, fn) W.timers[#W.timers + 1] = fn end
    CL.GetCurrentResourceName = function() return 'orp-scoreboard' end
    local fc = assert(loadfile(dir .. '/client/main.lua'))
    setfenv(fc, CL); fc()
    function W.press() W.cmds['+orp_scoreboard']() end
    function W.pageClose() W.nuiCb.close({}, function() end) end
    function W.runTimers() local list = W.timers W.timers = {} for _, fn in ipairs(list) do fn() end end
    function W.lastNui() return W.nui[#W.nui] end
    return W
end

-- 1. open and close: the page gets the keys it closes on
do
    local W = newWorld()
    W.press()
    local m = W.lastNui()
    check(W.focus == true and m.action == 'open' and type(m.keys) == 'table' and m.keys[1] == 'F9' and m.keys[2] == 'I', 'open: shown with the keys that close it')
    W.pageClose()
    check(W.focus == false and W.lastNui().action == 'close', 'close: the keyboard goes back')
end

-- 2. open again within a second: the server answers with the last list, the board opens
do
    local W = newWorld()
    W.press(); W.pageClose()
    W.now = 300
    W.press()
    check(W.focus == true and W.lastNui().action == 'open', 'reopen within a second: it opens (the last list)')
end

-- 3. no answer at all: the keyboard is never taken by a board that is not shown
do
    local W = newWorld()
    W.serverAnswers = false
    W.press()
    check(W.focus == false, 'no answer: the keyboard stays with the game')
    W.runTimers()
    W.serverAnswers = true
    W.press()
    check(W.focus == true, 'after the wait: the next press opens it')
end

-- 4. the page closes on the configured keys, not on fixed ones
do
    local fh = assert(io.open(dir .. '/ui/index.html', 'r'))
    local page = fh:read('*a')
    fh:close()
    check(page:find('closeKeys = d.keys.map(keyName)', 1, true) ~= nil and page:find("e.key === 'F9'", 1, true) == nil, 'page: closes on Config.Key and Config.PlayersKey')
end

print(('%d passed, %d failed'):format(passes, failures))
os.exit(failures == 0 and 0 or 1)
