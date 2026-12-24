-- What the roleplay costs the server per second: every resource of this folder in tests/world.lua, a minute of town
-- life with the given numbers of players (players walk about, police, EMS and mechanics are on duty, a phone is
-- opened, a text and a 911 call are sent). Per resource and second: script time and garbage (LuaJIT, so only to
-- compare: Day8's interpreter is slower), timer and thread wakeups, database reads and writes (and writes that left
-- the value as it was), events to everybody and to one player, bytes sent, export calls into it, local events.
-- usage: luajit tests/budget.lua <resources/[orp] folder> [players ...]      (default: 1 20)
local root = assert(arg[1], 'usage: luajit tests/budget.lua <resources/[orp] folder> [players ...]')
local World = dofile(root .. '/tests/world.lua')
local Client = dofile(root .. '/tests/client_world.lua')

local counts = {}
for i = 2, #arg do counts[#counts + 1] = tonumber(arg[i]) end
if #counts == 0 then counts = { 1, 20 } end

-- orp-core and the resources others need at start first, then the rest in name order
local ORDER = { 'orp-core', 'orp-ui', 'orp-logs', 'orp-items', 'orp-target', 'orp-dispatch', 'orp-power' }
do
    local seen = {}
    for _, n in ipairs(ORDER) do seen[n] = true end
    local p = io.popen('ls -d "' .. root .. '"/orp-*')
    for line in p:lines() do
        local n = line:match('(orp%-[%w%-]+)$')
        if n and not seen[n] then ORDER[#ORDER + 1] = n seen[n] = true end
    end
    p:close()
end

-- who plays: in a town of twenty, four police, three EMS and two mechanics on duty; the others have no job
local JOBS = { [2] = 'police', [5] = 'police', [8] = 'police', [11] = 'police', [3] = 'ambulance', [6] = 'ambulance',
    [9] = 'ambulance', [4] = 'mechanic', [7] = 'mechanic' }

local function town(n)
    local W = World.new(root, ORDER, { voice = true, seed = 8 })
    W.json = World.json
    -- player 1's own game runs the client scripts
    local C = Client.attach(W, 1, root, ORDER)
    local core = W.config('orp-core')
    local around = core.Jobs.police.duty.point
    W.pdata['orp-core'] = W.pdata['orp-core'] or {}
    W.kvp['orp-identity'].names = W.kvp['orp-identity'].names or {}
    for src = 1, n do
        local steam = ('765611980000020%02d'):format(src)
        local job = JOBS[src] or 'unemployed'
        local duty = core.Jobs[job] and core.Jobs[job].duty
        local at = duty and duty.point or { x = around.x + 6 * src, y = around.y, z = around.z + 4 }
        local first, last = 'Player' .. src, 'Town'
        W.pdata['orp-core'][steam] = { character = { v = 1, name = first .. ' ' .. last, firstname = first, lastname = last,
            dob = '1990-04-12', job = { name = job, grade = 1 }, accounts = { cash = 100, bank = 3000, black = 0 },
            created = W.clock() - 86400 } }
        W.kvp['orp-identity'].names[(first .. ' ' .. last):lower()] = steam
        W.kvp['orp-spawn']['lastpos:' .. steam] = World.json.encode({ x = at.x, y = at.y, z = at.z + 3 })
        W.saved[steam] = { x = at.x, y = at.y, z = at.z + 3 }
        W.join(src, steam, first)
    end
    W.run(3000)
    for src = 1, n do W.send(src, 'orp-identity:play', 1) end
    W.run(1000)
    for src = 1, n do W.send(src, 'orp-spawn:choose', 'last') end
    W.run(4000)
    for src = 1, n do
        local job = JOBS[src]
        local duty = job and core.Jobs[job].duty
        if duty then
            W.moveTo(src, { x = duty.point.x, y = duty.point.y, z = duty.point.z })
            W.press(src, 'orp-core', 'duty_' .. job)
        elseif job then
            W.command(src, 'duty')   -- a job without a duty point clocks in anywhere
        end
    end
    W.run(10000)
    return W, C
end

local function minute(W, n)
    local errorsBefore = #W.errors
    local number2 = n >= 2 and W.export('orp-phone', 'GetPhoneNumber', 2) or nil
    collectgarbage('collect')
    collectgarbage('stop')
    W.meter = {}
    local standing = nil
    local step = 0
    for t = 1, 60 do
        -- player 1 stands for half a minute, then walks and turns (1.5 m and 4 degrees a second, in steps of 0.1 s)
        if t == 31 then standing = W.meter W.meter = {} end
        if t % 2 == 0 then
            for src = 2, n do   -- player 1 stands still: talking, waiting, looking around
                local p = W.players[src]
                if p then
                    step = step + 1
                    local dx = ((src + t) % 3 - 1) * 3
                    local dz = ((src * 7 + t) % 3 - 1) * 3
                    W.moveTo(src, { x = p.position.x + dx, y = p.position.y, z = p.position.z + dz })
                end
            end
        end
        if t == 5 then W.send(1, 'orp-phone:open') end
        if t == 9 then W.send(1, 'orp-phone:closed') end
        if t == 12 and number2 then W.send(1, 'orp-phone:sms', number2, 'see you at the station') end
        if t == 30 then W.send(1, 'orp-phone:callService', 'police', 'a car is on fire near the station') end
        if t == 40 then W.send(1, 'orp-voice:range') end
        if t > 30 then
            for _ = 1, 10 do
                local p = W.players[1]
                if p then
                    p.heading = ((p.heading or 0) + 0.4) % 360
                    W.moveTo(1, { x = p.position.x + 0.15, y = p.position.y, z = p.position.z })
                end
                W.run(100)
            end
        else
            W.run(1000)
        end
    end
    local walking = W.meter
    W.meter = nil
    collectgarbage('restart')
    -- the server's numbers over the whole minute; player 1's game in two halves
    local all = {}
    for _, m in ipairs({ standing, walking }) do
        for name, t in pairs(m) do
            all[name] = all[name] or {}
            for k, v in pairs(t) do all[name][k] = (all[name][k] or 0) + v end
        end
    end
    return all, #W.errors - errorsBefore, standing, walking
end

local COLS = {
    { 'ms', function(t) return (t.cpu or 0) * 1000 / 60 end, '%.3f' },
    { 'KB', function(t) return (t.kb or 0) / 60 end, '%.1f' },
    { 'wake', function(t) return (t.wake or 0) / 60 end, '%.1f' },
    { 'db read', function(t) return (t.dbRead or 0) / 60 end, '%.1f' },
    { 'db write', function(t) return (t.dbWrite or 0) / 60 end, '%.2f' },
    { 'unchanged', function(t) return (t.dbSame or 0) / 60 end, '%.2f' },
    { 'to all', function(t) return (t.toAll or 0) / 60 end, '%.2f' },
    { 'to one', function(t) return (t.toOne or 0) / 60 end, '%.2f' },
    { 'KB sent', function(t) return (t.sentBytes or 0) / 1024 / 60 end, '%.2f' },
    { 'exports in', function(t) return (t.exportIn or 0) / 60 end, '%.1f' },
    { 'local ev', function(t) return (t['local'] or 0) / 60 end, '%.1f' },
}

local CLIENT_COLS = {
    { 'ms', function(t) return (t.cpu or 0) * 1000 / 60 end, '%.3f' },
    { 'KB', function(t) return (t.kb or 0) / 60 end, '%.1f' },
    { 'wake', function(t) return (t.wake or 0) / 60 end, '%.1f' },
    { 'page msgs', function(t) return (t.page or 0) / 60 end, '%.2f' },
    { 'unchanged', function(t) return (t.pageSame or 0) / 60 end, '%.2f' },
    { 'page KB', function(t) return (t.pageBytes or 0) / 1024 / 60 end, '%.2f' },
    { 'to server', function(t) return (t.toServer or 0) / 60 end, '%.2f' },
    { 'local ev', function(t) return (t.clientLocal or 0) / 60 end, '%.1f' },
}

local function table_(title, rows, cols, totalName)
    print(title)
    print('')
    local head, line = { '| resource' }, { '|---' }
    for _, c in ipairs(cols) do head[#head + 1] = c[1] line[#line + 1] = '---:' end
    print(table.concat(head, ' | ') .. ' |')
    print(table.concat(line, '|') .. '|')
    local total = {}
    local function row(name, t)
        local cells = { '| ' .. name }
        for _, c in ipairs(cols) do cells[#cells + 1] = c[3]:format(c[2](t)) end
        print(table.concat(cells, ' | ') .. ' |')
    end
    for _, r in ipairs(rows) do
        row(r.name, r.t)
        for k, v in pairs(r.t) do if type(v) == 'number' then total[k] = (total[k] or 0) + v end end
    end
    row('**' .. totalName .. '**', total)
    print('')
end

local function clientRowsOf(m, seconds)
    local rows = {}
    for name, t in pairs(m) do
        local base = type(name) == 'string' and name:match('^(.-) %(client%)$')
        if base then
            local per = {}
            for k, v in pairs(t) do per[k] = v * 60 / seconds end   -- the columns divide by 60
            rows[#rows + 1] = { name = base, t = per }
        end
    end
    table.sort(rows, function(a, b)
        local pa, pb = (a.t.page or 0), (b.t.page or 0)
        if pa ~= pb then return pa > pb end
        return (a.t.cpu or 0) > (b.t.cpu or 0)
    end)
    return rows
end

local function report(n, m, errors, C, standing, walking)
    local rows, total = {}, {}
    for name, t in pairs(m) do
        if name ~= 'events' and name ~= 'writes' and not name:match(' %(client%)$') then
            rows[#rows + 1] = { name = name, t = t }
            for k, v in pairs(t) do total[k] = (total[k] or 0) + v end
        end
    end
    table.sort(rows, function(a, b) return (a.t.cpu or 0) > (b.t.cpu or 0) end)
    print(('### %d player%s, a minute of town life (per second; simulation)'):format(n, n == 1 and '' or 's'))
    print('')
    local head, line = { '| resource' }, { '|---' }
    for _, c in ipairs(COLS) do head[#head + 1] = c[1] line[#line + 1] = '---:' end
    print(table.concat(head, ' | ') .. ' |')
    print(table.concat(line, '|') .. '|')
    local function row(name, t)
        local cells = { '| ' .. name }
        for _, c in ipairs(COLS) do cells[#cells + 1] = c[3]:format(c[2](t)) end
        print(table.concat(cells, ' | ') .. ' |')
    end
    for _, r in ipairs(rows) do row(r.name, r.t) end
    row('**all**', total)
    print('')
    local evs = {}
    for k, v in pairs(m.events or {}) do evs[#evs + 1] = { k = k, v = v } end
    table.sort(evs, function(a, b) return a.v > b.v end)
    print('Messages to players a second, most first: ' .. (#evs == 0 and 'none' or ''))
    for i = 1, math.min(12, #evs) do print(('- %s: %.2f'):format(evs[i].k, evs[i].v / 60)) end
    print('')
    local ws = {}
    for k, v in pairs(m.writes or {}) do ws[#ws + 1] = { k = k, v = v } end
    table.sort(ws, function(a, b) return a.v > b.v end)
    print('Database writes a second, most first: ' .. (#ws == 0 and 'none' or ''))
    for i = 1, math.min(12, #ws) do print(('- %s: %.2f'):format(ws[i].k, ws[i].v / 60)) end
    print('')
    table_('Player 1\'s game, standing still (30 s), per second; simulation:', clientRowsOf(standing, 30), CLIENT_COLS, 'all')
    table_('Player 1\'s game, walking and turning (30 s), per second; simulation:', clientRowsOf(walking, 30), CLIENT_COLS, 'all')
    local ps = {}
    for k, v in pairs(C.page) do ps[#ps + 1] = { k = k, v = v } end
    table.sort(ps, function(a, b) return a.v > b.v end)
    print('Page messages a second, most first (the whole run of the town, not only the minute): ')
    for i = 1, math.min(12, #ps) do print(('- %s: %d'):format(ps[i].k, ps[i].v)) end
    print('')
    local miss = {}
    for k, v in pairs(C.missing) do miss[#miss + 1] = k .. ' ' .. v end
    table.sort(miss)
    print('Game natives the fake game does not have (calls): ' .. (#miss == 0 and 'none' or table.concat(miss, ', ')))
    print('')
    print(('Script errors in the minute: %d server; client errors in the whole run: %d'):format(errors, #C.errors))
    for i = 1, math.min(5, #C.errors) do print('  ' .. C.errors[i]:match('^[^\n]*'):sub(1, 220)) end
    print('')
end

for _, n in ipairs(counts) do
    local W, C = town(n)
    local m, errors, standing, walking = minute(W, n)
    report(n, m, errors, C, standing, walking)
end
