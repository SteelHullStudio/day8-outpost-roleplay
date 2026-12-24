-- orp-ems settings. Positions are for Navezgane; on another map, put your own here.
-- Going on duty: /duty at the hospital, set in orp-core's config.lua (Jobs.ambulance.duty).
Config = {
    -- The orp-core job of the medics
    Job = 'ambulance',

    -- The hospital: hospital_01 in the east (1151, 61, 637), 100 x 100 blocks
    -- SupplyPoint: where medics press E for supplies
    Hospital = { id = 'hospital', label = 'Hospital', SupplyPoint = { x = 1151, y = 62, z = 641 },
        shape = { type = 'box', min = { x = 1101, y = 50, z = 587 }, max = { x = 1201, y = 100, z = 687 } } },
    -- Where players wake up after dying, once Day8 can teleport players (day8-core#42). Check it in game.
    RespawnPoint = { x = 1151, y = 62, z = 590 },
    RespawnAtHospital = true,

    -- A death alerts every medic on duty with the position (through orp-dispatch)
    DeathAlert = true,

    -- Hospital bill when a player respawns instead of being revived: taken from the bank (as much as
    -- there is) and paid into the EMS account. 0 = free.
    RespawnFee = 250,

    -- Medical supplies medics on duty can take at the hospital, paid from the EMS account.
    -- item = a 7DTD item name. The items drop at the medic's feet.
    Supplies = {
        { item = 'medicalBandage',     count = 10, cost = 50 },
        { item = 'medicalFirstAidKit', count = 3,  cost = 150 },
        { item = 'medicalSplint',      count = 3,  cost = 60 },
        { item = 'drugPainkillers',    count = 5,  cost = 100 },
        { item = 'drugAntibiotics',    count = 3,  cost = 120 },
    },
    -- Minutes between two supply runs of the same medic
    SupplyCooldownMinutes = 10,

    -- Downed instead of dead (day8_downed true in day8.cfg). A downed player falls, medics on duty get
    -- a call, and the player waits for EMS. More damage while down (zombies keep biting) kills.
    -- ReviveDistance: metres for /revive. ReviveHealth: health after a revive.
    -- BleedOutSeconds: after this the player may respawn at the hospital (hold E or /giveup).
    -- MaxDownedSeconds: after this the player dies on their own.
    -- ReviveFee: what a revive costs the patient (0 = free; no hospital bill then).
    ReviveDistance = 4,
    ReviveHealth = 50,
    BleedOutSeconds = 120,
    MaxDownedSeconds = 600,
    ReviveFee = 100,

    -- The cause on the downed screen and in the death notice: the killer, else the last hit (orp-health names its
    -- own conditions), else the first of these game buffs the player has (Lua patterns on the buff name).
    DeathCauseBuffs = {
        '^buffStatusHungry03$', '^buffStatusThirsty03$', '^buffIsOnFire$', '^buffRadiation', '^buffElementFreezing$',
        '^buffElementSweltering$', '^buffDrowning', '^buffInjuryBleeding$', '^buffInternalBleeding$', '^buffInfection0',
        '^buffDysentery01',
    },
}
