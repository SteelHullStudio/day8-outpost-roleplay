-- The first evening of a new player, played through the real server files of the resources together (tests/world.lua
-- is the server): make a character, choose a spawn, take a job, drive a route, get paid, buy food, put something in a
-- stash, text somebody, go down and be revived (and billed), change character and back, leave and come back.
-- A medic who already has a character plays the other side. The evening is played twice, with two start orders.
-- usage: luajit tests/first_evening_test.lua <resources/[orp] folder>   (LuaJIT or Lua 5.1: uses setfenv)
local root = assert(arg[1], 'usage: luajit tests/first_evening_test.lua <resources/[orp] folder>')
local World = dofile(root .. '/tests/world.lua')

local passes, failures = 0, 0
local function check(ok, what)
    if ok then passes = passes + 1; print('PASS ' .. what) else failures = failures + 1; print('FAIL ' .. what) end
end

-- orp-core first (every resource needs it), then as an owner lists them; the second order is the other way round,
-- with what a resource needs still started before it (orp-dispatch before orp-trader and orp-ems)
local ORDER_A = { 'orp-core', 'orp-bank', 'orp-billing', 'orp-dispatch', 'orp-ems', 'orp-health', 'orp-identity', 'orp-inventory',
    'orp-jobcenter', 'orp-jobs', 'orp-phone', 'orp-spawn', 'orp-target', 'orp-trader', 'evening-home' }
local ORDER_B = { 'orp-core', 'evening-home', 'orp-dispatch', 'orp-trader', 'orp-target', 'orp-spawn', 'orp-phone', 'orp-jobs',
    'orp-jobcenter', 'orp-inventory', 'orp-identity', 'orp-health', 'orp-ems', 'orp-billing', 'orp-bank' }

-- A home of the owner's own, as a housing script of theirs would open one: /home opens the character's storage.
local HOME = [[
RegisterCommand('home', function(source)
    local id = GetPlayerCharacterId(source)
    if id then exports['orp-inventory']:OpenStash(source, 'home:' .. id, 'Home storage', 20) end
end)
]]

local NEWBIE, MEDIC = 1, 2
local STEAM_NEW, STEAM_MEDIC = '76561198000000101', '76561198000000202'

local function dist2d(a, b) return math.sqrt((a.x - b.x) ^ 2 + (a.z - b.z) ^ 2) end

