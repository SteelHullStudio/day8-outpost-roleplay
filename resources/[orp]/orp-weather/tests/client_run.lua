-- The client script: the page always shows the weather there is, and a look at a player who stands still is cheap.
-- usage: luajit tests/client_run.lua <orp-weather folder>
local dir = assert(arg[1], 'usage: luajit tests/client_run.lua <orp-weather folder>')
local passes, failures = 0, 0
local function check(ok, what) if ok then passes = passes + 1 print('PASS ' .. what) else failures = failures + 1 print('FAIL ' .. what) end end

local function world()
    local me = { x = 100, y = 50, z = 100, h = 10, there = true }
    local sky = { roof = false, biomes = { pine_forest = { temp = 60, rain = 0, snow = 0, fog = 0.1, cloud = 20, wind = 3 }, desert = { temp = 95, rain = 0, snow = 0, fog = 0.2, cloud = 5, wind = 8 } } }
    return me, sky, function(x) return x < 200 and 'pine_forest' or 'desert' end
end
local function natives(S, C, me, sky, biomeAt, new)
    S.GetGameTimer = function() return C.now end
    S.PlayerPedId = function() C.calls = C.calls + 1 return me.there and 7 or nil end
    S.GetEntityCoords = function() C.calls = C.calls + 1 return { x = me.x, y = me.y, z = me.z } end
    S.GetEntityHeading = function() C.calls = C.calls + 1 return me.h end
    S.GetBiomeAt = function(x) C.calls = C.calls + 1 return biomeAt(x) end
    S.GetBiomeWeather = function(b) C.tables = C.tables + 1 local t = {} for k, v in pairs(sky.biomes[b]) do t[k] = v end return t end
    S.GetWindAt = function(x) C.tables = C.tables + 1 return { speed = sky.biomes[biomeAt(x)].wind, dir = 90, gust = 0 } end
    S.IsUnderRoof = function() C.calls = C.calls + 1 return sky.roof end
    S.GetSkyExposure = function() return sky.roof and 0 or 1 end
    S.GetWeatherForecast = function() return { { hour = 1 }, { hour = 2 } } end
    if new then
        local told = {}
        S.GetPlayerPlace = function(moved, turned)
            local key = moved .. ' ' .. turned
            if not me.there then return nil end
            local t = told[key]
            local turn = t and math.abs(((me.h - t.h + 540) % 360) - 180)
            if t and (me.x - t.x) ^ 2 + (me.y - t.y) ^ 2 + (me.z - t.z) ^ 2 <= moved * moved and turn <= turned then return false end
            told[key] = { x = me.x, y = me.y, z = me.z, h = me.h }
            return me.x, me.y, me.z, me.h
        end
    end
end

for _, new in ipairs({ true, false }) do
    local day8 = new and ' (with GetPlayerPlace)' or ' (older Day8)'
    local C = { now = 0, calls = 0, tables = 0, net = {}, on = {}, cbs = {}, sent = 0 }
    local page, co = nil, nil
    local S = setmetatable({}, { __index = _G })
    S._G = S S.print = function() end
    local me, sky, biomeAt = world()
    natives(S, C, me, sky, biomeAt, new)
    S.SendNUIMessage = function(m) if m.action == 'weather' then C.sent = C.sent + 1 page = {} for k, v in pairs(m) do page[k] = v end end end
    S.AddEventHandler = function(n, fn) C.on[n] = fn end
    S.RegisterNetEvent = function(n, fn) C.net[n] = fn end
    S.RegisterNUICallback = function(n, fn) C.cbs[n] = fn end
    S.TriggerServerEvent = function() end
    S.GetCurrentResourceName = function() return 'orp-weather' end
    S.CreateThread = function(fn) co = coroutine.create(fn) end
    S.Wait = function(ms) coroutine.yield(ms) end
    for _, f in ipairs({ '/config.default.lua', '/client/main.lua' }) do local c = assert(loadfile(dir .. f)) setfenv(c, S) c() end
    local wake = 0
    local function run(ms) local to = C.now + ms while C.now < to do C.now = C.now + 250 if C.now >= wake then local ok, w = coroutine.resume(co) assert(ok, w) wake = C.now + w end end end
    me.there = false
    if C.on['orp:characterReady'] then C.on['orp:characterReady']() end
    run(3000) check(page == nil, 'no player yet: nothing' .. day8)
    me.there = true run(2000) check(page and page.temp == 60 and page.wind == 3, 'the first look tells the weather' .. day8)
    local n = C.sent run(20000) check(C.sent == n, 'the same weather is not sent again' .. day8)
    C.calls, C.tables = 0, 0 run(20000) check(C.tables <= 22, 'standing still the weather is read every second look (' .. C.tables .. ' tables in 20 s)' .. day8)
    sky.roof = true run(1000) check(page.sheltered == true, 'a roof shows within a second' .. day8)
    sky.roof = false run(1000) check(page.sheltered == false, 'and gone again' .. day8)
    n = C.sent me.x = 300 run(1000) check(page.temp == 95 and page.precip == 'none' and C.sent == n + 1, 'another biome shows with the next look' .. day8)
    C.net['d8-weather:syncState']({ biomes = { desert = { precip = 'sandstorm', temp = 99, phenomena = { mirage = true } } }, events = { { biome = 'desert', kind = 'sandstorm', remainingSec = 90 } } })
    run(1000) check(page.precip == 'sandstorm' and page.temp == 99 and page.phenomena.mirage and page.event.left == 90, 'a new state of d8-weather shows with the next look' .. day8)
    C.net['d8-weather:syncState']({ biomes = {}, events = { { biome = 'desert', kind = 'sandstorm', remainingSec = 60 } } })
    run(1000) check(page.event.left == 60 and page.precip == 'none', 'also when only the time left changed' .. day8)
    n = C.sent C.cbs.ready({}, function() end) run(1000) check(C.sent == n + 1, 'the page opened again: everything again' .. day8)
    math.randomseed(4) local bad = 0
    for _ = 1, 400 do
        local r = math.random(5)
        if r == 1 then sky.roof = not sky.roof elseif r == 2 then me.x = math.random(100, 300) elseif r == 3 then sky.biomes.desert.wind = math.random(20) elseif r == 4 then sky.biomes.pine_forest.temp = math.random(20, 90) end
        run(2000)
        local b = sky.biomes[biomeAt(me.x)]
        if page.sheltered ~= sky.roof or page.temp ~= b.temp or page.wind ~= b.wind then bad = bad + 1 end
    end
    check(bad == 0, '400 made-up changes: two seconds later the page shows what there is (' .. bad .. ' wrong)' .. day8)
end
print(('%d passed, %d failed'):format(passes, failures))
os.exit(failures == 0 and 0 or 1)
