local core = exports['orp-core']

local function switch(system, on)
    local fn = rawget(_G, 'SetWorldSystem')
    if not fn then return end
    local ok, err = pcall(fn, system, on)
    if not ok then print(('[orp-hud] %s cannot be switched yet: %s'):format(system, tostring(err))) end
end

if Config.DisableChallenges then switch('challenges', false) end
if Config.DisableTutorial then switch('tutorial', false) end

local function sourceOf(player)
    if type(player) == 'number' then return player end
    for _, p in ipairs(core:GetOnlinePlayers()) do
        if p.id == player then return p.source end
    end
    return nil
end

local function send(player)
    local src = sourceOf(player)
    if not src or not core:GetCharacter(src) then return end
    local j = core:GetJob(src)
    local def = core:GetJobs()[j.name]
    TriggerClientEvent('orp-hud:update', src, {
        job = j.label,
        grade = (j.gradeLabel ~= '' and j.gradeLabel ~= j.label) and j.gradeLabel or nil,
        duty = (def and def.duty) and (core:IsOnDuty(src) == true) or 'none',
        cash = core:GetMoney(src, 'cash'),
        bank = core:GetMoney(src, 'bank'),
        black = core:GetMoney(src, 'black'),
    })
end

-- Whether the player already plays a character, for a HUD instance started by an ensure after the player joined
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

RegisterNetEvent('orp-hud:ready', function()
    local source = source
    if playing(source) then TriggerClientEvent('orp-hud:resume', source) end
    send(source)
end)
AddEventHandler('orp:playerLoaded', function(src) send(src) end)
AddEventHandler('orp:jobChanged', function(player) send(player) end)
AddEventHandler('orp:dutyChanged', function(id) send(id) end)
AddEventHandler('orp:moneyChanged', function(player, account, delta, balance)
    local src = sourceOf(player)
    if src then TriggerClientEvent('orp-hud:money', src, { account = account, delta = delta, balance = balance }) end
end)

local lastDiag = {}
AddEventHandler('playerDropped', function(player) if player and player.source then lastDiag[player.source] = nil end end)

RegisterNetEvent('orp-hud:diag', function(d)
    local source = source
    if type(d) ~= 'table' then return end
    local now = GetGameTimer()
    if lastDiag[source] and now - lastDiag[source] < 10000 then return end
    lastDiag[source] = now
    local function clip(v) return tostring(v):sub(1, 120) end
    print(('hud check from %s: natives %s, hidden %s%s, stats %s'):format(GetPlayerName(source) or source, clip(d.natives), clip(d.hidden), d.err and (' (' .. clip(d.err) .. ')') or '', clip(d.stats)))
end)
