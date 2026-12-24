LootSystem = LootSystem or {}
LootSystem.categories = {
    { id = 'kitchen', label = 'Kitchen', what = 'cupboards, fridges, ovens, microwaves, grills, sinks' },
    { id = 'trash', label = 'Trash', what = 'bins, dumpsters, junk, boxes' },
    { id = 'home', label = 'Home', what = 'bedrooms, bathrooms, clothes, luggage' },
    { id = 'office', label = 'Office', what = 'desks, files, books, mail, lockers' },
    { id = 'workshop', label = 'Workshop', what = 'garages, tool boxes, fuel, broken work stations' },
    { id = 'vehicles', label = 'Vehicles', what = 'wrecked cars and trucks' },
    { id = 'shops', label = 'Shops', what = 'store shelves, crates and registers' },
    { id = 'supplies', label = 'Supply piles', what = 'piles of food, drinks, medicine, chemicals and ammo' },
    { id = 'medical', label = 'Medical', what = 'hospital and morgue' },
    { id = 'military', label = 'Military and police', what = 'footlockers, army goods, weapon bags' },
    { id = 'valuables', label = 'Valuables', what = 'safes, ATMs, stashes and chests' },
    { id = 'outdoors', label = 'Outdoors', what = 'nests, tents, backpacks, graves' },
}
LootSystem.containers = LootSystem.containers or {}

LootSystem.containers.orpKitchenCupboard = {
    category = 'kitchen', lists = { 'cupboard' },
    count = 1,
    size = { 6, 3 },
    sound_open = 'UseActions/open_cupboard',
    sound_close = 'UseActions/close_cupboard',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupCupboard' },
    },
}

LootSystem.containers.orpKitchenRefrigeratorRetro = {
    category = 'kitchen', lists = { 'refrigerator_retro' },
    count = 1,
    size = { 6, 4 },
    sound_open = 'UseActions/fridgeretro_open',
    sound_close = 'UseActions/fridgeretro_close',
    destroy_on_close = 'empty',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupRefrigerator' },
    },
}

LootSystem.containers.orpKitchenRefrigeratorRetroNoPop = {
    category = 'kitchen', lists = { 'refrigerator_retroNOPOP' },
    count = 0,
    size = { 6, 4 },
    sound_open = 'UseActions/fridgeretro_open',
    sound_close = 'UseActions/fridgeretro_close',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { item = 'cobweb' },
    },
}

LootSystem.containers.orpKitchenRefrigeratorSteel = {
    category = 'kitchen', lists = { 'refrigerator_steel' },
    count = 1,
    size = { 6, 4 },
    sound_open = 'UseActions/fridgesteel_open',
    sound_close = 'UseActions/fridgesteel_close',
    destroy_on_close = 'empty',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupRefrigerator' },
    },
}

LootSystem.containers.orpKitchenRefrigeratorSteelNoPop = {
    category = 'kitchen', lists = { 'refrigerator_steelNOPOP' },
    count = 0,
    size = { 6, 4 },
    sound_open = 'UseActions/fridgesteel_open',
    sound_close = 'UseActions/fridgesteel_close',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { item = 'cobweb' },
    },
}

LootSystem.containers.orpKitchenOven = {
    category = 'kitchen', lists = { 'oven' },
    count = 1,
    size = { 6, 2 },
    sound_open = 'UseActions/open_mailbox',
    sound_close = 'UseActions/close_mailbox',
    destroy_on_close = 'empty',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupOven' },
    },
}

LootSystem.containers.orpKitchenOvenNoPop = {
    category = 'kitchen', lists = { 'ovenNOPOP' },
    count = 0,
    size = { 6, 2 },
    sound_open = 'UseActions/open_mailbox',
    sound_close = 'UseActions/close_mailbox',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { item = 'cobweb' },
    },
}

LootSystem.containers.orpKitchenMicrowave = {
    category = 'kitchen', lists = { 'microwave' },
    count = 1,
    size = { 6, 2 },
    sound_open = 'UseActions/open_cooler',
    sound_close = 'UseActions/close_cooler',
    destroy_on_close = 'empty',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupMicrowave' },
    },
}

LootSystem.containers.orpKitchenMicrowaveNoPop = {
    category = 'kitchen', lists = { 'microwaveNOPOP' },
    count = 0,
    size = { 6, 2 },
    sound_open = 'UseActions/open_cooler',
    sound_close = 'UseActions/close_cooler',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { item = 'cobweb' },
    },
}

LootSystem.containers.orpKitchenDishwasher = {
    category = 'kitchen', lists = { 'dishwasher' },
    count = 1,
    size = { 6, 4 },
    sound_open = 'UseActions/open_fridge',
    sound_close = 'UseActions/close_fridge',
    destroy_on_close = 'empty',
    loot_quality_template = 'qualPlus1Template',
    items = {
        { group = 'groupDishwasherJunk' },
    },
}

LootSystem.containers.orpKitchenDishwasherNoPop = {
    category = 'kitchen', lists = { 'dishwasherNOPOP' },
    count = 0,
    size = { 6, 4 },
    sound_open = 'UseActions/open_fridge',
    sound_close = 'UseActions/close_fridge',
    loot_quality_template = 'qualPlus1Template',
    items = {
        { item = 'cobweb' },
    },
}

LootSystem.containers.orpKitchenSinks = {
    category = 'kitchen', lists = { 'sinks' },
    count = 1,
    size = { 6, 2 },
    sound_open = 'UseActions/open_cupboard',
    sound_close = 'UseActions/close_cupboard',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupSinks' },
    },
}

LootSystem.containers.orpKitchenCharcoalGrill = {
    category = 'kitchen', lists = { 'charcoalGrill', 'gasGrill' },
    count = 1,
    size = { 6, 2 },
    sound_open = 'UseActions/open_file_cabinet',
    sound_close = 'UseActions/close_file_cabinet',
    destroy_on_close = 'empty',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupGrills' },
    },
}

LootSystem.containers.orpKitchenCoffeeMaker = {
    category = 'kitchen', lists = { 'coffeeMaker' },
    count = 1,
    size = { 6, 1 },
    sound_open = 'UseActions/open_cooler',
    sound_close = 'UseActions/close_cooler',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupCoffeeMaker' },
    },
}

LootSystem.containers.orpKitchenSodaFountain = {
    category = 'kitchen', lists = { 'sodaFountain' },
    count = 1,
    size = { 6, 1 },
    sound_open = 'UseActions/open_cooler',
    sound_close = 'UseActions/close_cooler',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupSodaFountain' },
    },
}

