local core, dispatch = exports['orp-core'], exports['orp-dispatch']
local shops, order = {}, {}
local robberies = {}

local function native(name) return rawget(_G, name) end
local function cur(n, black) return (black and 'black $' or '$') .. tostring(math.floor(n)) end

local function charId(player)
    if type(player) == 'string' then return (player:match('^%d+$') or player:match('^%d+#%d+$')) and player or nil end
    if type(player) ~= 'number' or player <= 0 then return nil end
    local byChar = rawget(_G, 'GetPlayerCharacterId')
    if byChar then return byChar(player) end
    local s = GetPlayerSteamId(player)
    return s and (s:gsub('^Steam_', '')) or nil
end

local function sourceOf(id)
    for _, p in ipairs(core:GetOnlinePlayers()) do if p.id == id then return p.source end end
    return nil
end

local function nameOf(id)
    local c = id and core:GetCharacter(id)
    return c and c.name or tostring(id)
end

local function say(s, t) if type(s) == 'number' and s > 0 then SendChatMessage(s, t) end end
local function notify(s, t, kind)
    if type(s) ~= 'number' or s <= 0 then return end
    local n = native('Notify')
    if n then n(s, t, { type = kind or 'info' }) else SendChatMessage(s, t) end
end

local function log(message) TriggerEvent('orp:log', 'trader', message, {}) end

