local core = exports['orp-core']
local panels, used, viewers = {}, {}, {}
local props = {}
-- the wire tool: who holds it (their game says so, believed while they own one), and the block a panel was opened from
local holding, focused, nearSent = {}, {}, {}

local function native(name) return rawget(_G, name) end
local function log(message) TriggerEvent('orp:log', 'power', message, {}) end
local function cur(n) return '$' .. tostring(math.floor(n)) end

local function notify(source, text, kind)
    if type(source) == 'number' and source > 0 then core:Notify(source, text, kind) end
end

local function charId(player)
    if type(player) == 'string' then return (player:match('^%d+$') or player:match('^%d+#%d+$')) and player or nil end
    if type(player) ~= 'number' or player <= 0 then return nil end
    local byChar = rawget(_G, 'GetPlayerCharacterId')
    if byChar then return byChar(player) end
    local s = GetPlayerSteamId(player)
    return s and (s:gsub('^Steam_', '')) or nil
end

local function isStaff(player)
    return type(player) == 'number' and player > 0 and (IsPlayerAceAllowed(player, 'orp.staff') or IsPlayerAceAllowed(player, 'orp.admin'))
end

local function keyOf(p) return ('%d_%d_%d'):format(math.floor(p.x), math.floor(p.y), math.floor(p.z)) end

local function posOf(key)
    local x, y, z = key:match('^(-?%d+)_(-?%d+)_(-?%d+)$')
    if not x then return nil end
    return { x = tonumber(x), y = tonumber(y), z = tonumber(z) }
end

local function dist(a, b)
    local dx, dy, dz = a.x - b.x, a.y - b.y, a.z - b.z
    return math.sqrt(dx * dx + dy * dy + dz * dz)
end

local function inBox(shape, p)
    return shape and shape.min and p.x >= shape.min.x and p.x <= shape.max.x and p.y >= shape.min.y and p.y <= shape.max.y
        and p.z >= shape.min.z and p.z <= shape.max.z
end

local function housing()
    local ok, list = pcall(function() return exports['orp-housing']:GetProperties() end)
    return ok and type(list) == 'table' and list or nil
end

local function propertyAt(p)
    for _, pr in ipairs(props) do if inBox(pr.shape, p) then return pr end end
    return nil
end

local function blockName(p)
    local get = native('GetBlock')
    local b = get and get(p.x, p.y, p.z)
    return b and b.name or nil
end

local function isPanelBlock(name)
    if not name then return false end
    for _, n in ipairs(Config.PanelBlocks) do if n:lower() == name:lower() then return true end end
    return false
end

local function pretty(name)
    if not name then return nil end
    local s = name:gsub('_player$', ''):gsub('(%l)(%u)', '%1 %2'):gsub('(%a)(%d)', '%1 %2'):gsub('_', ' ')
    return s:sub(1, 1):upper() .. s:sub(2)
end

local function save(key)
    local p = panels[key]
    if p then SetResourceKvp('panel:' .. key, p) else DeleteResourceKvp('panel:' .. key) end
end

local function circuitName(key, c) return key .. ':' .. c.id end

