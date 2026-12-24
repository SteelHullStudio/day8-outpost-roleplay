LootData = LootData or {}
LootData.containers = LootData.containers or {}

LootData.containers.playerWoodWritableStorage = {
    count = 0,
    size = { 8, 6 },
    sound_open = 'UseActions/crate_wood_open',
    sound_close = 'UseActions/crate_wood_close',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { item = 'cobweb', count = 0 },
    },
}

LootData.containers.playerIronWritableStorage = {
    count = 0,
    size = { 8, 8 },
    sound_open = 'UseActions/crate_iron_open',
    sound_close = 'UseActions/crate_iron_close',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { item = 'cobweb', count = 0 },
    },
}

LootData.containers.playerSteelWritableStorage = {
    count = 0,
    size = { 8, 10 },
    sound_open = 'UseActions/crate_steel_open',
    sound_close = 'UseActions/crate_steel_close',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { item = 'cobweb', count = 0 },
    },
}

LootData.containers.playerBackpack = {
    count = 0,
    size = { 8, 15 },
    sound_open = 'UseActions/open_backpack',
    sound_close = 'UseActions/close_backpack',
    open_time = 1,
    destroy_on_close = 'empty',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { item = 'cobweb', count = 0 },
    },
}

LootData.containers.playerDrawer = {
    count = 0,
    size = { 8, 10 },
    sound_open = 'UseActions/open_dumpster',
    sound_close = 'UseActions/close_dumpster',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { item = 'cobweb', count = 0 },
    },
}

LootData.containers.playerSmallSafes = {
    count = 0,
    size = { 8, 8 },
    sound_open = 'UseActions/open_safe',
    sound_close = 'UseActions/close_safe',
    open_time = 1,
    loot_quality_template = 'qualPlus1Template',
    items = {
        { item = 'cobweb', count = 0 },
    },
}

LootData.containers.playerGunSafe = {
    count = 0,
    size = { 8, 10 },
    sound_open = 'UseActions/open_safe',
    sound_close = 'UseActions/close_safe',
    open_time = 1,
    loot_quality_template = 'qualPlus1Template',
    items = {
        { item = 'cobweb', count = 0 },
    },
}

LootData.containers.playerProduce = {
    count = 0,
    size = { 6, 2 },
    sound_open = 'UseActions/open_shopping_basket',
    sound_close = 'UseActions/close_shopping_basket',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { item = 'cobweb', count = 0 },
    },
}

LootData.containers.playerTrash = {
    count = 0,
    size = { 6, 2 },
    sound_open = 'UseActions/open_garbage',
    sound_close = 'UseActions/close_garbage',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { item = 'cobweb', count = 0 },
    },
}

LootData.containers.playerCashRegister = {
    count = 0,
    size = { 6, 1 },
    sound_open = 'UseActions/open_cash_register',
    sound_close = 'UseActions/close_cash_register',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { item = 'cobweb', count = 0 },
    },
}

LootData.containers.cntDropBag = {
    count = 0,
    size = { 8, 15 },
    sound_open = 'UseActions/open_backpack',
    sound_close = 'UseActions/close_backpack',
    open_time = 1,
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { item = 'cobweb', count = 0 },
    },
}

LootData.containers.smallSafes = {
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

LootData.containers.gunSafe = {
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

LootData.containers.sinks = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'UseActions/open_cupboard',
    sound_close = 'UseActions/close_cupboard',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupSinks' },
    },
}

LootData.containers.cntBackpack = {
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

LootData.containers.cntCampingTents = {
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

LootData.containers.junk = {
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

LootData.containers.oven = {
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

LootData.containers.ovenNOPOP = {
    count = 0,
    size = { 6, 2 },
    sound_open = 'UseActions/open_mailbox',
    sound_close = 'UseActions/close_mailbox',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { item = 'cobweb' },
    },
}

LootData.containers.poiStorageBox = {
    count = 1,
    size = { 6, 4 },
    sound_open = 'UseActions/open_chest',
    sound_close = 'UseActions/close_chest',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupPOIStorageBox' },
    },
}

LootData.containers.laundryBasket = {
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

LootData.containers.mailbox = {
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

LootData.containers.mailboxNoPop = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'UseActions/open_mailbox',
    sound_close = 'UseActions/close_mailbox',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupMailbox' },
    },
}

LootData.containers.PObox = {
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

LootData.containers.cardboardBox = {
    count = 1,
    size = { 6, 3 },
    sound_open = 'UseActions/open_cardboard',
    sound_close = 'UseActions/close_cardboard',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupCardboardBox' },
    },
}

LootData.containers.garbage = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'UseActions/open_trashcan',
    sound_close = 'UseActions/close_trashcan',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupGarbage' },
    },
}

LootData.containers.pigTrough = {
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

LootData.containers.rollingTrashBin = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'rollingtrashbin_open',
    sound_close = 'rollingtrashbin_close',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupGarbage' },
    },
}

LootData.containers.fastFoodTrash = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'rollingtrashbin_open',
    sound_close = 'rollingtrashbin_close',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupFastFoodGarbage' },
    },
}

LootData.containers.cupboard = {
    count = 1,
    size = { 6, 3 },
    sound_open = 'UseActions/open_cupboard',
    sound_close = 'UseActions/close_cupboard',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupCupboard' },
    },
}

LootData.containers.laundry = {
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

LootData.containers.laundryNOPOP = {
    count = 0,
    size = { 6, 4 },
    sound_open = 'UseActions/open_fridge',
    sound_close = 'UseActions/close_fridge',
    loot_quality_template = 'qualPlus1Template',
    items = {
        { item = 'cobweb' },
    },
}

LootData.containers.cars = {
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

LootData.containers.junkNOPOP = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'UseActions/open_garbage',
    sound_close = 'UseActions/close_garbage',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupJunk' },
    },
}

LootData.containers.trashShelves = {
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

LootData.containers.microwave = {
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

LootData.containers.microwaveNOPOP = {
    count = 0,
    size = { 6, 2 },
    sound_open = 'UseActions/open_cooler',
    sound_close = 'UseActions/close_cooler',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { item = 'cobweb' },
    },
}

LootData.containers.garage = {
    count = 1,
    size = { 6, 3 },
    sound_open = 'UseActions/open_cardboard',
    sound_close = 'UseActions/close_cardboard',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupGarage' },
    },
}

LootData.containers.woodenDesk = {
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

LootData.containers.metalDesk = {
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

LootData.containers.woodenDeskNOPOP = {
    count = 0,
    size = { 6, 2 },
    sound_open = 'UseActions/open_drawer',
    sound_close = 'UseActions/close_drawer',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { item = 'cobweb' },
    },
}

LootData.containers.metalDeskNOPOP = {
    count = 0,
    size = { 6, 2 },
    sound_open = 'UseActions/open_file_cabinet',
    sound_close = 'UseActions/close_file_cabinet',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { item = 'cobweb' },
    },
}

LootData.containers.birdNest = {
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

LootData.containers.coffins = {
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

LootData.containers.caskets = {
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

LootData.containers.woodenChest = {
    size = { 6, 2 },
    sound_open = 'UseActions/open_chest',
    sound_close = 'UseActions/close_chest',
    destroy_on_close = 'empty',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupWoodenChest' },
    },
}

LootData.containers.rottenChest = {
    size = { 6, 2 },
    sound_open = 'UseActions/open_chest',
    sound_close = 'UseActions/close_chest',
    destroy_on_close = 'empty',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupRottenChest' },
    },
}

LootData.containers.oldWestChest = {
    size = { 6, 2 },
    sound_open = 'UseActions/open_chest',
    sound_close = 'UseActions/close_chest',
    destroy_on_close = 'empty',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupOldWestChest' },
    },
}

LootData.containers.footlocker = {
    size = { 6, 2 },
    sound_open = 'UseActions/open_suitcase',
    sound_close = 'UseActions/close_suitcase',
    destroy_on_close = 'empty',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupFootlocker' },
    },
}

LootData.containers.militaryFootlocker = {
    size = { 6, 2 },
    sound_open = 'UseActions/open_suitcase',
    sound_close = 'UseActions/close_suitcase',
    destroy_on_close = 'empty',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupMilitaryFootlocker' },
    },
}

LootData.containers.superCornFootlocker = {
    size = { 6, 2 },
    sound_open = 'UseActions/open_suitcase',
    sound_close = 'UseActions/close_suitcase',
    destroy_on_close = 'empty',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupSuperCornFootlocker' },
    },
}

LootData.containers.militaryShelves = {
    size = { 6, 2 },
    sound_open = 'open_clothes_rack',
    sound_close = 'close_clothes_rack',
    destroy_on_close = 'empty',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupMilitaryFootlocker' },
    },
}

LootData.containers.militaryGoods = {
    size = { 6, 2 },
    sound_open = 'UseActions/open_garbage',
    sound_close = 'UseActions/close_garbage',
    destroy_on_close = 'empty',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupMilitaryFootlocker' },
    },
}

LootData.containers.playerCooler = {
    count = 0,
    size = { 6, 2 },
    sound_open = 'UseActions/open_cooler',
    sound_close = 'UseActions/close_cooler',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { item = 'cobweb' },
    },
}

LootData.containers.playerFileCabinet = {
    count = 0,
    size = { 6, 2 },
    sound_open = 'UseActions/open_file_cabinet',
    sound_close = 'UseActions/close_file_cabinet',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { item = 'cobweb' },
    },
}

LootData.containers.airDrop = {
    count = 1,
    size = { 8, 4 },
    sound_open = 'SupplyDrops/open_supply_crate',
    sound_close = 'SupplyDrops/close_supply_crate',
    destroy_on_close = 'true',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupAirDrop' },
    },
}