LootSystem.containers.orpKitchenWaterCooler = {
    category = 'kitchen', lists = { 'waterCooler' },
    count = 1,
    size = { 6, 2 },
    sound_open = 'UseActions/open_cooler',
    sound_close = 'UseActions/close_cooler',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupWaterCooler' },
    },
}

LootSystem.containers.orpTrashGarbage = {
    category = 'trash', lists = { 'garbage' },
    count = 1,
    size = { 6, 2 },
    sound_open = 'UseActions/open_trashcan',
    sound_close = 'UseActions/close_trashcan',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupGarbage' },
    },
}

LootSystem.containers.orpTrashRollingTrashBin = {
    category = 'trash', lists = { 'rollingTrashBin' },
    count = 1,
    size = { 6, 2 },
    sound_open = 'rollingtrashbin_open',
    sound_close = 'rollingtrashbin_close',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupGarbage' },
    },
}

LootSystem.containers.orpTrashFastFoodTrash = {
    category = 'trash', lists = { 'fastFoodTrash' },
    count = 1,
    size = { 6, 2 },
    sound_open = 'rollingtrashbin_open',
    sound_close = 'rollingtrashbin_close',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupFastFoodGarbage' },
    },
}

LootSystem.containers.orpTrashDumpster = {
    category = 'trash', lists = { 'dumpster' },
    count = 1,
    size = { 8, 4 },
    sound_open = 'UseActions/open_dumpster',
    sound_close = 'UseActions/close_dumpster',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupDumpster' },
    },
}

LootSystem.containers.orpTrashTrashShelves = {
    category = 'trash', lists = { 'trashShelves', 'junk' },
    count = 1,
    size = { 6, 2 },
    sound_open = 'UseActions/open_garbage',
    sound_close = 'UseActions/close_garbage',
    destroy_on_close = 'empty',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupJunk' },
    },
}

LootSystem.containers.orpTrashJunkNoPop = {
    category = 'trash', lists = { 'junkNOPOP' },
    count = 1,
    size = { 6, 2 },
    sound_open = 'UseActions/open_garbage',
    sound_close = 'UseActions/close_garbage',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupJunk' },
    },
}

LootSystem.containers.orpTrashCardboardBox = {
    category = 'trash', lists = { 'cardboardBox' },
    count = 1,
    size = { 6, 3 },
    sound_open = 'UseActions/open_cardboard',
    sound_close = 'UseActions/close_cardboard',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupCardboardBox' },
    },
}

LootSystem.containers.orpTrashPigTrough = {
    category = 'trash', lists = { 'pigTrough' },
    count = 1,
    size = { 6, 2 },
    sound_open = 'UseActions/open_trashcan',
    sound_close = 'UseActions/close_trashcan',
    destroy_on_close = 'empty',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupPigTrough' },
    },
}

LootSystem.containers.orpHomeNightstand = {
    category = 'home', lists = { 'nightstand' },
    count = 1,
    size = { 6, 2 },
    sound_open = 'UseActions/open_drawer',
    sound_close = 'UseActions/close_drawer',
    destroy_on_close = 'empty',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupNightstand' },
    },
}

LootSystem.containers.orpHomeNightstandNoPop = {
    category = 'home', lists = { 'nightstandNOPOP' },
    count = 0,
    size = { 6, 2 },
    sound_open = 'UseActions/open_drawer',
    sound_close = 'UseActions/close_drawer',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { item = 'cobweb' },
    },
}

LootSystem.containers.orpHomeCloset = {
    category = 'home', lists = { 'closet' },
    count = 1,
    size = { 6, 2 },
    sound_open = 'UseActions/open_garbage',
    sound_close = 'UseActions/close_garbage',
    destroy_on_close = 'empty',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupCloset' },
    },
}

LootSystem.containers.orpHomeLaundry = {
    category = 'home', lists = { 'laundry' },
    count = 1,
    size = { 6, 4 },
    sound_open = 'UseActions/open_fridge',
    sound_close = 'UseActions/close_fridge',
    destroy_on_close = 'empty',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupLaundry' },
    },
}

LootSystem.containers.orpHomeLaundryNoPop = {
    category = 'home', lists = { 'laundryNOPOP' },
    count = 0,
    size = { 6, 4 },
    sound_open = 'UseActions/open_fridge',
    sound_close = 'UseActions/close_fridge',
    loot_quality_template = 'qualPlus1Template',
    items = {
        { item = 'cobweb' },
    },
}

LootSystem.containers.orpHomeLaundryBasket = {
    category = 'home', lists = { 'laundryBasket' },
    count = 1,
    size = { 6, 2 },
    sound_open = 'UseActions/open_garbage',
    sound_close = 'UseActions/close_garbage',
    destroy_on_close = 'empty',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupLaundry' },
    },
}

LootSystem.containers.orpHomeClothesRacks = {
    category = 'home', lists = { 'clothesRacks' },
    count = 1,
    size = { 7, 2 },
    sound_open = 'open_clothes_rack',
    sound_close = 'close_clothes_rack',
    destroy_on_close = 'empty',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupArmorParts' },
    },
}

LootSystem.containers.orpHomeClothesShelves = {
    category = 'home', lists = { 'clothesShelves' },
    count = 1,
    size = { 7, 2 },
    sound_open = 'UseActions/open_garbage',
    sound_close = 'UseActions/close_garbage',
    destroy_on_close = 'empty',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupArmorParts' },
    },
}

LootSystem.containers.orpHomeShoes = {
    category = 'home', lists = { 'shoes' },
    count = 1,
    size = { 6, 2 },
    sound_open = 'UseActions/open_garbage',
    sound_close = 'silencefiller',
    destroy_on_close = 'empty',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupArmorParts' },
    },
}

LootSystem.containers.orpHomeLuggage = {
    category = 'home', lists = { 'luggage' },
    count = 1,
    size = { 6, 2 },
    sound_open = 'UseActions/open_suitcase',
    sound_close = 'UseActions/close_suitcase',
    destroy_on_close = 'empty',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupLuggage' },
    },
}

LootSystem.containers.orpHomePurse = {
    category = 'home', lists = { 'purse' },
    count = 1,
    size = { 6, 2 },
    sound_open = 'UseActions/open_backpack',
    sound_close = 'UseActions/close_backpack',
    open_time = 1.5,
    destroy_on_close = 'empty',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupPurse' },
    },
}

