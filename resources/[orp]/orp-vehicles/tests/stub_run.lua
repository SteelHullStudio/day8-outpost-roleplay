-- Runs orp-vehicles' server script against stub natives and a fake orp-core: the dealer, plates, placing, keys, papers.
-- usage: luajit tests/stub_run.lua <path to resources/[orp]/orp-vehicles>   (LuaJIT or Lua 5.1: uses setfenv)
local dir = assert(arg[1], 'usage: luajit tests/stub_run.lua <orp-vehicles folder>')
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
    local W = { kvp = {}, pdata = {}, players = {}, chars = {}, bank = {}, items = {}, inZone = {}, notes = {}, chat = {}, cmds = {},
        events = {}, exports = {}, vehicles = {}, nextEntity = 500 }
    local S = { pairs = pairs, ipairs = ipairs, next = next, type = type, tostring = tostring, tonumber = tonumber, math = math, string = string,
        table = table, os = os, pcall = pcall, error = error, print = function() end, select = select, rawget = rawget }
    S._G = S
    local function idOf(p) if type(p) == 'number' then return W.chars[p] end return p end
    S.GetResourceKvp = function(k) return deepcopy(W.kvp[k]) end
    S.SetResourceKvp = function(k, v) W.kvp[k] = deepcopy(v) end
    S.DeleteResourceKvp = function(k) W.kvp[k] = nil end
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
    S.IsPlayerInZone = function(src, zone) return W.inZone[src] == zone end
    S.AddZone = function() end
    S.Notify = function(src, text, opts) W.notes[#W.notes + 1] = { src = src, text = text, type = opts and opts.type } end
    S.SendChatMessage = function(src, text) W.chat[#W.chat + 1] = { src = src, text = text } end
    S.RegisterCommand = function(name, fn) W.cmds[name] = fn end
    S.AddEventHandler = function(name, fn) W.events[name] = W.events[name] or {}; table.insert(W.events[name], fn) end
    S.TriggerEvent = function() end
    S.GetCurrentResourceName = function() return 'orp-vehicles' end
    S.GiveItem = function(src, item, count) W.items[src] = W.items[src] or {} W.items[src][item] = (W.items[src][item] or 0) + (count or 1) return true end
    -- the game's vehicles; owner and allowed are Steam accounts, a character id with #slot is refused as the game does
    local function steamOk(s) return type(s) == 'string' and s:match('^%d+$') ~= nil end
    S.GetVehicle = function(eid) return W.vehicles[eid] and deepcopy(W.vehicles[eid]) or nil end
    S.GetVehicles = function()
        local t = {}
        for _, v in pairs(W.vehicles) do t[#t + 1] = deepcopy(v) end
        return t
    end
    S.SetVehicleOwner = function(eid, steam)
        if not steamOk(steam) then return false, 'not a SteamID64' end
        W.vehicles[eid].owner = steam
        return true
    end
    S.SetVehiclePlate = function(eid, plate) W.vehicles[eid].plate = plate return true end
    S.SetVehicleLocked = function(eid, locked, allowed)
        local v = W.vehicles[eid]
        v.locked = locked
        v.allowed = {}
        for _, s in ipairs(allowed or {}) do if steamOk(s) then v.allowed[#v.allowed + 1] = s end end
        return true
    end
    local core = {
        GetOnlinePlayers = function() local t = {} for src, id in pairs(W.chars) do t[#t + 1] = { source = src, id = id } end return t end,
        GetCharacter = function(_, p) local id = idOf(p) return id and W.bank[id] and { name = 'Char ' .. id } or nil end,
        GetJob = function() return { name = 'unemployed' } end,
        IsOnDuty = function() return false end,
        RemoveMoney = function(_, p, acc, n) local id = idOf(p) if (W.bank[id] or 0) < n then return false, 'not enough money' end W.bank[id] = W.bank[id] - n return true end,
        AddMoney = function(_, p, acc, n) local id = idOf(p) W.bank[id] = (W.bank[id] or 0) + n return true end,
        AddSocietyMoney = function() return true end,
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
    for _, fn in ipairs(W.events.onResourceStart or {}) do fn('orp-vehicles') end
    function W.join(src, id, bank, x)
        W.players[src] = { source = src, name = 'P' .. src, position = { x = x or 0, y = 60, z = 0 } }
        W.chars[src] = id
        W.bank[id] = bank or 0
    end
    function W.cmd(src, name, ...) W.cmds[name](src, { ... }) end
    -- the player places a vehicle item: the game makes a new entity, owned by the placing player's account
    function W.place(src, class)
        W.nextEntity = W.nextEntity + 1
        local eid = W.nextEntity
        W.vehicles[eid] = { entityId = eid, class = class, owner = tostring(W.chars[src]):gsub('#.*$', ''), position = deepcopy(W.players[src].position), locked = false, allowed = {} }
        for _, fn in ipairs(W.events.vehiclePlaced or {}) do fn({ source = src }, deepcopy(W.vehicles[eid])) end
        return eid
    end
    function W.noted(src, pat, kind)
        for _, n in ipairs(W.notes) do
            if n.src == src and n.text:find(pat, 1, true) and (kind == nil or n.type == kind) then return true end
        end
        return false
    end
    return W
end

-- 1. buying at the dealer: paid from the bank, the item at your feet, a plate, a notification
do
    local W = newWorld()
    W.join(1, '7656001', 5000)
    W.inZone[1] = 'vehicle_dealer'
    W.cmd(1, 'buyvehicle', 'minibike')
    local list = W.pdata['7656001'].vehicles
    check(W.bank['7656001'] == 2500 and W.items[1].vehicleMinibikePlaceable == 1 and list[1].plate == 'NAV-0001', 'buy: paid, item given, plate NAV-0001')
    check(W.noted(1, 'Bought, plate NAV-0001', 'success'), 'buy: told as a notification')
end

-- 2. plates are never given twice, also after the counter wrapped
do
    local W = newWorld()
    W.join(1, '7656001', 100000)
    W.kvp['plate:NAV-0001'] = { owner = 'someone', model = 'bicycle' }
    W.kvp['impound:NAV-0002'] = { owner = 'someone' }
    W.kvp.plateCounter = 10000
    local ok, plate = W.exports.RegisterVehicle('7656001', 'bicycle', 0)
    check(ok and plate == 'NAV-0003', 'plates: a registered or impounded plate is skipped')
end

-- 3. placing: plate, owner and lock; a character on slot 2 owns it through its Steam account
do
    local W = newWorld()
    W.join(1, '7656001#2', 5000)
    W.exports.RegisterVehicle('7656001#2', 'minibike', 0)
    local eid = W.place(1, 'vehicleMinibike')
    local v = W.vehicles[eid]
    check(v.plate == 'NAV-0001' and v.locked == true and v.owner == '7656001', 'place: plate, locked, owned by the Steam account')
    check(#v.allowed == 1 and v.allowed[1] == '7656001', 'place: the owner (slot 2) is on the allowed list')
end

-- 4. picked up and placed again: a new entity gets the plate, owner and lock back, with the keys
do
    local W = newWorld()
    W.join(1, '7656001', 5000); W.join(2, '7656002#3', 0, 2)
    W.exports.RegisterVehicle('7656001', 'motorcycle', 0)
    local eid = W.place(1, 'vehicleMotorcycle')
    W.cmd(1, 'givekeys', '2')
    check(W.kvp['keys:NAV-0001']['7656002#3'] == true, 'keys: given to the character')
    check(#W.vehicles[eid].allowed == 2 and W.vehicles[eid].allowed[2] == '7656002', 'keys: the key holder on slot 3 is let in by the game')
    W.vehicles[eid] = nil                    -- picked up: the entity is gone
    local eid2 = W.place(1, 'vehicleMotorcycle')
    local v = W.vehicles[eid2]
    check(v.plate == 'NAV-0001' and v.locked == true and #v.allowed == 2, 'replace: plate, lock and keys are back on the new entity')
    W.cmd(1, 'lock')
    check(W.vehicles[eid2].locked == false and W.noted(1, 'NAV-0001 unlocked', 'success'), 'replace: /lock works on it')
end

-- 5. papers to another character: the game owner changes, the seller and the old keys are out
do
    local W = newWorld()
    W.join(1, '7656001', 5000); W.join(2, '7656002#2', 5000, 1); W.join(3, '7656003', 0, 2)
    W.exports.RegisterVehicle('7656001', 'truck4x4', 0)
    local eid = W.place(1, 'vehicleTruck4x4')
    check(W.vehicles[eid].plate == 'NAV-0001', 'place: the 4x4 (vehicleTruck4x4) gets its plate')
    W.cmd(1, 'givekeys', '3')
    W.cmd(1, 'transfervehicle', '2', 'NAV-0001')
    local v = W.vehicles[eid]
    check(v.owner == '7656002', 'transfer: the game owner is the buyer (slot 2) account')
    check(#v.allowed == 1 and v.allowed[1] == '7656002' and W.kvp['keys:NAV-0001'] == nil, 'transfer: the seller and the old keys are out')
    check(W.noted(2, 'You are now the registered owner of NAV-0001', 'success'), 'transfer: the buyer is told')
end

print(('%d passed, %d failed'):format(passes, failures))
os.exit(failures == 0 and 0 or 1)
