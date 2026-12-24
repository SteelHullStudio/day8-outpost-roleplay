-- orp-railways settings. Day8 copies this file to config.lua on the first start; change config.lua,
-- never this file. Missing settings in config.lua fall back to these defaults.
-- Default positions are Navezgane POIs; on another map, replace them with your own coordinates.

Config = {
    -- Job name in orp-core that owns train driving and dispatching.
    Job = 'railways',

    -- Minimum grade in Config.Job for dispatcher tools (remote switches, barriers, alerts).
    -- Players with the dispatcher licence or a boss grade also qualify.
    DispatcherMinGrade = 3,

    -- Minimum grade allowed to grant or revoke railway licences without staff ace.
    SupervisorMinGrade = 3,

    -- Currency symbol shown in UI and notifications.
    Currency = '$',

    -- Keybinds (rebindable by players in Day8 key settings).
    PanelKey = 'F6',
    DispatchKey = 'F7',

    -- Show map blips for depots and stations (requires Day8Core 0.7.44+).
    Blips = true,
    DepotBlipSprite = 'ui_game_symbol_wrench',
    StationBlipSprite = 'ui_game_symbol_map_bed',

    -- Targetable blocks registered with orp-target (Left Alt) if present: the game's block names (blocks.xml) and
    -- d8-rails' station post.
    TargetBlocks = {
        StationBoard = { 'd8railStationPost', 'signShopOpen', 'signBulletinBoard01', 'signBulletinBoard02' },
        FuelPump = { 'cntGasPumpFull', 'cntGasPumpEmpty' },
    },

    -- Licences required for driving, freight contracts, and dispatching.
    -- Stored in orp-core (Config.Licenses) with a fallback in player data.
    Licenses = {
        Driver = {
            id = 'rail_driver',
            label = 'Train driver licence',
            cost = 1500,
            requiredForDriving = true,
            requiredForContracts = true,
        },
        Dispatcher = {
            id = 'rail_dispatcher',
            label = 'Rail dispatcher licence',
            cost = 3500,
            requiredForDispatch = false,
            minGrade = 2,
        },
    },

    -- Who may drive a train besides its owner and those they lend it to (/raillend): railway staff on duty, for every
    -- train. Server staff (the ace command.railgrantlicence) always may. Trains without an owner are everybody's.
    Driving = { RailwayStaffOnDuty = true },

    -- Ordered Navezgane railway stations. Stations automatically register a track marker
    -- when a track piece exists within StationTrackRadius metres of pos.
    StationTrackRadius = 18.0,
    Stations = {
        {
            id = 'diersville_yard',
            label = 'Diersville Rail Yard',
            pos = { x = 1230, y = 62, z = 540 },
            boardPos = { x = 1234, y = 62, z = 544 },
            fuelPos = { x = 1222, y = 62, z = 536 },
            radius = 12.0,
        },
        {
            id = 'sawmill_siding',
            label = 'Sawmill Siding (NE)',
            pos = { x = 1660, y = 81, z = 1605 },
            boardPos = { x = 1664, y = 81, z = 1608 },
            radius = 12.0,
        },
        {
            id = 'north_farm',
            label = 'North Farm Platform',
            pos = { x = 825, y = 61, z = 930 },
            boardPos = { x = 829, y = 61, z = 934 },
            radius = 12.0,
        },
        {
            id = 'east_mine',
            label = 'East Mine Ore Loader',
            pos = { x = 1415, y = 63, z = -420 },
            boardPos = { x = 1419, y = 63, z = -416 },
            radius = 12.0,
        },
        {
            id = 'desert_junction',
            label = 'Desert Junction (SE)',
            pos = { x = 1665, y = 66, z = -1055 },
            boardPos = { x = 1669, y = 66, z = -1051 },
            fuelPos = { x = 1658, y = 66, z = -1060 },
            radius = 12.0,
        },
        {
            id = 'coal_works',
            label = 'Coal Works Terminal (S)',
            pos = { x = 450, y = 69, z = -2110 },
            boardPos = { x = 454, y = 69, z = -2106 },
            radius = 12.0,
        },
        {
            id = 'industrial_park',
            label = 'Industrial Park Freight (SW)',
            pos = { x = -1575, y = 54, z = -665 },
            boardPos = { x = -1571, y = 54, z = -661 },
            fuelPos = { x = -1582, y = 54, z = -670 },
            radius = 12.0,
        },
        {
            id = 'perishton_freight',
            label = 'Perishton Freight Depot (NW)',
            pos = { x = -1495, y = 81, z = 1870 },
            boardPos = { x = -1491, y = 81, z = 1874 },
            radius = 12.0,
        },
    },

    -- Named scheduled routes (ordered lists of station IDs).
    -- Drivers earn pay per leg plus a timetable bonus when arriving on or before target seconds.
    Routes = {
        {
            id = 'eastern_ore',
            label = 'Eastern Ore Line',
            stations = { 'diersville_yard', 'east_mine', 'desert_junction', 'diersville_yard' },
            basePay = 220,
            payPerKm = 140,
            targetSecPerKm = 135,
            extraTargetSec = 90,
            onTimeBonusPercent = 25,
        },
        {
            id = 'northern_timber',
            label = 'Northern Timber Loop',
            stations = { 'diersville_yard', 'north_farm', 'sawmill_siding', 'diersville_yard' },
            basePay = 200,
            payPerKm = 135,
            targetSecPerKm = 135,
            extraTargetSec = 90,
            onTimeBonusPercent = 25,
        },
        {
            id = 'industrial_coal',
            label = 'Industrial Coal Express',
            stations = { 'industrial_park', 'coal_works', 'desert_junction', 'industrial_park' },
            basePay = 280,
            payPerKm = 160,
            targetSecPerKm = 130,
            extraTargetSec = 120,
            onTimeBonusPercent = 30,
        },
        {
            id = 'navezgane_grand',
            label = 'Navezgane Grand Freight',
            stations = { 'perishton_freight', 'north_farm', 'diersville_yard', 'east_mine', 'coal_works', 'industrial_park' },
            basePay = 320,
            payPerKm = 175,
            targetSecPerKm = 140,
            extraTargetSec = 120,
            onTimeBonusPercent = 35,
        },
    },

    -- Configurable rail depots where players or companies can rent/buy depot slots,
    -- manage owned consists, spawn/store trains, refuel, and perform maintenance.
    Depots = {
        {
            id = 'depot_diersville',
            label = 'Diersville Central Depot',
            pos = { x = 1230, y = 62, z = 540 },
            spawnPos = { x = 1226, y = 62, z = 532 },
            fuelPos = { x = 1222, y = 62, z = 536 },
            repairPos = { x = 1236, y = 62, z = 534 },
            slots = 4,
            rentPrice = 1200,
            rentHours = 24,
            buyPrice = 25000,
        },
        {
            id = 'depot_industrial',
            label = 'Industrial Park Rail Depot',
            pos = { x = -1575, y = 54, z = -665 },
            spawnPos = { x = -1579, y = 54, z = -658 },
            fuelPos = { x = -1582, y = 54, z = -670 },
            repairPos = { x = -1569, y = 54, z = -658 },
            slots = 4,
            rentPrice = 1000,
            rentHours = 24,
            buyPrice = 22000,
        },
        {
            id = 'depot_coal',
            label = 'Coal Works Siding Depot',
            pos = { x = 450, y = 69, z = -2110 },
            spawnPos = { x = 446, y = 69, z = -2102 },
            fuelPos = { x = 442, y = 69, z = -2106 },
            repairPos = { x = 456, y = 69, z = -2102 },
            slots = 3,
            rentPrice = 900,
            rentHours = 24,
            buyPrice = 18000,
        },
    },

    -- Rolling stock purchase prices for owned depot consists.
    RollingStock = {
        ShunterPrice = 12000,
        MineCartPrice = 2500,
        MaxCartsPerTrain = 5,
        SellRefundPercent = 60,
        SpawnTrackRadius = 20.0,
        StoreRange = 35.0,
    },

    -- Paid refuelling at depot and station fuel pumps.
    Fuel = {
        PricePerUnit = 2,
        PumpRange = 25.0,
        UseBankFirst = true,
        DefaultRefuelUnits = 250,
    },

    -- Train condition / wear tracking and paid depot maintenance.
    Maintenance = {
        WearPerKm = 3.5,
        CollisionWearPerKmh = 1.2,
        -- Up to this speed cars that touch couple, without damage (d8-rails: Physics.AutoCoupleKmh).
        CouplingSpeedKmh = 8,
        DerailWear = 18.0,
        RepairCostPerPercent = 35,
        WarningThreshold = 35,
        BreakdownThreshold = 5,
        RepairRange = 30.0,
    },

    -- Freight contracts (auto-generated board + business freight hooks).
    Freight = {
        AutoGenerateCount = 5,
        MaxActiveContracts = 24,
        DefaultExpiryMinutes = 45,
        SocietyCutPercent = 12,
        OnTimeBonusPercent = 20,
        CargoKgPerUnit = 45,
        MinPay = 150,
        MaxPay = 15000,
        -- Anti-teleport sanity check: deliveries faster than MaxDeliverySpeedMps are refused.
        MaxDeliverySpeedMps = 45.0,
        TargetSecPerKm = 135,
        ExtraTargetSec = 90,
        CooldownSeconds = 30,
        StandardCargos = {
            { type = 'timber',    label = 'Processed Timber',    item = 'resourceWood',        units = 20, payPerKm = 140, basePay = 180 },
            { type = 'coal',      label = 'Industrial Coal',     item = 'resourceCoal',        units = 25, payPerKm = 155, basePay = 210 },
            { type = 'iron_ore',  label = 'Raw Iron Ore',        item = 'resourceScrapIron',   units = 25, payPerKm = 150, basePay = 200 },
            { type = 'steel',     label = 'Forged Steel Beams',  item = 'resourceForgedSteel', units = 15, payPerKm = 185, basePay = 260 },
            { type = 'grain',     label = 'Grain Sacks',         item = 'foodCropGraceCorn',   units = 20, payPerKm = 130, basePay = 170 },
            { type = 'fuel_drum', label = 'Fuel Drums',          item = 'ammoGasCan',          units = 18, payPerKm = 175, basePay = 240 },
        },
    },

    -- Optional managed crossing barriers spawned on startup when a track is present nearby.
    -- Format: { id = 'xing_diersville', name = 'Diersville Crossing', pos = { x = 0, y = 0, z = 0 }, yaw = 0, kind = 'road' }
    Barriers = {},

    -- Dispatcher settings.
    Dispatcher = {
        AlertCooldownSeconds = 10,
        RefreshMs = 2000,
    },
}
