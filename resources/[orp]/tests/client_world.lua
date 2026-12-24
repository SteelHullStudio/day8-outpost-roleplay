-- One player's game for tests/world.lua: the client scripts of the resources run against the world's clock and get
-- what the server sends that player. The game itself is faked: the player's position from the world, a page that
-- counts what it is sent (and answers 'ready' once, as a loaded page does), no keys pressed. A native that is not
-- here returns nothing, so code that looks a native up with rawget sees an older game.
-- usage: local Client = dofile(root .. '/tests/client_world.lua'); local c = Client.attach(W, src, root, names)
local Client = {}

local FRAME = 16   -- ms: a game at about 60 frames a second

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

-- the client files of a resource in the order its resource.lua lists them (shared, then client)
local function clientFiles(dir)
    local m = {}
    local f = loadfile(dir .. '/resource.lua')
    if f then
        setfenv(f, setmetatable({}, { __index = function(_, k) return function(v) m[k] = v return function() end end end }))
        pcall(f)
    end
    local out = {}
    local function expand(list)
        if type(list) == 'string' then list = { list } end
        for _, entry in ipairs(type(list) == 'table' and list or {}) do
            local folder = entry:match('^(.-)/%*%.lua$')
            if folder then for _, x in ipairs(listFiles(dir .. '/' .. folder)) do out[#out + 1] = x end
            else out[#out + 1] = dir .. '/' .. entry end
        end
    end
    expand(m.shared_scripts or m.shared_script)
    local nShared = #out
    expand(m.client_scripts or m.client_script)
    if #out == nShared then return {} end
    return out
end

local function loadConfig(dir)
    local f = loadfile(dir .. '/config.default.lua')
    if not f then return {} end
    local cenv = setmetatable({}, { __index = { math = math, string = string, table = table, pairs = pairs, ipairs = ipairs,
        tostring = tostring, tonumber = tonumber } })
    setfenv(f, cenv)
    pcall(f)
    return cenv.Config or {}
end

function Client.attach(W, src, root, names)
    local json = W.json or dofile(root .. '/tests/world.lua').json
    local C = { res = {}, list = {}, errors = {}, page = {}, missing = {} }
    local handlers = {}    -- event -> { { r, fn } }
    local net = {}         -- event -> true when a client resource registered it as a net event

    local function fault(r, where, err) C.errors[#C.errors + 1] = r.name .. ' ' .. where .. ': ' .. tostring(err) end
    local function meter(key, r, n) if W.meterAdd then W.meterAdd(r.owner.name, key, n) end end

    local function call(r, where, fn, ...)
        local metered = W.meterEnter and W.meterEnter(r.owner.name)
        local ok, err = xpcall(fn, debug.traceback, ...)
        if metered then W.meterLeave() end
        if not ok then fault(r, where, err) end
        return ok, err
    end

    local function dispatch(name, args, fromServer)
        for _, h in ipairs({ unpack(handlers[name] or {}) }) do
            if not fromServer or h.r.net[name] then call(h.r, name, h.fn, unpack(args, 1, args.n or #args)) end
        end
    end

    -- what the server sends this player reaches the client scripts after the latency
    local toClient = W.toClient
    W.toClient = function(to, name, args)
        toClient(to, name, args)
        if to ~= src then return end
        W.schedule(W.LATENCY, function()
            if W.players[src] then dispatch(name, args, true) end
        end, 'client ' .. name)
    end

    local function newEnv(r)
        local env = {}
        for _, k in ipairs({ 'pairs', 'ipairs', 'next', 'type', 'tostring', 'tonumber', 'pcall', 'xpcall', 'error', 'select',
            'rawget', 'rawset', 'rawequal', 'setmetatable', 'getmetatable', 'assert', 'unpack' }) do env[k] = _G[k] end
        env.math, env.string, env.coroutine = math, string, coroutine
        env.table = setmetatable({ unpack = unpack }, { __index = table })
        env.os = { time = function() return W.clock() end, clock = function() return W.now / 1000 end, date = function(f, t) return os.date(f, t or W.clock()) end }
        env.print = function(...)
            local parts = {}
            for i = 1, select('#', ...) do parts[#parts + 1] = tostring((select(i, ...))) end
            W.log[#W.log + 1] = 'client ' .. r.name .. ': ' .. table.concat(parts, ' ')
        end
        env.json = json
        env._G = env
        env.Config = loadConfig(r.dir)

        env.GetCurrentResourceName = function() return r.name end
        env.GetGameTimer = function() return W.now end
        env.PlayerPedId = function() local p = W.players[src] return p and p.entityId or -1 end
        env.PlayerId = function() return src end
        env.GetPlayerServerId = function() return src end
        env.GetEntityCoords = function(e)
            local p = W.players[src]
            if not p or e ~= p.entityId then return nil end
            return { x = p.position.x, y = p.position.y, z = p.position.z }
        end
        env.GetEntityHeading = function(e) local p = W.players[src] return p and e == p.entityId and (p.heading or 0) or nil end
        env.vector3 = function(x, y, z) return { x = x, y = y, z = z } end
        -- the core's radar scan: a slice of (2 r + 1)^2 cells around the player's block (made up, but the same for the
        -- same block) and the other players within r as dots
        env.GetRadarVoxels = function(radius)
            local p = W.players[src]
            if not p or p.entityId < 0 then return nil end
            local r = math.max(4, math.min(64, math.floor(tonumber(radius) or 28)))
            local cx, cy, cz = math.floor(p.position.x), math.floor(p.position.y), math.floor(p.position.z)
            local size, level = 2 * r + 1, {}
            for dz = -r, r do
                for dx = -r, r do level[#level + 1] = ((cx + dx) * 7 + (cz + dz) * 13) % 5 == 0 and 1 or 0 end
            end
            local entities = {}
            for s2, q in pairs(W.players) do
                if s2 ~= src and q.entityId >= 0 and math.abs(q.position.x - p.position.x) <= r and math.abs(q.position.z - p.position.z) <= r then
                    entities[#entities + 1] = { id = q.entityId, type = 'player', name = q.name, x = q.position.x, y = q.position.y,
                        z = q.position.z, yaw = 0, hostile = false, isPlayer = true }
                end
            end
            return { cx = cx, cy = cy, cz = cz, radius = r, size = size, levels = { level }, entities = entities }
        end

        env.AddEventHandler = function(ev, fn)
            handlers[ev] = handlers[ev] or {}
            table.insert(handlers[ev], { r = r, fn = fn })
        end
        env.RegisterNetEvent = function(ev, fn)
            r.net[ev] = true
            if type(fn) == 'function' then env.AddEventHandler(ev, fn) end
        end
        env.TriggerEvent = function(ev, ...) meter('clientLocal', r) dispatch(ev, { n = select('#', ...), ... }, false) end
        env.TriggerServerEvent = function(ev, ...)
            local args = { n = select('#', ...), ... }
            local ok, text = pcall(json.encode, { ... })
            meter('toServer', r)
            meter('toServerBytes', r, ok and #text or 0)
            W.send(src, ev, ...)
        end

        -- the page: every message is counted; one that is the same as the last of its kind changes nothing on it
        env.SendNUIMessage = function(msg)
            local ok, text = pcall(json.encode, msg)
            text = ok and text or tostring(msg)
            local kind = type(msg) == 'table' and tostring(msg.action or msg.type or '?') or '?'
            meter('page', r)
            meter('pageBytes', r, #text)
            local last = r.lastPage[kind]
            if last == text then meter('pageSame', r) end
            r.lastPage[kind] = text
            local key = r.name .. ' ' .. kind .. (last == text and ' (unchanged)' or '')
            C.page[key] = (C.page[key] or 0) + 1
        end
        env.SetNuiFocus = function(a) r.focus = a == true end
        env.IsNuiFocused = function() return false end
        env.RegisterNUICallback = function(name, fn) r.nui[name] = fn end
        env.RegisterCommand = function(name, fn) r.commands[name] = fn end
        env.RegisterKeyMapping = function() end
        env.Notify = function() meter('notify', r) end

        env.SetTimeout = function(ms, fn)
            W.schedule(ms, function() call(r, 'timer', fn) end, 'client ' .. r.name .. ' timer', r.owner)
        end
        env.CreateThread = function(fn)
            local co = coroutine.create(fn)
            local function step()
                local ok, ms = coroutine.resume(co)
                if not ok then fault(r, 'thread', ms) return end
                if coroutine.status(co) ~= 'dead' then W.schedule(math.max(FRAME, tonumber(ms) or 0), step, 'client ' .. r.name .. ' thread', r.owner) end
            end
            W.schedule(0, step, 'client ' .. r.name .. ' thread', r.owner)
        end
        env.Wait = function(ms) coroutine.yield(ms) end

        env.exports = setmetatable({}, {
            __call = function(_, ename, fn) r.exports[ename] = fn end,
            __index = function(_, target)
                local proxy = {}
                return setmetatable(proxy, { __index = function(_, fname)
                    return function(...)
                        local args = { n = select('#', ...), ... }
                        local first = (args.n > 0 and args[1] == proxy) and 2 or 1
                        local t = C.res[target]
                        if not t then error(("no running resource '%s' (for export %s)"):format(tostring(target), tostring(fname)), 2) end
                        local fn = t.exports[fname]
                        if not fn then error(("resource '%s' has no export '%s'"):format(target, tostring(fname)), 2) end
                        return fn(unpack(args, first, args.n))
                    end
                end })
            end,
        })

        -- anything else of the game is not there: it returns nothing (counted, to judge how real a number is)
        setmetatable(env, { __index = function(_, k)
            -- a native is named for what it does (GetX, SetX, IsX ...); a resource's own table (OrpLoot) is not one
            if type(k) == 'string' and (k:match('^Get%u') or k:match('^Set%u') or k:match('^Is%u') or k:match('^Has%u')
                or k:match('^Add%u') or k:match('^Remove%u') or k:match('^Clear%u') or k:match('^Play%u') or k:match('^Stop%u')
                or k:match('^Start%u') or k:match('^Create%u') or k:match('^Delete%u') or k:match('^Find%u') or k:match('^Draw%u')
                or k:match('^Request%u') or k:match('^Show%u') or k:match('^Hide%u') or k:match('^Toggle%u') or k:match('^Equip%u')
                or k:match('^Unequip%u') or k:match('^Move%u') or k:match('^Drop%u') or k:match('^Sort%u') or k:match('^Use%u')) then
                return function() C.missing[k] = (C.missing[k] or 0) + 1 return nil end
            end
            return nil
        end })
        return env
    end

    for _, name in ipairs(names) do
        local files = clientFiles(root .. '/' .. name)
        if #files > 0 then
            -- the owner's name sets the meter's row: 'name (client)'
            local r = { name = name, dir = root .. '/' .. name, net = {}, nui = {}, commands = {}, exports = {}, lastPage = {},
                owner = { name = name .. ' (client)', running = true } }
            r.env = newEnv(r)
            C.res[name] = r
            C.list[#C.list + 1] = r
            for _, file in ipairs(files) do
                local chunk, err = loadfile(file)
                if not chunk then fault(r, 'load', err) else
                    setfenv(chunk, r.env)
                    call(r, 'start', chunk)
                end
            end
        end
    end
    for _, r in ipairs(C.list) do dispatch('onClientResourceStart', { n = 2, r.name, false }, false) end

    -- the core's playerLocationChanged: turned 3 degrees, moved 2 m or the in-game minute changed (2.5 s, a 60 minute
    -- day), at most 10 times a second
    local lastLoc, lastMinute = nil, nil
    local function locationTick()
        local p = W.players[src]
        if p and p.entityId >= 0 then
            local h, minute = p.heading or 0, math.floor(W.now / 2500)
            local moved = not lastLoc or math.sqrt((p.position.x - lastLoc.x) ^ 2 + (p.position.z - lastLoc.z) ^ 2) >= 2
                or math.abs(h - lastLoc.h) >= 3
            if moved or minute ~= lastMinute then
                lastLoc, lastMinute = { x = p.position.x, z = p.position.z, h = h }, minute
                dispatch('playerLocationChanged', { n = 1, { heading = h, biome = 'pine_forest', hour = 8 + math.floor(minute / 60) % 24, minute = minute % 60 } }, false)
            end
        end
        W.schedule(100, locationTick, 'core location')
    end
    W.schedule(100, locationTick, 'core location')
    -- the pages load and say they are ready
    W.schedule(1500, function()
        for _, r in ipairs(C.list) do if r.nui.ready then call(r, 'nui ready', r.nui.ready, {}, function() end) end end
    end, 'pages ready')

    function C.nui(rname, cbname, data) local r = C.res[rname] if r and r.nui[cbname] then call(r, 'nui ' .. cbname, r.nui[cbname], data or {}, function() end) end end
    function C.command(rname, cname, ...) local r = C.res[rname] if r and r.commands[cname] then call(r, '/' .. cname, r.commands[cname], 0, { ... }) end end
    return C
end

return Client
