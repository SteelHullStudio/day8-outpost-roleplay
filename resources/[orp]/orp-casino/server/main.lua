local VALID_TABS = {
    lobby = true,
    blackjack = true,
    roulette = true,
    slots = true,
    poker = true,
    craps = true,
    vault = true,
}

local function normalizeTab(tab)
    local t = type(tab) == 'string' and tab:lower() or 'lobby'
    if not VALID_TABS[t] then return 'lobby' end
    return t
end

local function buildPayload(source, tab)
    local balances = Casino.getBalances(source)
    local limits = Config.Limits or {}
    return {
        casinoName = Config.CasinoName or 'Outpost Grand Casino',
        currency = Config.Currency or '$',
        chipRate = Casino.chipRate(),
        cashoutFeePercent = tonumber(limits.CashoutFeePercent) or 0,
        tab = normalizeTab(tab),
        playerName = Casino.playerName(source),
        balances = balances,
        jackpot = Casino.getJackpot(),
        recentWins = Casino.recentWins,
        limits = {
            minBet = limits.MinBet or 10,
            maxBet = limits.MaxBet or 5000,
            maxBuyChips = limits.MaxBuyChips or 250000,
            maxCashoutChips = limits.MaxCashoutChips or 250000,
        },
        games = {
            blackjack = Casino.games.blackjack.getState(source),
            roulette = Casino.games.roulette.getState(source),
            slots = Casino.games.slots.getState(source),
            poker = Casino.games.poker.getState(source),
            craps = Casino.games.craps.getState(source),
            vault = Casino.games.vault.getState(source),
        },
    }
end

local function openCasino(source, tab)
    if type(source) ~= 'number' or source <= 0 or not GetPlayer(source) then return end
    local cleanTab = normalizeTab(tab)
    Casino.openPlayers[source] = cleanTab
    TriggerClientEvent('orp-casino:open', source, buildPayload(source, cleanTab))
end

local function awayFromCasino(source)
    if Config.CommandRequireLocation == true and not Casino.isAtCasino(source) then
        Casino.notify(source, 'You must be at ' .. (Config.CasinoName or 'the casino') .. ' to play.', 'error')
        return true
    end
    return false
end

-- Games and the cashier only for a player the server opened the casino for (where the location is checked):
-- a modified client can send these events from anywhere
local function notPlaying(source)
    if not Casino.openPlayers[source] then return 'Open the casino first.' end
    if Config.CommandRequireLocation == true and not Casino.isAtCasino(source) then
        return 'You must be at ' .. (Config.CasinoName or 'the casino') .. ' to play.'
    end
end

local function openCashierTargetMenu(source)
    local b = Casino.getBalances(source)
    local items = {
        { label = 'Enter Casino Floor', icon = 'C', description = 'Open all 6 games & cashier', command = 'casino lobby' },
        { label = 'Blackjack Table', icon = 'B', description = '6-deck shoe, 3:2 natural', command = 'casino blackjack' },
        { label = 'European Roulette', icon = 'R', description = 'Single zero 0-36 multi-bet', command = 'casino roulette' },
        { label = 'Outpost Slots', icon = 'S', description = ('Progressive Jackpot: %d chips'):format(Casino.getJackpot()), command = 'casino slots' },
        { label = '5-Card Draw Poker', icon = 'P', description = 'Jacks or Better video poker', command = 'casino poker' },
        { label = 'Craps Table', icon = 'D', description = 'Pass, Don\'t Pass, Come & Field', command = 'casino craps' },
        { label = 'The Vault', icon = 'V', description = 'High-stakes tumbler lock crack', command = 'casino vault' },
    }
    local ok, opened = pcall(function()
        return exports['orp-target']:OpenMenu(source, {
            title = Config.CasinoName or 'Outpost Grand Casino',
            subtitle = ('Chips: %d | Cash: %s | Bank: %s'):format(b.chips, Casino.moneyStr(b.cash), Casino.moneyStr(b.bank)),
            items = items,
            checkCommands = false,
        })
    end)
    return ok and opened == true
end

local function registerWorldPoints()
    local loc = Config.Location
    if loc and loc.id and loc.shape and rawget(_G, 'AddZone') then
        pcall(AddZone, loc.id, loc.shape)
    end
    if Config.Blips ~= false and loc and loc.pos and rawget(_G, 'AddBlip') then
        pcall(AddBlip, 'orp_casino_main', {
            pos = loc.pos,
            label = loc.label or Config.CasinoName or 'Outpost Grand Casino',
            icon = Config.BlipSprite or 'ui_game_symbol_coin',
            sprite = Config.BlipSprite or 'ui_game_symbol_coin',
        })
    end

    local addInt = rawget(_G, 'AddInteraction')
    local addMk = rawget(_G, 'AddMarker')
    if not addInt then return end

    for _, st in ipairs(Config.Stations or {}) do
        if st.id and st.pos then
            if addMk then
                pcall(addMk, 'casino_' .. st.id, {
                    pos = { x = st.pos.x, y = st.pos.y - 0.9, z = st.pos.z },
                    type = 'cylinder',
                    color = { r = 224, g = 178, b = 58, a = 95 },
                })
            end
            pcall(addInt, 'casino_' .. st.id, {
                pos = { x = st.pos.x, y = st.pos.y + 0.8, z = st.pos.z },
                radius = tonumber(st.radius) or 3.0,
                text = 'Press {key} for ' .. tostring(st.label or 'Casino'),
                cooldownMs = 700,
            })
        end
    end
end

