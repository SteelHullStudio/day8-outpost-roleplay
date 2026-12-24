-- orp-inventory settings (copy to config.lua to override).
Config = {
    Key = 'TAB',              -- opens custom NUI inventory (vanilla backpack is disabled by orp-core)
    MaxWeight = 45.0,         -- maximum carry weight in kg (displayed in UI)
    DefaultItemWeight = 0.25, -- fallback weight per item unit in kg
    GiveDistance = 4.0,       -- max metres for giving an item to another player
    StashSlots = 24,          -- default slots for a stash
    StashReach = 8.0,         -- max metres a player may walk away from an open stash and still use it
    SearchReach = 3.0,        -- max metres to search a downed or cuffed player
    Toolbelt = true,          -- the ORP toolbelt bar (bottom centre, with ammo) in place of the game's; needs a Day8Core with GetToolbelt
    LootWindow = true,        -- the ORP loot window (crates, trash, corpses, backpacks, vehicles) in place of the game's; needs a Day8Core with SetContainerWindowReplaced
    LootReach = 8.0,          -- max metres a player may be from an open container while moving items
    Weights = {
        drinkJarBoiledWater = 0.5,
        foodCanChili = 0.4,
        medicalFirstAidBandage = 0.1,
        medicalFirstAidKit = 0.6,
        gunHandgunT1Pistol = 1.4,
        gunRifleT1HuntingRifle = 3.8,
        ammo9mmBulletBall = 0.02,
    },
}
