-- Runs orp-hud's client script against stub natives: the conditions list with the game's own buffs that take health
-- (hidden with the vanilla HUD), what the page and orp-minimap get, and the notification of what helps.
-- usage: luajit tests/stub_run.lua <path to resources/[orp]/orp-hud>   (LuaJIT or Lua 5.1: uses setfenv)
local dir = assert(arg[1], 'usage: luajit tests/stub_run.lua <orp-hud folder>')
local passes, failures = 0, 0
local function check(ok, what)
    if ok then passes = passes + 1; print('PASS ' .. what) else failures = failures + 1; print('FAIL ' .. what) end
end

local function newClient(opts)
    opts = opts or {}
    local C = { nui = {}, fired = {}, events = {}, notes = {}, buffs = opts.buffs }
    local S = { pairs = pairs, ipairs = ipairs, next = next, type = type, tostring = tostring, tonumber = tonumber, math = math,
        string = string, table = table, pcall = pcall, error = error, print = function() end, select = select, rawget = rawget, os = os }
    S._G = S
    S.SendNUIMessage = function(m) C.nui[#C.nui + 1] = m end
    S.TriggerEvent = function(name, ...) C.fired[#C.fired + 1] = { name = name, args = { ... } } end
    S.TriggerServerEvent = function() end
    S.AddEventHandler = function(name, fn) C.events[name] = C.events[name] or {}; table.insert(C.events[name], fn) end
    S.RegisterNetEvent = function(name, fn) S.AddEventHandler(name, fn) end
    S.RegisterCommand = function() end
    S.RegisterKeyMapping = function() end
    S.RegisterNUICallback = function(name, fn) C.callbacks = C.callbacks or {}; C.callbacks[name] = fn end
    C.now = 100000
    S.GetGameTimer = function() return C.now end
    if opts.day8 then S.SetNuiLocation = function(on) C.location = on end; S.SetNuiStats = function(on) C.stats = on end end
    S.CreateThread = function() end
    S.Wait = function() end
    S.IsNuiFocused = function() return false end
    S.GetCurrentResourceName = function() return 'orp-hud' end
    S.SetHudHidden = function() return true end
    S.SetHudComponentVisible = function() return true end
    S.Notify = function(text, o) C.notes[#C.notes + 1] = { text = text, type = o and o.type } end
    S.GetItemInfo = function(item) if item == 'medicalBandage' then return { label = 'Bandage' } end end
    S.GetPlayerBuffs = function() return C.buffs end
    local cfgEnv = {}
    local cf = assert(loadfile(dir .. '/config.default.lua'))
    setfenv(cf, cfgEnv); cf()
    S.Config = cfgEnv.Config
    if opts.config then opts.config(S.Config) end
    local f = assert(loadfile(dir .. '/client/main.lua'))
    setfenv(f, S); f()
    function C.fire(name, ...) for _, fn in ipairs(C.events[name] or {}) do fn(...) end end
    function C.list()
        for i = #C.nui, 1, -1 do if C.nui[i].action == 'conditions' then return C.nui[i].list end end
    end
    function C.count(action)
        local n = 0
        for _, m in ipairs(C.nui) do if m.action == action then n = n + 1 end end
        return n
    end
    function C.shown()
        for i = #C.fired, 1, -1 do if C.fired[i].name == 'orp-hud:conditionsShown' then return C.fired[i].args[1] end end
    end
    function C.noted(pat, kind)
        for _, n in ipairs(C.notes) do if n.text:find(pat, 1, true) and (kind == nil or n.type == kind) then return true end end
        return false
    end
    return C
end

local function find(list, name)
    for _, e in ipairs(list or {}) do if e.name == name then return e end end
end

-- 1. starving: on the HUD, marked, with what helps
do
    local C = newClient()
    C.fire('buffsChanged', { { name = 'buffStatusHungry03', label = 'Starving', kind = 'other', game = true, hidden = false } })
    local e = find(C.list(), 'buffStatusHungry03')
    check(e and e.label == 'Starving' and e.hurts == true and e.icon == 'foodCanChili', 'game buff: starving is listed, marked as taking health')
    check(C.noted('Starving: you lose health. Eat something.', 'error'), 'game buff: a notification says what helps')
    check(C.shown() == 1, 'game buff: orp-minimap hears how many lines the HUD shows')
end

-- 2. merged with what orp-health sends, in both orders
do
    local C = newClient()
    C.fire('buffsChanged', { { name = 'buffIsOnFire', label = 'On Fire', kind = 'other', game = true } })
    C.fire('orp-hud:conditions', { { name = 'bleeding', label = 'Bleeding', hurts = true } })
    local list = C.list()
    check(#list == 2 and list[1].name == 'bleeding' and list[2].name == 'buffIsOnFire' and C.shown() == 2,
        'merge: orp-health\'s list and the game buffs together')
    C.fire('orp-hud:conditions', {})
    check(#C.list() == 1 and C.shown() == 1, 'merge: orp-health\'s empty list leaves the game buff')
end

-- 3. a timer tick that changes nothing on screen sends nothing; a buff that goes away leaves the list
do
    local C = newClient()
    local b = { name = 'buffRadiation01', label = 'Radiation', kind = 'other', game = true, secondsLeft = 290 }
    C.fire('buffsChanged', { b })
    local n = C.count('conditions')
    b.secondsLeft = 280
    C.fire('buffsChanged', { b })
    check(C.count('conditions') == n, 'tick: 290 s and 280 s both show as 4m, nothing new for the page')
    b.secondsLeft = 239
    C.fire('buffsChanged', { b })
    check(C.count('conditions') == n + 1 and find(C.list(), 'buffRadiation01').left == 239, 'tick: a new minute is sent')
    C.fire('buffsChanged', {})
    check(#C.list() == 0 and C.shown() == 0, 'gone: the line leaves the HUD')
    C.fire('buffsChanged', { b })
    local count = 0
    for _, note in ipairs(C.notes) do if note.text:find('Radiation', 1, true) then count = count + 1 end end
    check(count == 2, 'gone: coming back is told again')
end

-- 4. the game's own injuries (when orp-health does not replace them) with the items the game says cure them; no
--    hidden buffs, no buffs of resources, nothing harmless
do
    local C = newClient()
    C.fire('buffsChanged', {
        { name = 'buffInjuryBleeding', label = 'Bleeding', kind = 'injury', game = true, cures = { 'medicalBandage' } },
        { name = 'buffSecret', label = 'Hidden', kind = 'injury', game = true, hidden = true },
        { name = 'orpCuffed', label = 'Cuffed', kind = 'injury', game = false },
        { name = 'buffElementWet', label = 'Wet', kind = 'other', game = true },
        { name = 'buffCoffee', label = 'Coffee', kind = 'other', game = true },
    })
    local list = C.list()
    check(#list == 1 and list[1].name == 'buffInjuryBleeding' and list[1].hurts == true, 'game injury: listed and marked; hidden, resource and harmless buffs are not')
    check(C.noted('Bleeding: you lose health. Helps: Bandage.', 'error'), 'game injury: the notification names the cure by its label')
end

-- 5. with the vanilla HUD shown, the game shows its buffs itself
do
    local C = newClient({ config = function(cfg) cfg.HideVanillaHud = false end })
    check(C.events.buffsChanged == nil, 'vanilla HUD on: no buff listener (Day8 checks buffs only while somebody listens)')
    C.fire('orp-hud:conditions', { bleeding = { name = 'bleeding', label = 'Bleeding' } })
    check(#C.list() == 1 and C.shown() == 1, 'vanilla HUD on: a list keyed by name still reaches the page as an array')
end

-- 6. buffs already on when the script starts (an ensure) are listed at once
do
    local C = newClient({ buffs = { { name = 'buffStatusThirsty03', label = 'Dehydrated', kind = 'other', game = true } } })
    check(find(C.list(), 'buffStatusThirsty03') ~= nil, 'ensure: buffs already on are listed at once')
end

-- 7. a Day8 that gives the page the location and tells buffs only when they come or go: no script runs while a player
--    walks, and a buff with an end goes to the page once, with what is left at that moment
do
    local C = newClient({ day8 = true })
    check(C.events.playerLocationChanged == nil and C.events.playerStatsChanged == nil and C.events.buffsChanged == nil and C.events.buffListChanged ~= nil, 'new Day8: no location event, no event every second')
    C.callbacks.ready({}, function() end)
    check(C.location == true and C.stats == true, 'new Day8: the page has the location and the stats from the moment it is ready')
    local b = { name = 'buffRadiation01', label = 'Radiation', kind = 'other', game = true, secondsLeft = 290 }
    C.fire('buffListChanged', { b })
    local e = find(C.list(), 'buffRadiation01')
    check(e and e.left == 290 and e.counts == true, 'new Day8: the page gets the seconds left and counts them down')
    C.now = C.now + 30000
    C.fire('orp-hud:conditions', { { name = 'bleeding', label = 'Bleeding' } })
    check(find(C.list(), 'buffRadiation01').left == 260, 'new Day8: half a minute later another list says 260, not 290 again')
    local n = C.count('conditions')
    b.secondsLeft = 260
    C.fire('buffListChanged', { b, { name = 'buffSecret', kind = 'other', hidden = true, game = true } })
    check(C.count('conditions') == n, 'new Day8: a hidden buff that comes is nothing for the page')
    b.secondsLeft = 300
    C.fire('buffListChanged', { b })
    check(C.count('conditions') == n + 1 and find(C.list(), 'buffRadiation01').left == 300, 'new Day8: renewed: sent again')
    C.now = C.now + 5000
    C.callbacks.ready({}, function() end)
    check(find(C.list(), 'buffRadiation01').left == 295, 'new Day8: a page that loads late hears what is left now')
    C.fire('buffListChanged', {})
    check(#C.list() == 1, 'new Day8: gone')
end

-- 8. an older Day8: as it was
do
    local C = newClient()
    C.fire('playerLocationChanged', { heading = 90 })
    C.fire('playerStatsChanged', { health = 90 })
    check(C.count('location') == 1 and C.count('stats') == 1 and C.events.buffListChanged == nil, 'older Day8: the script passes the location and the stats on')
end

print(('%d passed, %d failed'):format(passes, failures))
os.exit(failures == 0 and 0 or 1)