AddEventHandler('interactionPressed', function(player, id)
    if type(id) ~= 'string' or not player or not player.source then return end
    local sid = id:match('^casino_(.+)$')
    if not sid then return end
    for _, st in ipairs(Config.Stations or {}) do
        if st.id == sid then
            if st.id == 'cashier' then
                if openCashierTargetMenu(player.source) then return end
            end
            openCasino(player.source, st.tab or 'lobby')
            return
        end
    end
end)

if Config.AllowCommand ~= false then
    RegisterCommand('casino', function(source, args)
        if type(source) ~= 'number' or source <= 0 then return end
        if awayFromCasino(source) then return end
        local tab = args and args[1] or 'lobby'
        openCasino(source, tab)
    end, {
        help = 'Open the Outpost Grand Casino interface',
        params = { { name = 'game', help = 'optional: lobby, blackjack, roulette, slots, poker, craps, vault' } },
    })
end

RegisterNetEvent('orp-casino:open', {
    rate = 3,
    burst = 5,
    maxBytes = 128,
    args = { 'string?' },
}, function(tab)
    local source = source
    if awayFromCasino(source) then return end
    openCasino(source, tab)
end)

RegisterNetEvent('orp-casino:close', {
    rate = 5,
    burst = 8,
    maxBytes = 64,
}, function()
    local source = source
    Casino.openPlayers[source] = nil
end)

RegisterNetEvent('orp-casino:targetOpen', {
    rate = 4,
    burst = 6,
    maxBytes = 128,
    args = { 'string?' },
}, function(tab)
    local source = source
    if awayFromCasino(source) then return end
    openCasino(source, tab)
end)

RegisterNetEvent('orp-casino:cashier', {
    rate = 4,
    burst = 6,
    maxBytes = 256,
    args = { 'string', 'number', 'string?' },
}, function(mode, amount, account)
    local source = source
    local ok, msg = false, notPlaying(source)
    if not msg and mode == 'buy' then
        ok, msg = Casino.buyChips(source, amount, account)
    elseif not msg and mode == 'cashout' then
        ok, msg = Casino.cashoutChips(source, amount, account)
    end
    msg = msg or 'Invalid cashier request.'
    TriggerClientEvent('orp-casino:result', source, {
        kind = 'cashier',
        ok = ok,
        message = msg,
        balances = Casino.getBalances(source),
        jackpot = Casino.getJackpot(),
        recentWins = Casino.recentWins,
    })
end)

RegisterNetEvent('orp-casino:gameAction', {
    rate = 8,
    burst = 12,
    maxBytes = 2048,
    args = { 'string', 'string', 'table?' },
}, function(gameName, subAction, data)
    local source = source
    local g = Casino.games[gameName]
    local refused = not g and 'Unknown game.' or notPlaying(source)
    if refused then
        TriggerClientEvent('orp-casino:result', source, {
            kind = 'game',
            game = gameName,
            subAction = subAction,
            ok = false,
            message = refused,
            state = g and g.getState(source) or nil,
            balances = Casino.getBalances(source),
        })
        return
    end

    local ok, msg, gameState = g.handle(source, subAction, type(data) == 'table' and data or {})
    TriggerClientEvent('orp-casino:result', source, {
        kind = 'game',
        game = gameName,
        subAction = subAction,
        ok = ok,
        message = msg,
        state = gameState or g.getState(source),
        balances = Casino.getBalances(source),
        jackpot = Casino.getJackpot(),
        recentWins = Casino.recentWins,
    })
end)

-- Rounds are kept per character: one left open waits for its character (leaving or a character switch must neither
-- lose the stake nor hand the round to another character); only finished tables are let go
local function letGo(id)
    for _, g in pairs(Casino.games) do
        if g.cleanup then g.cleanup(id) end
    end
end

AddEventHandler('playerDropped', function(player)
    local src = player and player.source
    if not src then return end
    Casino.openPlayers[src] = nil
    letGo(Casino.charId(src) or src)
end)

AddEventHandler('playerCharacterChanged', function(_, _, oldId)
    if oldId then letGo(oldId) end
end)

-- Rounds live in memory only. On an ensure the unfinished ones are called off and their chips go back to the
-- character, also to one who left mid-round, so nobody loses a bet that was already taken. Free spins are on disk.
AddEventHandler('onResourceStop', function(name)
    if name ~= GetCurrentResourceName() then return end
    local back = {}
    for _, g in pairs(Casino.games) do
        for id, n in pairs(g.openStakes and g.openStakes() or {}) do
            back[id] = (back[id] or 0) + (Casino.whole(n) or 0)
        end
    end
    local online = {}
    for _, src in ipairs(GetPlayers() or {}) do
        src = tonumber(src) or src
        online[Casino.charId(src) or src] = src
    end
    for id, n in pairs(back) do
        if n > 0 and Casino.addChips(id, n, 'round void (casino restart)') and online[id] then
            Casino.notify(online[id], ('The casino restarted: %d chips from your open round are back on your balance.'):format(n), 'info')
        end
    end
end)

AddEventHandler('onResourceStart', function(name)
    if name ~= GetCurrentResourceName() then return end
    Casino.seedRng()
    Casino.loadState()
    registerWorldPoints()
    print(('started %s (jackpot: %d chips)'):format(Config.CasinoName or 'Outpost Grand Casino', Casino.getJackpot()))
end)

exports('GetChips', function(source)
    return Casino.getChips(source)
end)

exports('AddChips', function(source, amount, reason)
    return Casino.addChips(source, amount, reason)
end)

exports('RemoveChips', function(source, amount, reason)
    return Casino.removeChips(source, amount, reason)
end)

exports('GetJackpot', function()
    return Casino.getJackpot()
end)
