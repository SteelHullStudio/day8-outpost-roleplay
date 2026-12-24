-- Runs orp-bank's server script against stub natives and a fake orp-core.
-- usage: luajit tests/stub_run.lua <path to resources/[orp]/orp-bank>   (LuaJIT or Lua 5.1: uses setfenv)
local dir = assert(arg[1], 'usage: luajit tests/stub_run.lua <orp-bank folder>')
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
    local W = { pdata = {}, players = {}, chars = {}, money = {}, zones = {}, inZone = {}, notes = {}, chat = {}, cmds = {}, events = {}, exports = {}, menus = {} }
    local S = { pairs = pairs, ipairs = ipairs, next = next, type = type, tostring = tostring, tonumber = tonumber, math = math,
        string = string, table = table, os = os, pcall = pcall, error = error, print = function() end, select = select, rawget = rawget }
    S._G = S
    local function pid(p)
        if type(p) == 'number' then return W.chars[p] end
        return p
    end
    S.GetPlayerData = function(p, k) local id = assert(pid(p), 'no such player') return deepcopy((W.pdata[id] or {})[k]) end
    S.UpdatePlayerData = function(p, k, fn)
        local id = assert(pid(p), 'no such player')
        W.pdata[id] = W.pdata[id] or {}
        W.pdata[id][k] = deepcopy(fn(deepcopy(W.pdata[id][k])))
        return deepcopy(W.pdata[id][k])
    end
    S.DeletePlayerData = function(p, k) local id = pid(p) if W.pdata[id] then W.pdata[id][k] = nil end end
    S.GetPlayerCharacterId = function(src) return W.chars[src] end
    S.GetPlayerSteamId = function(src) return 'Steam_' .. tostring(W.chars[src]) end
    S.GetPlayer = function(src) local p = W.players[src] return p and deepcopy(p) or nil end
    S.IsPlayerInZone = function(src, zone) return W.inZone[src] == zone or (type(W.inZone[src]) == 'table' and W.inZone[src][zone]) or false end
    S.AddZone = function(id, shape) W.zones[id] = shape end
    S.Notify = function(src, text, opts) W.notes[#W.notes + 1] = { src = src, text = text, type = opts and opts.type } end
    S.SendChatMessage = function(src, text) W.chat[#W.chat + 1] = { src = src, text = text } end
    S.RegisterCommand = function(name, fn) W.cmds[name] = fn end
    S.AddEventHandler = function(name, fn) W.events[name] = W.events[name] or {}; table.insert(W.events[name], fn) end
    S.GetCurrentResourceName = function() return 'orp-bank' end
    local function idOf(p) if type(p) == 'number' then return W.chars[p] end return p end
    local core = {
        GetMoney = function(_, p, acc) local m = W.money[idOf(p)] return m and (m[acc] or 0) or nil end,
        GetCharacter = function(_, p) local id = idOf(p) for src, c in pairs(W.chars) do if c == id then return { name = W.players[src].name } end end return nil end,
        MoveMoney = function(_, p, from, to, amount)
            local n = tonumber(amount)
            if not n or n <= 0 or n ~= math.floor(n) then return false, 'amount must be a whole number above 0' end
            local m = W.money[idOf(p)]
            if not m or (m[from] or 0) < n then return false, 'not enough money' end
            m[from] = m[from] - n; m[to] = (m[to] or 0) + n
            return true, { [from] = m[from], [to] = m[to] }
        end,
        TransferMoney = function(_, a, b, acc, amount)
            local n = tonumber(amount)
            local ma, mb = W.money[idOf(a)], W.money[idOf(b)]
            if not ma or not mb then return false, 'no character' end
            if (ma[acc] or 0) < n then return false, 'not enough money' end
            ma[acc] = ma[acc] - n; mb[acc] = (mb[acc] or 0) + n
            return true
        end,
        RemoveMoney = function(_, p, acc, amount)
            local m = W.money[idOf(p)]
            if (m[acc] or 0) < amount then return false, 'not enough money' end
            m[acc] = m[acc] - amount
            return true
        end,
    }
    S.exports = setmetatable({}, {
        __index = function(_, res)
            if res == 'orp-core' then return core end
            if res == 'orp-target' then return { OpenMenu = function(_, src, m) W.menus[#W.menus + 1] = { src = src, menu = m } return true end } end
            error('no running resource ' .. tostring(res))
        end,
        __call = function(_, name, fn) W.exports[name] = fn end,
    })
    local cfgEnv = {}
    local cf = assert(loadfile(dir .. '/config.default.lua'))
    setfenv(cf, cfgEnv); cf()
    S.Config = cfgEnv.Config
    local f = assert(loadfile(dir .. '/server/main.lua'))
    setfenv(f, S); f()
    for _, fn in ipairs(W.events.onResourceStart or {}) do fn('orp-bank') end

    W.S = S
    function W.join(src, cid, name, cash, bank)
        W.players[src] = { source = src, name = name, position = { x = 0, y = 0, z = 0 } }
        W.chars[src] = cid
        W.money[cid] = { cash = cash or 0, bank = bank or 0 }
    end
    function W.cmd(src, name, ...) W.cmds[name](src, { ... }) end
    function W.noted(src, pat, kind)
        for _, n in ipairs(W.notes) do
            if n.src == src and n.text:find(pat, 1, true) and (kind == nil or n.type == kind) then return true end
        end
        return false
    end
    return W
end

-- 1. deposit and withdraw tell the player with a notification
do
    local W = newWorld()
    W.join(1, '111', 'Alice Adams', 500, 0)
    W.inZone[1] = 'navezgane_bank'
    W.cmd(1, 'deposit', '200')
    check(W.money['111'].bank == 200 and W.noted(1, 'Deposited $200', 'success'), 'deposit: moved and told as a notification')
    W.cmd(1, 'deposit', 'all')
    check(W.money['111'].cash == 0 and W.money['111'].bank == 500, 'deposit: all cash')
    W.cmd(1, 'deposit', 'all')
    check(W.noted(1, 'no cash to deposit', 'error'), 'deposit: all without cash says so')
    W.cmd(1, 'withdraw', 'lots')
    check(W.noted(1, 'Usage: /withdraw', 'error'), 'withdraw: a bad amount shows the usage')
end

-- 2. an ATM gives at most AtmMaxWithdraw; "all" there takes that much
do
    local W = newWorld()
    W.join(1, '111', 'Alice', 0, 20000)
    W.inZone[1] = 'atm_bob'
    W.cmd(1, 'withdraw', '9000')
    check(W.money['111'].cash == 0 and W.noted(1, 'at most $5000', 'error'), 'atm: more than the maximum is refused')
    W.cmd(1, 'withdraw', 'all')
    check(W.money['111'].cash == 5000 and W.money['111'].bank == 15000, 'atm: all takes the ATM maximum')
    W.cmd(1, 'transfer', '2', '10')
    check(W.noted(1, 'Go to a bank', 'error'), 'atm: no transfers at an ATM')
end

-- 3. a bank wins over an ATM zone that overlaps it
do
    local W = newWorld()
    W.join(1, '111', 'Alice', 0, 20000)
    W.inZone[1] = { atm_bob = true, navezgane_bank = true }
    W.cmd(1, 'withdraw', '9000')
    check(W.money['111'].cash == 9000, 'zones: inside a bank and an ATM, the bank has no limit')
end

-- 4. transfers: both sides are told by name, the statement says who
do
    local W = newWorld()
    W.join(1, '111', 'Alice Adams', 0, 1000); W.join(2, '222', 'Bob Brown', 0, 0)
    W.inZone[1] = 'navezgane_bank'
    W.cmd(1, 'transfer', '2', '300')
    check(W.money['111'].bank == 700 and W.money['222'].bank == 300, 'transfer: money moves')
    check(W.noted(1, 'Transferred $300 to Bob Brown', 'success') and W.noted(2, 'You received $300 from Alice Adams', 'success'), 'transfer: both are told by name')
    local st = W.pdata['111'].statement
    check(st and st[1].kind == 'transfer out' and st[1].name == 'Bob Brown', 'transfer: the statement keeps the name')
    W.cmd(1, 'statement')
    local m = W.menus[#W.menus]
    check(m and m.menu.items[1].description:find('Bob Brown', 1, true) ~= nil, 'statement: shows who')
    W.cmd(1, 'transfer', '1', '5')
    check(W.noted(1, 'Usage: /transfer', 'error'), 'transfer: not to yourself')
end

-- 5. a fee leaves the economy and shows on the statement
do
    local W = newWorld()
    W.join(1, '111', 'Alice', 0, 1000); W.join(2, '222', 'Bob', 0, 0)
    local ok, fee = W.exports.Transfer(1, 2, 100)
    check(ok and fee == 0 and W.money['222'].bank == 100, 'export: Transfer without a fee')
    W.S.Config.TransferFeePercent = 10
    W.inZone[1] = 'navezgane_bank'
    W.cmd(1, 'transfer', '2', '200')
    check(W.money['111'].bank == 680 and W.money['222'].bank == 300 and W.noted(1, '(fee $20)'), 'fee: 10% leaves the economy')
    W.cmd(1, 'statement')
    check(W.menus[#W.menus].menu.items[1].description:find('fee $20', 1, true) ~= nil, 'fee: shown on the statement')
    W.cmd(1, 'transfer', '2', '650')
    check(W.money['111'].bank == 680 and W.noted(1, 'plus the fee', 'error'), 'fee: the amount plus the fee must be there')
end

print(('%d passed, %d failed'):format(passes, failures))
os.exit(failures == 0 and 0 or 1)
