local core = exports['orp-core']

local function log(message) print(message); TriggerEvent('orp:log', 'player', message, {}) end
local function reply(source, text) SendChatMessage(source, text) end

local function idOf(player)
    if type(player) == 'string' and (player:match('^%d+$') or player:match('^%d+#%d+$')) then return player end
    if type(player) ~= 'number' then return nil end
    local byChar = rawget(_G, 'GetPlayerCharacterId')
    if byChar then return byChar(player) end
    local s = GetPlayerSteamId(player)
    return s and (s:gsub('^Steam_', '')) or nil
end

local function properCase(s)
    s = s:lower()
    return (s:gsub("(%a)([%w]*)", function(first, rest) return first:upper() .. rest end))
end

local function checkName(s, what)
    if type(s) ~= 'string' then return nil, what .. ' is missing' end
    if #s < Config.MinNameLength or #s > Config.MaxNameLength then
        return nil, ('%s must be %d to %d letters'):format(what, Config.MinNameLength, Config.MaxNameLength)
    end
    if not s:match("^%a[%a'%-]*%a$") then return nil, what .. ' may only use letters, - and \'' end
    return properCase(s)
end

local DAYS = { 31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31 }

local function checkDob(s)
    local y, m, d = tostring(s or ''):match('^(%d%d%d%d)%-(%d%d)%-(%d%d)$')
    y, m, d = tonumber(y), tonumber(m), tonumber(d)
    if not y then return nil, 'date of birth must be YYYY-MM-DD, for example 1990-04-12' end
    local leap = (y % 4 == 0 and y % 100 ~= 0) or y % 400 == 0
    local maxDay = (m == 2 and leap) and 29 or DAYS[m]
    if m < 1 or m > 12 or d < 1 or d > maxDay then return nil, 'that date does not exist' end
    local now = os.date('*t')
    local age = now.year - y - ((now.month < m or (now.month == m and now.day < d)) and 1 or 0)
    if age < Config.MinAge or age > Config.MaxAge then
        return nil, ('age must be %d to %d (that date gives %d)'):format(Config.MinAge, Config.MaxAge, age)
    end
    return ('%04d-%02d-%02d'):format(y, m, d), age
end

local function isRegistered(player)
    local c = core:GetCharacter(player)
    return c ~= nil and c.firstname ~= nil and c.lastname ~= nil and c.dob ~= nil
end

local function register(player, first, last, dob)
    local id = idOf(player)
    if not id then return false, 'unknown player' end
    if not core:GetCharacter(id) then return false, 'no character yet' end
    if isRegistered(id) then return false, 'this character is already registered' end
    local f, e1 = checkName(first, 'first name'); if not f then return false, e1 end
    local l, e2 = checkName(last, 'last name'); if not l then return false, e2 end
    local born, e3 = checkDob(dob); if not born then return false, e3 end
    local full = f .. ' ' .. l
    if Config.UniqueNames then
        local key, taken = full:lower(), false
        UpdateResourceKvp('names', function(names)
            names = names or {}
            if names[key] and names[key] ~= id then taken = true; return names end
            names[key] = id
            return names
        end)
        if taken then return false, full .. ' is already taken on this server' end
    end
    core:UpdateCharacterInfo(id, { firstname = f, lastname = l, dob = born })
    TriggerEvent('orp:identityRegistered', type(player) == 'number' and player or id, full, born)
    log(('%s registered as %s (born %s)'):format(id, full, born))
    return true, full
end

local function reset(player)
    local id = idOf(player)
    if not id then return false, 'unknown player' end
    local c = core:GetCharacter(id)
    if not c then return false, 'no character' end
    if c.firstname and c.lastname then
        local key = (c.firstname .. ' ' .. c.lastname):lower()
        UpdateResourceKvp('names', function(names)
            names = names or {}
            if names[key] == id then names[key] = nil end
            return names
        end)
    end
    core:ClearCharacterInfo(id)
    log(('identity of %s reset'):format(id))
    return true
