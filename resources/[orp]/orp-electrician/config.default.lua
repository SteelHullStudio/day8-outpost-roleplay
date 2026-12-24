-- orp-electrician settings. Day8 copies this file to config.lua on the first start; change config.lua,
-- never this file. Missing settings in config.lua fall back to these defaults.
-- Requires Day8Core 0.7.153+ with day8_power day8 (degrades gracefully if day8_power is vanilla/off).
Config = {
    -- Core job name in orp-core
    Job = 'electrician',
    -- Licence identifier in orp-core (used for master electrical work and inspections)
    License = 'electrical_license',
    -- Currency prefix for chat and UI messages
    Currency = '$',
    -- Default key for the Electrician Tablet / Grid Monitor; players change it in the game's Controls settings (Day8
    -- tab). Day8 cannot bind F1, F8 or Escape. nil: no key (/elecpanel still works).
    PanelKey = 'F10',
    -- Show map and compass blips for the power plant, substations, workshop, and parts counter
    Blips = true,
    PlantBlipSprite = 'ui_game_symbol_electric_generator',
    SubstationBlipSprite = 'ui_game_symbol_electric_generator',
    WorkshopBlipSprite = 'ui_game_symbol_wrench',
    CounterBlipSprite = 'ui_game_symbol_lightbulb',
    FaultBlipSprite = 'ui_game_symbol_exclamation',

    -- Minimum electrician grade for remote grid switching (Grid Chief = 4; boss always allowed)
    GridControlMinGrade = 4,
    -- Minimum electrician grade to upgrade property breaker tiers or shut off customer power
    PropertyControlMinGrade = 2,
    -- Minimum electrician grade to manage citizen work orders and bill customers
    WorkOrderMinGrade = 0,
    -- Percentage of fault/work-order payouts deposited into the electrician society account
    SocietyCutPercent = 20,

    -- Wire classes registered with Day8Core's A16 Power Grid (RegisterWireClass)
    WireClasses = {
        hv_trunk = {
            level = 2,
            maxLength = 0,
            rating = 2000000,
            loss = 0.00002,
        },
        mv_feeder = {
            level = 1,
            maxLength = 0,
            rating = 120000,
            loss = 0.0001,
        },
        lv_drop = {
            level = 0,
            maxLength = 0,
            rating = 8000,
            loss = 0.0004,
        },
    },

    -- Main municipal power plant (Navezgane default coordinates)
    PowerPlant = {
        id = 'navezgane_plant',
        label = 'Navezgane Municipal Power Plant',
        pos = { x = -1460, y = 82, z = 1785 },
        watts = 250000,
        storedWh = 1500000,
        capacityWh = 1500000,
        merit = 2,
        idle = 0.08,
        -- Fuel added per refuel action at the plant (uses ammoGasCan or paid depot delivery)
        refuelWh = 350000,
        refuelGasCans = 50,
        refuelCost = 250,
        refuelReward = 180,
        -- Alert threshold as a fraction of capacityWh
        lowFuelThreshold = 0.20,
    },

    -- Electrical Workshop (workbench) and Citizen Parts / Service Counter
    Workshop = {
        id = 'elec_workshop',
        label = 'Navezgane Electrical Workshop',
        pos = { x = -1472, y = 82, z = 1796 },
        radius = 3.5,
    },
    PartsCounter = {
        id = 'elec_counter',
        label = 'City Power Service Counter',
        pos = { x = -1468, y = 82, z = 1788 },
        radius = 3.5,
    },

    -- District substations fed by the municipal power plant via hv_trunk
    Substations = {
        {
            id = 'sub_southwest',
            label = 'Southwest Substation (Bank St)',
            district = 'Southwest Town',
            pos = { x = -1620, y = 82, z = 1765 },
            rating = 60000,
            tripDelay = 8,
            streetlights = {
                { id = 'sl_sw_1', label = 'Bank Street Lamp North', pos = { x = -1650, y = 82, z = 1780 }, watts = 60 },
                { id = 'sl_sw_2', label = 'Courthouse Lamp', pos = { x = -1566, y = 82, z = 1820 }, watts = 60 },
            },
        },
        {
            id = 'sub_east',
            label = 'Diersville Substation (Hospital)',
            district = 'Diersville',
            pos = { x = 1135, y = 62, z = 680 },
            rating = 60000,
            tripDelay = 8,
            streetlights = {
                { id = 'sl_e_1', label = 'Hospital Road Lamp East', pos = { x = 1150, y = 62, z = 695 }, watts = 60 },
                { id = 'sl_e_2', label = 'Hospital Road Lamp West', pos = { x = 1070, y = 62, z = 695 }, watts = 60 },
            },
        },
        {
            id = 'sub_north',
            label = 'North Station Substation',
            district = 'North Station',
            pos = { x = -380, y = 77, z = 1820 },
            rating = 45000,
            tripDelay = 8,
            streetlights = {
                { id = 'sl_n_1', label = 'Station Street Lamp', pos = { x = -340, y = 76, z = 1875 }, watts = 60 },
            },
        },
        {
            id = 'sub_south',
            label = 'South Commercial Substation',
            district = 'South Commercial',
            pos = { x = 900, y = 62, z = -1850 },
            rating = 45000,
            tripDelay = 8,
            streetlights = {
                { id = 'sl_s_1', label = 'South Motel Lamp', pos = { x = 895, y = 62, z = -1880 }, watts = 60 },
            },
        },
        {
            id = 'sub_central',
            label = 'Central Industrial Substation',
            district = 'Central Valley',
            pos = { x = 120, y = 62, z = 340 },
            rating = 50000,
            tripDelay = 8,
            streetlights = {
                { id = 'sl_c_1', label = 'Crossroads Floodlight', pos = { x = 110, y = 62, z = 355 }, watts = 100 },
            },
        },
    },

    -- Transformer poles along medium-voltage feeders
    Transformers = {
        { id = 'xfmr_sw_west', label = 'West Lane Transformer Pole', substation = 'sub_southwest', pos = { x = -1730, y = 82, z = 1790 }, rating = 18000 },
        { id = 'xfmr_sw_east', label = 'East Lane Transformer Pole', substation = 'sub_southwest', pos = { x = -1530, y = 82, z = 1700 }, rating = 18000 },
        { id = 'xfmr_e_hosp',  label = 'Hospital Feeder Transformer', substation = 'sub_east', pos = { x = 1110, y = 62, z = 710 }, rating = 20000 },
        { id = 'xfmr_n_apts',  label = 'Station Street Transformer', substation = 'sub_north', pos = { x = -325, y = 76, z = 1880 }, rating = 15000 },
        { id = 'xfmr_s_motel', label = 'South Motel Transformer', substation = 'sub_south', pos = { x = 890, y = 62, z = -1875 }, rating = 15000 },
    },

    -- Streetlight schedule applied via SetPowerTimer
    StreetlightTimer = { on = 'dusk', off = 'dawn' },

    -- Property main breaker tiers (persisted in KVP per orp-housing property)
    BreakerTiers = {
        standard   = { label = 'Standard Residential', watts = 250,  upgradeCost = 0,    minGrade = 1 },
        commercial = { label = 'Commercial Service',   watts = 750,  upgradeCost = 1500, minGrade = 2 },
        industrial = { label = 'Industrial Three-Phase', watts = 2000, upgradeCost = 4500, minGrade = 3 },
    },
    DefaultBreakerTier = 'standard',

    -- Periodic grid maintenance faults (only generated while at least one electrician is on duty)
    Faults = {
        Enabled = true,
        CheckIntervalSeconds = 180,
        ChancePerCheck = 0.45,
        MaxActive = 4,
        RepairDistance = 8.0,
        Types = {
            substation_fuse = {
                label = 'Blown Substation Fuse',
                description = 'Replace the blown high-voltage cartridge fuse and reclose the substation breaker.',
                reward = 320,
                repairItem = 'resourceElectricParts',
                repairItemCount = 2,
                tripsSubstation = true,
            },
            transformer_overheat = {
                label = 'Overheated Transformer',
                description = 'Cool and service the distribution transformer bushings and reset thermal trip.',
                reward = 280,
                repairItem = 'resourceMechanicalParts',
                repairItemCount = 2,
                tripsSubstation = false,
            },
            downed_feeder = {
                label = 'Downed Feeder Line',
                description = 'Splice and re-energize the tripped medium-voltage feeder line.',
                reward = 360,
                repairItem = 'resourceElectricParts',
                repairItemCount = 3,
                tripsSubstation = false,
            },
            low_plant_fuel = {
                label = 'Low Power Plant Fuel',
                description = 'Deliver fuel reserves to the municipal power plant before generators run dry.',
                reward = 240,
                repairItem = nil,
                repairItemCount = 0,
                tripsSubstation = false,
            },
            streetlight_relay = {
                label = 'Broken Streetlight Relay',
                description = 'Repair the dusk-to-dawn photocell relay on the district streetlight circuit.',
                reward = 210,
                repairItem = 'resourceElectricParts',
                repairItemCount = 1,
                tripsSubstation = false,
            },
        },
    },

    -- Citizen & business work order templates
    WorkOrders = {
        MaxOpen = 20,
        MaxPerCitizen = 3,
        DefaultFee = 350,
        -- Highest fee a citizen can set on a work order (orp-billing sends invoices up to $15000)
        MaxFee = 15000,
        Types = {
            install_panel = { label = 'Install Electrical Panel', suggestedFee = 450 },
            upgrade_breaker = { label = 'Upgrade Property Breaker Tier', suggestedFee = 750 },
            wire_property = { label = 'Wire Property to City Grid', suggestedFee = 600 },
            dusk_lighting = { label = 'Install Dusk-to-Dawn Lighting', suggestedFee = 400 },
            parts_delivery = { label = 'Electrical Parts Delivery', suggestedFee = 300 },
        },
    },

    -- Grade-gated Electrical Workshop crafting recipes (all item/block names verified in 7DTD 3.5 / orp-items)
    WorkshopRecipes = {
        {
            id = 'wire_tool',
            item = 'meleeToolWireTool',
            label = 'Wire Tool',
            category = 'Tools',
            count = 1,
            minGrade = 0,
            timeMs = 3000,
            ingredients = {
                { item = 'resourceForgedIron', count = 2 },
                { item = 'resourceMechanicalParts', count = 2 },
                { item = 'resourceDuctTape', count = 1 },
            },
        },
        {
            id = 'fuse_kit',
            item = 'resourceRepairKit',
            label = 'Fuse & Breaker Repair Kit',
            category = 'Tools',
            count = 2,
            minGrade = 0,
            timeMs = 2500,
            ingredients = {
                { item = 'resourceForgedIron', count = 1 },
                { item = 'resourceElectricParts', count = 2 },
                { item = 'resourceDuctTape', count = 1 },
            },
        },
        {
            id = 'wall_switch',
            item = 'switch',
            label = 'Wall Switch',
            category = 'Controls',
            count = 2,
            minGrade = 0,
            timeMs = 2500,
            ingredients = {
                { item = 'resourceForgedIron', count = 2 },
                { item = 'resourceElectricParts', count = 2 },
                { item = 'resourceScrapPolymers', count = 2 },
            },
        },
        {
            id = 'wire_relay',
            item = 'electricwirerelay',
            label = 'Wire Relay / Distribution Panel',
            category = 'Controls',
            count = 2,
            minGrade = 0,
            timeMs = 3000,
            ingredients = {
                { item = 'resourceForgedIron', count = 2 },
                { item = 'resourceElectricParts', count = 4 },
            },
        },
        {
            id = 'ceiling_light',
            item = 'ceilingLight01_player',
            label = 'Ceiling Light',
            category = 'Lighting',
            count = 2,
            minGrade = 0,
            timeMs = 2500,
            ingredients = {
                { item = 'resourceForgedIron', count = 2 },
                { item = 'resourceElectricParts', count = 2 },
                { item = 'resourceScrapPolymers', count = 2 },
            },
        },
        {
            id = 'industrial_light',
            item = 'industrialLight01_player',
            label = 'Industrial Light',
            category = 'Lighting',
            count = 2,
            minGrade = 1,
            timeMs = 3000,
            ingredients = {
                { item = 'resourceForgedIron', count = 4 },
                { item = 'resourceElectricParts', count = 4 },
                { item = 'resourceMetalPipe', count = 2 },
            },
        },
        {
            id = 'timer_relay',
            item = 'electrictimerrelay',
            label = 'Timer Relay',
            category = 'Controls',
            count = 1,
            minGrade = 1,
            timeMs = 3500,
            ingredients = {
                { item = 'resourceForgedIron', count = 4 },
                { item = 'resourceElectricParts', count = 6 },
                { item = 'resourceMechanicalParts', count = 2 },
            },
        },
        {
            id = 'spotlight',
            item = 'spotlightPlayer',
            label = 'Spotlight',
            category = 'Lighting',
            count = 1,
            minGrade = 1,
            timeMs = 3500,
            ingredients = {
                { item = 'resourceForgedIron', count = 6 },
                { item = 'resourceElectricParts', count = 4 },
                { item = 'resourceHeadlight', count = 1 },
            },
        },
        {
            id = 'speaker_alarm',
            item = 'speaker',
            label = 'Alarm Speaker',
            category = 'Security',
            count = 1,
            minGrade = 2,
            timeMs = 3500,
            ingredients = {
                { item = 'resourceForgedIron', count = 4 },
                { item = 'resourceElectricParts', count = 6 },
                { item = 'resourceScrapPolymers', count = 4 },
            },
        },
        {
            id = 'motion_sensor',
            item = 'motionsensor',
            label = 'Motion Sensor',
            category = 'Security',
            count = 1,
            minGrade = 2,
            timeMs = 4000,
            ingredients = {
                { item = 'resourceForgedIron', count = 4 },
                { item = 'resourceElectricParts', count = 8 },
                { item = 'resourceMechanicalParts', count = 4 },
            },
        },
        {
            id = 'tripwire_post',
            item = 'tripwirepost',
            label = 'Trip Wire Post',
            category = 'Security',
            count = 2,
            minGrade = 2,
            timeMs = 3000,
            ingredients = {
                { item = 'resourceForgedIron', count = 4 },
                { item = 'resourceElectricParts', count = 4 },
                { item = 'resourceMetalPipe', count = 2 },
            },
        },
        {
            id = 'battery_bank',
            item = 'batterybank',
            label = 'Battery Bank',
            category = 'Power',
            count = 1,
            minGrade = 2,
            timeMs = 5000,
            ingredients = {
                { item = 'resourceForgedIron', count = 10 },
                { item = 'resourceElectricParts', count = 10 },
                { item = 'resourceScrapPolymers', count = 6 },
                { item = 'carBattery', count = 1 },
            },
        },
        {
            id = 'generator_bank',
            item = 'generatorbank',
            label = 'Generator Bank',
            category = 'Power',
            count = 1,
            minGrade = 3,
            timeMs = 6000,
            ingredients = {
                { item = 'resourceForgedIron', count = 12 },
                { item = 'resourceMechanicalParts', count = 8 },
                { item = 'resourceElectricParts', count = 10 },
                { item = 'smallEngine', count = 1 },
            },
        },
        {
            id = 'solar_cell',
            item = 'solarCell',
            label = 'Solar Cell',
            category = 'Power',
            count = 1,
            minGrade = 3,
            timeMs = 5500,
            ingredients = {
                { item = 'resourceForgedSteel', count = 4 },
                { item = 'resourceElectricParts', count = 12 },
                { item = 'resourceScrapPolymers', count = 8 },
            },
        },
        {
            id = 'solar_bank',
            item = 'solarbank',
            label = 'Solar Bank',
            category = 'Power',
            count = 1,
            minGrade = 4,
            timeMs = 7000,
            ingredients = {
                { item = 'resourceForgedSteel', count = 10 },
                { item = 'resourceElectricParts', count = 16 },
                { item = 'resourceMechanicalParts', count = 8 },
                { item = 'solarCell', count = 2 },
            },
        },
    },

    -- Block types that open electrician target actions via orp-target
    TargetBlocks = {
        Relay = { 'electricwirerelay', 'electrictimerrelay' },
        Generator = { 'generatorbank', 'batterybank', 'solarbank' },
        Workbench = { 'workbench' },
    },
}
