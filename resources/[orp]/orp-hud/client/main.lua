local visible = true
local ready = Config.WaitForCharacter == false
local vanillaHidden = false

local function applyShown()
    SendNUIMessage({ action = (visible and ready) and 'show' or 'hide' })
    -- orp-inventory's toolbelt bar follows the HUD (/hud, character screen)
    TriggerEvent('orp-hud:visible', visible and ready)
end

AddEventHandler('orp:characterSelecting', function()
    ready = false
    applyShown()
end)

AddEventHandler('orp:characterReady', function()
    ready = true
    applyShown()
end)

-- The server's answer to orp-hud:ready when the character was chosen before this instance started (an ensure).
RegisterNetEvent('orp-hud:resume', function()
    if ready then return end
    ready = true
    applyShown()
end)

local function call(name, ...)
    local fn = rawget(_G, name)
    if not fn then return false end
    local ok, err = pcall(fn, ...)
    if not ok then print(('[orp-hud] %s: %s'):format(name, tostring(err))) end
    return ok
end

local diag = {}

local function applyVanilla()
    diag.natives = rawget(_G, 'SetHudHidden') ~= nil and rawget(_G, 'SetHudComponentVisible') ~= nil
    if not Config.HideVanillaHud then return end
    local fn = rawget(_G, 'SetHudHidden')
    if fn then
        local ok, err = pcall(fn, true)
        diag.hidden, diag.err = ok, err and tostring(err) or nil
    end
    if not diag.hidden then return end
    vanillaHidden = true
    for _, part in ipairs(Config.KeepVanilla or {}) do call('SetHudComponentVisible', part, true) end
end

local function sendConfig()
    SendNUIMessage({
        action = 'config',
        vitals = Config.ShowVitals and rawget(_G, 'GetPlayerStats') ~= nil,
        compass = Config.ShowCompass and rawget(_G, 'GetPlayerStats') ~= nil,
        money = Config.ShowMoney,
        hideVanilla = vanillaHidden,
        temperature = Config.ShowTemperature,
        clock = Config.ClockFormat,
        unit = Config.TemperatureUnit,
        low = Config.LowVital,
    })
    local stats = rawget(_G, 'GetPlayerStats')
    if stats then
        local ok, s = pcall(stats)
        if ok and type(s) == 'table' then SendNUIMessage({ action = 'stats', stats = s }) end
    end
    applyShown()
end

-- The bars: Day8 gives the page the stats itself (SetNuiStats, asked for when the page is ready). A player who runs
-- loses stamina all the time, and no script runs for that. An older Day8 has only the event.
local setNuiStats = rawget(_G, 'SetNuiStats')

if not setNuiStats then AddEventHandler('playerStatsChanged', function(s)
    SendNUIMessage({ action = 'stats', stats = s })
end) end

-- The compass. Day8 gives the page the location itself (SetNuiLocation, asked for when the page is ready): no script
-- runs for it while a player walks. An older Day8 has only the event. buffListChanged came in the same version.
local setNuiLocation = rawget(_G, 'SetNuiLocation')

if not setNuiLocation then AddEventHandler('playerLocationChanged', function(l)
    if type(l) == 'table' then
        local pedFn, coordFn = rawget(_G, 'PlayerPedId'), rawget(_G, 'GetEntityCoords')
        if pedFn and coordFn then
            local ok, pos = pcall(coordFn, pedFn())
            if ok and type(pos) == 'table' then
                l.x = pos.x
                l.z = pos.z
            end
        end
    end
    SendNUIMessage({ action = 'location', location = l })
end) end

RegisterNetEvent('orp-hud:update', function(data)
    data.action = 'hud'
    SendNUIMessage(data)
    if not (visible and ready) then SendNUIMessage({ action = 'hide' }) end
end)

RegisterNetEvent('orp-hud:money', function(data)
    data.action = 'money'
    SendNUIMessage(data)
end)

RegisterCommand('hud', function()
    visible = not visible
    applyShown()
end)

-- The conditions list: what other resources send (orp-health's injuries, orp-hygiene's line) and the game's own buffs
-- that take health (see GameBuffs). orp-minimap places itself above the list by its length (conditionsShown).
local baseConditions, gameConditions = {}, {}