LootSystem.containers.orpHomeBathtub = {
    category = 'home', lists = { 'bathtub' },
    count = 1,
    size = { 6, 3 },
    sound_open = 'UseActions/open_corpse',
    sound_close = 'UseActions/close_corpse',
    destroy_on_close = 'empty',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupBathtub' },
    },
}

LootSystem.containers.orpHomeToilet = {
    category = 'home', lists = { 'toilet' },
    count = 1,
    size = { 6, 1 },
    sound_open = 'UseActions/open_toilet',
    sound_close = 'UseActions/close_toilet',
    loot_quality_template = 'qualQ1Template',
    items = {
        { group = 'groupToilet' },
    },
}

LootSystem.containers.orpHomeMedicineCabinet = {
    category = 'home', lists = { 'medicineCabinet' },
    count = 1,
    size = { 6, 2 },
    sound_open = 'UseActions/open_medicine_cabinet',
    sound_close = 'UseActions/close_medicine_cabinet',
    destroy_on_close = 'empty',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupMedicineCabinet' },
    },
}

LootSystem.containers.orpHomeCooler = {
    category = 'home', lists = { 'cooler' },
    count = 1,
    size = { 6, 2 },
    sound_open = 'UseActions/open_cooler',
    sound_close = 'UseActions/close_cooler',
    destroy_on_close = 'empty',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupCooler' },
    },
}

LootSystem.containers.orpOfficeMetalDesk = {
    category = 'office', lists = { 'metalDesk' },
    count = 1,
    size = { 6, 2 },
    sound_open = 'UseActions/open_file_cabinet',
    sound_close = 'UseActions/close_file_cabinet',
    destroy_on_close = 'empty',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupDesks' },
    },
}

LootSystem.containers.orpOfficeMetalDeskNoPop = {
    category = 'office', lists = { 'metalDeskNOPOP' },
    count = 0,
    size = { 6, 2 },
    sound_open = 'UseActions/open_file_cabinet',
    sound_close = 'UseActions/close_file_cabinet',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { item = 'cobweb' },
    },
}

LootSystem.containers.orpOfficeWoodenDesk = {
    category = 'office', lists = { 'woodenDesk' },
    count = 1,
    size = { 6, 2 },
    sound_open = 'UseActions/open_drawer',
    sound_close = 'UseActions/close_drawer',
    destroy_on_close = 'empty',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupDesks' },
    },
}

LootSystem.containers.orpOfficeWoodenDeskNoPop = {
    category = 'office', lists = { 'woodenDeskNOPOP' },
    count = 0,
    size = { 6, 2 },
    sound_open = 'UseActions/open_drawer',
    sound_close = 'UseActions/close_drawer',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { item = 'cobweb' },
    },
}

LootSystem.containers.orpOfficeFileCabinet = {
    category = 'office', lists = { 'fileCabinet' },
    count = 1,
    size = { 6, 2 },
    sound_open = 'UseActions/open_file_cabinet',
    sound_close = 'UseActions/close_file_cabinet',
    destroy_on_close = 'empty',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupFileCabinet' },
    },
}

LootSystem.containers.orpOfficeBookcase = {
    category = 'office', lists = { 'bookcase' },
    count = 1,
    size = { 6, 2 },
    sound_open = 'UseActions/open_drawer',
    sound_close = 'UseActions/close_drawer',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupBookcase' },
    },
}

LootSystem.containers.orpOfficeBookPile = {
    category = 'office', lists = { 'bookPile' },
    count = 1,
    size = { 6, 2 },
    sound_open = 'UseActions/open_garbage',
    sound_close = 'silencefiller',
    destroy_on_close = 'empty',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupBookPile' },
    },
}

LootSystem.containers.orpOfficeSingleBooks = {
    category = 'office', lists = { 'singleBooks' },
    count = 1,
    size = { 6, 2 },
    sound_open = 'UseActions/open_garbage',
    sound_close = 'silencefiller',
    destroy_on_close = 'empty',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupSingleBooks' },
    },
}

LootSystem.containers.orpOfficeMailbox = {
    category = 'office', lists = { 'mailbox', 'PObox' },
    count = 1,
    size = { 6, 2 },
    sound_open = 'UseActions/open_mailbox',
    sound_close = 'UseActions/close_mailbox',
    destroy_on_close = 'empty',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupMailbox' },
    },
}

LootSystem.containers.orpOfficeMailboxNoPop = {
    category = 'office', lists = { 'mailboxNoPop' },
    count = 1,
    size = { 6, 2 },
    sound_open = 'UseActions/open_mailbox',
    sound_close = 'UseActions/close_mailbox',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupMailbox' },
    },
}

LootSystem.containers.orpOfficeLockers = {
    category = 'office', lists = { 'lockers' },
    count = 1,
    size = { 6, 2 },
    sound_open = 'UseActions/open_locker',
    sound_close = 'UseActions/close_locker',
    destroy_on_close = 'empty',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupLocker' },
    },
}

LootSystem.containers.orpOfficeLockersNoPop = {
    category = 'office', lists = { 'lockersNOPOP' },
    count = 0,
    size = { 6, 2 },
    sound_open = 'UseActions/open_locker',
    sound_close = 'UseActions/close_locker',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { item = 'cobweb' },
    },
}

LootSystem.containers.orpWorkshopGarage = {
    category = 'workshop', lists = { 'garage' },
    count = 1,
    size = { 6, 3 },
    sound_open = 'UseActions/open_cardboard',
    sound_close = 'UseActions/close_cardboard',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupGarage' },
    },
}

LootSystem.containers.orpWorkshopToolBox = {
    category = 'workshop', lists = { 'toolBox' },
    count = 1,
    size = { 6, 2 },
    sound_open = 'UseActions/open_toolbox',
    sound_close = 'UseActions/close_toolbox',
    destroy_on_close = 'empty',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupToolbox' },
    },
}

LootSystem.containers.orpWorkshopRollingToolBox = {
    category = 'workshop', lists = { 'rollingToolBox' },
    count = 1,
    size = { 6, 2 },
    sound_open = 'UseActions/open_toolchest',
    sound_close = 'UseActions/close_toolchest',
    destroy_on_close = 'empty',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupRollingToolbox' },
    },
}

