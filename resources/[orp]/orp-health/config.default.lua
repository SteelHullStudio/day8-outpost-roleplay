-- orp-health settings. Injuries and illnesses for roleplay, built in Lua from the game's own ones: the game's
-- injuries and illnesses are switched off while this resource runs (needs the Day8Core release with A22), and this resource
-- brings them back with its own rules, timers, symptoms and cures, through Day8's building blocks (RagdollPlayer,
-- DamagePlayer, PlayPlayerScreenEffect, PlayPlayerSound, SetPlayerStatModifier).
-- Cures are the game's own items: use them on yourself, or a medic on duty uses them on you with /treat.
--
-- Names used below:
--   screen effects: the game's post-processing (GetGameScreenEffects): Blur, Infected, Drunk, Distortion, Dark ...
--   sounds: the game's sounds (GetGameSounds): player1sick, player1painlg, player1vomit, buff_bleeding ...
--     The player2 version of a sound is used for female characters.
--   stats: walk, run, jump, stamina, or a game stat (GetGameStats); a multiplier of 1 = unchanged.
--   items: game item names (medicalBandage, medicalSplint, drugAntibiotics ...); they are also the icons on the HUD.
Config = {
    -- Switch the game's own injuries and illnesses off while orp-health runs (they come back when it stops).
    ReplaceGameConditions = true,

    -- Seconds between two symptom rounds (damage, coughing, falling over). Lower = more work for the server.
    TickSeconds = 2,

    -- A death clears every condition (the character respawns healthy).
    ClearOnDeath = true,

    -- While a condition takes health, a notification says so (with what helps) at most once per this many seconds.
    -- 0 = only when it starts. A downed player loses no health to conditions: orp-ems counts their time.
    RemindSeconds = 45,

    -- Medics: the orp-core job, and how close they must be for /treat (metres).
    MedicJob = 'ambulance',
    TreatDistance = 4,
    -- true: /treat uses a cure item from the medic's bag (one per condition); false: medics treat without items.
    MedicNeedsItems = true,
    -- What a treatment costs the patient (bank), paid to the medics' society account. 0 = free.
    TreatFee = 50,

    -- Ways to catch something. chance = 0..1 per hit, per item used, ...
    Causes = {
        -- A cutting or stabbing hit (claws, knives, bullets) of at least minDamage health makes you bleed.
        bleeding = { types = { 'slashing', 'piercing' }, minDamage = 8, chance = 0.35, critical = 1.0 },
        -- A fall of at least minDamage health sprains a leg; of at least breakDamage it breaks.
        fall = { minDamage = 10, chance = 0.6, breakDamage = 30, breakChance = 0.7 },
        -- A heavy blow (bashing, crushing) to the legs of at least minDamage health breaks one.
        legHit = { types = { 'bashing', 'crushing' }, minDamage = 25, chance = 0.25 },
        -- A blow to the head of at least minDamage health, or a critical one, gives a concussion.
        headHit = { types = { 'bashing', 'crushing' }, minDamage = 15, chance = 0.4, critical = 0.8 },
        -- A zombie's hit can infect the wound. attackers: entity class names starting with one of these.
        infection = { attackers = { 'zombie', 'animalZombie' }, chance = 0.12, critical = 0.35 },
        -- Eating or drinking these: chance of an illness.
        food = {
            foodRawMeat = { illness = 'foodPoisoning', chance = 0.3 },
            foodRottingFlesh = { illness = 'foodPoisoning', chance = 0.8 },
            foodShamSandwich = { illness = 'foodPoisoning', chance = 0.15 },
            drinkJarRiverWater = { illness = 'dysentery', chance = 0.25 },
        },
    },

    -- The conditions. label: what the HUD and chat say. icon: a game item icon for the HUD.
    -- seconds: how long it lasts on its own (0 = until cured). cures: items that end it (or treat it).
    -- harm: what the notifications say it does to your health; help: what helps (without it: the cure items by name).
    Conditions = {
        bleeding = {
            label = 'Bleeding', kind = 'injury', icon = 'medicalBandage', seconds = 90,
            harm = 'You lose health.', help = 'A bandage, first aid bandage or first aid kit stops it.',
            damage = 1, damageEvery = 4,
            stats = { run = 0.9 },
            loopSound = 'buff_bleeding',
            cures = { 'medicalBandage', 'medicalFirstAidBandage', 'medicalFirstAidKit' },
        },
        sprain = {
            label = 'Sprained leg', kind = 'injury', icon = 'medicalSplint', seconds = 300,
            help = 'A splint halves the time and eases the limp.',
            stats = { run = 0.6, jump = 0.6 },
            painSound = 'player1painsm', painChance = 0.04,
            -- A splint halves the time left and eases the limp.
            cures = { 'medicalSplint' }, treatedSeconds = 0.5, treatedStats = { run = 0.85, jump = 0.8 },
        },
        fracture = {
            label = 'Broken leg', kind = 'injury', icon = 'medicalPlasterCast', seconds = 0,
            help = 'It does not heal by itself: a splint or a plaster cast sets it.',
            stats = { run = 0.2, jump = 0, walk = 0.75 },
            painSound = 'player1painlg', painChance = 0.06,
            -- Running on it: chance per round to fall over (seconds on the ground).
            fallChance = 0.03, fallSeconds = 1.5,
            -- A splint or a cast sets the leg; it heals in healSeconds (a cast in castSeconds) with a lighter limp.
            cures = { 'medicalSplint', 'medicalPlasterCast' }, healSeconds = 900, castSeconds = 420,
            treatedStats = { run = 0.5, jump = 0.3, walk = 0.9 },
        },
        concussion = {
            label = 'Concussion', kind = 'injury', icon = 'drugPainkillers', seconds = 180,
            help = 'Painkillers take the blur away.',
            screen = 'Blur', strength = 0.45,
            dizzyChance = 0.03, dizzySeconds = 2,
            -- Painkillers take the blur away (the concussion itself runs its time).
            cures = { 'drugPainkillers' }, treatedScreen = 0.1,
        },
        infection = {
            label = 'Infection', kind = 'illness', icon = 'drugAntibiotics', seconds = 0,
            harm = 'From stage 3 it takes health.', help = 'Antibiotics cure it, herbal antibiotics take a stage off.',
            -- Four stages, as the game has: each stage lasts stageSeconds untreated, then gets worse.
            stageSeconds = 600, maxStage = 4,
            screen = 'Infected', strengthPerStage = 0.15,
            staminaPerStage = 0.12,
            coughSound = 'player1sick', coughChance = 0.05,
            -- From this stage on it hurts: damage health every damageEvery seconds.
            damageFromStage = 3, damage = 1, damageEvery = 8,
            -- Herbal antibiotics take one stage off and stop it getting worse for herbalPauseSeconds;
            -- antibiotics cure it within cureSeconds.
            cures = { 'drugHerbalAntibiotics', 'drugAntibiotics' }, herbalPauseSeconds = 600, cureSeconds = 120,
        },
        dysentery = {
            label = 'Dysentery', kind = 'illness', icon = 'drinkJarGoldenRodTea', seconds = 600,
            harm = 'Throwing up takes health.', help = 'Goldenrod tea or antibiotics cure it.',
            stats = { stamina = 0.7 },
            vomitSound = 'player1vomit', vomitChance = 0.03, vomitDamage = 3,
            cures = { 'drinkJarGoldenRodTea', 'drugAntibiotics' },
        },
        foodPoisoning = {
            label = 'Food poisoning', kind = 'illness', icon = 'drinkJarGoldenRodTea', seconds = 240,
            harm = 'Throwing up takes health.', help = 'Goldenrod tea or antibiotics cure it.',
            screen = 'Drunk', strength = 0.25,
            stats = { run = 0.8, stamina = 0.8 },
            vomitSound = 'player1vomit', vomitChance = 0.06, vomitDamage = 2, vomitFallSeconds = 0,
            cures = { 'drinkJarGoldenRodTea', 'drugAntibiotics' },
        },
    },
}
