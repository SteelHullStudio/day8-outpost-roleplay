LootSystem = LootSystem or {}
LootSystem.groups = LootSystem.groups or {}
LootSystem.caches = LootSystem.caches or {}

LootSystem.groups.orpGroupEvidence = {
    count = { 1, 3 },
    items = {
        { item = 'drugPainkillers', count = { 1, 3 } },
        { item = 'drugSteroids', count = { 1, 2 } },
        { item = 'drugJailBreakers', count = { 1, 2 }, prob = 0.5 },
        { item = 'resourceLockPick', count = { 1, 4 } },
        { item = 'ammo9mmBulletBall', count = { 10, 40 } },
    },
}

LootSystem.groups.orpGroupFieldMedic = {
    count = { 2, 4 },
    items = {
        { item = 'medicalBandage', count = { 2, 6 } },
        { item = 'medicalFirstAidBandage', count = { 1, 3 } },
        { item = 'medicalSplint', count = 1 },
        { item = 'medicalPlasterCast', count = 1, prob = 0.4 },
        { item = 'drugAntibiotics', count = 1, prob = 0.5 },
        { item = 'medicalFirstAidKit', count = 1, prob = 0.2 },
    },
}

LootSystem.groups.orpGroupWorkshopParts = {
    count = { 2, 4 },
    items = {
        { item = 'resourceMechanicalParts', count = { 2, 6 } },
        { item = 'resourceElectricParts', count = { 1, 4 } },
        { item = 'resourceSpring', count = { 1, 4 } },
        { item = 'resourceDuctTape', count = { 1, 3 } },
        { item = 'resourceOil', count = { 1, 4 } },
        { item = 'resourceRepairKit', count = 1, prob = 0.3 },
        { item = 'resourceHeadlight', count = 1, prob = 0.3 },
        { item = 'resourceRadiator', count = 1, prob = 0.2 },
    },
}

LootSystem.caches.orpCachePolice = {
    job = 'police',
    size = { 6, 4 }, count = { 2, 4 },
    sound_open = 'UseActions/open_locker', sound_close = 'UseActions/close_locker',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'orpGroupEvidence' },
        { group = 'groupQuestAmmo', prob = 0.5 },
        { group = 'groupWeaponsAllScaled', prob = 0.15 },
    },
}

LootSystem.caches.orpCacheMedical = {
    job = 'ems',
    size = { 6, 4 }, count = { 2, 3 },
    sound_open = 'UseActions/medicalsupplies_med_open', sound_close = 'medicalsupplies_med_close',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'orpGroupFieldMedic' },
        { group = 'survivalMedical' },
        { group = 'groupQuestMedical', prob = 0.3 },
    },
}

LootSystem.caches.orpCacheMechanic = {
    job = 'mechanic',
    size = { 6, 4 }, count = { 2, 4 },
    sound_open = 'UseActions/open_toolbox', sound_close = 'UseActions/close_toolbox',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'orpGroupWorkshopParts' },
        { group = 'vehiclePartsTiered', prob = 0.5 },
        { group = 'toolParts', prob = 0.5 },
        { group = 'groupToolsTiered', prob = 0.2 },
    },
}

LootSystem.caches.orpCacheFarmer = {
    job = 'farmer',
    size = { 6, 4 }, count = { 2, 3 },
    sound_open = 'UseActions/crate_wood_open', sound_close = 'UseActions/crate_wood_close',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'seeds', count = { 1, 2 } },
        { group = 'cannedfood' },
    },
}
