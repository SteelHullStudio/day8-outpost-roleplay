-- orp-railways: the blocks a player can target with orp-target (Left Alt). The client registers them; the server tells
-- the owner when a config.lua still has an old list.

RailTargets = RailTargets or {}

-- An older config.default.lua had names the game does not have (bulletinBoard, cntGasPump, gasPump), so Left Alt did
-- nothing on bulletin boards and gas pumps. A list that is still exactly that gets the current one.
local OLD = {
    StationBoard = { 'd8railStationPost', 'signShopOpen', 'bulletinBoard' },
    FuelPump = { 'cntGasPump', 'cntGasPumpEmpty', 'gasPump' },
}
local CURRENT = {
    StationBoard = { 'd8railStationPost', 'signShopOpen', 'signBulletinBoard01', 'signBulletinBoard02' },
    FuelPump = { 'cntGasPumpFull', 'cntGasPumpEmpty' },
}

local function same(a, b)
    if type(a) ~= 'table' or #a ~= #b then return false end
    for i = 1, #b do if a[i] ~= b[i] then return false end end
    return true
end

-- Config.TargetBlocks with every list that is exactly an old default replaced by the current one. The second value
-- names the lists that were replaced, in order.
function RailTargets.Blocks(blocks)
    local out, fixed = {}, {}
    for kind, list in pairs(type(blocks) == 'table' and blocks or {}) do
        if OLD[kind] and same(list, OLD[kind]) then
            out[kind] = CURRENT[kind]
            fixed[#fixed + 1] = kind
        else
            out[kind] = list
        end
    end
    table.sort(fixed)
    return out, fixed
end
