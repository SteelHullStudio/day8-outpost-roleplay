-- Plays orp-daily's real files with the real orp-core on the test server (../tests/world.lua): claiming, the streak, a
-- reward that does not arrive, claims for a character id, players without a character, and the week screen.
-- usage: luajit tests/stub_run.lua <path to resources/[orp]/orp-daily>   (LuaJIT or Lua 5.1: uses setfenv)
local dir = assert(arg[1], 'usage: luajit tests/stub_run.lua <orp-daily folder>')
local root = dir .. '/..'
local World = dofile(root .. '/tests/world.lua')
local Client = dofile(root .. '/tests/client_world.lua')
local json = World.json

local passes, failures = 0, 0
local function check(ok, what)
    if ok then passes = passes + 1; print('PASS ' .. what) else failures = failures + 1; print('FAIL ' .. what) end
end

local A, B = 1, 2
local STEAM = { [A] = '76561198000000401', [B] = '76561198000000402' }
local SECOND, MINUTE, HOUR = 1000, 60000, 3600000
local DAY = 24 * HOUR
local LISTENER = [[
AddEventHandler('orp:log', function(category, message) print(category .. '|' .. message) end)
AddEventHandler('orp:dailyClaimed', function(id, streak, reward) print('claimed|' .. id .. '|' .. streak .. '|' .. tostring(reward.money)) end)
]]

