AdminFallback = {}

local BUILTIN = {
    { name = 'frameShapes:VariantHelper', label = 'Building Block', group = 'Building', stack = 500, quality = false, isBlock = true },
    { name = 'cobblestoneShapes:cube', label = 'Cobblestone Block', group = 'Building', stack = 500, quality = false, isBlock = true },
    { name = 'concreteShapes:cube', label = 'Concrete Block', group = 'Building', stack = 500, quality = false, isBlock = true },
    { name = 'steelShapes:cube', label = 'Steel Block', group = 'Building', stack = 500, quality = false, isBlock = true },
    { name = 'resourceWood', label = 'Wood', group = 'Resources', stack = 6000, quality = false },
    { name = 'resourceRockSmall', label = 'Small Stone', group = 'Resources', stack = 6000, quality = false },
    { name = 'resourceScrapIron', label = 'Iron', group = 'Resources', stack = 6000, quality = false },
    { name = 'resourceForgedIron', label = 'Forged Iron', group = 'Resources', stack = 500, quality = false },
    { name = 'resourceForgedSteel', label = 'Forged Steel', group = 'Resources', stack = 500, quality = false },
    { name = 'resourceCobblestones', label = 'Cobblestone Rocks', group = 'Resources', stack = 1000, quality = false },
    { name = 'resourceConcreteMix', label = 'Concrete Mix', group = 'Resources', stack = 1000, quality = false },
    { name = 'resourceClayLump', label = 'Clay Soil', group = 'Resources', stack = 6000, quality = false },
    { name = 'resourceScrapPolymers', label = 'Scrap Polymers', group = 'Resources', stack = 1000, quality = false },
    { name = 'resourceMechanicalParts', label = 'Mechanical Parts', group = 'Resources', stack = 1000, quality = false },
    { name = 'resourceElectricParts', label = 'Electrical Parts', group = 'Resources', stack = 1000, quality = false },
    { name = 'resourceCloth', label = 'Cloth Fragments', group = 'Resources', stack = 250, quality = false },
    { name = 'resourceLeather', label = 'Leather', group = 'Resources', stack = 250, quality = false },
    { name = 'resourceDuctTape', label = 'Duct Tape', group = 'Resources', stack = 500, quality = false },
    { name = 'resourceGlue', label = 'Glue', group = 'Resources', stack = 500, quality = false },
    { name = 'resourceOil', label = 'Oil', group = 'Resources', stack = 50, quality = false },
    { name = 'resourceRepairKit', label = 'Repair Kit', group = 'Resources', stack = 25, quality = false },
    { name = 'ammoGasCan', label = 'Gas Can', group = 'Resources', stack = 10000, quality = false },
    { name = 'meleeToolRepairT0StoneAxe', label = 'Stone Axe', group = 'Tools/Traps', stack = 1, quality = true },
    { name = 'meleeToolAxeT2SteelAxe', label = 'Steel Axe', group = 'Tools/Traps', stack = 1, quality = true },
    { name = 'meleeToolPickT2SteelPickaxe', label = 'Steel Pickaxe', group = 'Tools/Traps', stack = 1, quality = true },
    { name = 'meleeToolShovelT2SteelShovel', label = 'Steel Shovel', group = 'Tools/Traps', stack = 1, quality = true },
    { name = 'meleeToolRepairT3Nailgun', label = 'Nailgun', group = 'Tools/Traps', stack = 1, quality = true },
    { name = 'meleeToolSalvageT1Wrench', label = 'Wrench', group = 'Tools/Traps', stack = 1, quality = true },
    { name = 'meleeToolSalvageT2Ratchet', label = 'Ratchet', group = 'Tools/Traps', stack = 1, quality = true },
    { name = 'meleeToolSalvageT3ImpactDriver', label = 'Impact Driver', group = 'Tools/Traps', stack = 1, quality = true },
    { name = 'meleeToolAxeT3Chainsaw', label = 'Chainsaw', group = 'Tools/Traps', stack = 1, quality = true },
    { name = 'meleeToolPickT3Auger', label = 'Auger', group = 'Tools/Traps', stack = 1, quality = true },
    { name = 'meleeToolWireTool', label = 'Wire Tool', group = 'Tools/Traps', stack = 1, quality = false },
    { name = 'meleeToolFlashlight02', label = 'Flashlight', group = 'Tools/Traps', stack = 1, quality = false },
    { name = 'gunHandgunT1Pistol', label = 'Pistol', group = 'Ammo/Weapons', stack = 1, quality = true },
    { name = 'gunShotgunT1DoubleBarrel', label = 'Double Barrel Shotgun', group = 'Ammo/Weapons', stack = 1, quality = true },
    { name = 'gunMGT2TacticalAR', label = 'Tactical Assault Rifle', group = 'Ammo/Weapons', stack = 1, quality = true },
    { name = 'gunRifleT3SniperRifle', label = 'Sniper Rifle', group = 'Ammo/Weapons', stack = 1, quality = true },
    { name = 'meleeWpnBladeT3Machete', label = 'Machete', group = 'Ammo/Weapons', stack = 1, quality = true },
    { name = 'meleeWpnClubT3SteelClub', label = 'Steel Club', group = 'Ammo/Weapons', stack = 1, quality = true },
    { name = 'ammo9mmBulletBall', label = '9mm Ammo', group = 'Ammo/Weapons', stack = 300, quality = false },
    { name = 'ammo762mmBulletBall', label = '7.62mm Ammo', group = 'Ammo/Weapons', stack = 150, quality = false },
    { name = 'ammoShotgunShell', label = 'Shotgun Shell', group = 'Ammo/Weapons', stack = 150, quality = false },
    { name = 'foodCanChili', label = 'Can of Chili', group = 'Food/Cooking', stack = 10, quality = false },
    { name = 'foodBaconAndEggs', label = 'Bacon and Eggs', group = 'Food/Cooking', stack = 10, quality = false },
    { name = 'foodSteakAndPotato', label = 'Steak and Potato Meal', group = 'Food/Cooking', stack = 10, quality = false },
    { name = 'foodShamChowder', label = 'Sham Chowder', group = 'Food/Cooking', stack = 10, quality = false },
    { name = 'drinkJarBoiledWater', label = 'Water', group = 'Food/Cooking', stack = 10, quality = false },
    { name = 'drinkJarPureMineralWater', label = 'Mineral Water', group = 'Food/Cooking', stack = 10, quality = false },
    { name = 'drinkJarCoffee', label = 'Coffee', group = 'Food/Cooking', stack = 10, quality = false },
    { name = 'medicalBandage', label = 'Bandage', group = 'Science', stack = 10, quality = false },
    { name = 'medicalFirstAidBandage', label = 'First Aid Bandage', group = 'Science', stack = 5, quality = false },
    { name = 'medicalFirstAidKit', label = 'First Aid Kit', group = 'Science', stack = 5, quality = false },
    { name = 'medicalSplint', label = 'Splint', group = 'Science', stack = 5, quality = false },
    { name = 'medicalPlasterCast', label = 'Plaster Cast', group = 'Science', stack = 5, quality = false },
    { name = 'drugAntibiotics', label = 'Antibiotics', group = 'Science', stack = 10, quality = false },
    { name = 'drugPainkillers', label = 'Painkillers', group = 'Science', stack = 10, quality = false },
    { name = 'drugVitamins', label = 'Vitamins', group = 'Science', stack = 10, quality = false },
    { name = 'vehicleBicyclePlaceable', label = 'Bicycle', group = 'Decor/Miscellaneous', stack = 1, quality = false },
    { name = 'vehicleMinibikePlaceable', label = 'Minibike', group = 'Decor/Miscellaneous', stack = 1, quality = false },
    { name = 'vehicleMotorcyclePlaceable', label = 'Motorcycle', group = 'Decor/Miscellaneous', stack = 1, quality = false },
    { name = 'vehicleTruck4x4Placeable', label = '4x4 Truck', group = 'Decor/Miscellaneous', stack = 1, quality = false },
    { name = 'vehicleGyrocopterPlaceable', label = 'Gyrocopter', group = 'Decor/Miscellaneous', stack = 1, quality = false },
    { name = 'casinoCoin', label = 'Duke Casino Token', group = 'Decor/Miscellaneous', stack = 20000, quality = false },
}

