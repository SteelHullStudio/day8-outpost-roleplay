-- Whether the player already plays a character, for a minimap instance started by an ensure after the player joined
-- (orp:characterReady does not fire again). orp-identity knows; without its screen (UseScreen off) it never marks a
-- choice, so the last orp:characterChosen is also remembered here, on disk, while the same account is on that source.
local function account(src) return tostring(GetPlayerSteamId(src) or GetPlayerName(src)) end
local chosen = {}
do
    local keep = {}
    for _, s in ipairs(GetPlayers() or {}) do keep[tostring(s)] = account(tonumber(s) or s) end
    for _, key in ipairs(GetResourceKvpKeys('chosen:') or {}) do
        local s = key:match('^chosen:(%d+)$')
        if s and keep[s] and keep[s] == tostring(GetResourceKvp(key)) then chosen[tonumber(s)] = true else DeleteResourceKvp(key) end
    end
end
AddEventHandler('orp:characterChosen', function(src)
    src = tonumber(src)
    if not src then return end
    chosen[src] = true
    SetResourceKvp('chosen:' .. tostring(src), account(src))
end)
AddEventHandler('playerDropped', function(player)
    if not player or not player.source then return end
    chosen[player.source] = nil
    DeleteResourceKvp('chosen:' .. tostring(player.source))
end)
local function playing(src)
    local ok, yes = pcall(function() return exports['orp-identity']:HasChosen(src) end)
    return (ok and yes == true) or chosen[src] == true
end

RegisterNetEvent('orp-minimap:ready', function()
    local source = source
    if playing(source) then TriggerClientEvent('orp-minimap:resume', source) end
end)
