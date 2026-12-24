local core = exports['orp-core']
local props = {}
local alerted = {}

local function native(name) return rawget(_G, name) end
local function reply(s, t) if type(s) == 'number' and s > 0 then SendChatMessage(s, t) end end

local function notify(s, t, kind)
    if type(s) ~= 'number' or s <= 0 then return end
    local n = rawget(_G, 'Notify')
    if n then n(s, t, { type = kind or 'info' }) else SendChatMessage(s, t) end
end
local function cur(n) return '$' .. tostring(math.floor(n)) end
local function period() return Config.RentPeriodHours * 3600 end

local function charId(player)
    if type(player) == 'string' then return (player:match('^%d+$') or player:match('^%d+#%d+$')) and player or nil end
    if type(player) ~= 'number' or player <= 0 then return nil end
    local byChar = rawget(_G, 'GetPlayerCharacterId')
    if byChar then return byChar(player) end
    local s = GetPlayerSteamId(player)
    return s and (s:gsub('^Steam_', '')) or nil
end

local function sourceOf(id)
    for _, p in ipairs(core:GetOnlinePlayers()) do if p.id == id then return p.source end end
    return nil
end

local function nameOf(id)
    local c = id and core:GetCharacter(id)
    return c and c.name or tostring(id)
end

local function log(message) TriggerEvent('orp:log', 'housing', message, {}) end

local function state(id) return GetResourceKvp('prop:' .. id) or { residents = {}, keys = {} } end

local function update(id, fn)
    local result
    UpdateResourceKvp('prop:' .. id, function(s)
        s = s or { residents = {}, keys = {} }
        s.residents, s.keys = s.residents or {}, s.keys or {}
        result = fn(s)
        return s
    end)
    return result
end

local function count(t) local n = 0 for _ in pairs(t or {}) do n = n + 1 end return n end

