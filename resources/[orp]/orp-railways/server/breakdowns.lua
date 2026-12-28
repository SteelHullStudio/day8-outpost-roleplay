-- Breakdowns: a locomotive whose engine gave out, or a burnt-out one, becomes a call for the railway company: a mark on the
-- map for who is on duty, and pay for who repairs it on the spot or tows it to a depot. Clearing the line pays more the more
-- trains wait behind it. Who drove it into something pays a share; the company insures the rest. The health itself is that of
-- d8-rails (Config.Damage there); without it there are no calls.

local open = {} -- car id -> { id, car, trainId, pos, at, wreck, by, reckless, work = { [source] = percent } }
Railways.breakdowns = open
local lastHit = {} -- car id -> { cause, by }: what hurt it last
local nextId = 1

local STANDARD = { Enabled = true, RepairPay = 250, PayPerPercent = 10, TowPay = 700, WreckBonus = 400, PerWaiting = 75, WaitingRadius = 500, CarelessPercent = 25, DoneAtPercent = 30, ExpireMinutes = 60 }
local function C(key)
    local own = Config.Breakdowns
    if type(own) == 'table' and type(own[key]) == type(STANDARD[key]) then return own[key] end
    return STANDARD[key]
end

local CARELESS = { block = true, train = true, track = true, derailed = true, vehicle = true }

local function carAt(trainId, index)
    local live = GetTrain(tonumber(trainId) or -1)
    return live and live.cars and live.cars[index], live
end

local function crew()
    local c = Railways.core()
    local ok, list = pcall(function() return c:GetPlayersOnDuty(Config.Job or 'railways') end)
    return ok and type(list) == 'table' and list or {}
end

local marked = nil -- who saw the marks last time, so they are only sent again when somebody came on duty or left
local function marks(always)
    local add, take = rawget(_G, 'AddBlip'), rawget(_G, 'RemoveBlip')
    if not add or not take or Config.Blips == false then return end
    local who = crew()
    table.sort(who)
    local key = table.concat(who, ',')
    if not always and key == marked then return end
    marked = key
    for _, b in pairs(open) do
        take('orpr:breakdown:' .. b.id)
        if who[1] then
            add('orpr:breakdown:' .. b.id, { pos = b.pos, label = b.wreck and 'Burnt-out train' or 'Train breakdown', icon = Config.DepotBlipSprite or 'ui_game_symbol_wrench',
                color = { r = 230, g = 90, b = 40 }, map = true, compass = true, visibleTo = who })
        end
    end
end

-- Trains that stand still near it, besides its own.
local function waiting(b)
    local n, r = 0, C('WaitingRadius')
    for _, tid in ipairs(GetTrains() or {}) do
        local t = tid ~= b.trainId and GetTrain(tid)
        if t and t.front and Railways.d8Call('GetTrainDriver', tid) and math.abs(tonumber(t.speedKmh) or 0) < 3 and Railways.dist2d(t.front, b.pos) < r then n = n + 1 end
    end
    return n
end

local function close(b)
    open[b.car] = nil
    local take = rawget(_G, 'RemoveBlip')
    if take then take('orpr:breakdown:' .. b.id) end
end

local function call(trainId, index, wreck, by)
    if not C('Enabled') then return end
    local car, live = carAt(trainId, index)
    if not car or not car.id or not car.loco or not live.front then return end
    local b, hit = open[car.id], lastHit[car.id]
    if b then
        b.wreck = b.wreck or wreck
        marks(true)
        return
    end
    b = { id = nextId, car = car.id, trainId = trainId, pos = GetTrainCarPosition(trainId, index) or live.front, at = os.time(), wreck = wreck, work = {},
        by = hit and hit.by or by, reckless = hit ~= nil and CARELESS[hit.cause] == true }
    b.driver = b.by and Railways.charId(b.by) or nil
    nextId = nextId + 1
    open[car.id] = b
    Railways.broadcastDispatchAlert(('Breakdown #%d: Train #%d %s. A mechanic or a tow is needed; it is on the map.'):format(b.id, trainId, wreck and 'burnt out' or 'stands with a dead engine'))
    Railways.log('job', ('Breakdown #%d: Train #%d at %d, %d'):format(b.id, trainId, math.floor(b.pos.x), math.floor(b.pos.z)))
    marks(true)
end

