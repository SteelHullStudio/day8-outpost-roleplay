-- orp-spawn settings (Navezgane default locations; change in config.lua for other maps).
Config = {
    OpenOnCharacterReady = true,
    -- Who may use /spawn to open the spawn menu at any time (a teleport): an ace, or false for nobody
    SpawnCommandAce = 'orp.admin',
    AllowLastLocation = true,
    -- Joining players wait here (high in the air, unseen, frozen and safe) until they picked a spawn point, so the world
    -- around their last position is not loaded or shown before they choose it. false: they join where they were saved.
    HoldJoins = true,
    WaitingSpot = { x = 850, y = 250, z = 665 },
    -- Seconds the player stays safe (no damage, cold, hunger, zombies) after the spawn teleport, so the ground can load
    SafeAfterSpawnSeconds = 3,
    -- If the spawn menu never opens after a character was chosen, the player is made unsafe again after this many seconds
    SafeTimeoutSeconds = 120,
    Locations = {
        { id = 'diersville', name = 'Diersville',   subtitle = 'Town centre & residential',  x = 850,   z = 665 },
        { id = 'perishton',  name = 'Perishton',    subtitle = 'Northwest crossroads',       x = -1280, z = 1160 },
        { id = 'joel',       name = 'Outpost Joel', subtitle = 'Pine forest trading post',   x = -273,  z = 449 },
        { id = 'hospital',   name = 'Hospital',     subtitle = 'EMS medical centre',         x = 1151,  z = 637 },
        { id = 'police',     name = 'Police HQ',    subtitle = 'Law enforcement station',    x = -452,  z = 1742 },
    },
}