LootSystem.containers.orpWorkshopUtilityCart = {
    category = 'workshop', lists = { 'utilityCart' },
    count = 1,
    size = { 6, 2 },
    sound_open = 'UseActions/open_garbage',
    sound_close = 'UseActions/close_garbage',
    destroy_on_close = 'empty',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupUtilityCart' },
    },
}

LootSystem.containers.orpWorkshopConstructionCrate = {
    category = 'workshop', lists = { 'constructionCrate' },
    count = 1,
    size = { 6, 4 },
    sound_open = 'UseActions/open_cardboard',
    sound_close = 'UseActions/close_cardboard',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupConstructionCrate' },
    },
}

LootSystem.containers.orpWorkshopGasBarrel = {
    category = 'workshop', lists = { 'gasBarrel' },
    count = 1,
    size = { 6, 3 },
    sound_open = 'UseActions/open_trashcan',
    sound_close = 'UseActions/close_trashcan',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { item = 'ammoGasCan', count = { 10, 50 } },
    },
}

LootSystem.containers.orpWorkshopGasBarrelLarge = {
    category = 'workshop', lists = { 'gasBarrelLarge' },
    count = 1,
    size = { 6, 3 },
    sound_open = 'UseActions/open_trashcan',
    sound_close = 'UseActions/close_trashcan',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { item = 'ammoGasCan', count = { 50, 100 } },
    },
}

LootSystem.containers.orpWorkshopGasPump = {
    category = 'workshop', lists = { 'gasPump' },
    count = 1,
    size = { 8, 4 },
    sound_open = 'UseActions/open_chest',
    sound_close = 'UseActions/close_chest',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { item = 'ammoGasCan', count = { 10, 50 } },
    },
}

LootSystem.containers.orpWorkshopCollapsedWorkbench = {
    category = 'workshop', lists = { 'collapsedWorkbench' },
    count = 1,
    size = { 7, 4 },
    sound_open = 'open_workbench',
    sound_close = 'close_workbench',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupWorkbenchLoot' },
    },
}

LootSystem.containers.orpWorkshopCollapsedForge = {
    category = 'workshop', lists = { 'collapsedForge' },
    count = 1,
    size = { 7, 4 },
    sound_open = 'forge_open',
    sound_close = 'forge_close',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupForge' },
    },
}

LootSystem.containers.orpWorkshopCollapsedCementMixer = {
    category = 'workshop', lists = { 'collapsedCementMixer' },
    count = 1,
    size = { 7, 4 },
    sound_open = 'cement_mixer_open',
    sound_close = 'cement_mixer_close',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupCementMixerLoot' },
    },
}

LootSystem.containers.orpWorkshopCollapsedChemistryStation = {
    category = 'workshop', lists = { 'collapsedChemistryStation' },
    count = 1,
    size = { 7, 4 },
    sound_open = 'chem_station_open',
    sound_close = 'chem_station_close',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupChemistryStationLoot' },
    },
}

LootSystem.containers.orpWorkshopCollapsedDewCollector = {
    category = 'workshop', lists = { 'collapsedDewCollector' },
    count = 1,
    size = { 7, 4 },
    sound_open = 'collector_open',
    sound_close = 'collector_close',
    destroy_on_close = 'empty',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupDewCollector' },
    },
}

LootSystem.containers.orpWorkshopCollapsedBatteryBank = {
    category = 'workshop', lists = { 'collapsedBatteryBank' },
    count = 1,
    size = { 6, 1 },
    sound_open = 'open_vending',
    sound_close = 'close_vending',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupBattBank' },
    },
}

LootSystem.containers.orpWorkshopCollapsedGeneratorBank = {
    category = 'workshop', lists = { 'collapsedGeneratorBank' },
    count = 1,
    size = { 6, 1 },
    sound_open = 'open_vending',
    sound_close = 'close_vending',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupGenBank' },
    },
}

LootSystem.containers.orpVehiclesCars = {
    category = 'vehicles', lists = { 'cars' },
    count = 1,
    size = { 7, 4 },
    sound_open = 'UseActions/open_vehicle',
    sound_close = 'UseActions/close_vehicle',
    open_time = 4,
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupCars' },
    },
}

LootSystem.containers.orpVehiclesFarmTruck = {
    category = 'vehicles', lists = { 'farmTruck' },
    count = 1,
    size = { 7, 4 },
    sound_open = 'UseActions/open_vehicle',
    sound_close = 'UseActions/close_vehicle',
    open_time = 4,
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupFarmTruck' },
    },
}

LootSystem.containers.orpVehiclesArmyTruck = {
    category = 'vehicles', lists = { 'armyTruck' },
    count = 1,
    size = { 7, 4 },
    sound_open = 'UseActions/open_vehicle',
    sound_close = 'UseActions/close_vehicle',
    open_time = 4,
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupArmyTruck' },
    },
}

LootSystem.containers.orpVehiclesFireTruck = {
    category = 'vehicles', lists = { 'fireTruck' },
    count = 1,
    size = { 7, 4 },
    sound_open = 'UseActions/open_vehicle',
    sound_close = 'UseActions/close_vehicle',
    open_time = 4,
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupFireTruck' },
    },
}

LootSystem.containers.orpVehiclesAmbulance = {
    category = 'vehicles', lists = { 'ambulance' },
    count = 1,
    size = { 7, 4 },
    sound_open = 'UseActions/open_vehicle',
    sound_close = 'UseActions/close_vehicle',
    open_time = 4,
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupAmbulance' },
    },
}

LootSystem.containers.orpVehiclesPoliceCars = {
    category = 'vehicles', lists = { 'policeCars' },
    count = 1,
    size = { 7, 4 },
    sound_open = 'UseActions/open_vehicle',
    sound_close = 'UseActions/close_vehicle',
    open_time = 4,
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupPoliceCar' },
    },
}

LootSystem.containers.orpVehiclesPoliceCarsBonus = {
    category = 'vehicles', lists = { 'policeCarsBonus' },
    count = 1,
    size = { 7, 4 },
    sound_open = 'UseActions/open_vehicle',
    sound_close = 'UseActions/close_vehicle',
    open_time = 4,
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupPoliceCarBonus' },
    },
}

LootSystem.containers.orpVehiclesMopowerTruck = {
    category = 'vehicles', lists = { 'mopowerTruck' },
    count = 1,
    size = { 6, 4 },
    sound_open = 'UseActions/open_vehicle',
    sound_close = 'UseActions/close_vehicle',
    open_time = 4,
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupMoPower' },
    },
}

