-- A Day8 server in Lua, for tests that play several ORP resources together: the real server files of each resource
-- run in a sandbox of their own, with the natives, events, exports and storage they meet on a server. What players do
-- and what their game and their pages answer is done by the test (W.join, W.send, W.press, W.choose, W.moveTo,
-- W.down ...).
--
-- How Day8 itself behaves here (Day8Core 0.7.214):
-- - TriggerEvent runs at once, in every running resource in start order; tables are copied, functions dropped.
-- - exports['res'] makes a new proxy each time: exports['res']:Fn(x) passes that proxy first and Day8 drops it;
--   any other first table (a second exports['res']) reaches the export as an argument. Arguments and results are
--   copied. A resource that does not run fails when it is called, not when it is named.
-- - Stored values (resource KVP, player data) keep number keys; json.encode/decode turns them into strings.
-- - Player data takes an online player's source or a character id (17-digit SteamID64, or SteamID64#slot) and raises
--   a Lua error for anything else, also for the source of a player who left.
-- - Messages between a player's game and the server take a moment (W.LATENCY); TakeItem, GetInventory and
--   RevivePlayer answer later, as the game does. Time only moves in W.run(ms).
-- - Notify refuses a text over 200 characters with an error.
-- usage: local World = dofile(root .. '/tests/world.lua'); local W = World.new(root, { 'orp-core', ... })

local World = {}
local unpack = unpack or table.unpack

-- ------------------------------------------------------------------------------------------------------------------
-- JSON (json.encode / json.decode of the resources) and the copies Day8 makes
-- ------------------------------------------------------------------------------------------------------------------
local function plainValue(v)
    local t = type(v)
    return t == 'nil' or t == 'boolean' or t == 'number' or t == 'string' or t == 'table'
end

local function isArray(t)
    local n = 0
    for k, v in pairs(t) do
        if plainValue(v) then
            if type(k) ~= 'number' or k ~= math.floor(k) or k < 1 then return false end
            n = n + 1
        end
    end
    if n == 0 then return false end
    for i = 1, n do if t[i] == nil or not plainValue(t[i]) then return false end end
    return true
end

local function quote(s)
    local map = { ['"'] = '\\"', ['\\'] = '\\\\', ['\n'] = '\\n', ['\r'] = '\\r', ['\t'] = '\\t' }
    return '"' .. (s:gsub('[%c"\\]', function(c) return map[c] or ('\\u%04x'):format(c:byte()) end)) .. '"'
end