local function sendConditions()
    local list = {}
    for _, c in ipairs(baseConditions) do list[#list + 1] = c end
    for _, c in ipairs(gameConditions) do
        -- the page counts down from here: what is left now, not what was left when the buff came
        if c.endsAt then c.left = math.max(0, c.endsAt - GetGameTimer()) / 1000 end
        list[#list + 1] = c
    end
    SendNUIMessage({ action = 'conditions', list = list })
    TriggerEvent('orp-hud:conditionsShown', #list)
end

-- The voice sign of orp-voice: how far you are heard, talking, the radio. orp-voice sends it at most four times a
-- second and only when it changed; { shown = false } hides it.
AddEventHandler('orp-hud:voice', function(v)
    SendNUIMessage({ action = 'voice', voice = type(v) == 'table' and v or { shown = false } })
end)

AddEventHandler('orp-hud:conditions', function(list)
    local copy = {}
    if type(list) == 'table' then
        if list[1] ~= nil then
            for _, c in ipairs(list) do if type(c) == 'table' then copy[#copy + 1] = c end end
        else
            for _, c in pairs(list) do if type(c) == 'table' then copy[#copy + 1] = c end end
        end
    end
    baseConditions = copy
    sendConditions()
end)

local function gameRule(b)
    if type(b) ~= 'table' or b.hidden == true or b.game == false or type(b.name) ~= 'string' then return nil end
    for _, rule in ipairs(type(Config.GameBuffs) == 'table' and Config.GameBuffs or {}) do
        if type(rule) == 'table' and type(rule.match) == 'string' and b.name:find(rule.match) then return rule end
    end
    if b.kind == 'injury' or b.kind == 'illness' then return {} end
    return nil
end

local function itemLabel(item)
    local info = rawget(_G, 'GetItemInfo')
    local ok, i = pcall(function() return info and info(item) end)
    return ok and type(i) == 'table' and i.label or item
end

local function helpOf(rule, b)
    if type(rule.help) == 'string' and rule.help ~= '' then return rule.help end
    local names = {}
    for _, item in ipairs(type(b.cures) == 'table' and b.cures or {}) do names[#names + 1] = itemLabel(item) end
    if #names > 0 then return 'Helps: ' .. table.concat(names, ', ') .. '.' end
    return ''
end

-- What the HUD shows of a time left (whole minutes, then seconds): the list goes to the page again only when that
-- or the buffs themselves change, not on every tick of a buff's timer.
local function shownLeft(left)
    if not left or left <= 0 then return '' end
    if left >= 60 then return math.floor(left / 60) .. 'm' end
    return tostring(math.ceil(left))
end

local announced, gameSig = {}, ''
local function onBuffs(buffs)
    local list, seen, sig = {}, {}, {}
    for _, b in ipairs(type(buffs) == 'table' and buffs or {}) do
        local rule = gameRule(b)
        if rule and not seen[b.name] then
            seen[b.name] = true
            local left = tonumber(b.secondsLeft)
            local hurts = rule.hurts == true or ((b.kind == 'injury' or b.kind == 'illness') and rule.hurts ~= false) or nil
            list[#list + 1] = {
                name = b.name, label = b.label or b.name, kind = b.kind == 'illness' and 'illness' or 'injury',
                icon = rule.icon, left = left and left > 0 and math.floor(left) or nil, hurts = hurts, game = true,
            }
            if setNuiLocation and left and left > 0 then
                local c = list[#list]
                c.endsAt, c.counts = GetGameTimer() + left * 1000, true
                sig[#sig + 1] = b.name .. ':' .. math.floor(c.endsAt / 1000)
            else
                sig[#sig + 1] = b.name .. ':' .. shownLeft(left)
            end
            if not announced[b.name] then
                announced[b.name] = true
                local help = helpOf(rule, b)
                local note = rawget(_G, 'Notify')
                if note then
                    pcall(note, ('%s%s%s'):format(b.label or b.name, hurts and ': you lose health.' or '.', help ~= '' and (' ' .. help) or ''),
                        { type = hurts and 'error' or 'info', seconds = 8 })
                end
            end
        end
    end
    for name in pairs(announced) do if not seen[name] then announced[name] = nil end end
    local s = table.concat(sig, '|')
    if s == gameSig then return end
    gameSig = s
    gameConditions = list
    sendConditions()
end

RegisterNUICallback('ready', function(_, cb)
    cb({ ok = true })
    sendConfig()
    if setNuiLocation then setNuiLocation(true) end
    if setNuiStats then setNuiStats(true) end
    if #gameConditions > 0 then sendConditions() end
    TriggerEvent('orp-hud:ready')
    TriggerServerEvent('orp-hud:ready')
end)

applyVanilla()

-- Only while the game's HUD is hidden: otherwise it shows these buffs itself (Day8 checks buffs only while somebody listens).
if vanillaHidden and Config.GameBuffs ~= false then
    AddEventHandler(setNuiLocation and 'buffListChanged' or 'buffsChanged', onBuffs)
    local get = rawget(_G, 'GetPlayerBuffs')
    if get then
        local ok, list = pcall(get)
        if ok and type(list) == 'table' then onBuffs(list) end
    end
end

-- The game's toolbelt and ammo display stay hidden only while orp-inventory draws its own toolbelt bar.
local beltReplaced = nil
local function checkToolbelt()
    if not vanillaHidden then return end
    local ok, has = pcall(function() return exports['orp-inventory']:HasToolbelt() end)
    local replaced = ok and has == true
    if replaced == beltReplaced then return end
    beltReplaced = replaced
    call('SetHudComponentVisible', 'toolbelt', not replaced)
    call('SetHudComponentVisible', 'itemStats', not replaced)
end

AddEventHandler('orp-inventory:toolbelt', function() checkToolbelt() end)

CreateThread(function()
    while true do
        Wait(beltReplaced == nil and 1000 or 5000)
        checkToolbelt()
    end
end)

CreateThread(function()
    Wait(2000)
    sendConfig()
    TriggerServerEvent('orp-hud:ready')
    local stats = rawget(_G, 'GetPlayerStats')
    local ok, s = false, nil
    if stats then ok, s = pcall(stats) end
    diag.stats = ok and type(s) == 'table' and (tostring(s.health) .. '/' .. tostring(s.maxHealth)) or tostring(s)
    TriggerServerEvent('orp-hud:diag', diag)
end)

-- Stopped for good the vanilla HUD would stay hidden; a restart hides it again at once.
AddEventHandler('onClientResourceStop', function(name)
    if name ~= GetCurrentResourceName() or not vanillaHidden then return end
    call('SetHudHidden', false)
end)

-- First or third person on a key (Day8 SetCameraView; the server's camera setting still decides what is allowed)
if Config.ViewKey ~= false and rawget(_G, 'SetCameraView') then
    RegisterCommand('orp_view', function()
        if IsNuiFocused() then return end
        local ok, why = SetCameraView('toggle')
        if not ok and why then
            local notify = rawget(_G, 'Notify')
            if notify then pcall(notify, why) end
        end
    end, false)
    RegisterKeyMapping('orp_view', 'First or third person', 'keyboard', Config.ViewKey or 'F5')
end