LootSystem.containers.orpVehiclesWorkingStiffsTruck = {
    category = 'vehicles', lists = { 'workingStiffsTruck' },
    count = 1,
    size = { 7, 4 },
    sound_open = 'UseActions/open_vehicle',
    sound_close = 'UseActions/close_vehicle',
    open_time = 4,
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupWorkingStiffsCrate' },
    },
}

LootSystem.containers.orpShopsShamwayShelves = {
    category = 'shops', lists = { 'shamwayShelves' },
    count = 1,
    size = { 6, 2 },
    sound_open = 'UseActions/open_garbage',
    sound_close = 'silencefiller',
    destroy_on_close = 'empty',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupShamwayShelves' },
    },
}

LootSystem.containers.orpShopsShamwayProduce = {
    category = 'shops', lists = { 'shamwayProduce' },
    count = 1,
    size = { 6, 2 },
    sound_open = 'UseActions/open_shopping_basket',
    sound_close = 'UseActions/close_shopping_basket',
    destroy_on_close = 'empty',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupShamwayProduce' },
    },
}

LootSystem.containers.orpShopsShamwayDrinks = {
    category = 'shops', lists = { 'shamwayDrinks' },
    count = 1,
    size = { 6, 3 },
    sound_open = 'coolerbev_open',
    sound_close = 'coolerbev_close',
    destroy_on_close = 'empty',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupShamwayCooler' },
    },
}

LootSystem.containers.orpShopsShamwayFreezer = {
    category = 'shops', lists = { 'shamwayFreezer' },
    count = 1,
    size = { 6, 3 },
    sound_open = 'coolerbev_open',
    sound_close = 'coolerbev_close',
    destroy_on_close = 'empty',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupShamwayFreezer' },
    },
}

LootSystem.containers.orpShopsShamwayCrate = {
    category = 'shops', lists = { 'shamwayCrate' },
    count = 1,
    size = { 6, 4 },
    sound_open = 'UseActions/open_cardboard',
    sound_close = 'UseActions/close_cardboard',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupShamwayCrate' },
    },
}

LootSystem.containers.orpShopsShoppingCart = {
    category = 'shops', lists = { 'shoppingCart' },
    count = 1,
    size = { 6, 2 },
    sound_open = 'UseActions/open_shopping_cart',
    sound_close = 'UseActions/close_shopping_cart',
    destroy_on_close = 'empty',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupShoppingCart' },
    },
}

LootSystem.containers.orpShopsShoppingBasket = {
    category = 'shops', lists = { 'shoppingBasket' },
    count = 1,
    size = { 6, 2 },
    sound_open = 'UseActions/open_shopping_basket',
    sound_close = 'UseActions/close_shopping_basket',
    destroy_on_close = 'empty',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupShoppingCart' },
    },
}

LootSystem.containers.orpShopsCashRegister = {
    category = 'shops', lists = { 'cashRegister' },
    count = 1,
    size = { 6, 1 },
    sound_open = 'UseActions/open_cash_register',
    sound_close = 'UseActions/close_cash_register',
    destroy_on_close = 'empty',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { item = 'oldCash', count = { 5, 60 }, loot_prob_template = 'low' },
        { item = 'casinoCoin', count = { 1, 60 } },
    },
}

LootSystem.containers.orpShopsPopnpillsShelves = {
    category = 'shops', lists = { 'popnpillsShelves' },
    size = { 6, 2 },
    sound_open = 'UseActions/open_pill_case',
    sound_close = 'UseActions/close_pill_case',
    destroy_on_close = 'empty',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupPopnpillsShelves' },
    },
}

LootSystem.containers.orpShopsPopnpillsCrate = {
    category = 'shops', lists = { 'popnpillsCrate' },
    count = 1,
    size = { 6, 4 },
    sound_open = 'UseActions/open_pill_case',
    sound_close = 'UseActions/close_pill_case',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupPopNPillsCrate' },
    },
}

LootSystem.containers.orpShopsCrackabookShelves = {
    category = 'shops', lists = { 'crackabookShelves' },
    count = 1,
    size = { 6, 2 },
    sound_open = 'UseActions/open_garbage',
    sound_close = 'clothdestroy',
    destroy_on_close = 'empty',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupCrackabookShelves' },
    },
}

LootSystem.containers.orpShopsCrackabookCrate = {
    category = 'shops', lists = { 'crackabookCrate' },
    count = 1,
    size = { 6, 4 },
    sound_open = 'UseActions/open_cardboard',
    sound_close = 'UseActions/close_cardboard',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupCrackabookCrate' },
    },
}

LootSystem.containers.orpShopsMopowerShelves = {
    category = 'shops', lists = { 'mopowerShelves' },
    count = 1,
    size = { 6, 2 },
    sound_open = 'UseActions/open_garbage',
    sound_close = 'silencefiller',
    destroy_on_close = 'empty',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupMoPowerShelves' },
    },
}

LootSystem.containers.orpShopsMopowerCrate = {
    category = 'shops', lists = { 'mopowerCrate' },
    count = 1,
    size = { 6, 4 },
    sound_open = 'UseActions/open_cardboard',
    sound_close = 'UseActions/close_cardboard',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupMoPower' },
    },
}

LootSystem.containers.orpShopsSavageCountryCrate = {
    category = 'shops', lists = { 'savageCountryCrate' },
    count = 1,
    size = { 6, 4 },
    sound_open = 'UseActions/open_cardboard',
    sound_close = 'UseActions/close_cardboard',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupSavageCountryCrate' },
    },
}

LootSystem.containers.orpShopsShotgunMessiahCrate = {
    category = 'shops', lists = { 'shotgunMessiahCrate' },
    count = 1,
    size = { 6, 4 },
    sound_open = 'UseActions/open_cardboard',
    sound_close = 'UseActions/close_cardboard',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupShotgunMessiahCrate' },
    },
}

LootSystem.containers.orpShopsPassngasCrate = {
    category = 'shops', lists = { 'passngasCrate' },
    count = 1,
    size = { 6, 4 },
    sound_open = 'UseActions/open_cardboard',
    sound_close = 'UseActions/close_cardboard',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupPassNGas' },
    },
}

LootSystem.containers.orpShopsWorkingStiffsCrate = {
    category = 'shops', lists = { 'workingStiffsCrate' },
    count = 1,
    size = { 6, 4 },
    sound_open = 'UseActions/open_cardboard',
    sound_close = 'UseActions/close_cardboard',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupWorkingStiffsCrate' },
    },
}

