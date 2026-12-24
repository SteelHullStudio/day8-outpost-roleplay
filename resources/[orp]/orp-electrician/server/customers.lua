local function getHousingProperties()
    local h = Electrician.housing()
    if not h then return {} end
    local ok, list = pcall(function() return h:GetProperties() end)
    return ok and type(list) == 'table' and list or {}
end

local function findHousingProperty(propId)
    for _, pr in ipairs(getHousingProperties()) do
        if pr.id == propId then return pr end
    end
    return nil
end

local function propertyCenter(pr)
    if pr.point and pr.point.x then return pr.point end
    local s = pr.shape
    if s and s.min and s.max then
        return {
            x = math.floor((s.min.x + s.max.x) / 2),
            y = math.floor(s.min.y + 12),
            z = math.floor((s.min.z + s.max.z) / 2),
        }
    end
    return nil
end

local function inBox(shape, p)
    return shape and shape.min and shape.max
        and p.x >= shape.min.x and p.x <= shape.max.x
        and p.y >= shape.min.y and p.y <= shape.max.y
        and p.z >= shape.min.z and p.z <= shape.max.z
end

local function primaryResident(propId)
    local h = Electrician.housing()
    if not h then return nil, nil end
    local ok, list = pcall(function() return h:GetResidents(propId) end)
    if not ok or type(list) ~= 'table' or #list == 0 then return nil, nil end
    table.sort(list, function(a, b) return tostring(a.id) < tostring(b.id) end)
    return list[1].id, Electrician.nameOf(list[1].id)
end

local function ensurePropRecord(propId, pr)
    local rec = Electrician.properties[propId]
    if not rec then
        local center = pr and propertyCenter(pr) or nil
        local sub = center and Electrician.nearestSubstation(center) or nil
        rec = {
            tier = Config.DefaultBreakerTier or 'standard',
            connected = true,
            cut = false,
            substationId = sub and sub.id or nil,
        }
        Electrician.properties[propId] = rec
        Electrician.markDirty('properties')
    end
    return rec
end

-- orp-power cuts a property off for unpaid electricity bills: its devices stay off then, whatever the electrician sets.
local function powerCompanyCut(propId)
    if not Electrician.resourceStarted('orp-power') then return false end
    local p = Electrician.power()
    local ok, m = pcall(function() return p:ReadMeter(propId) end)
    return ok and type(m) == 'table' and m.cut == true
end

local function applyPropertyGridState(pr, rec)
    if not Electrician.gridEnabled or not pr then return end
    local center = propertyCenter(pr)
    if not center then return end
    local tierDef = (Config.BreakerTiers and Config.BreakerTiers[rec.tier]) or { watts = 250 }
    local linkId = 'prop_svc_' .. tostring(pr.id)

    AddPowerNode(center, {
        kind = 'breaker',
        rating = tierDef.watts or 250,
        tripDelay = 5,
        level = 0,
        on = rec.connected and not rec.cut,
    })

    local sub = rec.substationId and Electrician.substations[rec.substationId] or Electrician.nearestSubstation(center)
    if rec.connected and sub then
        rec.substationId = sub.id
        LinkPower(linkId, sub.pos, center, { class = 'lv_drop' })
    else
        local unlink = Electrician.native('UnlinkPower')
        if unlink then pcall(unlink, linkId) end
    end

    local setEnabled = Electrician.native('SetConsumerEnabled')
    local getNear = Electrician.native('GetPowerNodesNear')
    if setEnabled and getNear and pr.shape and pr.shape.min and pr.shape.max then
        local radius = math.min(256, Electrician.dist3(pr.shape.min, pr.shape.max) / 2 + 2)
        local enabled = rec.connected and not rec.cut and not powerCompanyCut(pr.id)
        for _, n in ipairs(getNear(center, radius) or {}) do
            if n.kind == 'consumer' and inBox(pr.shape, n) then
                pcall(setEnabled, { x = n.x, y = n.y, z = n.z }, enabled)
            end
        end
    end