end

local chosen = {}
local screenOpen = {}

-- Who chose a character in this connection is also kept on disk, so restarting this resource does not send every
-- player back to the character screen. A key only counts while the same account is still on that source: after a
-- disconnect or a server restart it is thrown away.
local function account(src) return GetPlayerSteamId(src) or GetPlayerName(src) end
local function setChosen(src, on)
    chosen[src] = on or nil
    local key = 'chosen:' .. tostring(src)
    if on then SetResourceKvp(key, tostring(account(src))) else DeleteResourceKvp(key) end
end
do
    local keep = {}
    for _, s in ipairs(GetPlayers() or {}) do keep[tostring(s)] = tostring(account(tonumber(s) or s)) end
    for _, key in ipairs(GetResourceKvpKeys('chosen:') or {}) do
        local s = key:match('^chosen:(%d+)$')
        if s and keep[s] and keep[s] == tostring(GetResourceKvp(key)) then chosen[tonumber(s)] = true else DeleteResourceKvp(key) end
    end
end
local lastSwitch = {}

local function restrained(src)
    -- one proxy for the call: Day8 drops only the proxy the function came from, any other is passed on as the player
    local function ask(res, fn)
        local ok, r = pcall(function() local e = exports[res] return e[fn](e, src) end)
        return ok and r
    end
    if ask('orp-police', 'IsCuffed') then return 'not while you are cuffed' end
    if ask('orp-police', 'GetJail') then return 'not while you are in jail' end
    if ask('orp-ems', 'IsDowned') then return 'not while you are down' end
    return nil
end

local function characterChosen(src)
    TriggerEvent('orp:characterChosen', src)
end

local function hold(src, on)
    local f = rawget(_G, 'SetPlayerHeld')
    if f then f(src, on) end
end

local function safe(src, on)
    local f = rawget(_G, 'SetPlayerSafe')
    if f then pcall(f, src, on) end
end

local function spawnTakesOver()
    local ok, r = pcall(function() return exports['orp-spawn']:HandlesSpawn() end)
    return ok and r == true
end

local Kits = type(Config.StarterKits) == 'table' and Config.StarterKits or {}
local KIT_KEY = 'starterkit'
local packsById = {}
local packList = {}

local function kitsOn() return Kits.Enabled ~= false and #packList > 0 end