-- Who drove into something pays a share of what the job costs the company, when they can.
local function charge(b, cost)
    local share = math.floor(cost * math.max(0, math.min(100, C('CarelessPercent'))) / 100)
    if not b.reckless or not b.driver or share < 1 then return end
    if Railways.chargePlayer(b.driver, share, 'railway damage', true) then
        Railways.paySociety(share, 'railway damage')
        if b.by and Railways.charId(b.by) == b.driver then Railways.notify(b.by, ('You pay %s of the damage to the train; the company insures the rest.'):format(Railways.moneyStr(share)), 'warning') end
    end
end

local function finish(b, how, pays)
    local extra, total = waiting(b) * C('PerWaiting') + (b.wreck and C('WreckBonus') or 0), 0
    close(b)
    local sum = 0
    for _, amount in pairs(pays) do sum = sum + amount end
    for source, amount in pairs(pays) do
        local pay = math.floor(amount + (sum > 0 and extra * amount / sum or 0))
        -- the one who drove it into something is not paid for putting it right
        if pay > 0 and not (b.reckless and Railways.charId(source) == b.driver) then
            total = total + pay
            Railways.payPlayer(source, pay, 'railway breakdown', 0)
            Railways.notify(source, ('Breakdown #%d %s: %s.'):format(b.id, how, Railways.moneyStr(pay)), 'success')
        end
    end
    charge(b, total)
    Railways.log('money', ('Breakdown #%d %s, %s paid'):format(b.id, how, Railways.moneyStr(total)))
end

AddEventHandler('d8-rails:trainDamaged', function(trainId, index, _, _, _, cause, by)
    local car = carAt(trainId, index)
    if car and car.id and car.loco then lastHit[car.id] = { cause = cause, by = by } end
end)
AddEventHandler('d8-rails:trainDisabled', function(trainId, index) call(trainId, index, false) end)
AddEventHandler('d8-rails:trainDestroyed', function(trainId, index, by) call(trainId, index, true, by) end)

AddEventHandler('d8-rails:trainRepaired', function(trainId, index, health, most, by, gained)
    local car = carAt(trainId, index)
    if car and car.loco then Railways.saveConditions(trainId) end
    local b = car and open[car.id]
    if not b then return end
    local percent = health / math.max(1, most) * 100
    if by and Railways.isOnDuty(by) then b.work[by] = (b.work[by] or 0) + (tonumber(gained) or 0) / math.max(1, most) * 100 end
    if percent < C('DoneAtPercent') then return end
    local pays, all = {}, 0
    for _, p in pairs(b.work) do all = all + p end
    for source, p in pairs(b.work) do pays[source] = p * C('PayPerPercent') + C('RepairPay') * p / all end
    finish(b, 'repaired', pays)
end)
AddEventHandler('playerDropped', function(player)
    if not player or not player.source then return end
    for _, b in pairs(open) do b.work[player.source] = nil if b.by == player.source then b.by = nil end end
    for _, h in pairs(lastHit) do if h.by == player.source then h.by = nil end end
end)

--- One look at the open calls: towed to a depot, gone, or too old.
function Railways.checkBreakdowns()
    if next(open) == nil then return end
    local where = {}
    for _, tid in ipairs(GetTrains() or {}) do
        for i, c in ipairs((GetTrain(tid) or {}).cars or {}) do if c.id and open[c.id] then where[c.id] = { tid, i } end end
    end
    local list = {}
    for _, b in pairs(open) do list[#list + 1] = b end
    for _, b in ipairs(list) do
        local at = where[b.car]
        if not at or os.time() - b.at > C('ExpireMinutes') * 60 then
            close(b)
        else
            b.trainId = at[1]
            local pos = GetTrainCarPosition(at[1], at[2])
            if pos and Railways.dist2d(pos, b.pos) > 25 and Railways.nearRepairBay(pos) then
                local driver = Railways.d8Call('GetTrainDriver', at[1])
                finish(b, 'towed to the depot', driver and Railways.isOnDuty(driver) and { [driver] = C('TowPay') } or {})
            end
        end
    end
    marks(false)
end

CreateThread(function()
    while true do
        Wait(5000)
        Railways.checkBreakdowns()
        for id in pairs(lastHit) do if not Railways.carTrain(id) then lastHit[id] = nil end end
    end
end)

exports('GetBreakdowns', function()
    local out = {}
    for _, b in pairs(open) do out[#out + 1] = { id = b.id, trainId = b.trainId, pos = b.pos, at = b.at, wreck = b.wreck == true } end
    table.sort(out, function(a, b) return a.id < b.id end)
    return out
end)
