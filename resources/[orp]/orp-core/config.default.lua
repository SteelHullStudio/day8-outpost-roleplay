-- orp-core settings. Day8 copies this file to config.lua on the first start; change config.lua,
-- never this file. Missing settings in config.lua fall back to these defaults.
Config = {
    -- Map and compass icons for the duty places (Day8Core 0.7.44+): job = game UI sprite. Remove a line to hide it.
    DutyBlips = { police = 'ui_game_symbol_defense', ems = 'ui_game_symbol_medical', mechanic = 'ui_game_symbol_wrench', railways = 'ui_game_symbol_map_bed', electrician = 'ui_game_symbol_electric_generator' },
    -- Shown in front of amounts in chat messages
    Currency = '$',

    -- What a new character starts with
    StartMoney = { cash = 500, bank = 2500, black = 0 },

    -- Highest amount one call may add or remove (protects against typos such as 1e12)
    MaxAmount = 1000000000,

    -- /pay: the most distance (in metres) between the two players
    PayDistance = 5,

    -- Paychecks: every N minutes each player on duty gets the salary of their grade on the bank
    PaycheckMinutes = 15,
    -- true: salaries come out of the job's society account (and are skipped when it is empty);
    -- false: salaries are paid by the state
    SocietyPaysSalaries = false,

    -- Licences a character can hold (police give and revoke them in orp-police; shops can require them)
    Licenses = {
        weapon  = 'Weapon licence',
        driver  = 'Driver licence',
        hunting = 'Hunting licence',
        business = 'Business licence',
        rail_driver = 'Train driver licence',
        rail_dispatcher = 'Rail dispatcher licence',
        electrical_license = 'Electrical licence',
    },

    -- /coords shows your position and heading on screen. true: only admins (ace command.coords);
    -- false: everyone
    CoordsAdminOnly = true,

    -- The job a new character has, and the job someone gets when fired
    DefaultJob = 'unemployed',
    -- The game's own screens and systems ORP switches off (true = keep, false = off; given back when orp-core stops).
    -- inventory, crafting (from the backpack), workstations, skills (and perks), character, quests, map, players, xp, books
    -- ORP replaces them with its own systems: orp-inventory, orp-crafting, orp-map (M) and orp-scoreboard
    VanillaSystems = {
        inventory = false,
        crafting = false,
        workstations = false,
        skills = false,
        character = false,
        quests = false,
        map = false,
        players = false,
        xp = false,
        books = false,
        loot = false,
        party = false,
        sleepers = false,
        bloodmoon = false,
    },
    -- Spatial sync range in metres (0 = vanilla unlimited, 160 = recommended for RP servers; Day8Core 0.7.84+)
    SyncRange = 160,
    -- How many characters one player may have (character slots; needs Day8Core 0.7.57 or newer, else 1)
    MaxSlots = 3,

    -- true: /duty works anywhere instead of only at the job's duty place
    DutyAnywhere = false,

    -- Jobs and grades. grade 0 is the lowest. salary is per paycheck. boss = true grades may use the
    -- society account. society = true gives the job a shared account.
    -- duty = { label, shape, point }: the job clocks in at that place, with /duty or by pressing E at `point`
    -- (Navezgane positions; on another
    -- map put your own), and is only paid and only gets calls while on duty. Jobs without duty are always
    -- on duty while online.
    Jobs = {
        unemployed = { label = 'Unemployed', grades = {
            [0] = { name = 'unemployed', label = 'Unemployed', salary = 25 },
        } },
        police = { label = 'Police', society = true,
            duty = { label = 'Police Station', point = { x = -452, y = 77, z = 1742 },
                     shape = { type = 'box', min = { x = -482, y = 70, z = 1712 }, max = { x = -422, y = 100, z = 1772 } } },
            grades = {
            [0] = { name = 'recruit', label = 'Recruit', salary = 150 },
            [1] = { name = 'officer', label = 'Officer', salary = 200 },
            [2] = { name = 'sergeant', label = 'Sergeant', salary = 250 },
            [3] = { name = 'lieutenant', label = 'Lieutenant', salary = 300 },
            [4] = { name = 'chief', label = 'Chief', salary = 400, boss = true },
        } },
        ambulance = { label = 'EMS', society = true,
            duty = { label = 'Hospital', point = { x = 1151, y = 62, z = 637 },
                     shape = { type = 'box', min = { x = 1101, y = 50, z = 587 }, max = { x = 1201, y = 100, z = 687 } } },
            grades = {
            [0] = { name = 'emt', label = 'EMT', salary = 150 },
            [1] = { name = 'paramedic', label = 'Paramedic', salary = 200 },
            [2] = { name = 'doctor', label = 'Doctor', salary = 300 },
            [3] = { name = 'chief', label = 'Chief of Medicine', salary = 400, boss = true },
        } },
        mechanic = { label = 'Mechanic', society = true, grades = {
            [0] = { name = 'trainee', label = 'Trainee', salary = 100 },
            [1] = { name = 'mechanic', label = 'Mechanic', salary = 150 },
            [2] = { name = 'boss', label = 'Owner', salary = 250, boss = true },
        } },
        taxi = { label = 'Taxi', society = true, grades = {
            [0] = { name = 'driver', label = 'Driver', salary = 100 },
            [1] = { name = 'boss', label = 'Owner', salary = 200, boss = true },
        } },
        trucker = { label = 'Trucker', society = true, grades = {
            [0] = { name = 'driver', label = 'Driver', salary = 50 },
            [1] = { name = 'senior', label = 'Senior driver', salary = 75 },
            [2] = { name = 'boss', label = 'Haulage owner', salary = 150, boss = true },
        } },
        railways = { label = 'Railways', society = true,
            duty = { label = 'Diersville Rail Yard', point = { x = 1230, y = 62, z = 540 },
                     shape = { type = 'box', min = { x = 1190, y = 50, z = 500 }, max = { x = 1270, y = 95, z = 580 } } },
            grades = {
            [0] = { name = 'shunter', label = 'Yard Shunter', salary = 90 },
            [1] = { name = 'driver', label = 'Train Driver', salary = 140 },
            [2] = { name = 'senior_driver', label = 'Senior Driver', salary = 180 },
            [3] = { name = 'dispatcher', label = 'Dispatcher', salary = 220 },
            [4] = { name = 'director', label = 'Railway Director', salary = 300, boss = true },
        } },
        electrician = { label = 'Electrician', society = true,
            duty = { label = 'Navezgane Power Depot', point = { x = -1465, y = 82, z = 1790 },
                     shape = { type = 'box', min = { x = -1495, y = 70, z = 1760 }, max = { x = -1435, y = 105, z = 1820 } } },
            grades = {
            [0] = { name = 'apprentice', label = 'Apprentice', salary = 100 },
            [1] = { name = 'lineman', label = 'Lineman', salary = 150 },
            [2] = { name = 'electrician', label = 'Electrician', salary = 200 },
            [3] = { name = 'master', label = 'Master Electrician', salary = 260 },
            [4] = { name = 'chief', label = 'Grid Chief', salary = 340, boss = true },
        } },
        -- gathering jobs: a small salary, the money comes from selling at the buyers (orp-jobs)
        lumberjack = { label = 'Lumberjack', grades = {
            [0] = { name = 'lumberjack', label = 'Lumberjack', salary = 25 },
        } },
        miner = { label = 'Miner', grades = {
            [0] = { name = 'miner', label = 'Miner', salary = 25 },
        } },
        farmer = { label = 'Farmer', grades = {
            [0] = { name = 'farmer', label = 'Farmer', salary = 25 },
        } },
    },
}