LootSystem.containers.orpShopsAmmoDisplay = {
    category = 'shops', lists = { 'ammoDisplay' },
    count = 1,
    size = { 6, 2 },
    sound_open = 'UseActions/open_garbage',
    sound_close = 'silencefiller',
    destroy_on_close = 'empty',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupAmmoRackDisplay' },
    },
}

LootSystem.containers.orpShopsArmorRack = {
    category = 'shops', lists = { 'armorRack' },
    count = 1,
    size = { 6, 2 },
    sound_open = 'UseActions/open_garbage',
    sound_close = 'silencefiller',
    destroy_on_close = 'empty',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupArmorScaled' },
    },
}

LootSystem.containers.orpShopsGunRack = {
    category = 'shops', lists = { 'gunRack' },
    count = 1,
    size = { 6, 2 },
    sound_open = 'UseActions/open_garbage',
    sound_close = 'silencefiller',
    destroy_on_close = 'empty',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupGunRack' },
    },
}

LootSystem.containers.orpShopsBeerCooler = {
    category = 'shops', lists = { 'beerCooler' },
    count = 1,
    size = { 6, 3 },
    sound_open = 'UseActions/coolermini_open',
    sound_close = 'UseActions/coolermini_close',
    destroy_on_close = 'empty',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupBeerCooler' },
    },
}

LootSystem.containers.orpShopsWineBarrel = {
    category = 'shops', lists = { 'wineBarrel' },
    count = 1,
    size = { 8, 6 },
    sound_open = 'UseActions/open_cooler',
    sound_close = 'UseActions/close_chest',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { item = 'drinkJarRiverWater', count = 1 },
    },
}

LootSystem.containers.orpSuppliesFoodPileSmall = {
    category = 'supplies', lists = { 'foodPileSmall' },
    size = { 6, 1 },
    sound_open = 'UseActions/food_pile_sm_open',
    sound_close = 'food_pile_sm_close',
    destroy_on_close = 'empty',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupFoodPileSmall' },
    },
}

LootSystem.containers.orpSuppliesFoodPileMed = {
    category = 'supplies', lists = { 'foodPileMed' },
    size = { 6, 2 },
    sound_open = 'UseActions/food_pile_med_open',
    sound_close = 'food_pile_med_close',
    destroy_on_close = 'empty',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupFoodPileMed' },
    },
}

LootSystem.containers.orpSuppliesFoodPileLarge = {
    category = 'supplies', lists = { 'foodPileLarge' },
    size = { 6, 3 },
    sound_open = 'UseActions/food_pile_lrg_open',
    sound_close = 'food_pile_lrg_close',
    destroy_on_close = 'empty',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupFoodPileLarge' },
    },
}

LootSystem.containers.orpSuppliesLiquorPileSmall = {
    category = 'supplies', lists = { 'liquorPileSmall' },
    size = { 6, 1 },
    sound_open = 'UseActions/open_garbage',
    sound_close = 'UseActions/close_garbage',
    destroy_on_close = 'empty',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupLiquorPileSmall' },
    },
}

LootSystem.containers.orpSuppliesLiquorPileMed = {
    category = 'supplies', lists = { 'liquorPileMed' },
    size = { 6, 2 },
    sound_open = 'UseActions/open_garbage',
    sound_close = 'UseActions/close_garbage',
    destroy_on_close = 'empty',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupLiquorPileMed' },
    },
}

LootSystem.containers.orpSuppliesLiquorPileLarge = {
    category = 'supplies', lists = { 'liquorPileLarge' },
    size = { 6, 3 },
    sound_open = 'UseActions/open_garbage',
    sound_close = 'UseActions/close_garbage',
    destroy_on_close = 'empty',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupLiquorPileLarge' },
    },
}

LootSystem.containers.orpSuppliesMedicalPileSmall = {
    category = 'supplies', lists = { 'medicalPileSmall' },
    size = { 6, 1 },
    sound_open = 'UseActions/medicalsupplies_sm_open',
    sound_close = 'medicalsupplies_sm_close',
    destroy_on_close = 'empty',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupMedicalPileSmall' },
    },
}

LootSystem.containers.orpSuppliesMedicalPileMedium = {
    category = 'supplies', lists = { 'medicalPileMedium' },
    size = { 6, 2 },
    sound_open = 'UseActions/medicalsupplies_med_open',
    sound_close = 'medicalsupplies_med_close',
    destroy_on_close = 'empty',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupMedicalPileMed' },
    },
}

LootSystem.containers.orpSuppliesChemPileSmall = {
    category = 'supplies', lists = { 'chemPileSmall' },
    size = { 6, 1 },
    sound_open = 'UseActions/open_garbage',
    sound_close = 'silencefiller',
    destroy_on_close = 'empty',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupChemPileSmall' },
    },
}

LootSystem.containers.orpSuppliesChemPileMed = {
    category = 'supplies', lists = { 'chemPileMed' },
    size = { 6, 1 },
    sound_open = 'UseActions/open_garbage',
    sound_close = 'silencefiller',
    destroy_on_close = 'empty',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupChemPileMed' },
    },
}

LootSystem.containers.orpSuppliesChemPileLarge = {
    category = 'supplies', lists = { 'chemPileLarge' },
    size = { 6, 1 },
    sound_open = 'UseActions/open_garbage',
    sound_close = 'silencefiller',
    destroy_on_close = 'empty',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupChemPileLarge' },
    },
}

LootSystem.containers.orpSuppliesAmmoPileSmall = {
    category = 'supplies', lists = { 'ammoPileSmall' },
    size = { 6, 1 },
    sound_open = 'UseActions/ammo_pile_sm_open',
    sound_close = 'ammo_pile_sm_close',
    destroy_on_close = 'empty',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupAmmoPileSmall' },
    },
}

LootSystem.containers.orpSuppliesAmmoPileMed = {
    category = 'supplies', lists = { 'ammoPileMed' },
    size = { 6, 2 },
    sound_open = 'UseActions/ammo_pile_med_open',
    sound_close = 'ammo_pile_med_close',
    destroy_on_close = 'empty',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupAmmoPileMed' },
    },
}

LootSystem.containers.orpSuppliesAmmoPileLarge = {
    category = 'supplies', lists = { 'ammoPileLarge' },
    size = { 6, 2 },
    sound_open = 'UseActions/ammo_pile_lrg_open',
    sound_close = 'ammo_pile_lrg_close',
    destroy_on_close = 'empty',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupAmmoPileLarge' },
    },
}