LootData.containers.luggage = {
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

LootData.containers.bathtub = {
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

LootData.containers.shamwaySafe = {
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

LootData.containers.munitions = {
    size = { 8, 4 },
    sound_open = 'UseActions/open_chest',
    sound_close = 'UseActions/close_chest',
    open_time = 1,
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupAmmoMunitions' },
    },
}

LootData.containers.infestedT1 = {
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

LootData.containers.infestedT2 = {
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

LootData.containers.infestedT3 = {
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

LootData.containers.infestedT4 = {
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

LootData.containers.infestedT5 = {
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

LootData.containers.nightstand = {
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

LootData.containers.nightstandNOPOP = {
    count = 0,
    size = { 6, 2 },
    sound_open = 'UseActions/open_drawer',
    sound_close = 'UseActions/close_drawer',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { item = 'cobweb' },
    },
}

LootData.containers.lockers = {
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

LootData.containers.lockersNOPOP = {
    count = 0,
    size = { 6, 2 },
    sound_open = 'UseActions/open_locker',
    sound_close = 'UseActions/close_locker',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { item = 'cobweb' },
    },
}

LootData.containers.fileCabinet = {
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

LootData.containers.cooler = {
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

LootData.containers.coolerMedical = {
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

LootData.containers.trashCompactor = {
    count = 1,
    size = { 6, 4 },
    sound_open = 'UseActions/open_fridge',
    sound_close = 'UseActions/close_fridge',
    loot_quality_template = 'qualPlus1Template',
    items = {
        { group = 'groupJunk' },
    },
}

LootData.containers.dishwasher = {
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

LootData.containers.dishwasherNOPOP = {
    count = 0,
    size = { 6, 4 },
    sound_open = 'UseActions/open_fridge',
    sound_close = 'UseActions/close_fridge',
    loot_quality_template = 'qualPlus1Template',
    items = {
        { item = 'cobweb' },
    },
}

LootData.containers.refrigerator = {
    count = 1,
    size = { 6, 4 },
    sound_open = 'UseActions/open_fridge',
    sound_close = 'UseActions/close_fridge',
    destroy_on_close = 'empty',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupRefrigerator' },
    },
}

LootData.containers.refrigerator_retro = {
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

LootData.containers.refrigerator_steel = {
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

LootData.containers.refrigeratorNOPOP = {
    count = 0,
    size = { 6, 4 },
    sound_open = 'UseActions/open_fridge',
    sound_close = 'UseActions/close_fridge',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { item = 'cobweb' },
    },
}

LootData.containers.refrigerator_retroNOPOP = {
    count = 0,
    size = { 6, 4 },
    sound_open = 'UseActions/fridgeretro_open',
    sound_close = 'UseActions/fridgeretro_close',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { item = 'cobweb' },
    },
}

LootData.containers.refrigerator_steelNOPOP = {
    count = 0,
    size = { 6, 4 },
    sound_open = 'UseActions/fridgesteel_open',
    sound_close = 'UseActions/fridgesteel_close',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { item = 'cobweb' },
    },
}

LootData.containers.purse = {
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

LootData.containers.bookcase = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'UseActions/open_drawer',
    sound_close = 'UseActions/close_drawer',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupBookcase' },
    },
}

LootData.containers.shotgunMessiahCrate = {
    count = 1,
    size = { 6, 4 },
    sound_open = 'UseActions/open_cardboard',
    sound_close = 'UseActions/close_cardboard',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupShotgunMessiahCrate' },
    },
}

LootData.containers.popnpillsCrate = {
    count = 1,
    size = { 6, 4 },
    sound_open = 'UseActions/open_pill_case',
    sound_close = 'UseActions/close_pill_case',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupPopNPillsCrate' },
    },
}

LootData.containers.beerCooler = {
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

LootData.containers.beerCoolerPlayer = {
    count = 0,
    size = { 6, 3 },
    sound_open = 'UseActions/coolermini_open',
    sound_close = 'UseActions/coolermini_close',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { item = 'cobweb' },
    },
}

LootData.containers.workingStiffsCrate = {
    count = 1,
    size = { 6, 4 },
    sound_open = 'UseActions/open_cardboard',
    sound_close = 'UseActions/close_cardboard',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupWorkingStiffsCrate' },
    },
}

LootData.containers.shoppingCart = {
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

LootData.containers.cashRegister = {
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

LootData.containers.testCashRegister = {
    count = 1,
    size = { 6, 1 },
    sound_open = 'UseActions/open_cash_register',
    sound_close = 'UseActions/close_cash_register',
    destroy_on_close = 'empty',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { item = 'oldCash', count = 100 },
        { item = 'casinoCoin', count = 100 },
    },
}

LootData.containers.charcoalGrill = {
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

LootData.containers.shoppingBasket = {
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

LootData.containers.shamwayCrate = {
    count = 1,
    size = { 6, 4 },
    sound_open = 'UseActions/open_cardboard',
    sound_close = 'UseActions/close_cardboard',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupShamwayCrate' },
    },
}

LootData.containers.bookShelves = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'UseActions/open_drawer',
    sound_close = 'UseActions/close_drawer',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupCrackabookShelves' },
    },
}

LootData.containers.traderNPC = {
    count = 0,
    size = { 8, 6 },
    sound_open = 'UseActions/open_shopping_basket',
    sound_close = 'UseActions/close_shopping_basket',
    open_time = 0,
    loot_quality_template = 'qualBaseTemplate',
    items = {
    },
}

LootData.containers.gasPump = {
    count = 1,
    size = { 8, 4 },
    sound_open = 'UseActions/open_chest',
    sound_close = 'UseActions/close_chest',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { item = 'ammoGasCan', count = { 10, 50 } },
    },
}

LootData.containers.toilet = {
    count = 1,
    size = { 6, 1 },
    sound_open = 'UseActions/open_toilet',
    sound_close = 'UseActions/close_toilet',
    loot_quality_template = 'qualQ1Template',
    items = {
        { group = 'groupToilet' },
    },
}

LootData.containers.dumpster = {
    count = 1,
    size = { 8, 4 },
    sound_open = 'UseActions/open_dumpster',
    sound_close = 'UseActions/close_dumpster',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupDumpster' },
    },
}

LootData.containers.morticianDrawer = {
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

LootData.containers.zPackReg = {
    count = 1,
    size = { 6, 3 },
    sound_open = 'UseActions/open_backpack',
    sound_close = 'UseActions/close_backpack',
    open_time = 1,
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupZpackReg' },
    },
}

LootData.containers.zPackNurse = {
    count = 1,
    size = { 6, 3 },
    sound_open = 'UseActions/open_backpack',
    sound_close = 'UseActions/close_backpack',
    open_time = 1,
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupZpackNurse' },
    },
}

LootData.containers.zPackLab = {
    count = 1,
    size = { 6, 3 },
    sound_open = 'UseActions/open_backpack',
    sound_close = 'UseActions/close_backpack',
    open_time = 1,
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupZpackLab' },
    },
}

LootData.containers.zPackUtility = {
    count = 1,
    size = { 6, 3 },
    sound_open = 'UseActions/open_backpack',
    sound_close = 'UseActions/close_backpack',
    open_time = 1,
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupZpackUtility' },
    },
}

LootData.containers.zPackSoldier = {
    count = 1,
    size = { 6, 3 },
    sound_open = 'UseActions/open_backpack',
    sound_close = 'UseActions/close_backpack',
    open_time = 1,
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupZpackSoldier' },
    },
}

LootData.containers.zPackThug = {
    count = 1,
    size = { 6, 3 },
    sound_open = 'UseActions/open_backpack',
    sound_close = 'UseActions/close_backpack',
    open_time = 1,
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupZpackThug' },
    },
}

LootData.containers.zPackStrong = {
    count = 1,
    size = { 6, 3 },
    sound_open = 'UseActions/open_backpack',
    sound_close = 'UseActions/close_backpack',
    open_time = 1,
    loot_quality_template = 'qualPlus1Template',
    items = {
        { group = 'groupZpackStrong' },
    },
}

LootData.containers.zPackBoss = {
    count = 1,
    size = { 6, 3 },
    sound_open = 'UseActions/open_backpack',
    sound_close = 'UseActions/close_backpack',
    open_time = 1,
    loot_quality_template = 'qualPlus1Template',
    items = {
        { group = 'groupZpackBoss' },
    },
}

LootData.containers.zPackPlague = {
    count = 1,
    size = { 6, 3 },
    sound_open = 'UseActions/open_backpack',
    sound_close = 'UseActions/close_backpack',
    open_time = 1,
    loot_quality_template = 'qualPlus1Template',
    items = {
        { group = 'groupZpackPlague' },
    },
}

LootData.containers.banditLoot = {
    count = { 1, 2 },
    size = { 6, 3 },
    sound_open = 'UseActions/open_backpack',
    sound_close = 'UseActions/close_backpack',
    open_time = 1,
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { item = 'meleeWpnClubT0WoodenClub', prob = 0.7 },
    },
}

LootData.containers.questSatchel = {
    count = 0,
    size = { 6, 2 },
    sound_open = 'UseActions/open_backpack',
    sound_close = 'UseActions/close_backpack',
    open_time = 1.5,
    loot_quality_template = 'qualBaseTemplate',
    items = {
    },
}

LootData.containers.gasGrill = {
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

LootData.containers.vehicleBicycle = {
    count = 0,
    size = { 10, 1 },
    sound_open = 'UseActions/open_shopping_basket',
    sound_close = 'UseActions/close_shopping_basket',
    open_time = 0,
    loot_quality_template = 'qualBaseTemplate',
    items = {
    },
}

LootData.containers.vehicleMinibike = {
    count = 0,
    size = { 10, 3 },
    sound_open = 'UseActions/open_shopping_basket',
    sound_close = 'UseActions/close_shopping_basket',
    open_time = 0,
    loot_quality_template = 'qualBaseTemplate',
    items = {
    },
}

LootData.containers.vehicleMotorcycle = {
    count = 0,
    size = { 10, 4 },
    sound_open = 'UseActions/vehicle_storage_open',
    sound_close = 'UseActions/vehicle_storage_close',
    open_time = 0,
    loot_quality_template = 'qualBaseTemplate',
    items = {
    },
}

LootData.containers.vehicle4x4Truck = {
    count = 0,
    size = { 10, 9 },
    sound_open = 'UseActions/vehicle_storage_open',
    sound_close = 'UseActions/vehicle_storage_close',
    open_time = 0,
    loot_quality_template = 'qualBaseTemplate',
    items = {
    },
}

LootData.containers.vehicleGyrocopter = {
    count = 0,
    size = { 10, 5 },
    sound_open = 'UseActions/vehicle_storage_open',
    sound_close = 'UseActions/vehicle_storage_close',
    open_time = 0,
    loot_quality_template = 'qualBaseTemplate',
    items = {
    },
}

LootData.containers.armyTruck = {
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

LootData.containers.farmTruck = {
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

LootData.containers.policeCars = {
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

LootData.containers.policeCarsBonus = {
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

LootData.containers.clothesRacks = {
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

LootData.containers.shamwayShelves = {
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

LootData.containers.savageCountryCrate = {
    count = 1,
    size = { 6, 4 },
    sound_open = 'UseActions/open_cardboard',
    sound_close = 'UseActions/close_cardboard',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupSavageCountryCrate' },
    },
}

LootData.containers.constructionCrate = {
    count = 1,
    size = { 6, 4 },
    sound_open = 'UseActions/open_cardboard',
    sound_close = 'UseActions/close_cardboard',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupConstructionCrate' },
    },
}

LootData.containers.crackabookCrate = {
    count = 1,
    size = { 6, 4 },
    sound_open = 'UseActions/open_cardboard',
    sound_close = 'UseActions/close_cardboard',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupCrackabookCrate' },
    },
}

LootData.containers.passngasCrate = {
    count = 1,
    size = { 6, 4 },
    sound_open = 'UseActions/open_cardboard',
    sound_close = 'UseActions/close_cardboard',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupPassNGas' },
    },
}

LootData.containers.collapsedDewCollector = {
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

LootData.containers.collapsedForge = {
    count = 1,
    size = { 7, 4 },
    sound_open = 'forge_open',
    sound_close = 'forge_close',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupForge' },
    },
}

LootData.containers.collapsedWorkbench = {
    count = 1,
    size = { 7, 4 },
    sound_open = 'open_workbench',
    sound_close = 'close_workbench',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupWorkbenchLoot' },
    },
}

LootData.containers.collapsedCementMixer = {
    count = 1,
    size = { 7, 4 },
    sound_open = 'cement_mixer_open',
    sound_close = 'cement_mixer_close',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupCementMixerLoot' },
    },
}

LootData.containers.collapsedChemistryStation = {
    count = 1,
    size = { 7, 4 },
    sound_open = 'chem_station_open',
    sound_close = 'chem_station_close',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupChemistryStationLoot' },
    },
}

LootData.containers.hiddenStash = {
    count = 1,
    size = { 6, 4 },
    sound_open = 'UseActions/open_cardboard',
    sound_close = 'UseActions/close_cardboard',
    loot_quality_template = 'qualPlus1Template',
    items = {
        { group = 'groupHiddenStash' },
    },
}

LootData.containers.collapsedBatteryBank = {
    count = 1,
    size = { 6, 1 },
    sound_open = 'open_vending',
    sound_close = 'close_vending',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupBattBank' },
    },
}

