-- Runs orp-jobcenter's server script against stub natives and a fake orp-core.
-- usage: luajit tests/stub_run.lua <path to resources/[orp]/orp-jobcenter>   (LuaJIT or Lua 5.1: uses setfenv)
local dir = assert(arg[1], 'usage: luajit tests/stub_run.lua <orp-jobcenter folder>')
local passes, failures = 0, 0
local function check(ok, what)
    if ok then passes = passes + 1; print('PASS ' .. what) else failures = failures + 1; print('FAIL ' .. what) end
end

local function deepcopy(v)
    if type(v) ~= 'table' then return v end
    local o = {}
    for k, x in pairs(v) do o[deepcopy(k)] = deepcopy(x) end
    return o
end

local JOBS = {
    unemployed = { label = 'Unemployed', grades = { [0] = { name = 'none', label = 'Unemployed', salary = 0 } } },
    taxi = { label = 'Taxi', grades = { [0] = { name = 'driver', label = 'Driver', salary = 50 } } },
    mechanic = { label = 'Mechanic', grades = { [0] = { name = 'apprentice', label = 'Apprentice', salary = 60 } } },
    police = { label = 'Police', grades = { [0] = { label = 'Cadet', salary = 80 }, [1] = { label = 'Officer', salary = 100 },
        [2] = { label = 'Sergeant', salary = 120 }, [3] = { label = 'Chief', salary = 200, boss = true } } },
}

