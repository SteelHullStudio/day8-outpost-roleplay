local ready = Config.WaitForCharacter == false
local snap = nil
local warned = false

local function applyShown()
    SendNUIMessage({ action = ready and 'show' or 'hide' })
end

local function sendConfig()
    SendNUIMessage({
        action = 'config',
        anchor = Config.Anchor == 'top' and 'top' or 'compass',
        offsetX = tonumber(Config.OffsetX) or 0,
        offsetY = tonumber(Config.OffsetY) or 0,
        unit = Config.TemperatureUnit == 'F' and 'F' or 'C',
        wind = Config.WindUnit or false,
        shelter = Config.ShowShelter ~= false,
        events = Config.ShowEvents ~= false,
    })
    applyShown()
end

local function call(name, ...)
    local fn = rawget(_G, name)
    if not fn then return nil end
    local ok, res = pcall(fn, ...)
    if ok then return res end
    return nil
end

-- The same rules d8-weather uses, for when it does not run (or has not sent its state yet)
local function classify(biome, w)
    local rain, snow, wind, fog = w.rain or 0, w.snow or 0, w.wind or 0, w.fog or 0
    if biome == 'desert' and wind >= 16.0 and fog >= 0.45 then return 'sandstorm' end
    if biome == 'burnt_forest' and fog >= 0.45 and wind >= 9.0 then return 'ashfall' end
    if snow >= 0.75 and wind >= 14.0 then return 'blizzard' end
    if snow >= 0.20 then return 'snow' end
    if rain >= 0.75 and wind >= 14.0 then return 'storm' end
    if rain >= 0.15 then return 'rain' end
    return 'none'
end

-- d8-weather sends its state to every client; its own weather card is turned off in its config
RegisterNetEvent('d8-weather:syncState', function(s)
    if type(s) ~= 'table' then return end
    snap = s
    if not warned and type(s.ui) == 'table' and s.ui.showHudBadge ~= false then
        warned = true
        print('[orp-weather] d8-weather draws its own weather card as well: set UI.ShowHudBadge = false in d8-weather/config.lua')
    end
end)

AddEventHandler('orp:characterSelecting', function()
    ready = false
    applyShown()
end)

AddEventHandler('orp:characterReady', function()
    ready = true
    applyShown()
end)

-- After an ensure orp:characterReady does not come again: ask the server whether the character is already in the world
AddEventHandler('onClientResourceStart', function(res, restarted)
    if res == GetCurrentResourceName() and restarted and not ready then TriggerServerEvent('orp-weather:askReady') end
end)

RegisterNetEvent('orp-weather:ready', function()
    ready = true
    applyShown()
end)

RegisterNUICallback('ready', function(_, cb)
    cb({ ok = true })
    sendConfig()
end)

local function sample()
    local ped = PlayerPedId()
    local pos = ped and GetEntityCoords(ped)
    if not pos then return nil end
    local biome = call('GetBiomeAt', pos.x, pos.z) or 'pine_forest'
    local w = call('GetBiomeWeather', biome) or {}
    local wind = call('GetWindAt', pos.x, pos.y + 1.5, pos.z) or {}
    local b = snap and type(snap.biomes) == 'table' and snap.biomes[biome] or {}

    local event = nil
    if snap and type(snap.events) == 'table' then
        for _, ev in ipairs(snap.events) do
            if ev.biome == biome then event = ev break end
        end
        event = event or snap.events[1]
    end

    return {
        action = 'weather',
        precip = b.precip or classify(biome, w),
        fog = w.fog or 0,
        cloud = w.cloud or 0,
        temp = b.temp or w.temp,
        wind = wind.speed or w.wind or 0,
        windDir = wind.dir or 0,
        sheltered = call('IsUnderRoof', pos.x, pos.y + 1.0, pos.z) == true,
        phenomena = b.phenomena,
        event = event and { kind = event.kind, left = event.remainingSec } or false,
    }
end

CreateThread(function()
    Wait(1000)
    sendConfig()
    while true do
        if ready then
            local msg = sample()
            if msg then SendNUIMessage(msg) end
        end
        Wait(math.max(250, tonumber(Config.RefreshMs) or 1000))
    end
end)