LootData.containers.collapsedGeneratorBank = {
    count = 1,
    size = { 6, 1 },
    sound_open = 'open_vending',
    sound_close = 'close_vending',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupGenBank' },
    },
}

LootData.containers.waterCooler = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'UseActions/open_cooler',
    sound_close = 'UseActions/close_cooler',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupWaterCooler' },
    },
}

LootData.containers.weaponsBagSmall = {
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

LootData.containers.weaponsBagLarge = {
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

LootData.containers.introBuriedSupplies = {
    size = { 8, 9 },
    sound_open = 'UseActions/open_fridge',
    sound_close = 'UseActions/close_fridge',
    loot_quality_template = 'qualPlus1Template',
    items = {
        { group = 'groupIntroBuriedSupplies' },
    },
}

LootData.containers.buriedSuppliesT1 = {
    size = { 8, 9 },
    sound_open = 'UseActions/open_fridge',
    sound_close = 'UseActions/close_fridge',
    loot_quality_template = 'qualPlus1Template',
    items = {
        { group = 'groupBuriedSuppliesT1' },
    },
}

LootData.containers.buriedSuppliesT2 = {
    count = 1,
    size = { 8, 9 },
    sound_open = 'UseActions/open_chest',
    sound_close = 'UseActions/close_chest',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupBuriedWeaponChest' },
    },
}

LootData.containers.buriedTreasure = {
    count = 1,
    size = { 8, 9 },
    sound_open = 'UseActions/open_chest',
    sound_close = 'UseActions/close_chest',
    destroy_on_close = 'empty',
    loot_quality_template = 'qualPlus1Template',
    items = {
        { group = 'groupBuriedTreasure' },
    },
}

LootData.containers.prefabEditorBox = {
    size = { 8, 9 },
    sound_open = 'UseActions/open_chest',
    sound_close = 'UseActions/close_chest',
    open_time = 0.2,
    loot_quality_template = 'qualPlus1Template',
    items = {
        { group = 'prefabQuestLoot' },
    },
}

LootData.containers.weaponTestLoot = {
    size = { 8, 9 },
    sound_open = 'UseActions/open_safe',
    sound_close = 'UseActions/close_safe',
    open_time = 0.2,
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'weaponTestLoot' },
    },
}

LootData.containers.toolTestLoot = {
    size = { 8, 9 },
    sound_open = 'UseActions/open_safe',
    sound_close = 'UseActions/close_safe',
    open_time = 1,
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'toolTestLoot' },
    },
}

LootData.containers.testItemsLoot = {
    size = { 8, 9 },
    sound_open = 'UseActions/open_safe',
    sound_close = 'UseActions/close_safe',
    open_time = 1,
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupTESTITEMS' },
    },
}

LootData.containers.popnpillsShelves = {
    size = { 6, 2 },
    sound_open = 'UseActions/open_pill_case',
    sound_close = 'UseActions/close_pill_case',
    destroy_on_close = 'empty',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupPopnpillsShelves' },
    },
}

LootData.containers.medicalPillCase = {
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

LootData.containers.ammoPileSmall = {
    size = { 6, 1 },
    sound_open = 'UseActions/ammo_pile_sm_open',
    sound_close = 'ammo_pile_sm_close',
    destroy_on_close = 'empty',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupAmmoPileSmall' },
    },
}

LootData.containers.ammoPileMed = {
    size = { 6, 2 },
    sound_open = 'UseActions/ammo_pile_med_open',
    sound_close = 'ammo_pile_med_close',
    destroy_on_close = 'empty',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupAmmoPileMed' },
    },
}

LootData.containers.ammoPileLarge = {
    size = { 6, 2 },
    sound_open = 'UseActions/ammo_pile_lrg_open',
    sound_close = 'ammo_pile_lrg_close',
    destroy_on_close = 'empty',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupAmmoPileLarge' },
    },
}

LootData.containers.foodPileSmall = {
    size = { 6, 1 },
    sound_open = 'UseActions/food_pile_sm_open',
    sound_close = 'food_pile_sm_close',
    destroy_on_close = 'empty',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupFoodPileSmall' },
    },
}

LootData.containers.foodPileMed = {
    size = { 6, 2 },
    sound_open = 'UseActions/food_pile_med_open',
    sound_close = 'food_pile_med_close',
    destroy_on_close = 'empty',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupFoodPileMed' },
    },
}

LootData.containers.foodPileLarge = {
    size = { 6, 3 },
    sound_open = 'UseActions/food_pile_lrg_open',
    sound_close = 'food_pile_lrg_close',
    destroy_on_close = 'empty',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupFoodPileLarge' },
    },
}

LootData.containers.medicalPileSmall = {
    size = { 6, 1 },
    sound_open = 'UseActions/medicalsupplies_sm_open',
    sound_close = 'medicalsupplies_sm_close',
    destroy_on_close = 'empty',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupMedicalPileSmall' },
    },
}

LootData.containers.medicalPileMedium = {
    size = { 6, 2 },
    sound_open = 'UseActions/medicalsupplies_med_open',
    sound_close = 'medicalsupplies_med_close',
    destroy_on_close = 'empty',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupMedicalPileMed' },
    },
}

LootData.containers.medicalPileLarge = {
    size = { 6, 3 },
    sound_open = 'UseActions/medicalsupplies_med_open',
    sound_close = 'medicalsupplies_med_close',
    destroy_on_close = 'empty',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupMedicalPileLarge' },
    },
}

LootData.containers.liquorPileSmall = {
    size = { 6, 1 },
    sound_open = 'UseActions/open_garbage',
    sound_close = 'UseActions/close_garbage',
    destroy_on_close = 'empty',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupLiquorPileSmall' },
    },
}

LootData.containers.liquorPileMed = {
    size = { 6, 2 },
    sound_open = 'UseActions/open_garbage',
    sound_close = 'UseActions/close_garbage',
    destroy_on_close = 'empty',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupLiquorPileMed' },
    },
}

LootData.containers.liquorPileLarge = {
    size = { 6, 3 },
    sound_open = 'UseActions/open_garbage',
    sound_close = 'UseActions/close_garbage',
    destroy_on_close = 'empty',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupLiquorPileLarge' },
    },
}

LootData.containers.utilityCart = {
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

LootData.containers.coffeeMaker = {
    count = 1,
    size = { 6, 1 },
    sound_open = 'UseActions/open_cooler',
    sound_close = 'UseActions/close_cooler',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupCoffeeMaker' },
    },
}

LootData.containers.sodaFountain = {
    count = 1,
    size = { 6, 1 },
    sound_open = 'UseActions/open_cooler',
    sound_close = 'UseActions/close_cooler',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupSodaFountain' },
    },
}

LootData.containers.gasBarrel = {
    count = 1,
    size = { 6, 3 },
    sound_open = 'UseActions/open_trashcan',
    sound_close = 'UseActions/close_trashcan',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { item = 'ammoGasCan', count = { 10, 50 } },
    },
}

LootData.containers.gasBarrelLarge = {
    count = 1,
    size = { 6, 3 },
    sound_open = 'UseActions/open_trashcan',
    sound_close = 'UseActions/close_trashcan',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { item = 'ammoGasCan', count = { 50, 100 } },
    },
}

