local MAX_ITEMS = 60
local lastAsk = {}

local function native(name) return rawget(_G, name) end

local function str(v, max)
    if type(v) ~= 'string' and type(v) ~= 'number' then return nil end
    local s = tostring(v):gsub('%c', ' ')
    if #s > max then s = s:sub(1, max) end
    return s
end

local function num(v)
    local n = tonumber(v)
    if n and n == n and n ~= math.huge and n ~= -math.huge then return n end
    return nil
end

local function cleanInput(i, idx)
    if type(i) ~= 'table' then return nil end
    local name = type(i.name) == 'string' and i.name:match('^[%a_][%w_]*$') and i.name or (idx == 1 and 'value' or ('value' .. idx))
    local t = (i.type == 'number' or i.type == 'select') and i.type or 'text'
    local out = {
        name = name,
        label = str(i.label, 60) or name,
        type = t,
        min = num(i.min),
        max = num(i.max),
        default = str(i.default, 120),
        placeholder = str(i.placeholder, 80),
        maxLength = math.max(1, math.min(200, math.floor(num(i.maxLength) or 80))),
    }
    if t == 'select' then
        out.options = {}
        for _, o in ipairs(type(i.options) == 'table' and i.options or {}) do
            local value = type(o) == 'table' and o.value or o
            local label = type(o) == 'table' and o.label or o
            value = str(value, 60)
            if value and value:match('^[%w_%-%.]+$') then
                out.options[#out.options + 1] = { value = value, label = str(label, 60) or value }
            end
        end
        if #out.options == 0 then return nil end
    end
    return out
end

local function cleanItem(it)
    if type(it) ~= 'table' then return nil end
    local cmd = str(it.command, 300)
    if cmd then cmd = cmd:gsub('^%s*/', '') end
    local out = {
        label = str(it.label, 80) or 'Option',
        description = str(it.description, 200),
        right = str(it.right, 40),
        icon = str(it.icon, 4),
        header = it.header == true or nil,
        disabled = it.disabled == true or nil,
        confirm = it.confirm == true and 'Are you sure?' or str(it.confirm, 120),
        command = cmd,
        item = type(it.item) == 'string' and it.item:match('^[%w_%-%.]+$') and #it.item <= 80 and it.item or nil,
    }
    local list = it.inputs
    if type(it.input) == 'table' then list = { it.input } end
    if type(list) == 'table' then
        out.inputs = {}
        for idx, i in ipairs(list) do
            if idx > 4 then break end
            local c = cleanInput(i, idx)
            if c then out.inputs[#out.inputs + 1] = c end
        end
        if #out.inputs == 0 then out.inputs = nil end
    end
    if not out.header and not out.command then out.disabled = true end
    return out
end

local function allowedCommands(source)
    local list = native('GetCommands')
    if not list then return nil end
    local ok, cmds = pcall(list, source)
    if not ok or type(cmds) ~= 'table' then return nil end
    local set = {}
    for _, c in ipairs(cmds) do if type(c) == 'table' and c.name then set[string.lower(c.name)] = true end end
    return set
end

local function commandAllowed(set, command)
    if not set or not command then return true end
    local name = command:match('^(%S+)')
    return name ~= nil and set[string.lower(name)] == true
end

local function openMenu(source, menu)
    if type(source) ~= 'number' or source <= 0 or type(menu) ~= 'table' or not GetPlayer(source) then return false end
    local allowed = menu.checkCommands ~= false and allowedCommands(source) or nil
    local items = {}
    for _, it in ipairs(type(menu.items) == 'table' and menu.items or {}) do
        if #items >= MAX_ITEMS then break end
        local c = cleanItem(it)
        if c and (c.header or c.disabled or commandAllowed(allowed, c.command)) then items[#items + 1] = c end
    end
    TriggerClientEvent('orp-target:menu', source, {
        title = str(menu.title, 60) or 'Menu',
        subtitle = str(menu.subtitle, 120),
        items = items,
    })
    return true
end

local function core()
    local ok, c = pcall(function() return exports['orp-core'] end)
    return ok and c or nil
end

local function call(res, fn, ...)
    local args, n = { ... }, select('#', ...)
    -- one proxy for the call: Day8 drops only the proxy the function came from, any other is passed on as an argument
    local ok, r = pcall(function() local e = exports[res] return e[fn](e, table.unpack(args, 1, n)) end)
    if ok then return r end
    return nil
end

local function dist(a, b)
    if not a or not b then return math.huge end
    local dx, dy, dz = a.x - b.x, a.y - b.y, a.z - b.z
    return math.sqrt(dx * dx + dy * dy + dz * dz)
end

local function jobMatches(opt, job)
    if opt.job == nil then return true end
    if not job then return false end
    if type(opt.job) == 'string' then return opt.job == job end
    if type(opt.job) == 'table' then
        for _, j in ipairs(opt.job) do if j == job then return true end end
    end
    return false
end

local function subst(command, target)
    return (command:gsub('{target}', tostring(target)))
end

local function build(options, ctx)
    local items = {}
    for _, o in ipairs(options or {}) do
        local ok = type(o) == 'table' and type(o.command) == 'string' and jobMatches(o, ctx.job)
        if ok and o.onDuty and not ctx.onDuty then ok = false end
        if ok and o.downed ~= nil and ctx.downed ~= nil and o.downed ~= ctx.downed then ok = false end
        if ok and o.cuffed ~= nil and ctx.cuffed ~= nil and o.cuffed ~= ctx.cuffed then ok = false end
        if ok then
            items[#items + 1] = {
                label = o.label, description = o.description, icon = o.icon, confirm = o.confirm,
                inputs = o.inputs, command = ctx.target and subst(o.command, ctx.target) or o.command,
            }
        end
    end
    return items
end

local function percent(a, b)
    a, b = tonumber(a), tonumber(b)
    if not a or not b or b <= 0 then return nil end
    return math.floor(a / b * 100 + 0.5)
end

RegisterNetEvent('orp-target:entity', function(hit)
    local source = source
    if type(hit) ~= 'table' or type(hit.entityId) ~= 'number' then return end
    local now = GetGameTimer()
    if lastAsk[source] and now - lastAsk[source] < 400 then return end
    lastAsk[source] = now
    local me = GetPlayer(source)
    if not me then return end

    local c = core()
    local job = c and call('orp-core', 'GetJob', source) or nil
    local ctx = { job = job and job.name or nil, onDuty = c and call('orp-core', 'IsOnDuty', source) == true or false }
    local title, subtitle, items = 'Target', nil, {}

    if hit.entityType == 'player' then
        local target
        for _, pid in ipairs(GetPlayers()) do
            local p = GetPlayer(pid)
            if p and p.entityId == hit.entityId then target = p break end
        end
        if not target or target.source == source then return end
        if dist(me.position, target.position) > (tonumber(Config.PlayerReach) or 4.0) + 0.5 then return end
        ctx.target = target.source
        local downed = native('IsPlayerDowned')
        if downed then local ok, d = pcall(downed, target.source) if ok then ctx.downed = d == true end end
        local cuffed = call('orp-police', 'IsCuffed', target.source)
        if cuffed ~= nil then ctx.cuffed = cuffed == true end
        title = 'Person'
        subtitle = ('ID %d%s%s'):format(target.source, ctx.downed and ', downed' or '', ctx.cuffed and ', cuffed' or '')
        items = build(Config.PlayerOptions, ctx)
    elseif hit.entityType == 'vehicle' then
        local getV = native('GetVehicle')
        local v = getV and getV(hit.entityId) or nil
        if v and v.position and dist(me.position, v.position) > (tonumber(Config.VehicleReach) or 6.0) + 1.0 then return end
        title = v and v.plate and v.plate ~= '' and ('Vehicle ' .. v.plate) or 'Vehicle'
        if v then
            local parts = {}
            local f, h = percent(v.fuel, v.maxFuel), percent(v.health, v.maxHealth)
            if f then parts[#parts + 1] = ('fuel %d%%'):format(f) end
            if h then parts[#parts + 1] = ('condition %d%%'):format(h) end
            if v.locked ~= nil then parts[#parts + 1] = v.locked and 'locked' or 'unlocked' end
            subtitle = #parts > 0 and table.concat(parts, ', ') or nil
        end
        items = build(Config.VehicleOptions, ctx)
    else
        return
    end

    local allowed = allowedCommands(source)
    local out = {}
    for _, it in ipairs(items) do
        local cl = cleanItem(it)
        if cl and commandAllowed(allowed, cl.command) then out[#out + 1] = cl end
    end
    TriggerClientEvent('orp-target:entityMenu', source, hit.entityId, title, subtitle, out)
end)

-- Look-at targets that other resources registered in each player's game, kept here so they can be given back after
-- an ensure of this resource (the client side forgets them). On disk only across that restart, per source and account.
local kept = {}
local MAX_KEPT = 200
local function account(src) return tostring(GetPlayerSteamId(src) or GetPlayerName(src)) end

RegisterNetEvent('orp-target:keep', function(kind, key, opt)
    local source = source
    if (kind ~= 'block' and kind ~= 'entityType') or type(key) ~= 'string' or #key > 120 or type(opt) ~= 'table' then return end
    local id = str(opt.id, 120)
    if not id then return end
    local list = kept[source] or {}
    kept[source] = list
    local slot = kind .. '|' .. key .. '|' .. id
    if not list[slot] and list.n and list.n >= MAX_KEPT then return end
    if not list[slot] then list.n = (list.n or 0) + 1 end
    list[slot] = { kind = kind, key = key, opt = {
        id = id, label = str(opt.label, 80), icon = str(opt.icon, 40), description = str(opt.description, 200),
        distance = num(opt.distance), event = str(opt.event, 120), serverEvent = str(opt.serverEvent, 120) } }
end)

RegisterNetEvent('orp-target:forget', function(id)
    local list = kept[source]
    if not list or type(id) ~= 'string' then return end
    for slot, t in pairs(list) do
        if slot ~= 'n' and t.opt.id == id then list[slot] = nil list.n = list.n - 1 end
    end
end)

local function keptList(src)
    local out = {}
    for slot, t in pairs(kept[src] or {}) do if slot ~= 'n' then out[#out + 1] = t end end
    return out
end

RegisterNetEvent('orp-target:restore', function()
    local source = source
    TriggerClientEvent('orp-target:restore', source, keptList(source))
end)

AddEventHandler('playerDropped', function(player)
    if player and player.source then lastAsk[player.source], kept[player.source] = nil, nil end
end)

AddEventHandler('onResourceStop', function(name)
    if name == GetCurrentResourceName() then
        for src in pairs(kept) do SetResourceKvp('kept:' .. src, { account = account(src), list = keptList(src) }) end
        return
    end
    -- the players' games drop the targets of a stopped resource too (ids start with its name)
    local prefix = name .. ':'
    for _, list in pairs(kept) do
        for slot, t in pairs(list) do
            if slot ~= 'n' and t.opt.id:sub(1, #prefix) == prefix then list[slot] = nil list.n = list.n - 1 end
        end
    end
end)

AddEventHandler('onResourceStart', function(name, restarted)
    if name ~= GetCurrentResourceName() then return end
    for _, key in ipairs(GetResourceKvpKeys('kept:') or {}) do
        local src, s = tonumber(key:sub(6)), GetResourceKvp(key)
        DeleteResourceKvp(key)
        if restarted and src and GetPlayer(src) and type(s) == 'table' and s.account == account(src) and type(s.list) == 'table' then
            local list = { n = 0 }
            for _, t in ipairs(s.list) do
                if type(t) == 'table' and type(t.kind) == 'string' and type(t.key) == 'string' and type(t.opt) == 'table' and type(t.opt.id) == 'string' then
                    list[t.kind .. '|' .. t.key .. '|' .. t.opt.id] = t
                    list.n = list.n + 1
                end
            end
            kept[src] = list
            -- the client asks too once it runs; whichever comes second just replaces by id
            TriggerClientEvent('orp-target:restore', src, s.list)
        end
    end
end)

exports('OpenMenu', openMenu)
exports('IsReady', function() return true end)
exports('CloseMenu', function(source)
    if type(source) ~= 'number' or source <= 0 then return false end
    TriggerClientEvent('orp-target:closeMenu', source)
    return true
end)