local function newWorld(store, before)
    local W = { kvp = store or {}, pdata = {}, players = {}, chars = {}, job = {}, inZone = {}, notes = {}, chat = {}, cmds = {}, events = {}, exports = {}, menus = {} }
    local S = { pairs = pairs, ipairs = ipairs, next = next, type = type, tostring = tostring, tonumber = tonumber, math = math, string = string,
        table = table, os = os, pcall = pcall, error = error, print = function() end, select = select, rawget = rawget }
    S._G = S
    local function idOf(p) if type(p) == 'number' then return W.chars[p] end return p end
    S.GetResourceKvp = function(k) return deepcopy(W.kvp[k]) end
    S.SetResourceKvp = function(k, v) W.kvp[k] = deepcopy(v) end
    S.DeleteResourceKvp = function(k) W.kvp[k] = nil end
    S.UpdateResourceKvp = function(k, fn) W.kvp[k] = deepcopy(fn(deepcopy(W.kvp[k]))) return deepcopy(W.kvp[k]) end
    S.GetPlayerData = function(p, k) return deepcopy((W.pdata[idOf(p)] or {})[k]) end
    S.SetPlayerData = function(p, k, v) local id = idOf(p) W.pdata[id] = W.pdata[id] or {} W.pdata[id][k] = deepcopy(v) end
    S.DeletePlayerData = function(p, k) local id = idOf(p) if W.pdata[id] then W.pdata[id][k] = nil end end
    S.GetPlayerCharacterId = function(src) return W.chars[src] end
    S.GetPlayer = function(src) return W.players[src] and deepcopy(W.players[src]) or nil end
    S.IsPlayerInZone = function(src, zone) return W.inZone[src] == zone end
    S.AddZone = function() end
    S.Notify = function(src, text, opts) W.notes[#W.notes + 1] = { src = src, text = text, type = opts and opts.type } end
    S.SendChatMessage = function(src, text) W.chat[#W.chat + 1] = { src = src, text = text } end
    S.RegisterCommand = function(name, fn) W.cmds[name] = fn end
    S.AddEventHandler = function(name, fn) W.events[name] = W.events[name] or {}; table.insert(W.events[name], fn) end
    S.GetCurrentResourceName = function() return 'orp-jobcenter' end
    local function jobInfo(id)
        local j = W.job[id] or { name = 'unemployed', grade = 0 }
        local def = JOBS[j.name]
        local g = def.grades[j.grade]
        return { name = j.name, grade = j.grade, label = def.label, gradeLabel = g.label, salary = g.salary, boss = g.boss == true }
    end
    local core = {
        GetOnlinePlayers = function() local t = {} for src, id in pairs(W.chars) do t[#t + 1] = { source = src, id = id } end return t end,
        GetCharacter = function(_, p) local id = idOf(p) return id and W.job[id] and { name = 'Char ' .. id } or nil end,
        GetJob = function(_, p) return jobInfo(idOf(p)) end,
        GetJobs = function() return deepcopy(JOBS) end,
        SetJob = function(_, p, job, grade)
            local id = idOf(p)
            if not JOBS[job] or not JOBS[job].grades[tonumber(grade)] then return false, 'unknown job or grade' end
            local old = W.job[id]
            W.job[id] = { name = job, grade = tonumber(grade) }
            for _, fn in ipairs(W.events['orp:jobChanged'] or {}) do fn(p, job, grade, old and old.name, old and old.grade) end
            return true
        end,
    }
    S.exports = setmetatable({}, {
        __index = function(_, res)
            if res == 'orp-core' then return core end
            if res == 'orp-target' then return { OpenMenu = function(_, src, m) W.menus[#W.menus + 1] = m return true end } end
            error('no running resource ' .. tostring(res))
        end,
        __call = function(_, name, fn) W.exports[name] = fn end,
    })
    local cfgEnv = {}
    local cf = assert(loadfile(dir .. '/config.default.lua'))
    setfenv(cf, cfgEnv); cf()
    cfgEnv.Config.PublicJobs = { { job = 'taxi', grade = 0 }, { job = 'mechanic', grade = 0 } }
    S.Config = cfgEnv.Config
    local f = assert(loadfile(dir .. '/server/main.lua'))
    setfenv(f, S); f()
    function W.join(src, id, job, grade) W.players[src] = { source = src, name = 'P' .. src, position = { x = 0, y = 0, z = 0 } } W.chars[src] = id W.job[id] = { name = job or 'unemployed', grade = grade or 0 } end
    function W.clock(sec) os.time = function() return sec end end
    W.clock(50000)
    if before then before(W) end
    for _, fn in ipairs(W.events.onResourceStart or {}) do fn('orp-jobcenter', store ~= nil) end
    function W.cmd(src, name, ...) W.cmds[name](src, { ... }) end
    function W.press(src, id) for _, fn in ipairs(W.events.interactionPressed or {}) do fn({ source = src }, id) end end
    function W.stop() for _, fn in ipairs(W.events.onResourceStop or {}) do fn('orp-jobcenter') end end
    function W.noted(src, pat, kind)
        for _, n in ipairs(W.notes) do
            if n.src == src and n.text:find(pat, 1, true) and (kind == nil or n.type == kind) then return true end
        end
        return false
    end
    return W
end

-- 1. taking and quitting a public job, with notifications and the cooldown
do
    local W = newWorld()
    W.join(1, '1001')
    W.inZone[1] = 'jobcenter_navezgane'
    W.cmd(1, 'takejob', 'taxi')
    check(W.job['1001'].name == 'taxi' and W.noted(1, 'You now work as Taxi', 'success'), 'takejob: hired, told as a notification')
    W.cmd(1, 'takejob', 'mechanic')
    check(W.job['1001'].name == 'taxi' and W.noted(1, 'take a new job in 30 min', 'error'), 'takejob: the cooldown says how long')
    W.cmd(1, 'quitjob')
    check(W.job['1001'].name == 'unemployed' and W.noted(1, 'You quit your job as Taxi', 'success'), 'quitjob: told as a notification')
    W.inZone[1] = nil
    W.cmd(1, 'takejob', 'taxi')
    check(W.noted(1, 'Go to the Job Centre', 'error'), 'takejob: only at the job centre')
end

-- 2. the menu: a hired job is quit first, the cooldown shows on the jobs
do
    local W = newWorld()
    W.join(1, '1001', 'police', 1)
    W.press(1, 'jc_jobcenter_navezgane')
    local m = W.menus[#W.menus]
    check(m.items[1].disabled == true and m.items[1].description == 'Quit your job as Police first', 'menu: police see they must quit first')
    W.job['1001'] = { name = 'unemployed', grade = 0 }
    W.pdata['1001'] = { jobcenter = { taken = 50000 - 60, job = 'taxi' } }
    W.press(1, 'jc_jobcenter_navezgane')
    m = W.menus[#W.menus]
    check(m.items[2].disabled == true and m.items[2].description:find('29 min', 1, true) ~= nil, 'menu: the cooldown shows on the jobs')
end

-- 3. a boss hires: the offer is a notification and survives an ensure
do
    local W = newWorld()
    W.join(1, '1001', 'police', 3); W.join(2, '2002')
    W.cmd(1, 'hire', '2', '1')
    check(W.noted(2, 'offers you a job as Police, Officer') and W.noted(1, 'Offer sent', 'success'), 'hire: both told as notifications')
    W.stop()
    local W2 = newWorld(W.kvp, function(w) w.join(1, '1001', 'police', 3); w.join(2, '2002') end)
    W2.cmd(2, 'acceptjob')
    check(W2.job['2002'].name == 'police' and W2.job['2002'].grade == 1 and W2.noted(1, 'accepted your job offer', 'success'), 'hire: the offer survives an ensure')
    W2.cmd(1, 'promote', '2')
    check(W2.job['2002'].grade == 2 and W2.noted(2, 'promoted to Sergeant', 'success'), 'promote: told as a notification')
    W2.cmd(1, 'promote', '2')
    check(W2.job['2002'].grade == 2 and W2.noted(1, 'below your own grade', 'error'), 'promote: never up to the boss')
    W2.cmd(1, 'fire', '2')
    check(W2.job['2002'].name == 'unemployed' and W2.noted(2, 'You have been fired', 'error'), 'fire: told as a notification')
end

-- 4. an expired offer is not kept
do
    local W = newWorld()
    W.join(1, '1001', 'police', 3); W.join(2, '2002')
    W.cmd(1, 'hire', '2', '0')
    W.stop()
    local W2 = newWorld(W.kvp, function(w) w.clock(50000 + 500); w.join(1, '1001', 'police', 3); w.join(2, '2002') end)
    W2.cmd(2, 'acceptjob')
    check(W2.job['2002'].name == 'unemployed' and W2.noted(2, 'Not hired', 'error'), 'offers: an expired offer is not taken back')
end

print(('%d passed, %d failed'):format(passes, failures))
os.exit(failures == 0 and 0 or 1)
