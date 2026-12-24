-- Runs orp-housing's server script against stub natives and a fake orp-core: renting, rent periods, keys, selling.
-- usage: luajit tests/stub_run.lua <path to resources/[orp]/orp-housing>   (LuaJIT or Lua 5.1: uses setfenv)
local dir = assert(arg[1], 'usage: luajit tests/stub_run.lua <orp-housing folder>')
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

local function newWorld()
    local W = { kvp = {}, players = {}, chars = {}, bank = {}, inZone = {}, notes = {}, chat = {}, cmds = {}, events = {}, exports = {}, areas = {} }
    local S = { pairs = pairs, ipairs = ipairs, next = next, type = type, tostring = tostring, tonumber = tonumber, math = math, string = string,
        table = table, os = os, pcall = pcall, error = error, print = function() end, select = select, rawget = rawget }
    S._G = S
    local function idOf(p) if type(p) == 'number' then return W.chars[p] end return p end
    S.GetResourceKvp = function(k) return deepcopy(W.kvp[k]) end
    S.SetResourceKvp = function(k, v) W.kvp[k] = deepcopy(v) end
    S.UpdateResourceKvp = function(k, fn) W.kvp[k] = deepcopy(fn(deepcopy(W.kvp[k]))) return deepcopy(W.kvp[k]) end
    S.GetPlayerCharacterId = function(src) return W.chars[src] end
    S.GetPlayer = function(src) return W.players[src] and deepcopy(W.players[src]) or nil end
    S.GetPlayerName = function(src) return 'P' .. src end
    S.IsPlayerInZone = function(src, zone) return W.inZone[src] == zone end
    S.AddZone = function() end
    S.Notify = function(src, text, opts) W.notes[#W.notes + 1] = { src = src, text = text, type = opts and opts.type } end
    S.SendChatMessage = function(src, text) W.chat[#W.chat + 1] = { src = src, text = text } end
    S.RegisterCommand = function(name, fn) W.cmds[name] = fn end
    S.AddEventHandler = function(name, fn) W.events[name] = W.events[name] or {}; table.insert(W.events[name], fn) end
    S.TriggerEvent = function() end
    S.SetTimeout = function() end
    S.GetCurrentResourceName = function() return 'orp-housing' end
    S.AddProtectedArea = function(id, shape, list) W.areas[id] = deepcopy(list) return true end
    S.SetProtectedAreaAllowed = function(id, list) if not W.areas[id] then return false end W.areas[id] = deepcopy(list) return true end
    S.RemoveProtectedArea = function(id) W.areas[id] = nil end
    local core = {
        GetOnlinePlayers = function() local t = {} for src, id in pairs(W.chars) do if W.players[src] then t[#t + 1] = { source = src, id = id } end end return t end,
        GetCharacter = function(_, p) local id = idOf(p) return id and W.bank[id] and { name = 'Char ' .. id } or nil end,
        GetMoney = function(_, p) return W.bank[idOf(p)] or 0 end,
        RemoveMoney = function(_, p, acc, n)
            local id = idOf(p)
            if not n or n <= 0 then return false, 'amount must be a whole number above 0' end
            if (W.bank[id] or 0) < n then return false, 'not enough money' end
            W.bank[id] = W.bank[id] - n
            return true
        end,
        AddMoney = function(_, p, acc, n) local id = idOf(p) W.bank[id] = (W.bank[id] or 0) + n return true end,
        AddSocietyMoney = function() return true end,
        Notify = function(_, src, text, kind) S.Notify(src, text, { type = kind }) end,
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
    function W.clock(sec) os.time = function() return sec end end
    W.clock(1000000)
    for _, fn in ipairs(W.events.onResourceStart or {}) do fn('orp-housing') end
    function W.join(src, id, bank) W.players[src] = { source = src, position = { x = 0, y = 0, z = 0 } } W.chars[src] = id W.bank[id] = bank or 0 end
    function W.cmd(src, name, ...) W.cmds[name](src, { ... }) end
    function W.resident(propId, id) return (W.kvp['prop:' .. propId] or { residents = {} }).residents['s' .. id] end
    function W.noted(src, pat, kind)
        for _, n in ipairs(W.notes) do
            if n.src == src and n.text:find(pat, 1, true) and (kind == nil or n.type == kind) then return true end
        end
        return false
    end
    return W
end

local DAY = 24 * 3600

-- 1. renting: the first period paid, told as a notification, protected for the tenant
do
    local W = newWorld()
    W.join(1, '1001', 1000)
    W.inZone[1] = 'orp_sw_bungalow'
    W.cmd(1, 'rent')
    check(W.bank['1001'] == 800 and W.resident('sw_bungalow', '1001') and W.noted(1, 'You rent Bungalow, Bank Street', 'success'), 'rent: paid and told')
    check(W.areas.orp_sw_bungalow and W.areas.orp_sw_bungalow[1] == '1001', 'rent: the house is protected for the tenant')
end

-- 2. a missed rent is owed: paid later together with the next period, not forgiven
do
    local W = newWorld()
    W.join(1, '1001', 200)
    W.inZone[1] = 'orp_sw_bungalow'
    W.cmd(1, 'rent')                                   -- bank 0 now
    W.clock(1000000 + DAY + 10)
    W.exports.CollectRent()
    check(W.resident('sw_bungalow', '1001').arrears == 1 and W.noted(1, '1 period unpaid', 'error'), 'missed: one period owed')
    W.bank['1001'] = 1000
    W.clock(1000000 + 2 * DAY + 10)
    W.exports.CollectRent()
    check(W.bank['1001'] == 600 and W.resident('sw_bungalow', '1001').arrears == 0, 'later: the missed period is paid with the new one')
    check(W.noted(1, '1 unpaid periods included'), 'later: the tenant is told')
end

-- 3. part of the debt when the bank holds part; eviction after MaxArrears unpaid periods
do
    local W = newWorld()
    W.join(1, '1001', 200)
    W.inZone[1] = 'orp_sw_bungalow'
    W.cmd(1, 'rent')
    for day = 1, 2 do W.clock(1000000 + day * DAY + 10) W.exports.CollectRent() end
    check(W.resident('sw_bungalow', '1001').arrears == 2, 'debt: two periods owed')
    W.bank['1001'] = 450                               -- enough for two of the three periods due next
    W.clock(1000000 + 3 * DAY + 10)
    W.exports.CollectRent()
    check(W.bank['1001'] == 50 and W.resident('sw_bungalow', '1001').arrears == 1, 'debt: paid as far as the bank allows')
    for day = 4, 6 do W.clock(1000000 + day * DAY + 10) W.exports.CollectRent() end
    check(W.resident('sw_bungalow', '1001') == nil and W.noted(1, 'You have been evicted', 'error'), 'eviction: after more than MaxArrears unpaid')
end

-- 4. keys: given and taken back, the protection follows; both are told
do
    local W = newWorld()
    W.join(1, '1001', 100000); W.join(2, '2002', 0)
    W.inZone[1] = 'orp_sw_tudor'
    W.cmd(1, 'buyproperty')
    check(W.noted(1, 'You own Tudor house, West Lane', 'success'), 'buy: told as a notification')
    W.cmd(1, 'givekey', '2', 'sw_tudor')
    check(#W.areas.orp_sw_tudor == 2 and W.noted(2, 'gave you a key to Tudor house', 'success'), 'keys: the key holder is let in and told')
    W.cmd(1, 'takekey', '2', 'sw_tudor')
    check(#W.areas.orp_sw_tudor == 1 and W.noted(2, 'Your key to Tudor house, West Lane was taken back', 'error'), 'keys: taken back, told')
    W.cmd(1, 'sellproperty', 'sw_tudor')
    check(W.bank['1001'] == 100000 - 50000 + 35000 and W.areas.orp_sw_tudor == nil, 'sell: 70% back, the protection gone')
end

print(('%d passed, %d failed'):format(passes, failures))
os.exit(failures == 0 and 0 or 1)