LootSystem.containers.orpMedicalCoolerMedical = {
    category = 'medical', lists = { 'coolerMedical' },
    count = 1,
    size = { 6, 2 },
    sound_open = 'UseActions/open_cooler',
    sound_close = 'UseActions/close_cooler',
    destroy_on_close = 'empty',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupCoolerMedical' },
    },
}

LootSystem.containers.orpMedicalMedicalPillCase = {
    category = 'medical', lists = { 'medicalPillCase' },
    count = 1,
    size = { 6, 2 },
    sound_open = 'UseActions/open_pill_case',
    sound_close = 'UseActions/close_pill_case',
    destroy_on_close = 'empty',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupMedicalPileLarge' },
    },
}

LootSystem.containers.orpMedicalMorticianDrawer = {
    category = 'medical', lists = { 'morticianDrawer' },
    count = 1,
    size = { 6, 4 },
    sound_open = 'UseActions/open_dumpster',
    sound_close = 'UseActions/close_dumpster',
    destroy_on_close = 'empty',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupMorticianDrawer' },
    },
}

LootSystem.containers.orpMilitaryMilitaryFootlocker = {
    category = 'military', lists = { 'militaryFootlocker' },
    size = { 6, 2 },
    sound_open = 'UseActions/open_suitcase',
    sound_close = 'UseActions/close_suitcase',
    destroy_on_close = 'empty',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupMilitaryFootlocker' },
    },
}

LootSystem.containers.orpMilitaryMilitaryGoods = {
    category = 'military', lists = { 'militaryGoods' },
    size = { 6, 2 },
    sound_open = 'UseActions/open_garbage',
    sound_close = 'UseActions/close_garbage',
    destroy_on_close = 'empty',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupMilitaryFootlocker' },
    },
}

LootSystem.containers.orpMilitaryMilitaryShelves = {
    category = 'military', lists = { 'militaryShelves' },
    size = { 6, 2 },
    sound_open = 'open_clothes_rack',
    sound_close = 'close_clothes_rack',
    destroy_on_close = 'empty',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupMilitaryFootlocker' },
    },
}

LootSystem.containers.orpMilitaryMunitions = {
    category = 'military', lists = { 'munitions' },
    size = { 8, 4 },
    sound_open = 'UseActions/open_chest',
    sound_close = 'UseActions/close_chest',
    open_time = 1,
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupAmmoMunitions' },
    },
}

LootSystem.containers.orpMilitaryFootlocker = {
    category = 'military', lists = { 'footlocker' },
    size = { 6, 2 },
    sound_open = 'UseActions/open_suitcase',
    sound_close = 'UseActions/close_suitcase',
    destroy_on_close = 'empty',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupFootlocker' },
    },
}

LootSystem.containers.orpMilitarySuperCornFootlocker = {
    category = 'military', lists = { 'superCornFootlocker' },
    size = { 6, 2 },
    sound_open = 'UseActions/open_suitcase',
    sound_close = 'UseActions/close_suitcase',
    destroy_on_close = 'empty',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupSuperCornFootlocker' },
    },
}

LootSystem.containers.orpMilitaryWeaponsBagSmall = {
    category = 'military', lists = { 'weaponsBagSmall' },
    size = { 6, 2 },
    sound_open = 'UseActions/open_backpack',
    sound_close = 'UseActions/close_backpack',
    open_time = 1.5,
    destroy_on_close = 'empty',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupSmallWeaponBag' },
    },
}

LootSystem.containers.orpMilitaryWeaponsBagLarge = {
    category = 'military', lists = { 'weaponsBagLarge' },
    size = { 6, 3 },
    sound_open = 'UseActions/open_backpack',
    sound_close = 'UseActions/close_backpack',
    open_time = 1.5,
    destroy_on_close = 'empty',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupLargeWeaponBag' },
    },
}

LootSystem.containers.orpValuablesSmallSafes = {
    category = 'valuables', lists = { 'smallSafes' },
    size = { 8, 5 },
    sound_open = 'UseActions/open_safe',
    sound_close = 'UseActions/close_safe',
    open_time = 1,
    destroy_on_close = 'empty',
    loot_quality_template = 'qualPlus1Template',
    items = {
        { group = 'groupSmallSafeLoot' },
    },
}

LootSystem.containers.orpValuablesGunSafe = {
    category = 'valuables', lists = { 'gunSafe' },
    size = { 8, 9 },
    sound_open = 'UseActions/open_safe',
    sound_close = 'UseActions/close_safe',
    open_time = 1,
    destroy_on_close = 'empty',
    loot_quality_template = 'qualPlus1Template',
    items = {
        { group = 'groupGunSafeSecure' },
    },
}

LootSystem.containers.orpValuablesShamwaySafe = {
    category = 'valuables', lists = { 'shamwaySafe' },
    size = { 6, 2 },
    sound_open = 'UseActions/open_safe',
    sound_close = 'UseActions/close_safe',
    open_time = 1,
    destroy_on_close = 'empty',
    loot_quality_template = 'qualPlus1Template',
    items = {
        { group = 'groupShamwaySafe' },
    },
}

LootSystem.containers.orpValuablesAtmLoot = {
    category = 'valuables', lists = { 'atmLoot' },
    count = 1,
    size = { 6, 1 },
    sound_open = 'UseActions/open_safe',
    sound_close = 'UseActions/close_safe',
    open_time = 1,
    loot_quality_template = 'qualPlus1Template',
    items = {
        { item = 'oldCash', count = { 300, 800 } },
    },
}

LootSystem.containers.orpValuablesHiddenStash = {
    category = 'valuables', lists = { 'hiddenStash' },
    count = 1,
    size = { 6, 4 },
    sound_open = 'UseActions/open_cardboard',
    sound_close = 'UseActions/close_cardboard',
    loot_quality_template = 'qualPlus1Template',
    items = {
        { group = 'groupHiddenStash' },
    },
}

LootSystem.containers.orpValuablesWoodenChest = {
    category = 'valuables', lists = { 'woodenChest' },
    size = { 6, 2 },
    sound_open = 'UseActions/open_chest',
    sound_close = 'UseActions/close_chest',
    destroy_on_close = 'empty',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupWoodenChest' },
    },
}