local function evening(order, label)
    print('== the first evening, start order ' .. label)
    local W = World.new(root, order, { chunks = { ['evening-home'] = { server = HOME } } })
    local seenErrors = 0
    local function clean(what)
        local fresh = {}
        for i = seenErrors + 1, #W.errors do fresh[#fresh + 1] = W.errors[i] end
        seenErrors = #W.errors
        for _, e in ipairs(fresh) do print('  error: ' .. e:gsub('\n', '\n    ')) end
        check(#fresh == 0, label .. ': ' .. what .. ': no script errors')
    end
    local function core(fn, ...) return W.export('orp-core', fn, ...) end
    clean('start')

    -- the medic: a character of an earlier evening, last seen at the hospital
    local hospital = W.config('orp-core').Jobs.ambulance.duty.point
    W.pdata['orp-core'] = W.pdata['orp-core'] or {}
    W.pdata['orp-core'][STEAM_MEDIC] = { character = { v = 1, name = 'Mia Kowalski', firstname = 'Mia', lastname = 'Kowalski', dob = '1990-04-12',
        job = { name = 'ambulance', grade = 1 }, accounts = { cash = 100, bank = 3000, black = 0 }, created = W.clock() - 86400 } }
    W.kvp['orp-identity'].names = { ['mia kowalski'] = STEAM_MEDIC }
    W.kvp['orp-spawn']['lastpos:' .. STEAM_MEDIC] = World.json.encode({ x = hospital.x, y = hospital.y, z = hospital.z + 3 })
    W.saved[STEAM_MEDIC] = { x = hospital.x, y = hospital.y, z = hospital.z + 3 }

    W.join(MEDIC, STEAM_MEDIC, 'MiaK')
    W.run(3000)
    local mc = W.client(MEDIC)
    check(mc.identity and mc.identity.slots and mc.identity.slots[1] and mc.identity.slots[1].name == 'Mia Kowalski',
        label .. ': the medic sees her character on the character screen')
    W.send(MEDIC, 'orp-identity:play', 1)
    W.run(1000)
    local lastSpot
    for _, l in ipairs(mc.spawn or {}) do if l.id == 'last' then lastSpot = l end end
    check(lastSpot ~= nil, label .. ': the medic is offered her last location')
    W.send(MEDIC, 'orp-spawn:choose', 'last')
    W.run(4000)
    check(not W.players[MEDIC].held and not W.players[MEDIC].safe, label .. ': the medic is in the world')
    W.moveTo(MEDIC, { x = hospital.x, y = hospital.y, z = hospital.z })
    local pressed, why = W.press(MEDIC, 'orp-core', 'duty_ambulance')
    check(pressed, label .. ': the medic can press E at the hospital duty point (' .. tostring(why) .. ')')
    W.run(500)
    check(core('IsOnDuty', MEDIC) == true, label .. ': the medic is on duty')
    clean('the medic comes in')

    -- 1. make a character
    W.join(NEWBIE, STEAM_NEW, 'Newbie')
    W.run(3000)
    local c, me = W.client(NEWBIE), W.players[NEWBIE]
    check(c.identity and c.identity.mustChoose == true and c.identity.create == 1, label .. ': a new player gets the character screen, slot 1 to create')
    check(me.held ~= nil and me.safe ~= nil, label .. ': while the screen is open the player is held and safe')
    local start = W.config('orp-core').StartMoney
    W.send(NEWBIE, 'orp-identity:create', { slot = 1, firstname = 'sam', lastname = 'rivers', dob = '1996-05-17', male = true,
        appearance = { race = 'White', hair = 'buzzcut' }, kit = 'survivor' })
    W.run(1000)
    local char = core('GetCharacter', NEWBIE)
    check(c.replies and c.replies.create and c.replies.create.ok == true and char and char.firstname == 'Sam' and char.lastname == 'Rivers',
        label .. ': the character is made (Sam Rivers)')
    check(c.spawn ~= nil and #c.spawn > 0, label .. ': then the spawn picker opens')
    local hasLast = false
    for _, l in ipairs(c.spawn or {}) do if l.id == 'last' then hasLast = true end end
    check(not hasLast, label .. ': a brand-new player is offered no last location (that would be the waiting spot)')
    check(me.held ~= nil, label .. ': the player stays held until a spawn point is chosen')

    -- 2. choose a spawn
    local town
    for _, l in ipairs(c.spawn or {}) do if l.id == 'diersville' then town = l end end
    W.send(NEWBIE, 'orp-spawn:choose', 'diersville')
    W.run(500)
    check(town and dist2d(me.position, town) < 2, label .. ': the player stands in Diersville')
    check(me.held == nil, label .. ': and is let go')
    W.run(8000)
    check(me.safe == nil, label .. ': a few seconds later no longer safe either')
    local kit = c.kit
    check(kit and kit.id == 'survivor' and #kit.items > 0 and W.countItem(NEWBIE, kit.items[1].name) >= kit.items[1].count,
        label .. ': the survivor starter kit is in the bag')
    check(core('GetMoney', NEWBIE, 'cash') == start.cash + (kit and kit.money or 0), label .. ': with the kit money on top of the start cash')
    clean('a new character')

    -- 3. take a job at the job centre (the menu of orp-target, as a player clicks it)
    local jc = W.config('orp-jobcenter').Locations[1]
    W.moveTo(NEWBIE, jc.point)
    pressed, why = W.press(NEWBIE, 'orp-jobcenter', 'jc_' .. jc.id)
    check(pressed, label .. ': E at the job centre (' .. tostring(why) .. ')')
    W.run(500)
    check(c.menu and c.menu.title == jc.label, label .. ': the job centre menu opens')
    local chose, line = W.choose(NEWBIE, 'Trucker')
    check(chose, label .. ': Trucker can be chosen (' .. tostring(line) .. ')')
    W.run(500)
    check(core('GetJob', NEWBIE).name == 'trucker', label .. ': the player works as a trucker')
    clean('a job')

    -- cash for the evening at the bank next door
    local bankLoc
    for _, l in ipairs(W.config('orp-bank').Locations) do if l.type == 'bank' and not bankLoc then bankLoc = l end end
    W.moveTo(NEWBIE, bankLoc.point)
    pressed, why = W.press(NEWBIE, 'orp-bank', 'bank_' .. bankLoc.id)
    check(pressed, label .. ': E at the bank (' .. tostring(why) .. ')')
    W.run(500)
    local cash0, bank0 = core('GetMoney', NEWBIE, 'cash'), core('GetMoney', NEWBIE, 'bank')
    chose, line = W.choose(NEWBIE, 'Withdraw', { amount = 200 })
    check(chose, label .. ': Withdraw can be chosen in the bank menu (' .. tostring(line) .. ')')
    W.run(500)
    check(core('GetMoney', NEWBIE, 'cash') == cash0 + 200 and core('GetMoney', NEWBIE, 'bank') == bank0 - 200, label .. ': $200 from the bank into the hand')
    clean('the bank')

    -- 4. drive a route: load at the depot, the work truck, deliver at the destination
    local D = W.config('orp-jobs').Deliveries
    local depot = D.Depot.point or D.Depot.shape.center
    W.moveTo(NEWBIE, depot)
    W.run(300)
    pressed, why = W.press(NEWBIE, 'orp-jobs', 'jobs_depot')
    check(pressed, label .. ': E at the depot, shown to truckers (' .. tostring(why) .. ')')
    W.run(500)
    local route = W.export('orp-jobs', 'GetActiveRoute', NEWBIE)
    check(route ~= nil and W.countItem(NEWBIE, D.CargoItem) == D.CargoCount, label .. ': a route, with the cargo crates in the bag')
    local truck
    for eid, v in pairs(W.vehicles) do if v.class == D.Truck.item then truck = eid end end
    check(truck ~= nil, label .. ': the work truck is next to the player')
    local bankBefore = core('GetMoney', NEWBIE, 'bank')
    local dest
    for _, d in ipairs(D.Destinations) do if route and d.id == route.dest then dest = d end end
    if truck then W.enterVehicle(NEWBIE, truck) end
    if dest then
        local to = dest.point or dest.shape.center
        local from = W.players[NEWBIE].position
        for i = 1, 4 do
            W.run(math.ceil(route.minSeconds / 4 + 5) * 1000)
            W.moveTo(NEWBIE, { x = from.x + (to.x - from.x) * i / 4, y = to.y, z = from.z + (to.z - from.z) * i / 4 })
        end
        if truck then W.exitVehicle(NEWBIE) end
        pressed, why = W.press(NEWBIE, 'orp-jobs', 'jobs_dest_' .. dest.id)
        check(pressed, label .. ': E at the destination (' .. tostring(why) .. ')')
        W.run(1000)
    end
    check(route and core('GetMoney', NEWBIE, 'bank') == bankBefore + route.pay, label .. ': the delivery pays the route on the bank')
    check(W.countItem(NEWBIE, D.CargoItem) == 0, label .. ': the crates are handed in')
    check(W.noted(NEWBIE, '^Delivered') ~= nil, label .. ': the trucker is told')
    clean('a route')

    -- 5. get paid: the paycheck of the job
    local salary = W.config('orp-core').Jobs.trucker.grades[0].salary
    bankBefore = core('GetMoney', NEWBIE, 'bank')
    W.clearNotes(NEWBIE)
    W.run(W.config('orp-core').PaycheckMinutes * 60000)
    check(core('GetMoney', NEWBIE, 'bank') == bankBefore + salary, label .. ': the trucker paycheck comes on the bank')
    check(W.noted(NEWBIE, '^Paycheck') ~= nil, label .. ': with a notification')
    clean('a paycheck')

    -- 6. buy food at a trader (the menu again)
    local shop
    for _, s in ipairs(W.config('orp-trader').Shops) do if s.id == 'trader_rekt' then shop = s end end
    local food = W.config('orp-trader').Catalogs.food[1].item
    W.moveTo(NEWBIE, shop.pos)
    pressed, why = W.press(NEWBIE, 'orp-trader', 'shop_' .. shop.id)
    check(pressed, label .. ': E at ' .. shop.label .. ' (' .. tostring(why) .. ')')
    W.run(500)
    local cashBefore = core('GetMoney', NEWBIE, 'cash')
    chose, line = W.choose(NEWBIE, food, { count = 2, pay = 'auto' })
    check(chose, label .. ': ' .. food .. ' can be chosen in the shop menu (' .. tostring(line) .. ')')
    W.run(500)
    check(W.countItem(NEWBIE, food) >= 2, label .. ': two ' .. food .. ' in the bag')
    check(core('GetMoney', NEWBIE, 'cash') < cashBefore, label .. ': paid in cash')
    clean('food')

    -- 7. put something in a stash
    W.command(NEWBIE, 'home')
    W.run(300)
    local homeId = 'home:' .. STEAM_NEW
    check(c.stash and c.stash.id == homeId, label .. ': the home storage opens')
    local inBag = W.countItem(NEWBIE, food)
    W.send(NEWBIE, 'orp-inventory:stashPut', homeId, food, 1)
    W.run(1000)
    local stash = W.export('orp-inventory', 'GetStash', homeId)
    local stored = 0
    for _, s in pairs(stash and stash.items or {}) do if s.name == food then stored = stored + s.count end end
    check(stored == 1 and W.countItem(NEWBIE, food) == inBag - 1, label .. ': one ' .. food .. ' went from the bag into the stash')
    check(c.stash and next(c.stash.items) ~= nil, label .. ': the open stash window shows it')
    W.send(NEWBIE, 'orp-inventory:stashClose')
    W.run(100)
    clean('a stash')

    -- 8. text somebody: the directory has the medic, the text reaches her
    W.send(NEWBIE, 'orp-phone:open')
    W.run(300)
    local medicNumber
    for _, e in ipairs(c.phone and c.phone.directory or {}) do if e.name == 'Mia Kowalski' then medicNumber = e.number end end
    check(medicNumber ~= nil, label .. ': the phone directory lists the medic by her character name')
    check(c.phone and c.phone.me and c.phone.me.name == 'Sam Rivers', label .. ': the phone shows the player as Sam Rivers')
    W.clearNotes(MEDIC)
    W.send(NEWBIE, 'orp-phone:sms', medicNumber or '555-0000', 'Hi, I am new in town. Where is the hospital?')
    W.run(300)
    check(W.noted(MEDIC, '^Message from') ~= nil, label .. ': the medic gets the text')
    W.send(MEDIC, 'orp-phone:open')
    W.run(300)
    local got
    for _, m in ipairs(mc.phone and mc.phone.messages or {}) do if m.dir == 'in' and m.text:find('new in town') then got = m end end
    check(got ~= nil and got.peer == (c.phone and c.phone.me.number), label .. ': her phone has it, from Sam\'s number')
    -- and 911 from the phone: the call reaches the medic on duty with the caller's name
    W.clearNotes(MEDIC)
    W.clearNotes(NEWBIE)
    W.send(NEWBIE, 'orp-phone:callService', 'ambulance', 'Somebody fell off the roof here')
    W.run(300)
    local phoneCall = W.noted(MEDIC, '^call #%d+ Sam Rivers:')
    check(phoneCall ~= nil, label .. ': a 911 call from the phone reaches the medic, from Sam Rivers')
    check(W.noted(NEWBIE, '^Call sent to EMS %(1 on duty%)') ~= nil, label .. ': the caller hears one medic is on duty')
    W.command(MEDIC, 'closecall ' .. tostring(phoneCall and phoneCall.text:match('^call #(%d+)')))
    W.run(300)
    check(#W.export('orp-dispatch', 'GetCalls', 'ambulance') == 0, label .. ': the medic closes the call')
    W.send(NEWBIE, 'orp-phone:closed')
    W.send(MEDIC, 'orp-phone:closed')
    W.run(100)
    clean('a text and a call')

    -- 9. go down; the medics get the call; the character screen stays shut; the medic revives and bills
    local downAt = { x = shop.pos.x + 3, y = shop.pos.y, z = shop.pos.z }
    W.moveTo(NEWBIE, downAt)
    W.clearNotes(MEDIC)
    W.down(NEWBIE, { entityId = 5, class = 'zombieBoe', name = 'zombieBoe', isPlayer = false, x = downAt.x, y = downAt.y, z = downAt.z })
    W.run(300)
    local call = W.noted(MEDIC, '^down #(%d+)')
    check(call ~= nil, label .. ': the medic on duty gets the call')
    local callId = call and tonumber(call.text:match('^down #(%d+)'))
    check(W.players[NEWBIE].downedScreen and W.players[NEWBIE].downedScreen.title == 'You are down', label .. ': the downed screen shows')
    W.clearNotes(NEWBIE)
    W.send(NEWBIE, 'orp-identity:menu')
    W.run(300)
    check(c.screen ~= 'identity' and W.noted(NEWBIE, 'not while you are down') ~= nil, label .. ': a downed player cannot open the character screen')
    if c.screen == 'identity' then W.send(NEWBIE, 'orp-identity:closed') W.run(300) c.screen = nil end
    W.command(MEDIC, 'respond ' .. tostring(callId))
    W.run(300)
    check(W.noted(NEWBIE, 'is on the way') ~= nil, label .. ': the downed player hears that EMS is on the way')
    W.moveTo(MEDIC, { x = downAt.x + 1, y = downAt.y, z = downAt.z })
    W.send(MEDIC, 'orp-target:entity', { entityId = W.players[NEWBIE].entityId, entityType = 'player' })
    W.run(300)
    local offered = {}
    for _, it in ipairs(mc.entityMenu and mc.entityMenu.items or {}) do offered[it.label] = it end
    check(offered.Revive ~= nil, label .. ': looking at the downed player, the medic gets Revive')
    check(offered['Send an invoice'] ~= nil, label .. ': and Send an invoice')
    local bankDown = core('GetMoney', NEWBIE, 'bank')
    if offered.Revive then W.choose(MEDIC, 'Revive', nil, true) else W.command(MEDIC, 'revive ' .. NEWBIE) end
    W.run(500)
    check(not W.players[NEWBIE].downed, label .. ': the player is back up')
    local fee = W.config('orp-ems').ReviveFee
    check(core('GetMoney', NEWBIE, 'bank') == bankDown - fee, label .. ': the revive fee comes off the bank')
    local calls = W.export('orp-dispatch', 'GetCalls', 'ambulance')
    check(#calls == 0, label .. ': the call is closed')
    W.run(W.config('orp-ems').MaxDownedSeconds * 1000 + 5000)
    check(not W.players[NEWBIE].dead, label .. ': and the bleed-out does not kill the revived player later')
    -- the invoice for the treatment, sent from the look-at menu, paid from the bank
    W.send(MEDIC, 'orp-target:entity', { entityId = W.players[NEWBIE].entityId, entityType = 'player' })
    W.run(300)
    W.clearNotes(NEWBIE)
    local sentFromMenu = W.choose(MEDIC, 'Send an invoice', { amount = 150, reason = 'Treatment' }, true)
    check(sentFromMenu, label .. ': the medic sends the invoice from the look-at menu')
    if not sentFromMenu then W.command(MEDIC, 'bill ' .. NEWBIE .. ' 150 Treatment') end
    W.run(300)
    local invoice = W.noted(NEWBIE, '^Invoice #(%d+)')
    check(invoice ~= nil, label .. ': the invoice reaches the player')
    local billNo = invoice and invoice.text:match('^Invoice #(%d+)')
    bankBefore = core('GetMoney', NEWBIE, 'bank')
    local society = core('GetSocietyMoney', 'ambulance')
    W.command(NEWBIE, 'paybill ' .. tostring(billNo))
    W.run(300)
    check(core('GetMoney', NEWBIE, 'bank') == bankBefore - 150, label .. ': the invoice is paid from the bank')
    check(core('GetSocietyMoney', 'ambulance') > society, label .. ': and the EMS account gets it')
    clean('down, revived and billed')

    -- 10. change character: a second one in slot 2, then back to Sam
    local samBank, samJob = core('GetMoney', NEWBIE, 'bank'), core('GetJob', NEWBIE).name
    local samNumber = c.phone and c.phone.me and c.phone.me.number
    local samSpot = { x = shop.pos.x + 6, y = shop.pos.y, z = shop.pos.z + 2 }
    W.moveTo(NEWBIE, samSpot)
    W.export('orp-health', 'AddCondition', NEWBIE, 'fracture')
    check(W.export('orp-health', 'HasCondition', NEWBIE, 'fracture') == true, label .. ': Sam breaks a leg')
    W.send(NEWBIE, 'orp-identity:menu')
    W.run(300)
    check(c.screen == 'identity' and c.identity.mustChoose == false, label .. ': the character screen opens (switch cooldown over)')
    W.send(NEWBIE, 'orp-identity:create', { slot = 2, firstname = 'Ada', lastname = 'Stone', dob = '1988-11-02', male = false,
        appearance = { race = 'Black' }, kit = 'farmer' })
    W.run(1000)
    check(W.players[NEWBIE].slot == 2 and core('GetCharacter', NEWBIE).firstname == 'Ada', label .. ': the player now plays Ada Stone in slot 2')
    check(core('GetJob', NEWBIE).name == W.config('orp-core').DefaultJob and core('GetMoney', NEWBIE, 'bank') == start.bank,
        label .. ': Ada starts unemployed with the start money')
    check(truck and W.vehicles[truck] == nil, label .. ': Sam\'s work truck is gone with Sam')
    check(W.export('orp-jobs', 'GetActiveRoute', NEWBIE) == nil, label .. ': Ada has no route of Sam\'s')
    check(c.spawn ~= nil and c.screen == 'spawn', label .. ': Ada gets the spawn picker')
    check(W.export('orp-health', 'HasCondition', NEWBIE, 'fracture') == false, label .. ': Ada does not have Sam\'s broken leg')
    check(#W.export('orp-billing', 'GetBills', NEWBIE) == 0, label .. ': nor his invoices')
    W.send(NEWBIE, 'orp-spawn:choose', 'diersville')
    W.run(9000)
    check(W.players[NEWBIE].held == nil and W.players[NEWBIE].safe == nil, label .. ': Ada is in the world')
    local farmer
    for _, k in ipairs(W.config('orp-identity').StarterKits.Packs) do if k.id == 'farmer' then farmer = k end end
    check(c.kit and c.kit.id == 'farmer', label .. ': Ada gets the farmer starter kit she chose')
    check(core('GetMoney', NEWBIE, 'cash') == start.cash + (farmer.money or 0), label .. ': with its money on her own cash')
    W.send(NEWBIE, 'orp-phone:open')
    W.run(300)
    check(c.phone and c.phone.me.name == 'Ada Stone' and c.phone.me.number ~= samNumber, label .. ': Ada has a phone number of her own')
    local adaMsgs = c.phone and c.phone.messages or {}
    check(#adaMsgs == 0 or (adaMsgs[1] and adaMsgs[1].name == 'Bank'), label .. ': and none of Sam\'s messages')
    W.send(NEWBIE, 'orp-phone:closed')
    W.command(NEWBIE, 'home')
    W.run(300)
    check(c.stash and c.stash.id == 'home:' .. STEAM_NEW .. '#2' and next(c.stash.items) == nil, label .. ': Ada\'s home storage is her own, empty')
    W.send(NEWBIE, 'orp-inventory:stashClose')
    -- back to Sam after the switch cooldown
    W.run((W.config('orp-identity').SwitchCooldownMinutes or 0) * 60000 + 1000)
    W.send(NEWBIE, 'orp-identity:menu')
    W.run(300)
    W.send(NEWBIE, 'orp-identity:play', 1)
    W.run(1000)
    check(W.players[NEWBIE].slot == 1 and core('GetCharacter', NEWBIE).firstname == 'Sam', label .. ': back to Sam')
    check(core('GetMoney', NEWBIE, 'bank') == samBank and core('GetJob', NEWBIE).name == samJob, label .. ': Sam has his bank and his job again')
    check(W.export('orp-health', 'HasCondition', NEWBIE, 'fracture') == true, label .. ': and his broken leg')
    local samLast
    for _, l in ipairs(c.spawn or {}) do if l.id == 'last' then samLast = l end end
    check(samLast and dist2d(samLast, samSpot) < 2, label .. ': Sam can go on where he stood')
    W.send(NEWBIE, 'orp-spawn:choose', 'last')
    W.run(9000)
    check(dist2d(W.players[NEWBIE].position, samSpot) < 2 and W.players[NEWBIE].held == nil, label .. ': and stands there again')
    clean('another character and back')

    -- 11. leave and come back
    local leftAt = { x = samSpot.x - 4, y = samSpot.y, z = samSpot.z - 4 }
    W.moveTo(NEWBIE, leftAt)
    W.run(16000)
    W.leave(NEWBIE)
    W.run(60000)
    W.join(NEWBIE, STEAM_NEW, 'Newbie')
    c, me = W.client(NEWBIE), W.players[NEWBIE]
    W.run(3000)
    check(c.identity and c.identity.mustChoose == true and #c.identity.slots >= 2 and c.identity.slots[1].name == 'Sam Rivers'
        and c.identity.slots[2].name == 'Ada Stone', label .. ': coming back, the character screen shows Sam and Ada')
    W.send(NEWBIE, 'orp-identity:play', 1)
    W.run(1000)
    local back
    for _, l in ipairs(c.spawn or {}) do if l.id == 'last' then back = l end end
    check(back and dist2d(back, leftAt) < 2, label .. ': Sam can go on where he left')
    W.send(NEWBIE, 'orp-spawn:choose', 'last')
    W.run(9000)
    check(dist2d(me.position, leftAt) < 2 and me.held == nil and me.safe == nil, label .. ': and stands there again, free')
    check(core('GetMoney', NEWBIE, 'bank') == samBank and core('GetJob', NEWBIE).name == samJob, label .. ': with his bank and job')
    check(c.kit == nil, label .. ': no second starter kit')
    check(W.export('orp-health', 'HasCondition', NEWBIE, 'fracture') == true, label .. ': the broken leg is still there')
    W.export('orp-health', 'CureCondition', NEWBIE, 'fracture')
    W.command(NEWBIE, 'home')
    W.run(300)
    local kept = 0
    for _, s in pairs(c.stash and c.stash.items or {}) do if s.name == food then kept = kept + s.count end end
    check(kept == 1, label .. ': the ' .. food .. ' is still in his home storage')
    W.send(NEWBIE, 'orp-inventory:stashTake', homeId, '1', 1)
    W.run(300)
    check(W.countItem(NEWBIE, food) == inBag, label .. ': and comes back into the bag')
    W.send(NEWBIE, 'orp-phone:open')
    W.run(300)
    local sent
    for _, m in ipairs(c.phone and c.phone.messages or {}) do if m.dir == 'out' and m.text:find('new in town') then sent = m end end
    check(sent ~= nil and c.phone.me.number == samNumber, label .. ': his phone has the same number and his text')
    W.send(NEWBIE, 'orp-phone:closed')
    W.send(NEWBIE, 'orp-inventory:stashClose')
    W.run(100)
    clean('leave and come back')

    -- 11b. leave as Ada, come back as Ada: Day8 starts every join on slot 1, the character screen switches to her
    W.run((W.config('orp-identity').SwitchCooldownMinutes or 0) * 60000 + 1000)
    W.send(NEWBIE, 'orp-identity:menu')
    W.run(300)
    W.send(NEWBIE, 'orp-identity:play', 2)
    W.run(1000)
    W.send(NEWBIE, 'orp-spawn:choose', 'diersville')
    W.run(9000)
    local adaLeft = { x = leftAt.x + 20, y = leftAt.y, z = leftAt.z + 20 }
    W.moveTo(NEWBIE, adaLeft)
    W.run(16000)
    local adaCash = core('GetMoney', NEWBIE, 'cash')
    W.leave(NEWBIE)
    W.run(60000)
    W.join(NEWBIE, STEAM_NEW, 'Newbie')
    c, me = W.client(NEWBIE), W.players[NEWBIE]
    W.run(3000)
    W.send(NEWBIE, 'orp-identity:play', 2)
    W.run(1000)
    check(me.slot == 2 and core('GetCharacter', NEWBIE).firstname == 'Ada', label .. ': back in town, the player picks Ada again')
    local adaBack
    for _, l in ipairs(c.spawn or {}) do if l.id == 'last' then adaBack = l end end
    check(adaBack and dist2d(adaBack, adaLeft) < 2, label .. ': Ada can go on where Ada left, not where Sam stood')
    W.send(NEWBIE, 'orp-spawn:choose', 'last')
    W.run(9000)
    check(dist2d(me.position, adaLeft) < 2 and me.held == nil, label .. ': and stands there')
    check(core('GetMoney', NEWBIE, 'cash') == adaCash and c.kit == nil, label .. ': with her cash, and no kit again')
    W.run((W.config('orp-identity').SwitchCooldownMinutes or 0) * 60000 + 1000)
    W.send(NEWBIE, 'orp-identity:menu')
    W.run(300)
    W.send(NEWBIE, 'orp-identity:play', 1)
    W.run(1000)
    W.send(NEWBIE, 'orp-spawn:choose', 'last')
    W.run(9000)
    check(me.slot == 1 and dist2d(me.position, leftAt) < 2, label .. ': and from there back to Sam, where he left')
    clean('Ada leaves and comes back')

    -- 12. down again and nobody comes: after the wait Sam respawns at the hospital and gets the bill
    local ems = W.config('orp-ems')
    W.down(NEWBIE, { entityId = 6, class = 'zombieBoe', name = 'zombieBoe', isPlayer = false })
    W.run(300)
    pressed = W.press(NEWBIE, 'orp-ems', 'ems_respawn_' .. NEWBIE)
    check(not pressed, label .. ': respawning at the hospital is not offered at once')
    W.run(ems.BleedOutSeconds * 1000 + 500)
    pressed, why = W.press(NEWBIE, 'orp-ems', 'ems_respawn_' .. NEWBIE)
    check(pressed, label .. ': after the wait the downed player can hold E to respawn (' .. tostring(why) .. ')')
    W.run(500)
    check(me.dead == true, label .. ': he dies')
    bankBefore = core('GetMoney', NEWBIE, 'bank')
    W.respawn(NEWBIE)
    W.run(1000)
    check(dist2d(me.position, ems.RespawnPoint) < 2, label .. ': and wakes up at the hospital')
    check(core('GetMoney', NEWBIE, 'bank') == bankBefore - math.min(ems.RespawnFee, bankBefore), label .. ': with the hospital bill')
    check(#W.export('orp-dispatch', 'GetCalls', 'ambulance') == 0, label .. ': and no call is left for the medics')
    W.run(ems.MaxDownedSeconds * 1000)
    check(not me.dead, label .. ': no timer of that fall kills him again')
    clean('a bleed-out')

    -- 13. down, and he leaves the game: coming back, the hospital is the only spawn point and the bill follows
    W.moveTo(NEWBIE, leftAt)
    W.down(NEWBIE, { entityId = 7, class = 'zombieBoe', name = 'zombieBoe', isPlayer = false })
    W.run(300)
    W.leave(NEWBIE)
    W.run(30000)
    check(#W.export('orp-dispatch', 'GetCalls', 'ambulance') == 0, label .. ': the call ends when the downed player leaves')
    W.join(NEWBIE, STEAM_NEW, 'Newbie')
    c, me = W.client(NEWBIE), W.players[NEWBIE]
    W.run(3000)
    W.send(NEWBIE, 'orp-identity:play', 1)
    W.run(1000)
    check(c.spawn and #c.spawn == 1 and c.spawn[1].id == 'ems-hospital', label .. ': coming back, only the hospital is offered')
    bankBefore = core('GetMoney', NEWBIE, 'bank')
    W.send(NEWBIE, 'orp-spawn:choose', 'ems-hospital')
    W.run(9000)
    check(dist2d(me.position, ems.RespawnPoint) < 2 and me.held == nil and me.safe == nil, label .. ': he is at the hospital, free')
    check(core('GetMoney', NEWBIE, 'bank') == bankBefore - math.min(ems.RespawnFee, bankBefore), label .. ': with the hospital bill')
    W.run((W.config('orp-identity').SwitchCooldownMinutes or 0) * 60000 + 1000)
    W.send(NEWBIE, 'orp-identity:menu')
    W.run(300)
    check(c.screen == 'identity', label .. ': and, after the switch wait, can open the character screen: he is no longer down')
    clean('a downed player who left')
end

evening(ORDER_A, 'A')
evening(ORDER_B, 'B')

print(('%d passed, %d failed'):format(passes, failures))
os.exit(failures == 0 and 0 or 1)
