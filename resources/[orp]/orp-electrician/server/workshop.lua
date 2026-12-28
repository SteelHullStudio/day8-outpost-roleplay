-- Crafts that have started (keyed by the craft): the player, the character that crafts and the ingredients taken so
-- far. Given back if the resource stops first (the craft timer dies with it), to that character later when the player
-- is not here.
local inFlight = {}

-- What a character is still owed: the result of a craft that finished after they left or switched character, or the
-- ingredients of one that could not finish. Given once they stand in the world again.
local function owe(who, list)
    if not who or type(list) ~= 'table' or #list == 0 then return end
    local key = 'owed:' .. tostring(who)
    local o = GetResourceKvp(key)
    o = type(o) == 'table' and o or {}
    for _, it in ipairs(list) do
        if type(it) == 'table' and type(it.item) == 'string' then
            o[#o + 1] = { item = it.item, count = tonumber(it.count) or 1, label = it.label }
        end
    end
    SetResourceKvp(key, o)
end

local function give(source, item, count)
    local ok, gave = pcall(GiveItem, source, item, count)
    return ok and gave ~= false and gave ~= nil
end

-- Gives what is in the list to the player while they are here as that character; the rest is owed to the character.
local function giveOrOwe(source, who, list)
    local left = {}
    for _, it in ipairs(list) do
        if not (GetPlayer(source) and Electrician.charId(source) == who and give(source, it.item, it.count)) then
            left[#left + 1] = it
        end
    end
    owe(who, left)
end

local function spawnWaiting(source)
    local ok, yes = pcall(function() return exports['orp-spawn']:IsWaiting(source) end)
    return ok and yes == true
end

local function deliverOwed(source)
    if type(source) ~= 'number' or not GetPlayer(source) or spawnWaiting(source) then return end
    local who = Electrician.charId(source)
    local key = who and ('owed:' .. tostring(who))
    local list = key and GetResourceKvp(key)
    if type(list) ~= 'table' or #list == 0 then return end
    DeleteResourceKvp(key)
    local left = {}
    for _, it in ipairs(list) do
        if give(source, it.item, it.count or 1) then
            Electrician.notify(source, ('From the electrical workshop: %dx %s.'):format(it.count or 1, it.label or it.item), 'success')
        else
            left[#left + 1] = it
        end
    end
    owe(who, left)
end

AddEventHandler('playerSpawned', function(player)
    if type(player) == 'table' then deliverOwed(player.source) end
end)
AddEventHandler('orp-spawn:spawned', function(src) deliverOwed(src) end)

AddEventHandler('onResourceStop', function(name)
    if name ~= GetCurrentResourceName() then return end
    for flight in pairs(inFlight) do giveOrOwe(flight.source, flight.who, flight.taken) end
    inFlight = {}
end)

local function findRecipe(recipeId)
    for _, r in ipairs(Config.WorkshopRecipes or {}) do
        if r.id == recipeId then return r end
    end
    return nil
end

function Electrician.nearWorkshop(source)
    if Electrician.isStaff(source) then return true end
    local ws = Config.Workshop
    if not ws or not ws.pos then return true end
    local p = GetPlayer(source)
    if not p or not p.position then return false end
    local reach = (ws.radius or 3.5) + 4.0
    return Electrician.dist3(p.position, ws.pos) <= reach
end

function Electrician.buildWorkshopList(source, counts)
    local job = Electrician.getJob(source)
    local isElec = Electrician.hasJob(source)
    local onDuty = Electrician.isOnDuty(source)
    local grade = isElec and (job.grade or 0) or -1
    local staff = Electrician.isStaff(source)
    local near = Electrician.nearWorkshop(source)
    local out = {}

    for _, r in ipairs(Config.WorkshopRecipes or {}) do
        local minGrade = tonumber(r.minGrade) or 0
        local unlocked = staff or (isElec and grade >= minGrade)
        local ings = {}
        local hasAll = true
        for _, ing in ipairs(r.ingredients or {}) do
            local have = counts and (counts[string.lower(ing.item)] or 0) or 0
            if have < ing.count then hasAll = false end
            ings[#ings + 1] = {
                item = ing.item,
                need = ing.count,
                have = have,
            }
        end
        out[#out + 1] = {
            id = r.id,
            item = r.item,
            label = r.label or r.item,
            category = r.category or 'Parts',
            count = r.count or 1,
            minGrade = minGrade,
            timeMs = r.timeMs or 3000,
            unlocked = unlocked,
            ingredients = ings,
            canCraft = unlocked and (staff or onDuty) and near and hasAll and not Electrician.craftingBusy[source],
        }
    end
    return out
end

function Electrician.withInventoryCounts(source, done)
    local getInv = Electrician.native('GetInventory')
    if not getInv then
        done({})
        return
    end
    getInv(source, function(items)
        local counts = {}
        for _, it in ipairs(items or {}) do
            local key = string.lower(it.name or '')
            counts[key] = (counts[key] or 0) + (it.count or 0)
        end
        done(counts)
    end)
end

function Electrician.craftRecipe(source, recipeId, onDone)
    local function done(ok, msg) if onDone then onDone(ok, msg) end end
    if Electrician.craftingBusy[source] then return done(false, 'Already crafting an electrical component.') end
    local staff = Electrician.isStaff(source)
    if not staff and not Electrician.isOnDuty(source) then
        return done(false, 'Clock on duty as an electrician to use the workshop.')
    end
    if not Electrician.nearWorkshop(source) then
        return done(false, ('Stand at the %s bench to craft.'):format(Config.Workshop and Config.Workshop.label or 'Electrical Workshop'))
    end
    local recipe = findRecipe(recipeId)
    if not recipe then return done(false, 'unknown recipe') end
    local job = Electrician.getJob(source)
    local minGrade = tonumber(recipe.minGrade) or 0
    if not staff and (job.grade or 0) < minGrade then
        return done(false, ('Requires Electrician grade %d.'):format(minGrade))
    end
    local who = Electrician.charId(source)
    if not who then return done(false, 'no character loaded') end

    -- one craft at a time per player, from the first press on: the game takes the ingredients one by one
    local token = {}
    Electrician.craftingBusy[source] = token
    local flight = { source = source, who = who, taken = {} }
    inFlight[flight] = true
    local label = recipe.label or recipe.item
    local count = recipe.count or 1
    local ingredients = staff and {} or (recipe.ingredients or {})

    local function letGo()
        if Electrician.craftingBusy[source] == token then Electrician.craftingBusy[source] = nil end
        inFlight[flight] = nil
    end

    local function giveBack()
        giveOrOwe(source, who, flight.taken)
        flight.taken = {}
        letGo()
    end

    local function finish()
        local ms = tonumber(recipe.timeMs) or 3000
        TriggerClientEvent('orp-electrician:craftProgress', source, label, ms)
        SetTimeout(ms, function()
            if not inFlight[flight] then return end -- given back already (the resource stopped)
            letGo()
            if not (GetPlayer(source) and Electrician.charId(source) == who) then
                -- left or switched character during the craft: the result waits for that character
                owe(who, { { item = recipe.item, count = count, label = label } })
                return
            end
            if not give(source, recipe.item, count) then
                giveOrOwe(source, who, flight.taken)
                return done(false, ('%s could not be handed out; the ingredients are given back.'):format(label))
            end
            Electrician.log('job', ('%s crafted %dx %s (%s)'):format(Electrician.nameOf(who), count, label, recipe.item))
            done(true, ('Crafted %dx %s.'):format(count, label))
        end)
    end

    -- the ingredients one by one; a missing one gives back what was taken (TakeItem raises an error for an item the
    -- game does not know)
    local function take(i)
        local ing = ingredients[i]
        if not ing then return finish() end
        local asked, err = pcall(TakeItem, source, ing.item, ing.count, function(ok)
            if not inFlight[flight] then return end
            if not ok then
                giveBack()
                return done(false, ('Missing %dx %s.'):format(ing.count, ing.item))
            end
            flight.taken[#flight.taken + 1] = { item = ing.item, count = ing.count }
            take(i + 1)
        end)
        if not asked then
            giveBack()
            done(false, 'Not crafted: ' .. tostring(err))
        end
    end
    take(1)
end