LootData.containers.closet = {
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

LootData.containers.rollingToolBox = {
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

LootData.containers.toolBox = {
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

LootData.containers.workingStiffsShelves = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'UseActions/open_garbage',
    sound_close = 'silencefiller',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupWorkingStiffs01' },
    },
}

LootData.containers.shamwayProduce = {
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

LootData.containers.shamwayFreezer = {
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

LootData.containers.shamwayDrinks = {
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

LootData.containers.medicineCabinet = {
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

LootData.containers.ammoDisplay = {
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

LootData.containers.shoes = {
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

LootData.containers.bookPile = {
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

LootData.containers.singleBooks = {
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

LootData.containers.crackabookShelves = {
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

LootData.containers.armorRack = {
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

LootData.containers.gunRack = {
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

LootData.containers.roboticDrone = {
    count = 0,
    size = { 8, 2 },
    sound_open = 'UseActions/vehicle_storage_open',
    sound_close = 'UseActions/vehicle_storage_close',
    open_time = 0,
    loot_quality_template = 'qualBaseTemplate',
    items = {
    },
}

LootData.containers.mopowerShelves = {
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

LootData.containers.clothesShelves = {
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

LootData.containers.wineBarrel = {
    count = 1,
    size = { 8, 6 },
    sound_open = 'UseActions/open_cooler',
    sound_close = 'UseActions/close_chest',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { item = 'drinkJarRiverWater', count = 1 },
    },
}

LootData.containers.workingStiffsTruck = {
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

LootData.containers.ambulance = {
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

LootData.containers.fireTruck = {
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

LootData.containers.roboticTurret = {
    size = { 7, 4 },
    sound_open = 'UseActions/open_vehicle',
    sound_close = 'UseActions/close_vehicle',
    open_time = 4,
    loot_quality_template = 'qualBaseTemplate',
    items = {
    },
}

LootData.containers.atmLoot = {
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

LootData.containers.mopowerCrate = {
    count = 1,
    size = { 6, 4 },
    sound_open = 'UseActions/open_cardboard',
    sound_close = 'UseActions/close_cardboard',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupMoPower' },
    },
}

LootData.containers.reinforcedChestT1 = {
    count = 1,
    size = { 8, 9 },
    sound_open = 'UseActions/chest_tier1_open',
    sound_close = 'UseActions/chest_tier1_close',
    loot_quality_template = 'qualPlus1Template',
    items = {
        { group = 'groupReinforcedChestT1' },
    },
}

LootData.containers.reinforcedChestT2 = {
    count = 1,
    size = { 8, 9 },
    sound_open = 'UseActions/chest_tier2_open',
    sound_close = 'UseActions/chest_tier2_close',
    loot_quality_template = 'qualPlus1Template',
    items = {
        { group = 'groupReinforcedChestT2' },
    },
}

LootData.containers.reinforcedChestT3 = {
    count = 1,
    size = { 8, 9 },
    sound_open = 'UseActions/chest_tier3_open',
    sound_close = 'UseActions/chest_tier3_close',
    loot_quality_template = 'qualPlus1Template',
    items = {
        { group = 'groupReinforcedChestT3' },
    },
}

LootData.containers.hardenedChestT4 = {
    count = 1,
    size = { 8, 9 },
    sound_open = 'UseActions/chest_tier4_open',
    sound_close = 'UseActions/chest_tier4_close',
    loot_quality_template = 'qualPlus1Template',
    items = {
        { group = 'groupHardenedChestT4' },
    },
}

LootData.containers.hardenedChestT5 = {
    count = 1,
    size = { 8, 9 },
    sound_open = 'UseActions/chest_tier5_open',
    sound_close = 'UseActions/chest_tier5_close',
    loot_quality_template = 'qualPlus1Template',
    items = {
        { group = 'groupHardenedChestT5' },
    },
}

LootData.containers.chemPileSmall = {
    size = { 6, 1 },
    sound_open = 'UseActions/open_garbage',
    sound_close = 'silencefiller',
    destroy_on_close = 'empty',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupChemPileSmall' },
    },
}

LootData.containers.chemPileMed = {
    size = { 6, 1 },
    sound_open = 'UseActions/open_garbage',
    sound_close = 'silencefiller',
    destroy_on_close = 'empty',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupChemPileMed' },
    },
}

LootData.containers.chemPileLarge = {
    size = { 6, 1 },
    sound_open = 'UseActions/open_garbage',
    sound_close = 'silencefiller',
    destroy_on_close = 'empty',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupChemPileLarge' },
    },
}

LootData.containers.mopowerTruck = {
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

LootData.containers.questRewardSkillMagazines = {
    count = 1,
    size = { 6, 1 },
    sound_open = 'UseActions/open_garbage',
    sound_close = 'silencefiller',
    destroy_on_close = 'empty',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupQuestRewardSkillMagazinesAll' },
    },
}

LootData.containers.playerLandClaimStorage = {
    count = 1,
    size = { 7, 4 },
    sound_open = 'forge_open',
    sound_close = 'forge_close',
    open_time = 0,
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupForge' },
    },
}

LootData.containers.twitch_tier0weapon = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'SupplyDrops/open_supply_crate',
    sound_close = 'SupplyDrops/close_supply_crate',
    open_time = 0.25,
    destroy_on_close = 'true',
    loot_quality_template = 'qualBaseTemplate',
    ignore_loot_abundance = true,
    unmodified_lootstage = false,
    items = {
        { group = 'twitch_tier0weapon' },
    },
}

LootData.containers.twitch_tier1weapon = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'SupplyDrops/open_supply_crate',
    sound_close = 'SupplyDrops/close_supply_crate',
    open_time = 0.25,
    destroy_on_close = 'true',
    loot_quality_template = 'qualBaseTemplate',
    ignore_loot_abundance = true,
    unmodified_lootstage = true,
    items = {
        { group = 'twitch_tier1weapon' },
    },
}

LootData.containers.twitch_tier2weapon = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'SupplyDrops/open_supply_crate',
    sound_close = 'SupplyDrops/close_supply_crate',
    open_time = 0.25,
    destroy_on_close = 'true',
    loot_quality_template = 'qualBaseTemplate',
    ignore_loot_abundance = true,
    unmodified_lootstage = true,
    items = {
        { group = 'twitch_tier2weapon' },
    },
}

LootData.containers.twitch_tier3weapon = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'SupplyDrops/open_supply_crate',
    sound_close = 'SupplyDrops/close_supply_crate',
    open_time = 0.25,
    destroy_on_close = 'true',
    loot_quality_template = 'qualBaseTemplate',
    ignore_loot_abundance = true,
    unmodified_lootstage = true,
    items = {
        { group = 'twitch_tier3weapon' },
    },
}

LootData.containers.twitch_tool1 = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'SupplyDrops/open_supply_crate',
    sound_close = 'SupplyDrops/close_supply_crate',
    open_time = 0.25,
    destroy_on_close = 'true',
    loot_quality_template = 'qualBaseTemplate',
    ignore_loot_abundance = true,
    unmodified_lootstage = true,
    items = {
        { group = 'twitch_tool1' },
    },
}

LootData.containers.twitch_tool2 = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'SupplyDrops/open_supply_crate',
    sound_close = 'SupplyDrops/close_supply_crate',
    open_time = 0.25,
    destroy_on_close = 'true',
    loot_quality_template = 'qualBaseTemplate',
    ignore_loot_abundance = true,
    unmodified_lootstage = true,
    items = {
        { group = 'twitch_tool2' },
    },
}

LootData.containers.twitch_tool3 = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'SupplyDrops/open_supply_crate',
    sound_close = 'SupplyDrops/close_supply_crate',
    open_time = 0.25,
    destroy_on_close = 'true',
    loot_quality_template = 'qualBaseTemplate',
    ignore_loot_abundance = true,
    unmodified_lootstage = true,
    items = {
        { group = 'twitch_tool3' },
    },
}

LootData.containers.twitch_medicine1 = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'SupplyDrops/open_supply_crate',
    sound_close = 'SupplyDrops/close_supply_crate',
    open_time = 0.25,
    destroy_on_close = 'true',
    loot_quality_template = 'qualBaseTemplate',
    ignore_loot_abundance = true,
    unmodified_lootstage = true,
    items = {
        { group = 'twitch_medicine1' },
    },
}

LootData.containers.twitch_medicine2 = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'SupplyDrops/open_supply_crate',
    sound_close = 'SupplyDrops/close_supply_crate',
    open_time = 0.25,
    destroy_on_close = 'true',
    loot_quality_template = 'qualBaseTemplate',
    ignore_loot_abundance = true,
    unmodified_lootstage = true,
    items = {
        { group = 'twitch_medicine2' },
    },
}

LootData.containers.twitch_medicine3 = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'SupplyDrops/open_supply_crate',
    sound_close = 'SupplyDrops/close_supply_crate',
    open_time = 0.25,
    destroy_on_close = 'true',
    loot_quality_template = 'qualBaseTemplate',
    ignore_loot_abundance = true,
    unmodified_lootstage = true,
    items = {
        { group = 'twitch_medicine3' },
    },
}

LootData.containers.twitch_resources0 = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'SupplyDrops/open_supply_crate',
    sound_close = 'SupplyDrops/close_supply_crate',
    open_time = 0.25,
    destroy_on_close = 'true',
    loot_quality_template = 'qualBaseTemplate',
    ignore_loot_abundance = true,
    unmodified_lootstage = true,
    items = {
        { group = 'twitch_resources0' },
    },
}

LootData.containers.twitch_resources1 = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'SupplyDrops/open_supply_crate',
    sound_close = 'SupplyDrops/close_supply_crate',
    open_time = 0.25,
    destroy_on_close = 'true',
    loot_quality_template = 'qualBaseTemplate',
    ignore_loot_abundance = true,
    unmodified_lootstage = true,
    items = {
        { group = 'twitch_resources1' },
    },
}

LootData.containers.twitch_resources2 = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'SupplyDrops/open_supply_crate',
    sound_close = 'SupplyDrops/close_supply_crate',
    open_time = 0.25,
    destroy_on_close = 'true',
    loot_quality_template = 'qualBaseTemplate',
    ignore_loot_abundance = true,
    unmodified_lootstage = true,
    items = {
        { group = 'twitch_resources2' },
    },
}

LootData.containers.twitch_resources3 = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'SupplyDrops/open_supply_crate',
    sound_close = 'SupplyDrops/close_supply_crate',
    open_time = 0.25,
    destroy_on_close = 'true',
    loot_quality_template = 'qualBaseTemplate',
    ignore_loot_abundance = true,
    unmodified_lootstage = true,
    items = {
        { group = 'twitch_resources3' },
    },
}

LootData.containers.twitch_builder_box1 = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'SupplyDrops/open_supply_crate',
    sound_close = 'SupplyDrops/close_supply_crate',
    open_time = 0.25,
    destroy_on_close = 'true',
    loot_quality_template = 'qualBaseTemplate',
    ignore_loot_abundance = true,
    unmodified_lootstage = true,
    items = {
        { group = 'twitch_builder_box1' },
    },
}

LootData.containers.twitch_builder_box2 = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'SupplyDrops/open_supply_crate',
    sound_close = 'SupplyDrops/close_supply_crate',
    open_time = 0.25,
    destroy_on_close = 'true',
    loot_quality_template = 'qualBaseTemplate',
    ignore_loot_abundance = true,
    unmodified_lootstage = true,
    items = {
        { group = 'twitch_builder_box2' },
    },
}

LootData.containers.twitch_builder_box3 = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'SupplyDrops/open_supply_crate',
    sound_close = 'SupplyDrops/close_supply_crate',
    open_time = 0.25,
    destroy_on_close = 'true',
    loot_quality_template = 'qualBaseTemplate',
    ignore_loot_abundance = true,
    unmodified_lootstage = true,
    items = {
        { group = 'twitch_builder_box3' },
    },
}

LootData.containers.twitch_farmer_box1 = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'SupplyDrops/open_supply_crate',
    sound_close = 'SupplyDrops/close_supply_crate',
    open_time = 0.25,
    destroy_on_close = 'true',
    loot_quality_template = 'qualBaseTemplate',
    ignore_loot_abundance = true,
    unmodified_lootstage = true,
    items = {
        { group = 'twitch_farmer_box1' },
    },
}

LootData.containers.twitch_farmer_box2 = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'SupplyDrops/open_supply_crate',
    sound_close = 'SupplyDrops/close_supply_crate',
    open_time = 0.25,
    destroy_on_close = 'true',
    loot_quality_template = 'qualBaseTemplate',
    ignore_loot_abundance = true,
    unmodified_lootstage = true,
    items = {
        { group = 'twitch_farmer_box2' },
    },
}

LootData.containers.twitch_ammo0 = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'SupplyDrops/open_supply_crate',
    sound_close = 'SupplyDrops/close_supply_crate',
    open_time = 0.25,
    destroy_on_close = 'true',
    loot_quality_template = 'qualBaseTemplate',
    ignore_loot_abundance = true,
    unmodified_lootstage = true,
    items = {
        { group = 'twitch_ammo0' },
    },
}

LootData.containers.twitch_ammo1 = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'SupplyDrops/open_supply_crate',
    sound_close = 'SupplyDrops/close_supply_crate',
    open_time = 0.25,
    destroy_on_close = 'true',
    loot_quality_template = 'qualBaseTemplate',
    ignore_loot_abundance = true,
    unmodified_lootstage = true,
    items = {
        { group = 'twitch_ammo1' },
    },
}

LootData.containers.twitch_ammo2 = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'SupplyDrops/open_supply_crate',
    sound_close = 'SupplyDrops/close_supply_crate',
    open_time = 0.25,
    destroy_on_close = 'true',
    loot_quality_template = 'qualBaseTemplate',
    ignore_loot_abundance = true,
    unmodified_lootstage = true,
    items = {
        { group = 'twitch_ammo2' },
    },
}

LootData.containers.twitch_ammo3 = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'SupplyDrops/open_supply_crate',
    sound_close = 'SupplyDrops/close_supply_crate',
    open_time = 0.25,
    destroy_on_close = 'true',
    loot_quality_template = 'qualBaseTemplate',
    ignore_loot_abundance = true,
    unmodified_lootstage = true,
    items = {
        { group = 'twitch_ammo3' },
    },
}

LootData.containers.twitch_ammospecial0 = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'SupplyDrops/open_supply_crate',
    sound_close = 'SupplyDrops/close_supply_crate',
    open_time = 0.25,
    destroy_on_close = 'true',
    loot_quality_template = 'qualBaseTemplate',
    ignore_loot_abundance = true,
    unmodified_lootstage = true,
    items = {
        { group = 'twitch_ammospecial0' },
    },
}

LootData.containers.twitch_ammospecial1 = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'SupplyDrops/open_supply_crate',
    sound_close = 'SupplyDrops/close_supply_crate',
    open_time = 0.25,
    destroy_on_close = 'true',
    loot_quality_template = 'qualBaseTemplate',
    ignore_loot_abundance = true,
    unmodified_lootstage = true,
    items = {
        { group = 'twitch_ammospecial1' },
    },
}

LootData.containers.twitch_books1 = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'SupplyDrops/open_supply_crate',
    sound_close = 'SupplyDrops/close_supply_crate',
    open_time = 0.25,
    destroy_on_close = 'true',
    loot_quality_template = 'qualBaseTemplate',
    ignore_loot_abundance = true,
    unmodified_lootstage = true,
    items = {
        { group = 'twitch_books1' },
    },
}

LootData.containers.twitch_books2 = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'SupplyDrops/open_supply_crate',
    sound_close = 'SupplyDrops/close_supply_crate',
    open_time = 0.25,
    destroy_on_close = 'true',
    loot_quality_template = 'qualBaseTemplate',
    ignore_loot_abundance = true,
    unmodified_lootstage = true,
    items = {
        { group = 'twitch_books2' },
    },
}

