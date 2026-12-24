-- Runs orp-billing's server script against stub natives and a fake orp-core: invoices sent, paid and cancelled.
-- usage: luajit tests/stub_run.lua <path to resources/[orp]/orp-billing>   (LuaJIT or Lua 5.1: uses setfenv)
local dir = assert(arg[1], 'usage: luajit tests/stub_run.lua <orp-billing folder>')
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
    local W = { kvp = {}, pdata = {}, players = {}, chars = {}, jobs = {}, duty = {}, bank = {}, society = {}, notes = {}, chat = {}, cmds = {}, events = {}, exports = {} }
    local S = { pairs = pairs, ipairs = ipairs, next = next, type = type, tostring = tostring, tonumber = tonumber, math = math, string = string,
        table = table, os = os, pcall = pcall, error = error, print = function() end, select = select, rawget = rawget }
    S._G = S
    local function idOf(p) if type(p) == 'number' then return W.chars[p] end return p end
    S.UpdateResourceKvp = function(k, fn) W.kvp[k] = deepcopy(fn(deepcopy(W.kvp[k]))) return deepcopy(W.kvp[k]) end
    S.GetPlayerData = function(p, k) return deepcopy((W.pdata[idOf(p)] or {})[k]) end
    S.DeletePlayerData = function(p, k) local id = idOf(p) if W.pdata[id] then W.pdata[id][k] = nil end end
    S.UpdatePlayerData = function(p, k, fn)
        local id = idOf(p)
        W.pdata[id] = W.pdata[id] or {}
        W.pdata[id][k] = deepcopy(fn(deepcopy(W.pdata[id][k])))
        return deepcopy(W.pdata[id][k])
    end
    S.GetPlayerCharacterId = function(src) return W.chars[src] end
    S.GetPlayer = function(src) return W.players[src] and deepcopy(W.players[src]) or nil end
    S.Notify = function(src, text, opts) if #tostring(text) > 200 then error('Notify: text longer than 200 characters') end W.notes[#W.notes + 1] = { src = src, text = text, type = opts and opts.type } end
    S.SendChatMessage = function(src, text) W.chat[#W.chat + 1] = { src = src, text = text } end
    S.RegisterCommand = function(name, fn) W.cmds[name] = fn end
    S.AddEventHandler = function(name, fn) W.events[name] = W.events[name] or {}; table.insert(W.events[name], fn) end
    S.TriggerEvent = function() end
    S.GetCurrentResourceName = function() return 'orp-billing' end
    local JOBS = { ambulance = { label = 'EMS', society = true }, mechanic = { label = 'Mechanic', society = true }, unemployed = { label = 'Unemployed' } }
    local core = {
        GetOnlinePlayers = function() local t = {} for src, id in pairs(W.chars) do t[#t + 1] = { source = src, id = id } end return t end,
        GetCharacter = function(_, p) local id = idOf(p) return id and W.jobs[id] and { name = 'Char ' .. id } or nil end,
        GetJob = function(_, p) local j = W.jobs[idOf(p)] or { name = 'unemployed' } return { name = j.name, label = JOBS[j.name].label, boss = j.boss == true } end,
        GetJobs = function() return deepcopy(JOBS) end,
        IsOnDuty = function(_, p) return W.duty[idOf(p)] == true end,
        GetMoney = function(_, p) return W.bank[idOf(p)] or 0 end,
        RemoveMoney = function(_, p, acc, n) local id = idOf(p) if (W.bank[id] or 0) < n then return false, 'not enough money' end W.bank[id] = W.bank[id] - n return true end,
        AddMoney = function(_, p, acc, n) local id = idOf(p) W.bank[id] = (W.bank[id] or 0) + n return true end,
        AddSocietyMoney = function(_, job, n) W.society[job] = (W.society[job] or 0) + n return true end,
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
    function W.join(src, id, job, bank)
        W.players[src] = { source = src, position = { x = src, y = 0, z = 0 } }
        W.chars[src] = id
        W.jobs[id] = { name = job or 'unemployed' }
        W.bank[id] = bank or 0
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

-- 1. an invoice from a medic on duty: both told as notifications
do
    local W = newWorld()
    W.join(1, '1001', 'ambulance'); W.join(2, '2002', 'unemployed', 1000)
    W.cmd(1, 'bill', '2', '300', 'treatment')
    check(W.noted(1, 'not sent', 'error') or W.noted(1, 'Not sent: only on duty', 'error'), 'bill: only on duty')
    W.duty['1001'] = true
    W.cmd(1, 'bill', '2', '300', 'treatment')
    check(W.noted(1, 'Invoice #1 of $300 sent to Char 2002', 'success') and W.noted(2, 'Invoice #1 from EMS: $300 (treatment)'), 'bill: both told as notifications')
    W.cmd(1, 'bill', '2', '99999', 'x')
    check(W.noted(1, 'at most $5000', 'error'), 'bill: at most the job maximum')
    W.cmd(1, 'bill', '2', '12.5', 'x')
    check(W.noted(1, 'whole number', 'error'), 'bill: whole amounts only')
end

-- 1b. a long reason: the invoice notice fits Day8's 200 characters and still ends in /paybill
do
    local W = newWorld()
    W.join(1, '1001', 'ambulance'); W.join(2, '2002', 'unemployed', 1000)
    W.duty['1001'] = true
    local words = {}
    for i = 1, 40 do words[i] = 'reason' .. i end
    W.cmd(1, 'bill', '2', '300', unpack(words))
    local got
    for _, n in ipairs(W.notes) do if n.src == 2 and n.text:find('Invoice #1 from', 1, true) then got = n.text end end
    check(got ~= nil and #got <= 200 and got:sub(-10) == '/paybill 1', 'bill: a long reason fits the notice, which ends in /paybill')
end

-- 2. paying: from the bank, commission to the sender, the rest to the job, the sender told
do
    local W = newWorld()
    W.join(1, '1001', 'ambulance'); W.join(2, '2002', 'unemployed', 1000)
    W.duty['1001'] = true
    W.cmd(1, 'bill', '2', '300', 'treatment')
    W.cmd(2, 'paybill', '1')
    check(W.bank['2002'] == 700 and W.bank['1001'] == 30 and W.society.ambulance == 270, 'pay: bank to job, 10% commission')
    check(W.noted(2, 'Paid $300', 'success') and W.noted(1, 'paid invoice #1 ($300), your commission $30', 'success'), 'pay: both told')
    W.cmd(2, 'paybill', '1')
    check(W.noted(2, 'Not paid: no unpaid invoice #1', 'error') and W.bank['2002'] == 700, 'pay: never twice')
end

-- 3. pay all needs the whole sum; cancelling by the sender
do
    local W = newWorld()
    W.join(1, '1001', 'ambulance'); W.join(2, '2002', 'unemployed', 500)
    W.duty['1001'] = true
    W.cmd(1, 'bill', '2', '300', 'a')
    W.cmd(1, 'bill', '2', '300', 'b')
    W.cmd(2, 'paybill', 'all')
    check(W.bank['2002'] == 500 and W.noted(2, 'not enough money on the bank for $600', 'error'), 'pay all: only with the whole sum')
    W.cmd(1, 'cancelbill', '2', '2')
    check(#W.pdata['2002'].bills == 1 and W.noted(2, 'Invoice #2 ($300) was cancelled', 'success'), 'cancel: the customer is told')
end

print(('%d passed, %d failed'):format(passes, failures))
os.exit(failures == 0 and 0 or 1)
