local dir = arg[1] or '.'
local passes, failures = 0, 0

local function check(cond, msg)
    if cond then passes = passes + 1 print('PASS ' .. msg) else failures = failures + 1 print('FAIL ' .. msg) end
end

local function test(name, fn)
    local ok, err = pcall(fn)
    if not ok then failures = failures + 1 print('FAIL ' .. name .. ': ' .. tostring(err)) end
end

local function has(list, v)
    for _, x in ipairs(list or {}) do if x == v then return true end end
    return false
end

local function config()
    local env = {}
    local f = assert(loadfile(dir .. '/config.default.lua'))
    setfenv(f, env)
    f()
    return env.Config
end

local function loadClient(set, refuseAll)
    local C = { nui = {}, server = {}, net = {}, cmds = {}, keys = {}, events = {}, callbacks = {}, targets = {}, blocks = {}, prints = {} }
    local S = { pairs = pairs, ipairs = ipairs, type = type, tostring = tostring, tonumber = tonumber, string = string,
        table = table, pcall = pcall, error = error, rawget = rawget, math = math, next = next }
    S._G = S
    S.print = function(line) C.prints[#C.prints + 1] = tostring(line) end
    S.Config = config()
    for k, v in pairs(set or {}) do S.Config[k] = v end
    S.SetNuiFocus = function(f) C.focus = f end
    S.SendNUIMessage = function(m) C.nui[#C.nui + 1] = m end
    S.TriggerServerEvent = function(name, ...) C.server[#C.server + 1] = { name = name, args = { ... } } end
    S.RegisterNetEvent = function(name, fn) C.net[name] = fn end
    S.RegisterNUICallback = function(name, fn) C.callbacks[name] = fn end
    S.RegisterCommand = function(name, fn) C.cmds[name] = fn end
    S.RegisterKeyMapping = function(cmd, _, _, key)
        local k = tostring(key):upper()
        if refuseAll or k == 'F1' or k == 'F8' or k == 'ESCAPE' or k == 'ESC' then
            error('RegisterKeyMapping: ' .. tostring(key) .. ' is reserved for Day8')
        end
        C.keys[cmd] = key
    end
    S.AddEventHandler = function(name, fn) C.events[name] = fn end
    S.CreateThread = function(fn) fn() end
    S.Wait = function() end
    S.GetCurrentResourceName = function() return 'orp-railways' end
    S.exports = setmetatable({}, { __index = function(_, name)
        if name == 'orp-target' then
            return { AddBlockTarget = function(_, block, opt) C.targets[#C.targets + 1] = opt.label C.blocks[block] = opt.label end }
        end
        error('no resource ' .. tostring(name))
    end })
    for _, file in ipairs({ '/shared/targets.lua', '/client/main.lua' }) do
        local f = loadfile(dir .. file)
        if f or file ~= '/shared/targets.lua' then
            f = assert(f or loadfile(dir .. file))
            setfenv(f, S)
            C.ok, C.err = pcall(f)
            if not C.ok then break end
        end
    end
    return C
end

local function loadFullServer()
    local kvp, pdata, trains, storage, events, net, cmds, notes, clientEv = {}, {}, {}, {}, {}, {}, {}, {}, {}
    local bank = { ['101'] = 200000, ['102'] = 5000, ['103'] = 5000 }
    local society = { railways = 0 }
    local jobs = {
        [1] = { name = 'railways', grade = 3, boss = false, label = 'Railways', gradeLabel = 'Dispatcher', onDuty = true },
        [2] = { name = 'railways', grade = 1, boss = false, label = 'Railways', gradeLabel = 'Train Driver', onDuty = true },
        [3] = { name = 'unemployed', grade = 0, boss = false, label = 'Unemployed', gradeLabel = 'Citizen', onDuty = false },
    }
    local players = {
        [1] = { id = '101', name = 'Alice', position = { x = 1230, y = 62, z = 540 } },
        [2] = { id = '102', name = 'Bob', position = { x = 1230, y = 62, z = 540 } },
        [3] = { id = '103', name = 'Charlie', position = { x = 1230, y = 62, z = 540 } },
    }
    local S = {
        pairs = pairs, ipairs = ipairs, type = type, tostring = tostring, tonumber = tonumber, string = string,
        table = table, pcall = pcall, error = error, rawget = rawget, math = math, next = next, os = os,
        setmetatable = setmetatable, print = function() end,
    }
    S._G = S
    S.Config = config()
    S.GetCurrentResourceName = function() return 'orp-railways' end
    S.vector3 = function(x, y, z) return { x = x, y = y, z = z } end
    S.GetResourceKvp = function(k) return kvp[k] end
    S.SetResourceKvp = function(k, v) kvp[k] = v end
    S.DeleteResourceKvp = function(k) kvp[k] = nil end
    S.GetPlayerData = function(id, k) return pdata[id] and pdata[id][k] end
    S.SetPlayerData = function(id, k, v) pdata[id] = pdata[id] or {}; pdata[id][k] = v end
    S.GetPlayer = function(src) return players[src] end
    S.GetPlayers = function() return { 1, 2, 3 } end
    S.GetPlayerCharacterId = function(src) return players[src] and players[src].id end
    S.GetPlayerSteamId = function(src) return players[src] and ('Steam_' .. players[src].id) end
    S.Notify = function(src, text, opts) notes[#notes + 1] = { src = src, text = text, kind = opts and opts.type } end
    S.SendChatMessage = function(src, text) notes[#notes + 1] = { src = src, text = text } end
    S.TriggerClientEvent = function(name, src, ...) clientEv[#clientEv + 1] = { name = name, src = src, args = { ... } } end
    S.TriggerEvent = function() end
    S.RegisterNetEvent = function(name, a, b) net[name] = b or a end
    S.RegisterCommand = function(name, fn) cmds[name] = fn end
    S.AddEventHandler = function(name, fn) events[name] = events[name] or {}; events[name][#events[name] + 1] = fn end
    S.CreateThread = function() end
    S.Wait = function() end
    S.AddInteraction = function() end
    S.GetTrains = function() local ks = {}; for k in pairs(trains) do ks[#ks + 1] = k end return ks end
    S.GetTrain = function(tid) return trains[tid] end
    S.GetTrainCarPosition = function(tid) local t = trains[tid]; return t and t.front end
    S.SetTrainCargo = function(tid, idx, kg) if trains[tid] then trains[tid].cargo = trains[tid].cargo or {}; trains[tid].cargo[idx] = kg end end
    S.SetTrainControl = function(tid, ctrl) if trains[tid] then trains[tid].lastCtrl = ctrl end end
    S.RerailTrain = function(tid) if trains[tid] then trains[tid].derailed = false; return true end return false end
    S.FindTrack = function(pos) return pos end
    S.AddTrackMarker = function() return 1 end
    S.GetTrackPieces = function() return {} end
    local exp, health = {}, {}
    S.exports = setmetatable({}, {
        __call = function(_, name, fn) exp[name] = fn end,
        __index = function(_, name)
            if name == 'orp-core' then
                return {
                    GetJob = function(_, src) return jobs[src] or { name = 'unemployed', grade = 0, boss = false } end,
                    IsOnDuty = function(_, src) return jobs[src] and jobs[src].onDuty == true end,
                    SetDuty = function(_, src, v) if jobs[src] then jobs[src].onDuty = v end return true end,
                    GetCharacter = function(_, id) for _, p in pairs(players) do if p.id == id then return p end end return nil end,
                    GetOnlinePlayers = function() local out = {}; for s, p in pairs(players) do out[#out + 1] = { source = s, id = p.id } end return out end,
                    GetPlayersOnDuty = function() return { 1, 2 } end,
                    HasLicense = function() return false end,
                    AddLicense = function() return false end,
                    RemoveLicense = function() return false end,
                    RemoveMoney = function(_, p, _, amt)
                        local id = type(p) == 'string' and p or (players[p] and players[p].id)
                        if not id or (bank[id] or 0) < amt then return false end
                        bank[id] = bank[id] - amt
                        return true
                    end,
                    AddMoney = function(_, p, _, amt)
                        local id = type(p) == 'string' and p or (players[p] and players[p].id)
                        if id then bank[id] = (bank[id] or 0) + amt end
                        return true
                    end,
                    AddSocietyMoney = function(_, job, amt) society[job] = (society[job] or 0) + amt return true end,
                }
            elseif name == 'd8-rails' then
                return {
                    GetCarDefinitions = function()
                        return {
                            shunter = { name = 'shunter' }, freightloco = { name = 'freightloco' }, railcar = { name = 'railcar' },
                            minecart = { name = 'minecart' }, flatbed = { name = 'flatbed' }, boxcar = { name = 'boxcar' },
                            tanker = { name = 'tanker' }, passenger = { name = 'passenger' }, caboose = { name = 'caboose' },
                            gunwagon = { name = 'gunwagon' }, cannonwagon = { name = 'cannonwagon' },
                        }
                    end,
                    GetTrainCars = function(_, tid) return trains[tid] and trains[tid].cars or {} end,
                    GetTrainDriver = function(_, tid) return trains[tid] and trains[tid].driver end,
                    GetTrainFuel = function(_, tid) local t = trains[tid]; return t and t.fuel or 0, t and t.maxFuel or 1000 end,
                    SetTrainFuel = function(_, tid, f) if trains[tid] then trains[tid].fuel = f end end,
                    GetCartStorage = function(_, tid, idx) return storage[tid .. ':' .. idx] or {} end,
                    SetCartStorage = function(_, tid, idx, items) storage[tid .. ':' .. idx] = items end,
                    GetStorageByKey = function(_, key) return storage[key] or {} end,
                    SpawnManagedTrain = function(_, consist, pos, opts)
                        local tid = 10
                        local cars = {}
                        for i, ty in ipairs(consist) do
                            cars[i] = { id = 100 + i, index = i, type = ty, loco = (i == 1), meta = opts.meta }
                        end
                        trains[tid] = {
                            id = tid, cars = cars, front = pos, fuel = opts.fuel, maxFuel = opts.maxFuel,
                            speedKmh = 0, driver = 1, derailed = false,
                        }
                        return tid
                    end,
                    RemoveManagedCars = function(_, ids)
                        for tid, t in pairs(trains) do
                            local keep = {}
                            for _, c in ipairs(t.cars) do
                                local rm = false
                                for _, id in ipairs(ids) do if c.id == id then rm = true end end
                                if not rm then keep[#keep + 1] = c end
                            end
                            if #keep == 0 then trains[tid] = nil else t.cars = keep end
                        end
                        return true
                    end,
                    IsTrainDamageOn = function() return health.on end,
                    GetTrainHealth = function(_, tid, i) local c = trains[tid] and trains[tid].cars[i or 1] if not c then return nil end return health[c.id] or 5000, 5000 end,
                    SetTrainHealth = function(_, tid, v, i) health[trains[tid].cars[i or 1].id] = v return true end,
                    GetStations = function() return {} end,
                    GetWorldRailway = function() return nil end,
                }
            end
            return nil
        end,
    })
    for _, file in ipairs({ '/shared/targets.lua', '/server/state.lua', '/server/depots.lua', '/server/contracts.lua', '/server/dispatch.lua', '/server/breakdowns.lua', '/server/main.lua' }) do
        local f = assert(loadfile(dir .. file))
        setfenv(f, S)
        f()
    end
    return { S = S, R = S.Railways, bank = bank, society = society, trains = trains, storage = storage, events = events, net = net, cmds = cmds, notes = notes, exp = exp, health = health, players = players }
end

test('keys', function()
    local C = loadClient()
    check(C.ok, 'keys: the client loads with the default keys')
    check(C.keys['+orp_railpanel'] == 'F6' and C.cmds['+orp_railpanel'] ~= nil, 'keys: F6 is bound to a client command')
    check(C.keys['+orp_raildispatch'] == 'F7' and C.cmds['+orp_raildispatch'] ~= nil, 'keys: F7 is bound to a client command')
    check(C.cmds.railpanel == nil and C.cmds.raildispatch == nil, 'keys: no client command has the name of a server command')
    C.cmds['+orp_railpanel'](0, {})
    local last = C.server[#C.server]
    check(last and last.name == 'orp-railways:openPanel' and last.args[1] == nil, 'keys: F6 asks the server for the panel')
    C.cmds['+orp_raildispatch'](0, {})
    last = C.server[#C.server]
    check(last and last.name == 'orp-railways:openPanel' and last.args[1] == 'dispatch', 'keys: F7 asks the server for the dispatch console')
    C.net['orp-railways:showPanel']({ tab = 'contracts' })
    local shown = C.nui[#C.nui]
    check(C.focus == true and shown and shown.action == 'show', 'keys: the panel opens')
    check(shown and has(shown.keys, 'F6') and has(shown.keys, 'F7'), 'keys: the page gets both keys to close on')
    local n = #C.server
    C.cmds['+orp_railpanel'](0, {})
    check(C.focus == false and C.nui[#C.nui].action == 'close' and #C.server == n + 1
        and C.server[#C.server].name == 'orp-railways:closePanel', 'keys: the key closes an open panel and tells the server')
    check(has(C.targets, 'Rail Freight Board') and has(C.targets, 'Refuel Locomotive'), 'keys: the menu options appear')
    check(#C.prints == 0, 'keys: nothing in the log with the default keys')
end)

test('reserved', function()
    local C = loadClient({ PanelKey = 'F8', DispatchKey = ' esc ' })
    check(C.ok, 'reserved: a config.lua with F8 and Esc still loads the whole client')
    check(next(C.keys) == nil, 'reserved: no reserved key is bound')
    check(has(C.targets, 'Rail Freight Board') and has(C.targets, 'Refuel Locomotive'), 'reserved: the menu options still appear')
    check(C.net['orp-railways:waypoint'] ~= nil and C.events['orp-railways:close'] ~= nil and C.callbacks.close ~= nil,
        'reserved: the events after the keys are there')
    check(#C.prints == 2 and C.prints[1]:find('F8', 1, true) ~= nil and C.prints[1]:find('/railpanel', 1, true) ~= nil
        and C.prints[2]:find('/raildispatch', 1, true) ~= nil, 'reserved: one clear log line per key, naming the chat command')
    C.net['orp-railways:showPanel']({ tab = 'contracts' })
    check(type(C.nui[#C.nui].keys) == 'table' and #C.nui[#C.nui].keys == 0, 'reserved: the page gets no close key but Escape')
    local R = loadClient(nil, true)
    check(R.ok and next(R.keys) == nil and has(R.targets, 'Rail Freight Board'), 'reserved: a key Day8 refuses costs only the key')
    check(#R.prints == 2 and R.prints[1]:find('refused', 1, true) ~= nil, 'reserved: a refused key leaves one log line')
    local O = loadClient({ PanelKey = 'F8' })
    check(O.ok and O.keys['+orp_raildispatch'] == 'F7' and O.keys['+orp_railpanel'] == nil, 'reserved: the other key still works')
end)

test('waypoint', function()
    local C = loadClient()
    C.net['orp-railways:waypoint']({ x = 100.5, y = 40, z = -220 }, 'Junction')
    local last = C.server[#C.server]
    check(last and last.name == 'orp-map:setWaypoint' and last.args[1] == 100.5 and last.args[2] == -220
        and last.args[3] == 'Junction', 'waypoint: GPS through orp-map with x, z and the label')
    local n = #C.server
    C.net['orp-railways:waypoint']('nope')
    C.net['orp-railways:waypoint']({ x = 'a', z = 1 })
    check(#C.server == n, 'waypoint: a bad position sends nothing')
    C.net['orp-railways:waypoint']({ x = 1, y = 2, z = 3 })
    check(C.server[#C.server].args[3] == 'Rail Destination', 'waypoint: a default label')
end)

test('server', function()
    local T = { sent = {}, notes = {}, net = {}, cmds = {} }
    local S = { pairs = pairs, ipairs = ipairs, type = type, tostring = tostring, tonumber = tonumber, string = string,
        table = table, pcall = pcall, error = error, math = math, next = next, os = os, print = function() end }
    S._G = S
    S.Config = config()
    S.RegisterNetEvent = function(name, a, b) T.net[name] = b or a end
    S.RegisterCommand = function(name, fn) T.cmds[name] = fn end
    S.AddEventHandler = function() end
    S.CreateThread = function() end
    S.exports = setmetatable({}, { __call = function() end, __index = function() return nil end })
    S.GetPlayer = function(src) return src == 1 or src == 2 end
    S.TriggerClientEvent = function(name, src, payload) T.sent[#T.sent + 1] = { name = name, src = src, payload = payload } end
    S.Railways = {
        panelOpen = {},
        isDispatcher = function(src) return src == 2 end,
        notify = function(src, text) T.notes[#T.notes + 1] = { src = src, text = text } end,
        buildPanelPayload = function(_, tab) return { tab = tab or 'contracts' } end,
    }
    local sf = loadfile(dir .. '/shared/targets.lua')
    if sf then setfenv(sf, S); sf() end
    local f = assert(loadfile(dir .. '/server/main.lua'))
    setfenv(f, S)
    local ok, err = pcall(f)
    check(ok, 'server: main.lua loads (' .. tostring(err) .. ')')
    local open = T.net['orp-railways:openPanel']
    check(type(open) == 'function', 'server: the open event is there')
    if type(open) ~= 'function' then return end
    S.source = 1
    open('dispatch')
    check(#T.sent == 0 and T.notes[1] and T.notes[1].src == 1 and T.notes[1].text:find('Dispatcher', 1, true) ~= nil,
        'server: the dispatch console from the key needs a dispatcher')
    open()
    check(#T.sent == 1 and T.sent[1].name == 'orp-railways:showPanel' and T.sent[1].src == 1, 'server: the panel key opens the panel')
    S.source = 2
    open('dispatch')
    check(#T.sent == 2 and T.sent[2].src == 2 and T.sent[2].payload.tab == 'dispatch', 'server: a dispatcher gets the console')
    S.source = 1
    T.cmds.raildispatch(1, {})
    check(#T.sent == 2, 'server: /raildispatch still checks the dispatcher')
end)

test('page', function()
    local fh = assert(io.open(dir .. '/html/app.js', 'r'))
    local page = fh:read('*a')
    fh:close()
    check(page:find('closeKeys', 1, true) ~= nil and page:find('msg.keys', 1, true) ~= nil, 'page: closes on the keys it was sent')
    check(page:find("e.key === 'Escape'", 1, true) ~= nil, 'page: Escape still closes')
end)

test('old target blocks', function()
    local old = { StationBoard = { 'd8railStationPost', 'signShopOpen', 'bulletinBoard' }, FuelPump = { 'cntGasPump', 'cntGasPumpEmpty', 'gasPump' } }
    local C = loadClient({ TargetBlocks = old })
    check(C.ok and C.blocks.signBulletinBoard01 and C.blocks.signBulletinBoard02 and C.blocks.cntGasPumpFull and not C.blocks.bulletinBoard
        and not C.blocks.gasPump, 'old target blocks: Left Alt works on bulletin boards and gas pumps')
    local mine = { StationBoard = { 'signShopOpen' }, FuelPump = { 'cntGasPump', 'cntGasPumpEmpty', 'gasPump' } }
    C = loadClient({ TargetBlocks = mine })
    check(C.ok and C.blocks.signShopOpen and not C.blocks.d8railStationPost and C.blocks.cntGasPumpFull and not C.blocks.gasPump,
        'old target blocks: a list of the owner\'s own stays, an old one next to it is replaced')
    local function serverLog(blocks)
        local printed = {}
        local S = { pairs = pairs, ipairs = ipairs, type = type, tostring = tostring, tonumber = tonumber, string = string,
            table = table, pcall = pcall, error = error, math = math, next = next, os = os }
        S._G = S
        S.print = function(line) printed[#printed + 1] = tostring(line) end
        S.Config = config()
        S.Config.TargetBlocks = blocks
        for _, n in ipairs({ 'RegisterNetEvent', 'RegisterCommand', 'AddEventHandler', 'CreateThread' }) do S[n] = function() end end
        S.exports = setmetatable({}, { __call = function() end, __index = function() return nil end })
        S.Railways = { panelOpen = {} }
        for _, file in ipairs({ '/shared/targets.lua', '/server/main.lua' }) do
            local f = loadfile(dir .. file)
            if f then setfenv(f, S); f() end
        end
        local told = 0
        for _, line in ipairs(printed) do if line:find('TargetBlocks', 1, true) then told = told + 1 end end
        return told
    end
    check(serverLog(old) == 1, 'old target blocks: the server log says so once')
    check(serverLog({ StationBoard = { 'signShopOpen' } }) == 0, 'old target blocks: nothing in the log for a list of the owner\'s own')
end)

test('fleet, escort convoys, crew pay, tickets and dispatch controls', function()
    local E = loadFullServer()
    local R = E.R
    check(#R.locoCatalog() == 3 and #R.wagonCatalog() == 8, 'catalog: exposes all 3 locomotives and 8 wagons')

    local okSlot = R.rentOrBuyDepotSlot(1, 'depot_diersville', 'rent')
    check(okSlot == true, 'depot: player rents slot at diersville')

    local okLicD = R.buyLicense(1, 'driver')
    check(okLicD == true, 'licence: driver licence bought')

    local okArmedNoPermit = R.buyTrainConsist(1, 'depot_diersville', 1, 'Gunner', 'freightloco', 'gunwagon')
    check(okArmedNoPermit == false, 'escort: cannot buy gunwagon without escort permit')

    local okLicE = R.buyLicense(1, 'escort')
    check(okLicE == true, 'licence: armored escort permit bought')

    local okBuy = R.buyTrainConsist(1, 'depot_diersville', 2, 'Iron Horse', 'freightloco', 'boxcar')
    check(okBuy == true, 'fleet: purchased freightloco + 2 boxcars')
    local unit = R.fleet[1]
    check(unit and unit.maxFuel == 1800 and #unit.consist == 3, 'fleet: freightloco gets 1800 fuel tank and 3 cars')

    local okAddGun = R.modifyConsistCarts(1, 1, 1, 'gunwagon')
    local okAddCab = R.modifyConsistCarts(1, 1, 1, 'caboose')
    check(okAddGun == true and okAddCab == true and #unit.consist == 5, 'fleet: added gunwagon and caboose to consist')

    local okSpawn, _, tid = R.spawnFleetTrain(1, 1)
    check(okSpawn == true and tid == 10, 'fleet: spawned custom 5-car consist')

    local cid, c = R.createFreightContract({
        origin = 'diersville_yard',
        destination = 'east_mine',
        cargoType = 'munitions',
        cargoLabel = 'Wasteland Munitions Convoy',
        cargoItem = 'ammo762mmBulletBall',
        preferredWagon = 'gunwagon',
        requiredWagon = 'armed',
        units = 20,
        pay = 1000,
    })
    check(cid ~= nil and c.requiredWagon == 'armed', 'contract: created armed convoy contract')

    local okAcc = R.acceptContract(1, cid, tid)
    check(okAcc == true, 'contract: accepted armed convoy with gunwagon consist')

    R.setCrewMember(tid, 'gunner', 2, true, 4)
    local bobBefore = E.bank['102']
    local aliceBefore = E.bank['101']
    c.acceptedAt = os.time() - 120
    c.minSec = 10
    c.dueAt = os.time() + 180
    local okSettle, paid = R.settleArrival(tid, 'east_mine', 1)
    check(okSettle == true and paid > 1000, 'contract: settled with on-time + matched wagon + caboose + multi-wagon bonuses')
    check(E.bank['101'] == aliceBefore + paid, 'contract: driver paid total bonus payout')
    check(E.bank['102'] == bobBefore + 300, 'crew: turret gunner received 30% escort share (300)')

    local stats = R.getStats('101')
    check(stats.deliveries == 1 and stats.onTimeStreak == 1 and R.streakBonusPercent('101') == 5, 'career: driver stats and +5% on-time streak recorded')

    local okTkt = R.buyPassengerTicket(3)
    check(okTkt == true and E.exp.HasValidTicket(3) == true and E.society.railways >= 75, 'ticket: passenger ticket purchased and credited to society')

    E.trains[tid].derailed = true
    local okRerailDeny = R.remoteRerailTrain(2, tid)
    check(okRerailDeny == false, 'dispatch: non-dispatcher cannot remote rerail')
    local okRerail = R.remoteRerailTrain(1, tid)
    check(okRerail == true and E.trains[tid].derailed == false, 'dispatch: dispatcher remotely rerailed train')

    local okStop = R.remoteEmergencyStop(1, tid)
    check(okStop == true and E.trains[tid].lastCtrl and E.trains[tid].lastCtrl.handbrake == true, 'dispatch: dispatcher triggered emergency stop')
end)

test('damage', function()
    local E = loadFullServer()
    local R, H = E.R, E.health
    local function fire(name, ...) for _, fn in ipairs(E.events[name] or {}) do fn(...) end end
    E.trains[10] = { id = 10, cars = { { id = 101, index = 1, type = 'shunter', loco = true }, { id = 102, index = 2, type = 'boxcar' } }, front = { x = 5000, y = 60, z = 5000 }, speedKmh = 0, driver = 3 }
    R.applyTrainWear(10, 10, 'collision')
    check(math.abs(R.trainCondition[10] - 90) < 0.01 and H[101] == nil, 'damage: with damage off in d8-rails the condition is kept here, as before')
    H.on = true
    check(R.trainCondition[10] == 100, 'damage: else it is the health of d8-rails')
    R.applyTrainWear(10, 10, 'collision')
    check(R.trainCondition[10] == 100, 'damage: a blow is not counted twice')
    R.applyTrainWear(10, 10, 'distance')
    check(H[101] == 4500, 'damage: wear goes off the health of d8-rails')
    R.applyTrainWear(10, 500, 'distance')
    check(H[101] == 1, 'damage: wear alone sets nothing on fire')
    H[101] = 0
    R.applyTrainWear(10, 10, 'distance')
    check(H[101] == 0, 'damage: a burnt out locomotive that is towed stays a wreck')
    H[101] = 1
    fire('d8-rails:trainDamaged', 10, 1, 4000, 300, 5000, 'block', 3)
    fire('d8-rails:trainDisabled', 10, 1)
    fire('d8-rails:trainDisabled', 10, 1)
    local calls = E.exp.GetBreakdowns()
    check(#calls == 1 and calls[1].trainId == 10 and not calls[1].wreck, 'breakdown: one call, once')
    E.trains[11] = { id = 11, cars = { { id = 111, type = 'shunter', loco = true } }, front = { x = 5100, y = 60, z = 5000 }, speedKmh = 0, driver = 1 }
    H[101] = 1000
    local bob, charlie = E.bank['102'], E.bank['103']
    fire('d8-rails:trainRepaired', 10, 1, 1000, 5000, 2, 750)
    check(#E.exp.GetBreakdowns() == 1 and E.bank['102'] == bob, 'breakdown: not done yet, not paid yet')
    H[101] = 2000
    fire('d8-rails:trainRepaired', 10, 1, 2000, 5000, 2, 1000)
    local paid = E.bank['102'] - bob
    check(#E.exp.GetBreakdowns() == 0 and paid == 250 + 35 * 10 + 75, 'breakdown: the mechanic is paid, with a train that waited (' .. paid .. ')')
    check(E.bank['103'] == charlie - math.floor(paid * 0.25), 'breakdown: who ran into something pays a quarter')
    fire('d8-rails:trainDamaged', 10, 1, 4000, 0, 5000, 'zombie', 3)
    fire('d8-rails:trainDestroyed', 10, 1, 3)
    charlie = E.bank['103']
    E.trains[10].driver = 2 bob = E.bank['102']
    R.checkBreakdowns()
    check(#E.exp.GetBreakdowns() == 1, 'breakdown: a wreck stays open')
    E.trains[10].front = E.S.Config.Depots[1].repairPos or E.S.Config.Depots[1].pos or E.players[1].position
    local bay = R.nearRepairBay(E.trains[10].front)
    R.checkBreakdowns()
    check(bay and #E.exp.GetBreakdowns() == 0 and E.bank['102'] == bob + 700 + 400 + 75, 'breakdown: towed to the depot, with the bonus for a wreck and a train that waited')
    check(E.bank['103'] == charlie, 'breakdown: who did nothing wrong pays nothing')
    E.S.Config.Breakdowns.Enabled = false
    fire('d8-rails:trainDisabled', 10, 1)
    check(#E.exp.GetBreakdowns() == 0, 'breakdown: switched off, no calls')
end)

print(('%d passed, %d failed'):format(passes, failures))
os.exit(failures == 0 and 0 or 1)