local function build()
    for _, def in ipairs(Config.Shops) do
        local s = {}
        for k, v in pairs(def) do s[k] = v end
        s.entries, s.index, s.catalogOf, s.buysIndex = {}, {}, {}, {}
        for _, cat in ipairs(def.sells or {}) do
            for _, e in ipairs(Config.Catalogs[cat] or {}) do
                if not s.index[e.item] then
                    local entry = { item = e.item, price = e.price, max = e.stock or Config.DefaultStock, catalog = cat }
                    s.entries[#s.entries + 1] = entry
                    s.index[e.item] = entry
                end
            end
        end
        for _, cat in ipairs(def.buys or {}) do
            for _, e in ipairs(Config.Catalogs[cat] or {}) do s.buysIndex[e.item] = { item = e.item, price = e.price, fixed = true } end
        end
        if def.kind == 'trader' or def.kind == 'store' then
            for item, entry in pairs(s.index) do s.buysIndex[item] = entry end
            for _, cat in ipairs(def.buysAlso or {}) do
                for _, e in ipairs(Config.Catalogs[cat] or {}) do
                    if not s.buysIndex[e.item] then s.buysIndex[e.item] = { item = e.item, price = e.price, max = e.stock or Config.DefaultStock, extra = true } end
                end
            end
        end
        shops[s.id] = s
        order[#order + 1] = s
    end
end

local function blackOnly(s) return s.kind == 'blackmarket' end

local function stock(shopId)
    local s = shops[shopId]
    local now = os.time()
    local result
    UpdateResourceKvp('stock:' .. shopId, function(st)
        st = st or { t = now, items = {} }
        st.items = st.items or {}
        local hours = math.max(0, now - (st.t or now)) / 3600
        local rate = Config.RestockPercentPerHour / 100 * hours
        for _, e in ipairs(s.entries) do
            local n = st.items[e.item]
            if n == nil then n = e.max end
            if n < e.max then n = math.min(e.max, n + e.max * rate) end
            st.items[e.item] = n
        end
        for item, b in pairs(s.buysIndex) do
            if b.extra then
                local n = st.items[item] or b.max
                if n > b.max then n = math.max(b.max, n - b.max * rate) end
                st.items[item] = n
            end
        end
        st.t = now
        result = {}
        for item, n in pairs(st.items) do result[item] = math.floor(n) end
        return st
    end)
    return result
end

local function changeStock(shopId, item, delta, max)
    local ok, left = true, nil
    UpdateResourceKvp('stock:' .. shopId, function(st)
        st = st or { t = os.time(), items = {} }
        st.items = st.items or {}
        local n = (st.items[item] or max or 0) + delta
        if n < 0 then ok = false; return st end
        if max and n > max * Config.MaxStockFactor then n = max * Config.MaxStockFactor end
        st.items[item], left = n, n
        return st
    end)
    return ok, left
end

local function priceFactor(n, max)
    if max <= 0 then return 1 end
    local r = n / max
    if r <= 1 then return Config.PriceAtEmpty + (Config.PriceAtFull - Config.PriceAtEmpty) * r end
    local f = Config.PriceAtFull - (Config.PriceAtFull - Config.PriceFloor) * math.min(1, r - 1)
    return math.max(Config.PriceFloor, f)
end

local function hash(text)
    local h = 7
    for i = 1, #text do h = (h * 31 + text:byte(i)) % 1000003 end
    return h
end

local function dealOf(s)
    if #s.entries == 0 then return nil end
    return s.entries[hash(os.date('%Y-%m-%d') .. s.id) % #s.entries + 1].item
end

local function repTier(id, shopId)
    local rep = GetPlayerData(id, 'rep') or {}
    local spent, tier = rep[shopId] or 0, nil
    for _, t in ipairs(Config.Reputation) do if spent >= t.spent then tier = t end end
    return tier, spent
end

local function discountFor(id, s, item)
    local total, parts = 0, {}
    local tier = repTier(id, s.id)
    if tier then total = total + tier.discount; parts[#parts + 1] = tier.label .. ' -' .. tier.discount .. '%' end
    if s.jobDiscounts and core:GetCharacter(id) then
        local j = core:GetJob(id)
        local d = s.jobDiscounts[j.name]
        if d and core:IsOnDuty(id) then total = total + d; parts[#parts + 1] = j.label .. ' -' .. d .. '%' end
    end
    if item and dealOf(s) == item then total = total + Config.DealPercent; parts[#parts + 1] = 'deal -' .. Config.DealPercent .. '%' end
    return math.min(total, Config.MaxDiscount), parts
end

local function piecePrice(entry, n, d)
    return math.max(1, math.floor(entry.price * priceFactor(n, entry.max) * (100 - d) / 100 + 0.5))
end

local function unitPrice(s, entry, n, id)
    return piecePrice(entry, n, id and discountFor(id, s, entry.item) or 0)
end

local function quoteBuy(player, shopId, what, count)
    local id, s = charId(player), shops[shopId]
    if not id or not core:GetCharacter(id) then return false, 'unknown player' end
    if not s then return false, 'unknown shop' end
    if s.kind == 'buyer' then return false, 'this place only buys' end
    local entry = s.entries[tonumber(what) or 0] or s.index[what]
    if not entry then return false, 'not sold here (/shop)' end
    local n = tonumber(count or 1)
    if not n or n < 1 or n ~= math.floor(n) then return false, 'a whole number' end
    if n > Config.MaxPerPurchase then return false, ('at most %d at a time'):format(Config.MaxPerPurchase) end
    local need = s.license and s.license[entry.catalog]
    if need and not core:HasLicense(id, need) then return false, ('you need a %s licence (police)'):format(need) end
    local have = stock(shopId)[entry.item] or 0
    if have < n then return false, ('only %d in stock'):format(have) end
    -- piece by piece, as the shelf empties: one price for the whole lot would let a big buyer resell at a profit
    local d = discountFor(id, s, entry.item)
    local total = 0
    for i = 0, n - 1 do total = total + piecePrice(entry, have - i, d) end
    return true, { item = entry.item, count = n, unit = piecePrice(entry, have, d), total = total, entry = entry }
end

local function buy(player, shopId, what, count, account)
    local id = charId(player)
    local ok, q = quoteBuy(id, shopId, what, count)
    if not ok then return false, q end
    local s = shops[shopId]
    local src = sourceOf(id)
    if not src then return false, 'the buyer must be online' end
    local acc = blackOnly(s) and 'black' or account
    if not blackOnly(s) and acc ~= 'cash' and acc ~= 'bank' then acc = core:GetMoney(id, 'cash') >= q.total and 'cash' or 'bank' end
    local paid, err = core:RemoveMoney(id, acc, q.total, ('%s at %s'):format(q.item, shopId))
    if not paid then return false, ('not enough %s money (%s)'):format(acc, tostring(err)) end
    if not changeStock(shopId, q.item, -q.count, q.entry.max) then
        core:AddMoney(id, acc, q.total, 'refund ' .. shopId)
        return false, 'sold out just now'
    end
    local given, gerr = GiveItem(src, q.item, q.count)
    if not given then
        changeStock(shopId, q.item, q.count, q.entry.max)
        core:AddMoney(id, acc, q.total, 'refund ' .. shopId)
        return false, 'could not hand it over: ' .. tostring(gerr)
    end
    UpdatePlayerData(id, 'rep', function(r) r = r or {}; r[shopId] = (r[shopId] or 0) + q.total; return r end)
    log(('%s bought %s x%d at %s for %s (%s)'):format(nameOf(id), q.item, q.count, shopId, cur(q.total), acc))
    TriggerEvent('orp:traderBuy', id, shopId, q.item, q.count, q.total, acc)
    q.account = acc
    q.entry = nil
    return true, q
end

local function today() return os.date('%Y-%m-%d') end

local function quoteSell(player, shopId, item, count)
    local id, s = charId(player), shops[shopId]
    if not id or not core:GetCharacter(id) then return false, 'unknown player' end
    if not s then return false, 'unknown shop' end
    if blackOnly(s) then return false, 'he does not buy' end
    local b = s.buysIndex[item]
    if not b then return false, 'not bought here (/prices)' end
    if s.job and core:GetJob(id).name ~= s.job then return false, ('only %s sell here (/jobs)'):format(s.job) end
    local n = tonumber(count)
    if not n or n < 1 or n ~= math.floor(n) then return false, 'a whole number' end
    n = math.min(n, Config.MaxPerSale)
    local unit, total
    if b.fixed then
        unit = b.price
        local st = GetPlayerData(id, 'buyerSales')
        local room = Config.BuyerDailyCap - ((st and st.day == today()) and st.total or 0)
        if room < unit then return false, 'you sold the most for today' end
        n = math.min(n, math.floor(room / unit))
        total = unit * n
    else
        local have = stock(shopId)[item] or b.max
        local space = math.floor(b.max * Config.MaxStockFactor - have)
        if space < 1 then return false, 'the shop has enough of that' end
        n = math.min(n, space)
        local function pays(k) return math.floor(b.price * priceFactor(k, b.max) * Config.SellPercent / 100) end
        unit = pays(have)
        if unit < 1 then return false, 'worth nothing here' end
        -- piece by piece as the shelf fills, and only the pieces still worth something
        local sold = 0
        total = 0
        while sold < n and pays(have + sold) >= 1 do total, sold = total + pays(have + sold), sold + 1 end
        n = sold
    end
    return true, { item = item, count = n, unit = unit, total = total, fixed = b.fixed == true }
end

local function payoutSell(player, shopId, q)
    local id, s = charId(player), shops[shopId]
    if not id or not s then return false, 'unknown player or shop' end
    if q.fixed then
        local allowed = false
        UpdatePlayerData(id, 'buyerSales', function(st)
            if not st or st.day ~= today() then st = { day = today(), total = 0 } end
            if st.total + q.total <= Config.BuyerDailyCap then
                st.total = st.total + q.total
                allowed = true
            end
            return st
        end)
        if not allowed then return false, 'you sold the most for today' end
        local paid, err = core:AddMoney(id, 'bank', q.total, ('sold %s x%d'):format(q.item, q.count))
        if not paid then
            UpdatePlayerData(id, 'buyerSales', function(st)
                if st and st.day == today() then st.total = math.max(0, st.total - q.total) end
                return st
            end)
            return false, err
        end
    else
        local paid, err = core:AddMoney(id, 'cash', q.total, ('sold %s x%d'):format(q.item, q.count))
        if not paid then return false, err end
        local b = s.buysIndex[q.item]
        changeStock(shopId, q.item, q.count, b.max)
    end
    log(('%s sold %s x%d at %s for %s'):format(nameOf(id), q.item, q.count, shopId, cur(q.total)))
    TriggerEvent('orp:traderSell', id, shopId, q.item, q.count, q.total)
    return true
end

local function policeOnDuty() return #core:GetPlayersOnDuty('police') end

local function canRob(player, shopId)
    local id, s = charId(player), shops[shopId]
    if not id or not s then return false, 'unknown' end
    if not s.robbable then return false, 'this place cannot be robbed' end
    if robberies[shopId] then return false, 'already being robbed' end
    if policeOnDuty() < Config.Robbery.MinPolice then return false, 'the till is empty right now (not enough police on duty)' end
    local last = GetResourceKvp('robbed:' .. shopId)
    if last and os.time() - last < Config.Robbery.CooldownMinutes * 60 then return false, 'the till is empty, it was robbed not long ago' end
    return true
end

-- A running robbery is also kept on disk, so an ensure of this resource does not swallow the take.
local function account(src) return tostring(GetPlayerSteamId(src) or GetPlayerName(src)) end
local function endRobbery(shopId)
    robberies[shopId] = nil
    DeleteResourceKvp('robbery:' .. shopId)
end

local function runRobbery(shopId, first)
    local r = robberies[shopId]
    local source, id = r.source, r.robber
    local ticks = math.ceil(Config.Robbery.Seconds / 5)
    local function tick(i)
        if robberies[shopId] ~= r then return end
        if not GetPlayer(source) or not IsPlayerInZone(source, 'shop_' .. shopId) then
            endRobbery(shopId)
            notify(source, 'You left: the robbery failed.', 'error')
            log(('robbery at %s failed (left)'):format(shopId))
            return
        end
        if i >= ticks then
            endRobbery(shopId)
            local take = math.random(Config.Robbery.Take[1], Config.Robbery.Take[2])
            core:AddMoney(id, 'black', take, 'robbery ' .. shopId)
            notify(source, ('You got %s. Get out.'):format(cur(take, true)), 'success')
            log(('%s robbed %s for %s'):format(nameOf(id), shopId, cur(take, true)))
            TriggerEvent('orp:storeRobbed', id, shopId, take)
            return
        end
        if i % 3 == 0 then notify(source, ('Emptying the till... %d s'):format((ticks - i) * 5)) end
        SetTimeout(5000, function() tick(i + 1) end)
    end
    SetTimeout(5000, function() tick(first) end)
end

local function startRobbery(source, shopId)
    local ok, err = canRob(source, shopId)
    if not ok then return false, err end
    local s, id = shops[shopId], charId(source)
    robberies[shopId] = { robber = id, source = source, started = os.time() }
    SetResourceKvp('robbery:' .. shopId, { robber = id, source = source, started = os.time(), account = account(source) })
    SetResourceKvp('robbed:' .. shopId, os.time())
    dispatch:AddCall('police', nil, ('Silent alarm: robbery at %s'):format(s.label), s.pos, 'ALARM')
    log(('%s started robbing %s'):format(nameOf(id), shopId))
    runRobbery(shopId, 1)
    return true
end

local function here(source, kind)
    for _, s in ipairs(order) do
        if (not kind or s.kind == kind) and IsPlayerInZone(source, 'shop_' .. s.id) then return s end
    end
    return nil
end

local function targetUp()
    local ok, r = pcall(function() return exports['orp-target']:IsReady() end)
    return ok and r == true
end

local function shopMenu(source, s)
    if not targetUp() then return false end
    local id = charId(source)
    local black = blackOnly(s)
    local items = {}
    if s.kind ~= 'buyer' then
        local st, deal = stock(s.id), dealOf(s)
        items[#items + 1] = { header = true, label = 'Buy' }
        for i, e in ipairs(s.entries) do
            local n = st[e.item] or 0
            local need = s.license and s.license[e.catalog]
            local hasLic = not need or (id and core:HasLicense(id, need))
            local notes = {}
            notes[#notes + 1] = n > 0 and (n .. ' in stock') or 'sold out'
            if e.item == deal then notes[#notes + 1] = 'deal of the day' end
            if need then notes[#notes + 1] = need .. ' licence' .. (hasLic and '' or ' needed') end
            local inputs = { { name = 'count', label = 'How many', type = 'number', min = 1, max = math.max(1, math.min(n, Config.MaxPerPurchase)), default = 1 } }
            if not black then
                inputs[2] = { name = 'pay', label = 'Pay with', type = 'select', options = {
                    { value = 'auto', label = 'Cash, else bank' }, { value = 'cash', label = 'Cash' }, { value = 'bank', label = 'Bank' } } }
            end
            items[#items + 1] = { item = e.item, label = e.item, right = cur(unitPrice(s, e, n, id), black),
                description = table.concat(notes, ', '), disabled = (n < 1 or not hasLic) or nil,
                command = black and ('buy %d {count}'):format(i) or ('buy %d {count} {pay}'):format(i), inputs = inputs }
        end
    end
    local function open(extra)
        for _, it in ipairs(extra or {}) do items[#items + 1] = it end
        if s.robbable then
            items[#items + 1] = { header = true, label = 'Other' }
            items[#items + 1] = { label = 'Rob the store', icon = '!', command = 'robstore',
                description = 'The police get an alarm', confirm = 'Rob ' .. s.label .. '?' }
        end
        local _, parts = discountFor(id, s, nil)
        local tier, spent = repTier(id, s.id)
        local sub = #parts > 0 and table.concat(parts, ', ')
            or (not tier and Config.Reputation[1] and ('Spend %s more for %s'):format(cur(Config.Reputation[1].spent - spent), Config.Reputation[1].label))
            or nil
        if s.kind == 'buyer' and s.job then sub = 'Buys from ' .. s.job .. 's' end
        pcall(function() exports['orp-target']:OpenMenu(source, { title = s.label, subtitle = sub, items = items }) end)
    end
    if black or not next(s.buysIndex) then open() return true end
    GetInventory(source, function(list)
        local carried = {}
        for _, it in ipairs(list or {}) do
            if it.name and (it.count or 0) > 0 then carried[it.name] = (carried[it.name] or 0) + it.count end
        end
        local extra, names = {}, {}
        for item in pairs(s.buysIndex) do if carried[item] then names[#names + 1] = item end end
        table.sort(names)
        if #names > 0 then extra[1] = { header = true, label = 'Sell' } end
        for _, item in ipairs(names) do
            local ok, q = quoteSell(id, s.id, item, 1)
            local c = math.min(carried[item], Config.MaxPerSale)
            extra[#extra + 1] = { item = item, label = item, right = ok and (cur(q.unit) .. ' each') or '-',
                description = ok and ('You carry %d'):format(carried[item]) or tostring(q), disabled = not ok or nil,
                command = ('sell %s {count}'):format(item),
                inputs = { { name = 'count', label = 'How many', type = 'number', min = 1, max = c, default = c } } }
        end
        if #names == 0 and s.kind == 'buyer' then
            extra[1] = { label = 'You carry nothing they buy', disabled = true }
        end
        open(extra)
    end)
    return true
end

local function showMenu(source, s)
    if shopMenu(source, s) then return end
    local id = charId(source)
    if s.kind == 'buyer' then
        local items = {}
        for item, b in pairs(s.buysIndex) do items[#items + 1] = ('%s %s'):format(item, cur(b.price)) end
        table.sort(items)
        say(source, ('[ffd200]%s[-] buys from %s: %s. /sell <item> <count|all>'):format(s.label, s.job or 'everyone', table.concat(items, ', ')))
        return
    end
    local st, deal = stock(s.id), dealOf(s)
    local tier, spent = repTier(id, s.id)
    local _, parts = discountFor(id, s, nil)
    say(source, ('[ffd200]%s[-]%s%s'):format(s.label, #parts > 0 and (' (' .. table.concat(parts, ', ') .. ')') or '',
        tier and '' or (Config.Reputation[1] and (' - spend %s more for %s'):format(cur(Config.Reputation[1].spent - spent), Config.Reputation[1].label) or '')))
    for i, e in ipairs(s.entries) do
        local n = st[e.item] or 0
        local need = s.license and s.license[e.catalog]
        say(source, ('%d. %s %s%s, %s%s'):format(i, e.item, cur(unitPrice(s, e, n, id), blackOnly(s)),
            e.item == deal and ' [ffd200]DEAL[-]' or '', n > 0 and (n .. ' in stock') or 'sold out',
            need and (' (' .. need .. ' licence)') or ''))
    end
    say(source, '/buy <number> [count] [cash|bank]' .. (s.kind ~= 'blackmarket' and ', /sell <item> <count|all>' or '') .. (s.robbable and ', /robstore' or ''))
end

RegisterCommand('shop', function(source)
    local s = here(source)
    if not s then return say(source, 'Not at a shop. Shops show on the map; /shops lists them.') end
    showMenu(source, s)
end, { help = 'What the shop you stand in sells' })

RegisterCommand('shops', function(source)
    local p = GetPlayer(source)
    for _, s in ipairs(order) do
        if s.kind ~= 'blackmarket' then
            local d = p and math.sqrt((p.position.x - s.pos.x) ^ 2 + (p.position.z - s.pos.z) ^ 2) or 0
            say(source, ('%s (%s): %d m'):format(s.label, s.kind, math.floor(d)))
        end
    end
end, { help = 'Every trader, shop and buyer with its distance' })

RegisterCommand('buy', function(source, args)
    local s = here(source)
    if not s then return say(source, 'Not at a shop (/shops).') end
    if not args[1] then return showMenu(source, s) end
    local ok, q = buy(source, s.id, args[1], args[2] or 1, args[3])
    if not ok then return notify(source, 'Not bought: ' .. tostring(q), 'error') end
    notify(source, ('Bought %s x%d for %s (%s). It is at your feet.'):format(q.item, q.count, cur(q.total, q.account == 'black'), q.account), 'success')
end, { help = 'Buys at the shop you stand in', params = { { name = 'number', help = 'or item name' }, { name = 'count' }, { name = 'pay', help = 'cash or bank' } } })

local selling = {}

AddEventHandler('playerDropped', function(player)
    if player and player.source then selling[player.source] = nil end
end)

RegisterCommand('sell', function(source, args)
    local s = here(source)
    if not s then return say(source, 'Sell at a trader, a shop or a job buyer (/shops).') end
    local item = args[1]
    if not item then return say(source, 'Usage: /sell <item> <count|all>') end
    if selling[source] then return notify(source, 'Sale already in progress.', 'error') end
    -- the character that sells is paid, also when the game's answer comes after the player left
    local id = charId(source)
    selling[source] = true
    local function finish() selling[source] = nil end
    -- TakeItem and GetItemCount raise a Lua error for an item the game does not know: the sale must not stay locked
    local function ask(native, ...)
        local ok, err = pcall(native, ...)
        if not ok then
            finish()
            notify(source, 'Not sold: ' .. tostring(err), 'error')
        end
    end
    local function sellCount(count)
        local ok, q = quoteSell(id, s.id, item, count)
        if not ok then finish(); return notify(source, 'Not sold: ' .. tostring(q), 'error') end
        ask(TakeItem, source, item, q.count, function(taken, why)
            finish()
            if not taken then return notify(source, 'Not sold: ' .. tostring(why), 'error') end
            local paid, perr = payoutSell(id, s.id, q)
            if not paid then
                GiveItem(source, item, q.count)
                return notify(source, 'Not sold: ' .. tostring(perr), 'error')
            end
            notify(source, ('Sold %s x%d for %s (%s).'):format(item, q.count, cur(q.total), q.fixed and 'bank' or 'cash'), 'success')
        end)
    end
    if not args[2] or args[2] == 'all' then
        if not s.buysIndex[item] then finish(); return notify(source, 'Not bought here (/prices).', 'error') end
        ask(GetItemCount, source, item, function(c)
            if not c or c < 1 then finish(); return notify(source, 'You carry none.', 'error') end
            sellCount(c)
        end)
    else
        sellCount(args[2])
    end
end, { help = 'Sells to the trader, shop or job buyer you stand in', params = { { name = 'item' }, { name = 'count', help = 'a number or all' } } })

RegisterCommand('prices', function(source)
    local s = here(source)
    if not s then return say(source, 'Not at a shop (/shops).') end
    local id = charId(source)
    local list = {}
    for item in pairs(s.buysIndex) do
        local ok, q = quoteSell(id, s.id, item, 1)
        list[#list + 1] = ('%s %s'):format(item, ok and cur(q.unit) or '-')
    end
    table.sort(list)
    say(source, ('[ffd200]%s[-] buys: %s'):format(s.label, #list > 0 and table.concat(list, ', ') or 'nothing'))
end, { help = 'What the place you stand in pays per piece' })

RegisterCommand('robstore', function(source)
    local s = here(source, 'store')
    if not s then return say(source, 'Not in a store.') end
    local ok, err = startRobbery(source, s.id)
    if not ok then return notify(source, tostring(err), 'error') end
    notify(source, ('Robbing %s: stay inside %d s. The police got an alarm.'):format(s.label, Config.Robbery.Seconds), 'error')
end, { help = 'Robs the store you stand in' })

AddEventHandler('zoneEnter', function(player, zone)
    local id = zone:match('^shop_(.+)$')
    local s = id and shops[id]
    if not s then return end
    if native('AddInteraction') then return end
    say(player.source, ('[ffd200]%s[-]: %s'):format(s.label, s.kind == 'buyer' and '/prices, /sell <item> <count|all>' or '/shop, /buy, /sell'))
end)

AddEventHandler('interactionPressed', function(player, iid)
    local id = type(iid) == 'string' and iid:match('^shop_(.+)$')
    local s = id and shops[id]
    if s then showMenu(player.source, s) end
end)

AddEventHandler('orp:characterDeleted', function(id)
    DeletePlayerData(id, 'rep')
    DeletePlayerData(id, 'buyerSales')
end)

AddEventHandler('onResourceStart', function(name, restarted)
    if name ~= GetCurrentResourceName() then return end
    build()
    -- after an ensure the robber goes on where he was; after a server start the robbery is over
    for _, key in ipairs(GetResourceKvpKeys('robbery:') or {}) do
        local shopId, r = key:sub(9), GetResourceKvp(key)
        local src = type(r) == 'table' and tonumber(r.source) or nil
        if restarted and shops[shopId] and src and GetPlayer(src) and account(src) == r.account and tostring(charId(src)) == tostring(r.robber) then
            robberies[shopId] = { robber = r.robber, source = src, started = tonumber(r.started) or os.time() }
            runRobbery(shopId, math.max(1, math.floor((os.time() - robberies[shopId].started) / 5)))
        else
            DeleteResourceKvp(key)
        end
    end
    local addI, addB, addM = native('AddInteraction'), native('AddBlip'), native('AddMarker')
    for _, s in ipairs(order) do
        AddZone('shop_' .. s.id, { type = 'sphere', center = s.pos, radius = s.radius })
        if addI then addI('shop_' .. s.id, { pos = s.pos, radius = 2.5, text = 'Press {key} to ' .. (s.kind == 'buyer' and 'sell to ' or 'open ') .. s.label }) end
        if addB and s.blip then addB('shop_' .. s.id, { pos = s.pos, icon = s.blip.icon, label = s.label }) end
        if addM then addM('shop_' .. s.id, { pos = { x = s.pos.x, y = s.pos.y - 0.95, z = s.pos.z }, type = 'cylinder', color = { r = 255, g = 210, b = 0, a = 90 }, size = { x = 1.2, y = 0.4, z = 1.2 }, drawDistance = 25 }) end
    end
    local switch, legacy = native('SetWorldSystem'), native('DisableAllTraders')
    local off = false
    if Config.DisableVanillaTraders then
        if switch then off = pcall(switch, 'traders', false) end
        if not off and legacy then off = pcall(legacy) end
    end
    local items = 0
    for _, s in ipairs(order) do items = items + #s.entries end
    local function yn(f) return f and 'on' or 'not in this Day8' end
    print(('%d shops, %d items for sale; vanilla traders %s; prompts %s, blips %s, markers %s'):format(#order, items,
        not Config.DisableVanillaTraders and 'kept' or (off and 'switched off' or 'still on (this Day8 cannot switch them off)'),
        yn(addI), yn(addB), yn(addM)))
end)

exports('GetShops', function()
    local list = {}
    for _, s in ipairs(order) do list[#list + 1] = { id = s.id, label = s.label, kind = s.kind, pos = s.pos } end
    return list
end)
exports('GetStock', function(shopId) return shops[shopId] and stock(shopId) or nil end)
exports('QuoteBuy', function(player, shopId, what, count)
    local ok, q = quoteBuy(player, shopId, what, count)
    if ok then q.entry = nil end
    return ok, q
end)
exports('Buy', buy)
exports('QuoteSell', quoteSell)
exports('PayoutSell', payoutSell)
exports('GetDeal', function(shopId) return shops[shopId] and dealOf(shops[shopId]) or nil end)
exports('GetReputation', function(player, shopId) local id = charId(player) local t, spent = repTier(id, shopId) return spent, t and t.label or nil end)
exports('CanRob', canRob)
exports('ChangeStock', function(shopId, item, delta)
    local s = shops[shopId]
    local e = s and (s.index[item] or s.buysIndex[item])
    if not e then return false end
    return changeStock(shopId, item, delta, e.max)
end)

AddEventHandler('onResourceStop', function(name)
    if name ~= GetCurrentResourceName() or not Config.DisableVanillaTraders then return end
    local reset = rawget(_G, 'ResetWorldSystem')
    if reset then pcall(reset, 'traders') end
end)