local ORP_FILES = {
    'content/items/ammo.lua',
    'content/items/armor.lua',
    'content/items/backpack.lua',
    'content/items/book.lua',
    'content/items/clothing.lua',
    'content/items/drink.lua',
    'content/items/drug.lua',
    'content/items/food.lua',
    'content/items/gun.lua',
    'content/items/medical.lua',
    'content/items/melee.lua',
    'content/items/misc.lua',
    'content/items/mod.lua',
    'content/items/resource.lua',
    'content/items/schematic.lua',
    'content/items/thrown.lua',
    'content/items/tool.lua',
    'content/items/vehicle.lua',
}

local cachedCatalog = nil

local function parseOrpFile(text, seen, out)
    if type(text) ~= 'string' or text == '' then return end
    for itemName in text:gmatch("Item%s*%(%s*'([%w_%-:]+)'") do
        if not seen[itemName] then
            seen[itemName] = true
            out[#out + 1] = {
                name = itemName,
                label = itemName,
                icon = itemName,
                group = '',
                stack = 1,
                quality = false,
                isBlock = false,
                isDev = false,
                value = 0,
            }
        end
    end
end

function AdminFallback.getCatalog()
    if cachedCatalog then return cachedCatalog end
    local out = {}
    local seen = {}
    for _, it in ipairs(BUILTIN) do
        seen[it.name] = true
        out[#out + 1] = {
            name = it.name,
            label = it.label or it.name,
            icon = it.icon or it.name,
            group = it.group or '',
            stack = it.stack or 1,
            quality = it.quality == true,
            isBlock = it.isBlock == true,
            isDev = it.isDev == true,
            value = it.value or 0,
        }
    end
    local loader = rawget(_G, 'LoadResourceFile')
    if type(loader) == 'function' then
        for _, rel in ipairs(ORP_FILES) do
            local ok, content = pcall(loader, 'orp-items', rel)
            if ok and type(content) == 'string' then
                parseOrpFile(content, seen, out)
            end
        end
    end
    cachedCatalog = out
    return cachedCatalog
end