local function posList(keys)
    local list = {}
    for _, k in ipairs(keys or {}) do list[#list + 1] = posOf(k) end
    return list
end

local function apply(key, c, withState)
    local p = panels[key]
    local set = native('SetPowerCircuit')
    if not p or not set then return false end
    local opts = { feed = p.pos, lamps = posList(c.lamps), switches = posList(c.switches), timer = c.timer }
    if withState then opts.on = c.on ~= false end
    return set(circuitName(key, c), opts)
end

local function index()
    used = {}
    for key, p in pairs(panels) do
        for _, c in ipairs(p.circuits) do
            for _, k in ipairs(c.lamps) do used[k] = { panel = key, circuit = c.id, role = 'lamp' } end
            for _, k in ipairs(c.switches) do used[k] = { panel = key, circuit = c.id, role = 'switch' } end
        end
    end
end

local function findCircuit(p, id)
    for i, c in ipairs(p.circuits) do if c.id == id then return c, i end end
    return nil
end

local function removeFrom(list, k)
    for i, v in ipairs(list) do if v == k then table.remove(list, i) return true end end
    return false
end

-- A panel whose relay was picked up or moved can never be opened again, so it must not keep its lamps and switches.
local function gone(panelKey)
    local p = panels[panelKey]
    return p == nil or GetPowerNode(p.pos) == nil
end

local function release(panelKey, k)
    local p = panels[panelKey]
    for _, c in ipairs(p and p.circuits or {}) do
        if removeFrom(c.lamps, k) or removeFrom(c.switches, k) then
            local rm = native('RemovePowerCircuit')
            if rm then rm(circuitName(panelKey, c)) end
            apply(panelKey, c, true)
        end
    end
    if p then save(panelKey) end
    used[k] = nil
end

local function canEdit(player, pos, panel)
    if isStaff(player) then return true end
    local id = charId(player)
    if not id then return false end
    local pr = propertyAt(pos)
    if pr then
        local ok, has = pcall(function() return exports['orp-housing']:HasAccess(id, pr.id) end)
        return ok and has == true
    end
    return panel == nil or panel.owner == nil or panel.owner == id
end

local function setWires(p)
    local set = native('SetPowerWiresVisible')
    if set then set(p.pos, not p.hideWires) end
end

local meterOf

local function payload(player, key)
    local p = panels[key]
    local pos = p and p.pos or posOf(key)
    local node = GetPowerNode(pos)
    local out = {
        key = key, pos = pos, name = p and p.name or 'Electrical panel', hideWires = p and p.hideWires or false,
        canEdit = canEdit(player, pos, p), live = node and node.live or false, circuits = {}, nearby = {},
        limits = { circuits = Config.MaxCircuits, perCircuit = Config.MaxPerCircuit, radius = Config.Radius },
    }
    local isOn = native('IsPowerCircuitOn')
    for _, c in ipairs(p and p.circuits or {}) do
        local on = isOn and isOn(circuitName(key, c))
        if on == nil then on = c.on ~= false end
        out.circuits[#out.circuits + 1] = { id = c.id, name = c.name, on = on, timer = c.timer, lamps = #c.lamps, switches = #c.switches }
    end
    for _, n in ipairs(GetPowerNodesNear(pos, Config.Radius)) do
        local k = keyOf(n)
        local name = blockName(n)
        if k ~= key and n.kind ~= 'source' and n.kind ~= 'battery' and not isPanelBlock(name) and not panels[k] then
            local u = used[k]
            if u and u.panel ~= key and gone(u.panel) then u = nil end
            out.nearby[#out.nearby + 1] = {
                key = k, x = n.x, y = n.y, z = n.z, kind = n.kind == 'switch' and 'switch' or 'lamp',
                label = pretty(name) or (n.kind == 'switch' and 'Switch' or 'Device'), watts = n.demandWatts, powered = n.powered, on = n.on,
                distance = math.floor(n.distance * 10 + 0.5) / 10,
                circuit = u and u.panel == key and u.circuit or nil, role = u and u.panel == key and u.role or nil,
                elsewhere = u ~= nil and u.panel ~= key,
            }
        end
    end
    out.meter = meterOf(pos)
    return out
end

-- An update, not an open: the player may have closed the panel while it was on its way.
local function update(source, key)
    local out = payload(source, key)
    out.refresh = true
    out.focus = focused[source]
    TriggerClientEvent('orp-power:show', source, out)
end

local function refresh(key)
    for source, k in pairs(viewers) do
        if k == key then update(source, key) end
    end
end

local function ensurePanel(player, key)
    local p = panels[key]
    if p then return p end
    p = { pos = posOf(key), owner = charId(player), name = 'Electrical panel', hideWires = Config.HideWires == true, circuits = {}, next = 1 }
    panels[key] = p
    if p.hideWires then setWires(p) end
    return p
end

local function cleanName(s, fallback)
    s = tostring(s or ''):gsub('[%c<>]', ''):gsub('^%s+', ''):gsub('%s+$', '')
    if #s == 0 then return fallback end
    return s:sub(1, 28)
end

local function validTime(t)
    if type(t) ~= 'string' then return false end
    t = t:lower()
    if t == 'dusk' or t == 'dawn' then return true end
    local h, m = t:match('^(%d%d?):(%d%d)$')
    return h ~= nil and tonumber(h) < 24 and tonumber(m) < 60
end

local function act(player, key, action, data)
    data = type(data) == 'table' and data or {}
    local pos = type(key) == 'string' and posOf(key) or nil
    if not pos or not GetPowerNode(pos) then return false, 'no panel there' end
    if not canEdit(player, pos, panels[key]) then return false, 'this panel is not yours' end
    local p = ensurePanel(player, key)

    if action == 'rename' then
        p.name = cleanName(data.name, 'Electrical panel')
    elseif action == 'wires' then
        p.hideWires = data.hidden == true
        setWires(p)
    elseif action == 'newCircuit' then
        if #p.circuits >= Config.MaxCircuits then return false, ('at most %d circuits on one panel'):format(Config.MaxCircuits) end
        local c = { id = 'c' .. p.next, name = cleanName(data.name, 'Circuit ' .. p.next), lamps = {}, switches = {}, on = true }
        p.next = p.next + 1
        p.circuits[#p.circuits + 1] = c
        apply(key, c, true)
    else
        local c, at = findCircuit(p, data.id)
        -- the page's node key is read as a position, so "03_60_0" is the same block as "3_60_0"
        local node = type(data.node) == 'string' and posOf(data.node) or nil
        local nodeKey = node and keyOf(node)
        if action == 'unassign' then
            local u = nodeKey and used[nodeKey]
            if not u or u.panel ~= key then return false, 'not on this panel' end
            c = findCircuit(p, u.circuit)
            if not c then return false, 'unknown circuit' end
            removeFrom(c.lamps, nodeKey)
            removeFrom(c.switches, nodeKey)
            used[nodeKey] = nil
            apply(key, c)
        elseif not c then
            return false, 'unknown circuit'
        elseif action == 'renameCircuit' then
            c.name = cleanName(data.name, c.name)
        elseif action == 'deleteCircuit' then
            local rm = native('RemovePowerCircuit')
            if rm then rm(circuitName(key, c)) end
            table.remove(p.circuits, at)
            index()
        elseif action == 'toggle' then
            local isOn, setOn = native('IsPowerCircuitOn'), native('SetPowerCircuitOn')
            if not isOn or not setOn then return false, 'this server has no power circuits' end
            c.on = not (isOn(circuitName(key, c)) == true)
            setOn(circuitName(key, c), c.on)
        elseif action == 'timer' then
            if data.on == nil and data.off == nil then
                c.timer = nil
            elseif validTime(data.on) and validTime(data.off) then
                c.timer = { on = data.on:lower(), off = data.off:lower() }
            else
                return false, "a time is 'dusk', 'dawn' or like 18:30"
            end
            apply(key, c)
        elseif action == 'assign' then
            local n = node and GetPowerNode(node)
            if not n or nodeKey == key then return false, 'no power block there' end
            if n.kind == 'source' or n.kind == 'battery' then return false, 'only lamps, devices and switches go on a circuit' end
            if dist(node, pos) > Config.Radius + 0.5 then return false, ('too far from the panel (at most %d m)'):format(Config.Radius) end
            if isPanelBlock(blockName(node)) or panels[nodeKey] then return false, 'a panel cannot be on a circuit' end
            local pr = propertyAt(node)
            if pr and not canEdit(player, node, nil) then return false, ('that is in %s, which is not yours'):format(pr.label or pr.id) end
            local u = used[nodeKey]
            if u and u.panel ~= key then
                if not gone(u.panel) then return false, 'already on another panel' end
                release(u.panel, nodeKey)
                u = nil
            end
            if #c.lamps + #c.switches >= Config.MaxPerCircuit then return false, ('at most %d on one circuit'):format(Config.MaxPerCircuit) end
            local role = n.kind == 'switch' and 'switch' or 'lamp'
            if u then
                local old = findCircuit(p, u.circuit)
                if old then
                    removeFrom(old.lamps, nodeKey)
                    removeFrom(old.switches, nodeKey)
                    if old ~= c then apply(key, old) end
                end
            end
            local list = role == 'switch' and c.switches or c.lamps
            list[#list + 1] = nodeKey
            used[nodeKey] = { panel = key, circuit = c.id, role = role }
            apply(key, c)
        else
            return false, 'unknown action'
        end
    end

    if #p.circuits == 0 and not p.hideWires and p.name == 'Electrical panel' then
        panels[key] = nil
    end
    save(key)
    refresh(key)
    return true
end

local function text(key, ...)
    local t = type(Config.Text) == 'table' and Config.Text[key] or nil
    if type(t) ~= 'string' then return key end
    if select('#', ...) > 0 then return t:format(...) end
    return t
end

-- The wire tool opens the electrical settings. Its game tells what a player holds; the server believes it while the
-- player owns a wire tool (GetItemCount), so a changed game can at most open a panel with the tool in the bag.
local function toolNeeded(player)
    if not Config.Tool then return false end
    if Config.StaffWithoutTool ~= false and isStaff(player) then return false end
    return true
end

local function hasTool(player) return not toolNeeded(player) or holding[player] == true end

-- The power blocks of the world around a player holding the tool: the target menu offers the panel on them.
local function sendNear(player)
    local who = GetPlayer(player)
    local at = who and who.position
    if not at then return end
    local keys = {}
    for _, n in ipairs(GetPowerNodesNear(at, math.min(256, tonumber(Config.ToolReach) or 24))) do
        if not n.resource then keys[#keys + 1] = keyOf(n) end
    end
    nearSent[player] = os.time()
    TriggerClientEvent('orp-power:near', player, keys)
end

RegisterNetEvent('orp-power:holding', function(on)
    local source = source
    if on ~= true or not Config.Tool then
        holding[source] = nil
        return
    end
    local count = native('GetItemCount')
    if not count then
        holding[source] = true
        sendNear(source)
        return
    end
    local ok = pcall(count, source, Config.Tool, function(n)
        if (tonumber(n) or 0) > 0 and GetPlayer(source) then
            holding[source] = true
            sendNear(source)
        end
    end)
    if not ok then holding[source] = nil end
end)

-- walked on with the tool in the hand
RegisterNetEvent('orp-power:nearAgain', function()
    local source = source
    if holding[source] and (nearSent[source] or 0) + 2 <= os.time() then sendNear(source) end
end)

-- The panel a lamp or switch is on; else the nearest panel, or relay that can become one.
local function panelFor(key, pos)
    local u = used[key]
    if u and not gone(u.panel) then return u.panel end
    for _, n in ipairs(GetPowerNodesNear(pos, Config.Radius)) do
        local k = keyOf(n)
        if k ~= key and ((panels[k] and not gone(k)) or isPanelBlock(blockName(n)) or (n.resource and n.kind == 'relay')) then return k end
    end
    return nil
end

local function open(player, pos)
    if type(pos) ~= 'table' or type(pos.x) ~= 'number' or type(pos.y) ~= 'number' or type(pos.z) ~= 'number' then return false, 'no panel there' end
    if type(player) == 'number' and player > 0 and not hasTool(player) then return false, text('NeedTool') end
    local key = keyOf(pos)
    pos = posOf(key)
    local aimed, focus = pos, nil
    local node = GetPowerNode(pos)
    if not node then return false, 'that is not a power block' end
    if not panels[key] and not isPanelBlock(blockName(pos)) and not (node.resource and node.kind == 'relay') then
        -- a lamp, a switch or another power block: the panel it belongs to
        local at = panelFor(key, pos)
        if not at then return false, text('NoPanel') end
        focus, key = key, at
    end
    if type(player) == 'number' and player > 0 then
        local who = GetPlayer(player)
        local at = who and who.position
        if not at or dist(at, aimed) > 8 then return false, 'too far away' end
        viewers[player] = key
        focused[player] = focus
        local out = payload(player, key)
        out.focus = focus
        TriggerClientEvent('orp-power:show', player, out)
    end
    return true, key
end

-- The game's own settings windows of power blocks (timer relays, sensors): only with the wire tool in the hand.
local toolWindow = {}
for _, b in ipairs(Config.ToolWindows or {}) do toolWindow[string.lower(tostring(b))] = true end

AddEventHandler('blockActivated', function(player, block)
    if not Config.Tool or type(block) ~= 'table' or block.action ~= 'use' or block.allowed == false then return end
    if not toolWindow[string.lower(tostring(block.name or ''))] then return end
    local src = type(player) == 'table' and player.source or player
    if hasTool(src) then return end
    notify(src, text('NeedToolWindow', pretty(block.name) or 'device'), 'info')
    return true
end)

RegisterNetEvent('orp-power:open', function(pos)
    local source = source
    local ok, err = open(source, pos)
    if not ok then notify(source, err, 'error') end
end)

RegisterNetEvent('orp-power:action', function(key, action, data)
    local source = source
    if viewers[source] ~= key then return end
    local ok, err = act(source, key, action, data)
    if not ok then
        notify(source, err, 'error')
        update(source, key)
    end
end)

RegisterNetEvent('orp-power:close', function()
    local source = source
    viewers[source] = nil
    focused[source] = nil
end)

AddEventHandler('playerDropped', function(player)
    local src = type(player) == 'table' and player.source or nil
    if src then viewers[src], focused[src], holding[src], nearSent[src] = nil, nil, nil, nil end
end)

local meters = {}

local function meterState(id) return GetResourceKvp('meter:' .. id) or { kwh = 0, arrears = 0, cut = false, nextBill = os.time() + Config.BillPeriodHours * 3600 } end

local function nodesIn(pr)
    local s = pr.shape
    local c = { x = (s.min.x + s.max.x) / 2, y = (s.min.y + s.max.y) / 2, z = (s.min.z + s.max.z) / 2 }
    local list = {}
    for _, n in ipairs(GetPowerNodesNear(c, math.min(256, dist(s.min, s.max) / 2 + 1))) do
        if inBox(s, n) then list[#list + 1] = n end
    end
    return list
end

-- Whether a consumer is switched on now (GetPowerNode's enabled); without that native every consumer counts as on.
local function consumerOn(n)
    local get = native('GetPowerNode')
    if not get then return true end
    local ok, node = pcall(get, { x = n.x, y = n.y, z = n.z })
    if not ok or type(node) ~= 'table' then return true end
    return node.enabled ~= false
end

-- orp-electrician holds a property off (City Power disconnected it or shut its service off): what the bill switched
-- off stays off then, and City Power switches it on again when it reconnects the property.
local function heldByCityPower(pr)
    local ok, off = pcall(function() return exports['orp-electrician']:IsPropertyOff(pr.id) end)
    return ok and off == true
end

-- An unpaid bill switches off the consumers of the property that are on, and remembers which (s.cutNodes). Paying
-- switches on only those: a device an electrician or another resource switched off stays off. A cut is applied again
-- every round (devices placed since, a restart), which adds what is on by then. A cut saved by an older orp-power has
-- no list: there every consumer is the bill's, as it was then. s is the meter state: the caller saves it. Returns
-- whether the list changed, and for a reconnect whether City Power keeps the power off.
local function setCut(pr, cut, s)
    local list = s.cutNodes
    if cut then
        local known, changed = {}, false
        for _, k in ipairs(list or {}) do known[k] = true end
        for _, n in ipairs(nodesIn(pr)) do
            if n.kind == 'consumer' and (not list or consumerOn(n)) then
                SetConsumerEnabled({ x = n.x, y = n.y, z = n.z }, false)
                local k = keyOf(n)
                if list and not known[k] then known[k] = true list[#list + 1] = k changed = true end
            end
        end
        return changed, false
    end
    s.cutNodes = nil
    local held = heldByCityPower(pr)
    if not held and list then
        for _, k in ipairs(list) do
            local p = posOf(k)
            if p then SetConsumerEnabled(p, true) end
        end
    elseif not held then
        for _, n in ipairs(nodesIn(pr)) do
            if n.kind == 'consumer' then SetConsumerEnabled({ x = n.x, y = n.y, z = n.z }, true) end
        end
    end
    return list ~= nil, held
end

-- The cut again (a restart, devices placed since): saved when it switched off something new.
local function holdCut(pr, s)
    if s.cut and setCut(pr, true, s) then SetResourceKvp('meter:' .. pr.id, s) end
end

local function cost(kwh) return math.ceil(math.max(0, kwh - Config.FreeKwh) * Config.PricePerKwh) end

local function payer(pr)
    local ok, list = pcall(function() return exports['orp-housing']:GetResidents(pr.id) end)
    if not ok or type(list) ~= 'table' or #list == 0 then return nil end
    table.sort(list, function(a, b) return tostring(a.id) < tostring(b.id) end)
    return list[1].id
end

local function sourceOf(id)
    for _, p in ipairs(core:GetOnlinePlayers()) do if p.id == id then return p.source end end
    return nil
end

local function read(pr)
    local kwh = meters[pr.id] and GetEnergyUsed('prop_' .. pr.id) or 0
    if kwh and kwh > 0 then
        ResetPowerMeter('prop_' .. pr.id)
        UpdateResourceKvp('meter:' .. pr.id, function(s)
            s = s or meterState(pr.id)
            s.kwh = (s.kwh or 0) + kwh
            return s
        end)
    end
    return meterState(pr.id)
end

-- manual: the player pays what is open (/powerbill); not having the money then is no missed bill
local function bill(pr, now, manual)
    local s = read(pr)
    local who = payer(pr)
    local amount = cost(s.kwh)
    local result = 'none'
    if not who then
        s.kwh, s.arrears = 0, 0
    elseif amount <= 0 then
        s.kwh, s.arrears = 0, 0
    else
        local reason = 'Electricity ' .. pr.label
        local ok = core:RemoveMoney(who, 'bank', amount, reason)
        if ok then
            if Config.Society then core:AddSocietyMoney(Config.Society, amount, reason) end
            s.kwh, s.arrears = 0, 0
            result = 'paid'
            notify(sourceOf(who), ('Electricity bill paid: %s for %s'):format(cur(amount), pr.label), 'info')
        elseif manual then
            return 'unpaid', amount
        else
            s.arrears = (s.arrears or 0) + 1
            result = 'unpaid'
            notify(sourceOf(who), ('Electricity bill of %s for %s could not be paid (%d of %d)'):format(cur(amount), pr.label, s.arrears, Config.MaxArrears), 'error')
        end
        log(('bill %s %s %s %s'):format(pr.id, who, cur(amount), result))
    end
    local cut = who ~= nil and (s.arrears or 0) >= Config.MaxArrears
    local held, reconnected = false, false
    if cut ~= (s.cut == true) then
        s.cut = cut
        reconnected = not cut
        if cut then s.cutNodes = {} end        -- a new cut: only what is on now is the bill's to switch on again
        local _, keptOff = setCut(pr, cut, s)
        held = keptOff == true
        log(('%s %s%s'):format(cut and 'cut off' or 'reconnected', pr.id, held and ' (City Power keeps it off)' or ''))
        notify(sourceOf(who), cut and ('The power of %s is cut off. /powerbill pays what is open.'):format(pr.label)
            or held and ('The bills of %s are paid; City Power still has its power off.'):format(pr.label)
            or ('The power of %s is back on.'):format(pr.label), cut and 'error' or 'success')
    end
    s.nextBill = (now or os.time()) + Config.BillPeriodHours * 3600
    SetResourceKvp('meter:' .. pr.id, s)
    -- after the save, so ReadMeter no longer says cut: orp-electrician switches on now what City Power connected
    -- during the cut (it held that back while the bill was open)
    if reconnected then TriggerEvent('orp-power:reconnected', pr.id) end
    return result, amount, held
end

local function payOpen(player)
    local id = charId(player)
    if not id then return false, 'unknown player' end
    local done, held = 0, 0
    for _, pr in ipairs(props) do
        if payer(pr) == id then
            local s = read(pr)
            if (s.arrears or 0) > 0 or s.cut then
                local result, _, keptOff = bill(pr, nil, true)
                if result == 'unpaid' then return false, 'not enough money in the bank' end
                done = done + 1
                if keptOff then held = held + 1 end
            end
        end
    end
    if done == 0 then return false, 'nothing open' end
    return true, done, held
end

meterOf = function(pos)
    local pr = Config.Meters and propertyAt(pos) or nil
    if not pr or not meters[pr.id] then return nil end
    local s = meterState(pr.id)
    local pending = (s.kwh or 0) + (GetEnergyUsed('prop_' .. pr.id) or 0)
    return {
        property = pr.label, watts = GetMeterWatts('prop_' .. pr.id) or 0, kwh = math.floor(pending * 100 + 0.5) / 100,
        cost = cost(pending), price = Config.PricePerKwh, arrears = s.arrears or 0, maxArrears = Config.MaxArrears, cut = s.cut == true,
        day = math.floor((GetEnergyUsed('prop_' .. pr.id, 'day') or 0) * 100 + 0.5) / 100,
    }
end

local function storeStates()
    local isOn = native('IsPowerCircuitOn')
    if not isOn then return end
    for key, p in pairs(panels) do
        local changed = false
        for _, c in ipairs(p.circuits) do
            local on = isOn(circuitName(key, c))
            if on ~= nil and on ~= (c.on ~= false) then c.on = on changed = true end
        end
        if changed then save(key) end
    end
end

local function loop()
    local okLoop, err = pcall(function()
        storeStates()
        local now = os.time()
        for _, pr in ipairs(props) do
            if meters[pr.id] then
                local s = read(pr)
                holdCut(pr, s)
                if now >= (s.nextBill or 0) then bill(pr, now) end
            end
        end
    end)
    if not okLoop then print('orp-power loop: ' .. tostring(err)) end
    SetTimeout(Config.SaveMinutes * 60000, loop)
end

local function start()
    if not native('SetPowerCircuit') or not native('GetBlock') then
        print('orp-power needs Day8Core 0.7.138 or newer: no circuits on this server')
        return
    end
    for _, k in ipairs(GetResourceKvpKeys('panel:')) do
        local key = k:sub(7)
        local p = GetResourceKvp(k)
        if type(p) == 'table' and type(p.pos) == 'table' and type(p.circuits) == 'table' then
            for _, c in ipairs(p.circuits) do c.lamps, c.switches = c.lamps or {}, c.switches or {} end
            panels[key] = p
        end
    end
    index()
    local count = 0
    for key, p in pairs(panels) do
        if p.hideWires then setWires(p) end
        for _, c in ipairs(p.circuits) do apply(key, c, true) count = count + 1 end
    end
    props = {}
    if Config.Meters then
        for _, pr in ipairs(housing() or {}) do
            if pr.shape and pr.shape.min and pr.shape.max then
                props[#props + 1] = pr
                meters[pr.id] = CreatePowerMeter('prop_' .. pr.id, { min = pr.shape.min, max = pr.shape.max }) == true
                holdCut(pr, meterState(pr.id))
            end
        end
    end
    print(('orp-power: %d circuit(s) on %d panel(s), %d metered propert%s'):format(count, (function() local n = 0 for _ in pairs(panels) do n = n + 1 end return n end)(), #props, #props == 1 and 'y' or 'ies'))
    SetTimeout(Config.SaveMinutes * 60000, loop)
end

AddEventHandler('onResourceStart', function(name)
    if name == GetCurrentResourceName() then start() end
end)

AddEventHandler('onResourceStop', function(name)
    if name ~= GetCurrentResourceName() then return end
    pcall(storeStates)
    -- The meters go with the resource: book what they counted since the last round, or a restart forgets it.
    for _, pr in ipairs(props) do
        if meters[pr.id] then pcall(read, pr) end
    end
end)

RegisterCommand('powerbill', function(source)
    local ok, r, held = payOpen(source)
    local text = not ok and ('Electricity: ' .. tostring(r))
        or (held or 0) > 0 and 'Electricity paid. City Power still has the power off; ask an electrician.'
        or 'Electricity paid, the power is back on.'
    notify(source, text, ok and 'success' or 'error')
end, false)

exports('Open', open)
exports('Action', act)
exports('GetPanel', function(key) return panels[key] end)
exports('GetPayload', function(player, key) return payload(player, key) end)
exports('ReadMeter', function(propId)
    for _, pr in ipairs(props) do if pr.id == propId then return read(pr) end end
    return nil
end)
exports('Bill', function(propId)
    for _, pr in ipairs(props) do if pr.id == propId then return bill(pr) end end
    return nil
end)
exports('PayOpen', payOpen)
exports('AddUsage', function(propId, kwh)
    if type(kwh) ~= 'number' then return nil end
    for _, pr in ipairs(props) do
        if pr.id == propId then
            return UpdateResourceKvp('meter:' .. pr.id, function(s)
                s = s or meterState(pr.id)
                s.kwh = math.max(0, (s.kwh or 0) + kwh)
                return s
            end)
        end
    end
    return nil
end)