LootData.containers.twitch_books3 = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'SupplyDrops/open_supply_crate',
    sound_close = 'SupplyDrops/close_supply_crate',
    open_time = 0.25,
    destroy_on_close = 'true',
    loot_quality_template = 'qualBaseTemplate',
    ignore_loot_abundance = true,
    unmodified_lootstage = true,
    items = {
        { group = 'twitch_books3' },
    },
}

LootData.containers.twitch_utilitysupplies1 = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'SupplyDrops/open_supply_crate',
    sound_close = 'SupplyDrops/close_supply_crate',
    open_time = 0.25,
    destroy_on_close = 'true',
    loot_quality_template = 'qualBaseTemplate',
    ignore_loot_abundance = true,
    unmodified_lootstage = true,
    items = {
        { group = 'twitch_utilitysupplies1' },
    },
}

LootData.containers.twitch_utilitysupplies2 = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'SupplyDrops/open_supply_crate',
    sound_close = 'SupplyDrops/close_supply_crate',
    open_time = 0.25,
    destroy_on_close = 'true',
    loot_quality_template = 'qualBaseTemplate',
    ignore_loot_abundance = true,
    unmodified_lootstage = true,
    items = {
        { group = 'twitch_utilitysupplies2' },
    },
}

LootData.containers.twitch_candysupplies = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'SupplyDrops/open_supply_crate',
    sound_close = 'SupplyDrops/close_supply_crate',
    open_time = 0.25,
    destroy_on_close = 'true',
    loot_quality_template = 'qualBaseTemplate',
    ignore_loot_abundance = true,
    unmodified_lootstage = true,
    items = {
        { group = 'twitch_candysupplies' },
    },
}

LootData.containers.twitch_treasuresupplies = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'SupplyDrops/open_supply_crate',
    sound_close = 'SupplyDrops/close_supply_crate',
    open_time = 0.25,
    destroy_on_close = 'true',
    loot_quality_template = 'qualBaseTemplate',
    ignore_loot_abundance = true,
    unmodified_lootstage = true,
    items = {
        { group = 'twitch_treasuresupplies' },
    },
}

LootData.containers.twitch_tier0armorplus = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'SupplyDrops/open_supply_crate',
    sound_close = 'SupplyDrops/close_supply_crate',
    open_time = 0.25,
    destroy_on_close = 'true',
    loot_quality_template = 'qualBaseTemplate',
    ignore_loot_abundance = true,
    unmodified_lootstage = true,
    items = {
        { group = 'twitch_tier0armorplus' },
    },
}

LootData.containers.twitch_tier1armorplus = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'SupplyDrops/open_supply_crate',
    sound_close = 'SupplyDrops/close_supply_crate',
    open_time = 0.25,
    destroy_on_close = 'true',
    loot_quality_template = 'qualBaseTemplate',
    ignore_loot_abundance = true,
    unmodified_lootstage = true,
    items = {
        { group = 'twitch_tier1armorplus' },
    },
}

LootData.containers.twitch_tier2armorplus = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'SupplyDrops/open_supply_crate',
    sound_close = 'SupplyDrops/close_supply_crate',
    open_time = 0.25,
    destroy_on_close = 'true',
    loot_quality_template = 'qualBaseTemplate',
    ignore_loot_abundance = true,
    unmodified_lootstage = true,
    items = {
        { group = 'twitch_tier2armorplus' },
    },
}

LootData.containers.twitch_foodanddrinkT0 = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'SupplyDrops/open_supply_crate',
    sound_close = 'SupplyDrops/close_supply_crate',
    open_time = 0.25,
    destroy_on_close = 'true',
    loot_quality_template = 'qualBaseTemplate',
    ignore_loot_abundance = true,
    unmodified_lootstage = true,
    items = {
        { group = 'twitch_foodanddrinkT0' },
    },
}

LootData.containers.twitch_foodanddrinkT1 = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'SupplyDrops/open_supply_crate',
    sound_close = 'SupplyDrops/close_supply_crate',
    open_time = 0.25,
    destroy_on_close = 'true',
    loot_quality_template = 'qualBaseTemplate',
    ignore_loot_abundance = true,
    unmodified_lootstage = true,
    items = {
        { group = 'twitch_foodanddrinkT1' },
    },
}

LootData.containers.twitch_foodanddrinkT2 = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'SupplyDrops/open_supply_crate',
    sound_close = 'SupplyDrops/close_supply_crate',
    open_time = 0.25,
    destroy_on_close = 'true',
    loot_quality_template = 'qualBaseTemplate',
    ignore_loot_abundance = true,
    unmodified_lootstage = true,
    items = {
        { group = 'twitch_foodanddrinkT2' },
    },
}

LootData.containers.twitch_foodanddrinkT3 = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'SupplyDrops/open_supply_crate',
    sound_close = 'SupplyDrops/close_supply_crate',
    open_time = 0.25,
    destroy_on_close = 'true',
    loot_quality_template = 'qualBaseTemplate',
    ignore_loot_abundance = true,
    unmodified_lootstage = true,
    items = {
        { group = 'twitch_foodanddrinkT3' },
    },
}

LootData.containers.twitch_bicycle = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'SupplyDrops/open_supply_crate',
    sound_close = 'SupplyDrops/close_supply_crate',
    open_time = 0.25,
    destroy_on_close = 'true',
    loot_quality_template = 'qualBaseTemplate',
    ignore_loot_abundance = true,
    unmodified_lootstage = true,
    items = {
        { group = 'twitch_bicycle' },
    },
}

LootData.containers.twitch_minibike = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'SupplyDrops/open_supply_crate',
    sound_close = 'SupplyDrops/close_supply_crate',
    open_time = 0.25,
    destroy_on_close = 'true',
    loot_quality_template = 'qualBaseTemplate',
    ignore_loot_abundance = true,
    unmodified_lootstage = true,
    items = {
        { group = 'twitch_minibike' },
    },
}

LootData.containers.twitch_motorcycle = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'SupplyDrops/open_supply_crate',
    sound_close = 'SupplyDrops/close_supply_crate',
    open_time = 0.25,
    destroy_on_close = 'true',
    loot_quality_template = 'qualBaseTemplate',
    ignore_loot_abundance = true,
    unmodified_lootstage = true,
    items = {
        { group = 'twitch_motorcycle' },
    },
}

LootData.containers.twitch_4x4 = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'SupplyDrops/open_supply_crate',
    sound_close = 'SupplyDrops/close_supply_crate',
    open_time = 0.25,
    destroy_on_close = 'true',
    loot_quality_template = 'qualBaseTemplate',
    ignore_loot_abundance = true,
    unmodified_lootstage = true,
    items = {
        { group = 'twitch_4x4' },
    },
}

LootData.containers.twitch_Gyro = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'SupplyDrops/open_supply_crate',
    sound_close = 'SupplyDrops/close_supply_crate',
    open_time = 0.25,
    destroy_on_close = 'true',
    loot_quality_template = 'qualBaseTemplate',
    ignore_loot_abundance = true,
    unmodified_lootstage = true,
    items = {
        { group = 'twitch_Gyro' },
    },
}

LootData.containers.twitch_explosivesT0 = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'SupplyDrops/open_supply_crate',
    sound_close = 'SupplyDrops/close_supply_crate',
    open_time = 0.25,
    destroy_on_close = 'true',
    loot_quality_template = 'qualBaseTemplate',
    ignore_loot_abundance = true,
    unmodified_lootstage = true,
    items = {
        { group = 'twitch_explosivesT0' },
    },
}

LootData.containers.twitch_explosivesT1 = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'SupplyDrops/open_supply_crate',
    sound_close = 'SupplyDrops/close_supply_crate',
    open_time = 0.25,
    destroy_on_close = 'true',
    loot_quality_template = 'qualBaseTemplate',
    ignore_loot_abundance = true,
    unmodified_lootstage = true,
    items = {
        { group = 'twitch_explosivesT1' },
    },
}

LootData.containers.twitch_explosivesT2 = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'SupplyDrops/open_supply_crate',
    sound_close = 'SupplyDrops/close_supply_crate',
    open_time = 0.25,
    destroy_on_close = 'true',
    loot_quality_template = 'qualBaseTemplate',
    ignore_loot_abundance = true,
    unmodified_lootstage = true,
    items = {
        { group = 'twitch_explosivesT2' },
    },
}

LootData.containers.twitch_explosivesT3 = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'SupplyDrops/open_supply_crate',
    sound_close = 'SupplyDrops/close_supply_crate',
    open_time = 0.25,
    destroy_on_close = 'true',
    loot_quality_template = 'qualBaseTemplate',
    ignore_loot_abundance = true,
    unmodified_lootstage = true,
    items = {
        { group = 'twitch_explosivesT3' },
    },
}

LootData.containers.twitch_robo0 = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'SupplyDrops/open_supply_crate',
    sound_close = 'SupplyDrops/close_supply_crate',
    open_time = 0.25,
    destroy_on_close = 'true',
    loot_quality_template = 'qualBaseTemplate',
    ignore_loot_abundance = true,
    unmodified_lootstage = true,
    items = {
        { group = 'twitch_robo0' },
    },
}

LootData.containers.twitch_robo1 = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'SupplyDrops/open_supply_crate',
    sound_close = 'SupplyDrops/close_supply_crate',
    open_time = 0.25,
    destroy_on_close = 'true',
    loot_quality_template = 'qualBaseTemplate',
    ignore_loot_abundance = true,
    unmodified_lootstage = true,
    items = {
        { group = 'twitch_robo1' },
    },
}

LootData.containers.twitch_robo2 = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'SupplyDrops/open_supply_crate',
    sound_close = 'SupplyDrops/close_supply_crate',
    open_time = 0.25,
    destroy_on_close = 'true',
    loot_quality_template = 'qualBaseTemplate',
    ignore_loot_abundance = true,
    unmodified_lootstage = true,
    items = {
        { group = 'twitch_robo2' },
    },
}

LootData.containers.twitch_robo3 = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'SupplyDrops/open_supply_crate',
    sound_close = 'SupplyDrops/close_supply_crate',
    open_time = 0.25,
    destroy_on_close = 'true',
    loot_quality_template = 'qualBaseTemplate',
    ignore_loot_abundance = true,
    unmodified_lootstage = true,
    items = {
        { group = 'twitch_robo3' },
    },
}

LootData.containers.twitch_tier1mods = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'SupplyDrops/open_supply_crate',
    sound_close = 'SupplyDrops/close_supply_crate',
    open_time = 0.25,
    destroy_on_close = 'true',
    loot_quality_template = 'qualBaseTemplate',
    ignore_loot_abundance = true,
    unmodified_lootstage = true,
    items = {
        { group = 'twitch_tier1mods' },
    },
}

LootData.containers.twitch_tier2mods = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'SupplyDrops/open_supply_crate',
    sound_close = 'SupplyDrops/close_supply_crate',
    open_time = 0.25,
    destroy_on_close = 'true',
    loot_quality_template = 'qualBaseTemplate',
    ignore_loot_abundance = true,
    unmodified_lootstage = true,
    items = {
        { group = 'twitch_tier2mods' },
    },
}

LootData.containers.twitch_tier3mods = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'SupplyDrops/open_supply_crate',
    sound_close = 'SupplyDrops/close_supply_crate',
    open_time = 0.25,
    destroy_on_close = 'true',
    loot_quality_template = 'qualBaseTemplate',
    ignore_loot_abundance = true,
    unmodified_lootstage = true,
    items = {
        { group = 'twitch_tier3mods' },
    },
}

