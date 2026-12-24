-- What the roleplay writes and sends for nothing, played through the real server files (tests/world.lua, with its
-- meter): a position that did not change, an empty jail field. What changes is still saved as before.
-- usage: luajit tests/budget_test.lua <resources/[orp] folder>   (LuaJIT or Lua 5.1: uses setfenv)
local root = assert(arg[1], 'usage: luajit tests/budget_test.lua <resources/[orp] folder>')
local World = dofile(root .. '/tests/world.lua')

local passes, failures = 0, 0
local function check(ok, what)
    if ok then passes = passes + 1; print('PASS ' .. what) else failures = failures + 1; print('FAIL ' .. what) end
end

local ORDER = { 'orp-core', 'orp-ui', 'orp-identity', 'orp-spawn', 'orp-police' }

local function town()
    local W = World.new(root, ORDER, {})
    W.pdata['orp-core'] = W.pdata['orp-core'] or {}
    W.kvp['orp-identity'].names = W.kvp['orp-identity'].names or {}
    local function enter(src)
        local steam = ('765611980000030%02d'):format(src)
        local at = { x = 100 + 10 * src, y = 60, z = 200 }
        local first = 'Walker' .. src
        W.pdata['orp-core'][steam] = { character = { v = 1, name = first .. ' Town', firstname = first, lastname = 'Town',
            dob = '1990-04-12', job = { name = 'unemployed', grade = 0 }, accounts = { cash = 100, bank = 3000, black = 0 },
            created = W.clock() - 86400 } }
        W.kvp['orp-identity'].names[(first .. ' town'):lower()] = steam
        W.kvp['orp-spawn']['lastpos:' .. steam] = World.json.encode({ x = at.x, y = at.y, z = at.z })
        W.saved[steam] = { x = at.x, y = at.y, z = at.z }
        W.join(src, steam, first)
        W.run(3000)
        W.send(src, 'orp-identity:play', 1)
        W.run(1000)
        W.send(src, 'orp-spawn:choose', 'last')
        W.run(4000)
        return steam
    end
    return W, enter
end

local function writes(W, pattern)
    local n = 0
    for k, v in pairs(W.meter and W.meter.writes or {}) do if k:find(pattern) then n = n + v end end
    return n
end

-- 1. orp-spawn: a player standing still is not written again every 15 s; one who walks is, and so is where one leaves
do
    local W, enter = town()
    local still, walker = enter(1), enter(2)
    W.run(20000)
    W.meter = {}
    local p2 = W.players[2]
    for _ = 1, 12 do
        W.moveTo(2, { x = p2.position.x + 2, y = p2.position.y, z = p2.position.z })
        W.run(5000)
    end
    local standing = writes(W, '^orp%-spawn lastpos')
    check(writes(W, '^orp%-spawn lastpos:.*unchanged') == 0, 'spawn: no position is written that did not change')
    check(standing >= 3 and standing <= 5, 'spawn: in a minute only the walker is written, every 15 s (' .. standing .. ' writes)')
    local saved = World.json.decode(W.kvp['orp-spawn']['lastpos:' .. walker])
    check(saved and math.abs(saved.x - p2.position.x) <= 10, 'spawn: the walker\'s saved position follows him')
    -- the one who stood still moves a little and leaves: where he stands now is saved
    local p1 = W.players[1]
    W.moveTo(1, { x = p1.position.x + 3, y = p1.position.y, z = p1.position.z })
    local at = { x = p1.position.x, z = p1.position.z }
    W.leave(1)
    W.run(100)
    saved = World.json.decode(W.kvp['orp-spawn']['lastpos:' .. still])
    check(saved and math.abs(saved.x - at.x) < 0.25 and math.abs(saved.z - at.z) < 0.25, 'spawn: where a player leaves is saved')
    W.meter = nil
    check(#W.errors == 0, 'spawn: no script errors')
    for i = 1, math.min(3, #W.errors) do print('  ' .. W.errors[i]:match('^[^\n]*')) end
end

-- 2. orp-police: the jail minute touches only who is in jail; their time still runs down and is saved each minute
do
    local W, enter = town()
    local a = enter(1)
    enter(2)
    enter(3)
    W.pdata['orp-police'] = W.pdata['orp-police'] or {}
    W.pdata['orp-police'][a] = W.pdata['orp-police'][a] or {}
    W.pdata['orp-police'][a].jail = { remaining = 300, total = 300, reason = 'test', by = 'Officer', t = W.clock() }
    W.meter = {}
    W.run(125000)
    check(writes(W, '^orp%-police player jail.*unchanged') == 0, 'police: no empty jail field is written')
    local j = W.pdata['orp-police'][a].jail
    check(j and j.remaining <= 240 and j.remaining >= 180, 'police: the jailed player\'s time runs down and is saved (' .. tostring(j and j.remaining) .. ' s left)')
    check(writes(W, '^orp%-police player jail') >= 2, 'police: written every minute for the one in jail')
    W.meter = nil
    check(#W.errors == 0, 'police: no script errors')
    for i = 1, math.min(3, #W.errors) do print('  ' .. W.errors[i]:match('^[^\n]*')) end
end

print(('%d passed, %d failed'):format(passes, failures))
if failures > 0 then os.exit(1) end
