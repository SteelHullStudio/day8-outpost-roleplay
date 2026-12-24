-- orp-hygiene settings. Hygiene is a number from 0 (filthy) to 100 (just washed), kept per character.
-- It never blocks play: when it is low, others notice the smell and you get a small stamina penalty.
--
-- Washing:
--   * look at a shower, sink, bathtub or water block and press the wash key (or /wash), or use it with the game's use key;
--   * swim, or stand in the rain without a roof (needs Day8Core with GetLocalPlayerCVar for swimming and the roof;
--     without it, rain counts wherever it rains in your biome);
--   * soap from your bag makes a wash count more.
Config = {
    -- Switch the whole system on or off.
    Enabled = true,

    -- Seconds between two rounds (drain, rain, smell). Lower = more work for the server.
    TickSeconds = 10,

    -- Hygiene of a new character.
    Start = 100,

    -- What makes you dirty, in points per real hour (100 points = from clean to filthy).
    Drain = {
        PerHour = 20,
        -- Heat: extra while the outside temperature is above SweatAboveF (°F, as the game keeps it).
        SweatPerHour = 15,
        SweatAboveF = 85,
        -- Hard work: extra per hour at full exertion (stamina used up as fast as it can be).
        WorkPerHour = 30,
        -- Blood: points per health point of damage of these kinds, at most BloodMax per hit.
        BloodPerDamage = 0.4,
        BloodMax = 8,
        BloodTypes = { 'slashing', 'piercing', 'bashing', 'crushing', 'bloodLoss' },
    },

    -- Rain washes you slowly, but never fully clean.
    Rain = {
        Washes = true,
        PerMinute = 4,
        UpTo = 70,
        -- Without GetLocalPlayerCVar: the biome's rain (0..1) from which it counts.
        Threshold = 0.3,
    },

    -- Swimming or standing in water (needs Day8Core with GetLocalPlayerCVar).
    Water = {
        Washes = true,
        PerMinute = 25,
        UpTo = 90,
        -- The game's wetness rate from which you count as in water (rain alone stays below 0.05).
        MinWetness = 0.1,
    },

    -- Washing at a block.
    Wash = {
        -- Key for washing at the block you look at ('' = no key, only /wash and the use key). Not K: that is the phone.
        Key = '',
        Command = 'wash',
        -- Also wash when using (activating) a matching block with the game's use key.
        OnActivate = true,
        -- Keep the game's own action of that block (for example opening a sink to loot it).
        KeepVanillaActivate = true,
        -- Block names that count, case-insensitive parts of the name. /washblock shows the name of the block you look at.
        BlockKeywords = { 'shower', 'sink', 'bathtub', 'faucet', 'hose', 'well', 'water', 'lake', 'river' },
        -- Parts that exclude a block even when a keyword matches.
        ExcludeKeywords = { 'heater', 'cooler', 'jar', 'bottle', 'drink', 'tower', 'filter', 'purifier', 'melon', 'barrel' },
        -- How long a wash takes, and how close you must stay (metres).
        Seconds = 6,
        Distance = 3.5,
        -- Points a wash gives without soap, and the most a wash brings you to.
        Restore = 60,
        UpTo = 100,
        -- Seconds before you can wash again.
        Cooldown = 10,
        -- A game sound played at the player while washing (GetGameSounds), or '' for none.
        Sound = '',
    },

    -- Soap: one is used from the bag when you wash, if you have one.
    Soap = {
        -- Item names that count as soap, tried in this order.
        Items = { 'orpSoap' },
        -- Extra points a wash with soap gives (on top of Wash.Restore).
        Bonus = 40,
        -- Add the orpSoap item (content) with a recipe in the backpack.
        DefineItem = true,
        Recipe = { resourceAnimalFat = 2, resourceCloth = 1 },
        CraftTime = 10,
    },

    -- Labels on the HUD. The HUD shows hygiene below ShowBelow, with the label of the lowest level reached.
    ShowBelow = 60,
    Levels = {
        { below = 60, label = 'Unwashed' },
        { below = 35, label = 'Dirty' },
        { below = 15, label = 'Filthy' },
    },
    -- Game item whose icon the HUD shows next to the hygiene line.
    HudIcon = 'orpSoap',

    -- Smell: below this, others nearby notice you.
    Stink = {
        Below = 30,
        -- Players within this many metres get a message (once per StinkNotifySeconds per smelly player).
        Radius = 5,
        NotifySeconds = 300,
        NotifyText = 'Someone close by really needs a wash.',
        -- Remind the smelly player every RemindSeconds.
        RemindSeconds = 600,
        RemindText = 'You smell. Find a shower, a sink or some water.',
        -- A particle effect others see on a smelly player. Particle: an exact name from the game's
        -- particle list, or '' to take the first one whose name has one of ParticleKeywords.
        -- No particle at all: set ParticleKeywords = {} and Particle = ''.
        Particle = '',
        ParticleKeywords = { 'flies', 'fly', 'insect', 'stink', 'smell' },
        ParticleOffset = 1.9,
        -- Show the particle to the smelly player himself too.
        ShowOwn = false,
    },

    -- The small penalty when filthy: a game buff (content) with these passive effects (perc_add).
    Penalty = {
        Below = 15,
        StaminaRegen = -0.1,
    },

    -- Save a changed value every this many seconds (and always on leaving and on stop).
    SaveSeconds = 60,
}