local function cleanPacks()
    for _, p in ipairs(type(Kits.Packs) == 'table' and Kits.Packs or {}) do
        local id = type(p) == 'table' and type(p.id) == 'string' and p.id:match('^[%w_%-]+$') and p.id or nil
        if id and not packsById[id] then
            local items = {}
            for _, it in ipairs(type(p.items) == 'table' and p.items or {}) do
                local count = math.floor(tonumber(it.count) or 1)
                if type(it.name) == 'string' and it.name ~= '' and count >= 1 and count <= 10000 then
                    local q = tonumber(it.quality)
                    items[#items + 1] = { name = it.name, count = count, quality = q and math.max(1, math.min(6, math.floor(q))) or nil }
                end
            end
            local suits = {}
            for _, t in ipairs(type(p.suits) == 'table' and p.suits or {}) do suits[#suits + 1] = tostring(t) end
            local pack = {
                id = id, label = tostring(p.label or id), description = tostring(p.description or ''), suits = suits,
                money = math.max(0, math.floor(tonumber(p.money) or 0)), items = items,
            }
            packsById[id] = pack
            packList[#packList + 1] = pack
        elseif type(p) == 'table' then
            print(('orp-identity: starter pack %s skipped (missing, bad or double id)'):format(tostring(p.id)))
        end
    end
end
cleanPacks()

local function slotCharId(src, slot)
    slot = tonumber(slot)
    local s = GetPlayerSteamId(src)
    s = s and (s:gsub('^Steam_', '')) or nil
    if not s or not slot then return nil end
    return slot == 1 and s or (s .. '#' .. slot)
end

local function kitRecord(id) return id and GetPlayerData(id, KIT_KEY) or nil end

local pendingKit = {}
local kitFallback = {}

local function giveKit(src)
    local id = pendingKit[src]
    pendingKit[src] = nil
    if not id or id ~= idOf(src) then return end
    local pack
    UpdatePlayerData(id, KIT_KEY, function(r)
        if type(r) ~= 'table' or r.given then return r end
        pack = packsById[r.pack]
        r.given = true
        r.givenAt = os.time()
        return r
    end)
    if not pack then return end
    if pack.money > 0 then core:AddMoney(src, 'cash', pack.money, 'starter kit ' .. pack.id) end
    kitFallback[src] = pack.id
    TriggerClientEvent('orp-identity:kit', src, { id = pack.id, label = pack.label, money = pack.money, items = pack.items })
    log(('%s (%s) received the %s starter kit'):format(GetPlayerName(src) or src, id, pack.label))
end

local function queueKit(src)
    if not kitsOn() then return end
    local id = idOf(src)
    local r = kitRecord(id)
    if type(r) ~= 'table' or r.given or not packsById[r.pack] then return end
    pendingKit[src] = id
end

local function giveKitSoon(src)
    if not pendingKit[src] then return end
    SetTimeout(math.max(0, tonumber(Kits.GiveDelaySeconds) or 3) * 1000, function() giveKit(src) end)
end

local function afterChoice(src, switched)
    if switched and spawnTakesOver() then return end
    safe(src, false)
    giveKitSoon(src)
end

AddEventHandler('orp-spawn:spawned', function(src) giveKitSoon(src) end)

RegisterNetEvent('orp-identity:kitFallback', function(failed)
    local source = source
    local packId = kitFallback[source]
    kitFallback[source] = nil
    local pack = packId and packsById[packId]
    if not pack or type(failed) ~= 'table' then return end
    local seen = {}
    for _, i in ipairs(failed) do
        i = tonumber(i)
        local it = i and pack.items[i]
        if it and not seen[i] then
            seen[i] = true
            local ok, err = GiveItem(source, it.name, it.count, it.quality)
            if not ok then print(('starter kit %s: %s not given: %s'):format(pack.id, it.name, tostring(err))) end
        end
    end
end)

local function slotList(src)
    local list, firstEmpty, any = {}, nil, false
    for _, s in ipairs(core:GetCharacterSlots(src) or {}) do
        if s.empty then
            firstEmpty = firstEmpty or s.slot
            list[#list + 1] = { slot = s.slot, empty = true }
        else
            any = true
            s.look = GetPlayerData(s.id, 'look')
            s.id = nil
            list[#list + 1] = s
        end
    end
    return list, firstEmpty, any
end

local function screenPayload(src)
    local slots, firstEmpty, any = slotList(src)
    local kits
    if kitsOn() then
        local claimed = {}
        for i = 1, core:GetMaxSlots() or 0 do
            local r = kitRecord(slotCharId(src, i))
            if type(r) == 'table' and packsById[r.pack] then claimed[tostring(i)] = r.pack end
        end
        kits = { packs = packList, claimed = claimed }
    end
    return {
        server = GetConvar('sv_hostname', 'Outpost Roleplay'),
        maxSlots = core:GetMaxSlots(), slots = slots, options = Config.Appearance, kits = kits,
        selected = core:GetCharacterSlot(src),
        rules = { nameMin = Config.MinNameLength, nameMax = Config.MaxNameLength, minAge = Config.MinAge, maxAge = Config.MaxAge, year = os.date('*t').year },
        create = (not any) and firstEmpty or nil,
    }
end

local function openScreen(src)
    if not Config.UseScreen then return end
    local p = GetPlayer(src)
    if not p or (p.entityId or -1) < 0 then return end
    local payload = screenPayload(src)
    payload.mustChoose = not chosen[src]
    screenOpen[src] = true
    hold(src, true)
    safe(src, true)
    TriggerClientEvent('orp-identity:open', src, payload)
end

local function pick(list, value, fallback)
    for _, v in ipairs(list or {}) do
        if (type(v) == 'table' and v.id or v) == value then return value end
    end
    return fallback
end

local function cleanLook(d)
    local a, o = type(d.appearance) == 'table' and d.appearance or {}, Config.Appearance
    local function shape(v) v = tonumber(v) or 0 return math.max(-100, math.min(100, math.floor(v))) end
    local b, cl = type(d.body) == 'table' and d.body or {}, type(d.clothing) == 'table' and d.clothing or {}
    local male = d.male ~= false
    return {
        male = male,
        appearance = {
            race = pick(o.races, a.race, o.races[1].id), variant = pick(o.variants, tonumber(a.variant), 1),
            eyeColor = pick(o.eyeColors, a.eyeColor, o.eyeColors[1].id), hair = pick(o.hair, a.hair, o.hair[1].id),
            hairColor = pick(o.hairColors, a.hairColor, o.hairColors[1].id),
            mustache = male and pick(o.mustache, tonumber(a.mustache), 0) or 0,
            chops = male and pick(o.chops, tonumber(a.chops), 0) or 0,
            beard = male and pick(o.beard, tonumber(a.beard), 0) or 0,
        },
        body = { weight = shape(b.weight), height = shape(b.height), muscle = shape(b.muscle) },
        clothing = {
            body = pick(o.outfits and o.outfits.body, cl.body, ''), hands = pick(o.outfits and o.outfits.hands, cl.hands, ''),
            feet = pick(o.outfits and o.outfits.feet, cl.feet, ''),
        },
    }
end

local function applyLook(src, look)
    local set = rawget(_G, 'SetPlayerAppearance')
    if not set or type(look) ~= 'table' then return end
    local ok, err = pcall(set, src, look)
    if not ok then print(('look of %s not applied: %s'):format(GetPlayerName(src) or src, tostring(err))) end
end

AddEventHandler('orp:playerLoaded', function(src) applyLook(src, GetPlayerData(idOf(src), 'look')) end)

RegisterNetEvent('orp-identity:ready', function()
    local src = source
    if Config.UseScreen and not chosen[src] then openScreen(src) end
end)

local function answer(src, name, result) TriggerClientEvent('orp-identity:reply', src, name, result) end

RegisterNetEvent('orp-identity:create', function(data)
    local src = source
    if type(data) ~= 'table' or not screenOpen[src] then return end
    if data.slot and tonumber(data.slot) ~= core:GetCharacterSlot(src) then
        local ok, err = core:SelectSlot(src, data.slot)
        if not ok then return answer(src, 'create', { ok = false, error = err or 'that slot cannot be used' }) end
    end
    local kitId
    if kitsOn() then
        local r = kitRecord(idOf(src))
        if type(r) ~= 'table' or not packsById[r.pack] then
            kitId = type(data.kit) == 'string' and packsById[data.kit] and data.kit or nil
            if not kitId then return answer(src, 'create', { ok = false, field = 'kit', error = 'choose a starter pack' }) end
        end
    end
    local ok, res = register(src, data.firstname, data.lastname, data.dob)
    if not ok then
        local msg = tostring(res)
        local field = (msg:find('date') or msg:find('age')) and 'dob' or 'name'
        return answer(src, 'create', { ok = false, field = field, error = res })
    end
    local look = cleanLook(data)
    SetPlayerData(idOf(src), 'look', look)
    applyLook(src, look)
    if kitId then
        SetPlayerData(idOf(src), KIT_KEY, { pack = kitId, chosenAt = os.time(), given = false })
        log(('%s chose the %s starter kit for %s'):format(GetPlayerName(src) or src, packsById[kitId].label, res))
    end
    queueKit(src)
    setChosen(src, true)
    screenOpen[src] = nil
    lastSwitch[src] = os.time()
    -- With orp-spawn the player stays held and safe until they press spawn there (it releases them).
    if not spawnTakesOver() then hold(src, false) end
    answer(src, 'create', { ok = true, name = res })
    characterChosen(src)
    afterChoice(src, true)
    SendChatMessage(src, ('You are now [ffffff]%s[-]. Welcome to the city.'):format(res))
end)

RegisterNetEvent('orp-identity:play', function(slot)
    local src = source
    if not screenOpen[src] then return end
    local switched = not chosen[src] or tonumber(slot) ~= core:GetCharacterSlot(src)
    local ok, err = core:SelectSlot(src, slot)
    if ok and not isRegistered(src) then ok, err = false, 'that slot has no character yet' end
    if not ok then return answer(src, 'play', { ok = false, error = err or 'not possible' }) end
    applyLook(src, GetPlayerData(idOf(src), 'look'))
    setChosen(src, true)
    screenOpen[src] = nil
    -- A new character (or the first choice after joining) spawns through orp-spawn when it runs: held until then.
    if not (switched and spawnTakesOver()) then hold(src, false) end
    local c = core:GetCharacter(src)
    if switched then queueKit(src) end
    answer(src, 'play', { ok = true })
    if switched then lastSwitch[src] = os.time(); characterChosen(src) end
    afterChoice(src, switched)
    SendChatMessage(src, ('You are now [ffffff]%s %s[-].'):format(c.firstname, c.lastname))
end)

RegisterNetEvent('orp-identity:delete', function(slot)
    local src = source
    if not screenOpen[src] then return end
    slot = tonumber(slot)
    local list = core:GetCharacterSlots(src) or {}
    local entry = slot and list[slot]
    if not entry or entry.empty then return answer(src, 'delete', { ok = false, error = 'there is no character in that slot' }) end
    if slot == core:GetCharacterSlot(src) and chosen[src] then
        return answer(src, 'delete', { ok = false, error = 'you are playing this character; choose another one first' })
    end
    reset(entry.id)
    DeletePlayerData(entry.id, 'look')
    if Kits.AgainAfterDelete == true then DeletePlayerData(entry.id, KIT_KEY) end
    local ok, err = core:DeleteCharacterSlot(src, slot)
    if not ok then return answer(src, 'delete', { ok = false, error = err }) end

    log(('%s deleted the character in slot %d'):format(GetPlayerName(src) or src, slot))
    answer(src, 'delete', { ok = true, slots = (slotList(src)) })
end)

-- A character deleted anywhere (also orp-core's DeleteCharacter, which removes the data first): its name is free
-- again, and its look and starter-kit choice go with it as on the character screen.
AddEventHandler('orp:characterDeleted', function(id)
    if type(id) ~= 'string' or id == '' then return end
    UpdateResourceKvp('names', function(names)
        if type(names) ~= 'table' then return names end
        for key, owner in pairs(names) do
            if owner == id then names[key] = nil end
        end
        return names
    end)
    DeletePlayerData(id, 'look')
    if Kits.AgainAfterDelete == true then DeletePlayerData(id, KIT_KEY) end
end)

AddEventHandler('playerDropped', function(player)
    setChosen(player.source, false)
    screenOpen[player.source] = nil
    lastSwitch[player.source] = nil
    pendingKit[player.source] = nil
    kitFallback[player.source] = nil
end)

RegisterNetEvent('orp-identity:closed', function()
    local src = source
    if not screenOpen[src] or not chosen[src] then return end
    screenOpen[src] = nil
    -- still has to pick a spawn point (joined at the waiting spot): orp-spawn keeps them held until then
    local ok, waiting = pcall(function() return exports['orp-spawn']:IsWaiting(src) end)
    if ok and waiting == true then return end
    hold(src, false)
    safe(src, false)
end)

RegisterNetEvent('orp-identity:menu', function()
    local src = source
    if screenOpen[src] then return end
    if chosen[src] then
        local why = restrained(src)
        if why then return Notify(src, 'Character screen: ' .. why .. '.', { type = 'error' }) end
        local wait = (tonumber(Config.SwitchCooldownMinutes) or 0) * 60 - (os.time() - (lastSwitch[src] or 0))
        if wait > 0 then return Notify(src, ('Character screen: wait %d more minute(s).'):format(math.ceil(wait / 60)), { type = 'info' }) end
    end
    openScreen(src)
end)

local function remind(source)
    reply(source, '[ff8800]Welcome![-] Register your character: [ffffff]/register <first name> <last name> <YYYY-MM-DD>[-]')
    reply(source, 'Example: /register Mia Kowalski 1990-04-12')
end

RegisterCommand('register', function(source, args)
    local ok, res = register(source, args[1], args[2], args[3])
    if ok then
        reply(source, ('You are now [ffffff]%s[-]. Welcome to the city.'):format(res))
    else
        reply(source, 'Not registered: ' .. tostring(res))
        if not isRegistered(source) then remind(source) end
    end
end, { help = 'Registers your character', params = { { name = 'first' }, { name = 'last' }, { name = 'dob', help = 'YYYY-MM-DD' } } })

RegisterCommand('id', function(source)
    local c = core:GetCharacter(source)
    if not c or not c.firstname then return remind(source) end
    local _, age = checkDob(c.dob)
    reply(source, ('%s %s, born %s%s'):format(c.firstname, c.lastname, c.dob, age and (' (' .. age .. ')') or ''))
end, { help = 'Shows your character\'s identity' })

RegisterCommand('resetidentity', function(source, args)
    local target = tonumber(args[1])
    if not target or not GetPlayer(target) then return reply(source, 'Usage: /resetidentity <player id>') end
    local ok, err = reset(target)
    reply(source, ok and 'Identity reset; the player registers again.' or ('Not reset: ' .. tostring(err)))
    if ok then remind(target) end
end, { ace = 'orp.admin', help = 'Lets a player register their character again', params = { { name = 'id' } } })

local function reminderLoop()
    for _, s in ipairs(GetPlayers()) do
        if core:GetCharacter(s) and not isRegistered(s) and not Config.UseScreen then remind(s) end
    end
    SetTimeout(math.max(1, Config.ReminderMinutes) * 60000, reminderLoop)
end

AddEventHandler('playerSpawned', function(player)
    if Config.UseScreen then
        if not chosen[player.source] then openScreen(player.source) end
    else
        TriggerClientEvent('orp-identity:noScreen', player.source)
        characterChosen(player.source)
        if core:GetCharacter(player.source) and not isRegistered(player.source) then remind(player.source) end
    end
end)

AddEventHandler('onResourceStart', function(name)
    if name ~= GetCurrentResourceName() then return end
    SetTimeout(math.max(1, Config.ReminderMinutes) * 60000, reminderLoop)
end)

exports('IsRegistered', isRegistered)
exports('HasChosen', function(src) return chosen[src] == true end)
exports('OpenScreen', openScreen)
exports('GetLook', function(player) return GetPlayerData(idOf(player), 'look') end)
exports('Register', register)
exports('ResetIdentity', reset)
exports('CheckName', function(s) return checkName(s, 'name') end)
exports('CheckDateOfBirth', checkDob)
exports('GetStarterKits', function() return packList end)
exports('GetStarterKit', function(player) return kitRecord(idOf(player)) end)
exports('ResetStarterKit', function(player)
    local id = idOf(player)
    if not id then return false, 'unknown player' end
    DeletePlayerData(id, KIT_KEY)
    log(('starter kit of %s reset'):format(id))
    return true
end)
exports('ChooseStarterKit', function(player, packId)
    local id = idOf(player)
    if not id or not packsById[packId] then return false, 'no such pack' end
    local r = kitRecord(id)
    if type(r) == 'table' and packsById[r.pack] then return false, 'this character already has a starter kit' end
    SetPlayerData(id, KIT_KEY, { pack = packId, chosenAt = os.time(), given = false })
    return true
end)
