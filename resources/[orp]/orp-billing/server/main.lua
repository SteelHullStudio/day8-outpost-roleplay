local core = exports['orp-core']

local function reply(s, t) if type(s) == 'number' and s > 0 then SendChatMessage(s, t) end end

-- Day8's Notify refuses a text over 200 characters with an error, which stops whatever sent it. fit() keeps the
-- fixed parts of a notice whole and shortens only what a player typed; notify() cuts whatever is still too long.
local NOTICE_MAX = 200
local function fit(head, typed, tail)
    head, typed, tail = tostring(head or ''), tostring(typed or ''), tostring(tail or '')
    local room = NOTICE_MAX - #head - #tail
    if #typed > room then typed = room > 3 and (typed:sub(1, room - 3) .. '...') or '' end
    return head .. typed .. tail
end

local function notify(s, t, kind)
    if type(s) ~= 'number' or s <= 0 then return end
    t = tostring(t)
    if #t > NOTICE_MAX then t = t:sub(1, NOTICE_MAX - 3) .. '...' end
    local n = rawget(_G, 'Notify')
    if n then n(s, t, { type = kind or 'info' }) else SendChatMessage(s, t) end
end
local function cur(n) return '$' .. tostring(math.floor(n)) end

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

local function log(message) TriggerEvent('orp:log', 'billing', message, {}) end

local function getBills(player)
    local id = charId(player)
    return id and (GetPlayerData(id, 'bills') or {}) or {}
end

