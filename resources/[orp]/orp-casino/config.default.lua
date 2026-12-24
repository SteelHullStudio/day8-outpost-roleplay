-- orp-casino settings. Day8 copies this file to config.lua on the first start; edit config.lua,
-- never this file. Missing settings in config.lua fall back to these defaults.
-- Default positions are Navezgane coordinates; on another map, replace them with your own.

Config = {
    -- Display name shown in UI, blips and notifications.
    CasinoName = 'Outpost Grand Casino',

    -- Currency symbol shown in UI and notifications.
    Currency = '$',

    -- Conversion rate: how much currency equals 1 casino chip.
    ChipRate = 1,

    -- Enable the /casino chat command.
    AllowCommand = true,

    -- When true, /casino only works while standing inside the casino zone.
    CommandRequireLocation = false,

    -- Show map blip for the casino (requires Day8Core 0.7.44+).
    Blips = true,
    BlipSprite = 'ui_game_symbol_coin',

    -- Navezgane casino location and interactive floor stations.
    Location = {
        id = 'navezgane_casino',
        label = 'Outpost Grand Casino',
        pos = { x = 945, y = 66, z = -1520 },
        shape = {
            type = 'sphere',
            center = { x = 945, y = 66, z = -1520 },
            radius = 35,
        },
    },

    -- Interactive tables and machines inside the casino floor.
    Stations = {
        { id = 'cashier',   label = 'Casino Cashier',     tab = 'lobby',     pos = { x = 945, y = 66, z = -1520 }, radius = 3.0 },
        { id = 'blackjack', label = 'Blackjack Table',    tab = 'blackjack', pos = { x = 941, y = 66, z = -1516 }, radius = 2.8 },
        { id = 'roulette',  label = 'European Roulette',  tab = 'roulette',  pos = { x = 949, y = 66, z = -1516 }, radius = 2.8 },
        { id = 'slots',     label = 'Outpost Slots',      tab = 'slots',     pos = { x = 938, y = 66, z = -1523 }, radius = 2.8 },
        { id = 'poker',     label = '5-Card Draw Poker',  tab = 'poker',     pos = { x = 952, y = 66, z = -1523 }, radius = 2.8 },
        { id = 'craps',     label = 'Craps Table',        tab = 'craps',     pos = { x = 941, y = 66, z = -1526 }, radius = 2.8 },
        { id = 'vault',     label = 'The Vault Terminal', tab = 'vault',     pos = { x = 949, y = 66, z = -1526 }, radius = 2.8 },
    },

    -- Optional block names registered with orp-target (Left Alt) when present.
    TargetBlocks = {
        Cashier = { 'cntCashRegister', 'cntCashRegisterRandomLootHelper' },
        Machines = { 'cntVendingMachine', 'cntVendingMachine2', 'cntVendingMachine2Broken' },
        Vault = { 'cntGunSafe', 'cntWallSafe', 'cntDeskSafe' },
    },

    -- Economy limits, fees, house cut and audit thresholds.
    Limits = {
        MinBet = 10,
        MaxBet = 5000,
        MaxBuyChips = 250000,
        MaxCashoutChips = 250000,
        -- Optional percentage fee on cashing out chips (0 = free).
        CashoutFeePercent = 0,
        -- Optional orp-core job name that receives a society cut of house turnover (nil to disable).
        SocietyJob = nil,
        -- Percentage of every wager credited to SocietyJob when configured (0-10).
        SocietyCutPercent = 0,
        -- Payouts at or above this chip amount are logged to orp-logs and recorded in recent wins.
        BigWinLogThreshold = 2000,
        -- Payouts at or above this chip amount announce server-wide in chat.
        BigWinBroadcastThreshold = 5000,
        -- Cashouts at or above this currency amount are logged to orp-logs.
        CashoutLogThreshold = 5000,
        -- Maximum entries kept in the recent big wins feed.
        RecentWinsLimit = 15,
    },

    -- Per-game configuration.
    Games = {
        Blackjack = {
            Decks = 6,
            MinBet = 25,
            MaxBet = 5000,
            NaturalPayout = 1.5,
            DealerHitsSoft17 = false,
            AllowSplit = true,
            AllowDouble = true,
        },
        Roulette = {
            MinBet = 10,
            MaxBet = 2500,
            MaxTotalBet = 10000,
            HistoryLimit = 16,
        },
        Slots = {
            MinBet = 10,
            MaxBet = 1000,
            -- Starting value of the shared progressive jackpot.
            JackpotSeed = 10000,
            -- Percentage of every slot spin wager added to the progressive jackpot.
            JackpotContributionPercent = 4,
            -- Minimum bet required to win 100% of the progressive jackpot (smaller bets win 20%).
            JackpotFullMinBet = 50,
            -- Maximum cap for the progressive jackpot.
            MaxJackpot = 1000000,
        },
        Poker = {
            MinBet = 25,
            MaxBet = 2500,
            -- Standard Jacks or Better video poker multipliers (total return = bet * multiplier).
            Paytable = {
                royal_flush = 250,
                straight_flush = 50,
                four_of_a_kind = 25,
                full_house = 9,
                flush = 6,
                straight = 4,
                three_of_a_kind = 3,
                two_pair = 2,
                jacks_or_better = 1,
            },
        },
        Craps = {
            MinBet = 25,
            MaxBet = 5000,
            MaxTotalBet = 10000,
        },
        Vault = {
            MinBet = 50,
            MaxBet = 5000,
            Tumblers = 5,
            DialsPerTumbler = 4,
            -- Multiplier awarded when cashing out after clearing each tumbler stage.
            Multipliers = { 1.35, 1.95, 2.95, 4.75, 8.50 },
            -- Alarm trip probability per tumbler stage (0.0 to 0.95).
            AlarmChance = { 0.22, 0.28, 0.34, 0.40, 0.48 },
            -- Percentage of bet added to the shared progressive jackpot on start.
            JackpotContributionPercent = 3,
            -- Bonus share of progressive jackpot awarded when cracking all 5 tumblers at >= JackpotMinBet.
            JackpotSharePercent = 15,
            JackpotMinBet = 250,
        },
    },
}