LootSystem.containers.orpValuablesOldWestChest = {
    category = 'valuables', lists = { 'oldWestChest' },
    size = { 6, 2 },
    sound_open = 'UseActions/open_chest',
    sound_close = 'UseActions/close_chest',
    destroy_on_close = 'empty',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupOldWestChest' },
    },
}

LootSystem.containers.orpValuablesRottenChest = {
    category = 'valuables', lists = { 'rottenChest' },
    size = { 6, 2 },
    sound_open = 'UseActions/open_chest',
    sound_close = 'UseActions/close_chest',
    destroy_on_close = 'empty',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupRottenChest' },
    },
}

LootSystem.containers.orpValuablesReinforcedChestT1 = {
    category = 'valuables', lists = { 'reinforcedChestT1' },
    count = 1,
    size = { 8, 9 },
    sound_open = 'UseActions/chest_tier1_open',
    sound_close = 'UseActions/chest_tier1_close',
    loot_quality_template = 'qualPlus1Template',
    items = {
        { group = 'groupReinforcedChestT1' },
    },
}

LootSystem.containers.orpValuablesReinforcedChestT2 = {
    category = 'valuables', lists = { 'reinforcedChestT2' },
    count = 1,
    size = { 8, 9 },
    sound_open = 'UseActions/chest_tier2_open',
    sound_close = 'UseActions/chest_tier2_close',
    loot_quality_template = 'qualPlus1Template',
    items = {
        { group = 'groupReinforcedChestT2' },
    },
}

LootSystem.containers.orpValuablesReinforcedChestT3 = {
    category = 'valuables', lists = { 'reinforcedChestT3' },
    count = 1,
    size = { 8, 9 },
    sound_open = 'UseActions/chest_tier3_open',
    sound_close = 'UseActions/chest_tier3_close',
    loot_quality_template = 'qualPlus1Template',
    items = {
        { group = 'groupReinforcedChestT3' },
    },
}

LootSystem.containers.orpValuablesHardenedChestT4 = {
    category = 'valuables', lists = { 'hardenedChestT4' },
    count = 1,
    size = { 8, 9 },
    sound_open = 'UseActions/chest_tier4_open',
    sound_close = 'UseActions/chest_tier4_close',
    loot_quality_template = 'qualPlus1Template',
    items = {
        { group = 'groupHardenedChestT4' },
    },
}

LootSystem.containers.orpValuablesHardenedChestT5 = {
    category = 'valuables', lists = { 'hardenedChestT5' },
    count = 1,
    size = { 8, 9 },
    sound_open = 'UseActions/chest_tier5_open',
    sound_close = 'UseActions/chest_tier5_close',
    loot_quality_template = 'qualPlus1Template',
    items = {
        { group = 'groupHardenedChestT5' },
    },
}

LootSystem.containers.orpValuablesInfestedT1 = {
    category = 'valuables', lists = { 'infestedT1' },
    count = 1,
    size = { 8, 4 },
    sound_open = 'UseActions/open_chest',
    sound_close = 'UseActions/close_chest',
    open_time = 1,
    destroy_on_close = 'empty',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupInfestedT1' },
    },
}

LootSystem.containers.orpValuablesInfestedT2 = {
    category = 'valuables', lists = { 'infestedT2' },
    count = 1,
    size = { 8, 4 },
    sound_open = 'UseActions/open_chest',
    sound_close = 'UseActions/close_chest',
    open_time = 1,
    destroy_on_close = 'empty',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupInfestedT2' },
    },
}

LootSystem.containers.orpValuablesInfestedT3 = {
    category = 'valuables', lists = { 'infestedT3' },
    count = 1,
    size = { 8, 4 },
    sound_open = 'UseActions/open_chest',
    sound_close = 'UseActions/close_chest',
    open_time = 1,
    destroy_on_close = 'empty',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupInfestedT3' },
    },
}

LootSystem.containers.orpValuablesInfestedT4 = {
    category = 'valuables', lists = { 'infestedT4' },
    count = 1,
    size = { 8, 4 },
    sound_open = 'UseActions/open_chest',
    sound_close = 'UseActions/close_chest',
    open_time = 1,
    destroy_on_close = 'empty',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupInfestedT4' },
    },
}

LootSystem.containers.orpValuablesInfestedT5 = {
    category = 'valuables', lists = { 'infestedT5' },
    count = 1,
    size = { 8, 4 },
    sound_open = 'UseActions/open_chest',
    sound_close = 'UseActions/close_chest',
    open_time = 1,
    destroy_on_close = 'empty',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupInfestedT5' },
    },
}

LootSystem.containers.orpOutdoorsBirdNest = {
    category = 'outdoors', lists = { 'birdNest' },
    count = 1,
    size = { 6, 2 },
    sound_open = 'UseActions/nest_open',
    sound_close = 'UseActions/nest_shut',
    destroy_on_close = 'empty',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupBirdNest' },
    },
}

LootSystem.containers.orpOutdoorsCntCampingTents = {
    category = 'outdoors', lists = { 'cntCampingTents' },
    count = 1,
    size = { 6, 2 },
    sound_open = 'UseActions/open_backpack',
    sound_close = 'UseActions/close_backpack',
    open_time = 1.5,
    destroy_on_close = 'empty',
    loot_quality_template = 'qualPrimitiveItemsTemplate',
    items = {
        { group = 'groupCampingTents' },
    },
}

LootSystem.containers.orpOutdoorsCntBackpack = {
    category = 'outdoors', lists = { 'cntBackpack' },
    count = 1,
    size = { 6, 2 },
    sound_open = 'UseActions/open_backpack',
    sound_close = 'UseActions/close_backpack',
    open_time = 1.5,
    destroy_on_close = 'empty',
    loot_quality_template = 'qualPrimitiveItemsTemplate',
    items = {
        { group = 'groupBackpacks' },
    },
}

LootSystem.containers.orpOutdoorsCoffins = {
    category = 'outdoors', lists = { 'coffins' },
    count = 1,
    size = { 6, 2 },
    sound_open = 'UseActions/coffin_wood_open',
    sound_close = 'UseActions/coffin_wood_close',
    destroy_on_close = 'empty',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupCoffins' },
    },
}

LootSystem.containers.orpOutdoorsCaskets = {
    category = 'outdoors', lists = { 'caskets' },
    count = 1,
    size = { 6, 2 },
    sound_open = 'UseActions/casket_metal_open',
    sound_close = 'UseActions/casket_metal_close',
    destroy_on_close = 'empty',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupCaskets' },
    },
}
