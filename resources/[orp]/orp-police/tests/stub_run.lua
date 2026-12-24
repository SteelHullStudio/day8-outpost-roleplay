-- Runs orp-police's server script against stub natives and a fake orp-core.
-- usage: luajit tests/stub_run.lua <path to resources/[orp]/orp-police>   (LuaJIT or Lua 5.1: uses setfenv)
local dir = assert(arg[1], 'usage: luajit tests/stub_run.lua <orp-police folder>')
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
    local W = { kvp = {}, pdata = {}, players = {}, chars = {}, jobs = {}, duty = {}, bank = {}, society = {}, buffs = {}, inZone = {},
        notes = {}, chat = {}, cmds = {}, events = {}, exports = {}, timers = {}, teleports = {}, fired = {} }
    local S = { pairs = pairs, ipairs = ipairs, next = next, type = type, tostring = tostring, tonumber = tonumber, math = math, string = string,
        table = table, os = os, pcall = pcall, error = error, print = function() end, select = select, rawget = rawget }
    S._G = S
    local function idOf(p) if type(p) == 'number' then return W.chars[p] end return p end
    S.GetResourceKvp = function(k) return deepcopy(W.kvp[k]) end
    S.UpdateResourceKvp = function(k, fn) W.kvp[k] = deepcopy(fn(deepcopy(W.kvp[k]))) return deepcopy(W.kvp[k]) end
    S.GetPlayerData = function(p, k) return deepcopy((W.pdata[idOf(p)] or {})[k]) end
    S.SetPlayerData = function(p, k, v) local id = idOf(p) W.pdata[id] = W.pdata[id] or {} W.pdata[id][k] = deepcopy(v) end
    S.DeletePlayerData = function(p, k) local id = idOf(p) if W.pdata[id] then W.pdata[id][k] = nil end end
    S.UpdatePlayerData = function(p, k, fn)
        local id = idOf(p)
        W.pdata[id] = W.pdata[id] or {}
        W.pdata[id][k] = deepcopy(fn(deepcopy(W.pdata[id][k])))
        return deepcopy(W.pdata[id][k])
    end
    S.GetPlayerCharacterId = function(src) return W.chars[src] end
    S.GetPlayer = function(src) return W.players[src] and deepcopy(W.players[src]) or nil end
    S.GetPlayerName = function(src) return W.players[src] and W.players[src].name end
    S.IsPlayerInZone = function(src, zone) return W.inZone[src] == zone end
    S.IsPlayerAceAllowed = function() return false end
    S.AddZone = function() end
    S.Notify = function(src, text, opts) W.notes[#W.notes + 1] = { src = src, text = text, type = opts and opts.type } end
    S.SendChatMessage = function(src, text) W.chat[#W.chat + 1] = { src = src, text = text } end
    S.RegisterCommand = function(name, fn) W.cmds[name] = fn end
    S.AddEventHandler = function(name, fn) W.events[name] = W.events[name] or {}; table.insert(W.events[name], fn) end
    S.TriggerEvent = function(name, ...) W.fired[#W.fired + 1] = { name = name, args = { ... } } end
    S.SetTimeout = function(_, fn) W.timers[#W.timers + 1] = fn end
    S.GetCurrentResourceName = function() return 'orp-police' end
    S.SetPlayerPosition = function(src, pos) W.teleports[#W.teleports + 1] = { src = src, pos = pos } return true end
    S.AddPlayerBuff = function(src, buff) W.buffs[src] = W.buffs[src] or {}; W.buffs[src][buff] = true return true end
    S.RemovePlayerBuff = function(src, buff) if not (W.buffs[src] or {})[buff] then return false, 'no such buff' end W.buffs[src][buff] = nil return true end
    S.GetInventory = function(src, cb) cb({ { name = 'gunHandgunT1Pistol', count = 1, quality = 3 } }, 'game') end
    S.TakeItem = function(src, item, count, cb) cb(true, count) end
    local core = {
        GetOnlinePlayers = function() local t = {} for src, id in pairs(W.chars) do t[#t + 1] = { source = src, id = id } end return t end,
        GetCharacter = function(_, p) local id = idOf(p) return id and W.jobs[id] and { name = 'Char ' .. id } or nil end,
        GetJob = function(_, p) local j = W.jobs[idOf(p)] return { name = j and j.name or 'unemployed', grade = j and j.grade or 0 } end,
        IsOnDuty = function(_, p) return W.duty[idOf(p)] == true end,
        GetPlayersOnDuty = function(_, job) local t = {} for src, id in pairs(W.chars) do if W.duty[id] and W.jobs[id].name == job then t[#t + 1] = src end end return t end,
        GetMoney = function(_, p) return W.bank[idOf(p)] or 0 end,
        RemoveMoney = function(_, p, acc, n) local id = idOf(p) if (W.bank[id] or 0) < n then return false, 'not enough money' end W.bank[id] = W.bank[id] - n return true end,
        AddMoney = function(_, p, acc, n) local id = idOf(p) W.bank[id] = (W.bank[id] or 0) + n return true end,
        AddSocietyMoney = function(_, job, n) W.society[job] = (W.society[job] or 0) + n return true end,
        GetLicenses = function() return {} end,
        AddLicense = function() return true end,
        RemoveLicense = function() return true end,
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
    for _, fn in ipairs(W.events.onResourceStart or {}) do fn('orp-police') end
    function W.join(src, id, job, grade, x)
        W.players[src] = { source = src, name = 'P' .. src, position = { x = x or 0, y = 0, z = 0 } }
        W.chars[src] = id
        W.jobs[id] = { name = job or 'unemployed', grade = grade or 0 }
    end
    function W.load(src) for _, fn in ipairs(W.events['orp:playerLoaded'] or {}) do fn(src) end end
    function W.cmd(src, name, ...) W.cmds[name](src, { ... }) end
    function W.tick() local list = W.timers W.timers = {} for _, fn in ipairs(list) do fn() end end
    function W.noted(src, pat, kind)
        for _, n in ipairs(W.notes) do
            if n.src == src and n.text:find(pat, 1, true) and (kind == nil or n.type == kind) then return true end
        end
        return false
    end
    return W
end

-- 1. cuffs: both told as notifications; the buff follows the character, not the player
do
    local W = newWorld()
    W.join(1, '1001', 'police', 2); W.join(2, '2002', 'unemployed', 0, 1)
    W.duty['1001'] = true
    W.cmd(1, 'cuff', '2')
    check(W.pdata['2002'].cuffed and W.buffs[2].buffOrpCuffed and W.noted(1, 'is cuffed', 'success') and W.noted(2, 'You have been cuffed', 'error'),
        'cuff: buff, record and notifications to both')
    -- player 2 switches to another character: the cuff buff is still on their game player
    W.chars[2] = '2002#2'; W.jobs['2002#2'] = { name = 'unemployed', grade = 0 }
    W.load(2)
    check(not W.buffs[2].buffOrpCuffed, 'cuff: another character of the same player is not cuffed')
    W.chars[2] = '2002'
    W.load(2)
    check(W.buffs[2].buffOrpCuffed and W.noted(2, 'still cuffed', 'error'), 'cuff: back on the cuffed character, cuffed again')
    W.cmd(1, 'uncuff', '2')
    check(not W.buffs[2].buffOrpCuffed and W.noted(2, 'cuffs are off', 'success'), 'uncuff: told as a notification')
    W.duty['1001'] = nil
    W.cmd(1, 'cuff', '2')
    check(W.noted(1, 'only for police on duty', 'error') and not W.pdata['2002'].cuffed, 'cuff: only on duty')
end

-- 2. fines: written, paid into the police account, numbers never repeat
do
    local W = newWorld()
    W.join(1, '1001', 'police', 2); W.join(2, '2002', 'unemployed', 0, 3)
    W.duty['1001'] = true
    W.bank['2002'] = 500
    W.cmd(1, 'fine', '2', '200', 'speeding')
    W.cmd(1, 'fine', '2', '100', 'parking')
    local fines = W.pdata['2002'].fines
    check(#fines == 2 and fines[1].id ~= fines[2].id and W.noted(2, 'You got fine #1 of $200', 'error'), 'fine: two fines, two numbers, the driver is told')
    W.cmd(2, 'payfine', 'all')
    check(W.bank['2002'] == 200 and W.society.police == 300 and W.noted(2, 'Paid $300', 'success'), 'payfine: all paid into the police account')
    W.cmd(2, 'payfine', '1')
    check(W.noted(2, 'Not paid', 'error') and W.bank['2002'] == 200, 'payfine: a paid fine is not paid twice')
    W.cmd(1, 'fine', '2', '50000', 'x')
    check(W.noted(1, 'the highest fine is $10000', 'error'), 'fine: at most MaxFine')
end

-- 3. jail: only at the jail, time served while online, released with a notification
do
    local W = newWorld()
    W.join(1, '1001', 'police', 2); W.join(2, '2002', 'unemployed', 0, 1)
    W.duty['1001'] = true
    W.cmd(1, 'jail', '2', '2', 'robbery')
    check(W.noted(1, 'Bring them to the Jail first', 'error'), 'jail: only at the jail')
    W.inZone[2] = 'police_jail'
    W.cmd(1, 'jail', '2', '2', 'robbery')
    check(W.pdata['2002'].jail and W.noted(2, 'You are jailed for 2 minutes', 'error'), 'jail: jailed, told as a notification')
    W.tick(); W.tick()
    check(W.pdata['2002'].jail == nil and W.noted(2, 'You are free to go', 'success'), 'jail: released after the time served')
end

-- 4. other resources hear when cuffs go on or off (orp-voice takes the radio, orp-phone ends a call)
do
    local W = newWorld()
    W.join(1, '1001', 'police', 2); W.join(2, '2002', 'unemployed', 0, 1)
    W.duty['1001'] = true
    local function last()
        for i = #W.fired, 1, -1 do if W.fired[i].name == 'orp-police:cuffChanged' then return W.fired[i].args end end
    end
    W.cmd(1, 'cuff', '2')
    local e = last()
    check(e and e[1] == 2 and e[2] == true and e[3] == '2002', 'cuffChanged: cuffed, with the player and the character')
    W.fired = {}
    W.cmd(1, 'uncuff', '2')
    e = last()
    check(e and e[1] == 2 and e[2] == false, 'cuffChanged: uncuffed')
    W.cmd(1, 'cuff', '2')
    W.inZone[2] = 'police_jail'
    W.fired = {}
    W.cmd(1, 'jail', '2', '2', 'robbery')
    e = last()
    check(e and e[1] == 2 and e[2] == false, 'cuffChanged: jail takes the cuffs off, and says so')
end

print(('%d passed, %d failed'):format(passes, failures))
os.exit(failures == 0 and 0 or 1)