-- a server at noon in January (no clock change near), the server's own clock
local function town(change)
    local W = World.new(root, { 'orp-core', 'orp-daily', 'listener' }, {
        t0 = os.time({ year = 2026, month = 1, day = 12, hour = 12 }),
        config = { ['orp-daily'] = change }, chunks = { listener = { server = LISTENER } },
    })
    function W.enter(src) W.join(src, STEAM[src], 'Walker' .. src) W.run(100) end
    function W.bank(src) return W.export('orp-core', 'GetMoney', src, 'bank') end
    function W.cash(src) return W.export('orp-core', 'GetMoney', src, 'cash') end
    function W.claim(src) W.clearNotes(src) W.send(src, 'orp-daily:claim') W.run(200) end
    function W.claimDaily(who) return W.export('orp-daily', 'ClaimDaily', who) end
    function W.statusOf(who) return W.export('orp-daily', 'GetDailyStatus', who) end
    function W.record(src) return (W.pdata['orp-daily'] and W.pdata['orp-daily'][STEAM[src]] or {}).daily end
    function W.logged(pattern)
        for _, line in ipairs(W.log) do if line:find(pattern) then return line end end
        return nil
    end
    function W.clean(what)
        for _, e in ipairs(W.errors) do print('  error: ' .. e:gsub('\n', '\n    ')) end
        check(#W.errors == 0, what .. ': no script errors')
    end
    return W
end
local function quick(c) c.MinOnlineMinutes = 0 c.Remind = false end

-- 1. a day of a player: wait, reminder, claim, once a day
do
    local W = town()
    W.enter(A)
    W.command(A, '/daily') W.run(200)
    local open = W.client(A).last('orp-daily:open')
    check(open and open[1].waitMinutes == 10 and open[1].next == 1 and #open[1].days == 7, 'the week screen opens and says ten minutes to wait')
    local before = W.bank(A)
    W.claim(A)
    check(W.noted(A, 'be online %d+ more') and W.bank(A) == before and not W.record(A), 'a claim in the first ten minutes is refused and saves nothing')
    W.run(10 * MINUTE + SECOND)
    check(W.saidInChat(A, 'daily reward is ready'), 'a chat line says when the reward is ready')
    before = W.bank(A)
    W.claim(A)
    check(W.bank(A) == before + 250, 'day 1: $250 on the bank')
    check(W.noted(A, 'day 1 in a row: %$250 on the bank$'), 'the player reads what the reward was')
    check(W.saidInChat(A, 'Tomorrow %(day 2%): %$300'), 'and what tomorrow brings')
    check(W.logged('listener: daily|Walker1 claimed the daily reward, day 1: %$250 on the bank$'), 'the claim is in the log, category daily')
    check(W.logged('claimed|' .. STEAM[A] .. '|1|250'), 'orp:dailyClaimed tells other resources')
    local shown = W.client(A).last('orp-daily:refresh')
    check(shown and shown[1].claimed == true and shown[1].next == 2 and shown[1].streak == 1, 'the screen shows it as claimed')
    W.run(3 * SECOND)
    before = W.bank(A)
    W.claim(A)
    check(W.noted(A, 'already claimed today') and W.bank(A) == before, 'a second claim on the same day gives nothing')
    W.clearNotes(A)
    for _ = 1, 10 do W.send(A, 'orp-daily:claim') end
    W.run(200)
    check(#W.players[A].notes <= 1, 'ten claims at once are answered once')
    W.clean('a day')
end

-- 2. the streak: the next day, a missed day, days of grace, the hour a day starts
do
    local W = town(quick)
    W.enter(A)
    W.claim(A)
    W.run(DAY)
    local before = W.bank(A)
    W.claim(A)
    check(W.record(A).streak == 2 and W.bank(A) == before + 300, 'the next day is day 2, with its reward')
    W.run(2 * DAY)
    W.claim(A)
    check(W.record(A).streak == 1 and W.record(A).best == 2 and W.record(A).total == 3, 'a missed day starts again at day 1; the best streak stays')
    W.clean('the streak')

    local G = town(function(c) quick(c) c.GraceDays = 1 end)
    G.enter(A)
    G.claim(A) G.run(2 * DAY) G.claim(A)
    check(G.record(A).streak == 2, 'with one day of grace a missed day keeps the streak')

    local H = town(quick)
    H.enter(A)
    H.run(17 * HOUR + 59 * MINUTE)   -- 05:59
    H.claim(A)
    H.run(30 * SECOND)
    H.claim(A)
    check(H.noted(A, 'already claimed'), 'before six in the morning it is still the day before')
    H.run(MINUTE)
    H.claim(A)
    check(H.record(A).streak == 2, 'from six on it is a new day')
end

-- 3. the last day of the week, and after it
do
    local W = town(quick)
    W.enter(A)
    for _ = 1, 6 do W.claim(A) W.run(DAY) end
    local before = W.bank(A)
    W.claim(A)
    check(W.bank(A) == before + 1500 and W.countItem(A, 'drinkJarBoiledWater') == 3 and W.countItem(A, 'foodCanChili') == 2, 'day 7: the money, three water and two chili')
    local note = W.noted(A, 'day 7 in a row')
    check(note and note.type == 'success' and note.text:find('at your feet', 1, true), 'the player is told where the items are')
    W.run(DAY)
    before = W.bank(A)
    W.claim(A)
    check(W.record(A).streak == 8 and W.bank(A) == before + 250, 'after day 7 the rewards start again, the streak goes on')
    W.clean('a week')

    local L = town(function(c) quick(c) c.Cycle = false end)
    L.enter(A)
    for _ = 1, 7 do L.claim(A) L.run(DAY) end
    before = L.bank(A)
    L.claim(A)
    check(L.bank(A) == before + 1500, 'without Cycle the last reward stays')
end

-- 4. a part of the reward that does not arrive: the player and the staff hear it
do
    local function two(c) quick(c) c.Rewards = { { money = 100, items = { { name = 'drinkJarBoiledWater', count = 3 }, { name = 'foodCanChilli', count = 2 } } } } end
    local W = town(two)
    W.enter(A)
    local give = W.res['orp-daily'].env.GiveItem
    W.res['orp-daily'].env.GiveItem = function(src, item, count, quality)
        if item == 'foodCanChilli' then return false, "unknown item 'foodCanChilli'" end
        return give(src, item, count, quality)
    end
    local before = W.bank(A)
    W.claim(A)
    check(W.bank(A) == before + 100 and W.countItem(A, 'drinkJarBoiledWater') == 3, 'an item that fails does not stop the rest')
    local bad, good = W.noted(A, 'Ask staff'), W.noted(A, 'in a row')
    check(bad and bad.type == 'error' and bad.text:find("2x foodCanChilli (unknown item 'foodCanChilli')", 1, true), 'the player reads which item did not arrive, and why')
    check(good and good.type == 'success' and not good.text:find('foodCanChilli', 1, true) and good.text:find('3x drinkJarBoiledWater', 1, true), 'the reward they read names only what arrived')
    local line = W.logged('listener: daily|.*did not receive')
    check(line and line:find('Walker1', 1, true) and line:find(STEAM[A], 1, true) and line:find('day 1', 1, true) and line:find("2x foodCanChilli (unknown item", 1, true), 'the log names the player, the day, the item and the reason')
    check(W.logged('^orp%-daily: .*did not receive'), 'and so does the server console, for a server without a webhook')
    check(W.logged('claimed the daily reward, day 1: %$100 on the bank, 3x drinkJarBoiledWater$'), 'the line of the claim lists what was handed out')
    check(W.record(A).streak == 1 and W.client(A).last('orp-daily:refresh')[1].claimed == true, 'the day counts as claimed')
    W.clean('a missing item')

    local E = town(two)
    E.enter(A)
    E.res['orp-daily'].env.GiveItem = function() error('bad argument') end
    E.claim(A)
    check(E.noted(A, 'Ask staff.*3x drinkJarBoiledWater.*2x foodCanChilli'), 'an error while giving is told as well, for every item')
    check(E.client(A).last('orp-daily:refresh'), 'and the screen still gets its answer')
    E.clean('an error while giving')

    local N = town(function(c) quick(c) c.Rewards = { { items = { { name = 'gone', count = 1 } } } } end)
    N.enter(A)
    N.res['orp-daily'].env.GiveItem = function() return false, 'player not in the world' end
    N.claim(A)
    check(N.noted(A, 'Ask staff') and not N.noted(A, 'in a row'), 'nothing arrived: no notice that says it did')

    local M = town(function(c) quick(c) c.Rewards = { { money = 99.5 } } end)
    M.enter(A)
    before = M.bank(A)
    M.claim(A)
    check(M.bank(A) == before and M.noted(A, 'Ask staff.*whole number') and M.logged('did not receive'), 'money the bank refuses is told and logged too')
end

-- 5. ClaimDaily and GetDailyStatus with a character id, as another resource would call them
do
    local W = town(function(c) c.Remind = false end)
    W.enter(A) W.enter(B)
    check(W.statusOf(STEAM[A]).waitMinutes == 10 and W.statusOf(A).waitMinutes == 10, 'the status of a character id knows the minutes to wait')
    local ok, why = W.claimDaily(STEAM[A])
    check(ok == false and why:find('be online 10 more', 1, true), 'a character id waits its ten minutes too')
    W.run(10 * MINUTE)
    local before, other = W.bank(A), W.bank(B)
    local done, streak, reward, missing = W.claimDaily(STEAM[A])
    check(done == true and streak == 1 and reward.money == 250 and #missing == 0, 'ClaimDaily with a character id claims')
    check(W.bank(A) == before + 250 and W.bank(B) == other and not W.record(B), 'for that character and nobody else')
    ok, why = W.claimDaily(STEAM[A])
    check(ok == false and why == 'already claimed today', 'once a day')
    check(W.claimDaily(B) == true, 'a player number still works')
    W.leave(A)
    W.run(DAY)
    ok, why = W.claimDaily(STEAM[A])
    check(ok == false and why == 'the player must be online' and W.record(A).streak == 1, 'nobody claims for a character that is not online')
    check(W.statusOf(STEAM[A]).waitMinutes == 10 and W.statusOf(STEAM[A]).next == 2, 'their status can be read')
    check(W.statusOf('76561198000000499') == nil, 'and there is none for a character that does not exist')
    ok, why = W.claimDaily('76561198000000499')
    check(ok == false and why == 'no character loaded', 'nor a claim')
    W.clean('character ids')

    local F = town(function(c) quick(c) c.Rewards = { { items = { { name = 'gone', count = 4 } } } } end)
    F.enter(A)
    F.res['orp-daily'].env.GiveItem = function() return false, "unknown item 'gone'" end
    local _, _, _, left = F.claimDaily(STEAM[A])
    check(type(left) == 'table' and #left == 1 and left[1].item == 'gone' and left[1].count == 4 and left[1].reason == "unknown item 'gone'", 'the resource that claimed hears what did not arrive')
    check(F.noted(A, 'Ask staff'), 'and so does the player')
end

-- 6. without a character: both commands say so
do
    local W = town(quick)
    W.enter(A)
    W.pdata['orp-core'][STEAM[A]].character = nil
    for _, name in ipairs({ 'daily', 'streak' }) do
        W.clearNotes(A)
        W.command(A, '/' .. name) W.run(200)
        local n = W.noted(A, 'no character loaded')
        check(n and n.type == 'error', '/' .. name .. ' without a character says so')
    end
    check(not W.client(A).last('orp-daily:open'), 'and no screen opens')
    W.clean('no character')
end

-- 7. a client can only claim for itself; a very long reward still gets its answer; a deleted character starts afresh
do
    local W = town(function(c)
        quick(c)
        local items = {}
        for i = 1, 12 do items[i] = { name = 'aRatherLongItemName' .. i, count = i } end
        c.Rewards = { { money = 50, account = 'cash', items = items } }
    end)
    W.enter(A) W.enter(B)
    W.send(B, 'orp-daily:claim', A) W.run(200)
    check(W.record(B) and not W.record(A), 'a claim is for the player who sent it, whatever it names')
    local note = W.noted(B, 'in a row')
    check(note and #note.text <= 200 and W.client(B).last('orp-daily:refresh'), 'a reward too long for a notice is shortened and the screen gets its answer')
    check(W.countItem(B, 'aRatherLongItemName12') == 12, 'and all of it is handed out')
    W.emit('orp:characterDeleted', STEAM[B])
    check(not W.record(B), 'a deleted character leaves nothing behind')
    W.clean('a long reward')
end

-- 8. without the screen, /daily claims from chat
do
    local W = town(function(c) quick(c) c.UseNui = false end)
    W.enter(A)
    local before = W.bank(A)
    W.command(A, '/daily') W.run(200)
    check(W.bank(A) == before + 250 and not W.client(A).last('orp-daily:open'), 'UseNui false: /daily claims at once')
    W.clearNotes(A)
    W.command(A, '/streak') W.run(200)
    check(W.saidInChat(A, 'Streak: 1 day%(s%), best 1, claimed 1 time%(s%)%. Today is claimed%.'), '/streak tells the streak')
    W.clean('chat only')
end

-- 9. the player's game: the screen, its keyboard and its button
do
    local W = town(quick)
    W.enter(A)
    local C = Client.attach(W, A, root, { 'orp-daily' })
    local daily = C.res['orp-daily']
    daily.env.GetItemInfo = function(name) return name == 'foodCanChili' and { label = 'Can of Chili', icon = 'foodCanChiliIcon' } or nil end
    W.command(A, '/daily') W.run(200)
    local shown = daily.lastPage.open and json.decode(daily.lastPage.open)
    check(shown and daily.focus == true, 'the screen opens and takes the keyboard')
    local items = shown and shown.data.days[7].items or { {}, {} }
    check(items[2].label == 'Can of Chili' and items[2].icon == 'foodCanChiliIcon' and items[1].label == 'drinkJarBoiledWater', "items carry the game's own name and icon")
    local before = W.bank(A)
    C.nui('orp-daily', 'claim') W.run(200)
    check(W.bank(A) == before + 250 and daily.lastPage.refresh and json.decode(daily.lastPage.refresh).data.claimed == true, 'the button claims and the screen follows')
    C.nui('orp-daily', 'close')
    check(daily.focus == false and daily.lastPage.close ~= nil, 'closing gives the keyboard back')
    daily.lastPage.refresh = nil
    W.run(3 * SECOND)
    W.claim(A)
    check(daily.lastPage.refresh == nil and daily.focus == false, 'a closed screen is not opened by an answer')
    check(#C.errors == 0, 'the screen: no script errors ' .. table.concat(C.errors, ' '))
    W.clean('the screen')
end

print(('%d passed, %d failed'):format(passes, failures))
os.exit(failures == 0 and 0 or 1)