local json = {}
function json.encode(v, depth)
    depth = depth or 0
    if depth > 64 then error('json: nested deeper than 64 levels', 2) end
    local t = type(v)
    if v == nil then return 'null' end
    if t == 'boolean' then return tostring(v) end
    if t == 'number' then
        if v ~= v or v == math.huge or v == -math.huge then error('cannot store NaN or infinity', 2) end
        if v == math.floor(v) and math.abs(v) < 2 ^ 53 then return ('%d'):format(v) end
        return ('%.17g'):format(v)
    end
    if t == 'string' then return quote(v) end
    if t ~= 'table' then return 'null' end
    if isArray(v) then
        local out = {}
        for i = 1, #v do out[i] = json.encode(v[i], depth + 1) end
        return '[' .. table.concat(out, ',') .. ']'
    end
    local out = {}
    for k, x in pairs(v) do
        if plainValue(x) then
            local key = type(k) == 'string' and k or ((type(k) == 'number' or type(k) == 'boolean') and tostring(k)) or nil
            if type(k) == 'number' and k == math.floor(k) then key = ('%d'):format(k) end
            if key then out[#out + 1] = quote(key) .. ':' .. json.encode(x, depth + 1) end
        end
    end
    table.sort(out)
    return '{' .. table.concat(out, ',') .. '}'
end

function json.decode(s)
    if type(s) ~= 'string' then error('json.decode: a string is needed', 2) end
    local pos = 1
    local function fail(m) error(('json.decode: %s at %d'):format(m, pos), 0) end
    local function ws() pos = s:find('[^ \t\r\n]', pos) or (#s + 1) end
    local value
    local function str()
        pos = pos + 1
        local out = {}
        while true do
            local c = s:sub(pos, pos)
            if c == '' then fail('unterminated string') end
            if c == '"' then pos = pos + 1 break end
            if c == '\\' then
                local e = s:sub(pos + 1, pos + 1)
                if e == 'u' then
                    local code = tonumber(s:sub(pos + 2, pos + 5), 16) or fail('bad escape')
                    if code < 0x80 then out[#out + 1] = string.char(code)
                    elseif code < 0x800 then out[#out + 1] = string.char(0xC0 + math.floor(code / 64), 0x80 + code % 64)
                    else out[#out + 1] = string.char(0xE0 + math.floor(code / 4096), 0x80 + math.floor(code / 64) % 64, 0x80 + code % 64) end
                    pos = pos + 6
                else
                    local map = { ['"'] = '"', ['\\'] = '\\', ['/'] = '/', b = '\b', f = '\f', n = '\n', r = '\r', t = '\t' }
                    out[#out + 1] = map[e] or fail('bad escape')
                    pos = pos + 2
                end
            else
                out[#out + 1] = c
                pos = pos + 1
            end
        end
        return table.concat(out)
    end
    value = function()
        ws()
        local c = s:sub(pos, pos)
        if c == '{' then
            pos = pos + 1
            local t = {}
            ws()
            if s:sub(pos, pos) == '}' then pos = pos + 1 return t end
            while true do
                ws()
                if s:sub(pos, pos) ~= '"' then fail('a key is needed') end
                local k = str()
                ws()
                if s:sub(pos, pos) ~= ':' then fail("':' is needed") end
                pos = pos + 1
                t[k] = value()
                ws()
                local d = s:sub(pos, pos)
                pos = pos + 1
                if d == '}' then return t end
                if d ~= ',' then fail("',' or '}' is needed") end
            end
        elseif c == '[' then
            pos = pos + 1
            local t, n = {}, 0
            ws()
            if s:sub(pos, pos) == ']' then pos = pos + 1 return t end
            while true do
                n = n + 1
                t[n] = value()
                ws()
                local d = s:sub(pos, pos)
                pos = pos + 1
                if d == ']' then return t end
                if d ~= ',' then fail("',' or ']' is needed") end
            end
        elseif c == '"' then return str()
        elseif s:sub(pos, pos + 3) == 'true' then pos = pos + 4 return true
        elseif s:sub(pos, pos + 4) == 'false' then pos = pos + 5 return false
        elseif s:sub(pos, pos + 3) == 'null' then pos = pos + 4 return nil
        end
        local num = s:match('^-?%d+%.?%d*[eE]?[-+]?%d*', pos)
        if not num then fail('unexpected character') end
        pos = pos + #num
        return tonumber(num)
    end
    local r = value()
    ws()
    if pos <= #s then fail('text after the value') end
    return r
end
World.json = json

-- Stored values: functions left out, number keys kept (Day8 stores them losslessly), at most 64 KB as JSON.
local function storeCopy(v, depth)
    depth = depth or 0
    if type(v) ~= 'table' then
        if type(v) == 'number' and (v ~= v or v == math.huge or v == -math.huge) then error('cannot store NaN or infinity', 3) end
        if plainValue(v) then return v end
        return nil
    end
    if depth > 64 then error('value nested deeper than 64 levels (a table inside itself?)', 3) end
    local o = {}
    for k, x in pairs(v) do
        if (type(k) == 'string' or type(k) == 'number' or type(k) == 'boolean') and plainValue(x) then o[k] = storeCopy(x, depth + 1) end
    end
    return o
end

local function stored(v, what)
    if v == nil then return nil end
    if type(v) ~= 'string' and type(v) ~= 'number' and type(v) ~= 'boolean' and type(v) ~= 'table' then
        error(what .. ': value must be a string, number, boolean, table or nil', 3)
    end
    local c = storeCopy(v)
    if #json.encode(c) > 65536 then error(what .. ': a value is at most 64 KB', 3) end
    return c
end

-- Event arguments: copied up to 8 levels, functions dropped.
local function eventCopy(v, depth)
    depth = depth or 0
    if type(v) ~= 'table' then
        if plainValue(v) then return v end
        return nil
    end
    if depth >= 8 then return nil end
    local o = {}
    for k, x in pairs(v) do if type(k) ~= 'table' and type(k) ~= 'function' then o[k] = eventCopy(x, depth + 1) end end
    return o
end

-- Export arguments and results: copied; a function stays callable (Day8 passes a reference to it).
local function exportCopy(v, depth)
    depth = depth or 0
    if type(v) ~= 'table' then return v end
    if depth > 32 then return nil end
    local o = {}
    for k, x in pairs(v) do o[exportCopy(k, depth + 1)] = exportCopy(x, depth + 1) end
    return o
end

local function pack(...) return { n = select('#', ...), ... } end

local function copyAll(fn, t, from)
    local out = { n = t.n }
    for i = from or 1, t.n do out[i - (from or 1) + 1] = fn(t[i]) end
    out.n = t.n - (from or 1) + 1
    return out
end

-- ------------------------------------------------------------------------------------------------------------------
-- Shapes
-- ------------------------------------------------------------------------------------------------------------------
local function inShape(shape, p)
    if type(shape) ~= 'table' or not p then return false end
    if shape.type == 'sphere' or (shape.center and shape.radius) then
        local c = shape.center
        local dx, dy, dz = p.x - c.x, p.y - (c.y or p.y), p.z - c.z
        return dx * dx + dy * dy + dz * dz <= shape.radius * shape.radius
    end
    if shape.type == 'box' or (shape.min and shape.max) then
        local a, b = shape.min, shape.max
        return p.x >= math.min(a.x, b.x) and p.x <= math.max(a.x, b.x) and p.y >= math.min(a.y, b.y) and p.y <= math.max(a.y, b.y)
            and p.z >= math.min(a.z, b.z) and p.z <= math.max(a.z, b.z)
    end
    if shape.type == 'poly' and type(shape.points) == 'table' then
        if (shape.minY and p.y < shape.minY) or (shape.maxY and p.y > shape.maxY) then return false end
        local inside, pts = false, shape.points
        local j = #pts
        for i = 1, #pts do
            local xi, zi = pts[i].x or pts[i][1], pts[i].z or pts[i][2]
            local xj, zj = pts[j].x or pts[j][1], pts[j].z or pts[j][2]
            if ((zi > p.z) ~= (zj > p.z)) and (p.x < (xj - xi) * (p.z - zi) / (zj - zi) + xi) then inside = not inside end
            j = i
        end
        return inside
    end
    return false
end
World.inShape = inShape

local function centreOf(shape)
    if shape.center then return { x = shape.center.x, y = shape.center.y, z = shape.center.z } end
    if shape.min and shape.max then
        return { x = (shape.min.x + shape.max.x) / 2, y = math.min(shape.min.y, shape.max.y) + 1, z = (shape.min.z + shape.max.z) / 2 }
    end
    local x, z, n = 0, 0, 0
    for _, q in ipairs(shape.points or {}) do x, z, n = x + (q.x or q[1]), z + (q.z or q[2]), n + 1 end
    return { x = x / n, y = (shape.minY or 60) + 1, z = z / n }
end
World.centreOf = centreOf

local CORE_EVENTS = {}
for _, n in ipairs({ 'playerJoined', 'playerSpawned', 'playerDropped', 'playerCharacterChanged', 'playerDowned', 'playerRevived',
    'playerDied', 'playerRespawned', 'playerDamaged', 'playerDownedMoved', 'playerSafeChanged', 'zoneEnter', 'zoneExit',
    'interactionPressed', 'vehicleEntered', 'vehicleExited', 'onResourceStart', 'onResourceStop', 'playerConnecting',
    'chatMessage', 'containerOpened', 'containerClosed' }) do CORE_EVENTS[n] = true end

-- ------------------------------------------------------------------------------------------------------------------
-- The world
-- ------------------------------------------------------------------------------------------------------------------
function World.new(root, names, opts)
    opts = opts or {}
    local W = {
        root = root, res = {}, started = {}, players = {}, clients = {}, now = 0, t0 = opts.t0 or 1766480400, seq = 0,
        queue = {}, errors = {}, log = {}, cmds = {}, kvp = {}, pdata = {}, vehicles = {}, nextEntity = 1000,
        convars = opts.convars or {}, saved = {}, bags = {}, aces = {}, LATENCY = 40, joinHold = nil, chunks = opts.chunks or {},
        -- Day8's voice (0.7.222 and newer): opts.voice true or false is a core with voice, switched on or off; without
        -- opts.voice the core is older and has no voice natives at all
        voice = opts.voice ~= nil and { on = opts.voice == true, channels = {}, range = {} } or nil,
    }
    math.randomseed(opts.seed or 8)

    function W.clock() return W.t0 + math.floor(W.now / 1000) end

    -- the scheduler: timers, network messages, game answers and script threads, in time order
    local function schedule(ms, fn, what, owner)
        W.seq = W.seq + 1
        local it = { at = W.now + math.max(0, tonumber(ms) or 0), seq = W.seq, fn = fn, what = what, owner = owner }
        W.queue[#W.queue + 1] = it
        return it
    end
    W.schedule = schedule

    local function fault(where, err)
        W.errors[#W.errors + 1] = where .. ': ' .. tostring(err)
    end

    local function guarded(where, fn, ...)
        local args = pack(...)
        local r = pack(xpcall(function() return fn(unpack(args, 1, args.n)) end, debug.traceback))
        if not r[1] then fault(where, r[2]) return false end
        return true, unpack(r, 2, r.n)
    end
    W.guarded = guarded

    -- the meter (tests/budget.lua): what each resource's code costs while W.meter is a table, else nothing. Time and
    -- garbage count for the resource whose code runs (a call into another resource counts for that one).
    local meterStack = {}
    local function meterAdd(rname, key, n)
        local m = W.meter
        if not m or not rname then return end
        local t = m[rname]
        if not t then t = {} m[rname] = t end
        t[key] = (t[key] or 0) + (n or 1)
    end
    W.meterAdd = meterAdd
    local function meterEnter(rname)
        if not W.meter then return false end
        local c, g = os.clock(), collectgarbage('count')
        local top = meterStack[#meterStack]
        if top then meterAdd(top.name, 'cpu', c - top.c) meterAdd(top.name, 'kb', g - top.g) end
        meterStack[#meterStack + 1] = { name = rname, c = c, g = g }
        return true
    end
    local function meterLeave()
        local top = table.remove(meterStack)
        if not top then return end
        local c, g = os.clock(), collectgarbage('count')
        meterAdd(top.name, 'cpu', c - top.c) meterAdd(top.name, 'kb', g - top.g)
        local below = meterStack[#meterStack]
        if below then below.c, below.g = c, g end
    end
    W.meterEnter, W.meterLeave = meterEnter, meterLeave
    local function same(a, b)
        if type(a) ~= type(b) then return false end
        if type(a) ~= 'table' then return a == b end
        for k, v in pairs(a) do if not same(v, b[k]) then return false end end
        for k in pairs(b) do if a[k] == nil then return false end end
        return true
    end
    -- a write to the database; one that leaves the value as it was counts as unchanged
    local function meterWrite(rname, old, new, key)
        if not W.meter then return end
        meterAdd(rname, 'dbWrite')
        local unchanged = same(old, new)
        if unchanged then meterAdd(rname, 'dbSame') end
        local w = W.meter.writes
        if not w then w = {} W.meter.writes = w end
        local k = rname .. ' ' .. tostring(key):gsub('%d%d%d%d%d+[#%d]*', '<id>'):gsub('555%-%d%d%d%d', '<number>') .. (unchanged and ' (unchanged)' or '')
        w[k] = (w[k] or 0) + 1
    end
    local function argBytes(args)
        local ok, text = pcall(json.encode, { unpack(args, 1, args.n) })
        return ok and #text or 0
    end

    function W.run(ms)
        local target = W.now + (tonumber(ms) or 0)
        while true do
            local best, bi
            for i, it in ipairs(W.queue) do
                if it.at <= target and (not best or it.at < best.at or (it.at == best.at and it.seq < best.seq)) then best, bi = it, i end
            end
            if not best then break end
            table.remove(W.queue, bi)
            if best.at > W.now then W.now = best.at end
            if not best.cancelled and (not best.owner or best.owner.running) then
                local metered = best.owner and meterEnter(best.owner.name)
                if metered then meterAdd(best.owner.name, 'wake') end
                guarded(best.what or 'timer', best.fn)
                if metered then meterLeave() end
            end
        end
        W.now = target
    end

    -- -------------------------------------------------------------------------------------------------------------
    -- players
    -- -------------------------------------------------------------------------------------------------------------
    local function charIdOf(p) return p.slot <= 1 and p.steam or (p.steam .. '#' .. p.slot) end
    W.charIdOf = charIdOf

    local function copyPos(p) return p and { x = p.x, y = p.y, z = p.z } or nil end

    function W.playerTable(p)
        return { source = p.source, entityId = p.entityId, name = p.name, steamId = 'Steam_' .. p.steam, ownerSteamId = 'Steam_' .. p.steam,
            isAdmin = false, permissionLevel = 1000, position = copyPos(p.position) or { x = 0, y = 0, z = 0 } }
    end

    local function playerId(v, fn)
        local id
        if type(v) == 'number' then
            local p = W.players[v]
            id = p and charIdOf(p) or nil
        elseif type(v) == 'string' then
            local steam, slot = v:match('^(%d+)#(%d+)$')
            if steam and #steam == 17 and tonumber(slot) >= 1 and tonumber(slot) <= 16 then
                id = tonumber(slot) == 1 and steam or (steam .. '#' .. tonumber(slot))
            elseif v:match('^%d+$') and #v == 17 then
                id = v
            end
        end
        if not id then
            error(fn .. ": the player is an online player's connection number, a SteamID64 (17 digits) or a character id (SteamID64#slot)", 3)
        end
        return id
    end

    -- -------------------------------------------------------------------------------------------------------------
    -- events
    -- -------------------------------------------------------------------------------------------------------------
    local function callHandlers(r, name, args, src)
        local list = r.handlers[name]
        if not list then return false end
        local cancelled = false
        for _, fn in ipairs({ unpack(list) }) do
            if not r.running then break end
            local a = copyAll(eventCopy, args)
            local prev = r.env.source
            if src then r.env.source = src end
            local metered = meterEnter(r.name)
            local ok, res = guarded(r.name .. ' ' .. name, fn, unpack(a, 1, a.n))
            if metered then meterLeave() end
            if src then r.env.source = prev end
            if ok and res == true then cancelled = true end
        end
        return cancelled
    end

    function W.emit(name, ...)
        local args = pack(...)
        local cancelled = false
        for _, r in ipairs({ unpack(W.started) }) do
            if r.running and callHandlers(r, name, args) then cancelled = true end
        end
        return cancelled
    end

    function W.emitTo(resName, name, ...)
        local r = W.res[resName]
        if r and r.running then return callHandlers(r, name, pack(...)) end
        return false
    end

    -- a message from a player's game to the server, after the latency
    function W.send(src, name, ...)
        local args = copyAll(eventCopy, pack(...))
        schedule(W.LATENCY, function()
            if not W.players[src] then return end
            for _, r in ipairs({ unpack(W.started) }) do
                if r.running and r.net[name] then callHandlers(r, name, args, src) end
            end
        end, 'net ' .. name)
    end

    -- -------------------------------------------------------------------------------------------------------------
    -- the simulated game and pages of a player
    -- -------------------------------------------------------------------------------------------------------------
    local function newClient(src)
        local c = { src = src, log = {}, got = {} }
        function c.last(name) return c.got[name] end
        function c.count(name)
            local n = 0
            for _, e in ipairs(c.log) do if e.name == name then n = n + 1 end end
            return n
        end
        return c
    end

    -- what the client scripts of the ORP resources do when the server sends them something
    local clientHandlers = {}
    W.clientHandlers = clientHandlers

    local function characterReady(src)
        local c = W.clients[src]
        c.characterReady = (c.characterReady or 0) + 1
        W.send(src, 'orp-spawn:requestOpen')   -- orp-spawn's client opens the spawn picker on orp:characterReady
    end
    W.characterReady = characterReady

    clientHandlers['orp-identity:open'] = function(c, payload) c.identity = payload; c.screen = 'identity' end
    clientHandlers['orp-identity:reply'] = function(c, name, result)
        c.replies = c.replies or {}
        c.replies[name] = result
        if type(result) == 'table' and result.ok and (name == 'create' or name == 'play') then
            c.screen = nil
            characterReady(c.src)
        end
    end
    clientHandlers['orp-identity:noScreen'] = function(c) characterReady(c.src) end
    clientHandlers['orp-identity:kit'] = function(c, pack)
        -- the client puts the kit in the bag itself (AddLocalItem) and tells the server what failed
        for _, it in ipairs(type(pack) == 'table' and pack.items or {}) do W.addItem(c.src, it.name, it.count, it.quality) end
        c.kit = pack
        W.send(c.src, 'orp-identity:kitFallback', {})
    end
    clientHandlers['orp-spawn:open'] = function(c, list) c.spawn = list; c.screen = 'spawn' end
    clientHandlers['orp-inventory:openStash'] = function(c, stash) c.stash = stash end
    clientHandlers['orp-inventory:stash'] = function(c, stash) if c.stash and stash and c.stash.id == stash.id then c.stash = stash end end
    clientHandlers['orp-phone:state'] = function(c, state, openNow) c.phone = state; if openNow then c.phoneOpen = true end end
    clientHandlers['orp-target:menu'] = function(c, menu) c.menu = menu end
    clientHandlers['orp-target:entityMenu'] = function(c, eid, title, subtitle, items)
        c.entityMenu = { entityId = eid, title = title, subtitle = subtitle, items = items }
    end
    clientHandlers['orp-health:status'] = function(c, list) c.health = list end

    function W.toClient(src, name, args)
        schedule(W.LATENCY, function()
            local c = W.clients[src]
            if not c or not W.players[src] then return end
            local a = copyAll(eventCopy, args)
            c.log[#c.log + 1] = { name = name, args = a, at = W.now }
            c.got[name] = a
            local h = clientHandlers[name]
            if h then h(c, unpack(a, 1, a.n)) end
        end, 'client ' .. name)
    end

    function W.client(src) return W.clients[src] end

    -- the voice channels a player is on, sorted ('orp:ambulance orp:dispatch'), '' for none
    function W.channelsOf(src)
        local t = {}
        for ch, members in pairs(W.voice and W.voice.channels or {}) do if members[src] then t[#t + 1] = ch end end
        table.sort(t)
        return table.concat(t, ' ')
    end

    -- -------------------------------------------------------------------------------------------------------------
    -- the natives of one resource
    -- -------------------------------------------------------------------------------------------------------------
    local function zoneUpdate(p)
        for _, r in ipairs({ unpack(W.started) }) do
            for zname, shape in pairs(r.zones) do
                local inside = inShape(shape, p.position)
                local key = r.name .. '\0' .. zname
                if inside and not p.inZone[key] then
                    p.inZone[key] = true
                    W.emitTo(r.name, 'zoneEnter', W.playerTable(p), zname)
                elseif not inside and p.inZone[key] then
                    p.inZone[key] = nil
                    W.emitTo(r.name, 'zoneExit', W.playerTable(p), zname)
                end
            end
        end
    end

    local function natives(r, env)
        local name = r.name
        local function kv() return W.kvp[name] end
        local function pd(id)
            W.pdata[name] = W.pdata[name] or {}
            W.pdata[name][id] = W.pdata[name][id] or {}
            return W.pdata[name][id]
        end
        env.GetCurrentResourceName = function() return name end
        env.GetConvar = function(k, d) local v = W.convars[k] if v == nil then return d or '' end return tostring(v) end
        env.GetGameTimer = function() return W.now end

        env.GetResourceKvp = function(k) meterAdd(name, 'dbRead') return storeCopy(kv()[k]) end
        env.SetResourceKvp = function(k, v) local old = kv()[k] kv()[k] = stored(v, 'SetResourceKvp') meterWrite(name, old, kv()[k], k) end
        env.DeleteResourceKvp = function(k) local old = kv()[k] kv()[k] = nil meterWrite(name, old, nil, k) end
        env.UpdateResourceKvp = function(k, fn)
            local old = kv()[k]
            local nv = fn(storeCopy(old))
            kv()[k] = stored(nv, 'UpdateResourceKvp')
            meterAdd(name, 'dbRead')
            meterWrite(name, old, kv()[k], k)
            return storeCopy(kv()[k])
        end
        env.GetResourceKvpKeys = function(prefix)
            meterAdd(name, 'dbRead')
            local t = {}
            for k in pairs(kv()) do if not prefix or k:sub(1, #prefix) == prefix then t[#t + 1] = k end end
            table.sort(t)
            return t
        end

        env.GetPlayerData = function(p, k) local id = playerId(p, 'GetPlayerData') meterAdd(name, 'dbRead') return storeCopy(pd(id)[k]) end
        env.SetPlayerData = function(p, k, v)
            local id = playerId(p, 'SetPlayerData')
            local old = pd(id)[k]
            pd(id)[k] = stored(v, 'SetPlayerData')
            meterWrite(name, old, pd(id)[k], 'player ' .. tostring(k))
        end
        env.DeletePlayerData = function(p, k) local id = playerId(p, 'DeletePlayerData') local old = pd(id)[k] pd(id)[k] = nil meterWrite(name, old, nil, 'player ' .. tostring(k)) end
        env.UpdatePlayerData = function(p, k, fn)
            local id = playerId(p, 'UpdatePlayerData')
            local t = pd(id)
            local old = t[k]
            t[k] = stored(fn(storeCopy(old)), 'UpdatePlayerData')
            meterAdd(name, 'dbRead')
            meterWrite(name, old, t[k], 'player ' .. tostring(k))
            return storeCopy(t[k])
        end
        env.GetPlayerDataKeys = function(p, prefix)
            meterAdd(name, 'dbRead')
            local id = playerId(p, 'GetPlayerDataKeys')
            local t = {}
            for k in pairs(pd(id)) do if not prefix or k:sub(1, #prefix) == prefix then t[#t + 1] = k end end
            table.sort(t)
            return t
        end

        env.GetPlayer = function(src) local p = W.players[src] return p and W.playerTable(p) or nil end
        env.GetPlayers = function()
            local t = {}
            for src in pairs(W.players) do t[#t + 1] = src end
            table.sort(t)
            return t
        end
        env.GetPlayerName = function(src) local p = W.players[src] return p and p.name or nil end
        env.GetPlayerSteamId = function(src) local p = W.players[src] return p and ('Steam_' .. p.steam) or nil end
        env.GetPlayerCharacterId = function(src) local p = W.players[src] return p and charIdOf(p) or nil end
        env.GetPlayerCharacterSlot = function(src) local p = W.players[src] return p and p.slot or nil end
        env.SetPlayerCharacterSlot = function(src, slot)
            local p = W.players[src]
            if not p then return false, 'unknown player' end
            slot = tonumber(slot)
            if not slot or slot < 1 or slot > 16 or slot ~= math.floor(slot) then return false, 'slot must be 1 to 16' end
            local old = charIdOf(p)
            p.slot = slot
            local now = charIdOf(p)
            if now ~= old then W.emit('playerCharacterChanged', W.playerTable(p), now, old) end
            return true
        end
        env.IsPlayerAceAllowed = function(src, ace) return W.aces[src] ~= nil and W.aces[src][ace] == true end
        env.GetCommands = function(src)
            local t = {}
            for cname, c in pairs(W.cmds) do if W.mayUse(src, cname, c) then t[#t + 1] = { name = cname } end end
            table.sort(t, function(a, b) return a.name < b.name end)
            return t
        end

        env.SetPlayerHeld = function(src, on)
            local p = W.players[src]
            if not p then return false, 'player not in the game' end
            p.held = on and name or nil
            if not on then p.joinOrigin = nil end
            return true
        end
        env.IsPlayerHeld = function(src) local p = W.players[src] return p ~= nil and p.held ~= nil end
        env.SetPlayerSafe = function(src, on)
            local p = W.players[src]
            if not p then return false, 'player not in the game' end
            p.safe = on and name or nil
            return true
        end
        env.SetJoinHold = function(o) W.joinHold = o ~= false and o or nil W.joinHoldBy = name return true end
        env.GetPlayerJoinOrigin = function(src) local p = W.players[src] return p and copyPos(p.joinOrigin) or nil end
        env.SetPlayerPosition = function(src, pos, rotY)
            local p = W.players[src]
            if not p or p.entityId < 0 then return false, 'player not in the world' end
            if type(pos) ~= 'table' or type(pos.x) ~= 'number' or type(pos.y) ~= 'number' or type(pos.z) ~= 'number' then
                error('SetPlayerPosition: pos must be { x, y, z }', 2)
            end
            p.position = copyPos(pos)
            p.teleports = (p.teleports or 0) + 1
            zoneUpdate(p)
            local entity = p.entityId
            schedule(500, function()
                if W.players[src] == p and p.entityId == entity then W.emit('playerSpawned', W.playerTable(p), 'Teleport') end
            end, 'teleport')
            return true
        end
        env.GetTerrainHeight = function() return 60 end
        env.GetWorldTime = function()
            local minutes = 8 * 60 + math.floor(W.now / 1000)
            return 1 + math.floor(minutes / 1440), math.floor(minutes / 60) % 24, minutes % 60
        end

        env.Notify = function(src, text, o)
            if type(text) ~= 'string' then error('Notify: text must be a string', 2) end
            if #text > 200 then error('Notify: text is longer than 200 characters', 2) end
            local p = W.players[src]
            if p then p.notes[#p.notes + 1] = { text = text, type = o and o.type or 'info', from = name, at = W.now } end
        end
        env.SendChatMessage = function(src, text)
            text = tostring(text)
            if #text > 500 then error('SendChatMessage: at most 500 characters', 2) end
            if src == -1 then
                for _, p in pairs(W.players) do p.chat[#p.chat + 1] = text end
            elseif W.players[src] then
                local chat = W.players[src].chat
                chat[#chat + 1] = text
            end
        end

        env.RegisterCommand = function(cname, fn, restricted)
            cname = tostring(cname):gsub('^/', ''):lower()
            if W.cmds[cname] then return end   -- the first resource that registered a name keeps it
            W.cmds[cname] = { res = r, fn = fn, restricted = restricted }
            r.commands[#r.commands + 1] = cname
        end
        env.AddEventHandler = function(ev, fn)
            r.handlers[ev] = r.handlers[ev] or {}
            table.insert(r.handlers[ev], fn)
        end
        env.RegisterNetEvent = function(ev, a, b)
            r.net[ev] = true
            local fn = type(a) == 'function' and a or b
            if type(fn) == 'function' then env.AddEventHandler(ev, fn) end
        end
        env.TriggerEvent = function(ev, ...)
            if CORE_EVENTS[ev] then error(("'%s' is a core event and cannot be triggered by resources"):format(ev), 2) end
            meterAdd(name, 'local')
            return W.emit(ev, ...)
        end
        env.TriggerClientEvent = function(ev, src, ...)
            if type(ev) ~= 'string' or #ev == 0 or #ev > 100 then error('TriggerClientEvent: the event name must be 1 to 100 characters', 2) end
            local args = copyAll(eventCopy, pack(...))
            if W.meter then
                local bytes, n = argBytes(args), 0
                if src == -1 then for _ in pairs(W.players) do n = n + 1 end else n = W.players[src] and 1 or 0 end
                meterAdd(name, src == -1 and 'toAll' or 'toOne')
                meterAdd(name, 'sentBytes', bytes * n)
                meterAdd(name, 'sent', n)
                local ev2 = W.meter.events
                if not ev2 then ev2 = {} W.meter.events = ev2 end
                local key = name .. ' ' .. ev .. (src == -1 and ' (to all)' or '')
                ev2[key] = (ev2[key] or 0) + n
            end
            if src == -1 then
                for s in pairs(W.players) do W.toClient(s, ev, args) end
            else
                W.toClient(src, ev, args)
            end
        end

        env.SetTimeout = function(ms, fn)
            if type(fn) ~= 'function' then error('SetTimeout: a function is needed', 2) end
            local it = schedule(ms, fn, name .. ' timer', r)
            r.timers[it.seq] = it
            return it.seq
        end
        env.ClearTimeout = function(id) local it = r.timers[id] if it then it.cancelled = true r.timers[id] = nil end end
        env.CreateThread = function(fn)
            local co = coroutine.create(fn)
            local function step()
                local ok, ms = coroutine.resume(co)
                if not ok then fault(name .. ' thread', ms) return end
                if coroutine.status(co) ~= 'dead' then schedule(tonumber(ms) or 0, step, name .. ' thread', r) end
            end
            schedule(0, step, name .. ' thread', r)
        end
        env.Wait = function(ms) coroutine.yield(ms) end

        env.AddZone = function(zname, shape) r.zones[zname] = exportCopy(shape) end
        env.RemoveZone = function(zname) r.zones[zname] = nil end
        env.IsPlayerInZone = function(src, zname)
            local p = W.players[src]
            return p ~= nil and r.zones[zname] ~= nil and inShape(r.zones[zname], p.position)
        end
        env.AddInteraction = function(id, o)
            if type(o) ~= 'table' or type(o.pos) ~= 'table' then error('AddInteraction: options.pos is required', 2) end
            r.inter[id] = { opts = exportCopy(o), visibleTo = o.visibleTo and exportCopy(o.visibleTo) or nil }
        end
        env.SetInteractionVisibleTo = function(id, list) local i = r.inter[id] if i then i.visibleTo = list and exportCopy(list) or nil end end
        env.RemoveInteraction = function(id) local had = r.inter[id] ~= nil r.inter[id] = nil return had end
        env.AddMarker = function(id, o) r.markers[id] = exportCopy(o) end
        env.SetMarkerVisibleTo = function() end
        env.RemoveMarker = function(id) r.markers[id] = nil return true end
        env.AddBlip = function(id, o) r.blips[id] = exportCopy(o) end
        env.SetBlipVisibleTo = function(id, list) if r.blips[id] then r.blips[id].visibleTo = exportCopy(list) end end
        env.RemoveBlip = function(id) local had = r.blips[id] ~= nil r.blips[id] = nil return had end

        env.SetWorldSystem = function() end
        env.ResetWorldSystem = function() end
        env.SetSyncRange = function() return true end
        env.SetCoordsOverlay = function() return true end
        env.SetPlayerAppearance = function(src, look)
            local p = W.players[src]
            if not p then return false, 'unknown player' end
            p.look = exportCopy(look)
            return true
        end

        -- items: the game's bag of a player (one per account, as the game keeps it)
        env.GiveItem = function(src, item, count, quality)
            local p = W.players[src]
            if not p or p.entityId < 0 then return false, 'player not in the world' end
            if type(item) ~= 'string' or item == '' then return false, "unknown item '" .. tostring(item) .. "'" end
            count = math.floor(tonumber(count) or 1)
            if count < 1 then return false, 'count must be at least 1' end
            W.addItem(src, item, count, quality)
            return true
        end
        env.TakeItem = function(src, item, count, cb)
            if type(item) ~= 'string' then error('TakeItem: unknown item', 2) end
            schedule(100, function()
                local p = W.players[src]
                if not p or p.entityId < 0 then if cb then cb(false, 'the player left') end return end
                local have = W.countItem(src, item)
                if have < count then if cb then cb(false, ('not enough %s (%d of %d)'):format(item, have, count)) end return end
                W.removeItem(src, item, count)
                if cb then cb(true, count) end
            end, 'TakeItem', r)
        end
        env.GetInventory = function(src, cb)
            schedule(60, function()
                local p = W.players[src]
                if not p then cb(nil, 'the player left') return end
                local list = {}
                for i, s in ipairs(p.inv) do list[#list + 1] = { name = s.name, count = s.count, quality = s.quality or 0, where = 'bag', slot = i - 1 } end
                cb(list, 'game')
            end, 'GetInventory', r)
        end
        env.GetItemCount = function(src, item, cb)
            schedule(60, function()
                if not W.players[src] then cb(nil, 'the player left') return end
                cb(W.countItem(src, item), 'game')
            end, 'GetItemCount', r)
        end
        env.GetContainer = function() return nil end
        env.PutIntoContainer = function(_, _, _, _, _, cb) if type(cb) == 'function' then cb(false, 'no container') end end
        env.TakeFromContainer = function(_, _, _, _, cb) if type(cb) == 'function' then cb(false, 'no container') end end
        env.MoveContainerSlot = function() return false, 'no container' end

        -- vehicles
        env.SpawnVehicle = function(item, pos, rotY, o)
            W.nextEntity = W.nextEntity + 1
            local eid = W.nextEntity
            o = o or {}
            W.vehicles[eid] = { entityId = eid, class = item, owner = o.owner, plate = o.plate, position = copyPos(pos), rotY = rotY or 0,
                fuel = math.min(tonumber(o.fuel) or 100, 100), maxFuel = 100, health = 100, maxHealth = 100, locked = o.locked == true,
                passengers = {}, allowed = {} }
            return eid
        end
        env.GetVehicle = function(eid) local v = W.vehicles[eid] return v and exportCopy(v) or nil end
        env.DeleteVehicle = function(eid)
            if not W.vehicles[eid] then return false, 'no such vehicle' end
            W.vehicles[eid] = nil
            return true
        end

        -- downed, revived, dead
        env.IsPlayerDowned = function(src) local p = W.players[src] return p ~= nil and p.downed == true end
        env.RevivePlayer = function(src)
            local p = W.players[src]
            if not p or not p.downed then return false, 'not downed' end
            schedule(150, function()
                if W.players[src] ~= p or not p.downed then return end
                p.downed, p.downedScreen = false, nil
                W.emit('playerRevived', W.playerTable(p))
            end, 'revive')
            return true
        end
        env.KillPlayer = function(src)
            local p = W.players[src]
            if not p or p.entityId < 0 then return false, 'not in the world' end
            schedule(100, function()
                if W.players[src] ~= p then return end
                p.downed, p.dead, p.downedScreen = false, true, nil
                W.emit('playerDied', W.playerTable(p), nil)
            end, 'kill')
            return true
        end
        env.SetDownedScreen = function(src, screen) local p = W.players[src] if not p then return false end p.downedScreen = exportCopy(screen) return true end
        env.ClearDownedScreen = function(src) local p = W.players[src] if p then p.downedScreen = nil end return true end
        env.SetDownedTimeout = function(src, sec)
            local p = W.players[src]
            if not p or not p.downed then return false, 'the player is not downed' end
            p.downedTimeout = sec
            return true
        end
        env.GetPlayerBuffs = function(src) return W.players[src] and {} or nil end
        env.GetGameBuffs = function() return {} end

        -- Day8's vector3 (x, y, z): a table with x, y and z
        env.vector3 = function(x, y, z) return { x = tonumber(x) or 0, y = tonumber(y) or 0, z = tonumber(z) or 0 } end

        -- trains: this town has none (d8-rails is not part of it)
        env.GetTrains = function() return {} end
        env.GetTrain = function() return nil end
        env.GetTrainCarPosition = function() return nil end
        env.FindTrack = function() return nil end   -- and no track
        for _, n in ipairs({ 'SetTrainControl', 'SetTrainCargo', 'RerailTrain' }) do env[n] = function() return false, 'no such train' end end

        -- voice, as docs/VOICE.md of Day8Core says: channels of 1-32 letters, digits, spaces and . _ : -, at most 16 per
        -- player, only while voice is on; what a resource set is undone when it stops (see W.stop)
        if W.voice then
            local V = W.voice
            env.IsVoiceEnabled = function() return V.on end
            env.AddPlayerToVoiceChannel = function(src, ch, o)
                if not V.on then return false, 'voice is off' end
                if not W.players[src] then return false, 'unknown player' end
                if type(ch) ~= 'string' or #ch < 1 or #ch > 32 or ch:find('[^%w %._:%-]') then return false, 'bad channel name' end
                local n = 0
                for _, members in pairs(V.channels) do if members[src] and members ~= V.channels[ch] then n = n + 1 end end
                if n >= 16 then return false, 'too many channels' end
                V.channels[ch] = V.channels[ch] or {}
                V.channels[ch][src] = { speak = not (type(o) == 'table' and o.speak == false), res = name }
                return true
            end
            env.RemovePlayerFromVoiceChannel = function(src, ch)
                local members = V.channels[ch]
                if members then members[src] = nil if next(members) == nil then V.channels[ch] = nil end end
                return true
            end
            env.GetVoiceChannelPlayers = function(ch)
                local t = {}
                for src in pairs(V.channels[ch] or {}) do t[#t + 1] = src end
                table.sort(t)
                return t
            end
            env.GetPlayerVoiceChannels = function(src)
                local t = {}
                for ch, members in pairs(V.channels) do if members[src] then t[#t + 1] = { name = ch, speak = members[src].speak } end end
                table.sort(t, function(a, b) return a.name < b.name end)
                return t
            end
            env.SetPlayerVoiceRange = function(src, m)
                if not W.players[src] then return false, 'unknown player' end
                if m ~= nil and (type(m) ~= 'number' or m < 1 or m > 60) then return false, 'range is 1 to 60 metres' end
                V.range[src] = m and { m = m, res = name } or nil
                return true
            end
            env.GetVoiceRange = function(src)
                local r = src and V.range[src]
                return r and r.m or tonumber(W.convars.day8_voiceRange) or 20
            end
        end
        for _, n in ipairs({ 'DamagePlayer', 'RagdollPlayer', 'PlayPlayerScreenEffect', 'StopPlayerScreenEffect', 'PlayPlayerSound',
            'StopPlayerSound', 'SetPlayerStatModifier', 'ClearPlayerStatModifier' }) do
            env[n] = function(src) if not W.players[src] then return false, 'player not in the world' end return true end
        end

        env.exports = setmetatable({}, {
            __call = function(_, ename, fn) r.exports[ename] = fn end,
            __index = function(_, target)
                local proxy = {}
                return setmetatable(proxy, { __index = function(_, fname)
                    return function(...)
                        local args = pack(...)
                        local first = (args.n > 0 and args[1] == proxy) and 2 or 1
                        local t = W.res[target]
                        if not t or not t.running then error(("no running resource '%s' (for export %s)"):format(tostring(target), tostring(fname)), 2) end
                        local fn = t.exports[fname]
                        if not fn then error(("resource '%s' has no export '%s'"):format(target, tostring(fname)), 2) end
                        local a = copyAll(exportCopy, args, first)
                        local res
                        if meterEnter(target) then
                            meterAdd(target, 'exportIn')
                            res = pack(pcall(fn, unpack(a, 1, a.n)))
                            meterLeave()
                            if not res[1] then error(res[2], 0) end
                            res = pack(unpack(res, 2, res.n))
                        else
                            res = pack(fn(unpack(a, 1, a.n)))
                        end
                        local out = copyAll(exportCopy, res)
                        return unpack(out, 1, out.n)
                    end
                end })
            end,
        })
    end

    -- -------------------------------------------------------------------------------------------------------------
    -- resources
    -- -------------------------------------------------------------------------------------------------------------
    local function listFiles(dir)
        local files = {}
        local h = io.popen('ls -1 "' .. dir .. '" 2>/dev/null')
        if h then
            for line in h:lines() do if line:match('%.lua$') then files[#files + 1] = dir .. '/' .. line end end
            h:close()
        end
        table.sort(files)
        return files
    end

    -- the server files of a resource in the order its resource.lua lists them (shared, then server; 'dir/*.lua' is
    -- that folder in name order), as Day8 loads them; without lists, shared/ and then server/ in name order
    local function serverFiles(dir)
        local m = {}
        local f = loadfile(dir .. '/resource.lua')
        if f then
            setfenv(f, setmetatable({}, { __index = function(_, k) return function(v) m[k] = v return function() end end end }))
            pcall(f)
        end
        local function expand(list, out)
            if type(list) == 'string' then list = { list } end
            for _, entry in ipairs(type(list) == 'table' and list or {}) do
                local folder = entry:match('^(.-)/%*%.lua$')
                if folder then
                    for _, x in ipairs(listFiles(dir .. '/' .. folder)) do out[#out + 1] = x end
                else
                    out[#out + 1] = dir .. '/' .. entry
                end
            end
        end
        local out = {}
        expand(m.shared_scripts or m.shared_script, out)
        local nShared = #out
        expand(m.server_scripts or m.server_script, out)
        if #out == nShared then
            out = {}
            for _, x in ipairs(listFiles(dir .. '/shared')) do out[#out + 1] = x end
            for _, x in ipairs(listFiles(dir .. '/server')) do out[#out + 1] = x end
        end
        return out
    end

    local function newEnv(r)
        local env = {}
        for _, k in ipairs({ 'pairs', 'ipairs', 'next', 'type', 'tostring', 'tonumber', 'pcall', 'xpcall', 'error', 'select',
            'rawget', 'rawset', 'rawequal', 'setmetatable', 'getmetatable', 'assert', 'unpack' }) do env[k] = _G[k] end
        env.math, env.string, env.coroutine = math, string, coroutine
        env.table = setmetatable({ unpack = unpack }, { __index = table })
        env.os = {
            time = function(t) if t then return os.time(t) end return W.clock() end,
            date = function(f, t) return os.date(f, t or W.clock()) end,
            clock = function() return W.now / 1000 end,
            difftime = os.difftime,
        }
        env.print = function(...)
            local parts = {}
            for i = 1, select('#', ...) do parts[#parts + 1] = tostring((select(i, ...))) end
            W.log[#W.log + 1] = r.name .. ': ' .. table.concat(parts, ' ')
        end
        env.json = json
        env._G = env
        natives(r, env)
        return env
    end

    local function loadConfig(dir)
        local f = loadfile(dir .. '/config.default.lua')
        if not f then return {} end
        local cenv = setmetatable({}, { __index = { math = math, string = string, table = table, pairs = pairs, ipairs = ipairs, tostring = tostring, tonumber = tonumber } })
        setfenv(f, cenv)
        f()
        return cenv.Config or {}
    end

    function W.start(rname, restarted)
        local r = W.res[rname]
        if not r then
            r = { name = rname, dir = W.root .. '/' .. rname }
            W.res[rname] = r
        end
        r.handlers, r.net, r.exports, r.zones, r.inter, r.markers, r.blips, r.timers, r.commands = {}, {}, {}, {}, {}, {}, {}, {}, {}
        W.kvp[rname] = W.kvp[rname] or {}
        r.env = newEnv(r)
        if W.chunks[rname] then
            r.env.Config = W.chunks[rname].Config or {}
        else
            r.env.Config = loadConfig(r.dir)
            if opts.config and opts.config[rname] then opts.config[rname](r.env.Config) end
        end
        r.running = true
        W.started[#W.started + 1] = r
        local chunks = {}
        if W.chunks[rname] then
            chunks[1] = assert(loadstring(W.chunks[rname].server, '=' .. rname))
        else
            for _, f in ipairs(serverFiles(r.dir)) do chunks[#chunks + 1] = assert(loadfile(f)) end
        end
        for _, ch in ipairs(chunks) do
            setfenv(ch, r.env)
            local ok, err = xpcall(ch, debug.traceback)
            if not ok then fault(rname .. ' start', err) end
        end
        W.emit('onResourceStart', rname, restarted == true)
        return r
    end

    function W.stop(rname)
        local r = W.res[rname]
        if not r or not r.running then return end
        W.emit('onResourceStop', rname)
        r.running = false
        for i, x in ipairs(W.started) do if x == r then table.remove(W.started, i) break end end
        for _, cname in ipairs(r.commands) do if W.cmds[cname] and W.cmds[cname].res == r then W.cmds[cname] = nil end end
        if W.voice then
            for ch, members in pairs(W.voice.channels) do
                for src, m in pairs(members) do if m.res == rname then members[src] = nil end end
                if next(members) == nil then W.voice.channels[ch] = nil end
            end
            for src, m in pairs(W.voice.range) do if m.res == rname then W.voice.range[src] = nil end end
        end
        for _, p in pairs(W.players) do
            if p.held == rname then p.held = nil end
            if p.safe == rname then p.safe = nil end
        end
    end

    function W.restart(rname) W.stop(rname) return W.start(rname, true) end

    -- -------------------------------------------------------------------------------------------------------------
    -- what players do
    -- -------------------------------------------------------------------------------------------------------------
    function W.addItem(src, item, count, quality)
        local p = W.players[src]
        quality = math.floor(tonumber(quality) or 0)
        for _, s in ipairs(p.inv) do
            if s.name:lower() == item:lower() and (s.quality or 0) == quality and quality <= 0 then s.count = s.count + count return end
        end
        if quality > 0 then
            for _ = 1, count do p.inv[#p.inv + 1] = { name = item, count = 1, quality = quality } end
        else
            p.inv[#p.inv + 1] = { name = item, count = count, quality = 0 }
        end
    end
    function W.countItem(src, item)
        local p, n = W.players[src], 0
        for _, s in ipairs(p and p.inv or {}) do if s.name:lower() == tostring(item):lower() then n = n + s.count end end
        return n
    end
    function W.removeItem(src, item, count)
        local p = W.players[src]
        for i = #p.inv, 1, -1 do
            local s = p.inv[i]
            if count > 0 and s.name:lower() == item:lower() then
                local take = math.min(count, s.count)
                s.count, count = s.count - take, count - take
                if s.count <= 0 then table.remove(p.inv, i) end
            end
        end
    end

    -- the game's login and spawn; then the player's client scripts start
    function W.join(src, steam, pname)
        local saved = W.saved[steam]
        W.bags[steam] = W.bags[steam] or {}
        local p = { source = src, steam = steam, name = pname, slot = 1, entityId = -1, position = { x = 0, y = 0, z = 0 },
            inv = W.bags[steam], notes = {}, chat = {}, inZone = {} }
        W.players[src] = p
        W.clients[src] = newClient(src)
        W.emit('playerJoined', W.playerTable(p))
        if W.joinHold then
            p.held = W.joinHoldBy
            if type(W.joinHold) == 'table' and type(W.joinHold.position) == 'table' then
                p.joinOrigin = copyPos(saved)
                p.position = copyPos(W.joinHold.position)
            else
                p.position = copyPos(saved) or { x = 0, y = 70, z = 0 }
            end
        else
            p.position = copyPos(saved) or { x = 0, y = 70, z = 0 }
        end
        W.nextEntity = W.nextEntity + 1
        p.entityId = W.nextEntity
        zoneUpdate(p)
        W.emit('playerSpawned', W.playerTable(p), saved and 'JoinMultiplayer' or 'EnterMultiplayer')
        -- the client scripts: orp-identity asks for the character screen when its page is up and again after 2 s,
        -- orp-hud's page tells orp-health it is ready
        schedule(800, function() if W.players[src] == p then W.send(src, 'orp-identity:ready') end end, 'client start')
        schedule(1500, function() if W.players[src] == p then W.send(src, 'orp-health:ready') end end, 'client start')
        schedule(2000, function() if W.players[src] == p then W.send(src, 'orp-identity:ready') end end, 'client start')
        return p
    end

    function W.leave(src)
        local p = W.players[src]
        if not p then return end
        -- the game saves where the player is, or where they were before the join hold moved them
        W.saved[p.steam] = copyPos(p.joinOrigin or p.position)
        W.emit('playerDropped', W.playerTable(p), 'disconnect')
        W.players[src] = nil
        W.clients[src] = nil
        if W.voice then
            for ch, members in pairs(W.voice.channels) do members[src] = nil if next(members) == nil then W.voice.channels[ch] = nil end end
            W.voice.range[src] = nil
        end
    end

    -- walking or driving: zones see the new position at once
    function W.moveTo(src, pos)
        local p = W.players[src]
        p.position = copyPos(pos)
        if p.vehicle and W.vehicles[p.vehicle] then W.vehicles[p.vehicle].position = copyPos(pos) end
        zoneUpdate(p)
    end

    function W.enterVehicle(src, eid)
        local p, v = W.players[src], W.vehicles[eid]
        if not v then return false end
        v.driver = src
        p.vehicle = eid
        W.emit('vehicleEntered', W.playerTable(p), exportCopy(v), 0)
        return true
    end
    function W.exitVehicle(src)
        local p = W.players[src]
        local v = p.vehicle and W.vehicles[p.vehicle]
        p.vehicle = nil
        if not v then return end
        v.driver = nil
        W.emit('vehicleExited', W.playerTable(p), exportCopy(v), 0)
    end

    function W.down(src, killer)
        local p = W.players[src]
        p.downed = true
        W.emit('playerDowned', W.playerTable(p), killer)
    end

    -- the player's own respawn after a death
    function W.respawn(src)
        local p = W.players[src]
        p.dead = false
        W.emit('playerRespawned', W.playerTable(p), 'Died')
        W.emit('playerSpawned', W.playerTable(p), 'Died')
    end

    function W.mayUse(src, cname, c)
        local restricted = c.restricted
        if restricted == true then return W.aces[src] ~= nil and W.aces[src]['command.' .. cname] == true end
        if type(restricted) == 'table' then
            if restricted.ace then return W.aces[src] ~= nil and W.aces[src][restricted.ace] == true end
            if restricted.restricted then return W.aces[src] ~= nil and W.aces[src]['command.' .. cname] == true end
        end
        return true
    end

    -- a chat line with a command, as typed (or sent by a menu); it reaches the server after the latency
    function W.command(src, line)
        line = tostring(line):gsub('^/', '')
        schedule(W.LATENCY, function()
            if not W.players[src] then return end
            local args = {}
            for word in line:gmatch('%S+') do args[#args + 1] = word end
            local cname = table.remove(args, 1)
            cname = cname and cname:lower()
            local c = cname and W.cmds[cname]
            local p = W.players[src]
            if not c then p.chat[#p.chat + 1] = 'Unknown command /' .. tostring(cname) return end
            if not W.mayUse(src, cname, c) then p.chat[#p.chat + 1] = 'Not allowed: /' .. cname return end
            guarded(c.res.name .. ' /' .. cname, c.fn, src, args, '/' .. line)
        end, 'command ' .. line)
    end

    -- the use key at an interaction point; the server checks distance, visibility and downed first
    function W.press(src, rname, id)
        local p, r = W.players[src], W.res[rname]
        local i = r and r.running and r.inter[id]
        if not i then return false, 'no interaction ' .. tostring(id) end
        local pos, radius = i.opts.pos, tonumber(i.opts.radius) or 1.5
        local dx, dy, dz = p.position.x - pos.x, p.position.y - pos.y, p.position.z - pos.z
        if dx * dx + dy * dy + dz * dz > radius * radius then return false, 'too far from ' .. id end
        if i.visibleTo then
            local seen = false
            for _, s in ipairs(i.visibleTo) do if s == src then seen = true end end
            if not seen then return false, id .. ' is not shown to this player' end
        end
        if p.downed and not i.opts.allowDowned then return false, 'downed' end
        schedule(W.LATENCY, function()
            if W.players[src] then W.emitTo(rname, 'interactionPressed', W.playerTable(p), id) end
        end, 'press ' .. id)
        return true
    end

    -- an option of the menu orp-target showed this player: its command runs as a chat line of that player
    function W.choose(src, label, values, fromEntityMenu)
        local c = W.clients[src]
        local menu = fromEntityMenu and c.entityMenu or c.menu
        if not menu then return false, 'no menu open' end
        for _, it in ipairs(menu.items or {}) do
            if it.label == label or (type(label) == 'function' and label(it)) then
                if it.disabled or it.header or not it.command then return false, 'that option cannot be chosen' end
                local line = it.command:gsub('{([%w_]+)}', function(k) return values and values[k] ~= nil and tostring(values[k]) or '' end)
                line = line:gsub('%s+$', '')
                if fromEntityMenu then c.entityMenu = nil else c.menu = nil end
                W.command(src, line)
                return true, line
            end
        end
        return false, 'no option ' .. tostring(label)
    end

    function W.noted(src, pattern)
        local p = W.players[src]
        for _, n in ipairs(p and p.notes or {}) do if n.text:find(pattern) then return n end end
        return nil
    end
    function W.saidInChat(src, pattern)
        local p = W.players[src]
        for _, line in ipairs(p and p.chat or {}) do if line:find(pattern) then return line end end
        return nil
    end
    function W.clearNotes(src)
        local p = W.players[src]
        if p then p.notes, p.chat = {}, {} end
    end

    function W.export(rname, fname, ...)
        local r = W.res[rname]
        return r.exports[fname](...)
    end
    function W.config(rname) return W.res[rname].env.Config end

    for _, n in ipairs(names) do W.start(n, false) end
    return W
end

return World