LootData.containers.twitch_electrical1 = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'SupplyDrops/open_supply_crate',
    sound_close = 'SupplyDrops/close_supply_crate',
    open_time = 0.25,
    destroy_on_close = 'true',
    loot_quality_template = 'qualBaseTemplate',
    ignore_loot_abundance = true,
    unmodified_lootstage = true,
    items = {
        { group = 'twitch_electrical1' },
    },
}

LootData.containers.twitch_electrical2 = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'SupplyDrops/open_supply_crate',
    sound_close = 'SupplyDrops/close_supply_crate',
    open_time = 0.25,
    destroy_on_close = 'true',
    loot_quality_template = 'qualBaseTemplate',
    ignore_loot_abundance = true,
    unmodified_lootstage = true,
    items = {
        { group = 'twitch_electrical2' },
    },
}

LootData.containers.twitch_vote_rewardsT1 = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'SupplyDrops/open_supply_crate',
    sound_close = 'SupplyDrops/close_supply_crate',
    open_time = 0.25,
    destroy_on_close = 'true',
    loot_quality_template = 'qualBaseTemplate',
    ignore_loot_abundance = true,
    unmodified_lootstage = true,
    items = {
        { group = 'twitch_T1_Rewards' },
    },
}

LootData.containers.twitch_vote_rewardsT2 = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'SupplyDrops/open_supply_crate',
    sound_close = 'SupplyDrops/close_supply_crate',
    open_time = 0.25,
    destroy_on_close = 'true',
    loot_quality_template = 'qualBaseTemplate',
    ignore_loot_abundance = true,
    unmodified_lootstage = true,
    items = {
        { group = 'twitch_T2_Rewards' },
    },
}

LootData.containers.twitch_vote_rewardsT3 = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'SupplyDrops/open_supply_crate',
    sound_close = 'SupplyDrops/close_supply_crate',
    open_time = 0.25,
    destroy_on_close = 'true',
    loot_quality_template = 'qualBaseTemplate',
    ignore_loot_abundance = true,
    unmodified_lootstage = true,
    items = {
        { group = 'twitch_T3_Rewards' },
    },
}

LootData.containers.twitch_vote_rewardsT4 = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'SupplyDrops/open_supply_crate',
    sound_close = 'SupplyDrops/close_supply_crate',
    open_time = 0.25,
    destroy_on_close = 'true',
    loot_quality_template = 'qualBaseTemplate',
    ignore_loot_abundance = true,
    unmodified_lootstage = true,
    items = {
        { group = 'twitch_T4_Rewards' },
    },
}

LootData.containers.twitch_home_run_rewardsT1 = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'SupplyDrops/open_supply_crate',
    sound_close = 'SupplyDrops/close_supply_crate',
    open_time = 0.25,
    destroy_on_close = 'true',
    loot_quality_template = 'qualBaseTemplate',
    ignore_loot_abundance = true,
    unmodified_lootstage = true,
    items = {
        { group = 'twitch_T1_Home_Run_Rewards' },
    },
}

LootData.containers.twitch_home_run_rewardsT2 = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'SupplyDrops/open_supply_crate',
    sound_close = 'SupplyDrops/close_supply_crate',
    open_time = 0.25,
    destroy_on_close = 'true',
    loot_quality_template = 'qualBaseTemplate',
    ignore_loot_abundance = true,
    unmodified_lootstage = true,
    items = {
        { group = 'twitch_T2_Home_Run_Rewards' },
    },
}

LootData.containers.twitch_home_run_rewardsT3 = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'SupplyDrops/open_supply_crate',
    sound_close = 'SupplyDrops/close_supply_crate',
    open_time = 0.25,
    destroy_on_close = 'true',
    loot_quality_template = 'qualBaseTemplate',
    ignore_loot_abundance = true,
    unmodified_lootstage = true,
    items = {
        { group = 'twitch_T3_Home_Run_Rewards' },
    },
}

LootData.containers.twitch_home_run_rewardsT4 = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'SupplyDrops/open_supply_crate',
    sound_close = 'SupplyDrops/close_supply_crate',
    open_time = 0.25,
    destroy_on_close = 'true',
    loot_quality_template = 'qualBaseTemplate',
    ignore_loot_abundance = true,
    unmodified_lootstage = true,
    items = {
        { group = 'twitch_T4_Home_Run_Rewards' },
    },
}

LootData.containers.twitch_home_run_rewardsT5 = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'SupplyDrops/open_supply_crate',
    sound_close = 'SupplyDrops/close_supply_crate',
    open_time = 0.25,
    destroy_on_close = 'true',
    loot_quality_template = 'qualBaseTemplate',
    ignore_loot_abundance = true,
    unmodified_lootstage = true,
    items = {
        { group = 'twitch_T5_Home_Run_Rewards' },
    },
}

LootData.containers.twitch_tier0pistol = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'SupplyDrops/open_supply_crate',
    sound_close = 'SupplyDrops/close_supply_crate',
    open_time = 0.25,
    destroy_on_close = 'true',
    loot_quality_template = 'qualBaseTemplate',
    ignore_loot_abundance = true,
    unmodified_lootstage = false,
    items = {
        { group = 'twitch_tier0pistol' },
    },
}

LootData.containers.twitch_repairkits = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'SupplyDrops/open_supply_crate',
    sound_close = 'SupplyDrops/close_supply_crate',
    open_time = 0.25,
    destroy_on_close = 'true',
    loot_quality_template = 'qualBaseTemplate',
    ignore_loot_abundance = true,
    unmodified_lootstage = false,
    items = {
        { group = 'twitch_repairkits' },
    },
}

LootData.containers.twitch_megacrush = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'SupplyDrops/open_supply_crate',
    sound_close = 'SupplyDrops/close_supply_crate',
    open_time = 0.25,
    destroy_on_close = 'true',
    loot_quality_template = 'qualBaseTemplate',
    ignore_loot_abundance = true,
    unmodified_lootstage = false,
    items = {
        { group = 'twitch_megacrush' },
    },
}

LootData.containers.twitch_pipebomb = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'SupplyDrops/open_supply_crate',
    sound_close = 'SupplyDrops/close_supply_crate',
    open_time = 0.25,
    destroy_on_close = 'true',
    loot_quality_template = 'qualBaseTemplate',
    ignore_loot_abundance = true,
    unmodified_lootstage = false,
    items = {
        { group = 'twitch_pipebomb' },
    },
}

LootData.containers.twitch_dynamite = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'SupplyDrops/open_supply_crate',
    sound_close = 'SupplyDrops/close_supply_crate',
    open_time = 0.25,
    destroy_on_close = 'true',
    loot_quality_template = 'qualBaseTemplate',
    ignore_loot_abundance = true,
    unmodified_lootstage = false,
    items = {
        { group = 'twitch_dynamite' },
    },
}

LootData.containers.twitch_molotov = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'SupplyDrops/open_supply_crate',
    sound_close = 'SupplyDrops/close_supply_crate',
    open_time = 0.25,
    destroy_on_close = 'true',
    loot_quality_template = 'qualBaseTemplate',
    ignore_loot_abundance = true,
    unmodified_lootstage = false,
    items = {
        { group = 'twitch_molotov' },
    },
}

LootData.containers.twitch_armorLumberjack = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'SupplyDrops/open_supply_crate',
    sound_close = 'SupplyDrops/close_supply_crate',
    open_time = 0.25,
    destroy_on_close = 'true',
    loot_quality_template = 'qualBaseTemplate',
    ignore_loot_abundance = true,
    unmodified_lootstage = false,
    items = {
        { group = 'twitch_armorLumberjack' },
    },
}

LootData.containers.twitch_armorPreacher = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'SupplyDrops/open_supply_crate',
    sound_close = 'SupplyDrops/close_supply_crate',
    open_time = 0.25,
    destroy_on_close = 'true',
    loot_quality_template = 'qualBaseTemplate',
    ignore_loot_abundance = true,
    unmodified_lootstage = false,
    items = {
        { group = 'twitch_armorPreacher' },
    },
}

LootData.containers.twitch_armorRogue = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'SupplyDrops/open_supply_crate',
    sound_close = 'SupplyDrops/close_supply_crate',
    open_time = 0.25,
    destroy_on_close = 'true',
    loot_quality_template = 'qualBaseTemplate',
    ignore_loot_abundance = true,
    unmodified_lootstage = false,
    items = {
        { group = 'twitch_armorRogue' },
    },
}

LootData.containers.twitch_armorAthletic = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'SupplyDrops/open_supply_crate',
    sound_close = 'SupplyDrops/close_supply_crate',
    open_time = 0.25,
    destroy_on_close = 'true',
    loot_quality_template = 'qualBaseTemplate',
    ignore_loot_abundance = true,
    unmodified_lootstage = false,
    items = {
        { group = 'twitch_armorAthletic' },
    },
}

LootData.containers.twitch_armorEnforcer = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'SupplyDrops/open_supply_crate',
    sound_close = 'SupplyDrops/close_supply_crate',
    open_time = 0.25,
    destroy_on_close = 'true',
    loot_quality_template = 'qualBaseTemplate',
    ignore_loot_abundance = true,
    unmodified_lootstage = false,
    items = {
        { group = 'twitch_armorEnforcer' },
    },
}

LootData.containers.twitch_armorFarmer = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'SupplyDrops/open_supply_crate',
    sound_close = 'SupplyDrops/close_supply_crate',
    open_time = 0.25,
    destroy_on_close = 'true',
    loot_quality_template = 'qualBaseTemplate',
    ignore_loot_abundance = true,
    unmodified_lootstage = false,
    items = {
        { group = 'twitch_armorFarmer' },
    },
}

LootData.containers.twitch_armorBiker = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'SupplyDrops/open_supply_crate',
    sound_close = 'SupplyDrops/close_supply_crate',
    open_time = 0.25,
    destroy_on_close = 'true',
    loot_quality_template = 'qualBaseTemplate',
    ignore_loot_abundance = true,
    unmodified_lootstage = false,
    items = {
        { group = 'twitch_armorBiker' },
    },
}

LootData.containers.twitch_armorScavenger = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'SupplyDrops/open_supply_crate',
    sound_close = 'SupplyDrops/close_supply_crate',
    open_time = 0.25,
    destroy_on_close = 'true',
    loot_quality_template = 'qualBaseTemplate',
    ignore_loot_abundance = true,
    unmodified_lootstage = false,
    items = {
        { group = 'twitch_armorScavenger' },
    },
}

LootData.containers.twitch_armorRanger = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'SupplyDrops/open_supply_crate',
    sound_close = 'SupplyDrops/close_supply_crate',
    open_time = 0.25,
    destroy_on_close = 'true',
    loot_quality_template = 'qualBaseTemplate',
    ignore_loot_abundance = true,
    unmodified_lootstage = false,
    items = {
        { group = 'twitch_armorRanger' },
    },
}

LootData.containers.twitch_armorCommando = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'SupplyDrops/open_supply_crate',
    sound_close = 'SupplyDrops/close_supply_crate',
    open_time = 0.25,
    destroy_on_close = 'true',
    loot_quality_template = 'qualBaseTemplate',
    ignore_loot_abundance = true,
    unmodified_lootstage = false,
    items = {
        { group = 'twitch_armorCommando' },
    },
}

LootData.containers.twitch_armorAssassin = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'SupplyDrops/open_supply_crate',
    sound_close = 'SupplyDrops/close_supply_crate',
    open_time = 0.25,
    destroy_on_close = 'true',
    loot_quality_template = 'qualBaseTemplate',
    ignore_loot_abundance = true,
    unmodified_lootstage = false,
    items = {
        { group = 'twitch_armorAssassin' },
    },
}

