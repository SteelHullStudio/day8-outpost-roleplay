-- Runs orp-identity's server script against stub natives and a fake orp-core: registering, unique names, deleting.
-- usage: luajit tests/stub_run.lua <path to resources/[orp]/orp-identity>   (LuaJIT or Lua 5.1: uses setfenv)
local dir = assert(arg[1], 'usage: luajit tests/stub_run.lua <orp-identity folder>')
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
    local W = { kvp = {}, pdata = {}, players = {}, chars = {}, char = {}, slot = {}, sent = {}, handlers = {}, events = {}, exports = {}, chat = {},
        notes = {}, others = {} }
    local S = { pairs = pairs, ipairs = ipairs, next = next, type = type, tostring = tostring, tonumber = tonumber, math = math, string = string,
        table = table, os = os, pcall = pcall, error = error, print = function() end, select = select, rawget = rawget }
    S._G = S
    local function steam(src) return tostring(7656000 + src) end
    local function idOf(p) if type(p) == 'number' then return W.chars[p] end return p end
    S.GetResourceKvp = function(k) return deepcopy(W.kvp[k]) end
    S.SetResourceKvp = function(k, v) W.kvp[k] = deepcopy(v) end
    S.DeleteResourceKvp = function(k) W.kvp[k] = nil end
    S.UpdateResourceKvp = function(k, fn) W.kvp[k] = deepcopy(fn(deepcopy(W.kvp[k]))) return deepcopy(W.kvp[k]) end
    S.GetResourceKvpKeys = function(prefix) local t = {} for k in pairs(W.kvp) do if k:sub(1, #prefix) == prefix then t[#t + 1] = k end end return t end
    S.GetPlayerData = function(p, k) return deepcopy((W.pdata[idOf(p)] or {})[k]) end
    S.SetPlayerData = function(p, k, v) local id = idOf(p) W.pdata[id] = W.pdata[id] or {} W.pdata[id][k] = deepcopy(v) end
    S.DeletePlayerData = function(p, k) local id = idOf(p) if W.pdata[id] then W.pdata[id][k] = nil end end
    S.UpdatePlayerData = function(p, k, fn) local id = idOf(p) W.pdata[id] = W.pdata[id] or {} W.pdata[id][k] = deepcopy(fn(deepcopy(W.pdata[id][k]))) end
    S.GetPlayers = function() local t = {} for s in pairs(W.players) do t[#t + 1] = s end return t end
    S.GetPlayer = function(src) return W.players[src] and { source = src, entityId = 1 } or nil end
    S.GetPlayerSteamId = function(src) return 'Steam_' .. steam(src) end
    S.GetPlayerName = function(src) return 'P' .. src end
    S.GetPlayerCharacterId = function(src) return W.chars[src] end
    S.GetConvar = function(_, d) return d end
    S.SendChatMessage = function(src, t) W.chat[#W.chat + 1] = { src = src, text = t } end
    S.Notify = function(src, text) W.notes[#W.notes + 1] = { src = src, text = text } end
    S.TriggerClientEvent = function(name, src, ...) W.sent[#W.sent + 1] = { name = name, src = src, args = { ... } } end
    S.TriggerEvent = function(name, ...) for _, fn in ipairs(W.events[name] or {}) do fn(...) end end
    S.RegisterNetEvent = function(name, fn) W.handlers[name] = fn end
    S.RegisterCommand = function() end
    S.AddEventHandler = function(name, fn) W.events[name] = W.events[name] or {}; table.insert(W.events[name], fn) end
    S.SetTimeout = function() end
    S.GiveItem = function() return true end
    local function slotId(src, slot) return slot == 1 and steam(src) or (steam(src) .. '#' .. slot) end
    local core = {
        GetCharacter = function(_, p) return deepcopy(W.char[idOf(p)]) end,
        UpdateCharacterInfo = function(_, p, info)
            local c = W.char[idOf(p)]
            for k, v in pairs(info) do c[k] = v end
            return true
        end,
        ClearCharacterInfo = function(_, p) local c = W.char[idOf(p)] c.firstname, c.lastname, c.dob = nil, nil, nil return true end,
        GetMaxSlots = function() return 3 end,
        GetCharacterSlot = function(_, src) return W.slot[src] or 1 end,
        GetCharacterSlots = function(_, src)
            local list = {}
            for i = 1, 3 do
                local id = slotId(src, i)
                local c = W.char[id]
                if c and c.firstname then list[#list + 1] = { slot = i, id = id, name = c.firstname .. ' ' .. c.lastname }
                else list[#list + 1] = { slot = i, id = id, empty = true } end
            end
            return list
        end,
        SelectSlot = function(_, src, slot)
            slot = tonumber(slot)
            W.slot[src] = slot
            W.chars[src] = slotId(src, slot)
            W.char[W.chars[src]] = W.char[W.chars[src]] or {}
            return true
        end,
        DeleteCharacterSlot = function(_, src, slot)
            local id = slotId(src, tonumber(slot))
            W.char[id] = nil
            S.TriggerEvent('orp:characterDeleted', id)
            return true
        end,
        DeleteCharacter = function(_, id)
            W.char[id] = nil
            S.TriggerEvent('orp:characterDeleted', id)
            return true
        end,
        AddMoney = function() return true end,
    }
    W.core = core
    -- other resources as Day8 calls them: exports['res'] is a new proxy each time, and only that proxy is dropped as
    -- the first argument (a second exports['res'] arrives as an argument); a resource that does not run fails the call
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
    S.exports = setmetatable({}, {
        __index = function(_, res) if res == 'orp-core' then return core end return day8Proxy(res) end,
        __call = function(_, name, fn) W.exports[name] = fn end,
    })
    local cfgEnv = {}
    local cf = assert(loadfile(dir .. '/config.default.lua'))
    setfenv(cf, cfgEnv); cf()
    cfgEnv.Config.StarterKits = { Enabled = false }
    S.Config = cfgEnv.Config
    local f = assert(loadfile(dir .. '/server/main.lua'))
    setfenv(f, S); f()
    function W.join(src) W.players[src] = true W.chars[src] = steam(src) W.char[steam(src)] = {} W.slot[src] = 1 end
    function W.net(src, name, ...) S.source = src; W.handlers[name](...) end
    function W.reply(src, name)
        for i = #W.sent, 1, -1 do
            local e = W.sent[i]
            if e.name == 'orp-identity:reply' and e.src == src and e.args[1] == name then return e.args[2] end
        end
    end
    function W.openScreen(src) W.exports.OpenScreen(src) end
    return W
end

-- 1. names are unique on the server, whatever the case
do
    local W = newWorld()
    W.join(1); W.join(2)
    W.openScreen(1); W.openScreen(2)
    W.net(1, 'orp-identity:create', { firstname = 'mia', lastname = 'kowalski', dob = '1990-04-12' })
    check(W.reply(1, 'create').ok and W.char['7656001'].firstname == 'Mia', 'register: the name is written properly')
    W.net(2, 'orp-identity:create', { firstname = 'MIA', lastname = 'Kowalski', dob = '1991-01-01' })
    check(W.reply(2, 'create').ok == false and W.reply(2, 'create').error:find('already taken', 1, true), 'register: a name is taken once')
end

-- 2. deleting on the character screen frees the name
do
    local W = newWorld()
    W.join(1); W.join(2)
    W.openScreen(1)
    W.net(1, 'orp-identity:create', { firstname = 'Ann', lastname = 'Lee', dob = '1990-04-12' })
    W.openScreen(1)
    W.net(1, 'orp-identity:play', 1)
    -- switch to slot 2, then delete slot 1 from the screen
    W.openScreen(1)
    W.net(1, 'orp-identity:create', { slot = 2, firstname = 'Bob', lastname = 'Lee', dob = '1990-04-12' })
    W.openScreen(1)
    W.net(1, 'orp-identity:delete', 1)
    check(W.reply(1, 'delete').ok, 'delete: the character on slot 1 is gone')
    W.openScreen(2)
    W.net(2, 'orp-identity:create', { firstname = 'Ann', lastname = 'Lee', dob = '1992-02-02' })
    check(W.reply(2, 'create').ok, 'delete: its name is free again')
end

-- 3. deleting elsewhere (orp-core's DeleteCharacter) frees the name and the look too
do
    local W = newWorld()
    W.join(1); W.join(2)
    W.openScreen(1)
    W.net(1, 'orp-identity:create', { firstname = 'Cleo', lastname = 'Hart', dob = '1990-04-12' })
    check(W.pdata['7656001'].look ~= nil, 'register: the look is kept')
    W.core:DeleteCharacter('7656001')
    check(W.pdata['7656001'].look == nil, 'admin delete: the look goes with the character')
    W.openScreen(2)
    W.net(2, 'orp-identity:create', { firstname = 'Cleo', lastname = 'Hart', dob = '1993-03-03' })
    check(W.reply(2, 'create').ok, 'admin delete: the name is free again')
end

-- 4. down, cuffed or in jail: the character screen stays shut (orp-ems and orp-police are asked as Day8 calls them)
do
    local W = newWorld()
    local downed, cuffed, jailed = {}, {}, {}
    W.others['orp-ems'] = { IsDowned = function(src) return downed[src] == true end }
    W.others['orp-police'] = { IsCuffed = function(src) return cuffed[src] == true end, GetJail = function(src) return jailed[src] end }
    W.join(1)
    W.openScreen(1)
    W.net(1, 'orp-identity:create', { firstname = 'Ann', lastname = 'Lee', dob = '1990-04-12' })
    local function opens(src)
        W.sent, W.notes = {}, {}
        W.net(src, 'orp-identity:menu')
        for _, e in ipairs(W.sent) do if e.name == 'orp-identity:open' then return true end end
        return false, W.notes[1] and W.notes[1].text or ''
    end
    downed[1] = true
    local open, why = opens(1)
    check(not open and why:find('not while you are down', 1, true), 'restrained: a downed player cannot open the character screen')
    downed[1], cuffed[1] = nil, true
    open, why = opens(1)
    check(not open and why:find('not while you are cuffed', 1, true), 'restrained: nor a cuffed one')
    cuffed[1], jailed[1] = nil, { minutes = 5 }
    open, why = opens(1)
    check(not open and why:find('not while you are in jail', 1, true), 'restrained: nor one in jail')
    jailed[1] = nil
    open, why = opens(1)
    check(not open and why:find('wait', 1, true), 'restrained: free again, only the switch wait counts')
end

print(('%d passed, %d failed'):format(passes, failures))
os.exit(failures == 0 and 0 or 1)