end

function Electrician.initPropertyConnections()
    local props = getHousingProperties()
    for _, pr in ipairs(props) do
        local rec = ensurePropRecord(pr.id, pr)
        applyPropertyGridState(pr, rec)
    end
end

-- orp-power reconnected a property after its bills were paid. orp-power switches on only what its cut switched off;
-- what City Power connected or restored during the cut (held back by powerCompanyCut) comes on here. A property City
-- Power keeps off stays off.
AddEventHandler('orp-power:reconnected', function(propId)
    if not Electrician.gridEnabled then return end
    for _, pr in ipairs(getHousingProperties()) do
        if pr.id == propId then
            applyPropertyGridState(pr, ensurePropRecord(pr.id, pr))
            return
        end
    end
end)

function Electrician.getPropertyBreakerTier(propId)
    local rec = Electrician.properties[propId]
    local tierId = (rec and rec.tier) or (Config.DefaultBreakerTier or 'standard')
    local def = Config.BreakerTiers and Config.BreakerTiers[tierId] or { label = 'Standard Residential', watts = 250 }
    return tierId, def
end

function Electrician.setPropertyBreakerTier(propId, tierId, source)
    local def = Config.BreakerTiers and Config.BreakerTiers[tierId]
    if not def then return false, 'invalid breaker tier (standard, commercial, industrial)' end
    local pr = findHousingProperty(propId)
    if not pr then return false, 'unknown property' end

    if source and source > 0 then
        if not Electrician.canControlProperty(source) then
            return false, 'Electrician grade 2+ required to upgrade breakers.'
        end
        local job = Electrician.getJob(source)
        if not Electrician.isStaff(source) and (job.grade or 0) < (def.minGrade or 1) then
            return false, ('Requires Electrician grade %d for %s.'):format(def.minGrade or 1, def.label)
        end
    end

    local rec = ensurePropRecord(propId, pr)
    rec.tier = tierId
    Electrician.markDirty('properties')
    applyPropertyGridState(pr, rec)

    if source and source > 0 then
        Electrician.log('job', ('%s set breaker tier of %s to %s (%dW)'):format(
            Electrician.nameOf(Electrician.charId(source)),
            pr.label,
            def.label,
            def.watts
        ))
    end
    return true, ('%s breaker set to %s (%dW).'):format(pr.label, def.label, def.watts)
end

function Electrician.setPropertyConnection(source, propId, connected)
    if not Electrician.canControlProperty(source) then
        return false, 'Electrician grade 2+ required to modify grid connections.'
    end
    local pr = findHousingProperty(propId)
    if not pr then return false, 'unknown property' end
    local rec = ensurePropRecord(propId, pr)
    rec.connected = connected == true
    if rec.connected then rec.cut = false end
    Electrician.markDirty('properties')
    applyPropertyGridState(pr, rec)

    local resId = primaryResident(propId)
    local resSrc = resId and Electrician.sourceOf(resId) or nil
    if resSrc then
        Electrician.notify(resSrc, rec.connected
            and ('City power has been connected to %s.'):format(pr.label)
            or ('City power has been disconnected from %s.'):format(pr.label),
            rec.connected and 'success' or 'warning')
    end
    Electrician.log('job', ('%s %s %s'):format(
        Electrician.nameOf(Electrician.charId(source)),
        rec.connected and 'connected' or 'disconnected',
        pr.label
    ))
    return true, ('%s %s the city grid.'):format(pr.label, rec.connected and 'connected to' or 'disconnected from')
end

