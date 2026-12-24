-- orp-hygiene client: reports wetness, exertion and heat to the server, adds the hygiene line to the
-- orp-hud conditions next to orp-health's injuries, the wash key, and the smell particle on others.

local others = {}     -- the last conditions list from other resources (orp-health)
local mine = nil      -- our HUD entry, or nil
local spent, maxStamina, lastStamina, temp = 0, 100, nil, nil

-- =============================================================================
-- HUD: merge our line into the orp-hud conditions list
-- =============================================================================
local function emit()
    local list = {}
    for _, c in ipairs(others) do list[#list + 1] = c end
    if mine then list[#list + 1] = mine end
    TriggerEvent('orp-hud:conditions', list)
end

-- orp-health sends its whole list; ours comes back through here too (marked with hygiene = true).
AddEventHandler('orp-hud:conditions', function(list)
    if type(list) ~= 'table' then return end
    local copy = {}
    for _, c in pairs(list) do
        if type(c) == 'table' then
            if c.hygiene then return end
            copy[#copy + 1] = c
        end
    end
    others = copy
    -- After the HUD drew the plain list, draw it again with our line.
    if mine then SetTimeout(0, emit) end
end)

AddEventHandler('orp-hud:ready', function()
    SetTimeout(250, emit)
end)

-- On a live ensure this fresh state has lost the other resources' lines: ask them to send their list again (as the
-- HUD does when its page loads), or our next emit would wipe the injuries from the HUD.
AddEventHandler('onClientResourceStart', function(name, restarted)
    if name == GetCurrentResourceName() and restarted then TriggerEvent('orp-hud:ready') end
end)

-- Take our line off the HUD when we stop, so it does not stay there frozen.
AddEventHandler('onClientResourceStop', function(name)
    if name ~= GetCurrentResourceName() or not mine then return end
    mine = nil
    TriggerEvent('orp-hud:conditions', others)
end)

RegisterNetEvent('orp-hygiene:status', function(entry)
    local had = mine ~= nil
    mine = type(entry) == 'table' and entry or nil
    if mine then mine.hygiene = true end
    if mine or had then emit() end
end)

-- =============================================================================
-- Reports: wetness (game cvar), exertion (stamina spent) and the outside temperature
-- =============================================================================
local function cvar(name)
    local fn = rawget(_G, 'GetLocalPlayerCVar')
    if type(fn) ~= 'function' then return nil end
    local ok, v = pcall(fn, name)
    if ok and type(v) == 'number' then return v end
    return nil
end

-- Two numbers of the player are enough here. A Day8 with GetPlayerStat gives them one by one; the event makes a table of
-- every stat, up to four times a second while the player runs. An older Day8 has only the event.
local getStat = rawget(_G, 'GetPlayerStat')

local function stamina(st)
    if not st then return end
    if lastStamina and st < lastStamina then spent = spent + (lastStamina - st) end
    lastStamina = st
end

if getStat then CreateThread(function()
    while true do
        Wait(500)
        stamina(getStat('stamina'))
    end
end) end

if not getStat then AddEventHandler('playerStatsChanged', function(s)
    if type(s) ~= 'table' then return end
    if tonumber(s.maxStamina) and s.maxStamina > 0 then maxStamina = s.maxStamina end
    stamina(tonumber(s.stamina))
    if tonumber(s.temperature) then temp = s.temperature end
end) end

CreateThread(function()
    Wait(3000)
    TriggerServerEvent('orp-hygiene:ready')
    while true do
        local every = math.max(2, tonumber(Config.TickSeconds) or 10)
        Wait(math.floor(every * 1000))
        if Config.Enabled ~= false then
            if getStat then
                local max = getStat('maxStamina')
                if max and max > 0 then maxStamina = max end
                temp = getStat('temperature') or temp
            end
            -- Using half the stamina bar within one round counts as full exertion.
            local exert = spent / math.max(1, maxStamina * 0.5)
            spent = 0
            TriggerServerEvent('orp-hygiene:report', {
                wet = cvar('_wetnessrate'),
                exert = math.min(1, exert),
                temp = temp,
            })
        end
    end
end)

-- =============================================================================
-- Washing at the block you look at
-- =============================================================================
local function localNotify(text, kind)
    local fn = rawget(_G, 'Notify')
    if type(fn) == 'function' then pcall(fn, text, { type = kind or 'info', seconds = 3 }) end
end

local function aimBlock()
    local wash = Config.Wash or {}
    local ok, hit = pcall(GetAimTarget, (tonumber(wash.Distance) or 3.5) + 1)
    if not ok or type(hit) ~= 'table' or hit.kind ~= 'block' then return nil end
    local pos = hit.blockPos or hit.pos
    if type(pos) ~= 'table' then return nil end
    return hit.name or hit.block, pos
end

local function washHere()
    if Config.Enabled == false then return end
    local name, pos = aimBlock()
    if name and OrpHygiene.IsWashBlock(name, Config.Wash) then
        TriggerServerEvent('orp-hygiene:wash', pos.x, pos.y, pos.z)
    else
        localNotify('Look at a shower, a sink or water to wash.', 'info')
    end
end

local washCommand = (Config.Wash and Config.Wash.Command) or 'wash'
RegisterCommand(washCommand, washHere, false)
local washKey = OrpHygiene.WashKey(Config.Wash)
if washKey ~= '' then
    RegisterKeyMapping(washCommand, 'Wash at the shower, sink or water you look at', 'keyboard', washKey)
end

RegisterCommand('washblock', function()
    local name = aimBlock()
    localNotify(name and ('Block: %s (%s)'):format(name, OrpHygiene.IsWashBlock(name, Config.Wash) and 'you can wash here' or 'not for washing')
        or 'You are not looking at a block.', 'info')
end, false)

-- =============================================================================
-- Smell: a particle on smelly players
-- =============================================================================
local particles = {}      -- entityId -> object handle
local particleName = nil  -- false = none found

local function findParticle()
    if particleName ~= nil then return particleName or nil end
    local s = Config.Stink or {}
    if type(s.Particle) == 'string' and s.Particle ~= '' then
        particleName = s.Particle
        return particleName
    end
    particleName = false
    local ok, list = pcall(GetGameParticles)
    if ok and type(list) == 'table' then
        for _, kw in ipairs(s.ParticleKeywords or {}) do
            local low = tostring(kw):lower()
            for _, n in ipairs(list) do
                if type(n) == 'string' and n:lower():find(low, 1, true) then
                    particleName = n
                    return n
                end
            end
        end
    end
    return nil
end

local function attach(entityId)
    local name = findParticle()
    if not name then return end
    local ok, pos = pcall(GetEntityCoords, entityId)
    if not ok or type(pos) ~= 'table' then return end
    local okc, handle = pcall(CreateObject, 'game:ParticleEffects/' .. name .. '.prefab', pos, 0, { collision = false, networked = false })
    if not okc or not handle or handle == 0 then return end
    local offset = tonumber((Config.Stink or {}).ParticleOffset) or 1.9
    local v = rawget(_G, 'vector3')
    pcall(AttachObjectToEntity, handle, entityId, nil, v and v(0, offset, 0) or { x = 0, y = offset, z = 0 })
    particles[entityId] = handle
end

RegisterNetEvent('orp-hygiene:stinky', function(list)
    local want = {}
    local me = PlayerPedId()
    local showOwn = (Config.Stink or {}).ShowOwn == true
    for _, id in ipairs(type(list) == 'table' and list or {}) do
        id = tonumber(id)
        if id and (showOwn or id ~= me) then want[id] = true end
    end
    for id, handle in pairs(particles) do
        if not want[id] then
            pcall(DeleteObject, handle)
            particles[id] = nil
        end
    end
    for id in pairs(want) do
        if not particles[id] then attach(id) end
    end
end)