LootData.containers.twitch_armorMiner = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'SupplyDrops/open_supply_crate',
    sound_close = 'SupplyDrops/close_supply_crate',
    open_time = 0.25,
    destroy_on_close = 'true',
    loot_quality_template = 'qualBaseTemplate',
    ignore_loot_abundance = true,
    unmodified_lootstage = false,
    items = {
        { group = 'twitch_armorMiner' },
    },
}

LootData.containers.twitch_armorNomad = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'SupplyDrops/open_supply_crate',
    sound_close = 'SupplyDrops/close_supply_crate',
    open_time = 0.25,
    destroy_on_close = 'true',
    loot_quality_template = 'qualBaseTemplate',
    ignore_loot_abundance = true,
    unmodified_lootstage = false,
    items = {
        { group = 'twitch_armorNomad' },
    },
}

LootData.containers.twitch_armorNerd = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'SupplyDrops/open_supply_crate',
    sound_close = 'SupplyDrops/close_supply_crate',
    open_time = 0.25,
    destroy_on_close = 'true',
    loot_quality_template = 'qualBaseTemplate',
    ignore_loot_abundance = true,
    unmodified_lootstage = false,
    items = {
        { group = 'twitch_armorNerd' },
    },
}

LootData.containers.twitch_armorRaider = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'SupplyDrops/open_supply_crate',
    sound_close = 'SupplyDrops/close_supply_crate',
    open_time = 0.25,
    destroy_on_close = 'true',
    loot_quality_template = 'qualBaseTemplate',
    ignore_loot_abundance = true,
    unmodified_lootstage = false,
    items = {
        { group = 'twitch_armorRaider' },
    },
}

LootData.containers.twitch_pistol = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'SupplyDrops/open_supply_crate',
    sound_close = 'SupplyDrops/close_supply_crate',
    open_time = 0.25,
    destroy_on_close = 'true',
    loot_quality_template = 'qualBaseTemplate',
    ignore_loot_abundance = true,
    unmodified_lootstage = false,
    items = {
        { group = 'twitch_pistol' },
    },
}

LootData.containers.twitch_magnum = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'SupplyDrops/open_supply_crate',
    sound_close = 'SupplyDrops/close_supply_crate',
    open_time = 0.25,
    destroy_on_close = 'true',
    loot_quality_template = 'qualBaseTemplate',
    ignore_loot_abundance = true,
    unmodified_lootstage = false,
    items = {
        { group = 'twitch_magnum' },
    },
}

LootData.containers.twitch_desertVulture = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'SupplyDrops/open_supply_crate',
    sound_close = 'SupplyDrops/close_supply_crate',
    open_time = 0.25,
    destroy_on_close = 'true',
    loot_quality_template = 'qualBaseTemplate',
    ignore_loot_abundance = true,
    unmodified_lootstage = false,
    items = {
        { group = 'twitch_desertVulture' },
    },
}

LootData.containers.twitch_tier0machinegun = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'SupplyDrops/open_supply_crate',
    sound_close = 'SupplyDrops/close_supply_crate',
    open_time = 0.25,
    destroy_on_close = 'true',
    loot_quality_template = 'qualBaseTemplate',
    ignore_loot_abundance = true,
    unmodified_lootstage = false,
    items = {
        { group = 'twitch_tier0machinegun' },
    },
}

LootData.containers.twitch_AK47 = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'SupplyDrops/open_supply_crate',
    sound_close = 'SupplyDrops/close_supply_crate',
    open_time = 0.25,
    destroy_on_close = 'true',
    loot_quality_template = 'qualBaseTemplate',
    ignore_loot_abundance = true,
    unmodified_lootstage = false,
    items = {
        { group = 'twitch_AK47' },
    },
}

LootData.containers.twitch_TacticalAR = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'SupplyDrops/open_supply_crate',
    sound_close = 'SupplyDrops/close_supply_crate',
    open_time = 0.25,
    destroy_on_close = 'true',
    loot_quality_template = 'qualBaseTemplate',
    ignore_loot_abundance = true,
    unmodified_lootstage = false,
    items = {
        { group = 'twitch_TacticalAR' },
    },
}

LootData.containers.twitch_M60 = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'SupplyDrops/open_supply_crate',
    sound_close = 'SupplyDrops/close_supply_crate',
    open_time = 0.25,
    destroy_on_close = 'true',
    loot_quality_template = 'qualBaseTemplate',
    ignore_loot_abundance = true,
    unmodified_lootstage = false,
    items = {
        { group = 'twitch_M60' },
    },
}

LootData.containers.twitch_tier0shotgun = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'SupplyDrops/open_supply_crate',
    sound_close = 'SupplyDrops/close_supply_crate',
    open_time = 0.25,
    destroy_on_close = 'true',
    loot_quality_template = 'qualBaseTemplate',
    ignore_loot_abundance = true,
    unmodified_lootstage = false,
    items = {
        { group = 'twitch_tier0shotgun' },
    },
}

LootData.containers.twitch_doubleshotgun = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'SupplyDrops/open_supply_crate',
    sound_close = 'SupplyDrops/close_supply_crate',
    open_time = 0.25,
    destroy_on_close = 'true',
    loot_quality_template = 'qualBaseTemplate',
    ignore_loot_abundance = true,
    unmodified_lootstage = false,
    items = {
        { group = 'twitch_doubleshotgun' },
    },
}

LootData.containers.twitch_pumpshotgun = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'SupplyDrops/open_supply_crate',
    sound_close = 'SupplyDrops/close_supply_crate',
    open_time = 0.25,
    destroy_on_close = 'true',
    loot_quality_template = 'qualBaseTemplate',
    ignore_loot_abundance = true,
    unmodified_lootstage = false,
    items = {
        { group = 'twitch_pumpshotgun' },
    },
}

LootData.containers.twitch_autoshotgun = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'SupplyDrops/open_supply_crate',
    sound_close = 'SupplyDrops/close_supply_crate',
    open_time = 0.25,
    destroy_on_close = 'true',
    loot_quality_template = 'qualBaseTemplate',
    ignore_loot_abundance = true,
    unmodified_lootstage = false,
    items = {
        { group = 'twitch_autoshotgun' },
    },
}

LootData.containers.twitch_bowarrow = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'SupplyDrops/open_supply_crate',
    sound_close = 'SupplyDrops/close_supply_crate',
    open_time = 0.25,
    destroy_on_close = 'true',
    loot_quality_template = 'qualBaseTemplate',
    ignore_loot_abundance = true,
    unmodified_lootstage = false,
    items = {
        { group = 'twitch_bowarrow' },
    },
}

LootData.containers.twitch_woodenbow = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'SupplyDrops/open_supply_crate',
    sound_close = 'SupplyDrops/close_supply_crate',
    open_time = 0.25,
    destroy_on_close = 'true',
    loot_quality_template = 'qualBaseTemplate',
    ignore_loot_abundance = true,
    unmodified_lootstage = false,
    items = {
        { group = 'twitch_woodenbow' },
    },
}

LootData.containers.twitch_ironcrossbow = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'SupplyDrops/open_supply_crate',
    sound_close = 'SupplyDrops/close_supply_crate',
    open_time = 0.25,
    destroy_on_close = 'true',
    loot_quality_template = 'qualBaseTemplate',
    ignore_loot_abundance = true,
    unmodified_lootstage = false,
    items = {
        { group = 'twitch_ironcrossbow' },
    },
}

LootData.containers.twitch_compoundbow = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'SupplyDrops/open_supply_crate',
    sound_close = 'SupplyDrops/close_supply_crate',
    open_time = 0.25,
    destroy_on_close = 'true',
    loot_quality_template = 'qualBaseTemplate',
    ignore_loot_abundance = true,
    unmodified_lootstage = false,
    items = {
        { group = 'twitch_compoundbow' },
    },
}

LootData.containers.twitch_compoundcrossbow = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'SupplyDrops/open_supply_crate',
    sound_close = 'SupplyDrops/close_supply_crate',
    open_time = 0.25,
    destroy_on_close = 'true',
    loot_quality_template = 'qualBaseTemplate',
    ignore_loot_abundance = true,
    unmodified_lootstage = false,
    items = {
        { group = 'twitch_compoundcrossbow' },
    },
}

LootData.containers.twitch_762ammo = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'SupplyDrops/open_supply_crate',
    sound_close = 'SupplyDrops/close_supply_crate',
    open_time = 0.25,
    destroy_on_close = 'true',
    loot_quality_template = 'qualBaseTemplate',
    ignore_loot_abundance = true,
    unmodified_lootstage = false,
    items = {
        { group = 'twitch_762ammo' },
    },
}

LootData.containers.twitch_9mmammo = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'SupplyDrops/open_supply_crate',
    sound_close = 'SupplyDrops/close_supply_crate',
    open_time = 0.25,
    destroy_on_close = 'true',
    loot_quality_template = 'qualBaseTemplate',
    ignore_loot_abundance = true,
    unmodified_lootstage = false,
    items = {
        { group = 'twitch_9mmammo' },
    },
}

LootData.containers.twitch_shotgunammo = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'SupplyDrops/open_supply_crate',
    sound_close = 'SupplyDrops/close_supply_crate',
    open_time = 0.25,
    destroy_on_close = 'true',
    loot_quality_template = 'qualBaseTemplate',
    ignore_loot_abundance = true,
    unmodified_lootstage = false,
    items = {
        { group = 'twitch_shotgunammo' },
    },
}

LootData.containers.twitch_44magnumammo = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'SupplyDrops/open_supply_crate',
    sound_close = 'SupplyDrops/close_supply_crate',
    open_time = 0.25,
    destroy_on_close = 'true',
    loot_quality_template = 'qualBaseTemplate',
    ignore_loot_abundance = true,
    unmodified_lootstage = false,
    items = {
        { group = 'twitch_44magnumammo' },
    },
}

LootData.containers.twitch_bandage = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'SupplyDrops/open_supply_crate',
    sound_close = 'SupplyDrops/close_supply_crate',
    open_time = 0.25,
    destroy_on_close = 'true',
    loot_quality_template = 'qualBaseTemplate',
    ignore_loot_abundance = true,
    unmodified_lootstage = false,
    items = {
        { group = 'twitch_bandage' },
    },
}

LootData.containers.twitch_firstaidbandage = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'SupplyDrops/open_supply_crate',
    sound_close = 'SupplyDrops/close_supply_crate',
    open_time = 0.25,
    destroy_on_close = 'true',
    loot_quality_template = 'qualBaseTemplate',
    ignore_loot_abundance = true,
    unmodified_lootstage = false,
    items = {
        { group = 'twitch_firstaidbandage' },
    },
}

LootData.containers.twitch_firstaidkit = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'SupplyDrops/open_supply_crate',
    sound_close = 'SupplyDrops/close_supply_crate',
    open_time = 0.25,
    destroy_on_close = 'true',
    loot_quality_template = 'qualBaseTemplate',
    ignore_loot_abundance = true,
    unmodified_lootstage = false,
    items = {
        { group = 'twitch_firstaidkit' },
    },
}

LootData.containers.twitch_honey = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'SupplyDrops/open_supply_crate',
    sound_close = 'SupplyDrops/close_supply_crate',
    open_time = 0.25,
    destroy_on_close = 'true',
    loot_quality_template = 'qualBaseTemplate',
    ignore_loot_abundance = true,
    unmodified_lootstage = false,
    items = {
        { group = 'twitch_honey' },
    },
}

