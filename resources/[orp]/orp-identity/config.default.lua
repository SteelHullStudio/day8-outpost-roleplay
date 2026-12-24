-- orp-identity settings
Config = {
    -- Youngest and oldest age a character may have (years, counted from the real date)
    MinAge = 18,
    MaxAge = 90,
    -- Length of a first or last name
    MinNameLength = 2,
    MaxNameLength = 20,
    -- true: every full name (first + last) may exist only once on this server
    UniqueNames = true,
    -- Message for players who have not registered yet (sent when they join and every few minutes)
    ReminderMinutes = 3,

    -- true: new players get the character screen (players with the Day8 Launcher, Day8Core 0.7.38+);
    -- /register keeps working for everyone else
    UseScreen = true,
    -- Minutes a player must wait after switching character before they can switch again (/character)
    SwitchCooldownMinutes = 5,

    -- Starter kit: a step in the character screen where a new character picks one pack.
    -- The server only reads the packs from here; the screen sends nothing but the pack id.
    -- Items are the game's own (items.xml / orp-items) and are shown with the game's own icons.
    StarterKits = {
        -- false: no starter kit step and nothing is given
        Enabled = true,
        -- true: a character deleted and made again in the same slot may pick a pack again
        AgainAfterDelete = false,
        -- Seconds after the first spawn before the pack is handed over (lets the teleport finish)
        GiveDelaySeconds = 3,
        -- One entry per pack, shown in this order.
        --   id          = fixed name, stored with the character (letters, digits, - and _)
        --   label       = what players see; description = one or two short sentences
        --   suits       = jobs or play styles it fits (shown as small tags)
        --   money       = cash put in the character's wallet (0 or leave out for none)
        --   items       = { name = the game's item name, count, quality = 1..6 for tools and weapons }
        -- What does not fit in the bag and toolbelt drops at the player's feet.
        Packs = {
            {
                id = 'survivor', label = 'Survivor',
                description = 'Food, water and a knife to get through the first days on your own.',
                suits = { 'Everyone', 'Gathering jobs' }, money = 150,
                items = {
                    { name = 'meleeWpnBladeT1HuntingKnife', count = 1, quality = 2 },
                    { name = 'meleeToolTorch', count = 1 },
                    { name = 'drinkJarBoiledWater', count = 4 },
                    { name = 'foodCanChili', count = 2 },
                    { name = 'foodCanBeef', count = 1 },
                    { name = 'medicalFirstAidBandage', count = 2 },
                },
            },
            {
                id = 'builder', label = 'Builder',
                description = 'A hammer and the first wood, nails and iron for a home or a shop front.',
                suits = { 'Housing', 'Construction' }, money = 50,
                items = {
                    { name = 'meleeToolRepairT1ClawHammer', count = 1, quality = 2 },
                    { name = 'resourceWood', count = 100 },
                    { name = 'resourceNail', count = 50 },
                    { name = 'resourceForgedIron', count = 20 },
                    { name = 'drinkJarBoiledWater', count = 2 },
                    { name = 'foodCanBeef', count = 1 },
                },
            },
            {
                id = 'medic', label = 'Medic',
                description = 'Bandages, splints and medicine to patch yourself and others up.',
                suits = { 'EMS', 'Helping others' }, money = 75,
                items = {
                    { name = 'medicalFirstAidKit', count = 2 },
                    { name = 'medicalFirstAidBandage', count = 6 },
                    { name = 'medicalSplint', count = 2 },
                    { name = 'drugPainkillers', count = 3 },
                    { name = 'drugAntibiotics', count = 2 },
                    { name = 'drinkJarBoiledWater', count = 2 },
                },
            },
            {
                id = 'farmer', label = 'Farmer',
                description = 'Seeds, a shovel and a meal to start your own field.',
                suits = { 'Farming', 'Cooking' }, money = 75,
                items = {
                    { name = 'meleeToolShovelT1IronShovel', count = 1, quality = 2 },
                    { name = 'plantedCorn1', count = 6 },
                    { name = 'plantedPotato1', count = 6 },
                    { name = 'plantedBlueberry1', count = 4 },
                    { name = 'drinkJarBoiledWater', count = 3 },
                    { name = 'foodBakedPotato', count = 2 },
                },
            },
            {
                id = 'mechanic', label = 'Mechanic',
                description = 'A wrench, repair kits and parts to keep the city\'s vehicles running.',
                suits = { 'Mechanic', 'Vehicles' }, money = 50,
                items = {
                    { name = 'meleeToolSalvageT1Wrench', count = 1, quality = 2 },
                    { name = 'resourceRepairKit', count = 3 },
                    { name = 'resourceMechanicalParts', count = 6 },
                    { name = 'resourceDuctTape', count = 4 },
                    { name = 'resourceSpring', count = 4 },
                    { name = 'drinkJarBoiledWater', count = 2 },
                },
            },
        },
    },

    -- What players can pick on the character screen. Remove entries to limit the choice.
    -- id = the game's own name; label = what players see; color = the swatch colour
    Appearance = {
        races = {
            { id = 'White', label = 'Light', color = '#e8c4a8' }, { id = 'Asian', label = 'Warm', color = '#d9ad7c' },
            { id = 'Native', label = 'Tan', color = '#a86e48' }, { id = 'Black', label = 'Deep', color = '#5b3a29' },
        },
        variants = { 1, 2, 3, 4 },
        eyeColors = {
            { id = 'Blue02', label = 'Light blue', color = '#7aa6d6' }, { id = 'Blue05', label = 'Blue', color = '#4a7fbd' },
            { id = 'Gray02', label = 'Grey', color = '#8a959d' }, { id = 'Green05', label = 'Green', color = '#5f8a5a' },
            { id = 'Green07', label = 'Dark green', color = '#43684a' }, { id = 'Hazel02', label = 'Hazel', color = '#8c6a3f' },
            { id = 'Brown02', label = 'Light brown', color = '#7a5232' }, { id = 'Brown05', label = 'Brown', color = '#5e3b23' },
            { id = 'Brown07', label = 'Dark brown', color = '#3a2416' },
        },
        hair = {
            { id = 'buzzcut', label = 'Buzz cut' }, { id = 'small_fro', label = 'Small fro' }, { id = 'afro_curly', label = 'Curly afro' },
            { id = 'comb_over', label = 'Comb over' }, { id = 'dreads', label = 'Dreads' }, { id = 'pixie_cut', label = 'Pixie cut' },
            { id = 'ponytail', label = 'Ponytail' }, { id = 'midpart_short', label = 'Middle part, short' },
            { id = 'midpart_mid', label = 'Middle part' }, { id = 'midpart_shoulder', label = 'Shoulder length' },
            { id = 'midpart_long', label = 'Long' }, { id = 'midpart_karen_messy', label = 'Messy bob' },
            { id = 'sidepart_short', label = 'Side part, short' }, { id = 'sidepart_mid', label = 'Side part' },
            { id = 'sidepart_long', label = 'Side part, long' }, { id = 'slicked_back', label = 'Slicked back' },
            { id = 'slicked_back_long', label = 'Slicked back, long' },
        },
        hairColors = {
            { id = '02 Dark Blond', label = 'Dark blond', color = '#a8864f' }, { id = '03 LightBrown', label = 'Light brown', color = '#7a5634' },
            { id = '04 Brown', label = 'Brown', color = '#5b3d24' }, { id = '05 DarkBrown', label = 'Dark brown', color = '#3b2717' },
            { id = '06 Black', label = 'Black', color = '#17130f' }, { id = '07 Gray', label = 'Grey', color = '#8f8f8f' },
            { id = '08 White', label = 'White', color = '#e3e0da' }, { id = '10 Red 1', label = 'Red', color = '#8e3a1e' },
        },
        mustache = { 0, 1, 2, 3, 5 },
        chops = { 0, 1, 3, 4 },
        beard = { 0, 1, 2, 3, 4 },
        outfits = {
            body = {
                { id = 'LumberJack', label = 'Lumberjack' }, { id = 'Nerd', label = 'Nerd' }, { id = 'Ranger', label = 'Ranger' },
                { id = 'Fiber', label = 'Fiber' }, { id = 'Commando', label = 'Commando' }, { id = 'Miner', label = 'Miner' },
                { id = 'Biker', label = 'Biker' }, { id = 'Scavenger', label = 'Scavenger' }, { id = 'Nomad', label = 'Nomad' },
                { id = 'Fitness', label = 'Fitness' },
            },
            hands = {
                { id = 'LumberJack', label = 'Work gloves' }, { id = 'Commando', label = 'Tactical gloves' }, { id = 'Biker', label = 'Biker gloves' },
            },
            feet = {
                { id = 'LumberJack', label = 'Work boots' }, { id = 'Fitness', label = 'Trainers' }, { id = 'Biker', label = 'Biker boots' },
                { id = 'Ranger', label = 'Ranger boots' },
            },
        },
    },
}
