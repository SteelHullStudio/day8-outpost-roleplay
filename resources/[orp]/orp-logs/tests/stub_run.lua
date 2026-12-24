-- Runs orp-logs' server script against stub natives: which logs go to Discord, batches, rate limits, an ensure.
-- usage: luajit tests/stub_run.lua <path to resources/[orp]/orp-logs>   (LuaJIT or Lua 5.1: uses setfenv)
local dir = assert(arg[1], 'usage: luajit tests/stub_run.lua <orp-logs folder>')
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

local function newWorld(store, convars, other)
    local W = { kvp = store or {}, events = {}, exports = {}, timers = {}, posts = {}, answer = 204, now = 1000 }
    local S = { pairs = pairs, ipairs = ipairs, next = next, type = type, tostring = tostring, tonumber = tonumber, math = math, string = string,
        table = table, pcall = pcall, error = error, print = function() end, select = select, rawget = rawget }
    S.os = setmetatable({ time = function() return W.now end }, { __index = os })
    S._G = S
    S.json = { serialize = function(v) return v end }
    convars = convars or { orp_logs_webhook = 'https://discord.example/all', orp_logs_webhook_police = 'https://discord.example/police' }
    S.GetConvar = function(k, d) return convars[k] or d end
    S.GetResourceKvp = function(k) return deepcopy(W.kvp[k]) end
    S.SetResourceKvp = function(k, v) W.kvp[k] = deepcopy(v) end
    S.DeleteResourceKvp = function(k) W.kvp[k] = nil end
    S.GetResourceKvpKeys = function(prefix) local t = {} for k in pairs(W.kvp) do if k:sub(1, #prefix) == prefix then t[#t + 1] = k end end return t end
    S.AddEventHandler = function(name, fn) W.events[name] = W.events[name] or {}; table.insert(W.events[name], fn) end
    S.SetTimeout = function(ms, fn) W.timers[#W.timers + 1] = fn end
    S.GetCurrentResourceName = function() return 'orp-logs' end
    S.PerformHttpRequest = function(url, cb, method, body) W.posts[#W.posts + 1] = { url = url, body = body } cb(W.answer, '') end
    S.exports = function(name, fn) W.exports[name] = fn end
    local cfgEnv = {}
    local cf = assert(loadfile(dir .. '/config.default.lua'))
    setfenv(cf, cfgEnv); cf()
    if other ~= nil then cfgEnv.Config.OtherCategories = other end
    S.Config = cfgEnv.Config
    W.Config = cfgEnv.Config
    local f = assert(loadfile(dir .. '/server/main.lua'))
    setfenv(f, S); f()
    function W.fire(name, ...) for _, fn in ipairs(W.events[name] or {}) do fn(...) end end
    function W.flush() local list = W.timers W.timers = {} for _, fn in ipairs(list) do fn() end end
    function W.sentTo(url) local n = 0 for _, p in ipairs(W.posts) do if p.url == url then n = n + 1 end end return n end
    function W.lastText() local p = W.posts[#W.posts] return p and p.body.embeds[1].description or '' end
    W.fire('onResourceStart', 'orp-logs')
    return W
end

-- 1. with OtherCategories = true a category of another resource (police) reaches Discord, on its own webhook when
--    there is one
do
    local W = newWorld(nil, nil, true)
    W.fire('orp:log', 'police', 'Mia fined Bob $200', {})
    W.fire('orp:log', 'vehicles', 'Bob bought a minibike', {})
    W.flush()
    check(W.sentTo('https://discord.example/police') == 1 and W.sentTo('https://discord.example/all') == 1, 'other categories: sent, police on its own webhook')
    local titles = {}
    for _, p in ipairs(W.posts) do titles[p.body.embeds[1].title] = true end
    check(titles.Police and titles.Vehicles, 'other categories: titled by their name')
end

-- 1b. by default a category that is not listed is not sent, also one that a new resource brings; listed as true it is
do
    local W = newWorld()
    check(W.Config.OtherCategories == false, 'default: OtherCategories is off in config.default.lua')
    W.fire('orp:log', 'police', 'Mia fined Bob $200', {})
    W.fire('orp:log', 'fishing', 'Bob caught a fish', {})
    W.fire('orp:log', 'money', 'Bob +$10', {})
    W.flush()
    check(#W.posts == 1 and W.sentTo('https://discord.example/police') == 0 and W.lastText():find('Bob +$10', 1, true), 'default: only the listed categories are sent')
    W.Config.OtherCategories = nil
    W.fire('orp:log', 'fishing', 'another fish', {})
    W.flush()
    check(#W.posts == 1, 'default: a config without the key sends no other categories')
    W.Config.Categories.police = true
    W.fire('orp:log', 'police', 'Mia jailed Bob', {})
    W.flush()
    check(W.sentTo('https://discord.example/police') == 1 and W.posts[#W.posts].body.embeds[1].title == 'Police', 'listed as true: sent under its own name')
end

-- 2. switched off: a category set to enabled = false, and all others when OtherCategories is false
do
    local W = newWorld(nil, nil, false)
    W.fire('orp:log', 'core', 'started', {})
    W.fire('orp:log', 'police', 'x', {})
    W.fire('orp:log', 'money', 'Bob +$10', {})
    W.flush()
    check(#W.posts == 1 and W.lastText():find('Bob +$10', 1, true), 'switched off: only the listed, enabled category is sent')
end

-- 3. a rate limit keeps the batch and sends it later; a refused webhook drops it
do
    local W = newWorld()
    W.answer = 429
    W.fire('orp:log', 'money', 'first line', {})
    W.flush()
    W.answer = 204
    W.now = W.now + 20
    W.flush()
    check(#W.posts == 2 and W.lastText():find('first line', 1, true), 'rate limit: the batch is sent again later')
    W.answer = 404
    W.fire('orp:log', 'money', 'second line', {})
    W.flush()
    W.answer = 204
    W.flush()
    check(#W.posts == 3, 'refused webhook: not sent again and again')
end

-- 4. lines waiting for the next batch survive an ensure
do
    local W = newWorld(nil, nil, true)
    W.fire('orp:log', 'police', 'waiting line', {})
    W.fire('onResourceStop', 'orp-logs')
    local W2 = newWorld(W.kvp, nil, true)
    W2.flush()
    check(W2.sentTo('https://discord.example/police') == 1 and W2.lastText():find('waiting line', 1, true), 'ensure: a waiting police line is sent after the start')
end

print(('%d passed, %d failed'):format(passes, failures))
os.exit(failures == 0 and 0 or 1)