local function sendBill(sender, target, amount, reason)
    local s, t = charId(sender), charId(target)
    if not s or not core:GetCharacter(s) then return false, 'unknown sender' end
    if not t or not core:GetCharacter(t) then return false, 'unknown player' end
    if s == t then return false, 'not yourself' end
    local job = core:GetJob(s)
    local rule = Config.BillingJobs[job.name]
    if not rule then return false, 'your job cannot send invoices' end
    if not core:IsOnDuty(s) then return false, 'only on duty' end
    local n = tonumber(amount)
    if not n or n <= 0 or n ~= math.floor(n) then return false, 'amount must be a whole number above 0' end
    if n > rule.max then return false, ('at most %s per invoice for %s'):format(cur(rule.max), job.label) end
    reason = tostring(reason or ''):sub(1, 120)
    if reason == '' then return false, 'give a reason' end
    if #getBills(t) >= Config.MaxOpenBills then return false, 'that player has too many unpaid invoices' end
    local id
    UpdateResourceKvp('nextBill', function(v) id = (tonumber(v) or 0) + 1; return id end)
    UpdatePlayerData(t, 'bills', function(b)
        b = b or {}
        b[#b + 1] = { id = id, job = job.name, from = s, amount = n, reason = reason, t = os.time() }
        return b
    end)
    log(('%s (%s) billed %s %s (#%d): %s'):format(nameOf(s), job.name, nameOf(t), cur(n), id, reason))
    TriggerEvent('orp:billSent', id, job.name, s, t, n)
    return true, id
end

local function takeBill(id, billId)
    local taken
    UpdatePlayerData(id, 'bills', function(b)
        if b == nil then return nil end
        for i, x in ipairs(b) do
            if x.id == billId then taken = x; table.remove(b, i); break end
        end
        return b
    end)
    return taken
end

local function payOne(id, billId)
    local bill
    for _, x in ipairs(getBills(id)) do if x.id == billId then bill = x end end
    if not bill then return false, 'no unpaid invoice #' .. tostring(billId) end
    local ok, err = core:RemoveMoney(id, 'bank', bill.amount, 'invoice #' .. billId)
    if not ok then return false, 'not enough money on the bank (' .. tostring(err) .. ')' end
    if not takeBill(id, billId) then
        core:AddMoney(id, 'bank', bill.amount, 'invoice #' .. billId .. ' refund')
        return false, 'already paid'
    end
    local commission = 0
    if Config.CommissionPercent > 0 and core:GetCharacter(bill.from) then
        commission = math.floor(bill.amount * Config.CommissionPercent / 100)
        if commission > 0 then core:AddMoney(bill.from, 'bank', commission, 'commission invoice #' .. billId) end
    end
    local toJob = bill.amount - commission
    if toJob > 0 then
        local sok = core:AddSocietyMoney(bill.job, toJob, 'invoice #' .. billId)
        if not sok then log(('invoice #%d: job %s has no society account, %s left the economy'):format(billId, bill.job, cur(toJob))) end
    end
    log(('%s paid invoice #%d %s to %s'):format(nameOf(id), billId, cur(bill.amount), bill.job))
    notify(sourceOf(bill.from), ('%s paid invoice #%d (%s)%s.'):format(nameOf(id), billId, cur(bill.amount),
        commission > 0 and (', your commission ' .. cur(commission)) or ''), 'success')
    TriggerEvent('orp:billPaid', billId, bill.job, bill.from, id, bill.amount)
    return true, bill.amount
end

local function payBill(player, which)
    local id = charId(player)
    if not id then return false, 'unknown player' end
    if which ~= 'all' then return payOne(id, tonumber(which)) end
    local list, total = getBills(id), 0
    if #list == 0 then return false, 'no unpaid invoices' end
    for _, b in ipairs(list) do total = total + b.amount end
    if core:GetMoney(id, 'bank') < total then return false, ('not enough money on the bank for %s'):format(cur(total)) end
    local paid = 0
    for _, b in ipairs(list) do
        local ok, n = payOne(id, b.id)
        if ok then paid = paid + n end
    end
    return true, paid
end

local function cancelBill(player, target, billId)
    local p, t = charId(player), charId(target)
    if not p or not t then return false, 'unknown player' end
    billId = tonumber(billId)
    local bill
    for _, x in ipairs(getBills(t)) do if x.id == billId then bill = x end end
    if not bill then return false, 'no unpaid invoice #' .. tostring(billId) end
    local j = core:GetJob(p)
    if bill.from ~= p and not (j.name == bill.job and j.boss) then return false, 'only the sender or the boss can cancel it' end
    if not takeBill(t, billId) then return false, 'already paid' end
    log(('%s cancelled invoice #%d of %s'):format(nameOf(p), billId, nameOf(t)))
    notify(sourceOf(t), ('Invoice #%d (%s) was cancelled.'):format(billId, cur(bill.amount)), 'success')
    return true
end

local function targetArg(arg)
    if not arg then return nil end
    if (arg:match('^%d+$') and #arg >= 15) or arg:match('^%d+#%d+$') then return arg end
    local n = tonumber(arg)
    if n and GetPlayer(n) then return n end
    return nil
end

local function distance(a, b)
    local pa, pb = GetPlayer(a), GetPlayer(b)
    if not pa or not pb then return math.huge end
    local dx, dy, dz = pa.position.x - pb.position.x, pa.position.y - pb.position.y, pa.position.z - pb.position.z
    return math.sqrt(dx * dx + dy * dy + dz * dz)
end

RegisterCommand('bill', function(source, args)
    local target = targetArg(args[1])
    if type(target) ~= 'number' or not args[2] then return notify(source, 'Usage: /bill <player id> <amount> <reason>', 'error') end
    if distance(source, target) > Config.BillDistance then return notify(source, 'Too far away.', 'error') end
    local ok, res = sendBill(source, target, args[2], table.concat(args, ' ', 3))
    if not ok then return notify(source, 'Not sent: ' .. tostring(res), 'error') end
    local j = core:GetJob(source)
    notify(source, ('Invoice #%d of %s sent to %s.'):format(res, cur(tonumber(args[2])), nameOf(charId(target))), 'success')
    notify(target, fit(('Invoice #%d from %s: %s ('):format(res, j.label, cur(tonumber(args[2]))),
        table.concat(args, ' ', 3):sub(1, 120), ('). /bills, /paybill %d'):format(res)))
end, { help = 'Sends an invoice (EMS, mechanic, taxi on duty)', params = { { name = 'id' }, { name = 'amount' }, { name = 'reason' } } })

RegisterCommand('bills', function(source)
    local list = getBills(source)
    if #list == 0 then return notify(source, 'You have no unpaid invoices.') end
    local jobs = core:GetJobs()
    for _, b in ipairs(list) do
        reply(source, ('#%d %s %s: %s'):format(b.id, jobs[b.job] and jobs[b.job].label or b.job, cur(b.amount), b.reason))
    end
    reply(source, '/paybill <number> or /paybill all (paid from your bank)')
end, { help = 'Your unpaid invoices' })

RegisterCommand('paybill', function(source, args)
    if not args[1] then return notify(source, 'Usage: /paybill <number|all>', 'error') end
    local ok, res = payBill(source, args[1] == 'all' and 'all' or tonumber(args[1]))
    notify(source, ok and ('Paid %s.'):format(cur(res)) or ('Not paid: ' .. tostring(res)), ok and 'success' or 'error')
end, { help = 'Pays an invoice from your bank', params = { { name = 'number', help = 'invoice number or all' } } })

RegisterCommand('cancelbill', function(source, args)
    local target = targetArg(args[1])
    if not target or not tonumber(args[2] or '') then return notify(source, 'Usage: /cancelbill <player id or SteamID64> <invoice number>', 'error') end
    local ok, err = cancelBill(source, target, args[2])
    notify(source, ok and 'Invoice cancelled.' or ('Not cancelled: ' .. tostring(err)), ok and 'success' or 'error')
end, { help = 'Cancels an invoice you sent (or, as boss, one of your job)', params = { { name = 'id' }, { name = 'number' } } })

AddEventHandler('orp:playerLoaded', function(source)
    local n = #getBills(source)
    if n > 0 then notify(source, ('You have %d unpaid invoices. /bills'):format(n)) end
end)

AddEventHandler('orp:characterDeleted', function(id) DeletePlayerData(id, 'bills') end)

AddEventHandler('onResourceStart', function(name)
    if name ~= GetCurrentResourceName() then return end
    local jobs, list = core:GetJobs(), {}
    for job, rule in pairs(Config.BillingJobs) do
        local def = jobs[job]
        list[#list + 1] = job .. (not def and ' (unknown job)' or (not def.society and ' (no society account)' or '')) .. ' max ' .. cur(rule.max)
    end
    table.sort(list)
    print('billing jobs: ' .. table.concat(list, ', '))
end)

exports('SendBill', sendBill)
exports('GetBills', getBills)
exports('PayBill', payBill)
exports('CancelBill', cancelBill)