LootData.containers.twitch_bitonlyfoodsmall = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'SupplyDrops/open_supply_crate',
    sound_close = 'SupplyDrops/close_supply_crate',
    open_time = 0.25,
    destroy_on_close = 'true',
    loot_quality_template = 'qualBaseTemplate',
    ignore_loot_abundance = true,
    unmodified_lootstage = false,
    items = {
        { group = 'twitch_bitonlyfoodsmall' },
    },
}

LootData.containers.twitch_bitonlyfoodmedium = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'SupplyDrops/open_supply_crate',
    sound_close = 'SupplyDrops/close_supply_crate',
    open_time = 0.25,
    destroy_on_close = 'true',
    loot_quality_template = 'qualBaseTemplate',
    ignore_loot_abundance = true,
    unmodified_lootstage = false,
    items = {
        { group = 'twitch_bitonlyfoodmedium' },
    },
}

LootData.containers.twitch_bitonlyfoodlarge = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'SupplyDrops/open_supply_crate',
    sound_close = 'SupplyDrops/close_supply_crate',
    open_time = 0.25,
    destroy_on_close = 'true',
    loot_quality_template = 'qualBaseTemplate',
    ignore_loot_abundance = true,
    unmodified_lootstage = false,
    items = {
        { group = 'twitch_bitonlyfoodlarge' },
    },
}

LootData.containers.twitch_bitonlydrinksmall = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'SupplyDrops/open_supply_crate',
    sound_close = 'SupplyDrops/close_supply_crate',
    open_time = 0.25,
    destroy_on_close = 'true',
    loot_quality_template = 'qualBaseTemplate',
    ignore_loot_abundance = true,
    unmodified_lootstage = false,
    items = {
        { group = 'twitch_bitonlydrinksmall' },
    },
}

LootData.containers.twitch_bitonlydrinkmedium = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'SupplyDrops/open_supply_crate',
    sound_close = 'SupplyDrops/close_supply_crate',
    open_time = 0.25,
    destroy_on_close = 'true',
    loot_quality_template = 'qualBaseTemplate',
    ignore_loot_abundance = true,
    unmodified_lootstage = false,
    items = {
        { group = 'twitch_bitonlydrinkmedium' },
    },
}

LootData.containers.twitch_bitonlydrinklarge = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'SupplyDrops/open_supply_crate',
    sound_close = 'SupplyDrops/close_supply_crate',
    open_time = 0.25,
    destroy_on_close = 'true',
    loot_quality_template = 'qualBaseTemplate',
    ignore_loot_abundance = true,
    unmodified_lootstage = false,
    items = {
        { group = 'twitch_bitonlydrinklarge' },
    },
}

LootData.containers.twitch_bitonlytier0pistol = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'SupplyDrops/open_supply_crate',
    sound_close = 'SupplyDrops/close_supply_crate',
    open_time = 0.25,
    destroy_on_close = 'true',
    loot_quality_template = 'qualBaseTemplate',
    ignore_loot_abundance = true,
    unmodified_lootstage = false,
    items = {
        { group = 'twitch_tier0pistol' },
    },
}

LootData.containers.twitch_bitonlypistol = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'SupplyDrops/open_supply_crate',
    sound_close = 'SupplyDrops/close_supply_crate',
    open_time = 0.25,
    destroy_on_close = 'true',
    loot_quality_template = 'qualBaseTemplate',
    ignore_loot_abundance = true,
    unmodified_lootstage = false,
    items = {
        { group = 'twitch_pistol' },
    },
}

LootData.containers.twitch_bitonlymagnum = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'SupplyDrops/open_supply_crate',
    sound_close = 'SupplyDrops/close_supply_crate',
    open_time = 0.25,
    destroy_on_close = 'true',
    loot_quality_template = 'qualBaseTemplate',
    ignore_loot_abundance = true,
    unmodified_lootstage = false,
    items = {
        { group = 'twitch_magnum' },
    },
}

LootData.containers.twitch_bitonlydesertVulture = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'SupplyDrops/open_supply_crate',
    sound_close = 'SupplyDrops/close_supply_crate',
    open_time = 0.25,
    destroy_on_close = 'true',
    loot_quality_template = 'qualBaseTemplate',
    ignore_loot_abundance = true,
    unmodified_lootstage = false,
    items = {
        { group = 'twitch_desertVulture' },
    },
}

LootData.containers.twitch_bitonlytier0machinegun = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'SupplyDrops/open_supply_crate',
    sound_close = 'SupplyDrops/close_supply_crate',
    open_time = 0.25,
    destroy_on_close = 'true',
    loot_quality_template = 'qualBaseTemplate',
    ignore_loot_abundance = true,
    unmodified_lootstage = false,
    items = {
        { group = 'twitch_tier0machinegun' },
    },
}

LootData.containers.twitch_bitonlyAK47 = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'SupplyDrops/open_supply_crate',
    sound_close = 'SupplyDrops/close_supply_crate',
    open_time = 0.25,
    destroy_on_close = 'true',
    loot_quality_template = 'qualBaseTemplate',
    ignore_loot_abundance = true,
    unmodified_lootstage = false,
    items = {
        { group = 'twitch_AK47' },
    },
}

LootData.containers.twitch_bitonlyTacticalAR = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'SupplyDrops/open_supply_crate',
    sound_close = 'SupplyDrops/close_supply_crate',
    open_time = 0.25,
    destroy_on_close = 'true',
    loot_quality_template = 'qualBaseTemplate',
    ignore_loot_abundance = true,
    unmodified_lootstage = false,
    items = {
        { group = 'twitch_TacticalAR' },
    },
}

LootData.containers.twitch_bitonlyM60 = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'SupplyDrops/open_supply_crate',
    sound_close = 'SupplyDrops/close_supply_crate',
    open_time = 0.25,
    destroy_on_close = 'true',
    loot_quality_template = 'qualBaseTemplate',
    ignore_loot_abundance = true,
    unmodified_lootstage = false,
    items = {
        { group = 'twitch_M60' },
    },
}

LootData.containers.twitch_bitonlytier0rifle = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'SupplyDrops/open_supply_crate',
    sound_close = 'SupplyDrops/close_supply_crate',
    open_time = 0.25,
    destroy_on_close = 'true',
    loot_quality_template = 'qualBaseTemplate',
    ignore_loot_abundance = true,
    unmodified_lootstage = false,
    items = {
        { group = 'twitch_tier0rifle' },
    },
}

LootData.containers.twitch_bitonlyhuntingrifle = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'SupplyDrops/open_supply_crate',
    sound_close = 'SupplyDrops/close_supply_crate',
    open_time = 0.25,
    destroy_on_close = 'true',
    loot_quality_template = 'qualBaseTemplate',
    ignore_loot_abundance = true,
    unmodified_lootstage = false,
    items = {
        { group = 'twitch_huntingrifle' },
    },
}

LootData.containers.twitch_bitonlyleveractionrifle = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'SupplyDrops/open_supply_crate',
    sound_close = 'SupplyDrops/close_supply_crate',
    open_time = 0.25,
    destroy_on_close = 'true',
    loot_quality_template = 'qualBaseTemplate',
    ignore_loot_abundance = true,
    unmodified_lootstage = false,
    items = {
        { group = 'twitch_leveractionrifle' },
    },
}

LootData.containers.twitch_bitonlysniperrifle = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'SupplyDrops/open_supply_crate',
    sound_close = 'SupplyDrops/close_supply_crate',
    open_time = 0.25,
    destroy_on_close = 'true',
    loot_quality_template = 'qualBaseTemplate',
    ignore_loot_abundance = true,
    unmodified_lootstage = false,
    items = {
        { group = 'twitch_sniperrifle' },
    },
}

LootData.containers.twitch_bitonlytier0shotgun = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'SupplyDrops/open_supply_crate',
    sound_close = 'SupplyDrops/close_supply_crate',
    open_time = 0.25,
    destroy_on_close = 'true',
    loot_quality_template = 'qualBaseTemplate',
    ignore_loot_abundance = true,
    unmodified_lootstage = false,
    items = {
        { group = 'twitch_tier0shotgun' },
    },
}

LootData.containers.twitch_bitonlydoubleshotgun = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'SupplyDrops/open_supply_crate',
    sound_close = 'SupplyDrops/close_supply_crate',
    open_time = 0.25,
    destroy_on_close = 'true',
    loot_quality_template = 'qualBaseTemplate',
    ignore_loot_abundance = true,
    unmodified_lootstage = false,
    items = {
        { group = 'twitch_doubleshotgun' },
    },
}

LootData.containers.twitch_bitonlypumpshotgun = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'SupplyDrops/open_supply_crate',
    sound_close = 'SupplyDrops/close_supply_crate',
    open_time = 0.25,
    destroy_on_close = 'true',
    loot_quality_template = 'qualBaseTemplate',
    ignore_loot_abundance = true,
    unmodified_lootstage = false,
    items = {
        { group = 'twitch_pumpshotgun' },
    },
}

LootData.containers.twitch_bitonlyautoshotgun = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'SupplyDrops/open_supply_crate',
    sound_close = 'SupplyDrops/close_supply_crate',
    open_time = 0.25,
    destroy_on_close = 'true',
    loot_quality_template = 'qualBaseTemplate',
    ignore_loot_abundance = true,
    unmodified_lootstage = false,
    items = {
        { group = 'twitch_autoshotgun' },
    },
}

LootData.containers.twitch_bitonlybowarrow = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'SupplyDrops/open_supply_crate',
    sound_close = 'SupplyDrops/close_supply_crate',
    open_time = 0.25,
    destroy_on_close = 'true',
    loot_quality_template = 'qualBaseTemplate',
    ignore_loot_abundance = true,
    unmodified_lootstage = false,
    items = {
        { group = 'twitch_bowarrow' },
    },
}

LootData.containers.twitch_bitonlywoodenbow = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'SupplyDrops/open_supply_crate',
    sound_close = 'SupplyDrops/close_supply_crate',
    open_time = 0.25,
    destroy_on_close = 'true',
    loot_quality_template = 'qualBaseTemplate',
    ignore_loot_abundance = true,
    unmodified_lootstage = false,
    items = {
        { group = 'twitch_woodenbow' },
    },
}

LootData.containers.twitch_bitonlyironcrossbow = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'SupplyDrops/open_supply_crate',
    sound_close = 'SupplyDrops/close_supply_crate',
    open_time = 0.25,
    destroy_on_close = 'true',
    loot_quality_template = 'qualBaseTemplate',
    ignore_loot_abundance = true,
    unmodified_lootstage = false,
    items = {
        { group = 'twitch_ironcrossbow' },
    },
}

LootData.containers.twitch_bitonlycompoundbow = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'SupplyDrops/open_supply_crate',
    sound_close = 'SupplyDrops/close_supply_crate',
    open_time = 0.25,
    destroy_on_close = 'true',
    loot_quality_template = 'qualBaseTemplate',
    ignore_loot_abundance = true,
    unmodified_lootstage = false,
    items = {
        { group = 'twitch_compoundbow' },
    },
}

LootData.containers.twitch_bitonlycompoundcrossbow = {
    count = 1,
    size = { 6, 2 },
    sound_open = 'SupplyDrops/open_supply_crate',
    sound_close = 'SupplyDrops/close_supply_crate',
    open_time = 0.25,
    destroy_on_close = 'true',
    loot_quality_template = 'qualBaseTemplate',
    ignore_loot_abundance = true,
    unmodified_lootstage = false,
    items = {
        { group = 'twitch_compoundcrossbow' },
    },
}