local function allowedList(s)
    local list = {}
    for k in pairs(s.residents or {}) do list[#list + 1] = k:sub(2) end
    for k in pairs(s.keys or {}) do list[#list + 1] = k:sub(2) end
    return list
end

local function protect(id)
    local p = props[id]
    if not p or p.kind ~= 'house' then return end
    local set, add = native('SetProtectedAreaAllowed'), native('AddProtectedArea')
    if not set and not add then return end
    local list = allowedList(state(id))
    if #list == 0 then
        local rm = native('RemoveProtectedArea')
        if rm then rm('orp_' .. id) end
    elseif set and set('orp_' .. id, list) == true then
        return
    elseif add then
        add('orp_' .. id, p.shape, list)
    end
end

local function holdings(player)
    local id = charId(player)
    local list = {}
    if not id then return list end
    for _, p in ipairs(Config.Properties) do
        local r = state(p.id).residents['s' .. id]
        if r then list[#list + 1] = { id = p.id, label = p.label, kind = r.kind, room = r.room, paidUntil = r.paidUntil, arrears = r.arrears } end
    end
    return list
end

local function hasAccess(player, propId)
    local id = charId(player)
    if not id then return false end
    local s = state(propId)
    return s.residents['s' .. id] ~= nil or s.keys['s' .. id] ~= nil
end

local function pay(id, amount, reason)
    local ok, err = core:RemoveMoney(id, 'bank', amount, reason)
    if ok and Config.Society then core:AddSocietyMoney(Config.Society, amount, reason) end
    return ok, err
end

local function canTake(id, p, s)
    if #holdings(id) >= Config.MaxProperties then return false, ('at most %d properties'):format(Config.MaxProperties) end
    if s.residents['s' .. id] then return false, 'you already live here' end
    if p.kind == 'house' and count(s.residents) > 0 then return false, 'this house is taken' end
    if p.kind == 'rooms' and count(s.residents) >= p.slots then return false, 'no free rooms' end
    return true
end

local function freeRoom(p, s)
    local used = {}
    for _, r in pairs(s.residents) do if r.room then used[r.room] = true end end
    for n = 1, p.slots or 1 do if not used[n] then return n end end
    return nil
end

local function rent(player, propId)
    local id, p = charId(player), props[propId]
    if not id or not core:GetCharacter(id) then return false, 'unknown player' end
    if not p then return false, 'unknown property' end
    local ok, err = canTake(id, p, state(propId))
    if not ok then return false, err end
    local pok, perr = pay(id, p.rent, 'rent ' .. propId)
    if not pok then return false, 'not enough money on the bank for the first rent (' .. tostring(perr) .. ')' end
    local res = update(propId, function(s)
        local again, why = canTake(id, p, s)
        if not again then return { false, why } end
        local room = p.kind == 'rooms' and freeRoom(p, s) or nil
        s.residents['s' .. id] = { kind = 'rent', room = room, paidUntil = os.time() + period(), arrears = 0, since = os.time() }
        return { true, room }
    end)
    if not res[1] then
        core:AddMoney(id, 'bank', p.rent, 'rent refund ' .. propId)
        return false, res[2]
    end
    protect(propId)
    log(('%s rents %s%s for %s'):format(nameOf(id), p.label, res[2] and (' room ' .. res[2]) or '', cur(p.rent)))
    return true, res[2]
end

local function buy(player, propId)
    local id, p = charId(player), props[propId]
    if not id or not core:GetCharacter(id) then return false, 'unknown player' end
    if not p then return false, 'unknown property' end
    if not p.price or p.kind ~= 'house' then return false, 'not for sale, only for rent' end
    local ok, err = canTake(id, p, state(propId))
    if not ok then return false, err end
    local pok, perr = pay(id, p.price, 'house ' .. propId)
    if not pok then return false, 'not enough money on the bank (' .. tostring(perr) .. ')' end
    local res = update(propId, function(s)
        local again, why = canTake(id, p, s)
        if not again then return { false, why } end
        s.residents['s' .. id] = { kind = 'own', since = os.time(), arrears = 0 }
        return { true }
    end)
    if not res[1] then
        core:AddMoney(id, 'bank', p.price, 'house refund ' .. propId)
        return false, res[2]
    end
    protect(propId)
    log(('%s bought %s for %s'):format(nameOf(id), p.label, cur(p.price)))
    return true
end

local function leave(id, propId, why)
    local p = props[propId]
    local r = update(propId, function(s)
        local was = s.residents['s' .. id]
        s.residents['s' .. id] = nil
        if p and p.kind == 'house' and count(s.residents) == 0 then s.keys = {} end
        return was
    end)
    if r then
        protect(propId)
        log(('%s left %s (%s)'):format(nameOf(id), p and p.label or propId, why))
    end
    return r
end

local function moveOut(player, propId)
    local id = charId(player)
    local r = id and state(propId).residents['s' .. tostring(id)]
    if not r then return false, 'you do not live there' end
    if r.kind == 'own' then return false, 'you own it: /sellproperty' end
    leave(id, propId, 'moved out')
    return true
end

local function sell(player, propId)
    local id, p = charId(player), props[propId]
    local r = id and p and state(propId).residents['s' .. id]
    if not r or r.kind ~= 'own' then return false, 'you do not own it' end
    leave(id, propId, 'sold')
    local back = math.floor(p.price * Config.SellBackPercent / 100)
    core:AddMoney(id, 'bank', back, 'house sold ' .. propId)
    return true, back
end

local function evict(propId, target, why)
    local id = charId(target)
    if not id then return false, 'unknown player' end
    if not leave(id, propId, why or 'evicted') then return false, 'not a resident' end
    notify(sourceOf(id), ('You have been evicted from %s.'):format(props[propId] and props[propId].label or propId), 'error')
    return true
end

-- Every period is owed: a missed rent is taken later too, as far as the bank allows (a payment no longer wipes the
-- periods that were skipped). More than MaxArrears unpaid periods is an eviction.
local function collectRent(now)
    now = now or os.time()
    local charged, missed, evicted = 0, 0, 0
    for _, p in ipairs(Config.Properties) do
        for key, r in pairs(state(p.id).residents) do
            local id = key:sub(2)
            local guard = 0
            while r and r.kind == 'rent' and r.paidUntil and r.paidUntil <= now and guard < 10 do
                guard = guard + 1
                local owed = (r.arrears or 0) + 1
                local paid = 0
                if (p.rent or 0) <= 0 then
                    paid = owed
                else
                    local n = math.min(owed, math.floor((core:GetMoney(id, 'bank') or 0) / p.rent))
                    if n >= 1 and pay(id, n * p.rent, 'rent ' .. p.id) then paid = n end
                end
                local arrears = owed - paid
                r = update(p.id, function(s)
                    local x = s.residents[key]
                    if not x then return nil end
                    x.paidUntil, x.arrears = x.paidUntil + period(), arrears
                    return x
                end)
                if not r then break end
                if paid > 0 and (p.rent or 0) > 0 then
                    charged = charged + 1
                    notify(sourceOf(id), paid > 1 and ('Rent for %s: %s from your bank, %d unpaid periods included.'):format(p.label, cur(paid * p.rent), paid - 1)
                        or ('Rent for %s: %s from your bank.'):format(p.label, cur(p.rent)))
                end
                if arrears > 0 then
                    missed = missed + 1
                    notify(sourceOf(id), ('Rent for %s: %d period%s unpaid (%d allowed). Put money on your bank.'):format(p.label, arrears,
                        arrears == 1 and '' or 's', Config.MaxArrears), 'error')
                    if arrears > Config.MaxArrears then
                        evict(p.id, id, 'rent not paid')
                        evicted = evicted + 1
                        break
                    end
                end
            end
        end
    end
    return charged, missed, evicted
end

local function rentLoop()
    local ok, err = pcall(collectRent)
    if not ok then print('rent collection failed: ' .. tostring(err)) end
    SetTimeout(5 * 60000, rentLoop)
end

local function house(id, propId)
    local p = props[propId]
    if not p or p.kind ~= 'house' then return nil, 'keys are only for houses' end
    if not state(propId).residents['s' .. tostring(id)] then return nil, 'you do not live there' end
    return p
end

local function giveKey(player, target, propId)
    local id, t = charId(player), charId(target)
    if not id or not t or not core:GetCharacter(t) then return false, 'unknown player' end
    if id == t then return false, 'not yourself' end
    local p, err = house(id, propId)
    if not p then return false, err end
    update(propId, function(s) s.keys['s' .. t] = id end)
    protect(propId)
    log(('%s gave %s a key to %s'):format(nameOf(id), nameOf(t), p.label))
    return true
end

local function takeKey(player, target, propId)
    local id, t = charId(player), charId(target)
    if not id or not t then return false, 'unknown player' end
    local p, err = house(id, propId)
    if not p then return false, err end
    local had = update(propId, function(s) local h = s.keys['s' .. t] s.keys['s' .. t] = nil return h end)
    if not had then return false, 'they have no key' end
    protect(propId)
    return true
end

local function here(source)
    for _, p in ipairs(Config.Properties) do
        if IsPlayerInZone(source, 'orp_' .. p.id) then return p end
    end
    return nil
end

local function propArg(source, arg)
    if arg and props[arg] then return props[arg] end
    if not arg then return here(source) end
    return nil
end

local function targetArg(arg)
    if not arg then return nil end
    if (arg:match('^%d+$') and #arg >= 15) or arg:match('^%d+#%d+$') then return arg end
    local n = tonumber(arg)
    if n and GetPlayer(n) then return n end
    return nil
end

local function status(p, s)
    if p.kind == 'rooms' then return ('%d of %d rooms free'):format(p.slots - count(s.residents), p.slots) end
    return count(s.residents) > 0 and 'taken' or 'free'
end

RegisterCommand('properties', function(source)
    local me = GetPlayer(source)
    reply(source, '[ffd200]Properties[-] (/rent or /buyproperty while standing on one):')
    for _, p in ipairs(Config.Properties) do
        local s, c = state(p.id), p.shape
        local d = me and math.sqrt((me.position.x - (c.min.x + c.max.x) / 2) ^ 2 + (me.position.z - (c.min.z + c.max.z) / 2) ^ 2) or 0
        reply(source, ('%s: %s, %s, rent %s%s, %d m'):format(p.id, p.label, status(p, s), cur(p.rent),
            p.price and (', buy ' .. cur(p.price)) or '', math.floor(d)))
    end
end, { help = 'Houses and rooms, free or taken, with prices and distance' })

RegisterCommand('rent', function(source, args)
    local p = here(source)
    if not p or (args[1] and args[1] ~= p.id) then return notify(source, 'Stand on the property you want to rent (/properties).', 'error') end
    local ok, res = rent(source, p.id)
    if not ok then return notify(source, 'Not rented: ' .. tostring(res), 'error') end
    notify(source, ('You rent %s%s. %s every %d h from your bank.'):format(p.label, res and (', room ' .. res) or '', cur(p.rent), Config.RentPeriodHours), 'success')
end, { help = 'Rents the property you stand on', params = { { name = 'property', help = 'optional' } } })

RegisterCommand('buyproperty', function(source, args)
    local p = here(source)
    if not p or (args[1] and args[1] ~= p.id) then return notify(source, 'Stand on the house you want to buy (/properties).', 'error') end
    local ok, err = buy(source, p.id)
    notify(source, ok and ('You own %s. Give keys with /givekey.'):format(p.label) or ('Not bought: ' .. tostring(err)), ok and 'success' or 'error')
end, { help = 'Buys the house you stand on', params = { { name = 'property', help = 'optional' } } })

RegisterCommand('myproperties', function(source)
    local list = holdings(source)
    if #list == 0 then return reply(source, 'You have no home. /properties') end
    for _, h in ipairs(list) do
        reply(source, ('%s: %s%s, %s'):format(h.id, h.label, h.room and (' room ' .. h.room) or '',
            h.kind == 'own' and 'owned' or ('rent paid until ' .. os.date('%d-%m %H:%M', h.paidUntil) .. ((h.arrears or 0) > 0 and (', ' .. h.arrears .. ' unpaid') or ''))))
    end
end, { help = 'Your homes' })

RegisterCommand('moveout', function(source, args)
    if not args[1] then return notify(source, 'Usage: /moveout <property>', 'error') end
    local ok, err = moveOut(source, args[1])
    notify(source, ok and 'You moved out.' or ('Not moved out: ' .. tostring(err)), ok and 'success' or 'error')
end, { help = 'Ends your rent', params = { { name = 'property' } } })

RegisterCommand('sellproperty', function(source, args)
    if not args[1] then return notify(source, 'Usage: /sellproperty <property>', 'error') end
    local ok, res = sell(source, args[1])
    notify(source, ok and ('Sold to the city for %s.'):format(cur(res)) or ('Not sold: ' .. tostring(res)), ok and 'success' or 'error')
end, { help = 'Sells your house to the city', params = { { name = 'property' } } })

RegisterCommand('givekey', function(source, args)
    local target, p = targetArg(args[1]), args[2]
    if type(target) ~= 'number' or not p then return notify(source, 'Usage: /givekey <player id> <property>', 'error') end
    local ok, err = giveKey(source, target, p)
    if not ok then return notify(source, 'No key given: ' .. tostring(err), 'error') end
    notify(source, ('Key to %s given to %s.'):format(props[p].label, nameOf(charId(target))), 'success')
    notify(target, ('%s gave you a key to %s.'):format(nameOf(charId(source)), props[p].label), 'success')
end, { help = 'Gives a key to your house', params = { { name = 'id' }, { name = 'property' } } })

RegisterCommand('takekey', function(source, args)
    local target, p = targetArg(args[1]), args[2]
    if not target or not p then return notify(source, 'Usage: /takekey <player id or SteamID64> <property>', 'error') end
    local ok, err = takeKey(source, target, p)
    notify(source, ok and 'Key taken back.' or ('Not taken: ' .. tostring(err)), ok and 'success' or 'error')
    if ok then notify(type(target) == 'number' and target or sourceOf(target), ('Your key to %s was taken back.'):format(props[p].label), 'error') end
end, { help = 'Takes a key back', params = { { name = 'id' }, { name = 'property' } } })

RegisterCommand('evict', function(source, args)
    local target, p = targetArg(args[1]), args[2]
    if not target or not p or not props[p] then return reply(source, 'Usage: /evict <player id or SteamID64> <property>') end
    local ok, err = evict(p, target, 'evicted by staff')
    reply(source, ok and 'Evicted.' or ('Not evicted: ' .. tostring(err)))
end, { ace = 'orp.admin', help = 'Evicts a resident (admins)', params = { { name = 'id' }, { name = 'property' } } })

local function propertyMenu(source, p, s, r, keyHolder)
    local items = {}
    local sub
    if r then
        sub = r.kind == 'own' and 'Your home' or ('Rent paid until %s%s'):format(os.date('%d-%m %H:%M', r.paidUntil),
            (r.arrears or 0) > 0 and (', %d unpaid'):format(r.arrears) or '')
        items[#items + 1] = { label = 'Give a key', icon = 'K', command = 'givekey {id} ' .. p.id,
            inputs = { { name = 'id', label = 'Player id', type = 'number', min = 1, max = 100000 } } }
        items[#items + 1] = { label = 'Take a key back', icon = 'K', command = 'takekey {id} ' .. p.id,
            inputs = { { name = 'id', label = 'Player id', type = 'number', min = 1, max = 100000 } } }
        if r.kind == 'own' then
            items[#items + 1] = { label = 'Sell to the city', icon = '$', command = 'sellproperty ' .. p.id,
                confirm = ('Sell %s to the city? This cannot be undone.'):format(p.label) }
        else
            items[#items + 1] = { label = 'Move out', icon = 'x', command = 'moveout ' .. p.id,
                confirm = ('End your rent of %s?'):format(p.label) }
        end
    elseif keyHolder then
        sub = 'You have a key'
        items[#items + 1] = { label = 'You have a key to this place', disabled = true }
    else
        sub = status(p, s)
        items[#items + 1] = { label = 'Rent', icon = 'R', right = cur(p.rent), command = 'rent',
            description = ('Every %d h from your bank'):format(Config.RentPeriodHours),
            confirm = ('Rent %s for %s every %d h?'):format(p.label, cur(p.rent), Config.RentPeriodHours) }
        if p.price then
            items[#items + 1] = { label = 'Buy', icon = '$', right = cur(p.price), command = 'buyproperty',
                confirm = ('Buy %s for %s from your bank?'):format(p.label, cur(p.price)) }
        end
    end
    local ok, res = pcall(function() return exports['orp-target']:OpenMenu(source, { title = p.label, subtitle = sub, items = items }) end)
    return ok and res == true
end

local function pressed(source, p)
    local s, id = state(p.id), charId(source)
    local r = id and s.residents['s' .. id]
    if propertyMenu(source, p, s, r, not r and id and hasAccess(id, p.id)) then return end
    local n = native('Notify')
    local function tell(t, kind) if n then n(source, t, { type = kind or 'info' }) else reply(source, t) end end
    if r then
        return tell(r.kind == 'own' and ('%s: your home'):format(p.label)
            or ('%s%s: rent paid until %s'):format(p.label, r.room and (', room ' .. r.room) or '', os.date('%d-%m %H:%M', r.paidUntil)), 'success')
    end
    if hasAccess(id, p.id) then return tell(p.label .. ': you have a key', 'success') end
    tell(('%s: %s, rent %s%s'):format(p.label, status(p, s), cur(p.rent), p.price and (', buy ' .. cur(p.price)) or ''))
    reply(source, '/rent' .. (p.price and ', /buyproperty' or ''))
end

AddEventHandler('interactionPressed', function(player, iid)
    local p = type(iid) == 'string' and props[iid:match('^home_(.+)$') or '']
    if p then pressed(player.source, p) end
end)

AddEventHandler('zoneEnter', function(player, zone)
    local propId = zone:match('^orp_(.+)$')
    local p = propId and props[propId]
    if not p then return end
    local s, id = state(propId), charId(player.source)
    if not native('AddInteraction') and (count(s.residents) == 0 or (p.kind == 'rooms' and count(s.residents) < p.slots)) then
        reply(player.source, ('[ffd200]%s[-]: %s, rent %s%s (/rent%s)'):format(p.label, status(p, s), cur(p.rent),
            p.price and (', buy ' .. cur(p.price)) or '', p.price and ', /buyproperty' or ''))
    end
    if not Config.TrespassAlert or p.kind ~= 'house' or not id or hasAccess(id, propId) then return end
    local k = propId .. id
    if alerted[k] and os.time() - alerted[k] < Config.TrespassCooldownMinutes * 60 then return end
    alerted[k] = os.time()
    for key in pairs(s.residents) do
        notify(sourceOf(key:sub(2)), ('%s is on your property (%s).'):format(GetPlayerName(player.source) or 'Someone', p.label))
    end
end)

AddEventHandler('orp:characterDeleted', function(id)
    for _, p in ipairs(Config.Properties) do
        if state(p.id).residents['s' .. id] then leave(id, p.id, 'character deleted') end
        update(p.id, function(s) s.keys['s' .. id] = nil end)
    end
end)

AddEventHandler('onResourceStart', function(name)
    if name ~= GetCurrentResourceName() then return end
    local houses = 0
    local addI = native('AddInteraction')
    for _, p in ipairs(Config.Properties) do
        props[p.id] = p
        AddZone('orp_' .. p.id, p.shape)
        if p.kind == 'house' then houses = houses + 1 protect(p.id) end
        if addI then
            local b = p.shape
            local pos = p.point or { x = (b.min.x + b.max.x) / 2, y = b.min.y + 13, z = (b.min.z + b.max.z) / 2 }
            addI('home_' .. p.id, { pos = pos, radius = 3, text = 'Press {key}: ' .. p.label })
            local mk = rawget(_G, 'AddMarker') if mk then mk('home_' .. p.id, { pos = { x = (pos).x, y = (pos).y - 0.95, z = (pos).z }, type = 'ring', color = { r = 236, g = 238, b = 241, a = 70 } }) end
        end
    end
    SetTimeout(60000, rentLoop)
    print(('%d properties (%d houses); protection %s'):format(#Config.Properties, houses,
        native('AddProtectedArea') and 'on' or 'waits for Day8 protected areas (day8-core#44)'))
end)

exports('Rent', rent)
exports('Buy', buy)
exports('MoveOut', moveOut)
exports('Sell', sell)
exports('Evict', evict)
exports('GiveKey', giveKey)
exports('TakeKey', takeKey)
exports('HasAccess', hasAccess)
exports('GetHoldings', holdings)
exports('CollectRent', collectRent)
exports('GetProperties', function() return Config.Properties end)
exports('GetResidents', function(propId)
    local list = {}
    for k, r in pairs(state(propId).residents) do list[#list + 1] = { id = k:sub(2), kind = r.kind, room = r.room, paidUntil = r.paidUntil, arrears = r.arrears } end
    return list
end)

local alarmAt = {}

AddEventHandler('protectedAreaDenied', function(player, areaId, action)
    if not Config.BreakInAlarm or type(areaId) ~= 'string' or areaId:sub(1, 4) ~= 'orp_' then return end
    local p = props[areaId:sub(5)]
    if not p then return end
    local s = state(p.id)
    local text = ('Break-in alarm at %s: someone is trying to %s'):format(p.label, action == 'open' and 'open a container' or action)
    for _, o in ipairs(core:GetOnlinePlayers()) do
        local key = 's' .. tostring(o.id)
        if (s.residents[key] or s.keys[key]) and o.source ~= (player and player.source) then core:Notify(o.source, text, 'error') end
    end
    if not Config.BreakInCallsPolice then return end
    local now = os.time()
    if alarmAt[p.id] and now - alarmAt[p.id] < (Config.AlarmCooldownSeconds or 120) then return end
    alarmAt[p.id] = now
    pcall(function() exports['orp-dispatch']:AddCall('police', nil, ('Break-in alarm: %s'):format(p.label), player and player.position or nil, 'alarm') end)
end)

local function blipPos(point, shape)
    if point then return point end
    if not shape then return nil end
    if shape.type == 'sphere' then return shape.center end
    if shape.type == 'box' then
        return { x = (shape.min.x + shape.max.x) / 2, y = (shape.min.y + shape.max.y) / 2, z = (shape.min.z + shape.max.z) / 2 }
    end
    return nil
end

local function blip(id, point, shape, icon, label)
    local add = rawget(_G, 'AddBlip')
    local pos = blipPos(point, shape)
    if not add or Config.Blips == false or not pos then return end
    local ok, err = pcall(add, id, { pos = pos, icon = icon, label = label })
    if not ok then print(('blip %s: %s'):format(id, tostring(err))) end
end

AddEventHandler('onResourceStart', function(name)
    if name ~= GetCurrentResourceName() then return end
    for _, p in ipairs(Config.Properties) do
        local label = p.label .. (p.rent and (' (rent $' .. p.rent .. ')') or '')
        blip('prop_' .. p.id, p.point, p.shape, p.kind == 'house' and 'ui_game_symbol_map_house' or 'ui_game_symbol_map_bed', label)
    end
end)