function Electrician.setPropertyShutoff(source, propId, cut)
    if not Electrician.canControlProperty(source) then
        return false, 'Electrician grade 2+ required for service shutoff.'
    end
    local pr = findHousingProperty(propId)
    if not pr then return false, 'unknown property' end
    local rec = ensurePropRecord(propId, pr)
    rec.cut = cut == true
    Electrician.markDirty('properties')
    applyPropertyGridState(pr, rec)

    local resId = primaryResident(propId)
    local resSrc = resId and Electrician.sourceOf(resId) or nil
    if resSrc then
        Electrician.notify(resSrc, rec.cut
            and ('Service shutoff applied to %s by City Power.'):format(pr.label)
            or ('Service restored to %s by City Power.'):format(pr.label),
            rec.cut and 'error' or 'success')
    end
    Electrician.log('job', ('%s %s power at %s'):format(
        Electrician.nameOf(Electrician.charId(source)),
        rec.cut and 'shut off' or 'restored',
        pr.label
    ))
    if not rec.cut and powerCompanyCut(propId) then
        return true, ('%s power restored by City Power; the power company keeps it cut off until its bills are paid (/powerbill).'):format(pr.label)
    end
    return true, ('%s power %s.'):format(pr.label, rec.cut and 'shut off' or 'restored')
end

-- An invoice through orp-billing, which the resident pays (or not); money is never taken from a resident directly.
function Electrician.billPropertyCustomer(source, propId, amount, reason)
    if not Electrician.isOnDuty(source) and not Electrician.isStaff(source) then
        return false, 'Clock on duty as an electrician to bill customers.'
    end
    local pr = findHousingProperty(propId)
    if not pr then return false, 'unknown property' end
    local resId, resName = primaryResident(propId)
    if not resId then return false, 'no resident registered at this property' end
    local n = Electrician.whole(amount)
    if not n or n <= 0 then return false, 'amount must be greater than 0' end
    if not Electrician.resourceStarted('orp-billing') then
        return false, 'Billing a customer needs orp-billing: an invoice the customer pays.'
    end
    local text = Electrician.cleanText(reason, 110, 'Electrical service — ' .. pr.label)
    local b = Electrician.billing()
    local ok, sent, res = pcall(function() return b:SendBill(source, resId, n, text) end)
    if not ok then return false, 'Invoice not sent: ' .. tostring(sent) end
    if sent ~= true then return false, 'Invoice not sent: ' .. tostring(res or 'refused') end
    local targetSrc = Electrician.sourceOf(resId)
    if targetSrc then
        Electrician.notify(targetSrc, ('Electrical invoice #%s (%s): %s. Use /bills to pay.'):format(
            tostring(res), Electrician.moneyStr(n), text
        ), 'info')
    end
    return true, ('Sent %s invoice to %s.'):format(Electrician.moneyStr(n), resName)
end

function Electrician.getCustomerList()
    local props = getHousingProperties()
    local getWatts = Electrician.native('GetMeterWatts')
    local getUsed = Electrician.native('GetEnergyUsed')
    local out = {}

    for _, pr in ipairs(props) do
        local rec = ensurePropRecord(pr.id, pr)
        local tierId, tierDef = Electrician.getPropertyBreakerTier(pr.id)
        local resId, resName = primaryResident(pr.id)
        local meterId = 'prop_' .. tostring(pr.id)
        local watts = (Electrician.gridEnabled and getWatts) and (getWatts(meterId) or 0) or 0
        local dayKwh = (Electrician.gridEnabled and getUsed) and (getUsed(meterId, 'day') or 0) or 0
        local sub = rec.substationId and Electrician.substations[rec.substationId] or nil
        out[#out + 1] = {
            id = pr.id,
            label = pr.label,
            pos = propertyCenter(pr),
            residentId = resId,
            residentName = resName or 'Vacant',
            tier = tierId,
            tierLabel = tierDef.label,
            tierWatts = tierDef.watts,
            connected = rec.connected == true,
            cut = rec.cut == true,
            substationId = rec.substationId,
            substationLabel = sub and sub.district or 'Unassigned',
            watts = math.floor(watts + 0.5),
            dayKwh = math.floor(dayKwh * 100 + 0.5) / 100,
        }
    end
    table.sort(out, function(a, b) return tostring(a.label) < tostring(b.label) end)
    return out
end
