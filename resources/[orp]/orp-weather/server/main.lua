-- The line waits for orp:characterReady, which only fires when a character is chosen. After an ensure of this
-- resource the client asks here whether its player already chose one. Players who got orp:characterChosen are kept
-- on disk (a key only counts while the same account is still on that source), so it also works without the
-- character screen.
local chosen = {}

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

AddEventHandler('orp:characterChosen', function(src)
    src = tonumber(src)
    if src then setChosen(src, true) end
end)

AddEventHandler('playerDropped', function(player)
    local src = type(player) == 'table' and player.source or player
    if src then setChosen(src, false) end
end)

RegisterNetEvent('orp-weather:askReady', function()
    local source = source
    local ready = chosen[source] == true
    if not ready then
        local ok, yes = pcall(function() return exports['orp-identity']:HasChosen(source) end)
        ready = ok and yes == true
    end
    if ready then TriggerClientEvent('orp-weather:ready', source) end
end)
