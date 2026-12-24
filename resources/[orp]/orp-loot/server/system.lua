OrpLoot = OrpLoot or {}
local S = {}
OrpLoot.System = S

S.active = false
S.categoryOf = {}
S.listOwner = {}
S.caches = {}
S.stats = { containers = 0, caches = 0, groups = 0, blocks = 0, failed = 0 }
S.problems = {}

local ORP_KEYS = { category = true, lists = true, job = true }

local function sorted(t)
    local names = {}
    for name in pairs(t or {}) do names[#names + 1] = name end
    table.sort(names)
    return names
end

local function plain(def)
    local out = {}
    for k, v in pairs(def) do
        if not ORP_KEYS[k] then out[k] = v end
    end
    return out
end

local function problem(text)
    S.stats.failed = S.stats.failed + 1
    if #S.problems < 20 then S.problems[#S.problems + 1] = text end
end

function S.register()
    S.active = false
    S.categoryOf, S.listOwner, S.caches = {}, {}, {}
    S.stats = { containers = 0, caches = 0, groups = 0, blocks = 0, failed = 0 }
    S.problems = {}

    -- The Lua roller knows ORP's containers, groups and caches, and the categories hold for the game's lists, also when
    -- they are not registered in the game (System = false, a Day8Core without the direct layer).
    LootData.groups = LootData.groups or {}
    LootData.containers = LootData.containers or {}
    local data = LootSystem or {}
    for name, def in pairs(data.groups or {}) do LootData.groups[name] = def end
    for name, def in pairs(data.containers or {}) do
        LootData.containers[name] = plain(def)
        S.categoryOf[name] = def.category
        for _, list in ipairs(def.lists or {}) do S.categoryOf[list] = def.category end
    end
    for name, def in pairs(data.caches or {}) do
        LootData.containers[name] = plain(def)
        S.categoryOf[name] = 'jobs'
    end

    if Config.System == false then return false, 'switched off (Config.System = false)' end
    if rawget(_G, 'RegisterLootContainer') == nil then return false, 'this Day8Core has no direct layer (RegisterLootContainer): update Day8Core' end
    if LootSystem == nil or LootSystem.containers == nil then return false, 'no data/system.lua' end

    for _, name in ipairs(sorted(LootSystem.groups)) do
        local ok, err = RegisterLootGroup(name, LootSystem.groups[name])
        if ok then
            S.stats.groups = S.stats.groups + 1
        elseif err == 'not in a game' then
            return false, err
        else
            problem(('group %s: %s'):format(name, tostring(err)))
        end
    end

    local blocksByList = {}
    for block, list in pairs(GetLootContainerBlocks() or {}) do
        blocksByList[list] = blocksByList[list] or {}
        local l = blocksByList[list]
        l[#l + 1] = block
    end

    for _, name in ipairs(sorted(LootSystem.containers)) do
        local def = LootSystem.containers[name]
        local ok, err = RegisterLootContainer(name, LootData.containers[name])
        if ok then
            S.stats.containers = S.stats.containers + 1
            for _, list in ipairs(def.lists or {}) do
                S.listOwner[list] = name
                local blocks = blocksByList[list]
                if blocks and #blocks > 0 then
                    table.sort(blocks)
                    local n, why = SetBlockLootList(blocks, name)
                    S.stats.blocks = S.stats.blocks + (tonumber(n) or 0)
                    if why then problem(('blocks of %s: %s'):format(list, tostring(why))) end
                end
            end
        elseif err == 'not in a game' then
            return false, err
        else
            problem(('container %s: %s'):format(name, tostring(err)))
        end
    end

    for _, name in ipairs(sorted(LootSystem.caches)) do
        local def = LootSystem.caches[name]
        local ok, err = RegisterLootContainer(name, LootData.containers[name])
        if ok then
            S.stats.caches = S.stats.caches + 1
            S.caches[name] = def.job or true
        else
            problem(('cache %s: %s'):format(name, tostring(err)))
        end
    end

    S.active = S.stats.containers > 0
    return S.active
end

function S.describe()
    return ('%d containers (%d game lists), %d job caches, %d groups, %d blocks pointed at them%s'):format(
        S.stats.containers, (function() local n = 0 for _ in pairs(S.listOwner) do n = n + 1 end return n end)(),
        S.stats.caches, S.stats.groups, S.stats.blocks, S.stats.failed > 0 and (', ' .. S.stats.failed .. ' problems') or '')
end
