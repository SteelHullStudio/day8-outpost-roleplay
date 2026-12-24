-- orp-voice server: Day8's voice in the town. On duty, police, EMS and mechanics are on a radio channel of their job,
-- police and EMS also on a shared dispatch channel; a phone call of orp-phone is a channel of its own for the two
-- callers; and one key sets how far a voice carries (whisper, normal, shout).
-- Day8 passes speech on and keeps nothing. This script only says who is on which channel and how far a voice carries:
-- it never hears, keeps or logs what anybody says.

local function native(name) return rawget(_G, name) end

local NEEDED = { 'IsVoiceEnabled', 'AddPlayerToVoiceChannel', 'RemovePlayerFromVoiceChannel', 'SetPlayerVoiceRange' }
local missing = {}
for _, n in ipairs(NEEDED) do if not native(n) then missing[#missing + 1] = n end end

local on = false     -- voice is there and switched on (day8_voice)
local radioOf = {}   -- source -> { [channel] = true }: the job channels this resource put the player on
local sentRadio = {} -- source -> what the player's game was last told about its radio
local callOf = {}    -- source -> { id = call id, channel = channel }
local calls = {}     -- call id -> { a = source, b = source }
local rangeOf = {}   -- source -> index in Config.Ranges (nil: Normal)
local down = {}      -- source -> true while downed or dead (from Day8's events)
local hasItem = {}   -- source -> true when the radio item was found (only with Config.Radio.Item)
local lastRange = {} -- source -> time of the last range step

local function cfgRadio() return Config.Radio or {} end
local function itemNeeded() local i = cfgRadio().Item return type(i) == 'string' and i ~= '' and i or nil end
local function now() local t = native('GetGameTimer') return t and t() or os.time() * 1000 end
local function notify(src, text, kind) pcall(Notify, src, text, { type = kind or 'info' }) end
local function channel(id) return 'orp:' .. tostring(id) end

-- other resources; one proxy per call (Day8 passes a second exports['...'] on as an argument)
local function ask(res, fn, ...)
    local args, n = { ... }, select('#', ...)
    local ok, r = pcall(function() local e = exports[res] return e[fn](e, unpack(args, 1, n)) end)
    if ok then return r end
    return nil
end

local function sourceOfCharacter(id)
    if type(id) == 'number' then return GetPlayer(id) and id or nil end
    for _, src in ipairs(GetPlayers()) do
        if GetPlayerCharacterId(src) == id then return src end
    end
    return nil
end

local function jobOf(src)
    local j = ask('orp-core', 'GetJob', src)
    return type(j) == 'table' and j.name or nil
end

local function isDown(src)
    if down[src] then return true end
    local f = native('IsPlayerDowned')
    if f then
        local ok, d = pcall(f, src)
        if ok then return d == true end
    end
    return ask('orp-ems', 'IsDowned', src) == true
end

-- The job whose radio this player has now, or nil: on duty, up, not cuffed, with the radio item when one is needed.
local function radioJob(src)
    if not on then return nil end
    local job = jobOf(src)
    if not job or not (cfgRadio().Jobs or {})[job] then return nil end
    if ask('orp-core', 'IsOnDuty', src) ~= true then return nil end
    if isDown(src) or ask('orp-police', 'IsCuffed', src) == true then return nil end
    if itemNeeded() and not hasItem[src] then return nil end
    return job
end

local function wanted(src)
    local list = {}
    local job = radioJob(src)
    if not job then return list end
    list[1] = { id = channel(job), label = cfgRadio().Jobs[job] }
    local shared = cfgRadio().Shared
    if type(shared) == 'table' and shared.id then
        for _, j in ipairs(shared.jobs or {}) do
            if j == job then list[2] = { id = channel(shared.id), label = shared.label or shared.id } break end
        end
    end
    return list
end

-- Puts the player on the channels they should be on now and off the others, and tells their game when that changed.
local function syncRadio(src)
    if not GetPlayer(src) then return end
    local want, have = wanted(src), radioOf[src] or {}
    local keep, before = {}, next(have) ~= nil
    for _, c in ipairs(want) do keep[c.id] = true end
    for id in pairs(have) do
        if not keep[id] then pcall(RemovePlayerFromVoiceChannel, src, id) have[id] = nil end
    end
    local list = {}
    for _, c in ipairs(want) do
        if not have[c.id] then
            local ok, added = pcall(AddPlayerToVoiceChannel, src, c.id)
            if ok and added then have[c.id] = true end
        end
        if have[c.id] then list[#list + 1] = c end
    end
    radioOf[src] = next(have) and have or nil
    local sig = {}
    for _, c in ipairs(list) do sig[#sig + 1] = c.id end
    sig = table.concat(sig, ',')
    if (sentRadio[src] or '') == sig then return end   -- nothing sent yet counts as no radio
    sentRadio[src] = sig
    TriggerClientEvent('orp-voice:radio', src, list)
    if #list > 0 and not before then
        local names = {}
        for _, c in ipairs(list) do names[#names + 1] = c.label end
        notify(src, ('Radio on: %s. Hold the radio key to talk (. unless you changed it).'):format(table.concat(names, ', ')), 'success')
    elseif #list == 0 and before then
        notify(src, 'Radio off.')
    end
end

local function dropRadio(src)
    for id in pairs(radioOf[src] or {}) do pcall(RemovePlayerFromVoiceChannel, src, id) end
    radioOf[src] = nil
    if sentRadio[src] and sentRadio[src] ~= '' then TriggerClientEvent('orp-voice:radio', src, {}) end
    sentRadio[src] = nil
end

-- ---------------------------------------------------------------------------------------------- radio item (optional)
local function checkItem(src)
    local item = itemNeeded()
    if not item or not GetPlayer(src) then return end
    local job = jobOf(src)
    if not job or not (cfgRadio().Jobs or {})[job] then hasItem[src] = nil return end
    pcall(GetItemCount, src, item, function(count)
        local has = (tonumber(count) or 0) > 0
        if (hasItem[src] == true) ~= has then
            hasItem[src] = has or nil
            syncRadio(src)
        end
    end)
end

local function itemTick()
    if itemNeeded() and on then
        for _, src in ipairs(GetPlayers()) do checkItem(src) end
    end
    SetTimeout(math.max(2, tonumber(cfgRadio().ItemCheckSeconds) or 10) * 1000, itemTick)
end

-- ---------------------------------------------------------------------------------------------- phone calls
local function callChannel(id) return 'orp:call:' .. tostring(id) end

local function startCall(id, a, b)
    if not on or Config.PhoneCalls == false or calls[id] then return end
    calls[id] = { a = a, b = b }
    local ch = callChannel(id)
    for _, p in ipairs({ a, b }) do
        local ok, added = pcall(AddPlayerToVoiceChannel, p, ch)
        if ok and added then
            callOf[p] = { id = id, channel = ch }
            TriggerClientEvent('orp-voice:call', p, { channel = ch })
        end
    end
end

local function endCall(id)
    local c = calls[id]
    if not c then return end
    calls[id] = nil
    for _, p in ipairs({ c.a, c.b }) do
        local mine = callOf[p]
        if mine and mine.id == id then
            callOf[p] = nil
            pcall(RemovePlayerFromVoiceChannel, p, mine.channel)
            if GetPlayer(p) then TriggerClientEvent('orp-voice:call', p, nil) end
        end
    end
end

AddEventHandler('orp-phone:callStarted', function(id, a, b) startCall(id, a, b) end)
AddEventHandler('orp-phone:callEnded', function(id) endCall(id) end)

local function rebuildCalls()
    local list = ask('orp-phone', 'GetActiveCalls')
    for _, c in ipairs(type(list) == 'table' and list or {}) do
        if type(c) == 'table' and c.id and c.a and c.b then startCall(c.id, c.a, c.b) end
    end
end

-- ---------------------------------------------------------------------------------------------- whisper, normal, shout
local function normalIndex()
    for i, r in ipairs(Config.Ranges or {}) do if r.metres == nil then return i end end
    return 1
end

local function rangeInfo(src)
    local r = (Config.Ranges or {})[rangeOf[src] or normalIndex()] or { id = 'normal', label = 'Normal' }
    return { id = r.id, label = r.label }
end

local function resetRange(src)
    if rangeOf[src] then pcall(SetPlayerVoiceRange, src, nil) end
    rangeOf[src] = nil
end

RegisterNetEvent('orp-voice:range', function()
    local src = source
    if not on or not GetPlayer(src) then return end
    local t = now()
    if lastRange[src] and t - lastRange[src] < 200 then return end
    lastRange[src] = t
    local ranges = Config.Ranges or {}
    if #ranges == 0 then return end
    local i = (rangeOf[src] or normalIndex()) % #ranges + 1
    local r = ranges[i]
    local metres = tonumber(r.metres)
    if metres then metres = math.max(1, math.min(60, metres)) end
    local ok = pcall(SetPlayerVoiceRange, src, metres)
    if not ok then return end
    rangeOf[src] = (r.metres ~= nil) and i or nil
    TriggerClientEvent('orp-voice:range', src, rangeInfo(src))
end)

-- what a player's game needs to know after it (re)started
local function hello(src)
    TriggerClientEvent('orp-voice:state', src, { on = on, range = rangeInfo(src), call = callOf[src] and { channel = callOf[src].channel } or nil })
    sentRadio[src] = nil
    syncRadio(src)
end

RegisterNetEvent('orp-voice:ready', function()
    local src = source
    if GetPlayer(src) then hello(src) end
end)

-- ---------------------------------------------------------------------------------------------- what changes the radio
AddEventHandler('orp:playerLoaded', function(src) down[src] = nil checkItem(src) syncRadio(src) end)
AddEventHandler('orp:playerUnloaded', function(src)
    dropRadio(src)
    local had = rangeOf[src] ~= nil
    resetRange(src)
    hasItem[src] = nil
    if had and GetPlayer(src) then TriggerClientEvent('orp-voice:range', src, rangeInfo(src)) end
end)
AddEventHandler('orp:dutyChanged', function(id)
    local src = sourceOfCharacter(id)
    if src then checkItem(src) syncRadio(src) end
end)
AddEventHandler('orp:jobChanged', function(who)
    local src = sourceOfCharacter(who)
    if src then hasItem[src] = nil checkItem(src) syncRadio(src) end
end)
AddEventHandler('orp-police:cuffChanged', function(src)
    if type(src) == 'number' then syncRadio(src) end
end)
AddEventHandler('playerDowned', function(player) local s = player and player.source if s then down[s] = true syncRadio(s) end end)
AddEventHandler('playerDied', function(player) local s = player and player.source if s then down[s] = true syncRadio(s) end end)
AddEventHandler('playerRevived', function(player) local s = player and player.source if s then down[s] = nil syncRadio(s) end end)
AddEventHandler('playerSpawned', function(player)
    local s = player and player.source
    if s and down[s] then down[s] = nil syncRadio(s) end
end)
AddEventHandler('playerDropped', function(player)
    local s = player and player.source
    if not s then return end
    if callOf[s] then endCall(callOf[s].id) end
    radioOf[s], sentRadio[s], rangeOf[s], down[s], hasItem[s], lastRange[s] = nil, nil, nil, nil, nil, nil
end)

-- ---------------------------------------------------------------------------------------------- voice on or off
local function switchOff()
    for src in pairs(radioOf) do dropRadio(src) end
    for id in pairs(calls) do endCall(id) end
    for src in pairs(rangeOf) do
        resetRange(src)
        if GetPlayer(src) then TriggerClientEvent('orp-voice:range', src, rangeInfo(src)) end
    end
end

-- One line in the server log when it starts, and one each time the owner switches day8_voice.
local function check(first)
    if #missing > 0 then
        if first then
            print(('no voice in this Day8Core (needs 0.7.222 or newer; missing %s): orp-voice stays silent, phones and jobs work as before')
                :format(table.concat(missing, ', ')))
        end
        return
    end
    local ok, enabled = pcall(IsVoiceEnabled)
    enabled = ok and enabled == true
    if enabled == on and not first then return end
    on = enabled
    if on then
        print('voice is on: job radios on duty (police, EMS, mechanic, dispatch), phone calls, whisper/normal/shout')
        rebuildCalls()
        for _, src in ipairs(GetPlayers()) do checkItem(src) syncRadio(src) end
    else
        print('voice is off on this server (day8_voice true in day8.cfg switches it on): orp-voice stays silent, phones and jobs work as before')
        if not first then switchOff() end
    end
    TriggerClientEvent('orp-voice:state', -1, { on = on })
    TriggerEvent('orp-voice:changed', on)
end

local function voiceTick()
    check(false)
    SetTimeout(15000, voiceTick)
end

AddEventHandler('onResourceStart', function(name)
    if name ~= GetCurrentResourceName() then return end
    check(true)
    if #missing == 0 then
        SetTimeout(15000, voiceTick)
        SetTimeout(5000, itemTick)
    end
end)

AddEventHandler('onResourceStop', function(name)
    if name == 'orp-phone' then for id in pairs(calls) do endCall(id) end end
end)

exports('IsActive', function() return on end)
exports('CallsAvailable', function() return on and Config.PhoneCalls ~= false end)
exports('GetRadioChannels', function(src)
    local list = {}
    for id in pairs(radioOf[tonumber(src) or -1] or {}) do list[#list + 1] = id end
    table.sort(list)
    return list
end)
