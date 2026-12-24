LootData = LootData or {}
LootData.groups = LootData.groups or {}

LootData.groups.empty = {
    items = {
    },
}

LootData.groups.groupScrapCommon = {
    count = 1,
    items = {
        { item = 'resourceScrapLead', count = { 8, 20 } },
        { item = 'resourceScrapIron', count = { 8, 20 } },
    },
}

LootData.groups.groupScrapUncommon = {
    count = 1,
    items = {
        { item = 'resourceScrapBrass', count = { 40, 250 } },
    },
}

LootData.groups.groupScrapRare = {
    count = 1,
    items = {
        { item = 'resourceRadiator', count = 1 },
    },
}

LootData.groups.groupCraftingCommon = {
    count = 1,
    items = {
        { item = 'resourceCloth', count = { 1, 5 } },
        { item = 'resourceMetalPipe', count = { 1, 5 } },
        { item = 'resourceGlue', count = { 1, 2 } },
        { item = 'resourceScrapPolymers', count = { 1, 10 } },
        { item = 'resourceNail', count = { 1, 5 } },
    },
}

LootData.groups.groupCraftingUncommon = {
    count = 1,
    items = {
        { item = 'resourceSewingKit', count = { 1, 2 } },
        { item = 'resourceGunPowder', count = { 1, 10 } },
        { item = 'resourceDuctTape', count = { 1, 2 } },
        { item = 'resourceOil', count = { 1, 5 } },
        { item = 'resourceSpring', count = { 1, 2 } },
        { item = 'resourceHeadlight', count = { 1, 2 } },
        { item = 'resourceElectricParts', count = { 1, 2 } },
        { item = 'resourceMechanicalParts', count = { 1, 2 } },
        { item = 'resourceAcid', count = 1, loot_prob_template = 'low' },
    },
}

LootData.groups.groupCraftingRare = {
    count = 1,
    items = {
        { item = 'resourceForgedIron', count = { 5, 10 } },
        { item = 'resourceForgedSteel', count = { 5, 10 } },
    },
}

LootData.groups.groupBuildingCommon = {
    count = 1,
    items = {
        { item = 'resourceClayLump', count = { 10, 50 } },
        { item = 'resourceCrushedSand', count = { 10, 50 } },
        { item = 'resourceRockSmall', count = { 10, 50 } },
        { item = 'resourceWood', count = { 10, 50 } },
    },
}

LootData.groups.groupBuildingUncommon = {
    count = 1,
    items = {
        { item = 'resourceCobblestones', count = { 10, 50 } },
        { item = 'resourceCement', count = { 10, 50 } },
    },
}

LootData.groups.groupBuildingRare = {
    count = 1,
    items = {
        { item = 'resourceConcreteMix', count = { 20, 80 } },
        { item = 'resourceForgedSteel', count = { 1, 5 } },
    },
}

LootData.groups.groupTreasureMaps = {
    items = {
        { item = 'qt_taylor' },
        { item = 'qt_nickole' },
        { item = 'qt_stephan' },
        { item = 'qt_jennifer' },
        { item = 'qt_claude' },
        { item = 'qt_sarah' },
        { item = 'qt_raphael' },
    },
}

LootData.groups.groupT1Clothing = {
    abundance_type = 'Armor',
    items = {
        { item = 'clothingHeadT1' },
        { item = 'clothingOutfitT1' },
        { item = 'clothingHandsT1' },
        { item = 'clothingFeetT1' },
    },
}

LootData.groups.groupT2Clothing = {
    abundance_type = 'Armor',
    items = {
        { item = 'clothingHeadT2' },
        { item = 'clothingOutfitT2' },
        { item = 'clothingHandsT2' },
        { item = 'clothingFeetT2' },
    },
}

LootData.groups.groupT3Clothing = {
    abundance_type = 'Armor',
    items = {
        { item = 'clothingHeadT3' },
        { item = 'clothingOutfitT3' },
        { item = 'clothingHandsT3' },
        { item = 'clothingFeetT3' },
    },
}

LootData.groups.groupAllClothing = {
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupT1Clothing', loot_prob_template = 'ProbT0' },
        { group = 'groupT2Clothing', loot_prob_template = 'ProbT1Cap' },
        { group = 'groupT3Clothing', loot_prob_template = 'ProbT2Cap' },
    },
}

LootData.groups.groupArmorParts01 = {
    items = {
        { item = 'resourceCloth', count = { 1, 3 } },
        { item = 'resourceLeather', count = 1, loot_prob_template = 'med' },
        { item = 'armorParts', count = 1, loot_prob_template = 'veryLow' },
    },
}

LootData.groups.groupArmorParts02 = {
    items = {
        { group = 'groupAllClothing', count = 1, loot_prob_template = 'med' },
    },
}

LootData.groups.groupArmorParts03 = {
    items = {
        { item = 'resourceSewingKit', count = 1, loot_prob_template = 'low' },
        { item = 'resourceArmorCraftingKit', count = 1, loot_prob_template = 'low' },
        { item = 'resourceLegendaryParts', count = 1, loot_prob_template = 'veryLowDelayed' },
    },
}

LootData.groups.groupArmorParts = {
    count = 'all',
    items = {
        { group = 'groupArmorParts01', count = 1 },
        { group = 'groupArmorParts02', count = 1, force_prob = true, loot_prob_template = 'medLow' },
        { group = 'groupArmorParts03', count = 1, force_prob = true, loot_prob_template = 'low' },
    },
}

LootData.groups.groupArmorPartsChests = {
    items = {
        { item = 'resourceSewingKit', count = { 1, 3 }, loot_prob_template = 'low' },
        { item = 'armorParts', count = { 1, 3 }, loot_prob_template = 'low' },
        { item = 'resourceArmorCraftingKit', count = { 1, 2 }, loot_prob_template = 'veryLowDelayed' },
        { item = 'resourceLegendaryParts', count = { 1, 2 }, loot_prob_template = 'veryLowDelayed' },
    },
}

LootData.groups.groupAllArmor = {
    loot_quality_template = 'armorQualityTemplate',
    abundance_type = 'Armor',
    items = {
        { item = 'armorLumberjackHelmet' },
        { item = 'armorLumberjackOutfit' },
        { item = 'armorLumberjackGloves' },
        { item = 'armorLumberjackBoots' },
        { item = 'armorPreacherHelmet' },
        { item = 'armorPreacherOutfit' },
        { item = 'armorPreacherGloves' },
        { item = 'armorPreacherBoots' },
        { item = 'armorRogueHelmet' },
        { item = 'armorRogueOutfit' },
        { item = 'armorRogueGloves' },
        { item = 'armorRogueBoots' },
        { item = 'armorAthleticHelmet' },
        { item = 'armorAthleticOutfit' },
        { item = 'armorAthleticGloves' },
        { item = 'armorAthleticBoots' },
        { item = 'armorEnforcerHelmet' },
        { item = 'armorEnforcerOutfit' },
        { item = 'armorEnforcerGloves' },
        { item = 'armorEnforcerBoots' },
        { item = 'armorFarmerHelmet' },
        { item = 'armorFarmerOutfit' },
        { item = 'armorFarmerGloves' },
        { item = 'armorFarmerBoots' },
        { item = 'armorBikerHelmet' },
        { item = 'armorBikerOutfit' },
        { item = 'armorBikerGloves' },
        { item = 'armorBikerBoots' },
        { item = 'armorScavengerHelmet' },
        { item = 'armorScavengerOutfit' },
        { item = 'armorScavengerGloves' },
        { item = 'armorScavengerBoots' },
        { item = 'armorRangerHelmet' },
        { item = 'armorRangerOutfit' },
        { item = 'armorRangerGloves' },
        { item = 'armorRangerBoots' },
        { item = 'armorCommandoHelmet' },
        { item = 'armorCommandoOutfit' },
        { item = 'armorCommandoGloves' },
        { item = 'armorCommandoBoots' },
        { item = 'armorAssassinHelmet' },
        { item = 'armorAssassinOutfit' },
        { item = 'armorAssassinGloves' },
        { item = 'armorAssassinBoots' },
        { item = 'armorMinerHelmet' },
        { item = 'armorMinerOutfit' },
        { item = 'armorMinerGloves' },
        { item = 'armorMinerBoots' },
        { item = 'armorNomadHelmet' },
        { item = 'armorNomadOutfit' },
        { item = 'armorNomadGloves' },
        { item = 'armorNomadBoots' },
        { item = 'armorNerdHelmet' },
        { item = 'armorNerdOutfit' },
        { item = 'armorNerdGloves' },
        { item = 'armorNerdBoots' },
        { item = 'armorRaiderHelmet' },
        { item = 'armorRaiderOutfit' },
        { item = 'armorRaiderGloves' },
        { item = 'armorRaiderBoots' },
    },
}

LootData.groups.groupArmorScaled = {
    count = 'all',
    items = {
        { group = 'groupArmorParts', count = 1 },
        { group = 'groupAllArmor', force_prob = true, loot_prob_template = 'ProbT0Delayed' },
    },
}

LootData.groups.groupArmorChests = {
    count = 'all',
    items = {
        { group = 'groupArmorPartsChests', count = 1 },
        { group = 'groupAllArmor', force_prob = true, loot_prob_template = 'ProbT0Delayed' },
    },
}

LootData.groups.groupPlayerBackpacks = {
    loot_quality_template = 'armorQualityTemplate',
    abundance_type = 'Armor',
    items = {
        { item = 'backpackSmall', count = 1, loot_prob_template = 'ProbT1' },
        { item = 'backpackMedium', count = 1, loot_prob_template = 'ProbT2' },
        { item = 'backpackLarge', count = 1, loot_prob_template = 'ProbT3' },
    },
}

LootData.groups.groupAmmoRocket = {
    items = {
        { item = 'ammoRocketHE', count = 1 },
        { item = 'ammoRocketFrag', count = 1 },
    },
}

LootData.groups.groupWeaponsT0_DeadEye = {
    count = 'all',
    loot_quality_template = 'QLTemplateT0',
    items = {
        { item = 'gunRifleT0PipeRifle' },
    },
}

LootData.groups.groupWeaponsT1_DeadEye = {
    count = 'all',
    loot_quality_template = 'QLTemplateT1',
    items = {
        { item = 'gunRifleT1HuntingRifle' },
    },
}

LootData.groups.groupWeaponsT2_DeadEye = {
    count = 'all',
    loot_quality_template = 'QLTemplateT2',
    items = {
        { item = 'gunRifleT2LeverActionRifle' },
    },
}

LootData.groups.groupWeaponsT3_DeadEye = {
    count = 'all',
    loot_quality_template = 'QLTemplateT3',
    items = {
        { item = 'gunRifleT3SniperRifle' },
    },
}

LootData.groups.groupWeaponsT1_Demolitionist = {
    items = {
        { item = 'thrownAmmoMolotovCocktail', count = { 1, 3 } },
        { item = 'thrownAmmoPipeBomb', count = { 1, 4 } },
    },
}

LootData.groups.groupWeaponsT2_Demolitionist = {
    items = {
        { item = 'thrownDynamite', count = { 1, 3 } },
        { item = 'thrownGrenade', count = { 1, 3 } },
        { group = 'groupAmmoRocket', count = { 1, 2 }, prob = 0.3, tags = 'explosivesSkill' },
    },
}

LootData.groups.groupWeaponsT3_Demolitionist01 = {
    count = 'all',
    loot_quality_template = 'QLTemplateT3',
    items = {
        { item = 'gunExplosivesT3RocketLauncher' },
        { group = 'groupAmmoRocket' },
    },
}

LootData.groups.groupWeaponsT3_Demolitionist = {
    items = {
        { group = 'groupWeaponsT3_Demolitionist01', prob = 0.4, tags = 'explosivesSkill' },
        { group = 'groupAmmoRocket', count = { 1, 2 }, prob = 0.6, tags = 'explosivesSkill' },
        { item = 'thrownGrenadeContact', count = { 1, 3 } },
        { item = 'thrownTimedCharge', count = { 1, 3 } },
    },
}

LootData.groups.groupWeapons_Demolitionist = {
    items = {
        { group = 'groupWeaponsT1_Demolitionist', loot_prob_template = 'ProbT0', tags = 'explosivesSkill' },
        { group = 'groupWeaponsT2_Demolitionist', loot_prob_template = 'ProbT1', tags = 'explosivesSkill' },
        { group = 'groupWeaponsT2_Demolitionist', loot_prob_template = 'ProbT2', tags = 'explosivesSkill' },
        { item = 'gunExplosivesT3RocketLauncherParts', count = { 2, 5 }, loot_prob_template = 'ProbT2' },
        { group = 'groupWeaponsT3_Demolitionist', loot_prob_template = 'ProbT3', tags = 'explosivesSkill' },
    },
}

LootData.groups.groupWeapons_DemolitionistTPlus = {
    items = {
        { group = 'groupWeaponsT1_Demolitionist', loot_prob_template = 'ProbT0', tags = 'explosivesSkill' },
        { group = 'groupWeaponsT2_Demolitionist', loot_prob_template = 'ProbT1', tags = 'explosivesSkill' },
        { group = 'groupWeaponsT2_Demolitionist', loot_prob_template = 'ProbT2', tags = 'explosivesSkill' },
        { item = 'gunExplosivesT3RocketLauncherParts', count = { 2, 5 }, loot_prob_template = 'ProbT2' },
        { group = 'groupWeaponsT3_Demolitionist', loot_prob_template = 'ProbT3', tags = 'explosivesSkill' },
        { group = 'groupWeaponsT3_Demolitionist', loot_prob_template = 'ProbT3', tags = 'explosivesSkill' },
    },
}

LootData.groups.groupWeaponsT0_Boomstick = {
    count = 'all',
    loot_quality_template = 'QLTemplateT0',
    items = {
        { item = 'gunShotgunT0PipeShotgun' },
    },
}

LootData.groups.groupWeaponsT1_Boomstick = {
    count = 'all',
    loot_quality_template = 'QLTemplateT1',
    items = {
        { item = 'gunShotgunT1DoubleBarrel' },
    },
}

LootData.groups.groupWeaponsT2_Boomstick = {
    count = 'all',
    loot_quality_template = 'QLTemplateT2',
    items = {
        { item = 'gunShotgunT2PumpShotgun' },
    },
}

LootData.groups.groupWeaponsT3_Boomstick = {
    count = 'all',
    loot_quality_template = 'QLTemplateT3',
    items = {
        { item = 'gunShotgunT3AutoShotgun' },
    },
}

LootData.groups.groupWeaponsT0_Machinegunner = {
    count = 'all',
    loot_quality_template = 'QLTemplateT0',
    items = {
        { item = 'gunMGT0PipeMachineGun' },
    },
}

LootData.groups.groupWeaponsT1_Machinegunner = {
    count = 'all',
    loot_quality_template = 'QLTemplateT1',
    items = {
        { item = 'gunMGT1AK47' },
    },
}

LootData.groups.groupWeaponsT2_Machinegunner = {
    count = 'all',
    loot_quality_template = 'QLTemplateT2',
    items = {
        { item = 'gunMGT2TacticalAR' },
    },
}

LootData.groups.groupWeaponsT3_Machinegunner = {
    count = 'all',
    loot_quality_template = 'QLTemplateT3',
    items = {
        { item = 'gunMGT3M60' },
    },
}

LootData.groups.groupWeaponsT0_Archery = {
    loot_quality_template = 'QLTemplateT0',
    items = {
        { item = 'gunBowT0PrimitiveBow' },
    },
}

LootData.groups.groupWeaponsT1_Archery01 = {
    count = 'all',
    loot_quality_template = 'QLTemplateT1',
    items = {
        { item = 'gunBowT1WoodenBow' },
    },
}

LootData.groups.groupWeaponsT1_Archery02 = {
    count = 'all',
    loot_quality_template = 'QLTemplateT1',
    items = {
        { item = 'gunBowT1IronCrossbow' },
    },
}

LootData.groups.groupWeaponsT1_Archery = {
    items = {
        { group = 'groupWeaponsT1_Archery01' },
        { group = 'groupWeaponsT1_Archery02' },
    },
}

LootData.groups.groupWeaponsT3_Archery01 = {
    count = 'all',
    loot_quality_template = 'QLTemplateT2',
    items = {
        { item = 'gunBowT3CompoundBow' },
    },
}

LootData.groups.groupWeaponsT3_Archery02 = {
    count = 'all',
    loot_quality_template = 'QLTemplateT2',
    items = {
        { item = 'gunBowT3CompoundCrossbow' },
    },
}

LootData.groups.groupWeaponsT3_Archery = {
    items = {
        { group = 'groupWeaponsT3_Archery01' },
        { group = 'groupWeaponsT3_Archery02' },
    },
}

LootData.groups.groupWeaponsT0_Gunslinger = {
    count = 'all',
    loot_quality_template = 'QLTemplateT0',
    items = {
        { item = 'gunHandgunT0PipePistol' },
    },
}

LootData.groups.groupWeaponsT1_Gunslinger = {
    count = 'all',
    loot_quality_template = 'QLTemplateT1',
    items = {
        { item = 'gunHandgunT1Pistol' },
    },
}

LootData.groups.groupWeaponsT2_Gunslinger = {
    count = 'all',
    loot_quality_template = 'QLTemplateT2',
    items = {
        { item = 'gunHandgunT2Magnum44' },
    },
}

LootData.groups.groupWeaponsT3_Gunslinger01 = {
    count = 'all',
    loot_quality_template = 'QLTemplateT3',
    items = {
        { item = 'gunHandgunT3SMG5' },
    },
}

LootData.groups.groupWeaponsT3_Gunslinger02 = {
    count = 'all',
    loot_quality_template = 'QLTemplateT3',
    items = {
        { item = 'gunHandgunT3DesertVulture' },
    },
}

LootData.groups.groupWeaponsT3_Gunslinger = {
    items = {
        { group = 'groupWeaponsT3_Gunslinger01' },
        { group = 'groupWeaponsT3_Gunslinger02' },
    },
}

LootData.groups.groupWeaponsT0_Electrocutioner = {
    loot_quality_template = 'QLTemplateT0',
    items = {
        { item = 'meleeWpnBatonT0PipeBaton' },
    },
}

LootData.groups.groupWeaponsT1_TurretsSyndrome = {
    loot_quality_template = 'QLTemplateT1',
    items = {
        { item = 'gunBotT1JunkSledge' },
    },
}

LootData.groups.groupWeaponsT2_TurretsSyndrome = {
    loot_quality_template = 'QLTemplateT2',
    items = {
        { item = 'gunBotT2JunkTurret' },
    },
}

LootData.groups.groupWeaponsT3_TurretsSyndrome = {
    loot_quality_template = 'QLTemplateT3',
    items = {
        { item = 'gunBotT3JunkDrone' },
    },
}

LootData.groups.groupWeaponsT0_All = {
    items = {
        { group = 'groupWeaponsT0_Archery', tags = 'bowSkill' },
        { group = 'groupWeaponsT0_Gunslinger', tags = 'handgunSkill' },
        { group = 'groupWeaponsT0_Boomstick', tags = 'shotgunSkill' },
        { group = 'groupWeaponsT0_DeadEye', tags = 'rifleSkill' },
        { group = 'groupWeaponsT0_Machinegunner', tags = 'machinegunSkill' },
        { item = 'meleeWpnSpearT0StoneSpear' },
        { item = 'meleeWpnClubT0WoodenClub' },
        { item = 'meleeWpnSledgeT0StoneSledgehammer' },
        { item = 'meleeWpnKnucklesT0LeatherKnuckles' },
        { item = 'meleeWpnBladeT0BoneKnife' },
        { item = 'meleeWpnBatonT0PipeBaton' },
    },
}

LootData.groups.groupWeaponsT0_Melee = {
    loot_quality_template = 'QLTemplateT0',
    abundance_type = 'Melee',
    items = {
        { item = 'meleeWpnSpearT0StoneSpear' },
        { item = 'meleeWpnClubT0WoodenClub' },
        { item = 'meleeWpnSledgeT0StoneSledgehammer' },
        { item = 'meleeWpnKnucklesT0LeatherKnuckles' },
        { item = 'meleeWpnBladeT0BoneKnife' },
        { item = 'meleeWpnBatonT0PipeBaton' },
    },
}

LootData.groups.groupWeaponsT0_MeleeNoStone = {
    loot_quality_template = 'QLTemplateT0',
    abundance_type = 'Melee',
    items = {
        { item = 'meleeWpnKnucklesT0LeatherKnuckles' },
        { item = 'meleeWpnBladeT0BoneKnife' },
        { item = 'meleeWpnBatonT0PipeBaton' },
    },
}

LootData.groups.groupWeaponsT1_Melee = {
    loot_quality_template = 'QLTemplateT1',
    abundance_type = 'Melee',
    items = {
        { item = 'meleeWpnSpearT1IronSpear' },
        { item = 'meleeWpnClubT1BaseballBat' },
        { item = 'meleeWpnSledgeT1IronSledgehammer' },
        { item = 'meleeWpnKnucklesT1IronKnuckles' },
        { item = 'meleeWpnBladeT1HuntingKnife' },
    },
}

LootData.groups.groupWeaponsT2_Melee = {
    loot_quality_template = 'QLTemplateT2',
    abundance_type = 'Melee',
    items = {
        { item = 'meleeWpnSpearT3SteelSpear' },
        { item = 'meleeWpnClubT3SteelClub' },
        { item = 'meleeWpnSledgeT3SteelSledgehammer' },
        { item = 'meleeWpnKnucklesT3SteelKnuckles' },
        { item = 'meleeWpnBladeT3Machete' },
        { item = 'meleeWpnBatonT2StunBaton' },
    },
}

LootData.groups.groupWeapons_MeleeParts = {
    items = {
        { item = 'meleeWpnSpearT3SteelSpearParts', count = { 2, 5 } },
        { item = 'meleeWpnClubT3SteelClubParts', count = { 2, 5 } },
        { item = 'meleeWpnSledgeT3SteelSledgehammerParts', count = { 2, 5 } },
        { item = 'meleeWpnKnucklesT3SteelKnucklesParts', count = { 2, 5 } },
        { item = 'meleeWpnBladeT3MacheteParts', count = { 2, 5 } },
        { item = 'meleeWpnBatonT2StunBatonParts', count = { 2, 5 } },
    },
}

LootData.groups.groupWeaponsMeleeScaled = {
    abundance_type = 'Melee',
    items = {
        { group = 'groupWeaponsT0_Melee', loot_prob_template = 'ProbT0' },
        { group = 'groupWeaponsT1_Melee', loot_prob_template = 'ProbT1' },
        { group = 'groupWeapons_MeleeParts', loot_prob_template = 'ProbT1Cap' },
        { group = 'groupWeaponsT2_Melee', loot_prob_template = 'ProbT2Cap' },
    },
}

LootData.groups.groupWeaponsMeleeScaledTPlus = {
    abundance_type = 'Melee',
    items = {
        { group = 'groupWeaponsT0_Melee', loot_prob_template = 'ProbT0' },
        { group = 'groupWeaponsT1_Melee', loot_prob_template = 'ProbT1' },
        { group = 'groupWeapons_MeleeParts', loot_prob_template = 'ProbT1Cap' },
        { group = 'groupWeaponsT2_Melee', loot_prob_template = 'ProbT2Cap' },
        { group = 'groupWeaponsT2_Melee', loot_prob_template = 'ProbT2Cap' },
    },
}

LootData.groups.groupWeaponsMeleeScaledNoStone = {
    abundance_type = 'Melee',
    items = {
        { group = 'groupWeaponsT0_MeleeNoStone', loot_prob_template = 'ProbT0' },
        { group = 'groupWeaponsT1_Melee', loot_prob_template = 'ProbT1' },
        { group = 'groupWeapons_MeleeParts', loot_prob_template = 'ProbT1Cap' },
        { group = 'groupWeaponsT2_Melee', loot_prob_template = 'ProbT2Cap' },
    },
}

LootData.groups.groupWeaponsMeleeScaledNoParts = {
    abundance_type = 'Melee',
    items = {
        { group = 'groupWeaponsT0_Melee', loot_prob_template = 'ProbT0' },
        { group = 'groupWeaponsT1_Melee', loot_prob_template = 'ProbT1' },
        { group = 'groupWeaponsT2_Melee', loot_prob_template = 'ProbT2Cap' },
    },
}

LootData.groups.groupWeaponsT0_Ranged = {
    abundance_type = 'Ranged',
    items = {
        { group = 'groupWeaponsT0_Gunslinger', tags = 'handgunSkill' },
        { group = 'groupWeaponsT0_Boomstick', tags = 'shotgunSkill' },
        { group = 'groupWeaponsT0_DeadEye', tags = 'rifleSkill' },
        { group = 'groupWeaponsT0_Machinegunner', tags = 'machinegunSkill' },
        { group = 'groupWeaponsT0_Archery', tags = 'bowSkill' },
        { group = 'groupWeaponsT1_Demolitionist', tags = 'explosivesSkill' },
    },
}

LootData.groups.groupWeaponsT1_Ranged = {
    abundance_type = 'Ranged',
    items = {
        { group = 'groupWeaponsT1_DeadEye', tags = 'rifleSkill' },
        { group = 'groupWeaponsT1_Demolitionist', tags = 'explosivesSkill' },
        { group = 'groupWeaponsT1_Boomstick', tags = 'shotgunSkill' },
        { group = 'groupWeaponsT1_Machinegunner', tags = 'machinegunSkill' },
        { group = 'groupWeaponsT1_Archery', tags = 'bowSkill' },
        { group = 'groupWeaponsT1_Gunslinger', tags = 'handgunSkill' },
        { group = 'groupWeaponsT1_TurretsSyndrome', tags = 'roboticsSkill' },
    },
}

LootData.groups.groupWeaponsT2_Ranged = {
    abundance_type = 'Ranged',
    items = {
        { group = 'groupWeaponsT2_DeadEye', tags = 'rifleSkill' },
        { group = 'groupWeaponsT2_Demolitionist', tags = 'explosivesSkill' },
        { group = 'groupWeaponsT2_Boomstick', tags = 'shotgunSkill' },
        { group = 'groupWeaponsT2_Machinegunner', tags = 'machinegunSkill' },
        { group = 'groupWeaponsT3_Archery', tags = 'bowSkill' },
        { group = 'groupWeaponsT2_Gunslinger', tags = 'handgunSkill' },
        { group = 'groupWeaponsT2_TurretsSyndrome', tags = 'roboticsSkill' },
    },
}

LootData.groups.groupWeaponsT3_Ranged = {
    abundance_type = 'Ranged',
    items = {
        { group = 'groupWeaponsT3_DeadEye', tags = 'rifleSkill' },
        { group = 'groupWeaponsT3_Demolitionist', tags = 'explosivesSkill' },
        { group = 'groupWeaponsT3_Boomstick', tags = 'shotgunSkill' },
        { group = 'groupWeaponsT3_Machinegunner', tags = 'machinegunSkill' },
        { group = 'groupWeaponsT3_Archery', tags = 'bowSkill' },
        { group = 'groupWeaponsT3_Gunslinger', tags = 'handgunSkill' },
        { group = 'groupWeaponsT3_TurretsSyndrome', tags = 'roboticsSkill' },
    },
}

LootData.groups.groupWeapons_RangedParts = {
    items = {
        { item = 'gunMGT1AK47Parts', count = { 1, 4 } },
        { item = 'gunHandgunT1PistolParts', count = { 1, 4 } },
        { item = 'gunBowT1WoodenBowParts', count = { 1, 4 } },
        { item = 'gunRifleT1HuntingRifleParts', count = { 1, 4 } },
        { item = 'gunShotgunT1DoubleBarrelParts', count = { 1, 4 } },
        { item = 'gunExplosivesT3RocketLauncherParts', count = { 1, 4 } },
        { item = 'gunBotRoboticsParts', count = { 1, 4 } },
    },
}

LootData.groups.groupWeaponsRangedScaled = {
    items = {
        { group = 'groupWeaponsT0_Ranged', loot_prob_template = 'ProbT0' },
        { group = 'groupWeaponsT1_Ranged', loot_prob_template = 'ProbT1' },
        { group = 'groupWeapons_RangedParts', loot_prob_template = 'ProbT1Cap' },
        { group = 'groupWeaponsT2_Ranged', loot_prob_template = 'ProbT2' },
        { group = 'groupWeaponsT3_Ranged', loot_prob_template = 'ProbT3' },
    },
}

LootData.groups.groupWeaponsRangedScaledTPlus = {
    items = {
        { group = 'groupWeaponsT0_Ranged', loot_prob_template = 'ProbT0' },
        { group = 'groupWeaponsT1_Ranged', loot_prob_template = 'ProbT1' },
        { group = 'groupWeapons_RangedParts', loot_prob_template = 'ProbT1Cap' },
        { group = 'groupWeaponsT2_Ranged', loot_prob_template = 'ProbT2' },
        { group = 'groupWeaponsT3_Ranged', loot_prob_template = 'ProbT3' },
        { group = 'groupWeaponsT3_Ranged', loot_prob_template = 'ProbT3' },
    },
}

LootData.groups.groupWeaponsRangedScaledNoStone = {
    items = {
        { group = 'groupWeaponsT0_Ranged', loot_prob_template = 'ProbT0' },
        { group = 'groupWeaponsT1_Ranged', loot_prob_template = 'ProbT1' },
        { group = 'groupWeapons_RangedParts', loot_prob_template = 'ProbT1Cap' },
        { group = 'groupWeaponsT2_Ranged', loot_prob_template = 'ProbT2' },
        { group = 'groupWeaponsT3_Ranged', loot_prob_template = 'ProbT3' },
    },
}

LootData.groups.groupWeaponsRangedScaledNoParts = {
    items = {
        { group = 'groupWeaponsT0_Ranged', loot_prob_template = 'ProbT0' },
        { group = 'groupWeaponsT1_Ranged', loot_prob_template = 'ProbT1' },
        { group = 'groupWeaponsT2_Ranged', loot_prob_template = 'ProbT2' },
        { group = 'groupWeaponsT3_Ranged', loot_prob_template = 'ProbT3' },
    },
}

LootData.groups.groupWeaponsAllScaled = {
    items = {
        { group = 'groupWeaponsMeleeScaled', tags = 'spearSkill,clubSkill,sledgeSkill,knuckleSkill,bladeSkill,roboticsSkill' },
        { group = 'groupWeaponsRangedScaled', tags = 'rifleSkill,shotgunSkill,handgunSkill,machinegunSkill,bowSkill,explosivesSkill,roboticsSkill' },
    },
}

LootData.groups.groupWeaponsAllScaledTPlus = {
    items = {
        { group = 'groupWeaponsMeleeScaledTPlus', tags = 'spearSkill,clubSkill,sledgeSkill,knuckleSkill,bladeSkill,roboticsSkill' },
        { group = 'groupWeaponsRangedScaledTPlus', tags = 'rifleSkill,shotgunSkill,handgunSkill,machinegunSkill,bowSkill,explosivesSkill,roboticsSkill' },
    },
}

LootData.groups.groupWeaponsAllScaledNoStone = {
    items = {
        { group = 'groupWeaponsMeleeScaledNoStone', tags = 'spearSkill,clubSkill,sledgeSkill,knuckleSkill,bladeSkill,roboticsSkill' },
        { group = 'groupWeaponsRangedScaled', tags = 'rifleSkill,shotgunSkill,handgunSkill,machinegunSkill,bowSkill,explosivesSkill,roboticsSkill' },
    },
}

LootData.groups.groupWeaponsAllScaledNoParts = {
    items = {
        { group = 'groupWeaponsMeleeScaledNoParts', tags = 'spearSkill,clubSkill,sledgeSkill,knuckleSkill,bladeSkill,roboticsSkill' },
        { group = 'groupWeaponsRangedScaledNoParts', tags = 'rifleSkill,shotgunSkill,handgunSkill,machinegunSkill,bowSkill,explosivesSkill,roboticsSkill' },
    },
}

LootData.groups.dyes = {
    items = {
        { item = 'modDyeBrown' },
        { item = 'modDyeRed' },
        { item = 'modDyeOrange' },
        { item = 'modDyeYellow' },
        { item = 'modDyeGreen' },
        { item = 'modDyeBlue' },
        { item = 'modDyePurple' },
        { item = 'modDyeBlack' },
        { item = 'modDyePink' },
    },
}

LootData.groups.modMeleeT1 = {
    abundance_type = 'Melee',
    items = {
        { item = 'modMeleeGraveDigger' },
        { item = 'modMeleeSerratedBlade' },
        { item = 'modMeleeStructuralBrace' },
        { item = 'modMeleeWeightedHead' },
        { item = 'modMeleeWoodSplitter' },
    },
}

LootData.groups.modMeleeT2 = {
    abundance_type = 'Melee',
    items = {
        { item = 'modMeleeClubBurningShaft' },
        { item = 'modMeleeClubBarbedWire' },
        { item = 'modMeleeFortifyingGrip' },
        { item = 'modMeleeBunkerBuster' },
    },
}

LootData.groups.modMeleeT3 = {
    abundance_type = 'Melee',
    items = {
        { item = 'modMeleeClubMetalSpikes' },
        { item = 'modMeleeClubMetalChain' },
        { item = 'modMeleeErgonomicGrip' },
        { item = 'modMeleeDiamondTip' },
        { item = 'modMeleeTemperedBlade' },
        { item = 'modMeleeIronBreaker' },
        { item = 'modFuelTankSmall', loot_prob_template = 'ProbT3' },
        { item = 'modFuelTankLarge', loot_prob_template = 'ProbT3' },
    },
}

LootData.groups.modGunMeleeT2 = {
    items = {
        { group = 'modMeleeT1' },
        { group = 'modMeleeT2' },
    },
}

LootData.groups.modGunMeleeT3 = {
    items = {
        { group = 'modMeleeT3' },
        { item = 'modGunMeleeRadRemover', loot_prob_template = 'low' },
    },
}

LootData.groups.modGunT1 = {
    abundance_type = 'Ranged',
    items = {
        { item = 'modGunBipod' },
        { item = 'modGunChoke' },
        { item = 'modGunDuckbill' },
        { item = 'modGunFlashlight' },
        { item = 'modGunForegrip' },
        { item = 'modGunMagazineExtender' },
        { item = 'modGunMeleeTheHunter' },
        { item = 'modGunMuzzleBrake' },
        { item = 'modGunScopeSmall' },
        { item = 'modGunTriggerGroupSemi' },
        { item = 'modShotgunSawedOffBarrel' },
    },
}

LootData.groups.modGunT2 = {
    abundance_type = 'Ranged',
    items = {
        { item = 'modGunBarrelExtender' },
        { item = 'modGunCrippleEm' },
        { item = 'modGunBowArrowRest' },
        { item = 'modGunLaserSight' },
        { item = 'modGunReflexSight' },
        { item = 'modGunRetractingStock' },
        { item = 'modGunScopeMedium' },
        { item = 'modGunSoundSuppressorSilencer' },
        { item = 'modGunTriggerGroupBurst3' },
        { item = 'modGunShotgunTubeExtenderMagazine' },
    },
}

LootData.groups.modGunT3 = {
    abundance_type = 'Ranged',
    items = {
        { item = 'modGunBowPolymerString' },
        { item = 'modGunScopeLarge' },
        { item = 'modGunTriggerGroupAutomatic' },
        { item = 'modGunDrumMagazineExtender', loot_prob_template = 'med' },
    },
}

LootData.groups.modArmorT1 = {
    abundance_type = 'Armor',
    items = {
        { item = 'modArmorHelmetLight' },
        { item = 'modArmorPlatingBasic' },
        { item = 'modArmorStoragePocket' },
        { item = 'modArmorImprovedFittings' },
        { item = 'modArmorInsulatedLinerT1' },
    },
}

LootData.groups.modArmorT2 = {
    abundance_type = 'Armor',
    items = {
        { item = 'modArmorImpactBracing' },
        { item = 'modArmorPlatingReinforced' },
        { item = 'modArmorMuffledConnectors' },
        { item = 'modArmorDoubleStoragePocket' },
        { item = 'modArmorCustomizedFittings' },
        { item = 'modArmorInsulatedLinerT2' },
    },
}

LootData.groups.modArmorT3 = {
    abundance_type = 'Armor',
    items = {
        { item = 'modArmorBandolier' },
        { item = 'modArmorTripleStoragePocket' },
        { item = 'modArmorAdvancedMuffledConnectors' },
        { item = 'modArmorWaterPurifier' },
        { item = 'modArmorInsulatedLinerT3' },
    },
}

LootData.groups.groupModAllT1 = {
    items = {
        { group = 'modMeleeT1' },
        { group = 'modGunT1' },
        { group = 'modArmorT1', prob = 1.5 },
    },
}

LootData.groups.groupModAllT2 = {
    items = {
        { group = 'modMeleeT2' },
        { group = 'modGunMeleeT2' },
        { group = 'modGunT2' },
        { group = 'modArmorT2', prob = 2.2 },
    },
}

LootData.groups.groupModAllT3 = {
    items = {
        { group = 'modGunMeleeT3' },
        { group = 'modGunMeleeT3' },
        { group = 'modGunT3' },
        { group = 'modArmorT3', prob = 2.2 },
    },
}

LootData.groups.groupModAllT4 = {
    items = {
        { item = 'modArmorPerception' },
        { item = 'modArmorStrength' },
        { item = 'modArmorFortitude' },
        { item = 'modArmorAgility' },
        { item = 'modArmorIntellect' },
        { item = 'modArmorTreasureHunter' },
        { item = 'modArmorNightVision' },
        { item = 'modArmorCigar' },
    },
}

LootData.groups.groupModAllScaled = {
    items = {
        { group = 'groupModAllT1', prob = 0.4 },
        { group = 'groupModAllT2', prob = 0.3 },
        { group = 'groupModAllT3', prob = 0.2 },
        { group = 'groupModAllT4', prob = 0.1 },
    },
}

LootData.groups.groupWeaponModsT1 = {
    items = {
        { group = 'modMeleeT1' },
        { group = 'modGunT1' },
    },
}

LootData.groups.groupWeaponModsT2 = {
    items = {
        { group = 'modMeleeT2' },
        { group = 'modGunMeleeT2' },
        { group = 'modGunT2' },
    },
}

LootData.groups.groupWeaponModsT3 = {
    items = {
        { group = 'modGunMeleeT3' },
        { group = 'modGunMeleeT3' },
        { group = 'modGunT3' },
    },
}

LootData.groups.groupWeaponModsScaled = {
    items = {
        { group = 'groupWeaponModsT1', loot_prob_template = 'med' },
        { group = 'groupWeaponModsT2', loot_prob_template = 'med' },
        { group = 'groupWeaponModsT3', loot_prob_template = 'med' },
    },
}

LootData.groups.groupArmorModsScaled = {
    items = {
        { group = 'modArmorT1', loot_prob_template = 'med' },
        { group = 'modArmorT2', loot_prob_template = 'med' },
        { group = 'modArmorT3', loot_prob_template = 'med' },
        { group = 'groupModAllT4', loot_prob_template = 'low' },
    },
}

LootData.groups.groupHolidayGear = {
    loot_quality_template = 'armorQualityTemplate',
    items = {
        { item = 'meleeWpnClubT1CandyClub' },
        { item = 'meleeWpnBladeT1CandyKnife' },
        { item = 'armorSantaHatHelmet' },
    },
}

LootData.groups.groupGrills01 = {
    items = {
        { item = 'foodRottingFlesh', count = { 1, 3 }, loot_prob_template = 'high' },
        { item = 'resourceBone', count = { 1, 3 }, loot_prob_template = 'med' },
        { item = 'resourceCoal', count = { 1, 2 }, loot_prob_template = 'med' },
        { item = 'foodCharredMeat', count = { 1, 2 }, loot_prob_template = 'low' },
        { item = 'foodGrilledMeat', count = { 1, 2 }, loot_prob_template = 'veryLow' },
    },
}

LootData.groups.groupGrills = {
    items = {
        { group = 'groupGrills01', count = { 1, 2 }, tags = 'foodSkill' },
        { item = 'meleeWpnBladeT1HuntingKnife', loot_prob_template = 'veryLow' },
        { item = 'toolCookingGrill', loot_prob_template = 'veryLow', random_durability = false },
    },
}

LootData.groups.perkBooks = {
    abundance_type = 'Books',
    items = {
        { item = 'bookRangersArrowRecovery' },
        { item = 'bookRangersCripplingShot' },
        { item = 'bookRangersKnockdown' },
        { item = 'bookRangersFlamingArrows' },
        { item = 'bookRangersAPAmmo' },
        { item = 'bookRangersExplodingBolts' },
        { item = 'bookRangersForestGuide' },
        { item = 'bookSpearHunter1Damage' },
        { item = 'bookSpearHunter2Maintenance' },
        { item = 'bookSpearHunter3Bleed' },
        { item = 'bookSpearHunter4KillMove' },
        { item = 'bookSpearHunter5RapidStrike' },
        { item = 'bookSpearHunter6PenetratingShaft' },
        { item = 'bookSpearHunter7QuickStrike' },
        { item = 'bookHuntingJournalBears' },
        { item = 'bookHuntingJournalCoyotes' },
        { item = 'bookHuntingJournalDeer' },
        { item = 'bookHuntingJournalMountainLions' },
        { item = 'bookHuntingJournalVultures' },
        { item = 'bookHuntingJournalWolves' },
        { item = 'bookHuntingJournalSelfDefense' },
        { item = 'bookArtOfMiningLuckyStrike' },
        { item = 'bookArtOfMiningDiamondTools' },
        { item = 'bookArtOfMiningCoffee' },
        { item = 'bookArtOfMiningBlackStrap' },
        { item = 'bookArtOfMiningPallets' },
        { item = 'bookArtOfMiningAvalanche' },
        { item = 'bookArtOfMiningDamage' },
        { item = 'bookBatterUpFoulBalls' },
        { item = 'bookBatterUpBigHits' },
        { item = 'bookBatterUpStealingBases' },
        { item = 'bookBatterUpKnockdown' },
        { item = 'bookBatterUpSlowPitch' },
        { item = 'bookBatterUpMaintenance' },
        { item = 'bookBatterUpMetalChain' },
        { item = 'bookSledgeSagaKnockdown' },
        { item = 'bookSledgeSagaDegradation' },
        { item = 'bookSledgeSagaCrippledMorale' },
        { item = 'bookSledgeSagaPulverizingFinishers' },
        { item = 'bookSledgeSagaSavageReaper' },
        { item = 'bookSledgeSagaConcussiveStrike' },
        { item = 'bookSledgeSagaArmorCrusher' },
        { item = 'bookBarBrawling1BasicMoves' },
        { item = 'bookBarBrawling2DropABomb' },
        { item = 'bookBarBrawling3KillerInstinct' },
        { item = 'bookBarBrawling4FinishingMoves' },
        { item = 'bookBarBrawling5AdrenalineHealing' },
        { item = 'bookBarBrawling6RageMode' },
        { item = 'bookBarBrawling7BoozedUp' },
        { item = 'bookWasteTreasuresAcid' },
        { item = 'bookWasteTreasuresCloth' },
        { item = 'bookWasteTreasuresCoffins' },
        { item = 'bookWasteTreasuresDoors' },
        { item = 'bookWasteTreasuresHoney' },
        { item = 'bookWasteTreasuresSinks' },
        { item = 'bookWasteTreasuresWater' },
        { item = 'bookUrbanCombatAdrenalineRush' },
        { item = 'bookUrbanCombatCigar' },
        { item = 'bookUrbanCombatRoomClearing' },
        { item = 'bookUrbanCombatJumping' },
        { item = 'bookUrbanCombatLandMines' },
        { item = 'bookUrbanCombatLanding' },
        { item = 'bookUrbanCombatSneaking' },
        { item = 'bookNightStalkerArchery' },
        { item = 'bookNightStalkerBlades' },
        { item = 'bookNightStalkerSilentNight' },
        { item = 'bookNightStalkerSlumberParty' },
        { item = 'bookNightStalkerStealthDamage' },
        { item = 'bookNightStalkerThiefAdrenaline' },
        { item = 'bookNightStalkerTwilightThief' },
        { item = 'bookFiremansAlmanacSpeed' },
        { item = 'bookFiremansAlmanacAxes' },
        { item = 'bookFiremansAlmanacEquipment' },
        { item = 'bookFiremansAlmanacPrevention' },
        { item = 'bookFiremansAlmanacHarvest' },
        { item = 'bookFiremansAlmanacHeat' },
        { item = 'bookFiremansAlmanacMolotov' },
        { item = 'bookPistolPeteAPAmmo' },
        { item = 'bookPistolPeteDamage' },
        { item = 'bookPistolPeteHPAmmo' },
        { item = 'bookPistolPeteMaintenance' },
        { item = 'bookPistolPeteSteadyHand' },
        { item = 'bookPistolPeteSwissKnees' },
        { item = 'bookPistolPeteTakeAim' },
        { item = 'bookLuckyLooterAmmunition' },
        { item = 'bookLuckyLooterBooks' },
        { item = 'bookLuckyLooterBrass' },
        { item = 'bookLuckyLooterDukes' },
        { item = 'bookLuckyLooterFood' },
        { item = 'bookLuckyLooterLead' },
        { item = 'bookLuckyLooterMedical' },
        { item = 'bookEnforcerAPAmmo' },
        { item = 'bookEnforcerApparel' },
        { item = 'bookEnforcerCriminalPursuit' },
        { item = 'bookEnforcerHPAmmo' },
        { item = 'bookEnforcerDamage' },
        { item = 'bookEnforcerIntimidation' },
        { item = 'bookEnforcerPunks' },
        { item = 'bookShotgunMessiahBreachingSlugs' },
        { item = 'bookShotgunMessiahDamage' },
        { item = 'bookShotgunMessiahLimbShot' },
        { item = 'bookShotgunMessiahMaintenance' },
        { item = 'bookShotgunMessiahMagazine' },
        { item = 'bookShotgunMessiahPartyStarter' },
        { item = 'bookShotgunMessiahSlugs' },
        { item = 'bookGreatHeistAdrenalineFall' },
        { item = 'bookGreatHeistGoldRush' },
        { item = 'bookGreatHeistClaimed' },
        { item = 'bookGreatHeistGems' },
        { item = 'bookGreatHeistMotionDetection' },
        { item = 'bookGreatHeistSafes' },
        { item = 'bookGreatHeistSprintSneak' },
        { item = 'bookSniperAPAmmo' },
        { item = 'bookSniperControlledBreathing' },
        { item = 'bookSniperCripplingShot' },
        { item = 'bookSniperDamage' },
        { item = 'bookSniperHeadShot' },
        { item = 'bookSniperReload' },
        { item = 'bookSniperHPAmmo' },
        { item = 'bookAutoWeaponsDamage' },
        { item = 'bookAutoWeaponsRagdoll' },
        { item = 'bookAutoWeaponsMaintenance' },
        { item = 'bookAutoWeaponsRecoil' },
        { item = 'bookAutoWeaponsDrumMag' },
        { item = 'bookAutoWeaponsUncontrolledBurst' },
        { item = 'bookAutoWeaponsMachineGuns' },
        { item = 'bookTechJunkie1Damage' },
        { item = 'bookTechJunkie2Maintenance' },
        { item = 'bookTechJunkie3APAmmo' },
        { item = 'bookTechJunkie4Shells' },
        { item = 'bookTechJunkie5Repulsor' },
        { item = 'bookTechJunkie6BatonCharge' },
        { item = 'bookTechJunkie7Hydraulics' },
    },
}

LootData.groups.groupArtOfMiningBooks = {
    abundance_type = 'Books',
    items = {
        { item = 'bookRangersArrowRecovery' },
        { item = 'bookRangersCripplingShot' },
        { item = 'bookRangersKnockdown' },
        { item = 'bookRangersFlamingArrows' },
        { item = 'bookRangersAPAmmo' },
        { item = 'bookRangersExplodingBolts' },
        { item = 'bookRangersForestGuide' },
    },
}

LootData.groups.groupSpearHunterBooks = {
    abundance_type = 'Books',
    items = {
        { item = 'bookSpearHunter1Damage' },
        { item = 'bookSpearHunter2Maintenance' },
        { item = 'bookSpearHunter3Bleed' },
        { item = 'bookSpearHunter4KillMove' },
        { item = 'bookSpearHunter5RapidStrike' },
        { item = 'bookSpearHunter6PenetratingShaft' },
        { item = 'bookSpearHunter7QuickStrike' },
    },
}

LootData.groups.groupHuntingJournalBooks = {
    abundance_type = 'Books',
    items = {
        { item = 'bookHuntingJournalBears' },
        { item = 'bookHuntingJournalCoyotes' },
        { item = 'bookHuntingJournalDeer' },
        { item = 'bookHuntingJournalMountainLions' },
        { item = 'bookHuntingJournalVultures' },
        { item = 'bookHuntingJournalWolves' },
        { item = 'bookHuntingJournalSelfDefense' },
    },
}

LootData.groups.groupBatterUpBooks = {
    abundance_type = 'Books',
    items = {
        { item = 'bookBatterUpFoulBalls' },
        { item = 'bookBatterUpBigHits' },
        { item = 'bookBatterUpStealingBases' },
        { item = 'bookBatterUpKnockdown' },
        { item = 'bookBatterUpSlowPitch' },
        { item = 'bookBatterUpMaintenance' },
        { item = 'bookBatterUpMetalChain' },
    },
}

LootData.groups.groupSledgeSagaBooks = {
    abundance_type = 'Books',
    items = {
        { item = 'bookSledgeSagaKnockdown' },
        { item = 'bookSledgeSagaDegradation' },
        { item = 'bookSledgeSagaCrippledMorale' },
        { item = 'bookSledgeSagaPulverizingFinishers' },
        { item = 'bookSledgeSagaSavageReaper' },
        { item = 'bookSledgeSagaConcussiveStrike' },
        { item = 'bookSledgeSagaArmorCrusher' },
    },
}

LootData.groups.groupBarBrawlingBooks = {
    abundance_type = 'Books',
    items = {
        { item = 'bookBarBrawling1BasicMoves' },
        { item = 'bookBarBrawling2DropABomb' },
        { item = 'bookBarBrawling3KillerInstinct' },
        { item = 'bookBarBrawling4FinishingMoves' },
        { item = 'bookBarBrawling5AdrenalineHealing' },
        { item = 'bookBarBrawling6RageMode' },
        { item = 'bookBarBrawling7BoozedUp' },
    },
}

LootData.groups.groupWasteTreasuresBooks = {
    abundance_type = 'Books',
    items = {
        { item = 'bookWasteTreasuresHoney' },
        { item = 'bookWasteTreasuresCoffins' },
        { item = 'bookWasteTreasuresAcid' },
        { item = 'bookWasteTreasuresWater' },
        { item = 'bookWasteTreasuresDoors' },
        { item = 'bookWasteTreasuresCloth' },
        { item = 'bookWasteTreasuresSinks' },
    },
}

LootData.groups.groupUrbanCombatBooks = {
    abundance_type = 'Books',
    items = {
        { item = 'bookUrbanCombatAdrenalineRush' },
        { item = 'bookUrbanCombatCigar' },
        { item = 'bookUrbanCombatRoomClearing' },
        { item = 'bookUrbanCombatJumping' },
        { item = 'bookUrbanCombatLandMines' },
        { item = 'bookUrbanCombatLanding' },
        { item = 'bookUrbanCombatSneaking' },
    },
}

LootData.groups.groupNightStalkerBooks = {
    abundance_type = 'Books',
    items = {
        { item = 'bookNightStalkerArchery' },
        { item = 'bookNightStalkerBlades' },
        { item = 'bookNightStalkerSilentNight' },
        { item = 'bookNightStalkerSlumberParty' },
        { item = 'bookNightStalkerStealthDamage' },
        { item = 'bookNightStalkerThiefAdrenaline' },
        { item = 'bookNightStalkerTwilightThief' },
    },
}

LootData.groups.groupFiremansAlmanacBooks = {
    abundance_type = 'Books',
    items = {
        { item = 'bookFiremansAlmanacSpeed' },
        { item = 'bookFiremansAlmanacAxes' },
        { item = 'bookFiremansAlmanacEquipment' },
        { item = 'bookFiremansAlmanacPrevention' },
        { item = 'bookFiremansAlmanacHarvest' },
        { item = 'bookFiremansAlmanacHeat' },
        { item = 'bookFiremansAlmanacMolotov' },
    },
}

LootData.groups.groupPistolBooks = {
    abundance_type = 'Books',
    items = {
        { item = 'bookPistolPeteAPAmmo' },
        { item = 'bookPistolPeteDamage' },
        { item = 'bookPistolPeteHPAmmo' },
        { item = 'bookPistolPeteMaintenance' },
        { item = 'bookPistolPeteSteadyHand' },
        { item = 'bookPistolPeteSwissKnees' },
        { item = 'bookPistolPeteTakeAim' },
    },
}

LootData.groups.groupLuckyLooterBooks = {
    abundance_type = 'Books',
    items = {
        { item = 'bookLuckyLooterAmmunition' },
        { item = 'bookLuckyLooterBooks' },
        { item = 'bookLuckyLooterBrass' },
        { item = 'bookLuckyLooterDukes' },
        { item = 'bookLuckyLooterFood' },
        { item = 'bookLuckyLooterLead' },
        { item = 'bookLuckyLooterMedical' },
    },
}

LootData.groups.groupEnforcerBooks = {
    abundance_type = 'Books',
    items = {
        { item = 'bookEnforcerAPAmmo' },
        { item = 'bookEnforcerApparel' },
        { item = 'bookEnforcerCriminalPursuit' },
        { item = 'bookEnforcerHPAmmo' },
        { item = 'bookEnforcerDamage' },
        { item = 'bookEnforcerIntimidation' },
        { item = 'bookEnforcerPunks' },
    },
}

LootData.groups.groupShotgunMessiahBooks = {
    abundance_type = 'Books',
    items = {
        { item = 'bookShotgunMessiahBreachingSlugs' },
        { item = 'bookShotgunMessiahDamage' },
        { item = 'bookShotgunMessiahLimbShot' },
        { item = 'bookShotgunMessiahMaintenance' },
        { item = 'bookShotgunMessiahMagazine' },
        { item = 'bookShotgunMessiahPartyStarter' },
        { item = 'bookShotgunMessiahSlugs' },
    },
}

LootData.groups.groupGreatHeistBooks = {
    abundance_type = 'Books',
    items = {
        { item = 'bookGreatHeistAdrenalineFall' },
        { item = 'bookGreatHeistGoldRush' },
        { item = 'bookGreatHeistClaimed' },
        { item = 'bookGreatHeistGems' },
        { item = 'bookGreatHeistMotionDetection' },
        { item = 'bookGreatHeistSafes' },
        { item = 'bookGreatHeistSprintSneak' },
    },
}

LootData.groups.groupSniperBooks = {
    abundance_type = 'Books',
    items = {
        { item = 'bookSniperAPAmmo' },
        { item = 'bookSniperControlledBreathing' },
        { item = 'bookSniperCripplingShot' },
        { item = 'bookSniperDamage' },
        { item = 'bookSniperHeadShot' },
        { item = 'bookSniperReload' },
        { item = 'bookSniperHPAmmo' },
    },
}

LootData.groups.groupAutoWeaponsBooks = {
    abundance_type = 'Books',
    items = {
        { item = 'bookAutoWeaponsDamage' },
        { item = 'bookAutoWeaponsRagdoll' },
        { item = 'bookAutoWeaponsMaintenance' },
        { item = 'bookAutoWeaponsRecoil' },
        { item = 'bookAutoWeaponsDrumMag' },
        { item = 'bookAutoWeaponsUncontrolledBurst' },
        { item = 'bookAutoWeaponsMachineGuns' },
    },
}

LootData.groups.groupTechJunkieBooks = {
    abundance_type = 'Books',
    items = {
        { item = 'bookTechJunkie1Damage' },
        { item = 'bookTechJunkie2Maintenance' },
        { item = 'bookTechJunkie3APAmmo' },
        { item = 'bookTechJunkie4Shells' },
        { item = 'bookTechJunkie5Repulsor' },
        { item = 'bookTechJunkie6BatonCharge' },
        { item = 'bookTechJunkie7Hydraulics' },
    },
}

LootData.groups.skillMagazines = {
    abundance_type = 'Magazines',
    items = {
        { item = 'harvestingToolsSkillMagazine' },
        { item = 'repairToolsSkillMagazine' },
        { item = 'salvageToolsSkillMagazine' },
        { item = 'sledgehammersSkillMagazine' },
        { item = 'workstationSkillMagazine' },
        { item = 'bowsSkillMagazine' },
        { item = 'spearsSkillMagazine' },
        { item = 'bladesSkillMagazine' },
        { item = 'clubsSkillMagazine' },
        { item = 'handgunsSkillMagazine' },
        { item = 'shotgunsSkillMagazine' },
        { item = 'riflesSkillMagazine' },
        { item = 'machineGunsSkillMagazine' },
        { item = 'explosivesSkillMagazine' },
        { item = 'armorSkillMagazine' },
        { item = 'backpackSkillMagazine' },
        { item = 'medicalSkillMagazine' },
        { item = 'knucklesSkillMagazine' },
        { item = 'foodSkillMagazine' },
        { item = 'seedSkillMagazine' },
        { item = 'roboticsSkillMagazine' },
        { item = 'vehiclesSkillMagazine' },
        { item = 'electricianSkillMagazine' },
        { item = 'trapsSkillMagazine' },
    },
}

LootData.groups.groupQuestRewardSkillMagazinesAll01 = {
    count = 3,
    items = {
        { item = 'bowsSkillMagazine', count = 2 },
        { item = 'spearsSkillMagazine', count = 2 },
        { item = 'clubsSkillMagazine', count = 2 },
        { item = 'sledgehammersSkillMagazine', count = 2 },
        { item = 'harvestingToolsSkillMagazine', count = 2 },
        { item = 'knucklesSkillMagazine', count = 2 },
        { item = 'bladesSkillMagazine', count = 2 },
        { item = 'repairToolsSkillMagazine', count = 2 },
        { item = 'salvageToolsSkillMagazine', count = 2 },
        { item = 'handgunsSkillMagazine', count = 2 },
        { item = 'shotgunsSkillMagazine', count = 2 },
        { item = 'riflesSkillMagazine', count = 2 },
        { item = 'machineGunsSkillMagazine', count = 2 },
        { item = 'explosivesSkillMagazine', count = 2 },
        { item = 'armorSkillMagazine', count = 2 },
        { item = 'backpackSkillMagazine', count = 2 },
        { item = 'roboticsSkillMagazine', count = 2 },
        { item = 'workstationSkillMagazine', count = 2 },
        { item = 'medicalSkillMagazine', count = 2 },
        { item = 'foodSkillMagazine', count = 2 },
        { item = 'seedSkillMagazine', count = 2 },
        { item = 'vehiclesSkillMagazine', count = 2 },
        { item = 'electricianSkillMagazine', count = 2 },
        { item = 'trapsSkillMagazine', count = 2 },
    },
}

LootData.groups.groupQuestRewardSkillMagazinesAll = {
    count = 'all',
    items = {
        { group = 'groupQuestRewardSkillMagazinesAll01' },
    },
}

LootData.groups.groupChallengeRewardSkillMagazinesAll01 = {
    count = 1,
    items = {
        { item = 'bowsSkillMagazine', count = 2 },
        { item = 'spearsSkillMagazine', count = 2 },
        { item = 'clubsSkillMagazine', count = 2 },
        { item = 'sledgehammersSkillMagazine', count = 2 },
        { item = 'harvestingToolsSkillMagazine', count = 2 },
        { item = 'knucklesSkillMagazine', count = 2 },
        { item = 'bladesSkillMagazine', count = 2 },
        { item = 'repairToolsSkillMagazine', count = 2 },
        { item = 'salvageToolsSkillMagazine', count = 2 },
        { item = 'handgunsSkillMagazine', count = 2 },
        { item = 'shotgunsSkillMagazine', count = 2 },
        { item = 'riflesSkillMagazine', count = 2 },
        { item = 'machineGunsSkillMagazine', count = 2 },
        { item = 'explosivesSkillMagazine', count = 2 },
        { item = 'armorSkillMagazine', count = 2 },
        { item = 'backpackSkillMagazine', count = 2 },
        { item = 'roboticsSkillMagazine', count = 2 },
        { item = 'workstationSkillMagazine', count = 2 },
        { item = 'medicalSkillMagazine', count = 2 },
        { item = 'foodSkillMagazine', count = 2 },
        { item = 'seedSkillMagazine', count = 2 },
        { item = 'vehiclesSkillMagazine', count = 2 },
        { item = 'electricianSkillMagazine', count = 2 },
        { item = 'trapsSkillMagazine', count = 2 },
    },
}

LootData.groups.groupChallengeRewardSkillMagazinesAll = {
    count = 'all',
    abundance_type = 'Magazines',
    items = {
        { group = 'groupChallengeRewardSkillMagazinesAll01' },
    },
}

LootData.groups.weaponSkillMagazinesOnly = {
    abundance_type = 'Magazines',
    items = {
        { item = 'bowsSkillMagazine' },
        { item = 'spearsSkillMagazine' },
        { item = 'bladesSkillMagazine' },
        { item = 'clubsSkillMagazine' },
        { item = 'handgunsSkillMagazine' },
        { item = 'shotgunsSkillMagazine' },
        { item = 'riflesSkillMagazine' },
        { item = 'machineGunsSkillMagazine' },
        { item = 'explosivesSkillMagazine' },
        { item = 'knucklesSkillMagazine' },
        { item = 'roboticsSkillMagazine' },
    },
}

LootData.groups.groupMilitaryBooks = {
    abundance_type = 'Books',
    items = {
        { item = 'bookSniperAPAmmo' },
        { item = 'bookSniperControlledBreathing' },
        { item = 'bookSniperCripplingShot' },
        { item = 'bookSniperDamage' },
        { item = 'bookSniperHeadShot' },
        { item = 'bookSniperReload' },
        { item = 'bookSniperHPAmmo' },
        { item = 'bookAutoWeaponsDamage' },
        { item = 'bookAutoWeaponsRagdoll' },
        { item = 'bookAutoWeaponsMaintenance' },
        { item = 'bookAutoWeaponsRecoil' },
        { item = 'bookAutoWeaponsDrumMag' },
        { item = 'bookAutoWeaponsUncontrolledBurst' },
        { item = 'bookAutoWeaponsMachineGuns' },
        { item = 'bookShotgunMessiahBreachingSlugs' },
        { item = 'bookShotgunMessiahDamage' },
        { item = 'bookShotgunMessiahLimbShot' },
        { item = 'bookShotgunMessiahMaintenance' },
        { item = 'bookShotgunMessiahMagazine' },
        { item = 'bookShotgunMessiahPartyStarter' },
        { item = 'bookShotgunMessiahSlugs' },
        { item = 'bookPistolPeteAPAmmo' },
        { item = 'bookPistolPeteDamage' },
        { item = 'bookPistolPeteHPAmmo' },
        { item = 'bookPistolPeteMaintenance' },
        { item = 'bookPistolPeteSteadyHand' },
        { item = 'bookPistolPeteSwissKnees' },
        { item = 'bookPistolPeteTakeAim' },
        { item = 'bookUrbanCombatAdrenalineRush' },
        { item = 'bookUrbanCombatCigar' },
        { item = 'bookUrbanCombatRoomClearing' },
        { item = 'bookUrbanCombatJumping' },
        { item = 'bookUrbanCombatLandMines' },
        { item = 'bookUrbanCombatLanding' },
        { item = 'bookUrbanCombatSneaking' },
    },
}

LootData.groups.schematicsModsAndGeneralT0 = {
    items = {
        { item = 'modArmorImprovedFittingsSchematic' },
        { item = 'modArmorMuffledConnectorsSchematic' },
        { item = 'modArmorPlatingBasicSchematic' },
        { item = 'modArmorStoragePocketSchematic' },
        { item = 'modGunBarrelExtenderSchematic' },
        { item = 'modGunDuckbillSchematic' },
        { item = 'modGunFlashlightSchematic' },
        { item = 'modGunForegripSchematic' },
        { item = 'modGunMeleeTheHunterSchematic' },
        { item = 'modGunRetractingStockSchematic' },
        { item = 'modGunScopeSmallSchematic' },
        { item = 'modGunTriggerGroupSemiSchematic' },
        { item = 'modMeleeClubBurningShaftSchematic' },
        { item = 'modMeleeErgonomicGripSchematic' },
        { item = 'modMeleeGraveDiggerSchematic' },
        { item = 'modMeleeStructuralBraceSchematic' },
        { item = 'modMeleeTemperedBladeSchematic' },
        { item = 'modMeleeWeightedHeadSchematic' },
        { item = 'modMeleeWoodSplitterSchematic' },
        { item = 'modShotgunSawedOffBarrelSchematic' },
    },
}

LootData.groups.schematicsModsAndGeneralT1 = {
    items = {
        { item = 'modArmorBandolierSchematic' },
        { item = 'modArmorDoubleStoragePocketSchematic' },
        { item = 'modArmorHelmetLightSchematic' },
        { item = 'modFuelTankSmallSchematic' },
        { item = 'modGunBipodSchematic' },
        { item = 'modGunBowArrowRestSchematic' },
        { item = 'modGunChokeSchematic' },
        { item = 'modGunCrippleEmSchematic' },
        { item = 'modGunMagazineExtenderSchematic' },
        { item = 'modGunMuzzleBrakeSchematic' },
        { item = 'modGunReflexSightSchematic' },
        { item = 'modGunScopeMediumSchematic' },
        { item = 'modGunTriggerGroupBurst3Schematic' },
        { item = 'modMeleeBunkerBusterSchematic' },
        { item = 'modMeleeClubBarbedWireSchematic' },
        { item = 'modMeleeFortifyingGripSchematic' },
        { item = 'modMeleeIronBreakerSchematic' },
        { item = 'modMeleeSerratedBladeSchematic' },
    },
}

LootData.groups.schematicsModsAndGeneralT2 = {
    items = {
        { item = 'modArmorAdvancedMuffledConnectorsSchematic' },
        { item = 'modArmorCustomizedFittingsSchematic' },
        { item = 'modArmorImpactBracingSchematic' },
        { item = 'modArmorPlatingReinforcedSchematic' },
        { item = 'modArmorTripleStoragePocketSchematic' },
        { item = 'modArmorQuadStoragePocketSchematic', loot_prob_template = 'low' },
        { item = 'modArmorWaterPurifierSchematic' },
        { item = 'modFuelTankLargeSchematic' },
        { item = 'modGunBowPolymerStringSchematic' },
        { item = 'modGunLaserSightSchematic' },
        { item = 'modGunMeleeRadRemoverSchematic' },
        { item = 'modGunScopeLargeSchematic' },
        { item = 'modGunSoundSuppressorSilencerSchematic' },
        { item = 'modGunTriggerGroupAutomaticSchematic' },
        { item = 'modMeleeClubMetalSpikesSchematic' },
        { item = 'modRoboticDroneCargoModSchematic', loot_prob_template = 'med' },
        { item = 'modRoboticDroneMedicModSchematic', loot_prob_template = 'med' },
        { item = 'modRoboticDroneHeadlampModSchematic', loot_prob_template = 'med' },
        { item = 'modRoboticDroneArmorPlatingModSchematic', loot_prob_template = 'med' },
        { item = 'modRoboticDroneMoraleBoosterModSchematic', loot_prob_template = 'med' },
        { item = 'modRoboticDroneStunWeaponModSchematic', loot_prob_template = 'med' },
    },
}

LootData.groups.schematicsModsAndGeneralCommon = {
    abundance_type = 'Books',
    items = {
        { group = 'schematicsModsAndGeneralT0' },
        { group = 'schematicsModsAndGeneralT1', loot_prob_template = 'ProbT1Cap' },
        { group = 'schematicsModsAndGeneralT2', loot_prob_template = 'ProbT2Cap' },
    },
}

LootData.groups.schematicsModsAndGeneralRare = {
    abundance_type = 'Books',
    items = {
        { group = 'schematicsModsAndGeneralT1' },
        { group = 'schematicsModsAndGeneralT2', loot_prob_template = 'ProbT2Cap' },
    },
}

LootData.groups.vehicleModSchematics01 = {
    items = {
        { item = 'modVehicleOffRoadHeadlightsSchematic' },
        { item = 'modVehicleStorageSchematic' },
    },
}

LootData.groups.vehicleModSchematics02 = {
    items = {
        { item = 'modVehicleFuelSaverSchematic' },
        { item = 'modVehicleReserveFuelTankSchematic' },
    },
}

LootData.groups.vehicleModSchematics03 = {
    items = {
        { item = 'modVehicleExpandedSeatSchematic' },
        { item = 'modVehicleSuperChargerSchematic' },
        { item = 'modVehiclePlowSchematic' },
        { item = 'modVehicleArmorSchematic' },
    },
}

LootData.groups.vehicleModSchematics = {
    abundance_type = 'Books',
    items = {
        { group = 'vehicleModSchematics01' },
        { group = 'vehicleModSchematics02', loot_prob_template = 'ProbT1Cap' },
        { group = 'vehicleModSchematics03', loot_prob_template = 'ProbT2Cap' },
    },
}

LootData.groups.schematicsVehiclesT0 = {
    items = {
        { group = 'vehicleModSchematics01' },
    },
}

LootData.groups.schematicsVehiclesT1 = {
    items = {
        { group = 'vehicleModSchematics02' },
    },
}

LootData.groups.schematicsVehiclesT2 = {
    items = {
        { group = 'vehicleModSchematics03' },
    },
}

LootData.groups.schematicsVehiclesCommon = {
    abundance_type = 'Books',
    items = {
        { group = 'schematicsVehiclesT0' },
        { group = 'schematicsVehiclesT1', loot_prob_template = 'ProbT1Cap' },
        { group = 'schematicsVehiclesT2', loot_prob_template = 'ProbT2Cap' },
    },
}

LootData.groups.schematicsVehiclesRare = {
    abundance_type = 'Books',
    items = {
        { group = 'schematicsVehiclesT1' },
        { group = 'schematicsVehiclesT2', loot_prob_template = 'ProbT2Cap' },
    },
}

LootData.groups.rareFoodDrink = {
    items = {
        { item = 'drinkJarGrandpasAwesomeSauce' },
        { item = 'drinkJarGrandpasLearningElixir' },
        { item = 'drinkJarGrandpasMoonshine' },
        { item = 'foodShamChowder' },
        { item = 'foodHoboStew' },
        { item = 'drinkJarBlackStrapCoffee' },
        { item = 'drinkCanMegaCrush' },
    },
}

LootData.groups.booksAllScaled = {
    items = {
        { group = 'perkBooks', loot_prob_template = 'high', tags = 'sniperProb,spearHunterProb,huntingProb,wastelandProb,batterUpProb,sledgeSagaProb,artOfMiningProb,barBrawlingProb,autoWeaponsProb,rangersProb,pistolPeteProb,enforcerProb,urbanProb,nightStalkerProb,techJunkieProb,greatHeistProb,luckyProb' },
        { group = 'schematicsModsAndGeneralCommon', loot_prob_template = 'medHigh' },
        { group = 'schematicsVehiclesCommon', loot_prob_template = 'low' },
    },
}

LootData.groups.booksRareOnlyScaled = {
    items = {
        { group = 'schematicsModsAndGeneralRare', loot_prob_template = 'med' },
        { group = 'schematicsVehiclesRare', loot_prob_template = 'low' },
    },
}

LootData.groups.groupSchematicsAll = {
    items = {
        { group = 'schematicsModsAndGeneralCommon', loot_prob_template = 'med' },
        { group = 'schematicsVehiclesCommon', loot_prob_template = 'veryLow' },
    },
}

LootData.groups.groupRareElectrical = {
    loot_quality_template = 'QLTemplateT3',
    items = {
        { item = 'solarCell' },
        { item = 'solarbank' },
    },
}

LootData.groups.groupElectricalDevices = {
    items = {
        { item = 'resourceElectricParts', count = { 5, 10 }, loot_prob_template = 'high' },
        { item = 'electricwirerelay', count = { 5, 15 }, loot_prob_template = 'med' },
        { item = 'electrictimerrelay', count = { 1, 3 }, loot_prob_template = 'med' },
        { item = 'ceilingLight01_player', count = { 1, 6 }, loot_prob_template = 'med' },
        { item = 'switch', count = { 1, 3 }, loot_prob_template = 'med' },
        { item = 'speaker', count = 1, loot_prob_template = 'low' },
        { item = 'motionsensor', count = { 1, 2 }, loot_prob_template = 'low' },
        { item = 'pressureplate', count = { 1, 5 }, loot_prob_template = 'low' },
        { item = 'batterybank', loot_prob_template = 'veryLow' },
        { item = 'generatorbank', loot_prob_template = 'veryLow' },
        { item = 'electricianSkillMagazine', loot_prob_template = 'high' },
        { item = 'trapsSkillMagazine', count = 1, loot_prob_template = 'med' },
        { group = 'groupRareElectrical', loot_prob_template = 'med', tags = 'electricianSkill' },
    },
}

LootData.groups.cannedfood = {
    items = {
        { item = 'foodCanBeef' },
        { item = 'foodCanCatfood' },
        { item = 'foodCanChicken' },
        { item = 'foodCanChili' },
        { item = 'foodCanDogfood' },
        { item = 'foodCanSham' },
        { item = 'foodCanLamb' },
        { item = 'foodCanMiso' },
        { item = 'foodCanPasta' },
        { item = 'foodCanPeas' },
        { item = 'foodCanSalmon' },
        { item = 'foodCanSoup' },
        { item = 'foodCanStock' },
        { item = 'foodCanTuna' },
        { item = 'foodCanPears' },
        { item = 'foodCornMeal', count = { 3, 7 } },
    },
}

LootData.groups.groupDumpsterFood = {
    items = {
        { item = 'foodCanBeef' },
        { item = 'foodCanCatfood' },
        { item = 'foodCanChicken' },
        { item = 'foodCanChili' },
        { item = 'foodCanDogfood' },
        { item = 'foodCanSham' },
        { item = 'foodCanLamb' },
        { item = 'foodCanMiso' },
        { item = 'foodCanPasta' },
        { item = 'foodCanPeas' },
        { item = 'foodCanSalmon' },
        { item = 'foodCanSoup' },
        { item = 'foodCanStock' },
        { item = 'foodCanTuna' },
        { item = 'foodCanPears' },
        { item = 'foodRawMeat', count = { 1, 5 } },
        { item = 'foodEgg', count = { 1, 5 } },
        { item = 'drinkJarEmpty', count = 1 },
    },
}

LootData.groups.foodCandy = {
    items = {
        { item = 'drugAtomJunkies' },
        { item = 'drugCovertCats' },
        { item = 'drugEyeKandy' },
        { item = 'drugHackers' },
        { item = 'drugHealthBar' },
        { item = 'drugJailBreakers' },
        { item = 'drugNerdTats' },
        { item = 'drugOhShitzDrops' },
        { item = 'drugRockBusters' },
        { item = 'drugSkullCrushers' },
        { item = 'drugSugarButts' },
    },
}

LootData.groups.seeds = {
    items = {
        { item = 'plantedPotato1' },
        { item = 'plantedCoffee1' },
        { item = 'plantedCorn1' },
        { item = 'plantedBlueberry1' },
        { item = 'plantedGoldenrod1' },
        { item = 'plantedAloe1' },
        { item = 'plantedMushroom1' },
        { item = 'plantedYucca1' },
        { item = 'plantedHop1' },
        { item = 'plantedChrysanthemum1' },
        { item = 'plantedPumpkin1' },
    },
}

LootData.groups.seedsNoFlowers = {
    items = {
        { item = 'plantedPotato1', count = { 3, 5 } },
        { item = 'plantedCoffee1', count = { 3, 5 } },
        { item = 'plantedCorn1', count = { 3, 5 } },
        { item = 'plantedBlueberry1', count = { 3, 5 } },
        { item = 'plantedAloe1', count = { 3, 5 } },
        { item = 'plantedMushroom1', count = { 3, 5 } },
        { item = 'plantedYucca1', count = { 3, 5 } },
        { item = 'plantedHop1', count = { 3, 5 } },
        { item = 'plantedPumpkin1', count = { 3, 5 } },
    },
}

LootData.groups.groupWaterCooler = {
    items = {
        { item = 'resourceScrapPolymers', count = { 2, 4 }, loot_prob_template = 'high' },
        { item = 'drinkJarBoiledWater', count = 1, loot_prob_template = 'low' },
        { item = 'drinkJarPureMineralWater', count = 1, loot_prob_template = 'veryLow' },
    },
}

LootData.groups.rareOres = {
    items = {
        { item = 'resourceSilverNugget', count = { 1, 5 } },
        { item = 'resourceGoldNugget', count = { 1, 4 }, loot_prob_template = 'medLow' },
        { item = 'resourceRawDiamond', count = { 1, 3 }, loot_prob_template = 'veryLow' },
    },
}

LootData.groups.metalpipeScrap = {
    items = {
        { item = 'resourceScrapIron', count = { 1, 30 }, loot_prob_template = 'guaranteed' },
        { group = 'empty' },
    },
}

LootData.groups.metalpipe = {
    count = 'all',
    items = {
        { item = 'resourceMetalPipe' },
        { group = 'metalpipeScrap' },
    },
}

LootData.groups.workstationToolsScaled = {
    count = 1,
    items = {
        { item = 'toolAnvil', random_durability = false },
        { item = 'toolBellows', loot_prob_template = 'ProbT1Cap', random_durability = false },
        { item = 'toolForgeCrucible', loot_prob_template = 'ProbT1Cap' },
    },
}

LootData.groups.toolParts = {
    items = {
        { item = 'meleeToolAllSteelParts', count = { 1, 4 } },
        { item = 'meleeToolAxeT3ChainsawParts', count = { 1, 4 } },
        { item = 'meleeWpnSledgeT3SteelSledgehammerParts', count = { 1, 4 }, loot_prob_template = 'medLow' },
    },
}

LootData.groups.groupToolsT0 = {
    loot_quality_template = 'QLTemplateT0',
    items = {
        { item = 'meleeToolRepairT0StoneAxe' },
        { item = 'meleeToolShovelT0StoneShovel' },
    },
}

LootData.groups.groupToolsT1 = {
    loot_quality_template = 'QLTemplateT1',
    items = {
        { item = 'meleeToolPickT1IronPickaxe' },
        { item = 'meleeToolShovelT1IronShovel' },
        { item = 'meleeToolAxeT1IronFireaxe' },
        { item = 'meleeWpnSledgeT1IronSledgehammer' },
        { item = 'meleeToolRepairT1ClawHammer' },
        { item = 'meleeToolSalvageT1Wrench' },
    },
}

LootData.groups.groupToolsT1Bonus = {
    loot_quality_template = 'QLTemplateT0',
    items = {
        { item = 'meleeToolPickT1IronPickaxe' },
        { item = 'meleeToolShovelT1IronShovel' },
        { item = 'meleeToolAxeT1IronFireaxe' },
        { item = 'meleeWpnSledgeT1IronSledgehammer' },
        { item = 'meleeToolRepairT1ClawHammer' },
        { item = 'meleeToolSalvageT1Wrench' },
    },
}

LootData.groups.groupToolsT1Wrench = {
    loot_quality_template = 'QLTemplateT1',
    items = {
        { item = 'meleeToolSalvageT1Wrench' },
    },
}

LootData.groups.groupToolsT1ClawHammer = {
    loot_quality_template = 'QLTemplateT1',
    items = {
        { item = 'meleeToolRepairT1ClawHammer' },
    },
}

LootData.groups.groupToolsT2 = {
    loot_quality_template = 'QLTemplateT2',
    items = {
        { item = 'meleeToolShovelT2SteelShovel' },
        { item = 'meleeToolPickT2SteelPickaxe' },
        { item = 'meleeToolAxeT2SteelAxe' },
        { item = 'meleeWpnSledgeT3SteelSledgehammer', loot_prob_template = 'medLow' },
        { item = 'meleeToolSalvageT2Ratchet' },
    },
}

LootData.groups.groupToolsT3 = {
    loot_quality_template = 'QLTemplateT3',
    items = {
        { item = 'meleeToolAxeT3Chainsaw' },
        { item = 'meleeToolPickT3Auger' },
        { item = 'meleeToolRepairT3Nailgun' },
        { item = 'meleeToolSalvageT3ImpactDriver' },
    },
}

LootData.groups.groupToolsTiered = {
    count = 1,
    abundance_type = 'Melee',
    items = {
        { group = 'groupToolsT0', loot_prob_template = 'ProbT0' },
        { group = 'groupToolsT1', loot_prob_template = 'ProbT1' },
        { group = 'toolParts', loot_prob_template = 'ProbT1Cap' },
        { group = 'groupToolsT2', loot_prob_template = 'ProbT2Cap' },
        { group = 'groupToolsT3', loot_prob_template = 'ProbT3' },
    },
}

LootData.groups.groupRareToolsTiered = {
    count = 1,
    abundance_type = 'Melee',
    items = {
        { group = 'groupToolsTiered' },
        { group = 'groupToolsT2', loot_prob_template = 'ProbT2' },
        { group = 'groupToolsT3', loot_prob_template = 'ProbT3' },
    },
}

LootData.groups.groupToolsTieredBonus = {
    count = 1,
    abundance_type = 'Melee',
    items = {
        { group = 'groupToolsT0', loot_prob_template = 'ProbT0' },
        { group = 'groupToolsT1Bonus', loot_prob_template = 'ProbT1' },
        { group = 'toolParts', loot_prob_template = 'ProbT1Cap' },
        { group = 'groupToolsT2', loot_prob_template = 'ProbT2Cap' },
        { group = 'groupToolsT3', loot_prob_template = 'ProbT3' },
    },
}

LootData.groups.groupRareAutomotive = {
    items = {
        { item = 'smallEngine' },
        { item = 'vehicleWheels' },
        { item = 'carBattery' },
    },
}

LootData.groups.groupCarWeaponsTools = {
    items = {
        { item = 'meleeToolPaintTool', loot_prob_template = 'veryLow' },
        { item = 'meleeToolFlashlight02', loot_prob_template = 'veryLow' },
        { item = 'resourceRepairKit', count = { 1, 2 } },
        { item = 'meleeToolSalvageT1Wrench', loot_prob_template = 'veryLow' },
    },
}

LootData.groups.groupAutomotive = {
    items = {
        { group = 'groupCraftingUncommon' },
        { item = 'ammoGasCan', count = { 10, 100 }, loot_prob_template = 'medHigh' },
        { group = 'groupCarWeaponsTools', loot_prob_template = 'medLow', tags = 'salvagingSkill' },
        { group = 'groupRareAutomotive', loot_prob_template = 'low' },
        { group = 'groupScrapRare', loot_prob_template = 'veryLow' },
    },
}

LootData.groups.groupUtilityItems = {
    items = {
        { item = 'resourceRepairKit', count = { 1, 2 } },
        { item = 'resourceLockPick', count = { 1, 2 } },
        { item = 'meleeToolPaintTool', loot_prob_template = 'veryLow' },
        { item = 'meleeToolWireTool', loot_prob_template = 'veryLow' },
        { item = 'meleeToolFlashlight02', loot_prob_template = 'veryLow' },
    },
}

LootData.groups.groupWorkingStiffsBooks = {
    abundance_type = 'Books',
    items = {
        { item = 'bookArtOfMiningLuckyStrike' },
        { item = 'bookArtOfMiningDiamondTools' },
        { item = 'bookArtOfMiningCoffee' },
        { item = 'bookArtOfMiningBlackStrap' },
        { item = 'bookArtOfMiningPallets' },
        { item = 'bookArtOfMiningAvalanche' },
        { item = 'bookArtOfMiningDamage' },
        { item = 'bookSledgeSagaKnockdown' },
        { item = 'bookSledgeSagaDegradation' },
        { item = 'bookSledgeSagaCrippledMorale' },
        { item = 'bookSledgeSagaPulverizingFinishers' },
        { item = 'bookSledgeSagaSavageReaper' },
        { item = 'bookSledgeSagaConcussiveStrike' },
        { item = 'bookSledgeSagaArmorCrusher' },
        { item = 'bookWasteTreasuresAcid' },
        { item = 'bookWasteTreasuresCloth' },
        { item = 'bookWasteTreasuresCoffins' },
        { item = 'bookWasteTreasuresDoors' },
        { item = 'bookWasteTreasuresHoney' },
        { item = 'bookWasteTreasuresSinks' },
        { item = 'bookWasteTreasuresWater' },
        { item = 'bookFiremansAlmanacSpeed' },
        { item = 'bookFiremansAlmanacAxes' },
        { item = 'bookFiremansAlmanacEquipment' },
        { item = 'bookFiremansAlmanacPrevention' },
        { item = 'bookFiremansAlmanacHarvest' },
        { item = 'bookFiremansAlmanacHeat' },
        { item = 'bookFiremansAlmanacMolotov' },
    },
}

LootData.groups.groupWorkingStiffsMagazines = {
    abundance_type = 'Magazines',
    items = {
        { item = 'harvestingToolsSkillMagazine' },
        { item = 'repairToolsSkillMagazine' },
        { item = 'salvageToolsSkillMagazine' },
        { item = 'sledgehammersSkillMagazine' },
        { item = 'workstationSkillMagazine' },
    },
}

LootData.groups.groupWorkingStiffs01 = {
    items = {
        { group = 'groupWorkingStiffsMagazines', loot_prob_template = 'high', tags = 'harvestingToolsCSM,repairToolsCSM,salvageToolsCSM,sledgehammersCSM,workstationCSM' },
        { item = 'frameShapes:VariantHelper', count = { 10, 20 }, loot_prob_template = 'med' },
        { group = 'toolParts', loot_prob_template = 'med', tags = 'sledgeSkill,harvestingSkill,repairingSkill,salvagingSkill' },
        { group = 'groupToolsTieredBonus', loot_prob_template = 'medLow', tags = 'sledgeSkill,harvestingSkill,repairingSkill,salvagingSkill' },
    },
}

LootData.groups.groupWorkingStiffs02 = {
    items = {
        { group = 'groupCraftingUncommon', loot_prob_template = 'med' },
        { group = 'groupBuildingUncommon', loot_prob_template = 'med' },
        { group = 'groupToolsTieredBonus', loot_prob_template = 'low', tags = 'sledgeSkill,harvestingSkill,repairingSkill,salvagingSkill' },
    },
}

LootData.groups.groupWorkingStiffs03 = {
    items = {
        { group = 'groupCraftingRare', loot_prob_template = 'med' },
        { group = 'groupBuildingRare', loot_prob_template = 'med' },
        { group = 'groupWorkingStiffsBooks', loot_prob_template = 'medLow', tags = 'artOfMiningProb,sledgeSagaProb,wastelandProb,firemansProb' },
        { group = 'workstationToolsScaled', loot_prob_template = 'medLow' },
    },
}

LootData.groups.groupWorkingStiffs04 = {
    items = {
        { group = 'groupUtilityItems', loot_prob_template = 'medLow' },
        { group = 'groupElectricalDevices', loot_prob_template = 'medLow', tags = 'electricianSkill' },
    },
}

LootData.groups.groupWorkingStiffsCrate = {
    count = 'all',
    items = {
        { group = 'groupWorkingStiffs01', count = 1 },
        { group = 'groupWorkingStiffs02', force_prob = true, loot_prob_template = 'medHigh' },
        { group = 'groupWorkingStiffs03', force_prob = true, loot_prob_template = 'low' },
        { group = 'groupWorkingStiffs04', force_prob = true, loot_prob_template = 'low' },
        { group = 'groupWorkingStiffsBooks', count = 1, buffs = 'buffbuffPerkBookwormSuccess', requirements = { { class = 'RandomRoll', min_max = { 0, 100 }, operation = 'LTE', seed_type = 'Random', value = '@$perkBookwormChance' } } },
    },
}

LootData.groups.survivalMedical = {
    items = {
        { item = 'medicalFirstAidBandage' },
        { item = 'medicalAloeCream', count = { 1, 2 } },
        { item = 'medicalBandage', count = { 1, 2 } },
        { item = 'foodHoney', loot_prob_template = 'veryLow' },
        { item = 'drugHerbalAntibiotics', loot_prob_template = 'veryLow' },
        { item = 'drugPainkillers' },
        { item = 'drugVitamins' },
        { item = 'medicalSplint', count = 1, loot_prob_template = 'low' },
        { item = 'medicalSkillMagazine', loot_prob_template = 'med' },
    },
}

LootData.groups.bicycleParts = {
    items = {
        { item = 'vehicleBicycleChassis' },
        { item = 'vehicleBicycleHandlebars' },
        { item = 'vehicleWheels' },
    },
}

LootData.groups.vehicleMods = {
    items = {
        { item = 'modVehicleOffRoadHeadlights', loot_prob_template = 'ProbT1Cap' },
        { item = 'modVehicleStorage', loot_prob_template = 'ProbT1Cap' },
        { item = 'modVehicleFuelSaver', loot_prob_template = 'ProbT1Cap' },
        { item = 'modVehicleReserveFuelTank', loot_prob_template = 'ProbT2Cap' },
        { item = 'modVehicleExpandedSeat', loot_prob_template = 'ProbT3' },
        { item = 'modVehicleSuperCharger', loot_prob_template = 'ProbT3' },
        { item = 'modVehiclePlow', loot_prob_template = 'ProbT3' },
    },
}

LootData.groups.minibikeParts = {
    items = {
        { item = 'vehicleMinibikeChassis' },
        { item = 'vehicleMinibikeHandlebars' },
        { item = 'vehicleWheels' },
        { item = 'smallEngine' },
        { item = 'carBattery' },
    },
}

LootData.groups.motorcycleParts = {
    items = {
        { item = 'vehicleMotorcycleChassis' },
        { item = 'vehicleMotorcycleHandlebars' },
        { item = 'vehicleWheels' },
        { item = 'smallEngine' },
        { item = 'carBattery' },
    },
}

LootData.groups['4x4Parts'] = {
    items = {
        { item = 'vehicleTruck4x4Chassis' },
        { item = 'vehicleTruck4x4Accessories' },
        { item = 'vehicleWheels' },
        { item = 'smallEngine' },
        { item = 'carBattery' },
    },
}

LootData.groups.gyroCopterParts = {
    items = {
        { item = 'vehicleGyroCopterChassis' },
        { item = 'vehicleGyroCopterAccessories' },
        { item = 'vehicleWheels' },
        { item = 'smallEngine' },
        { item = 'carBattery' },
    },
}

LootData.groups.vehiclePartsTiered = {
    items = {
        { group = 'bicycleParts', loot_prob_template = 'ProbT0' },
        { group = 'minibikeParts', loot_prob_template = 'ProbT1Cap' },
        { group = 'motorcycleParts', loot_prob_template = 'ProbT2Cap' },
        { group = 'vehicleMods', loot_prob_template = 'ProbT1Cap' },
        { group = '4x4Parts', loot_prob_template = 'ProbT3' },
        { group = 'gyroCopterParts', loot_prob_template = 'ProbT3' },
    },
}

LootData.groups.shamwaySafeFiller = {
    items = {
        { item = 'foodCanSham', count = { 1, 3 } },
        { group = 'booksRareOnlyScaled' },
        { item = 'resourcePaper', count = { 5, 20 } },
    },
}

LootData.groups.groupShamwaySafe = {
    count = 'all',
    items = {
        { item = 'foodCanShamSchematic' },
        { item = 'modArmorCigar', prob = 1 },
        { group = 'shamwaySafeFiller', count = { 1, 2 } },
        { item = 'plantedGraceCorn1Schematic', requirements = { { class = 'Biome', biomes = 'wasteland' } } },
        { group = 'booksAllScaled', count = 1, buffs = 'buffPerkBookwormSuccess', requirements = { { class = 'RandomRoll', min_max = { 0, 100 }, operation = 'LTE', seed_type = 'Random', value = '@$perkBookwormChance' } } },
    },
}

LootData.groups.weaponParts = {
    items = {
        { item = 'gunMGT1AK47Parts', count = { 1, 2 } },
        { item = 'gunHandgunT1PistolParts', count = { 1, 2 } },
        { item = 'gunBowT1WoodenBowParts', count = { 1, 2 } },
        { item = 'gunRifleT1HuntingRifleParts', count = { 1, 2 } },
        { item = 'gunShotgunT1DoubleBarrelParts', count = { 1, 2 } },
        { item = 'gunExplosivesT3RocketLauncherParts', count = { 1, 2 } },
        { item = 'gunBotRoboticsParts', count = { 1, 2 } },
        { item = 'meleeWpnBatonT2StunBatonParts', count = { 1, 2 } },
        { item = 'meleeWpnBladeT3MacheteParts', count = { 1, 2 } },
        { item = 'meleeWpnSpearT3SteelSpearParts', count = { 1, 2 } },
        { item = 'meleeWpnClubT3SteelClubParts', count = { 1, 2 } },
        { item = 'meleeWpnSledgeT3SteelSledgehammerParts', count = { 1, 2 } },
        { item = 'meleeWpnKnucklesT3SteelKnucklesParts', count = { 1, 2 } },
    },
}

LootData.groups.gunPartsOnly = {
    items = {
        { item = 'gunMGT1AK47Parts', count = { 1, 2 } },
        { item = 'gunHandgunT1PistolParts', count = { 1, 2 } },
        { item = 'gunRifleT1HuntingRifleParts', count = { 1, 2 } },
        { item = 'gunShotgunT1DoubleBarrelParts', count = { 1, 2 } },
        { item = 'gunExplosivesT3RocketLauncherParts', count = { 1, 2 } },
    },
}

LootData.groups.prefabQuestLoot = {
    count = 'all',
    items = {
        { item = 'gunHandgunPistolAdmin' },
        { item = 'gunToolDiggerAdmin' },
        { item = 'meleeToolHammerOfGodAdmin' },
        { item = 'pimpMiningHelmetAdmin' },
        { item = 'toughGuyShirtAdmin' },
        { item = 'upgradeResourcesPackAdmin' },
        { item = 'craftingResourcesPackAdmin' },
        { item = 'casinoCoin', count = 20000 },
        { item = 'meleeToolRepairT0StoneAxe' },
        { item = 'meleeToolPickT1IronPickaxe' },
        { item = 'meleeToolPickT2SteelPickaxe' },
        { item = 'meleeToolAxeT1IronFireaxe' },
        { item = 'meleeToolAxeT2SteelAxe' },
        { item = 'meleeToolShovelT0StoneShovel' },
        { item = 'meleeToolShovelT1IronShovel' },
        { item = 'meleeToolShovelT2SteelShovel' },
        { item = 'meleeToolSalvageT1Wrench' },
        { item = 'meleeToolSalvageT2Ratchet' },
        { item = 'meleeToolSalvageT3ImpactDriver' },
        { item = 'modArmorHelmetLight' },
        { item = 'gunBowT3CompoundBow' },
        { item = 'ammoArrowSteelAP', count = 500 },
        { item = 'resourceLockPick', count = 50 },
        { item = 'gunHandgunT1Pistol', mods = 'barrelAttachments,sideAttachments,smallTopAttachments,trigger', mod_chance = 0.5 },
        { item = 'gunShotgunT2PumpShotgun', mods = 'barrelAttachments,sideAttachments,smallTopAttachments,trigger', mod_chance = 0.5 },
        { item = 'gunHandgunT3SMG5', mods = 'barrelAttachments,sideAttachments,smallTopAttachments,trigger', mod_chance = 0.5 },
        { item = 'gunMGT1AK47', mods = 'barrelAttachments,sideAttachments,smallTopAttachments,trigger', mod_chance = 0.5 },
        { item = 'gunRifleT3SniperRifle', mods = 'scope', mod_chance = 1 },
        { item = 'ammo9mmBulletBall', count = 300 },
        { item = 'ammoShotgunShell', count = 150 },
        { item = 'ammo762mmBulletBall', count = 150 },
        { item = 'thrownGrenade', count = 25 },
        { item = 'thrownAmmoMolotovCocktail', count = 20 },
        { item = 'questRewardT1MeleeModsBundle' },
        { item = 'questRewardT2MeleeModsBundle' },
        { item = 'questRewardT3MeleeModsBundle' },
        { item = 'questRewardT1RangedModsBundle' },
        { item = 'questRewardT2RangedModsBundle' },
        { item = 'questRewardT3RangedModsBundle' },
        { item = 'tier01Loadout', count = 1 },
        { item = 'tier02Loadout', count = 1 },
        { item = 'tier03Loadout', count = 1 },
        { item = 'tier04Loadout', count = 1 },
        { item = 'tier05Loadout', count = 1 },
        { item = 'tier06Loadout', count = 1 },
    },
}

LootData.groups.weaponTestLoot = {
    count = 70,
    items = {
        { group = 'groupWeaponsAllScaled' },
    },
}

LootData.groups.toolTestLoot = {
    count = 70,
    items = {
        { group = 'groupToolsTiered' },
    },
}

LootData.groups.groupTESTITEMS = {
    count = 'all',
    items = {
        { item = 'TEST_ITEM_01', count = 100 },
        { item = 'TEST_ITEM_02', count = 100 },
        { item = 'TEST_ITEM_03', count = 100 },
    },
}

LootData.groups.groupQuestToolsT1 = {
    loot_quality_template = 'questT1QualTemplate',
    items = {
        { item = 'meleeToolPickT1IronPickaxe' },
        { item = 'meleeToolShovelT1IronShovel' },
        { item = 'meleeToolAxeT1IronFireaxe' },
        { item = 'meleeWpnSledgeT1IronSledgehammer' },
        { item = 'meleeToolRepairT1ClawHammer' },
        { item = 'meleeToolSalvageT1Wrench' },
    },
}

LootData.groups.groupQuestToolsT2 = {
    loot_quality_template = 'questT2QualTemplate',
    items = {
        { item = 'meleeToolShovelT2SteelShovel' },
        { item = 'meleeToolPickT2SteelPickaxe' },
        { item = 'meleeToolAxeT2SteelAxe' },
        { item = 'meleeWpnSledgeT3SteelSledgehammer', loot_prob_template = 'medLow' },
        { item = 'meleeToolSalvageT2Ratchet' },
    },
}

LootData.groups.groupQuestToolsT3 = {
    loot_quality_template = 'questT3QualTemplate',
    items = {
        { item = 'meleeToolAxeT3Chainsaw' },
        { item = 'meleeToolPickT3Auger' },
        { item = 'meleeToolRepairT3Nailgun' },
        { item = 'meleeToolSalvageT3ImpactDriver' },
    },
}

LootData.groups.groupQuestTools = {
    items = {
        { group = 'groupQuestToolsT1', loot_prob_template = 'QuestT1Prob' },
        { group = 'groupQuestToolsT2', loot_prob_template = 'QuestT2Prob' },
        { group = 'groupQuestToolsT3', loot_prob_template = 'QuestT3Prob' },
    },
}

LootData.groups.groupQuestWeaponsMeleeT1 = {
    loot_quality_template = 'questT1QualTemplate',
    items = {
        { item = 'meleeWpnSpearT1IronSpear' },
        { item = 'meleeWpnClubT1BaseballBat' },
        { item = 'meleeWpnSledgeT1IronSledgehammer' },
        { item = 'meleeWpnKnucklesT1IronKnuckles' },
        { item = 'meleeWpnBladeT1HuntingKnife' },
        { item = 'gunBotT1JunkSledge' },
    },
}

LootData.groups.groupQuestWeaponsMeleeT2 = {
    loot_quality_template = 'questT2QualTemplate',
    items = {
        { item = 'meleeWpnBatonT2StunBaton' },
        { item = 'meleeWpnClubT3SteelClub' },
        { item = 'meleeWpnSledgeT3SteelSledgehammer' },
        { item = 'meleeWpnKnucklesT3SteelKnuckles' },
        { item = 'meleeWpnBladeT3Machete' },
        { item = 'meleeWpnSpearT3SteelSpear' },
    },
}

LootData.groups.groupQuestWeaponsMelee = {
    items = {
        { group = 'groupQuestWeaponsMeleeT1', loot_prob_template = 'QuestT1Prob' },
        { group = 'groupQuestWeaponsMeleeT2', loot_prob_template = 'QuestT2Prob' },
        { group = 'groupQuestWeaponsMeleeT2', loot_prob_template = 'QuestT3Prob' },
    },
}

LootData.groups.groupQuestWeaponsRangedT1 = {
    loot_quality_template = 'questT1QualTemplate',
    items = {
        { item = 'gunRifleT1HuntingRifle' },
        { item = 'gunShotgunT1DoubleBarrel' },
        { item = 'gunMGT1AK47' },
        { item = 'gunBowT1WoodenBow' },
        { item = 'gunBowT1IronCrossbow' },
        { item = 'gunHandgunT1Pistol' },
    },
}

LootData.groups.groupQuestWeaponsRangedT2 = {
    loot_quality_template = 'questT2QualTemplate',
    items = {
        { item = 'gunRifleT2LeverActionRifle' },
        { item = 'gunMGT2TacticalAR' },
        { item = 'gunShotgunT2PumpShotgun' },
        { item = 'gunHandgunT2Magnum44' },
        { item = 'gunBotT2JunkTurret' },
        { item = 'gunBowT3CompoundBow' },
        { item = 'gunBowT3CompoundCrossbow' },
    },
}

LootData.groups.groupQuestWeaponsRangedT3 = {
    loot_quality_template = 'questT3QualTemplate',
    items = {
        { item = 'gunRifleT3SniperRifle' },
        { item = 'gunExplosivesT3RocketLauncher' },
        { item = 'gunShotgunT3AutoShotgun' },
        { item = 'gunMGT3M60' },
        { item = 'gunHandgunT3SMG5' },
        { item = 'gunHandgunT3DesertVulture' },
        { item = 'gunBotT3JunkDrone' },
    },
}

LootData.groups.groupQuestWeaponsRanged = {
    items = {
        { group = 'groupQuestWeaponsRangedT1', loot_prob_template = 'QuestT1Prob' },
        { group = 'groupQuestWeaponsRangedT2', loot_prob_template = 'QuestT2Prob' },
        { group = 'groupQuestWeaponsRangedT3', loot_prob_template = 'QuestT3Prob' },
    },
}

LootData.groups.groupQuestWeapons = {
    items = {
        { group = 'groupQuestWeaponsMelee', tags = 'spearSkill,clubSkill,sledgeSkill,knuckleSkill,bladeSkill,roboticsSkill' },
        { group = 'groupQuestWeaponsRanged', tags = 'rifleSkill,shotgunSkill,handgunSkill,machinegunSkill,bowSkill,explosivesSkill' },
    },
}

LootData.groups.groupQuestWeaponsT1 = {
    items = {
        { group = 'groupQuestWeaponsMeleeT1', tags = 'spearSkill,clubSkill,sledgeSkill,knuckleSkill,bladeSkill,roboticsSkill' },
        { group = 'groupQuestWeaponsRangedT1', tags = 'rifleSkill,shotgunSkill,handgunSkill,machinegunSkill,bowSkill,explosivesSkill' },
    },
}

LootData.groups.groupQuestAmmo = {
    items = {
        { item = 'ammo9mmBulletBall', count = 50, loot_prob_template = 'QuestT0Prob' },
        { item = 'ammoShotgunShell', count = 30, loot_prob_template = 'QuestT0Prob' },
        { item = 'ammo762mmBulletBall', count = 30, loot_prob_template = 'QuestT0Prob' },
        { item = 'thrownAmmoPipeBomb', count = 5, loot_prob_template = 'QuestT0Prob' },
        { item = 'thrownAmmoMolotovCocktail', count = 5, loot_prob_template = 'QuestT0Prob' },
        { item = 'ammo9mmBulletBall', count = 100, loot_prob_template = 'QuestT1Prob' },
        { item = 'ammoShotgunShell', count = 60, loot_prob_template = 'QuestT1Prob' },
        { item = 'ammo762mmBulletBall', count = 60, loot_prob_template = 'QuestT1Prob' },
        { item = 'thrownAmmoPipeBomb', count = 10, loot_prob_template = 'QuestT1Prob' },
        { item = 'thrownAmmoMolotovCocktail', count = 10, loot_prob_template = 'QuestT1Prob' },
        { item = 'ammo9mmBulletHP', count = 50, loot_prob_template = 'QuestT2Prob' },
        { item = 'ammo44MagnumBulletBall', count = 75, loot_prob_template = 'QuestT2Prob' },
        { item = 'ammo44MagnumBulletHP', count = 50, loot_prob_template = 'QuestT2Prob' },
        { item = 'ammoShotgunSlug', count = 35, loot_prob_template = 'QuestT2Prob' },
        { item = 'ammo762mmBulletHP', count = 45, loot_prob_template = 'QuestT2Prob' },
        { item = 'ammoArrowFlaming', count = 25, loot_prob_template = 'QuestT2Prob' },
        { item = 'ammoCrossbowBoltFlaming', count = 25, loot_prob_template = 'QuestT2Prob' },
        { item = 'thrownDynamite', count = 5, loot_prob_template = 'QuestT2Prob' },
        { item = 'thrownGrenade', count = 10, loot_prob_template = 'QuestT2Prob' },
        { item = 'ammoArrowExploding', count = 20, loot_prob_template = 'QuestT2Prob' },
        { item = 'ammoCrossbowBoltExploding', count = 20, loot_prob_template = 'QuestT2Prob' },
        { item = 'ammo9mmBulletAP', count = 50, loot_prob_template = 'QuestT2Prob' },
        { item = 'ammo44MagnumBulletAP', count = 50, loot_prob_template = 'QuestT2Prob' },
        { item = 'ammo762mmBulletAP', count = 45, loot_prob_template = 'QuestT2Prob' },
        { item = 'ammoArrowExploding', count = 20, loot_prob_template = 'QuestT3Prob' },
        { item = 'ammoCrossbowBoltExploding', count = 20, loot_prob_template = 'QuestT3Prob' },
        { item = 'ammo9mmBulletAP', count = 50, loot_prob_template = 'QuestT3Prob' },
        { item = 'ammo44MagnumBulletAP', count = 50, loot_prob_template = 'QuestT3Prob' },
        { item = 'ammo762mmBulletAP', count = 45, loot_prob_template = 'QuestT3Prob' },
        { item = 'ammoRocketFrag', count = 5, loot_prob_template = 'QuestT3Prob' },
        { item = 'thrownGrenadeContact', count = 10, loot_prob_template = 'QuestT3Prob' },
        { item = 'thrownTimedCharge', count = 5, loot_prob_template = 'QuestT3Prob' },
    },
}

LootData.groups.groupQuestArmorT1 = {
    loot_quality_template = 'questT1QualTemplate',
    items = {
        { group = 'groupArmorParts' },
        { group = 'groupArmorScaled' },
    },
}

LootData.groups.groupQuestArmorT2 = {
    loot_quality_template = 'questT2QualTemplate',
    items = {
        { group = 'groupArmorParts' },
        { group = 'groupArmorChests' },
    },
}

LootData.groups.groupQuestArmor = {
    items = {
        { group = 'groupQuestArmorT1', loot_prob_template = 'QuestT1Prob' },
        { group = 'groupQuestArmorT2', loot_prob_template = 'QuestT2Prob' },
        { group = 'groupQuestArmorT2', loot_prob_template = 'QuestT3Prob' },
    },
}

LootData.groups.groupQuestMedical = {
    items = {
        { item = 'drugVitamins', count = 1, loot_prob_template = 'QuestT0Prob' },
        { item = 'foodHoney', count = 1, loot_prob_template = 'QuestT0Prob' },
        { item = 'medicalFirstAidBandage', count = 2, loot_prob_template = 'QuestT0Prob' },
        { item = 'drugPainkillers', count = 1, loot_prob_template = 'QuestT1Prob' },
        { item = 'drugHerbalAntibiotics', count = 1, loot_prob_template = 'QuestT1Prob' },
        { item = 'medicalFirstAidKit', count = 1, loot_prob_template = 'QuestT1Prob' },
        { item = 'drugAntibiotics', count = 1, loot_prob_template = 'QuestT2Prob' },
        { item = 'drugSteroids', count = 1, loot_prob_template = 'QuestT2Prob' },
        { item = 'drugRecog', count = 1, loot_prob_template = 'QuestT2Prob' },
        { item = 'drugFortBites', count = 1, loot_prob_template = 'QuestT2Prob' },
        { item = 'toolBeaker', count = 1, loot_prob_template = 'QuestT2Prob' },
        { item = 'drugAntibiotics', count = 1, loot_prob_template = 'QuestT3Prob' },
        { item = 'drugSteroids', count = 1, loot_prob_template = 'QuestT3Prob' },
        { item = 'drugRecog', count = 1, loot_prob_template = 'QuestT3Prob' },
        { item = 'drugFortBites', count = 1, loot_prob_template = 'QuestT3Prob' },
        { item = 'toolBeaker', count = 1, loot_prob_template = 'QuestT3Prob' },
    },
}

LootData.groups.groupQuestSchematics = {
    items = {
        { group = 'skillMagazines', loot_prob_template = 'high', tags = 'riflesCSM,explosivesCSM,spearsCSM,salvageToolsCSM,shotgunsCSM,clubsCSM,sledgehammersCSM,harvestingToolsCSM,knucklesCSM,machineGunsCSM,bowsCSM,handgunsCSM,bladesCSM,roboticsCSM,medicalCSM,electricianCSM,trapsCSM,workstationCSM,repairToolsCSM,vehiclesCSM,armorCSM,foodCSM,seedCSM' },
        { group = 'perkBooks', loot_prob_template = 'medHigh', tags = 'sniperProb,spearHunterProb,huntingProb,wastelandProb,batterUpProb,sledgeSagaProb,artOfMiningProb,barBrawlingProb,autoWeaponsProb,rangersProb,pistolPeteProb,enforcerProb,urbanProb,nightStalkerProb,techJunkieProb,greatHeistProb,luckyProb' },
        { group = 'schematicsModsAndGeneralCommon', loot_prob_template = 'med' },
        { item = 'foodCanShamSchematic', loot_prob_template = 'veryLow' },
    },
}

LootData.groups.groupQuestResourcesT0 = {
    items = {
        { item = 'resourceWood', count = 500 },
        { item = 'resourceCobblestones', count = 250 },
        { item = 'resourceCoal', count = 200 },
        { item = 'resourceGunPowder', count = 100 },
        { item = 'resourceGlue', count = 5 },
        { item = 'resourceLockPick', count = 5 },
    },
}

LootData.groups.groupQuestResourcesT1 = {
    items = {
        { item = 'resourceCement', count = 500 },
        { item = 'resourceConcreteMix', count = 250 },
        { item = 'resourceGunPowder', count = 200 },
        { item = 'resourceGlue', count = 10 },
        { item = 'resourceDuctTape', count = 5 },
        { item = 'resourceMechanicalParts', count = 5 },
        { item = 'resourceRepairKit', count = 5 },
        { item = 'resourceLockPick', count = 10 },
    },
}

LootData.groups.groupQuestArmorResources = {
    items = {
        { item = 'resourceArmorCraftingKit', count = 5, loot_prob_template = 'high' },
        { item = 'armorParts', count = 5, loot_prob_template = 'med' },
        { item = 'resourceLegendaryParts', count = 1, loot_prob_template = 'low' },
    },
}

LootData.groups.groupQuestGas = {
    items = {
        { item = 'ammoGasCan', count = 5000 },
    },
}

LootData.groups.groupQuestMods = {
    items = {
        { group = 'groupModAllT1', loot_prob_template = 'QuestT1Prob' },
        { group = 'groupModAllT1', loot_prob_template = 'QuestT1Prob' },
        { group = 'groupModAllT2', loot_prob_template = 'QuestT2Prob' },
        { group = 'groupModAllT2', loot_prob_template = 'QuestT2Prob' },
        { group = 'groupModAllT3', loot_prob_template = 'QuestT2Prob' },
        { group = 'groupModAllT3', loot_prob_template = 'QuestT3Prob' },
    },
}

LootData.groups.groupQuestBicycle = {
    count = 'all',
    items = {
        { item = 'vehicleBicyclePlaceable', loot_prob_template = 'QuestT2Prob' },
    },
}

LootData.groups.groupQuestT1SkillMagazineBundle = {
    items = {
        { item = 'questRewardT1SkillMagazineBundle' },
    },
}

LootData.groups.groupQuestMinibikeParts = {
    count = 'all',
    items = {
        { item = 'questRewardMinibikePartsBundle' },
    },
}

LootData.groups.groupQuestMotorcycleParts = {
    count = 'all',
    items = {
        { item = 'questRewardMotorcyclePartsBundle' },
    },
}

LootData.groups.groupQuest4x4Parts = {
    count = 'all',
    items = {
        { item = 'questReward4x4PartsBundle' },
    },
}

LootData.groups.groupQuestGyrocopterParts = {
    count = 'all',
    items = {
        { item = 'questRewardGyrocopterPartsBundle' },
    },
}

LootData.groups.groupQuestHelmetLightSchematic = {
    count = 'all',
    items = {
        { item = 'modArmorHelmetLightSchematic' },
    },
}

LootData.groups.groupQuestMiningHelmet = {
    count = 'all',
    items = {
        { item = 'modArmorHelmetLight' },
    },
}

LootData.groups.groupQuestNightVisionGoggles = {
    count = 'all',
    items = {
        { item = 'modArmorNightVision' },
    },
}

LootData.groups.groupQuestLockPicks = {
    count = 'all',
    items = {
        { item = 'resourceLockPick', count = 10 },
    },
}

LootData.groups.groupQuestTimedCharges = {
    count = 'all',
    items = {
        { item = 'thrownTimedCharge', count = 10 },
    },
}

LootData.groups.groupQuestForge = {
    count = 'all',
    items = {
        { item = 'forge' },
    },
}

LootData.groups.groupQuestWorkbench = {
    count = 'all',
    items = {
        { item = 'workbench' },
    },
}

LootData.groups.groupQuestCementMixer = {
    count = 'all',
    items = {
        { item = 'cementMixer' },
    },
}

LootData.groups.groupQuestChemistryStation = {
    count = 'all',
    items = {
        { item = 'chemistryStation' },
    },
}

LootData.groups.groupQuestForgedIron = {
    count = 'all',
    items = {
        { item = 'resourceForgedIron', count = 50 },
    },
}

LootData.groups.groupQuestForgedSteel = {
    count = 'all',
    items = {
        { item = 'resourceForgedSteel', count = 100 },
    },
}

LootData.groups.groupQuestAmmoCraftingBundle = {
    count = 'all',
    items = {
        { item = 'questRewardAmmoCraftingBundle' },
    },
}

LootData.groups.groupQuestSteel01 = {
    count = 'all',
    items = {
        { item = 'resourceForgedSteel', count = 25 },
    },
}

LootData.groups.groupQuestSteel02 = {
    count = 'all',
    items = {
        { item = 'resourceForgedSteel', count = 50 },
    },
}

LootData.groups.groupQuestcasinoCoinT1 = {
    count = 'all',
    items = {
        { item = 'casinoCoin', count = 2500 },
    },
}

LootData.groups.groupQuestcasinoCoinT2 = {
    count = 'all',
    items = {
        { item = 'casinoCoin', count = 5000 },
    },
}

LootData.groups.groupQuestcasinoCoinT3 = {
    count = 'all',
    items = {
        { item = 'casinoCoin', count = 7500 },
    },
}

LootData.groups.groupQuestcasinoCoinT4 = {
    count = 'all',
    items = {
        { item = 'casinoCoin', count = 10000 },
    },
}

LootData.groups.groupQuestcasinoCoinT5 = {
    count = 'all',
    items = {
        { item = 'casinoCoin', count = 12500 },
    },
}

LootData.groups.groupQuestFarmPlotsT1 = {
    count = 'all',
    items = {
        { item = 'questRewardFarmT1Bundle' },
    },
}

LootData.groups.groupQuestFarmPlotsT2 = {
    count = 'all',
    items = {
        { item = 'questRewardFarmT2Bundle' },
    },
}

LootData.groups.groupQuestFarmPlotsT3 = {
    count = 'all',
    items = {
        { item = 'questRewardFarmT3Bundle' },
    },
}

LootData.groups.groupQuestMeleeCrafting = {
    items = {
        { item = 'questRewardSteelKnuckleCraftingBundle' },
        { item = 'questRewardMacheteCraftingBundle' },
        { item = 'questRewardSteelClubCraftingBundle' },
        { item = 'questRewardBatonCraftingBundle' },
        { item = 'questRewardSteelSpearCraftingBundle' },
        { item = 'questRewardSteelSledgehammerCraftingBundle' },
        { item = 'questRewardSteelToolsCraftingBundle' },
        { item = 'questRewardMotorToolsCraftingBundle' },
    },
}

LootData.groups.groupQuestLegendaryMeleeCrafting = {
    items = {
        { item = 'questRewardLegendarySteelKnuckleCraftingBundle' },
        { item = 'questRewardLegendaryMacheteCraftingBundle' },
        { item = 'questRewardLegendarySteelClubCraftingBundle' },
        { item = 'questRewardLegendaryBatonCraftingBundle' },
        { item = 'questRewardLegendarySteelSpearCraftingBundle' },
        { item = 'questRewardLegendarySteelSledgehammerCraftingBundle' },
        { item = 'questRewardLegendarySteelToolsCraftingBundle' },
        { item = 'questRewardLegendaryMotorToolsCraftingBundle' },
    },
}

LootData.groups.groupQuestRangedCrafting = {
    items = {
        { item = 'questRewardBowCraftingBundle' },
        { item = 'questRewardHandgunCraftingBundle' },
        { item = 'questRewardShotgunCraftingBundle' },
        { item = 'questRewardRifleCraftingBundle' },
        { item = 'questRewardMachineGunCraftingBundle' },
        { item = 'questRewardRoboticsCraftingBundle' },
        { item = 'questRewardRocketLauncherCraftingBundle' },
    },
}

LootData.groups.groupQuestLegendaryRangedCrafting = {
    items = {
        { item = 'questRewardLegendaryBowCraftingBundle' },
        { item = 'questRewardLegendaryHandgunCraftingBundle' },
        { item = 'questRewardLegendaryShotgunCraftingBundle' },
        { item = 'questRewardLegendaryRifleCraftingBundle' },
        { item = 'questRewardLegendaryMachineGunCraftingBundle' },
        { item = 'questRewardLegendaryRoboticsCraftingBundle' },
        { item = 'questRewardLegendaryRocketLauncherCraftingBundle' },
    },
}

LootData.groups.groupQuestT0Firearms = {
    items = {
        { item = 'questRewardT0HandgunBundle' },
        { item = 'questRewardT0RifleBundle' },
        { item = 'questRewardT0ShotgunBundle' },
        { item = 'questRewardT0MachineGunBundle' },
    },
}

LootData.groups.groupQuestT1Firearms = {
    items = {
        { item = 'questRewardT1HandgunBundle' },
        { item = 'questRewardT1ShotgunBundle' },
        { item = 'questRewardT1RifleBundle' },
        { item = 'questRewardT1MachineGunBundle' },
    },
}

LootData.groups.groupQuestT2Firearms = {
    items = {
        { item = 'questRewardT2HandgunBundle' },
        { item = 'questRewardT2ShotgunBundle' },
        { item = 'questRewardT2RifleBundle' },
        { item = 'questRewardT2MachineGunBundle' },
    },
}

LootData.groups.groupQuestT3Firearms = {
    items = {
        { item = 'questRewardT3HandgunBundle' },
        { item = 'questRewardT3SMGBundle' },
        { item = 'questRewardT3ShotgunBundle' },
        { item = 'questRewardT3RifleBundle' },
        { item = 'questRewardT3MachineGunBundle' },
    },
}

LootData.groups.groupQuestT3LegendaryFirearms = {
    items = {
        { item = 'questRewardT3HandgunLegendaryBundle' },
        { item = 'questRewardT3SMGLegendaryBundle' },
        { item = 'questRewardT3ShotgunLegendaryBundle' },
        { item = 'questRewardT3RifleLegendaryBundle' },
        { item = 'questRewardT3MachineGunLegendaryBundle' },
    },
}

LootData.groups.groupQuestWoodShapes = {
    count = 'all',
    items = {
        { item = 'woodShapes:VariantHelper', count = 100 },
    },
}

LootData.groups.groupQuestCobblestoneShapes = {
    count = 'all',
    items = {
        { item = 'cobblestoneShapes:VariantHelper', count = 100 },
    },
}

LootData.groups.groupQuestConcreteShapes = {
    count = 'all',
    items = {
        { item = 'concreteShapes:VariantHelper', count = 100 },
    },
}

LootData.groups.groupQuestSteelShapes = {
    count = 'all',
    items = {
        { item = 'steelShapes:VariantHelper', count = 100 },
    },
}

LootData.groups.groupQuestWrench = {
    loot_quality_template = 'questT0QualTemplate',
    items = {
        { item = 'meleeToolSalvageT1Wrench' },
    },
}

LootData.groups.groupQuestClawHammer = {
    count = 'all',
    loot_quality_template = 'QLTemplateT0',
    items = {
        { item = 'meleeToolRepairT1ClawHammer' },
    },
}

LootData.groups.groupQuestNailgun = {
    count = 'all',
    loot_quality_template = 'QLTemplateT0',
    items = {
        { item = 'meleeToolRepairT3Nailgun' },
    },
}

LootData.groups.groupQuestT0Food = {
    count = 'all',
    items = {
        { group = 'cannedfood', count = 1 },
    },
}

LootData.groups.groupQuestFood = {
    items = {
        { item = 'foodCornOnTheCob', count = { 2, 3 }, loot_prob_template = 'QuestT0Prob' },
        { item = 'foodBakedPotato', count = { 2, 3 }, loot_prob_template = 'QuestT0Prob' },
        { item = 'foodCornBread', count = { 2, 3 }, loot_prob_template = 'QuestT0Prob' },
        { item = 'foodCharredMeat', count = { 2, 3 }, loot_prob_template = 'QuestT0Prob' },
        { item = 'foodGrilledMeat', count = { 2, 3 }, loot_prob_template = 'QuestT0Prob' },
        { group = 'cannedfood', count = { 1, 2 }, loot_prob_template = 'QuestT1Prob' },
        { item = 'foodBaconAndEggs', count = 1, loot_prob_template = 'QuestT1Prob' },
        { item = 'foodBlueberryPie', count = 1, loot_prob_template = 'QuestT1Prob' },
        { item = 'foodVegetableStew', count = 1, loot_prob_template = 'QuestT1Prob' },
        { item = 'foodMeatStew', count = 1, loot_prob_template = 'QuestT2Prob' },
        { item = 'foodHoboStew', count = 1, loot_prob_template = 'QuestT2Prob' },
        { item = 'foodShamChowder', count = 1, loot_prob_template = 'QuestT2Prob' },
        { item = 'foodMeatStew', count = 1, loot_prob_template = 'QuestT3Prob' },
        { item = 'foodHoboStew', count = 1, loot_prob_template = 'QuestT3Prob' },
        { item = 'foodShamChowder', count = 1, loot_prob_template = 'QuestT3Prob' },
        { item = 'foodChiliDog', count = 1, loot_prob_template = 'QuestT3Prob' },
        { item = 'foodFishTacos', count = 1, loot_prob_template = 'QuestT3Prob' },
        { item = 'foodShepardsPie', count = 1, loot_prob_template = 'QuestT3Prob' },
    },
}

LootData.groups.groupQuestT2Food = {
    count = 'all',
    items = {
        { item = 'questRewardT2FoodBundle' },
    },
}

LootData.groups.groupQuestT3Food = {
    count = 'all',
    items = {
        { item = 'questRewardT3FoodBundle' },
    },
}

LootData.groups.groupQuestT4Food = {
    count = 'all',
    items = {
        { item = 'questRewardT4FoodBundle' },
    },
}

LootData.groups.groupQuestT1Books = {
    count = 'all',
    items = {
        { item = 'questRewardT1BookBundle' },
    },
}

LootData.groups.groupQuestT2Books = {
    count = 'all',
    items = {
        { item = 'questRewardT2BookBundle' },
    },
}

LootData.groups.groupQuestT3Books = {
    count = 'all',
    items = {
        { item = 'questRewardT3BookBundle' },
    },
}

LootData.groups.groupQuestT4Books = {
    count = 'all',
    items = {
        { item = 'questRewardT4BookBundle' },
    },
}

LootData.groups.groupQuestT5Books = {
    count = 'all',
    items = {
        { item = 'questRewardT5BookBundle' },
    },
}

LootData.groups.groupQuestT1Traps = {
    count = 'all',
    items = {
        { item = 'questRewardT1TrapsBundle' },
    },
}

LootData.groups.groupQuestT2Traps = {
    count = 'all',
    items = {
        { item = 'questRewardT2TrapsBundle' },
    },
}

LootData.groups.groupQuestDartTrap = {
    count = 'all',
    items = {
        { item = 'questRewardDartTrapBundle' },
    },
}

LootData.groups.groupQuestBladeTrap = {
    count = 'all',
    items = {
        { item = 'questRewardBladeTrapBundle' },
    },
}

LootData.groups.groupQuestShotgunTurret = {
    count = 'all',
    items = {
        { item = 'questRewardShotgunTurretBundle' },
    },
}

LootData.groups.groupQuestAutoTurret = {
    count = 'all',
    items = {
        { item = 'questRewardAutoTurretBundle' },
    },
}

LootData.groups.groupQuestSecuritySystem = {
    count = 'all',
    items = {
        { item = 'questRewardSecuritySystemBundle' },
    },
}

LootData.groups.groupQuestGeneratorBank = {
    count = 'all',
    items = {
        { item = 'questRewardGeneratorBankBundle' },
    },
}

LootData.groups.groupQuestBatteryBank = {
    count = 'all',
    items = {
        { item = 'questRewardBatteryBankBundle' },
    },
}

LootData.groups.groupQuestSolarBank = {
    count = 'all',
    items = {
        { item = 'questRewardSolarBankBundle' },
    },
}

LootData.groups.groupQuestT1MeleeMods = {
    count = 'all',
    items = {
        { item = 'questRewardT1MeleeModsBundle' },
    },
}

LootData.groups.groupQuestT2MeleeMods = {
    count = 'all',
    items = {
        { item = 'questRewardT2MeleeModsBundle' },
    },
}

LootData.groups.groupQuestT3MeleeMods = {
    count = 'all',
    items = {
        { item = 'questRewardT3MeleeModsBundle' },
    },
}

LootData.groups.groupQuestT1RangedMods = {
    count = 'all',
    items = {
        { item = 'questRewardT1RangedModsBundle' },
    },
}

LootData.groups.groupQuestT2RangedMods = {
    count = 'all',
    items = {
        { item = 'questRewardT2RangedModsBundle' },
    },
}

LootData.groups.groupQuestT3RangedMods = {
    count = 'all',
    items = {
        { item = 'questRewardT3RangedModsBundle' },
    },
}

LootData.groups.groupTreasureHunter5 = {
    items = {
        { group = 'groupArmorScaled', tags = 'armorLightSkill,armorMediumSkill,armorHeavySkill' },
        { group = 'groupWeaponsAllScaledNoParts', tags = 'spearSkill,clubSkill,sledgeSkill,knuckleSkill,bladeSkill,roboticsSkill,rifleSkill,shotgunSkill,handgunSkill,machinegunSkill,bowSkill,explosivesSkill' },
        { group = 'rareOres' },
        { item = 'resourceLegendaryParts', count = 1, loot_prob_template = 'low' },
    },
}

LootData.groups.groupBuriedWeaponChest01 = {
    items = {
        { group = 'groupWeaponsAllScaled', prob = 2, tags = 'spearSkill,clubSkill,sledgeSkill,knuckleSkill,bladeSkill,roboticsSkill,rifleSkill,shotgunSkill,handgunSkill,machinegunSkill,bowSkill,explosivesSkill' },
        { group = 'groupWeaponModsScaled', prob = 1 },
    },
}

LootData.groups.groupBuriedWeaponChest02 = {
    items = {
        { group = 'groupArmorScaled', prob = 1, tags = 'armorLightSkill,armorMediumSkill,armorHeavySkill' },
        { group = 'groupArmorModsScaled', prob = 1 },
    },
}

LootData.groups.groupBuriedWeaponChest03 = {
    items = {
        { group = 'schematicsModsAndGeneralCommon', loot_prob_template = 'high' },
        { group = 'schematicsModsAndGeneralRare', loot_prob_template = 'low' },
    },
}

LootData.groups.groupBuriedWeaponChest = {
    count = 'all',
    items = {
        { group = 'groupBuriedWeaponChest01', count = 1 },
        { group = 'groupBuriedWeaponChest02', count = 1 },
        { group = 'groupBuriedWeaponChest03', count = 2 },
        { item = 'oldCash', count = { 100, 200 }, requirements = { { class = 'Progression', name = 'perkTreasureHunter', operation = 'GTE', value = '4' } } },
        { item = 'casinoCoin', count = { 100, 200 }, requirements = { { class = 'Progression', name = 'perkTreasureHunter', operation = 'GTE', value = '4' } } },
        { group = 'groupTreasureHunter5', count = 1, requirements = { { class = 'Progression', name = 'perkTreasureHunter', operation = 'Equals', value = '5' } } },
    },
}

LootData.groups.groupBirdNest01 = {
    count = 'all',
    items = {
        { item = 'resourceFeather', count = 1 },
        { item = 'resourceYuccaFibers', count = { 1, 3 }, requirements = { { class = 'SandboxOption', operation = 'EQ', option = 'HarvestingOutput', value = '0' } } },
    },
}

LootData.groups.groupBirdNest02 = {
    count = { 1, 2 },
    items = {
        { item = 'foodEgg', loot_prob_template = 'medLow' },
        { item = 'resourceFeather', count = { 1, 5 }, loot_prob_template = 'high' },
    },
}

LootData.groups.groupBirdNest = {
    count = 'all',
    items = {
        { group = 'groupBirdNest01', count = 1 },
        { group = 'groupBirdNest02', loot_prob_template = 'high' },
    },
}

LootData.groups.group9mmSmall = {
    items = {
        { item = 'ammo9mmBulletBall', count = { 6, 8 }, loot_prob_template = 'ProbT0', loot_stage_count_mod = 0.01 },
        { item = 'ammo9mmBulletHP', count = { 6, 8 }, loot_prob_template = 'ProbT1', loot_stage_count_mod = 0.01 },
        { item = 'ammo9mmBulletAP', count = { 6, 8 }, loot_prob_template = 'ProbT2Cap', loot_stage_count_mod = 0.01 },
    },
}

LootData.groups.group9mmMedium = {
    items = {
        { item = 'ammo9mmBulletBall', count = { 10, 20 }, loot_prob_template = 'ProbT0', loot_stage_count_mod = 0.01 },
        { item = 'ammo9mmBulletHP', count = { 10, 20 }, loot_prob_template = 'ProbT1', loot_stage_count_mod = 0.01 },
        { item = 'ammo9mmBulletAP', count = { 10, 20 }, loot_prob_template = 'ProbT2Cap', loot_stage_count_mod = 0.01 },
    },
}

LootData.groups.group9mmLarge = {
    items = {
        { item = 'ammo9mmBulletBall', count = { 25, 35 }, loot_prob_template = 'ProbT0', loot_stage_count_mod = 0.01 },
        { item = 'ammo9mmBulletHP', count = { 25, 35 }, loot_prob_template = 'ProbT1', loot_stage_count_mod = 0.01 },
        { item = 'ammo9mmBulletAP', count = { 25, 35 }, loot_prob_template = 'ProbT2Cap', loot_stage_count_mod = 0.01 },
    },
}

LootData.groups.group762mmSmall = {
    items = {
        { item = 'ammo762mmBulletBall', count = { 5, 7 }, loot_prob_template = 'ProbT0', loot_stage_count_mod = 0.01 },
        { item = 'ammo762mmBulletHP', count = { 5, 7 }, loot_prob_template = 'ProbT1', loot_stage_count_mod = 0.01 },
        { item = 'ammo762mmBulletAP', count = { 5, 7 }, loot_prob_template = 'ProbT2Cap', loot_stage_count_mod = 0.01 },
    },
}

LootData.groups.group762mmMedium = {
    items = {
        { item = 'ammo762mmBulletBall', count = { 8, 15 }, loot_prob_template = 'ProbT0', loot_stage_count_mod = 0.01 },
        { item = 'ammo762mmBulletHP', count = { 8, 15 }, loot_prob_template = 'ProbT1', loot_stage_count_mod = 0.01 },
        { item = 'ammo762mmBulletAP', count = { 8, 15 }, loot_prob_template = 'ProbT2Cap', loot_stage_count_mod = 0.01 },
    },
}

LootData.groups.group762mmLarge = {
    items = {
        { item = 'ammo762mmBulletBall', count = { 20, 30 }, loot_prob_template = 'ProbT0', loot_stage_count_mod = 0.01 },
        { item = 'ammo762mmBulletHP', count = { 20, 30 }, loot_prob_template = 'ProbT1', loot_stage_count_mod = 0.01 },
        { item = 'ammo762mmBulletAP', count = { 20, 30 }, loot_prob_template = 'ProbT2Cap', loot_stage_count_mod = 0.01 },
    },
}

LootData.groups.group44MagnumSmall = {
    items = {
        { item = 'ammo44MagnumBulletBall', count = { 4, 6 }, loot_prob_template = 'ProbT0', loot_stage_count_mod = 0.01 },
        { item = 'ammo44MagnumBulletHP', count = { 4, 6 }, loot_prob_template = 'ProbT1', loot_stage_count_mod = 0.01 },
        { item = 'ammo44MagnumBulletAP', count = { 4, 6 }, loot_prob_template = 'ProbT2Cap', loot_stage_count_mod = 0.01 },
    },
}

LootData.groups.group44MagnumMedium = {
    items = {
        { item = 'ammo44MagnumBulletBall', count = { 8, 12 }, loot_prob_template = 'ProbT0', loot_stage_count_mod = 0.01 },
        { item = 'ammo44MagnumBulletHP', count = { 8, 12 }, loot_prob_template = 'ProbT1', loot_stage_count_mod = 0.01 },
        { item = 'ammo44MagnumBulletAP', count = { 8, 12 }, loot_prob_template = 'ProbT2Cap', loot_stage_count_mod = 0.01 },
    },
}

LootData.groups.group44MagnumLarge = {
    items = {
        { item = 'ammo44MagnumBulletBall', count = { 16, 26 }, loot_prob_template = 'ProbT0', loot_stage_count_mod = 0.01 },
        { item = 'ammo44MagnumBulletHP', count = { 16, 26 }, loot_prob_template = 'ProbT1', loot_stage_count_mod = 0.01 },
        { item = 'ammo44MagnumBulletAP', count = { 16, 26 }, loot_prob_template = 'ProbT2Cap', loot_stage_count_mod = 0.01 },
    },
}

LootData.groups.groupShotgunShellSmall = {
    items = {
        { item = 'ammoShotgunShell', count = { 2, 4 }, loot_prob_template = 'ProbT0', loot_stage_count_mod = 0.01 },
        { item = 'ammoShotgunSlug', count = { 2, 4 }, loot_prob_template = 'ProbT1Cap', loot_stage_count_mod = 0.01 },
    },
}

LootData.groups.groupShotgunShellMedium = {
    items = {
        { item = 'ammoShotgunShell', count = { 4, 6 }, loot_prob_template = 'ProbT0', loot_stage_count_mod = 0.01 },
        { item = 'ammoShotgunSlug', count = { 4, 6 }, loot_prob_template = 'ProbT1Cap', loot_stage_count_mod = 0.01 },
    },
}

LootData.groups.groupShotgunShellLarge = {
    items = {
        { item = 'ammoShotgunShell', count = { 6, 10 }, loot_prob_template = 'ProbT0', loot_stage_count_mod = 0.01 },
        { item = 'ammoShotgunSlug', count = { 6, 10 }, loot_prob_template = 'ProbT1Cap', loot_stage_count_mod = 0.01 },
    },
}

LootData.groups.groupArrowSmall = {
    items = {
        { item = 'ammoArrowStone', count = { 4, 6 }, loot_prob_template = 'ProbT0', loot_stage_count_mod = 0.01 },
        { item = 'ammoArrowIron', count = { 4, 6 }, loot_prob_template = 'ProbT1', loot_stage_count_mod = 0.01 },
        { item = 'ammoArrowSteelAP', count = { 4, 6 }, loot_prob_template = 'ProbT2Cap', loot_stage_count_mod = 0.01 },
        { item = 'ammoArrowFlaming', count = { 4, 6 }, loot_prob_template = 'ProbT2Cap', loot_stage_count_mod = 0.01 },
        { item = 'ammoArrowExploding', count = { 4, 6 }, loot_prob_template = 'ProbT3', loot_stage_count_mod = 0.01 },
    },
}

LootData.groups.groupArrowMedium = {
    items = {
        { item = 'ammoArrowStone', count = { 8, 12 }, loot_prob_template = 'ProbT0', loot_stage_count_mod = 0.01 },
        { item = 'ammoArrowIron', count = { 8, 12 }, loot_prob_template = 'ProbT1', loot_stage_count_mod = 0.01 },
        { item = 'ammoArrowSteelAP', count = { 8, 12 }, loot_prob_template = 'ProbT2Cap', loot_stage_count_mod = 0.01 },
        { item = 'ammoArrowFlaming', count = { 8, 12 }, loot_prob_template = 'ProbT2Cap', loot_stage_count_mod = 0.01 },
        { item = 'ammoArrowExploding', count = { 8, 12 }, loot_prob_template = 'ProbT3', loot_stage_count_mod = 0.01 },
    },
}

LootData.groups.groupArrowLarge = {
    items = {
        { item = 'ammoArrowStone', count = { 16, 24 }, loot_prob_template = 'ProbT0', loot_stage_count_mod = 0.01 },
        { item = 'ammoArrowIron', count = { 16, 24 }, loot_prob_template = 'ProbT1', loot_stage_count_mod = 0.01 },
        { item = 'ammoArrowSteelAP', count = { 16, 24 }, loot_prob_template = 'ProbT2Cap', loot_stage_count_mod = 0.01 },
        { item = 'ammoArrowFlaming', count = { 16, 24 }, loot_prob_template = 'ProbT2Cap', loot_stage_count_mod = 0.01 },
        { item = 'ammoArrowExploding', count = { 16, 24 }, loot_prob_template = 'ProbT3', loot_stage_count_mod = 0.01 },
    },
}

LootData.groups.groupCrossbowBoltSmall = {
    items = {
        { item = 'ammoCrossbowBoltStone', count = { 4, 6 }, loot_prob_template = 'ProbT0', loot_stage_count_mod = 0.01 },
        { item = 'ammoCrossbowBoltIron', count = { 4, 6 }, loot_prob_template = 'ProbT1', loot_stage_count_mod = 0.01 },
        { item = 'ammoCrossbowBoltSteelAP', count = { 4, 6 }, loot_prob_template = 'ProbT2Cap', loot_stage_count_mod = 0.01 },
        { item = 'ammoCrossbowBoltFlaming', count = { 4, 6 }, loot_prob_template = 'ProbT2Cap', loot_stage_count_mod = 0.01 },
        { item = 'ammoCrossbowBoltExploding', count = { 4, 6 }, loot_prob_template = 'ProbT3', loot_stage_count_mod = 0.01 },
    },
}

LootData.groups.groupCrossbowBoltMedium = {
    items = {
        { item = 'ammoCrossbowBoltStone', count = { 8, 12 }, loot_prob_template = 'ProbT0', loot_stage_count_mod = 0.01 },
        { item = 'ammoCrossbowBoltIron', count = { 8, 12 }, loot_prob_template = 'ProbT1', loot_stage_count_mod = 0.01 },
        { item = 'ammoCrossbowBoltSteelAP', count = { 8, 12 }, loot_prob_template = 'ProbT2Cap', loot_stage_count_mod = 0.01 },
        { item = 'ammoCrossbowBoltFlaming', count = { 8, 12 }, loot_prob_template = 'ProbT2Cap', loot_stage_count_mod = 0.01 },
        { item = 'ammoCrossbowBoltExploding', count = { 8, 12 }, loot_prob_template = 'ProbT3', loot_stage_count_mod = 0.01 },
    },
}

LootData.groups.groupCrossbowBoltLarge = {
    items = {
        { item = 'ammoCrossbowBoltStone', count = { 16, 24 }, loot_prob_template = 'ProbT0', loot_stage_count_mod = 0.01 },
        { item = 'ammoCrossbowBoltIron', count = { 16, 24 }, loot_prob_template = 'ProbT1', loot_stage_count_mod = 0.01 },
        { item = 'ammoCrossbowBoltSteelAP', count = { 16, 24 }, loot_prob_template = 'ProbT2Cap', loot_stage_count_mod = 0.01 },
        { item = 'ammoCrossbowBoltFlaming', count = { 16, 24 }, loot_prob_template = 'ProbT2Cap', loot_stage_count_mod = 0.01 },
        { item = 'ammoCrossbowBoltExploding', count = { 16, 24 }, loot_prob_template = 'ProbT3', loot_stage_count_mod = 0.01 },
    },
}

LootData.groups.groupResourceGunPowderSmall = {
    items = {
        { item = 'resourceGunPowder', count = { 10, 20 }, loot_stage_count_mod = 0.01 },
    },
}

LootData.groups.groupResourceGunPowderMedium = {
    items = {
        { item = 'resourceGunPowder', count = { 20, 30 }, loot_stage_count_mod = 0.01 },
    },
}

LootData.groups.groupResourceGunPowderLarge = {
    items = {
        { item = 'resourceGunPowder', count = { 30, 40 }, loot_stage_count_mod = 0.01 },
    },
}

LootData.groups.groupResourceBulletCasingSmall = {
    items = {
        { item = 'resourceBulletCasing', count = { 10, 20 }, loot_stage_count_mod = 0.01 },
    },
}

LootData.groups.groupResourceBulletCasingMedium = {
    items = {
        { item = 'resourceBulletCasing', count = { 20, 30 }, loot_stage_count_mod = 0.01 },
    },
}

LootData.groups.groupResourceBulletCasingLarge = {
    items = {
        { item = 'resourceBulletCasing', count = { 30, 40 }, loot_stage_count_mod = 0.01 },
    },
}

LootData.groups.groupResourceBulletTipSmall = {
    items = {
        { item = 'resourceBulletTip', count = { 10, 20 }, loot_stage_count_mod = 0.01 },
    },
}

LootData.groups.groupResourceBulletTipMedium = {
    items = {
        { item = 'resourceBulletTip', count = { 20, 30 }, loot_stage_count_mod = 0.01 },
    },
}

LootData.groups.groupResourceBulletTipLarge = {
    items = {
        { item = 'resourceBulletTip', count = { 30, 40 }, loot_stage_count_mod = 0.01 },
    },
}

LootData.groups.groupResourcePaperSmall = {
    items = {
        { item = 'resourcePaper', count = { 10, 20 }, loot_stage_count_mod = 0.01 },
    },
}

LootData.groups.groupResourcePaperMedium = {
    items = {
        { item = 'resourcePaper', count = { 20, 30 }, loot_stage_count_mod = 0.01 },
    },
}

LootData.groups.groupResourcePaperLarge = {
    items = {
        { item = 'resourcePaper', count = { 30, 40 }, loot_stage_count_mod = 0.01 },
    },
}

LootData.groups.groupResourceBuckshotSmall = {
    items = {
        { item = 'resourceBuckshot', count = { 10, 20 }, loot_stage_count_mod = 0.01 },
    },
}

LootData.groups.groupResourceBuckshotMedium = {
    items = {
        { item = 'resourceBuckshot', count = { 20, 30 }, loot_stage_count_mod = 0.01 },
    },
}

LootData.groups.groupResourceBuckshotLarge = {
    items = {
        { item = 'resourceBuckshot', count = { 30, 40 }, loot_stage_count_mod = 0.01 },
    },
}

LootData.groups.groupResourceArrowHeadSmall = {
    items = {
        { item = 'resourceArrowHeadIron', count = { 4, 6 }, loot_prob_template = 'ProbT0', loot_stage_count_mod = 0.01 },
        { item = 'resourceArrowHeadSteelAP', count = { 4, 6 }, loot_prob_template = 'ProbT1Cap', loot_stage_count_mod = 0.01 },
    },
}

LootData.groups.groupResourceArrowHeadMedium = {
    items = {
        { item = 'resourceArrowHeadIron', count = { 8, 12 }, loot_prob_template = 'ProbT0', loot_stage_count_mod = 0.01 },
        { item = 'resourceArrowHeadSteelAP', count = { 8, 12 }, loot_prob_template = 'ProbT1Cap', loot_stage_count_mod = 0.01 },
    },
}

LootData.groups.groupResourceArrowHeadLarge = {
    items = {
        { item = 'resourceArrowHeadIron', count = { 16, 24 }, loot_prob_template = 'ProbT0', loot_stage_count_mod = 0.01 },
        { item = 'resourceArrowHeadSteelAP', count = { 16, 24 }, loot_prob_template = 'ProbT1Cap', loot_stage_count_mod = 0.01 },
    },
}

LootData.groups.groupAmmoSmall = {
    items = {
        { group = 'group9mmSmall', tags = 'ammo9mm' },
        { group = 'group762mmSmall', tags = 'ammo762mm' },
        { group = 'group44MagnumSmall', loot_prob_template = 'ProbT1Cap', tags = 'ammo44Mag' },
        { group = 'groupShotgunShellSmall', tags = 'ammoShells' },
        { group = 'groupArrowSmall', loot_prob_template = 'ProbT0Delayed' },
        { group = 'groupCrossbowBoltSmall', loot_prob_template = 'ProbT1Cap' },
    },
}

LootData.groups.groupAmmoMedium = {
    items = {
        { group = 'group9mmMedium', tags = 'ammo9mm' },
        { group = 'group762mmMedium', tags = 'ammo762mm' },
        { group = 'group44MagnumMedium', loot_prob_template = 'ProbT1Cap', tags = 'ammo44Mag' },
        { group = 'groupShotgunShellMedium', tags = 'ammoShells' },
        { group = 'groupArrowMedium', loot_prob_template = 'ProbT0Delayed' },
        { group = 'groupCrossbowBoltMedium', loot_prob_template = 'ProbT1Cap' },
    },
}

LootData.groups.groupAmmoSmallNoArrow = {
    items = {
        { group = 'group9mmSmall', tags = 'ammo9mm' },
        { group = 'group762mmSmall', tags = 'ammo762mm' },
        { group = 'group44MagnumSmall', loot_prob_template = 'ProbT1Cap', tags = 'ammo44Mag' },
        { group = 'groupShotgunShellSmall', tags = 'ammoShells' },
    },
}

LootData.groups.groupAmmoMediumNoArrow = {
    items = {
        { group = 'group9mmMedium', tags = 'ammo9mm' },
        { group = 'group762mmMedium', tags = 'ammo762mm' },
        { group = 'group44MagnumMedium', loot_prob_template = 'ProbT1Cap', tags = 'ammo44Mag' },
        { group = 'groupShotgunShellMedium', tags = 'ammoShells' },
    },
}

LootData.groups.groupAmmoLarge = {
    items = {
        { group = 'group9mmLarge', tags = 'ammo9mm' },
        { group = 'group762mmLarge', tags = 'ammo762mm' },
        { group = 'group44MagnumLarge', loot_prob_template = 'ProbT1Cap', tags = 'ammo44Mag' },
        { group = 'groupShotgunShellLarge', tags = 'ammoShells' },
    },
}

LootData.groups.groupAmmoResourcesSmall = {
    items = {
        { group = 'groupResourceGunPowderSmall' },
        { group = 'groupResourceBulletCasingSmall' },
        { group = 'groupResourceBulletTipSmall' },
        { group = 'groupResourceBuckshotSmall' },
        { group = 'groupResourceArrowHeadSmall' },
    },
}

LootData.groups.groupAmmoResourcesMedium = {
    items = {
        { group = 'groupResourceGunPowderMedium' },
        { group = 'groupResourceBulletCasingMedium' },
        { group = 'groupResourceBulletTipMedium' },
        { group = 'groupResourceBuckshotMedium' },
        { group = 'groupResourceArrowHeadMedium' },
    },
}

LootData.groups.groupAmmoResourcesLarge = {
    items = {
        { group = 'groupResourceGunPowderLarge' },
        { group = 'groupResourceBulletCasingLarge' },
        { group = 'groupResourceBulletTipLarge' },
        { group = 'groupResourceBuckshotLarge' },
    },
}

LootData.groups.groupSmallAmmoLowHigh = {
    items = {
        { group = 'groupAmmoSmall', loot_prob_template = 'low' },
        { group = 'groupAmmoResourcesSmall', loot_prob_template = 'high' },
    },
}

LootData.groups.groupSmallAmmoMedMed = {
    items = {
        { group = 'groupAmmoSmall', loot_prob_template = 'med' },
        { group = 'groupAmmoResourcesSmall', loot_prob_template = 'med' },
    },
}

LootData.groups.groupMedAmmoMedMed = {
    items = {
        { group = 'groupAmmoMedium', loot_prob_template = 'med' },
        { group = 'groupAmmoResourcesMedium', loot_prob_template = 'med' },
    },
}

LootData.groups.groupMedAmmoHighMed = {
    items = {
        { group = 'groupAmmoMedium', loot_prob_template = 'high' },
        { group = 'groupAmmoResourcesMedium', loot_prob_template = 'med' },
    },
}

LootData.groups.groupAmmoMedium01 = {
    items = {
        { group = 'groupAmmoMedium' },
        { group = 'groupAmmoResourcesLarge', loot_prob_template = 'low' },
    },
}

LootData.groups.groupWeaponsLowHighMed = {
    items = {
        { group = 'groupWeaponModsScaled', loot_prob_template = 'low' },
        { group = 'weaponParts', loot_prob_template = 'high', tags = 'spearSkill,clubSkill,sledgeSkill,knuckleSkill,bladeSkill,roboticsSkill,rifleSkill,shotgunSkill,handgunSkill,machinegunSkill,bowSkill,explosivesSkill' },
        { group = 'groupWeaponsAllScaledNoStone', loot_prob_template = 'med', tags = 'spearSkill,clubSkill,sledgeSkill,knuckleSkill,bladeSkill,roboticsSkill,rifleSkill,shotgunSkill,handgunSkill,machinegunSkill,bowSkill,explosivesSkill' },
    },
}

LootData.groups.groupWeaponsLowMedHigh = {
    items = {
        { group = 'groupWeaponModsScaled', loot_prob_template = 'low' },
        { group = 'weaponParts', loot_prob_template = 'med', tags = 'spearSkill,clubSkill,sledgeSkill,knuckleSkill,bladeSkill,roboticsSkill,rifleSkill,shotgunSkill,handgunSkill,machinegunSkill,bowSkill,explosivesSkill' },
        { group = 'groupWeaponsAllScaledNoStone', loot_prob_template = 'high', tags = 'spearSkill,clubSkill,sledgeSkill,knuckleSkill,bladeSkill,roboticsSkill,rifleSkill,shotgunSkill,handgunSkill,machinegunSkill,bowSkill,explosivesSkill' },
    },
}

LootData.groups.groupWeaponsMedMedLow = {
    items = {
        { group = 'groupWeaponModsScaled', loot_prob_template = 'med' },
        { group = 'weaponParts', loot_prob_template = 'med', tags = 'spearSkill,clubSkill,sledgeSkill,knuckleSkill,bladeSkill,roboticsSkill,rifleSkill,shotgunSkill,handgunSkill,machinegunSkill,bowSkill,explosivesSkill' },
        { group = 'groupWeaponsAllScaledNoStone', loot_prob_template = 'low', tags = 'spearSkill,clubSkill,sledgeSkill,knuckleSkill,bladeSkill,roboticsSkill,rifleSkill,shotgunSkill,handgunSkill,machinegunSkill,bowSkill,explosivesSkill' },
    },
}

LootData.groups.groupWeaponsMedMedMed = {
    items = {
        { group = 'groupWeaponModsScaled', loot_prob_template = 'med' },
        { group = 'weaponParts', loot_prob_template = 'med', tags = 'spearSkill,clubSkill,sledgeSkill,knuckleSkill,bladeSkill,roboticsSkill,rifleSkill,shotgunSkill,handgunSkill,machinegunSkill,bowSkill,explosivesSkill' },
    },
}

LootData.groups.groupWeaponsMedLow = {
    items = {
        { group = 'groupWeaponModsScaled', loot_prob_template = 'medLow' },
        { group = 'weaponParts', loot_prob_template = 'high', tags = 'spearSkill,clubSkill,sledgeSkill,knuckleSkill,bladeSkill,roboticsSkill,rifleSkill,shotgunSkill,handgunSkill,machinegunSkill,bowSkill,explosivesSkill' },
        { group = 'groupWeaponsAllScaledNoStone', loot_prob_template = 'med', tags = 'spearSkill,clubSkill,sledgeSkill,knuckleSkill,bladeSkill,roboticsSkill,rifleSkill,shotgunSkill,handgunSkill,machinegunSkill,bowSkill,explosivesSkill' },
    },
}

LootData.groups.groupWeaponsMedMedHigh = {
    items = {
        { group = 'groupWeaponsAllScaledNoStone', loot_prob_template = 'high' },
    },
}

LootData.groups.groupWeaponsHighMedLow = {
    items = {
        { group = 'groupWeaponModsScaled', loot_prob_template = 'high' },
        { group = 'weaponParts', loot_prob_template = 'med', tags = 'spearSkill,clubSkill,sledgeSkill,knuckleSkill,bladeSkill,roboticsSkill,rifleSkill,shotgunSkill,handgunSkill,machinegunSkill,bowSkill,explosivesSkill' },
        { group = 'groupWeaponsAllScaledNoStone', loot_prob_template = 'low', tags = 'spearSkill,clubSkill,sledgeSkill,knuckleSkill,bladeSkill,roboticsSkill,rifleSkill,shotgunSkill,handgunSkill,machinegunSkill,bowSkill,explosivesSkill' },
    },
}

LootData.groups.groupValuablesSmall = {
    items = {
        { item = 'oldCash', count = { 5, 10 }, loot_prob_template = 'high' },
        { item = 'casinoCoin', count = { 5, 10 }, loot_prob_template = 'medHigh' },
    },
}

LootData.groups.groupValuablesMed = {
    items = {
        { item = 'oldCash', count = { 100, 500 }, loot_prob_template = 'high' },
        { item = 'casinoCoin', count = { 200, 600 }, loot_prob_template = 'medHigh' },
        { item = 'resourceSilverNugget', count = { 6, 14 }, loot_prob_template = 'med' },
        { item = 'resourceGoldNugget', count = { 3, 6 }, loot_prob_template = 'medLow' },
        { item = 'resourceRawDiamond', count = { 2, 3 }, loot_prob_template = 'low' },
    },
}

LootData.groups.groupValuablesLarge = {
    items = {
        { item = 'oldCash', count = { 100, 500 }, loot_prob_template = 'high' },
        { item = 'casinoCoin', count = { 200, 600 }, loot_prob_template = 'medHigh' },
        { item = 'resourceSilverNugget', count = { 6, 14 }, loot_prob_template = 'med' },
        { item = 'resourceGoldNugget', count = { 3, 6 }, loot_prob_template = 'medLow' },
        { item = 'resourceRawDiamond', count = { 2, 3 }, loot_prob_template = 'low' },
    },
}

LootData.groups.groupValuablesExtraLarge = {
    items = {
        { item = 'oldCash', count = { 100, 500 }, loot_prob_template = 'med' },
        { item = 'casinoCoin', count = { 3000, 8000 }, loot_prob_template = 'high' },
        { item = 'resourceSilverNugget', count = { 6, 14 }, loot_prob_template = 'med' },
        { item = 'resourceGoldNugget', count = { 3, 6 }, loot_prob_template = 'medLow' },
        { item = 'resourceRawDiamond', count = { 2, 3 }, loot_prob_template = 'low' },
    },
}

LootData.groups.groupFoodTrashCommon = {
    items = {
        { item = 'resourceBone', count = { 1, 3 }, loot_prob_template = 'med' },
        { item = 'foodRottingFlesh', count = { 1, 3 }, loot_prob_template = 'medLow' },
        { item = 'foodShamSandwich', loot_prob_template = 'low' },
        { item = 'resourceAnimalFat', count = { 1, 2 }, loot_prob_template = 'veryLow' },
        { item = 'drinkJarEmpty', count = 1, loot_prob_template = 'veryLow' },
    },
}

LootData.groups.groupFoodTrashUncommon = {
    items = {
        { item = 'resourceBone', count = { 1, 3 }, loot_prob_template = 'medHigh' },
        { item = 'foodRottingFlesh', count = { 1, 3 }, loot_prob_template = 'med' },
        { item = 'foodCropCorn', count = { 1, 2 }, loot_prob_template = 'medLow' },
        { item = 'foodCropPotato', count = { 1, 2 }, loot_prob_template = 'medLow' },
        { item = 'foodShamSandwich', loot_prob_template = 'medLow' },
        { item = 'foodCornMeal', count = { 1, 2 }, loot_prob_template = 'medLow' },
        { item = 'foodCropYuccaFruit', count = { 1, 2 }, loot_prob_template = 'low' },
        { item = 'resourceAnimalFat', count = { 1, 2 }, loot_prob_template = 'veryLow' },
        { item = 'foodCropBlueberries', count = { 2, 4 }, loot_prob_template = 'veryLow' },
        { item = 'foodCropPumpkin', count = { 1, 2 }, loot_prob_template = 'veryLow' },
        { item = 'drinkJarEmpty', count = 1, loot_prob_template = 'veryLow' },
    },
}

LootData.groups.groupCookingTools = {
    items = {
        { item = 'toolCookingPot', random_durability = false },
        { item = 'toolCookingGrill', random_durability = false },
    },
}

LootData.groups.groupIngredientsCommon = {
    items = {
        { item = 'resourceCropCoffeeBeans', count = { 1, 3 } },
        { item = 'resourceCropGoldenrodPlant', count = { 3, 6 } },
        { item = 'resourceCropChrysanthemumPlant', count = { 3, 6 } },
        { item = 'foodCornMeal', count = { 1, 2 } },
    },
}

LootData.groups.groupIngredientsUncommon = {
    items = {
        { item = 'resourceAnimalFat', count = { 1, 4 } },
        { item = 'foodCropBlueberries', count = { 3, 6 } },
        { item = 'foodCropCorn', count = { 1, 4 } },
        { item = 'foodCropPotato', count = { 1, 4 } },
        { item = 'foodCropYuccaFruit', count = { 1, 4 } },
        { item = 'foodCropMushrooms', count = { 1, 4 } },
        { item = 'foodCropPumpkin', count = { 1, 4 } },
    },
}

LootData.groups.groupIngredientsRare = {
    items = {
        { item = 'foodEgg', count = { 1, 2 } },
        { item = 'foodRawMeat', count = { 1, 4 } },
        { item = 'resourceCropHopsFlower' },
    },
}

LootData.groups.groupFoodCommon = {
    items = {
        { item = 'foodCanChicken' },
        { item = 'foodCanMiso' },
        { item = 'foodCanSoup' },
        { item = 'foodCanPears' },
        { item = 'foodCornMeal' },
        { item = 'foodCanCatfood' },
        { item = 'foodShamSandwich' },
        { item = 'foodCharredMeat' },
    },
}

LootData.groups.groupFoodPileCommon = {
    items = {
        { item = 'foodCanChicken' },
        { item = 'foodCanMiso' },
        { item = 'foodCanSoup' },
        { item = 'foodCanPears' },
        { item = 'foodCornBread' },
        { item = 'foodCanCatfood' },
        { item = 'foodCharredMeat' },
    },
}

LootData.groups.groupFoodUncommon = {
    items = {
        { item = 'foodCanBeef' },
        { item = 'foodCanChili' },
        { item = 'foodCanDogfood' },
        { item = 'foodCanSham' },
        { item = 'foodCanLamb' },
        { item = 'foodCanPasta' },
        { item = 'foodCanPeas' },
        { item = 'foodCanSalmon' },
        { item = 'foodCanStock' },
        { item = 'foodCanTuna' },
    },
}

LootData.groups.groupFoodRare = {
    items = {
        { item = 'foodBlueberryPie' },
        { item = 'foodMeatStew' },
        { item = 'foodShamChowder' },
        { item = 'foodHoboStew' },
    },
}

LootData.groups.groupDrinksCommon = {
    items = {
        { item = 'drinkJarEmpty', count = 1 },
        { item = 'drinkJarRiverWater', count = 1, loot_prob_template = 'medLow' },
        { item = 'drinkJarBoiledWater', count = 1, loot_prob_template = 'low' },
        { item = 'drinkJarPureMineralWater', count = 1, loot_prob_template = 'veryLow' },
    },
}

LootData.groups.groupDrinksUncommon = {
    items = {
        { item = 'drinkJarYuccaJuice' },
        { item = 'drinkJarGoldenRodTea' },
        { item = 'drinkJarRedTea' },
        { item = 'drinkJarCoffee' },
        { item = 'drinkJarBeer' },
    },
}

LootData.groups.groupDrinksRare = {
    items = {
        { item = 'drinkYuccaJuiceSmoothie' },
        { item = 'drinkJarBlackStrapCoffee' },
        { item = 'drinkJarPureMineralWater' },
        { item = 'drinkCanMegaCrush' },
        { item = 'drinkJarGrandpasAwesomeSauce' },
        { item = 'drinkJarGrandpasLearningElixir' },
        { item = 'drinkJarGrandpasMoonshine' },
    },
}

LootData.groups.groupFoodSmall01 = {
    items = {
        { group = 'groupFoodPileCommon', loot_prob_template = 'high' },
        { group = 'groupFoodUncommon', loot_prob_template = 'med' },
        { group = 'groupFoodRare', loot_prob_template = 'veryLow' },
    },
}

LootData.groups.groupDrinksSmall01 = {
    items = {
        { group = 'groupDrinksCommon', loot_prob_template = 'high' },
        { group = 'groupDrinksUncommon', loot_prob_template = 'low' },
        { group = 'groupDrinksRare', loot_prob_template = 'veryLow' },
    },
}

LootData.groups.groupIngredientsSmall01 = {
    items = {
        { group = 'groupIngredientsCommon' },
    },
}

LootData.groups.groupFoodMed01 = {
    items = {
        { group = 'groupFoodPileCommon', loot_prob_template = 'high' },
        { group = 'groupFoodUncommon', loot_prob_template = 'med' },
        { group = 'groupFoodRare', loot_prob_template = 'low' },
    },
}

LootData.groups.groupDrinksMed01 = {
    items = {
        { group = 'groupDrinksCommon', loot_prob_template = 'high' },
        { group = 'groupDrinksUncommon', loot_prob_template = 'low' },
        { group = 'groupDrinksRare', loot_prob_template = 'veryLow' },
    },
}

LootData.groups.groupIngredientsMed01 = {
    items = {
        { group = 'groupIngredientsCommon' },
    },
}

LootData.groups.groupIngredientsMed02 = {
    items = {
        { group = 'groupIngredientsCommon' },
    },
}

LootData.groups.groupFoodLarge01 = {
    items = {
        { group = 'groupFoodPileCommon', loot_prob_template = 'low' },
        { group = 'groupFoodUncommon', loot_prob_template = 'med' },
        { group = 'groupFoodRare', loot_prob_template = 'high' },
    },
}

LootData.groups.groupDrinksLarge01 = {
    items = {
        { group = 'groupDrinksCommon', loot_prob_template = 'low' },
        { group = 'groupDrinksUncommon', loot_prob_template = 'low' },
        { group = 'groupDrinksRare', loot_prob_template = 'veryLow' },
    },
}

LootData.groups.groupFoodLarge02 = {
    items = {
        { group = 'groupFoodPileCommon', loot_prob_template = 'low' },
        { group = 'groupFoodUncommon', loot_prob_template = 'med' },
        { group = 'groupFoodRare', loot_prob_template = 'high' },
    },
}

LootData.groups.groupDrinksLarge02 = {
    items = {
        { group = 'groupDrinksCommon', loot_prob_template = 'low' },
        { group = 'groupDrinksUncommon', loot_prob_template = 'low' },
        { group = 'groupDrinksRare', loot_prob_template = 'veryLow' },
    },
}

LootData.groups.groupIngredientsLarge01 = {
    items = {
        { group = 'groupIngredientsCommon' },
    },
}

LootData.groups.groupIngredientsLarge02 = {
    items = {
        { group = 'groupIngredientsCommon' },
    },
}

LootData.groups.groupMedicalAll = {
    count = 1,
    items = {
        { item = 'resourceCloth', count = { 1, 3 } },
        { item = 'resourceScrapPolymers', count = { 1, 3 } },
        { item = 'resourcePaper', count = { 1, 3 } },
        { item = 'medicalBandage', loot_prob_template = 'medHigh' },
        { item = 'resourceSewingKit', loot_prob_template = 'medHigh' },
        { item = 'medicalAloeCream', loot_prob_template = 'med' },
        { item = 'medicalSplint', loot_prob_template = 'low' },
        { item = 'foodHoney', loot_prob_template = 'low' },
        { item = 'drugVitamins', loot_prob_template = 'high' },
        { item = 'drugPainkillers', loot_prob_template = 'high' },
        { item = 'drugSteroids', loot_prob_template = 'medHigh' },
        { item = 'medicalBloodBag', loot_prob_template = 'med' },
        { item = 'medicalFirstAidBandage', loot_prob_template = 'med' },
        { item = 'medicalPlasterCast', loot_prob_template = 'low' },
        { item = 'drugHerbalAntibiotics', loot_prob_template = 'veryLow' },
        { item = 'medicalFirstAidKit', loot_prob_template = 'low' },
        { item = 'drugFortBites', loot_prob_template = 'veryLow' },
        { item = 'drugRecog', loot_prob_template = 'veryLow' },
        { item = 'drugAntibiotics', loot_prob_template = 'veryLow' },
    },
}

LootData.groups.groupMedicalCommon = {
    count = 1,
    items = {
        { item = 'resourceCloth', count = { 1, 3 } },
        { item = 'resourceScrapPolymers', count = { 1, 3 } },
        { item = 'resourcePaper', count = { 1, 3 } },
        { item = 'medicalBandage', loot_prob_template = 'medHigh' },
        { item = 'resourceSewingKit', loot_prob_template = 'medHigh' },
        { item = 'medicalAloeCream', loot_prob_template = 'med' },
        { item = 'medicalSplint', loot_prob_template = 'low' },
        { item = 'foodHoney', loot_prob_template = 'low' },
    },
}

LootData.groups.groupMedicalUncommon = {
    count = 1,
    items = {
        { item = 'drugVitamins', loot_prob_template = 'high' },
        { item = 'drugPainkillers', loot_prob_template = 'high' },
        { item = 'drugSteroids', loot_prob_template = 'medHigh' },
        { item = 'medicalBloodBag', loot_prob_template = 'med' },
        { item = 'medicalFirstAidBandage', loot_prob_template = 'med' },
        { item = 'medicalPlasterCast', loot_prob_template = 'low' },
        { item = 'drugHerbalAntibiotics', loot_prob_template = 'veryLow' },
    },
}

LootData.groups.groupMedicalRare = {
    count = 1,
    items = {
        { item = 'medicalFirstAidKit' },
        { item = 'drugFortBites' },
        { item = 'drugRecog' },
        { item = 'drugAntibiotics', loot_prob_template = 'veryLow' },
    },
}

LootData.groups.groupMedicalSmall01 = {
    items = {
        { group = 'groupMedicalCommon', loot_prob_template = 'high' },
        { group = 'groupMedicalUncommon', loot_prob_template = 'med' },
        { group = 'groupMedicalRare', loot_prob_template = 'veryLow' },
    },
}

LootData.groups.groupMedicalSmall02 = {
    items = {
        { group = 'groupMedicalCommon', loot_prob_template = 'high' },
        { group = 'groupMedicalUncommon', loot_prob_template = 'med' },
        { group = 'groupMedicalRare', loot_prob_template = 'veryLow' },
    },
}

LootData.groups.groupMedicalSmall03 = {
    items = {
        { group = 'groupMedicalCommon', loot_prob_template = 'high' },
        { group = 'groupMedicalUncommon', loot_prob_template = 'med' },
        { group = 'groupMedicalRare', loot_prob_template = 'veryLow' },
    },
}

LootData.groups.groupMedicalMed01 = {
    items = {
        { group = 'groupMedicalCommon', loot_prob_template = 'med' },
        { group = 'groupMedicalUncommon', loot_prob_template = 'high' },
        { group = 'groupMedicalRare', loot_prob_template = 'low' },
    },
}

LootData.groups.groupMedicalMed02 = {
    items = {
        { group = 'groupMedicalCommon', loot_prob_template = 'med' },
        { group = 'groupMedicalUncommon', loot_prob_template = 'high' },
        { group = 'groupMedicalRare', loot_prob_template = 'low' },
    },
}

LootData.groups.groupMedicalMed03 = {
    items = {
        { group = 'groupMedicalCommon', loot_prob_template = 'med' },
        { group = 'groupMedicalUncommon', loot_prob_template = 'high' },
        { group = 'groupMedicalRare', loot_prob_template = 'low' },
    },
}

LootData.groups.groupMedicalMed04 = {
    items = {
        { group = 'groupMedicalCommon', loot_prob_template = 'high' },
        { group = 'groupMedicalUncommon', loot_prob_template = 'med' },
        { group = 'groupMedicalRare', loot_prob_template = 'veryLow' },
    },
}

LootData.groups.groupMedicalLarge01 = {
    items = {
        { group = 'groupMedicalCommon', loot_prob_template = 'low' },
        { group = 'groupMedicalUncommon', loot_prob_template = 'med' },
        { group = 'groupMedicalRare', loot_prob_template = 'high' },
    },
}

LootData.groups.groupMedicalLarge02 = {
    items = {
        { group = 'groupMedicalCommon', loot_prob_template = 'high' },
        { group = 'groupMedicalUncommon', loot_prob_template = 'med' },
        { group = 'groupMedicalRare', loot_prob_template = 'low' },
    },
}

LootData.groups.groupMedicalLarge03 = {
    items = {
        { group = 'groupMedicalCommon', loot_prob_template = 'high' },
        { group = 'groupMedicalUncommon', loot_prob_template = 'med' },
        { group = 'groupMedicalRare', loot_prob_template = 'low' },
    },
}

LootData.groups.groupChem01 = {
    items = {
        { item = 'resourceGlue', count = { 1, 5 } },
        { item = 'resourceOilShale', count = { 25, 50 } },
        { item = 'resourcePotassiumNitratePowder', count = { 25, 50 } },
        { item = 'resourceCoal', count = { 25, 50 } },
        { item = 'resourceScrapLead', count = { 25, 50 } },
        { item = 'resourceOil', loot_prob_template = 'med' },
        { item = 'resourceAcid', count = 1, loot_prob_template = 'medHigh' },
        { item = 'resourceTestosteroneExtract', loot_prob_template = 'low' },
        { item = 'resourceSilverNugget', loot_prob_template = 'veryLow' },
        { item = 'resourceGoldNugget', loot_prob_template = 'veryLow' },
        { item = 'drinkJarEmpty', loot_prob_template = 'veryLow' },
        { item = 'toolBeaker', loot_prob_template = 'veryLow' },
    },
}

LootData.groups.groupCupboard01 = {
    items = {
        { group = 'groupFoodTrashUncommon', loot_prob_template = 'high' },
        { item = 'resourceCloth', count = { 1, 4 }, loot_prob_template = 'low' },
        { group = 'groupFoodCommon', loot_prob_template = 'veryLow', tags = 'foodSkill' },
        { item = 'foodSkillMagazine', loot_prob_template = 'veryLow' },
        { item = 'drinkJarEmpty', loot_prob_template = 'veryLow' },
    },
}

LootData.groups.groupCupboard02 = {
    items = {
        { group = 'groupCookingTools', loot_prob_template = 'low' },
        { group = 'groupIngredientsCommon', loot_prob_template = 'high' },
        { item = 'foodSkillMagazine', loot_prob_template = 'veryLow' },
        { group = 'seeds', loot_prob_template = 'veryLow', tags = 'seedSkill' },
    },
}

LootData.groups.groupCupboard = {
    count = 'all',
    items = {
        { group = 'groupCupboard01', count = 1 },
        { group = 'groupCupboard02', force_prob = true, loot_prob_template = 'low' },
    },
}

LootData.groups.groupMicrowave01 = {
    items = {
        { group = 'groupFoodTrashUncommon', loot_prob_template = 'high' },
        { group = 'groupFoodCommon', loot_prob_template = 'low', tags = 'foodSkill' },
    },
}

LootData.groups.groupMicrowave02 = {
    items = {
        { group = 'groupAmmoSmall', loot_prob_template = 'veryLow', tags = 'ammo9mm,ammo44Mag,ammo762mm,ammoShells' },
        { group = 'groupFoodTrashUncommon', loot_prob_template = 'high', tags = 'foodSkill' },
    },
}

LootData.groups.groupMicrowave = {
    count = 'all',
    items = {
        { group = 'groupMicrowave01', count = 1 },
        { group = 'groupMicrowave02', force_prob = true, loot_prob_template = 'veryLow' },
    },
}

LootData.groups.groupRefrigerator01 = {
    items = {
        { group = 'groupFoodTrashUncommon', loot_prob_template = 'high' },
        { group = 'groupFoodCommon', loot_prob_template = 'low' },
        { group = 'groupFoodUncommon', loot_prob_template = 'veryLow' },
        { group = 'groupFoodRare', loot_prob_template = 'veryLow' },
    },
}

LootData.groups.groupRefrigerator02 = {
    items = {
        { group = 'groupDrinksCommon', loot_prob_template = 'low' },
        { group = 'groupDrinksUncommon', loot_prob_template = 'low' },
        { group = 'groupDrinksRare', loot_prob_template = 'veryLow' },
    },
}

LootData.groups.groupRefrigerator = {
    count = 'all',
    items = {
        { group = 'groupRefrigerator01', count = 1 },
        { group = 'groupRefrigerator02', force_prob = true, loot_prob_template = 'veryLow' },
    },
}

LootData.groups.groupBeerCooler01 = {
    items = {
        { item = 'drinkJarBeer', loot_prob_template = 'high' },
        { group = 'groupFoodCommon', loot_prob_template = 'low' },
    },
}

LootData.groups.groupBeerCooler = {
    count = 'all',
    items = {
        { group = 'groupBeerCooler01', count = { 1, 2 } },
    },
}

LootData.groups.groupCoffeeMaker01 = {
    items = {
        { item = 'resourceCropCoffeeBeans', count = { 1, 3 } },
        { item = 'resourcePaper', count = 1 },
        { item = 'drinkJarRiverWater', count = 1, loot_prob_template = 'medLow' },
        { item = 'drinkJarBoiledWater', count = 1, loot_prob_template = 'low' },
        { item = 'drinkJarCoffee', count = 1, loot_prob_template = 'veryLow' },
    },
}

LootData.groups.groupCoffeeMaker = {
    count = 'all',
    items = {
        { group = 'groupCoffeeMaker01', count = 1 },
    },
}

LootData.groups.groupSodaFountain01 = {
    items = {
        { item = 'resourcePaper', count = 1 },
        { item = 'drinkJarRiverWater', count = 1, loot_prob_template = 'medLow' },
        { item = 'drinkJarBoiledWater', count = 1, loot_prob_template = 'low' },
        { item = 'drinkCanMegaCrush', count = 1, loot_prob_template = 'veryLow' },
    },
}

LootData.groups.groupSodaFountain = {
    count = 'all',
    items = {
        { group = 'groupSodaFountain01', count = 1 },
    },
}

LootData.groups.groupShoppingCart01 = {
    items = {
        { group = 'groupFoodTrashUncommon', loot_prob_template = 'high' },
        { group = 'groupFoodCommon', loot_prob_template = 'low', tags = 'foodSkill' },
        { group = 'groupDrinksCommon', loot_prob_template = 'veryLow', tags = 'foodSkill' },
    },
}

LootData.groups.groupShoppingCart02 = {
    items = {
        { group = 'groupDrinksUncommon', loot_prob_template = 'low' },
        { group = 'groupDrinksRare', loot_prob_template = 'veryLow' },
        { group = 'foodCandy', loot_prob_template = 'low' },
    },
}

LootData.groups.groupShoppingCart = {
    count = 'all',
    items = {
        { group = 'groupShoppingCart01', count = 1 },
        { group = 'groupShoppingCart02', force_prob = true, loot_prob_template = 'veryLow' },
    },
}

LootData.groups.groupShamwayShelves01 = {
    items = {
        { item = 'resourcePaper', count = { 1, 4 }, loot_prob_template = 'high' },
        { item = 'resourceScrapPolymers', count = { 1, 4 }, loot_prob_template = 'high' },
        { item = 'resourceScrapIron', count = { 1, 4 }, loot_prob_template = 'medHigh' },
        { item = 'resourceCloth', count = { 1, 4 }, loot_prob_template = 'med' },
        { group = 'groupFoodTrashUncommon', loot_prob_template = 'med' },
    },
}

LootData.groups.groupShamwayShelves02 = {
    items = {
        { group = 'groupFoodCommon', loot_prob_template = 'veryLow' },
        { group = 'groupDrinksCommon', loot_prob_template = 'low' },
    },
}

LootData.groups.groupShamwayShelves = {
    count = 'all',
    items = {
        { group = 'groupShamwayShelves01', count = 1 },
        { group = 'groupShamwayShelves02', force_prob = true, loot_prob_template = 'low' },
    },
}

LootData.groups.groupIntroBuriedSupplies = {
    count = 'all',
    items = {
        { item = 'foodShamSandwich', count = 1 },
        { item = 'drinkJarEmpty', count = 1 },
        { item = 'foodRottingFlesh', count = 1 },
        { item = 'oldCash', count = { 100, 200 }, requirements = { { class = 'Progression', name = 'perkTreasureHunter', operation = 'GTE', value = '4' } } },
        { item = 'casinoCoin', count = { 100, 200 }, requirements = { { class = 'Progression', name = 'perkTreasureHunter', operation = 'GTE', value = '4' } } },
        { group = 'groupTreasureHunter5', count = 1, requirements = { { class = 'Progression', name = 'perkTreasureHunter', operation = 'Equals', value = '5' } } },
    },
}

LootData.groups.groupBuriedSuppliesT1_01 = {
    items = {
        { group = 'groupFoodCommon', loot_prob_template = 'high' },
        { group = 'groupFoodUncommon', loot_prob_template = 'med' },
        { group = 'groupFoodRare', loot_prob_template = 'veryLow' },
    },
}

LootData.groups.groupBuriedSuppliesT1_02 = {
    items = {
        { group = 'groupDrinksCommon', loot_prob_template = 'high' },
        { group = 'groupDrinksUncommon', loot_prob_template = 'veryLow' },
        { group = 'groupDrinksRare', loot_prob_template = 'veryLow' },
    },
}

LootData.groups.groupBuriedSuppliesT1_03 = {
    items = {
        { item = 'foodSkillMagazine' },
        { item = 'seedSkillMagazine' },
    },
}

LootData.groups.groupBuriedSuppliesT1 = {
    count = 'all',
    items = {
        { group = 'groupBuriedSuppliesT1_01', count = 2 },
        { group = 'groupBuriedSuppliesT1_02', count = 1 },
        { group = 'groupBuriedSuppliesT1_03', count = 1 },
        { item = 'oldCash', count = { 100, 200 }, requirements = { { class = 'Progression', name = 'perkTreasureHunter', operation = 'GTE', value = '4' } } },
        { item = 'casinoCoin', count = { 100, 200 }, requirements = { { class = 'Progression', name = 'perkTreasureHunter', operation = 'GTE', value = '4' } } },
        { group = 'groupTreasureHunter5', count = 1, requirements = { { class = 'Progression', name = 'perkTreasureHunter', operation = 'Equals', value = '5' } } },
    },
}

LootData.groups.groupShamwayProduce01 = {
    items = {
        { group = 'seedsNoFlowers', loot_prob_template = 'high' },
        { item = 'resourceWood', count = { 2, 4 }, loot_prob_template = 'low' },
        { item = 'foodRottingFlesh', count = { 1, 3 }, loot_prob_template = 'low' },
    },
}

LootData.groups.groupShamwayProduce = {
    count = 'all',
    items = {
        { group = 'groupShamwayProduce01', count = 1 },
    },
}

LootData.groups.groupShamwayFreezer01 = {
    items = {
        { group = 'groupFoodCommon', loot_prob_template = 'low' },
        { group = 'groupFoodUncommon', loot_prob_template = 'med' },
        { group = 'groupFoodRare', loot_prob_template = 'veryLow' },
        { group = 'groupFoodTrashUncommon', loot_prob_template = 'high' },
    },
}

LootData.groups.groupShamwayFreezer = {
    count = 'all',
    items = {
        { group = 'groupShamwayFreezer01', count = 1 },
    },
}

LootData.groups.groupShamwayCooler01 = {
    items = {
        { group = 'groupDrinksCommon', loot_prob_template = 'high' },
        { group = 'groupDrinksUncommon', loot_prob_template = 'low' },
        { group = 'groupDrinksRare', loot_prob_template = 'veryLow' },
    },
}

LootData.groups.groupShamwayCooler = {
    count = 'all',
    items = {
        { group = 'groupShamwayCooler01', count = { 1, 2 } },
    },
}

LootData.groups.groupPigTrough01 = {
    items = {
        { group = 'seeds', loot_prob_template = 'high', tags = 'seedSkill' },
        { group = 'groupFoodTrashUncommon', loot_prob_template = 'med', tags = 'foodSkill' },
        { item = 'foodRottingFlesh', count = { 1, 3 }, loot_prob_template = 'low' },
    },
}

LootData.groups.groupPigTrough = {
    count = 'all',
    items = {
        { group = 'groupPigTrough01', count = { 1, 2 } },
    },
}

LootData.groups.groupAmmoPileSmall = {
    count = 'all',
    items = {
        { group = 'groupAmmoSmall', count = 1 },
        { group = 'groupSmallAmmoLowHigh', force_prob = true, loot_prob_template = 'low' },
        { group = 'groupWeaponsMedMedLow', force_prob = true, loot_prob_template = 'low' },
    },
}

LootData.groups.groupAmmoPileMed = {
    count = 'all',
    items = {
        { group = 'groupAmmoMedium01', count = 1 },
        { group = 'groupSmallAmmoMedMed', force_prob = true, loot_prob_template = 'high' },
        { group = 'groupSmallAmmoLowHigh', force_prob = true, loot_prob_template = 'med' },
        { group = 'groupWeaponsMedMedMed', force_prob = true, loot_prob_template = 'low' },
    },
}

LootData.groups.groupAmmoPileLarge = {
    count = 'all',
    items = {
        { group = 'groupAmmoLarge', count = 2 },
        { group = 'groupAmmoResourcesLarge', count = 2 },
        { group = 'groupAmmoMediumNoArrow', force_prob = true, loot_prob_template = 'med' },
        { group = 'groupAmmoSmallNoArrow', force_prob = true, loot_prob_template = 'low' },
        { group = 'groupWeaponsLowMedHigh', force_prob = true, loot_prob_template = 'med' },
        { group = 'groupWeaponsLowMedHigh', force_prob = true, loot_prob_template = 'low' },
    },
}

LootData.groups.groupAmmoMunitions = {
    count = 'all',
    items = {
        { group = 'groupAmmoLarge', count = 3 },
        { group = 'groupMedAmmoMedMed', force_prob = true, loot_prob_template = 'med' },
        { group = 'groupSmallAmmoLowHigh', force_prob = true, loot_prob_template = 'low' },
        { group = 'groupWeaponsMedMedLow', force_prob = true, loot_prob_template = 'med' },
        { group = 'groupWeaponsMedMedLow', force_prob = true, loot_prob_template = 'low' },
    },
}

LootData.groups.groupSmallWeaponBag = {
    count = 'all',
    items = {
        { group = 'groupWeaponsLowHighMed', count = 1 },
        { group = 'weaponSkillMagazinesOnly', force_prob = true, loot_prob_template = 'med' },
        { group = 'groupWeaponsHighMedLow', force_prob = true, loot_prob_template = 'med' },
        { group = 'groupSmallAmmoMedMed', force_prob = true, loot_prob_template = 'low' },
        { group = 'weaponSkillMagazinesOnly', count = 1, buffs = 'buffPerkBookwormSuccess', requirements = { { class = 'RandomRoll', min_max = { 0, 100 }, operation = 'LTE', seed_type = 'Random', value = '@$perkBookwormChance' } } },
    },
}

LootData.groups.groupLargeWeaponBag = {
    count = 'all',
    items = {
        { group = 'groupWeaponsMedMedHigh', count = 1 },
        { group = 'weaponSkillMagazinesOnly', force_prob = true, loot_prob_template = 'med' },
        { group = 'groupWeaponsMedMedMed', force_prob = true, loot_prob_template = 'high' },
        { group = 'groupSmallAmmoMedMed', force_prob = true, loot_prob_template = 'high' },
        { group = 'weaponSkillMagazinesOnly', count = 1, buffs = 'buffPerkBookwormSuccess', requirements = { { class = 'RandomRoll', min_max = { 0, 100 }, operation = 'LTE', seed_type = 'Random', value = '@$perkBookwormChance' } } },
    },
}

LootData.groups.groupGunRack = {
    count = 'all',
    items = {
        { group = 'groupWeaponsLowHighMed', count = { 1, 2 } },
        { group = 'groupWeaponsHighMedLow', force_prob = true, loot_prob_template = 'med' },
        { group = 'groupSmallAmmoMedMed', force_prob = true, loot_prob_template = 'low' },
    },
}

LootData.groups.groupAmmoRackDisplay = {
    count = 'all',
    items = {
        { group = 'groupSmallAmmoMedMed', count = 1 },
        { group = 'groupSmallAmmoLowHigh', force_prob = true, loot_prob_template = 'low' },
        { group = 'groupWeaponsMedMedLow', force_prob = true, loot_prob_template = 'low' },
    },
}

LootData.groups.groupSafeBooks = {
    abundance_type = 'Books',
    items = {
        { item = 'bookLuckyLooterAmmunition' },
        { item = 'bookLuckyLooterBooks' },
        { item = 'bookLuckyLooterBrass' },
        { item = 'bookLuckyLooterDukes' },
        { item = 'bookLuckyLooterFood' },
        { item = 'bookLuckyLooterLead' },
        { item = 'bookLuckyLooterMedical' },
        { item = 'bookGreatHeistAdrenalineFall' },
        { item = 'bookGreatHeistGoldRush' },
        { item = 'bookGreatHeistClaimed' },
        { item = 'bookGreatHeistGems' },
        { item = 'bookGreatHeistMotionDetection' },
        { item = 'bookGreatHeistSafes' },
        { item = 'bookGreatHeistSprintSneak' },
        { item = 'bookNightStalkerArchery' },
        { item = 'bookNightStalkerBlades' },
        { item = 'bookNightStalkerSilentNight' },
        { item = 'bookNightStalkerSlumberParty' },
        { item = 'bookNightStalkerStealthDamage' },
        { item = 'bookNightStalkerThiefAdrenaline' },
        { item = 'bookNightStalkerTwilightThief' },
    },
}

LootData.groups.groupSafeBooksAndMagazines = {
    items = {
        { group = 'weaponSkillMagazinesOnly', loot_prob_template = 'med', tags = 'bowSkill,spearSkill,bladeSkill,clubSkill,handgunSkill,shotgunSkill,rifleSkill,machinegunSkill,explosivesSkill,knuckleSkill,roboticsSkill' },
        { group = 'groupSafeBooks', loot_prob_template = 'medLow', tags = 'luckyProb,greatHeistProb,nightStalkerProb' },
    },
}

LootData.groups.groupGunSafeSecure = {
    count = 'all',
    items = {
        { group = 'groupWeaponsMedMedHigh', count = 1 },
        { group = 'groupWeaponsMedMedMed', force_prob = true, loot_prob_template = 'high' },
        { group = 'groupWeaponsMedMedMed', force_prob = true, loot_prob_template = 'med' },
        { group = 'groupMedAmmoHighMed', force_prob = true, loot_prob_template = 'high' },
        { group = 'groupSafeBooks', force_prob = true, loot_prob_template = 'medLow' },
        { group = 'weaponSkillMagazinesOnly', force_prob = true, loot_prob_template = 'med' },
        { group = 'groupSafeBooksAndMagazines', count = 1, buffs = 'buffPerkBookwormSuccess', requirements = { { class = 'RandomRoll', min_max = { 0, 100 }, operation = 'LTE', seed_type = 'Random', value = '@$perkBookwormChance' } } },
    },
}

LootData.groups.groupFoodPileSmall = {
    count = 'all',
    items = {
        { group = 'groupFoodSmall01', count = 1 },
        { group = 'groupDrinksSmall01', force_prob = true, loot_prob_template = 'med' },
        { group = 'groupIngredientsSmall01', force_prob = true, loot_prob_template = 'low' },
        { item = 'foodSkillMagazine', count = 1, force_prob = true, loot_prob_template = 'low' },
        { item = 'foodSkillMagazine', count = 1, buffs = 'buffPerkBookwormSuccess', requirements = { { class = 'RandomRoll', min_max = { 0, 100 }, operation = 'LTE', seed_type = 'Random', value = '@$perkBookwormChance' } } },
    },
}

LootData.groups.groupFoodPileMed = {
    count = 'all',
    items = {
        { group = 'groupFoodMed01', count = 1 },
        { group = 'groupDrinksMed01', force_prob = true, loot_prob_template = 'high' },
        { group = 'groupIngredientsMed01', force_prob = true, loot_prob_template = 'med' },
        { group = 'groupIngredientsMed02', force_prob = true, loot_prob_template = 'low' },
        { item = 'foodSkillMagazine', count = 1, force_prob = true, loot_prob_template = 'medLow' },
        { item = 'foodSkillMagazine', count = 1, buffs = 'buffPerkBookwormSuccess', requirements = { { class = 'RandomRoll', min_max = { 0, 100 }, operation = 'LTE', seed_type = 'Random', value = '@$perkBookwormChance' } } },
    },
}

LootData.groups.groupFoodPileLarge = {
    count = 'all',
    items = {
        { group = 'groupFoodLarge01', count = 1 },
        { group = 'groupDrinksLarge01', count = 1 },
        { group = 'groupFoodLarge02', force_prob = true, loot_prob_template = 'med' },
        { group = 'groupDrinksLarge02', force_prob = true, loot_prob_template = 'low' },
        { group = 'groupIngredientsLarge01', force_prob = true, loot_prob_template = 'med' },
        { group = 'groupIngredientsLarge02', force_prob = true, loot_prob_template = 'low' },
        { item = 'foodSkillMagazine', count = 1, force_prob = true, loot_prob_template = 'med' },
        { item = 'foodSkillMagazine', count = 1, buffs = 'buffPerkBookwormSuccess', requirements = { { class = 'RandomRoll', min_max = { 0, 100 }, operation = 'LTE', seed_type = 'Random', value = '@$perkBookwormChance' } } },
    },
}

LootData.groups.groupMedicalPileSmall = {
    count = 'all',
    items = {
        { group = 'groupMedicalSmall01', count = 1 },
        { group = 'groupMedicalSmall02', force_prob = true, loot_prob_template = 'med' },
        { group = 'groupMedicalSmall03', force_prob = true, loot_prob_template = 'low' },
        { item = 'medicalSkillMagazine', count = 1, force_prob = true, loot_prob_template = 'med' },
        { item = 'medicalSkillMagazine', count = 1, buffs = 'buffPerkBookwormSuccess', requirements = { { class = 'RandomRoll', min_max = { 0, 100 }, operation = 'LTE', seed_type = 'Random', value = '@$perkBookwormChance' } } },
    },
}

LootData.groups.groupMedicalPileMed = {
    count = 'all',
    items = {
        { group = 'groupMedicalMed01', count = 1 },
        { group = 'groupMedicalMed02', force_prob = true, loot_prob_template = 'high' },
        { group = 'groupMedicalMed03', force_prob = true, loot_prob_template = 'med' },
        { group = 'groupMedicalMed04', force_prob = true, loot_prob_template = 'low' },
        { item = 'medicalSkillMagazine', count = 1, force_prob = true, loot_prob_template = 'med' },
        { item = 'medicalSkillMagazine', count = 1, buffs = 'buffPerkBookwormSuccess', requirements = { { class = 'RandomRoll', min_max = { 0, 100 }, operation = 'LTE', seed_type = 'Random', value = '@$perkBookwormChance' } } },
    },
}

LootData.groups.groupLiquorSmall01 = {
    items = {
        { item = 'drinkJarEmpty', count = 1, loot_prob_template = 'high' },
        { item = 'drinkJarRiverWater', count = 1, loot_prob_template = 'med' },
        { item = 'drinkJarBoiledWater', count = 1, loot_prob_template = 'veryLow' },
        { item = 'drinkJarBeer', count = 1, loot_prob_template = 'veryLow' },
    },
}

LootData.groups.groupLiquorMed01 = {
    items = {
        { item = 'drinkJarEmpty', count = 1, loot_prob_template = 'high' },
        { item = 'drinkJarRiverWater', count = 1, loot_prob_template = 'med' },
        { item = 'drinkJarBoiledWater', count = 1, loot_prob_template = 'veryLow' },
        { item = 'drinkJarBeer', count = 1, loot_prob_template = 'veryLow' },
    },
}

LootData.groups.groupLiquorLarge01 = {
    items = {
        { item = 'drinkJarEmpty', count = 1, loot_prob_template = 'high' },
        { item = 'drinkJarRiverWater', count = 1, loot_prob_template = 'med' },
        { item = 'drinkJarBoiledWater', count = 1, loot_prob_template = 'veryLow' },
        { item = 'drinkJarBeer', count = 1, loot_prob_template = 'veryLow' },
    },
}

LootData.groups.groupLiquorBonus = {
    items = {
        { item = 'drinkJarBeer', count = 1, loot_prob_template = 'med' },
        { item = 'drinkJarGrandpasMoonshine', count = 1, loot_prob_template = 'medLow' },
        { item = 'drinkJarGrandpasAwesomeSauce', count = 1, loot_prob_template = 'medLow' },
        { item = 'drinkJarGrandpasLearningElixir', count = 1, loot_prob_template = 'medLow' },
        { item = 'drugRecog', count = 1, loot_prob_template = 'medLow' },
        { item = 'foodSkillMagazine', count = { 0, 1 }, loot_prob_template = 'low' },
        { item = 'handgunsSkillMagazine', count = { 0, 1 }, loot_prob_template = 'low' },
        { item = 'shotgunsSkillMagazine', count = { 0, 1 }, loot_prob_template = 'low' },
        { item = 'riflesSkillMagazine', count = { 0, 1 }, loot_prob_template = 'low' },
        { item = 'machineGunsSkillMagazine', count = { 0, 1 }, loot_prob_template = 'low' },
    },
}

LootData.groups.groupLiquorPileSmall = {
    count = 'all',
    items = {
        { group = 'groupLiquorSmall01', count = 1 },
        { group = 'groupLiquorBonus', count = 1, force_prob = true, loot_prob_template = 'low' },
    },
}

LootData.groups.groupLiquorPileMed = {
    count = 'all',
    items = {
        { group = 'groupLiquorMed01', count = 1 },
        { group = 'groupLiquorBonus', count = 1, force_prob = true, loot_prob_template = 'low' },
    },
}

LootData.groups.groupLiquorPileLarge = {
    count = 'all',
    items = {
        { group = 'groupLiquorLarge01', count = 1 },
        { group = 'groupLiquorBonus', count = 1, force_prob = true, loot_prob_template = 'low' },
        { item = 'foodSkillMagazine', count = 1, buffs = 'buffPerkBookwormSuccess', requirements = { { class = 'RandomRoll', min_max = { 0, 100 }, operation = 'LTE', seed_type = 'Random', value = '@$perkBookwormChance' } } },
    },
}

LootData.groups.groupMedicalPileLarge = {
    count = 'all',
    items = {
        { group = 'groupMedicalLarge01', count = { 1, 2 } },
        { group = 'groupMedicalLarge02', force_prob = true, loot_prob_template = 'high' },
        { group = 'groupMedicalLarge03', force_prob = true, loot_prob_template = 'med' },
        { item = 'medicalSkillMagazine', count = 1, force_prob = true, loot_prob_template = 'med' },
        { item = 'medicalSkillMagazine', count = 1, buffs = 'buffPerkBookwormSuccess', requirements = { { class = 'RandomRoll', min_max = { 0, 100 }, operation = 'LTE', seed_type = 'Random', value = '@$perkBookwormChance' } } },
    },
}

LootData.groups.groupChemPileSmall = {
    count = 'all',
    items = {
        { group = 'groupChem01', count = 1 },
    },
}

LootData.groups.groupChemPileMed = {
    count = 'all',
    items = {
        { group = 'groupChem01', count = 2 },
    },
}

LootData.groups.groupChemPileLarge = {
    count = 'all',
    items = {
        { group = 'groupChem01', count = 3 },
    },
}

LootData.groups.groupPopnpillsShelves = {
    count = 'all',
    items = {
        { group = 'groupMedicalCommon', count = 1 },
        { group = 'groupMedicalUncommon', force_prob = true, loot_prob_template = 'low' },
        { group = 'groupMedicalRare', force_prob = true, loot_prob_template = 'veryLow' },
    },
}

LootData.groups.groupMedicineCabinet = {
    count = 'all',
    items = {
        { group = 'groupMedicalCommon', count = 1 },
        { group = 'groupMedicalUncommon', force_prob = true, loot_prob_template = 'low' },
        { group = 'groupMedicalRare', force_prob = true, loot_prob_template = 'veryLow' },
    },
}

LootData.groups.groupSinks01 = {
    count = 1,
    items = {
        { group = 'groupScrapCommon', loot_prob_template = 'med' },
        { group = 'groupFoodTrashCommon', loot_prob_template = 'high' },
    },
}

LootData.groups.groupSinks02 = {
    count = 1,
    items = {
        { group = 'groupCookingTools', loot_prob_template = 'veryLow' },
        { group = 'groupCraftingCommon', loot_prob_template = 'low' },
    },
}

LootData.groups.groupSinks03 = {
    count = 1,
    items = {
        { group = 'groupToolsT1Wrench', loot_prob_template = 'low' },
        { item = 'resourceAcid', count = 1, loot_prob_template = 'med' },
        { item = 'meleeWpnBladeT1HuntingKnife', loot_prob_template = 'veryLow' },
    },
}

LootData.groups.groupSinksA = {
    count = 'all',
    items = {
        { group = 'groupSinks01', count = 1 },
        { group = 'groupSinks02', force_prob = true, loot_prob_template = 'medLow' },
        { group = 'groupSinks03', force_prob = true, loot_prob_template = 'veryLow' },
    },
}

LootData.groups.groupSinks = {
    count = 'all',
    items = {
        { group = 'groupSinksA', count = { 1, 2 } },
    },
}

LootData.groups.groupJunk01 = {
    count = 1,
    items = {
        { item = 'resourceYuccaFibers', count = { 1, 3 }, loot_prob_template = 'medHigh', requirements = { { class = 'SandboxOption', operation = 'EQ', option = 'HarvestingOutput', value = '0' } } },
        { item = 'resourceCropCottonPlant', count = { 1, 3 }, loot_prob_template = 'medHigh', requirements = { { class = 'SandboxOption', operation = 'EQ', option = 'CropOutput', value = '0' } } },
        { group = 'groupFoodTrashCommon', loot_prob_template = 'medLow' },
        { group = 'groupScrapCommon', loot_prob_template = 'med' },
        { group = 'groupBuildingCommon', loot_prob_template = 'med' },
        { group = 'groupCraftingCommon', loot_prob_template = 'med' },
        { group = 'seeds', loot_prob_template = 'low', tags = 'seedSkill' },
    },
}

LootData.groups.groupJunk02 = {
    count = 1,
    items = {
        { group = 'groupScrapUncommon', loot_prob_template = 'med' },
        { group = 'groupCraftingUncommon', loot_prob_template = 'med' },
        { group = 'groupBuildingUncommon', loot_prob_template = 'med' },
        { group = 'groupAmmoResourcesSmall', loot_prob_template = 'low' },
        { item = 'resourceFeather', count = { 1, 5 }, loot_prob_template = 'low' },
        { group = 'weaponParts', loot_prob_template = 'medLow' },
    },
}

LootData.groups.groupJunk03 = {
    count = 1,
    items = {
        { group = 'groupScrapRare', loot_prob_template = 'veryLow' },
        { group = 'booksAllScaled', loot_prob_template = 'veryLow' },
        { group = 'skillMagazines', count = 1, loot_prob_template = 'veryLow' },
        { group = 'groupValuablesSmall', loot_prob_template = 'low' },
        { item = 'resourceLockPick', count = { 1, 2 }, loot_prob_template = 'veryLow' },
    },
}

LootData.groups.groupJunkA = {
    count = 'all',
    items = {
        { group = 'groupJunk01', count = 1 },
        { group = 'groupJunk02', force_prob = true, loot_prob_template = 'low' },
        { group = 'groupJunk03', force_prob = true, loot_prob_template = 'veryLow' },
    },
}

LootData.groups.groupJunk = {
    count = 'all',
    items = {
        { group = 'groupJunkA', count = { 1, 2 } },
        { group = 'booksAllScaled', count = 1, buffs = 'buffPerkBookwormSuccess', requirements = { { class = 'RandomRoll', min_max = { 0, 100 }, operation = 'LTE', seed_type = 'Random', value = '@$perkBookwormChance' } } },
    },
}

LootData.groups.groupJunkNoBMats01 = {
    count = 1,
    items = {
        { group = 'groupFoodTrashCommon', loot_prob_template = 'medLow' },
        { group = 'groupScrapCommon', loot_prob_template = 'med' },
        { group = 'groupCraftingCommon', loot_prob_template = 'med' },
        { group = 'seeds', loot_prob_template = 'low' },
    },
}

LootData.groups.groupJunkNoBMats02 = {
    count = 1,
    items = {
        { group = 'groupScrapUncommon', loot_prob_template = 'med' },
        { group = 'groupCraftingUncommon', loot_prob_template = 'med' },
        { group = 'groupAmmoResourcesSmall', loot_prob_template = 'low' },
        { item = 'resourceFeather', count = { 1, 5 }, loot_prob_template = 'low' },
    },
}

LootData.groups.groupJunkNoBMats03 = {
    count = 1,
    items = {
        { group = 'groupScrapRare', loot_prob_template = 'veryLow' },
        { group = 'booksAllScaled', loot_prob_template = 'veryLow', tags = 'sniperProb,spearHunterProb,huntingProb,wastelandProb,batterUpProb,sledgeSagaProb,artOfMiningProb,barBrawlingProb,autoWeaponsProb,rangersProb,pistolPeteProb,enforcerProb,urbanProb,nightStalkerProb,techJunkieProb,greatHeistProb,luckyProb' },
        { group = 'skillMagazines', count = 1, loot_prob_template = 'veryLow', tags = 'riflesCSM,explosivesCSM,spearsCSM,salvageToolsCSM,shotgunsCSM,clubsCSM,sledgehammersCSM,harvestingToolsCSM,knucklesCSM,machineGunsCSM,bowsCSM,handgunsCSM,bladesCSM,roboticsCSM,medicalCSM,electricianCSM,trapsCSM,workstationCSM,repairToolsCSM,vehiclesCSM,armorCSM,foodCSM,seedCSM' },
        { group = 'groupValuablesSmall', loot_prob_template = 'low' },
        { item = 'resourceLockPick', count = { 1, 2 }, loot_prob_template = 'veryLow' },
    },
}

LootData.groups.groupJunkNoBMats = {
    count = 'all',
    items = {
        { group = 'groupJunkNoBMats01', count = 1 },
        { group = 'groupJunkNoBMats02', force_prob = true, loot_prob_template = 'low' },
        { group = 'groupJunkNoBMats03', force_prob = true, loot_prob_template = 'veryLow' },
        { group = 'booksAllScaled', count = 1, buffs = 'buffPerkBookwormSuccess', requirements = { { class = 'RandomRoll', min_max = { 0, 100 }, operation = 'LTE', seed_type = 'Random', value = '@$perkBookwormChance' } } },
    },
}

LootData.groups.groupGarbage = {
    count = 'all',
    items = {
        { group = 'groupJunk', count = { 1, 2 } },
    },
}

LootData.groups.groupFastFoodGarbage = {
    items = {
        { group = 'groupFoodTrashCommon', count = { 1, 2 } },
        { item = 'resourcePaper' },
    },
}

LootData.groups.groupDumpster01 = {
    items = {
        { group = 'groupJunk' },
        { group = 'groupDumpsterFood', prob = 0, tags = 'perkMasterChef2' },
        { group = 'seeds', count = { 1, 2 }, prob = 0, tags = 'perkMasterChefSeeds' },
    },
}

LootData.groups.groupDumpster = {
    count = 'all',
    items = {
        { group = 'groupJunk', count = 1 },
        { group = 'groupDumpster01', count = 1, prob = 0.5, force_prob = true },
    },
}

LootData.groups.groupDishwasherJunk = {
    items = {
        { item = 'foodRottingFlesh', count = { 1, 3 } },
        { item = 'resourceAnimalFat', count = { 1, 4 } },
        { item = 'resourceBone', count = { 1, 3 } },
        { item = 'resourceScrapIron', count = { 1, 5 } },
        { item = 'resourceScrapPolymers', count = { 1, 5 } },
        { item = 'toolCookingGrill', count = 1, loot_prob_template = 'veryLow', random_durability = false },
        { item = 'toolCookingPot', count = 1, loot_prob_template = 'veryLow', random_durability = false },
        { item = 'meleeWpnBladeT1HuntingKnife', count = 1, loot_prob_template = 'veryLow' },
    },
}

LootData.groups.groupCardboardBox01 = {
    items = {
        { group = 'groupJunk', loot_prob_template = 'high' },
        { group = 'dyes', loot_prob_template = 'low' },
        { item = 'meleeToolPaintTool', loot_prob_template = 'veryLow' },
    },
}

LootData.groups.groupCardboardBox = {
    count = 'all',
    items = {
        { group = 'groupCardboardBox01', count = { 1, 2 } },
    },
}

LootData.groups.groupWoodenChest01 = {
    items = {
        { group = 'groupJunk', loot_prob_template = 'high' },
        { group = 'dyes', loot_prob_template = 'low' },
        { item = 'meleeToolPaintTool', loot_prob_template = 'veryLow' },
    },
}

LootData.groups.groupWoodenChest = {
    count = 'all',
    items = {
        { group = 'groupWoodenChest01', count = { 1, 2 } },
    },
}

LootData.groups.groupRottenChest01 = {
    items = {
        { group = 'groupJunk', loot_prob_template = 'high' },
        { group = 'dyes', loot_prob_template = 'low' },
        { item = 'meleeToolPaintTool', loot_prob_template = 'veryLow' },
    },
}

LootData.groups.groupRottenChest02 = {
    items = {
        { item = 'oldCash', count = { 100, 500 }, loot_prob_template = 'low' },
        { item = 'casinoCoin', count = { 100, 500 }, loot_prob_template = 'veryLow' },
        { group = 'rareOres', count = { 1, 3 }, loot_prob_template = 'veryLow' },
    },
}

LootData.groups.groupRottenChest03 = {
    items = {
        { item = 'meleeToolRepairT0TazasStoneAxe', loot_prob_template = 'low' },
        { item = 'drugHerbalAntibiotics', count = { 1, 2 }, loot_prob_template = 'veryLow' },
    },
}

LootData.groups.groupRottenChest = {
    count = 'all',
    items = {
        { group = 'groupRottenChest01', count = 2 },
        { group = 'groupRottenChest02', force_prob = true, loot_prob_template = 'med' },
        { group = 'groupRottenChest03', force_prob = true, loot_prob_template = 'veryLow' },
    },
}

LootData.groups.groupOldWestChest01 = {
    items = {
        { group = 'rareOres', count = { 2, 5 } },
    },
}

LootData.groups.groupOldWestChest02 = {
    items = {
        { item = 'meleeToolRepairT0TazasStoneAxe', loot_prob_template = 'low' },
    },
}

LootData.groups.groupOldWestChest = {
    count = 'all',
    items = {
        { group = 'groupOldWestChest01', count = 1 },
        { group = 'groupOldWestChest02', force_prob = true, loot_prob_template = 'veryLow' },
    },
}

LootData.groups.groupFootlocker01 = {
    items = {
        { group = 'groupJunkNoBMats', loot_prob_template = 'high' },
    },
}

LootData.groups.groupFootlocker02 = {
    items = {
        { group = 'groupArmorParts', loot_prob_template = 'high' },
        { group = 'groupArmorScaled', loot_prob_template = 'medLow', tags = 'armorLightSkill,armorMediumSkill,armorHeavySkill' },
        { group = 'groupModAllScaled', loot_prob_template = 'low' },
        { group = 'groupTreasureMaps', loot_prob_template = 'veryLow' },
    },
}

LootData.groups.groupFootlocker = {
    count = 'all',
    items = {
        { group = 'groupFootlocker01', count = 2 },
        { group = 'groupFootlocker02', force_prob = true, loot_prob_template = 'med' },
    },
}

LootData.groups.groupFootlockerWeapons01 = {
    loot_quality_template = 'QLTemplateT0',
    items = {
        { item = 'meleeWpnBladeT0BoneKnife' },
        { item = 'meleeWpnKnucklesT0LeatherKnuckles' },
        { item = 'gunHandgunT0PipePistol' },
    },
}

LootData.groups.groupFootlockerWeapons02 = {
    loot_quality_template = 'QLTemplateT1',
    items = {
        { item = 'meleeWpnBladeT1HuntingKnife' },
        { item = 'meleeWpnKnucklesT1IronKnuckles' },
        { item = 'gunHandgunT1Pistol' },
    },
}

LootData.groups.groupMilitaryFootlocker01Books = {
    items = {
        { group = 'weaponSkillMagazinesOnly', loot_prob_template = 'medHigh' },
        { group = 'groupMilitaryBooks', loot_prob_template = 'med' },
    },
}

LootData.groups.groupMilitaryFootlocker01 = {
    items = {
        { group = 'groupAmmoSmall', loot_prob_template = 'high', tags = 'ammo9mm,ammo44Mag,ammo762mm,ammoShells' },
        { group = 'weaponSkillMagazinesOnly', loot_prob_template = 'medHigh', tags = 'bowSkill,spearSkill,bladeSkill,clubSkill,handgunSkill,shotgunSkill,rifleSkill,machinegunSkill,explosivesSkill,knuckleSkill,roboticsSkill' },
        { group = 'groupMilitaryBooks', loot_prob_template = 'med' },
        { group = 'groupAmmoMedium', loot_prob_template = 'med', tags = 'ammo9mm,ammo44Mag,ammo762mm,ammoShells' },
        { group = 'groupAmmoLarge', loot_prob_template = 'low', tags = 'ammo9mm,ammo44Mag,ammo762mm,ammoShells' },
        { group = 'groupTreasureMaps', loot_prob_template = 'veryLow' },
        { item = 'meleeToolFlashlight02', loot_prob_template = 'veryLow' },
    },
}

LootData.groups.groupMilitaryFootlocker02 = {
    items = {
        { group = 'groupFootlockerWeapons01', loot_prob_template = 'ProbT0' },
        { group = 'groupFootlockerWeapons02', loot_prob_template = 'ProbT1' },
    },
}

LootData.groups.groupMilitaryFootlocker = {
    count = 'all',
    items = {
        { group = 'groupMilitaryFootlocker01', count = 2 },
        { group = 'groupMilitaryFootlocker02', force_prob = true, loot_prob_template = 'med' },
        { group = 'groupMilitaryFootlocker01Books', count = 1, buffs = 'buffPerkBookwormSuccess', requirements = { { class = 'RandomRoll', min_max = { 0, 100 }, operation = 'LTE', seed_type = 'Random', value = '@$perkBookwormChance' } } },
    },
}

LootData.groups.groupSuperCornFootlocker = {
    count = 'all',
    items = {
        { item = 'plantedGraceCorn1', count = 5 },
        { item = 'plantedGraceCorn1Schematic', count = 1 },
        { group = 'booksAllScaled', count = 1, buffs = 'buffPerkBookwormSuccess', requirements = { { class = 'RandomRoll', min_max = { 0, 100 }, operation = 'LTE', seed_type = 'Random', value = '@$perkBookwormChance' } } },
    },
}

LootData.groups.groupCars01 = {
    items = {
        { group = 'groupJunkNoBMats', loot_prob_template = 'high' },
        { group = 'groupAutomotive', loot_prob_template = 'med' },
    },
}

LootData.groups.groupCars02 = {
    items = {
        { group = 'skillMagazines', loot_prob_template = 'low', tags = 'riflesCSM,explosivesCSM,spearsCSM,salvageToolsCSM,shotgunsCSM,clubsCSM,sledgehammersCSM,harvestingToolsCSM,knucklesCSM,machineGunsCSM,bowsCSM,handgunsCSM,bladesCSM,roboticsCSM,medicalCSM,electricianCSM,trapsCSM,workstationCSM,repairToolsCSM,vehiclesCSM,armorCSM,foodCSM,seedCSM' },
        { item = 'vehiclesSkillMagazine', loot_prob_template = 'low' },
        { group = 'groupToolsT0', loot_prob_template = 'ProbT0', tags = 'harvestingSkill' },
        { group = 'groupToolsT1', loot_prob_template = 'ProbT1', tags = 'harvestingSkill,salvagingSkill' },
        { group = 'groupWeaponsT0_Melee', loot_prob_template = 'ProbT0', tags = 'spearSkill,clubSkill,sledgeSkill,knuckleSkill,bladeSkill,roboticsSkill' },
        { group = 'groupWeaponsT1_Melee', loot_prob_template = 'ProbT1', tags = 'spearSkill,clubSkill,sledgeSkill,knuckleSkill,bladeSkill,roboticsSkill' },
    },
}

LootData.groups.groupCars03 = {
    items = {
        { group = 'skillMagazines', loot_prob_template = 'med', tags = 'riflesCSM,explosivesCSM,spearsCSM,salvageToolsCSM,shotgunsCSM,clubsCSM,sledgehammersCSM,harvestingToolsCSM,knucklesCSM,machineGunsCSM,bowsCSM,handgunsCSM,bladesCSM,roboticsCSM,medicalCSM,electricianCSM,trapsCSM,workstationCSM,repairToolsCSM,vehiclesCSM,armorCSM,foodCSM,seedCSM' },
        { group = 'groupAmmoSmall', loot_prob_template = 'low', tags = 'ammo9mm,ammo44Mag,ammo762mm,ammoShells' },
        { group = 'groupAmmoMedium', loot_prob_template = 'veryLow', tags = 'ammo9mm,ammo44Mag,ammo762mm,ammoShells' },
        { group = 'groupWeaponsT0_Ranged', loot_prob_template = 'ProbT0', tags = 'rifleSkill,shotgunSkill,handgunSkill,machinegunSkill,bowSkill,explosivesSkill' },
        { group = 'groupWeaponsT1_Ranged', loot_prob_template = 'ProbT1', tags = 'rifleSkill,shotgunSkill,handgunSkill,machinegunSkill,bowSkill,explosivesSkill,roboticsSkill' },
    },
}

LootData.groups.groupCarsA = {
    count = 'all',
    items = {
        { group = 'groupCars01', count = 2 },
        { group = 'groupCars02', force_prob = true, loot_prob_template = 'low' },
        { group = 'groupCars03', force_prob = true, loot_prob_template = 'veryLow' },
    },
}

LootData.groups.groupCars = {
    count = 'all',
    items = {
        { group = 'groupCarsA', count = 1 },
    },
}

LootData.groups.groupGarage01 = {
    items = {
        { group = 'groupAutomotive' },
    },
}

LootData.groups.groupGarage02 = {
    items = {
        { group = 'dyes', loot_prob_template = 'veryLow' },
        { item = 'resourceAcid', count = 1, loot_prob_template = 'veryLow' },
        { group = 'groupElectricalDevices', loot_prob_template = 'veryLow' },
        { item = 'vehiclesSkillMagazine', loot_prob_template = 'med' },
    },
}

LootData.groups.groupGarageA = {
    items = {
        { group = 'groupGarage01', count = 1 },
        { group = 'groupGarage02', force_prob = true, loot_prob_template = 'low' },
    },
}

LootData.groups.groupGarage = {
    count = 'all',
    items = {
        { group = 'groupGarageA', count = { 1, 2 } },
        { item = 'vehiclesSkillMagazine', count = 1, buffs = 'buffPerkBookwormSuccess', requirements = { { class = 'RandomRoll', min_max = { 0, 100 }, operation = 'LTE', seed_type = 'Random', value = '@$perkBookwormChance' } } },
    },
}

LootData.groups.groupBathtub01 = {
    items = {
        { item = 'foodRottingFlesh', count = { 3, 5 } },
        { item = 'resourceBone', count = { 5, 10 }, force_prob = true, loot_prob_template = 'low' },
        { item = 'resourceCloth', count = { 3, 5 }, force_prob = true, loot_prob_template = 'low' },
    },
}

LootData.groups.groupBathtub = {
    count = 'all',
    items = {
        { group = 'groupBathtub01', count = { 1, 2 } },
    },
}

LootData.groups.groupFileCabinet01 = {
    items = {
        { item = 'resourcePaper', count = { 4, 10 }, loot_prob_template = 'low' },
        { group = 'skillMagazines', count = 1, loot_prob_template = 'high' },
    },
}

LootData.groups.groupFileCabinet02 = {
    items = {
        { group = 'booksAllScaled', loot_prob_template = 'low', tags = 'sniperProb,spearHunterProb,huntingProb,wastelandProb,batterUpProb,sledgeSagaProb,artOfMiningProb,barBrawlingProb,autoWeaponsProb,rangersProb,pistolPeteProb,enforcerProb,urbanProb,nightStalkerProb,techJunkieProb,greatHeistProb,luckyProb' },
        { group = 'skillMagazines', loot_prob_template = 'low', tags = 'riflesCSM,explosivesCSM,spearsCSM,salvageToolsCSM,shotgunsCSM,clubsCSM,sledgehammersCSM,harvestingToolsCSM,knucklesCSM,machineGunsCSM,bowsCSM,handgunsCSM,bladesCSM,roboticsCSM,medicalCSM,electricianCSM,trapsCSM,workstationCSM,repairToolsCSM,vehiclesCSM,armorCSM,foodCSM,seedCSM' },
        { group = 'booksRareOnlyScaled', loot_prob_template = 'veryLow' },
        { item = 'plantedGraceCorn1Schematic', loot_prob_template = 'veryLow' },
    },
}

LootData.groups.groupFileCabinet = {
    count = 'all',
    items = {
        { group = 'groupFileCabinet01', count = { 1, 2 } },
        { group = 'groupFileCabinet02', force_prob = true, loot_prob_template = 'veryLow' },
        { group = 'booksAllScaled', count = 1, buffs = 'buffPerkBookwormSuccess', requirements = { { class = 'RandomRoll', min_max = { 0, 100 }, operation = 'LTE', seed_type = 'Random', value = '@$perkBookwormChance' } } },
    },
}

LootData.groups.groupPurse01 = {
    items = {
        { group = 'groupFoodCommon', loot_prob_template = 'med', tags = 'foodSkill' },
        { group = 'groupMedicalCommon', loot_prob_template = 'low', tags = 'medicalSkill' },
        { group = 'groupMedicalUncommon', loot_prob_template = 'veryLow', tags = 'medicalSkill' },
    },
}

LootData.groups.groupPurse02 = {
    items = {
        { item = 'oldCash', count = { 5, 10 }, loot_prob_template = 'high' },
        { item = 'casinoCoin', count = { 5, 10 }, loot_prob_template = 'low' },
        { item = 'resourceLockPick', count = { 1, 3 }, loot_prob_template = 'low' },
    },
}

LootData.groups.groupPurse03 = {
    items = {
        { group = 'groupWeaponsT1_Gunslinger', loot_prob_template = 'veryLow', tags = 'handgunSkill' },
        { group = 'foodCandy', loot_prob_template = 'low' },
    },
}

LootData.groups.groupPurse = {
    count = 'all',
    items = {
        { group = 'groupPurse02', count = { 1, 2 } },
        { group = 'groupPurse01', count = { 1, 2 }, force_prob = true, loot_prob_template = 'low' },
        { group = 'groupPurse03', force_prob = true, loot_prob_template = 'veryLow' },
    },
}

LootData.groups.groupMorticianDrawer01 = {
    items = {
        { group = 'groupArmorParts', loot_prob_template = 'medLow' },
        { group = 'groupBathtub', loot_prob_template = 'high' },
    },
}

LootData.groups.groupMorticianDrawer02 = {
    items = {
        { item = 'resourceGoldNugget', loot_prob_template = 'veryLow' },
    },
}

LootData.groups.groupMorticianDrawer = {
    count = 'all',
    items = {
        { group = 'groupMorticianDrawer01', count = { 1, 2 } },
        { group = 'groupMorticianDrawer02', force_prob = true, loot_prob_template = 'veryLow' },
    },
}

LootData.groups.groupPOIStorageBox01 = {
    items = {
        { group = 'groupJunk', count = 1 },
        { group = 'dyes', loot_prob_template = 'low' },
    },
}

LootData.groups.groupPOIStorageBox02 = {
    items = {
        { group = 'booksAllScaled', loot_prob_template = 'low', tags = 'sniperProb,spearHunterProb,huntingProb,wastelandProb,batterUpProb,sledgeSagaProb,artOfMiningProb,barBrawlingProb,autoWeaponsProb,rangersProb,pistolPeteProb,enforcerProb,urbanProb,nightStalkerProb,techJunkieProb,greatHeistProb,luckyProb' },
        { group = 'skillMagazines', count = 1, loot_prob_template = 'low', tags = 'riflesCSM,explosivesCSM,spearsCSM,salvageToolsCSM,shotgunsCSM,clubsCSM,sledgehammersCSM,harvestingToolsCSM,knucklesCSM,machineGunsCSM,bowsCSM,handgunsCSM,bladesCSM,roboticsCSM,medicalCSM,electricianCSM,trapsCSM,workstationCSM,repairToolsCSM,vehiclesCSM,armorCSM,foodCSM,seedCSM' },
        { item = 'resourceGoldNugget', loot_prob_template = 'veryLow' },
    },
}

LootData.groups.groupPOIStorageBox = {
    count = 'all',
    items = {
        { group = 'groupPOIStorageBox01', count = { 1, 2 } },
        { group = 'groupPOIStorageBox02', force_prob = true, loot_prob_template = 'low' },
    },
}

LootData.groups.workstations = {
    items = {
        { item = 'forge' },
        { item = 'workbench' },
        { item = 'cementMixer' },
    },
}

LootData.groups.groupWorkbenchLoot01 = {
    items = {
        { item = 'resourceWood', count = { 10, 30 } },
        { item = 'resourceScrapBrass', count = { 10, 100 } },
        { item = 'resourceCloth', count = { 2, 7 } },
        { item = 'resourceScrapPolymers', count = { 5, 20 } },
        { item = 'resourceScrapIron', count = { 10, 20 } },
    },
}

LootData.groups.groupWorkbenchLoot02 = {
    items = {
        { item = 'resourceMetalPipe', count = { 5, 10 } },
        { item = 'resourceNail', count = { 10, 20 } },
        { item = 'resourceMechanicalParts', count = { 1, 5 } },
        { item = 'resourceElectricParts', count = { 1, 3 } },
        { item = 'resourceDuctTape', count = { 1, 4 } },
        { item = 'resourceGlue', count = { 1, 5 } },
        { item = 'resourceOil', count = { 1, 6 } },
        { item = 'resourceSpring', count = { 1, 4 } },
    },
}

LootData.groups.groupWorkbenchLoot03 = {
    items = {
        { item = 'resourceSewingKit' },
        { item = 'resourceRepairKit' },
        { item = 'resourceForgedIron', count = { 5, 15 } },
        { item = 'resourceForgedSteel', count = { 5, 10 } },
    },
}

LootData.groups.groupWorkbenchLoot04 = {
    items = {
        { group = 'groupToolsTiered', tags = 'harvestingSkill' },
        { group = 'groupRareToolsTiered', tags = 'harvestingSkill' },
        { group = 'vehiclePartsTiered', tags = 'vehiclesSkill' },
        { item = 'workstationSkillMagazine', loot_prob_template = 'high' },
    },
}

LootData.groups.groupWorkbenchLoot = {
    count = 'all',
    items = {
        { group = 'groupWorkbenchLoot01', count = 1 },
        { group = 'groupWorkbenchLoot02', force_prob = true, loot_prob_template = 'medLow' },
        { group = 'groupWorkbenchLoot03', force_prob = true, loot_prob_template = 'low' },
        { group = 'groupWorkbenchLoot04', force_prob = true, loot_prob_template = 'low' },
        { item = 'workstationSkillMagazine', count = 1, buffs = 'buffPerkBookwormSuccess', requirements = { { class = 'RandomRoll', min_max = { 0, 100 }, operation = 'LTE', seed_type = 'Random', value = '@$perkBookwormChance' } } },
    },
}

LootData.groups.groupForge01 = {
    items = {
        { item = 'resourceClayLump', count = { 10, 20 } },
        { item = 'resourceRockSmall', count = { 10, 20 } },
        { item = 'resourceWood', count = { 20, 80 } },
        { item = 'resourceScrapLead', count = { 20, 60 } },
        { item = 'resourceScrapBrass', count = { 25, 75 } },
        { item = 'resourceScrapIron', count = { 50, 100 } },
        { item = 'resourceCoal', count = { 10, 20 } },
    },
}

LootData.groups.groupForge02 = {
    items = {
        { item = 'resourceNail', count = { 20, 60 } },
        { item = 'resourceMetalPipe', count = { 10, 20 } },
        { item = 'resourceForgedIron', count = { 10, 20 } },
        { item = 'resourceForgedSteel', count = { 5, 20 } },
        { item = 'resourceArrowHeadIron', count = { 10, 30 } },
        { item = 'resourceArrowHeadSteelAP', count = { 10, 20 } },
    },
}

LootData.groups.groupForge = {
    count = 'all',
    items = {
        { group = 'groupForge01', count = 1 },
        { group = 'groupForge02', force_prob = true, loot_prob_template = 'med' },
        { group = 'workstationToolsScaled', force_prob = true, loot_prob_template = 'low' },
        { item = 'workstationSkillMagazine', force_prob = true, loot_prob_template = 'high' },
        { item = 'workstationSkillMagazine', count = 1, buffs = 'buffPerkBookwormSuccess', requirements = { { class = 'RandomRoll', min_max = { 0, 100 }, operation = 'LTE', seed_type = 'Random', value = '@$perkBookwormChance' } } },
    },
}

LootData.groups.groupCementMixerLoot01 = {
    items = {
        { item = 'resourceRockSmall', count = { 40, 120 } },
        { item = 'resourceClayLump', count = { 40, 120 } },
        { item = 'resourceCrushedSand', count = { 40, 120 } },
        { item = 'resourceOilShale', count = { 20, 120 } },
    },
}

LootData.groups.groupCementMixerLoot02 = {
    items = {
        { item = 'resourceCement', count = { 40, 120 } },
        { item = 'resourceCobblestones', count = { 40, 120 } },
        { item = 'resourceConcreteMix', count = { 20, 80 } },
    },
}

LootData.groups.groupCementMixerLoot = {
    count = 'all',
    items = {
        { group = 'groupCementMixerLoot01', count = 1 },
        { group = 'groupCementMixerLoot02', force_prob = true, loot_prob_template = 'medLow' },
        { item = 'workstationSkillMagazine', force_prob = true, loot_prob_template = 'high' },
        { item = 'workstationSkillMagazine', count = 1, buffs = 'buffPerkBookwormSuccess', requirements = { { class = 'RandomRoll', min_max = { 0, 100 }, operation = 'LTE', seed_type = 'Random', value = '@$perkBookwormChance' } } },
    },
}

LootData.groups.groupChemistryStationLoot01 = {
    items = {
        { item = 'resourceWood', count = { 10, 40 } },
        { item = 'resourceGunPowder', count = { 20, 50 } },
        { item = 'resourceCropChrysanthemumPlant', count = { 5, 12 } },
        { item = 'resourceCropCottonPlant', count = { 5, 12 } },
        { item = 'resourceCropGoldenrodPlant', count = { 5, 12 } },
        { item = 'foodCornMeal', count = { 5, 20 } },
    },
}

LootData.groups.groupChemistryStationLoot02 = {
    items = {
        { item = 'resourceScrapPolymers', count = { 3, 10 } },
        { item = 'drugVitamins', count = { 1, 2 } },
        { item = 'resourceAnimalFat', count = { 4, 10 } },
        { item = 'resourceGlue', count = { 1, 5 } },
        { item = 'resourceOilShale', count = { 10, 30 } },
        { item = 'drugPainkillers', count = 1 },
        { item = 'drugAntibiotics' },
    },
}

LootData.groups.groupChemistryStationLoot03 = {
    items = {
        { item = 'toolBeaker', loot_prob_template = 'veryLow' },
        { item = 'workstationSkillMagazine', loot_prob_template = 'high' },
    },
}

LootData.groups.groupChemistryStationLoot = {
    count = 'all',
    items = {
        { group = 'groupChemistryStationLoot01', count = 1 },
        { group = 'groupChemistryStationLoot02', force_prob = true, loot_prob_template = 'med' },
        { group = 'groupChemistryStationLoot03', force_prob = true, loot_prob_template = 'low' },
        { item = 'workstationSkillMagazine', count = 1, buffs = 'buffPerkBookwormSuccess', requirements = { { class = 'RandomRoll', min_max = { 0, 100 }, operation = 'LTE', seed_type = 'Random', value = '@$perkBookwormChance' } } },
    },
}

LootData.groups.groupDewCollectorLoot01 = {
    items = {
        { item = 'resourceMetalPipe', count = { 1, 3 }, loot_prob_template = 'med' },
        { item = 'resourceScrapPolymers', count = { 3, 5 }, loot_prob_template = 'med' },
        { item = 'workstationSkillMagazine', loot_prob_template = 'high' },
    },
}

LootData.groups.groupDewCollectorLoot02 = {
    items = {
        { item = 'workstationSkillMagazine', loot_prob_template = 'med' },
        { item = 'drinkJarEmpty', count = 1, loot_prob_template = 'veryLow' },
    },
}

LootData.groups.groupDewCollectorLoot03 = {
    items = {
        { item = 'drinkJarBoiledWater', loot_prob_template = 'low' },
        { item = 'toolDewGatherer', loot_prob_template = 'veryLow' },
        { item = 'toolDewTarp', loot_prob_template = 'veryLow' },
        { item = 'toolDewFilter', loot_prob_template = 'veryLow' },
    },
}

LootData.groups.groupDewCollector = {
    count = 'all',
    items = {
        { group = 'groupDewCollectorLoot01', count = 1 },
        { group = 'groupDewCollectorLoot02', force_prob = true, loot_prob_template = 'low' },
        { group = 'groupDewCollectorLoot03', force_prob = true, loot_prob_template = 'veryLow' },
        { item = 'workstationSkillMagazine', count = 1, buffs = 'buffPerkBookwormSuccess', requirements = { { class = 'RandomRoll', min_max = { 0, 100 }, operation = 'LTE', seed_type = 'Random', value = '@$perkBookwormChance' } } },
    },
}

LootData.groups.groupBattBank = {
    count = 'all',
    items = {
        { item = 'resourceScrapLead', count = { 10, 30 } },
        { item = 'carBattery', force_prob = true, loot_prob_template = 'low' },
    },
}

LootData.groups.groupGenBank = {
    count = 'all',
    items = {
        { item = 'resourceScrapIron', count = { 10, 30 } },
        { item = 'smallEngine', force_prob = true, loot_prob_template = 'low' },
    },
}

LootData.groups.groupUtilityCart = {
    count = 'all',
    items = {
        { group = 'groupJunkNoBMats', count = { 1, 2 } },
        { item = 'resourceAcid', count = 1, force_prob = true, loot_prob_template = 'veryLow' },
    },
}

LootData.groups.groupRollingToolbox01 = {
    items = {
        { item = 'resourceCloth', count = { 1, 5 }, loot_prob_template = 'high' },
        { item = 'resourceScrapPolymers', count = { 2, 8 }, loot_prob_template = 'high' },
        { item = 'resourceNail', count = { 5, 10 }, loot_prob_template = 'high' },
        { item = 'resourceMetalPipe', count = { 1, 3 }, loot_prob_template = 'high' },
        { item = 'resourceLockPick', count = { 1, 2 }, loot_prob_template = 'med' },
        { group = 'toolParts', loot_prob_template = 'medLow', tags = 'sledgeSkill,harvestingSkill,repairingSkill,salvagingSkill' },
    },
}

LootData.groups.groupRollingToolbox02 = {
    items = {
        { item = 'resourceMechanicalParts', count = { 1, 3 }, loot_prob_template = 'high' },
        { item = 'resourceDuctTape', count = { 1, 2 }, loot_prob_template = 'med' },
        { item = 'resourceOil', count = { 1, 2 }, loot_prob_template = 'med' },
        { item = 'resourceRepairKit', count = { 1, 2 }, loot_prob_template = 'med' },
        { item = 'resourceForgedIron', count = { 1, 4 }, loot_prob_template = 'low' },
        { item = 'meleeWpnBladeT3MacheteParts', loot_prob_template = 'low' },
    },
}

LootData.groups.groupRollingToolbox03 = {
    items = {
        { item = 'meleeToolPaintTool', loot_prob_template = 'med' },
        { item = 'harvestingToolsSkillMagazine', loot_prob_template = 'medLow' },
        { item = 'repairToolsSkillMagazine', loot_prob_template = 'medLow' },
        { item = 'salvageToolsSkillMagazine', loot_prob_template = 'medLow' },
        { item = 'workstationSkillMagazine', loot_prob_template = 'medLow' },
        { item = 'roboticsSkillMagazine', loot_prob_template = 'medLow' },
        { item = 'vehiclesSkillMagazine', loot_prob_template = 'medLow' },
        { item = 'electricianSkillMagazine', loot_prob_template = 'medLow' },
        { item = 'trapsSkillMagazine', loot_prob_template = 'medLow' },
        { item = 'meleeToolWireTool', loot_prob_template = 'medLow' },
        { group = 'groupToolsT1Wrench', loot_prob_template = 'low', tags = 'salvagingSkill' },
        { group = 'groupToolsT1ClawHammer', loot_prob_template = 'veryLow', tags = 'repairingSkill' },
        { item = 'resourceForgedSteel', count = { 1, 4 }, loot_prob_template = 'veryLow' },
    },
}

LootData.groups.groupRollingToolbox = {
    count = 'all',
    items = {
        { group = 'groupRollingToolbox01', count = 1 },
        { group = 'groupRollingToolbox02', force_prob = true, loot_prob_template = 'med' },
        { group = 'groupRollingToolbox03', force_prob = true, loot_prob_template = 'medLow' },
    },
}

LootData.groups.groupToolbox = {
    count = 'all',
    items = {
        { group = 'groupRollingToolbox01', count = 1 },
        { group = 'groupRollingToolbox02', force_prob = true, loot_prob_template = 'low' },
        { group = 'groupRollingToolbox03', force_prob = true, loot_prob_template = 'low' },
    },
}

LootData.groups.groupStunBaton = {
    items = {
        { item = 'roboticsSkillMagazine', loot_prob_template = 'high' },
        { item = 'meleeWpnBatonT2StunBatonParts', loot_prob_template = 'med' },
        { item = 'meleeWpnBatonT2StunBaton', loot_prob_template = 'ProbT1' },
    },
}

LootData.groups.groupBotSchematics = {
    items = {
        { item = 'roboticsSkillMagazine', loot_prob_template = 'high' },
        { item = 'modRoboticDroneCargoModSchematic', loot_prob_template = 'low' },
        { item = 'modRoboticDroneMedicModSchematic', loot_prob_template = 'low' },
        { item = 'modRoboticDroneHeadlampModSchematic', loot_prob_template = 'low' },
        { item = 'modRoboticDroneArmorPlatingModSchematic', loot_prob_template = 'low' },
        { item = 'modRoboticDroneMoraleBoosterModSchematic', loot_prob_template = 'low' },
        { item = 'modRoboticDroneStunWeaponModSchematic', loot_prob_template = 'low' },
    },
}

LootData.groups.groupDrone = {
    items = {
        { item = 'gunBotRoboticsParts', count = { 1, 4 }, loot_prob_template = 'med' },
        { item = 'modRoboticDroneCargoMod', loot_prob_template = 'low' },
        { item = 'modRoboticDroneMedicMod', loot_prob_template = 'low' },
        { item = 'modRoboticDroneHeadlampMod', loot_prob_template = 'low' },
        { item = 'modRoboticDroneArmorPlatingMod', loot_prob_template = 'low' },
        { item = 'modRoboticDroneMoraleBoosterMod', loot_prob_template = 'low' },
        { item = 'modRoboticDroneStunWeaponMod', loot_prob_template = 'low' },
        { item = 'gunBotT3JunkDrone', loot_prob_template = 'low' },
    },
}

LootData.groups.groupRobotics = {
    items = {
        { item = 'gunBotRoboticsParts', count = { 1, 4 }, loot_prob_template = 'med' },
        { item = 'gunBotT1JunkSledge', loot_prob_template = 'veryLow' },
        { item = 'gunBotT2JunkTurret', loot_prob_template = 'veryLow' },
        { group = 'groupDrone', loot_prob_template = 'ProbT3', tags = 'roboticsSkill' },
    },
}

LootData.groups.groupMoPowerShelvesBooks = {
    items = {
        { item = 'electricianSkillMagazine', loot_prob_template = 'high' },
        { item = 'trapsSkillMagazine', loot_prob_template = 'med' },
        { item = 'roboticsSkillMagazine', loot_prob_template = 'high' },
        { group = 'groupBotSchematics', loot_prob_template = 'low', tags = 'roboticsCSM' },
    },
}

LootData.groups.groupMoPowerShelves01 = {
    items = {
        { item = 'resourceScrapPolymers', count = { 2, 4 }, loot_prob_template = 'med' },
        { item = 'resourceScrapIron', count = { 2, 10 }, loot_prob_template = 'med' },
        { item = 'resourcePaper', count = { 2, 4 }, loot_prob_template = 'med' },
        { item = 'resourceHeadlight', count = 1, loot_prob_template = 'med' },
        { item = 'resourceElectricParts', count = { 1, 2 }, loot_prob_template = 'medLow' },
        { item = 'resourceMechanicalParts', count = { 1, 2 }, loot_prob_template = 'medLow' },
        { group = 'groupElectricalDevices', loot_prob_template = 'low' },
    },
}

LootData.groups.groupMoPowerShelves = {
    count = 'all',
    items = {
        { group = 'groupMoPowerShelves01', count = { 1, 2 } },
        { group = 'groupMoPowerShelvesBooks', force_prob = true, loot_prob_template = 'med' },
        { group = 'groupMoPowerShelvesBooks', count = 1, buffs = 'buffPerkBookwormSuccess', requirements = { { class = 'RandomRoll', min_max = { 0, 100 }, operation = 'LTE', seed_type = 'Random', value = '@$perkBookwormChance' } } },
    },
}

LootData.groups.groupMoPower01 = {
    items = {
        { item = 'resourceElectricParts', count = { 1, 2 }, loot_prob_template = 'med' },
        { item = 'resourceMechanicalParts', count = { 1, 2 }, loot_prob_template = 'med' },
        { item = 'resourceHeadlight', count = { 1, 2 }, loot_prob_template = 'med' },
    },
}

LootData.groups.groupMoPower02 = {
    items = {
        { item = 'roboticsSkillMagazine', loot_prob_template = 'high' },
        { item = 'vehiclesSkillMagazine', loot_prob_template = 'med' },
        { item = 'electricianSkillMagazine', loot_prob_template = 'high' },
        { item = 'trapsSkillMagazine', loot_prob_template = 'med' },
    },
}

LootData.groups.groupMoPower03 = {
    items = {
        { item = 'carBattery', loot_prob_template = 'medLow' },
        { group = 'groupStunBaton', loot_prob_template = 'med', tags = 'roboticsSkill' },
        { group = 'groupTechJunkieBooks', loot_prob_template = 'med', tags = 'techJunkieProb' },
        { group = 'groupRobotics', loot_prob_template = 'low', tags = 'roboticsSkill' },
    },
}

LootData.groups.groupMoPower04 = {
    items = {
        { group = 'groupElectricalDevices', loot_prob_template = 'med', tags = 'electricianSkill' },
        { item = 'electricianSkillMagazine', loot_prob_template = 'high' },
        { item = 'trapsSkillMagazine', loot_prob_template = 'med' },
        { group = 'groupBotSchematics', loot_prob_template = 'low', tags = 'roboticsCSM' },
        { item = 'meleeToolWireTool', loot_prob_template = 'veryLow' },
    },
}

LootData.groups.groupMoPowerA = {
    count = 'all',
    items = {
        { group = 'groupMoPower01', count = 1 },
        { group = 'groupMoPower02', count = 1 },
        { group = 'groupMoPower03', count = 1 },
        { group = 'groupMoPower04', force_prob = true, loot_prob_template = 'med' },
    },
}

LootData.groups.groupMoPower = {
    count = 'all',
    items = {
        { group = 'groupMoPowerA', count = 1 },
        { group = 'groupMoPower02', count = 1, buffs = 'buffPerkBookwormSuccess', requirements = { { class = 'RandomRoll', min_max = { 0, 100 }, operation = 'LTE', seed_type = 'Random', value = '@$perkBookwormChance' } } },
    },
}

LootData.groups.groupAmbulance = {
    count = 'all',
    items = {
        { group = 'groupMedicalCommon', count = { 1, 2 } },
        { group = 'groupMedicalUncommon', force_prob = true, loot_prob_template = 'med' },
        { group = 'groupMedicalRare', force_prob = true, loot_prob_template = 'veryLow' },
        { item = 'medicalSkillMagazine', count = 1, force_prob = true, loot_prob_template = 'low' },
        { item = 'medicalSkillMagazine', count = 1, buffs = 'buffPerkBookwormSuccess', requirements = { { class = 'RandomRoll', min_max = { 0, 100 }, operation = 'LTE', seed_type = 'Random', value = '@$perkBookwormChance' } } },
    },
}

LootData.groups.groupFireTruck01 = {
    items = {
        { group = 'groupMedicalCommon', count = 1 },
        { group = 'groupMedicalUncommon', loot_prob_template = 'med' },
        { group = 'groupMedicalRare', loot_prob_template = 'veryLow' },
    },
}

LootData.groups.groupFireTruck02 = {
    items = {
        { item = 'bookFiremansAlmanacSpeed' },
        { item = 'bookFiremansAlmanacAxes' },
        { item = 'bookFiremansAlmanacEquipment' },
        { item = 'bookFiremansAlmanacPrevention' },
        { item = 'bookFiremansAlmanacHarvest' },
        { item = 'bookFiremansAlmanacHeat' },
        { item = 'bookFiremansAlmanacMolotov' },
    },
}

LootData.groups.groupFireTruck03 = {
    items = {
        { item = 'meleeToolSalvageT1Wrench', loot_prob_template = 'med' },
        { item = 'meleeToolAxeT1IronFireaxe', loot_prob_template = 'low' },
        { item = 'meleeToolShovelT1IronShovel', loot_prob_template = 'low' },
        { item = 'modMeleeFiremansAxeMod', loot_prob_template = 'veryLow' },
    },
}

LootData.groups.groupFireTruck = {
    count = 'all',
    items = {
        { group = 'groupFireTruck01', count = { 1, 2 } },
        { group = 'groupFireTruck02', force_prob = true, loot_prob_template = 'med' },
        { group = 'groupFireTruck03', force_prob = true, loot_prob_template = 'veryLow' },
        { group = 'groupFireTruck02', count = 1, buffs = 'buffPerkBookwormSuccess', requirements = { { class = 'RandomRoll', min_max = { 0, 100 }, operation = 'LTE', seed_type = 'Random', value = '@$perkBookwormChance' } } },
    },
}

LootData.groups.groupArmyTruck01 = {
    items = {
        { group = 'groupFoodCommon', loot_prob_template = 'medLow', tags = 'foodSkill' },
        { group = 'groupDrinksCommon', loot_prob_template = 'med', tags = 'foodSkill' },
        { group = 'groupFoodTrashUncommon', loot_prob_template = 'med' },
    },
}

LootData.groups.groupArmyTruck02 = {
    items = {
        { group = 'groupSmallAmmoMedMed', tags = 'ammo9mm,ammo44Mag,ammo762mm,ammoShells' },
        { group = 'weaponParts', loot_prob_template = 'medLow', tags = 'spearSkill,clubSkill,sledgeSkill,knuckleSkill,bladeSkill,roboticsSkill,rifleSkill,shotgunSkill,handgunSkill,machinegunSkill,bowSkill,explosivesSkill' },
    },
}

LootData.groups.groupArmyTruck03 = {
    items = {
        { group = 'groupWeaponsAllScaled', loot_prob_template = 'low', tags = 'spearSkill,clubSkill,sledgeSkill,knuckleSkill,bladeSkill,roboticsSkill,rifleSkill,shotgunSkill,handgunSkill,machinegunSkill,bowSkill,explosivesSkill' },
        { group = 'groupWeaponModsScaled', loot_prob_template = 'low' },
        { group = 'weaponParts', loot_prob_template = 'low', tags = 'spearSkill,clubSkill,sledgeSkill,knuckleSkill,bladeSkill,roboticsSkill,rifleSkill,shotgunSkill,handgunSkill,machinegunSkill,bowSkill,explosivesSkill' },
        { group = 'groupMilitaryBooks', loot_prob_template = 'low', tags = 'sniperProb,autoWeaponsProb,shotgunMessiahProb,pistolPeteProb,urbanProb' },
    },
}

LootData.groups.groupArmyTruck04 = {
    items = {
        { group = 'groupArmorScaled', loot_prob_template = 'low', tags = 'armorLightSkill,armorMediumSkill,armorHeavySkill' },
        { group = 'groupArmorModsScaled', loot_prob_template = 'low' },
    },
}

LootData.groups.groupArmyTruck = {
    count = 'all',
    items = {
        { group = 'groupArmyTruck01', count = 1 },
        { group = 'groupArmyTruck02', force_prob = true, loot_prob_template = 'medHigh' },
        { group = 'groupArmyTruck03', force_prob = true, loot_prob_template = 'low' },
        { group = 'groupArmyTruck04', force_prob = true, loot_prob_template = 'low' },
        { group = 'groupMilitaryBooks', count = 1, buffs = 'buffPerkBookwormSuccess', requirements = { { class = 'RandomRoll', min_max = { 0, 100 }, operation = 'LTE', seed_type = 'Random', value = '@$perkBookwormChance' } } },
    },
}

LootData.groups.groupFarmTruck01 = {
    items = {
        { group = 'groupFoodCommon', loot_prob_template = 'medLow', tags = 'foodSkill' },
        { group = 'groupDrinksCommon', loot_prob_template = 'med', tags = 'foodSkill' },
        { group = 'groupFoodTrashUncommon', loot_prob_template = 'medHigh', tags = 'foodSkill' },
        { group = 'seeds', loot_prob_template = 'high', tags = 'seedSkill' },
    },
}

LootData.groups.groupFarmTruck02 = {
    items = {
        { group = 'groupToolbox', loot_prob_template = 'med' },
        { item = 'vehiclesSkillMagazine', loot_prob_template = 'med' },
    },
}

LootData.groups.groupFarmTruck03 = {
    items = {
        { group = 'groupToolsTiered', loot_prob_template = 'low' },
        { group = 'toolParts', loot_prob_template = 'low' },
    },
}

LootData.groups.groupFarmTruck04 = {
    items = {
        { group = 'groupArmorModsScaled', loot_prob_template = 'low' },
    },
}

LootData.groups.groupFarmTruck = {
    count = 'all',
    items = {
        { group = 'groupFarmTruck01', count = 2 },
        { group = 'groupFarmTruck02', force_prob = true, loot_prob_template = 'medHigh' },
        { group = 'groupFarmTruck03', force_prob = true, loot_prob_template = 'low' },
        { group = 'groupFarmTruck04', force_prob = true, loot_prob_template = 'low' },
        { item = 'vehiclesSkillMagazine', count = 1, buffs = 'buffPerkBookwormSuccess', requirements = { { class = 'RandomRoll', min_max = { 0, 100 }, operation = 'LTE', seed_type = 'Random', value = '@$perkBookwormChance' } } },
    },
}

LootData.groups.groupPoliceCar01 = {
    items = {
        { group = 'groupSmallAmmoMedMed', tags = 'ammo9mm,ammo44Mag,ammo762mm,ammoShells' },
        { group = 'weaponParts', loot_prob_template = 'medLow', tags = 'spearSkill,clubSkill,sledgeSkill,knuckleSkill,bladeSkill,roboticsSkill,rifleSkill,shotgunSkill,handgunSkill,machinegunSkill,bowSkill,explosivesSkill' },
    },
}

LootData.groups.groupPoliceCar02 = {
    items = {
        { group = 'groupFoodCommon', loot_prob_template = 'medLow' },
        { group = 'groupDrinksCommon', loot_prob_template = 'med' },
        { group = 'groupFoodTrashUncommon', loot_prob_template = 'med' },
    },
}

LootData.groups.groupPoliceCar03 = {
    items = {
        { group = 'groupWeaponsAllScaled', loot_prob_template = 'low', tags = 'spearSkill,clubSkill,sledgeSkill,knuckleSkill,bladeSkill,roboticsSkill,rifleSkill,shotgunSkill,handgunSkill,machinegunSkill,bowSkill,explosivesSkill' },
        { group = 'groupWeaponModsScaled', loot_prob_template = 'low' },
        { group = 'weaponParts', loot_prob_template = 'low', tags = 'spearSkill,clubSkill,sledgeSkill,knuckleSkill,bladeSkill,roboticsSkill,rifleSkill,shotgunSkill,handgunSkill,machinegunSkill,bowSkill,explosivesSkill' },
    },
}

LootData.groups.groupPoliceCar04 = {
    items = {
        { group = 'groupArmorScaled', loot_prob_template = 'low', tags = 'armorLightSkill,armorMediumSkill,armorHeavySkill' },
        { group = 'groupArmorModsScaled', loot_prob_template = 'low' },
    },
}

LootData.groups.groupPoliceCar = {
    count = 'all',
    items = {
        { group = 'groupPoliceCar01', count = 1 },
        { group = 'groupPoliceCar02', force_prob = true, loot_prob_template = 'medHigh' },
        { group = 'groupPoliceCar03', force_prob = true, loot_prob_template = 'low' },
        { group = 'groupPoliceCar04', force_prob = true, loot_prob_template = 'low' },
    },
}

LootData.groups.groupPoliceCarBonus01 = {
    items = {
        { group = 'groupAmmoLarge' },
    },
}

LootData.groups.groupPoliceCarBonus02 = {
    items = {
        { group = 'groupWeaponsAllScaled' },
    },
}

LootData.groups.groupPoliceCarBonus03 = {
    items = {
        { group = 'groupFoodUncommon', loot_prob_template = 'medLow', tags = 'foodSkill' },
        { group = 'groupDrinksUncommon', loot_prob_template = 'med', tags = 'foodSkill' },
        { item = 'drinkJarBoiledWater', loot_prob_template = 'med' },
        { item = 'drinkJarPureMineralWater', loot_prob_template = 'med' },
        { item = 'medicalFirstAidKit', loot_prob_template = 'med' },
    },
}

LootData.groups.groupPoliceCarBonus04 = {
    items = {
        { group = 'groupWeaponModsScaled', loot_prob_template = 'med' },
        { group = 'gunPartsOnly', loot_prob_template = 'med', tags = 'rifleSkill,shotgunSkill,handgunSkill,machinegunSkill,explosivesSkill' },
    },
}

LootData.groups.groupPoliceCarBonus = {
    count = 'all',
    items = {
        { group = 'groupPoliceCarBonus01', count = 2 },
        { group = 'groupPoliceCarBonus02', count = 1 },
        { group = 'groupPoliceCarBonus03', force_prob = true, loot_prob_template = 'medHigh' },
        { group = 'groupPoliceCarBonus04', force_prob = true, loot_prob_template = 'med' },
        { group = 'groupPoliceCar04', force_prob = true, loot_prob_template = 'low' },
    },
}

LootData.groups.groupBookcase01 = {
    items = {
        { item = 'resourcePaper', count = { 1, 5 }, loot_prob_template = 'low' },
        { group = 'skillMagazines', count = { 1, 3 }, loot_prob_template = 'med', tags = 'riflesCSM,explosivesCSM,spearsCSM,salvageToolsCSM,shotgunsCSM,clubsCSM,sledgehammersCSM,harvestingToolsCSM,knucklesCSM,machineGunsCSM,bowsCSM,handgunsCSM,bladesCSM,roboticsCSM,medicalCSM,electricianCSM,trapsCSM,workstationCSM,repairToolsCSM,vehiclesCSM,armorCSM,foodCSM,seedCSM' },
        { group = 'booksAllScaled', loot_prob_template = 'high', tags = 'sniperProb,spearHunterProb,huntingProb,wastelandProb,batterUpProb,sledgeSagaProb,artOfMiningProb,barBrawlingProb,autoWeaponsProb,rangersProb,pistolPeteProb,enforcerProb,urbanProb,nightStalkerProb,techJunkieProb,greatHeistProb,luckyProb' },
    },
}

LootData.groups.groupBookcase02 = {
    items = {
        { item = 'resourcePaper', count = { 1, 5 }, loot_prob_template = 'low' },
        { group = 'skillMagazines', count = { 1, 3 }, loot_prob_template = 'med', tags = 'riflesCSM,explosivesCSM,spearsCSM,salvageToolsCSM,shotgunsCSM,clubsCSM,sledgehammersCSM,harvestingToolsCSM,knucklesCSM,machineGunsCSM,bowsCSM,handgunsCSM,bladesCSM,roboticsCSM,medicalCSM,electricianCSM,trapsCSM,workstationCSM,repairToolsCSM,vehiclesCSM,armorCSM,foodCSM,seedCSM' },
        { group = 'booksAllScaled', loot_prob_template = 'high', tags = 'sniperProb,spearHunterProb,huntingProb,wastelandProb,batterUpProb,sledgeSagaProb,artOfMiningProb,barBrawlingProb,autoWeaponsProb,rangersProb,pistolPeteProb,enforcerProb,urbanProb,nightStalkerProb,techJunkieProb,greatHeistProb,luckyProb' },
    },
}

LootData.groups.groupBookcase = {
    count = 'all',
    items = {
        { group = 'groupBookcase01', count = 1 },
        { group = 'groupBookcase02', force_prob = true, loot_prob_template = 'low' },
        { group = 'booksAllScaled', count = 1, buffs = 'buffPerkBookwormSuccess', requirements = { { class = 'RandomRoll', min_max = { 0, 100 }, operation = 'LTE', seed_type = 'Random', value = '@$perkBookwormChance' } } },
    },
}

LootData.groups.groupMailbox01 = {
    items = {
        { group = 'perkBooks', loot_prob_template = 'high', tags = 'sniperProb,spearHunterProb,huntingProb,wastelandProb,batterUpProb,sledgeSagaProb,artOfMiningProb,barBrawlingProb,autoWeaponsProb,rangersProb,pistolPeteProb,enforcerProb,urbanProb,nightStalkerProb,techJunkieProb,greatHeistProb,luckyProb' },
        { group = 'skillMagazines', count = 1, loot_prob_template = 'med', tags = 'riflesCSM,explosivesCSM,spearsCSM,salvageToolsCSM,shotgunsCSM,clubsCSM,sledgehammersCSM,harvestingToolsCSM,knucklesCSM,machineGunsCSM,bowsCSM,handgunsCSM,bladesCSM,roboticsCSM,medicalCSM,electricianCSM,trapsCSM,workstationCSM,repairToolsCSM,vehiclesCSM,armorCSM,foodCSM,seedCSM' },
        { item = 'resourcePaper', count = { 3, 6 }, loot_prob_template = 'medLow' },
    },
}

LootData.groups.groupMailbox02 = {
    items = {
        { item = 'resourcePaper', count = { 3, 6 }, loot_prob_template = 'medHigh' },
        { group = 'booksAllScaled', loot_prob_template = 'med', tags = 'sniperProb,spearHunterProb,huntingProb,wastelandProb,batterUpProb,sledgeSagaProb,artOfMiningProb,barBrawlingProb,autoWeaponsProb,rangersProb,pistolPeteProb,enforcerProb,urbanProb,nightStalkerProb,techJunkieProb,greatHeistProb,luckyProb' },
        { group = 'skillMagazines', count = 1, loot_prob_template = 'low', tags = 'riflesCSM,explosivesCSM,spearsCSM,salvageToolsCSM,shotgunsCSM,clubsCSM,sledgehammersCSM,harvestingToolsCSM,knucklesCSM,machineGunsCSM,bowsCSM,handgunsCSM,bladesCSM,roboticsCSM,medicalCSM,electricianCSM,trapsCSM,workstationCSM,repairToolsCSM,vehiclesCSM,armorCSM,foodCSM,seedCSM' },
        { item = 'plantedGraceCorn1Schematic', loot_prob_template = 'low', requirements = { { class = 'Biome', biomes = 'wasteland' } } },
    },
}

LootData.groups.groupMailbox = {
    count = 'all',
    items = {
        { group = 'groupMailbox01', count = 1 },
        { group = 'groupMailbox02', force_prob = true, loot_prob_template = 'low' },
        { group = 'booksAllScaled', count = 1, buffs = 'buffPerkBookwormSuccess', requirements = { { class = 'RandomRoll', min_max = { 0, 100 }, operation = 'LTE', seed_type = 'Random', value = '@$perkBookwormChance' } } },
    },
}

LootData.groups.groupBookPile01 = {
    items = {
        { group = 'skillMagazines', count = { 1, 2 }, loot_prob_template = 'high', tags = 'riflesCSM,explosivesCSM,spearsCSM,salvageToolsCSM,shotgunsCSM,clubsCSM,sledgehammersCSM,harvestingToolsCSM,knucklesCSM,machineGunsCSM,bowsCSM,handgunsCSM,bladesCSM,roboticsCSM,medicalCSM,electricianCSM,trapsCSM,workstationCSM,repairToolsCSM,vehiclesCSM,armorCSM,foodCSM,seedCSM' },
        { group = 'booksAllScaled', loot_prob_template = 'medLow', tags = 'sniperProb,spearHunterProb,huntingProb,wastelandProb,batterUpProb,sledgeSagaProb,artOfMiningProb,barBrawlingProb,autoWeaponsProb,rangersProb,pistolPeteProb,enforcerProb,urbanProb,nightStalkerProb,techJunkieProb,greatHeistProb,luckyProb' },
    },
}

LootData.groups.groupBookPile = {
    count = 'all',
    items = {
        { group = 'groupBookPile01', count = 1 },
        { group = 'groupBookPile01', count = 1, buffs = 'buffPerkBookwormSuccess', requirements = { { class = 'RandomRoll', min_max = { 0, 100 }, operation = 'LTE', seed_type = 'Random', value = '@$perkBookwormChance' } } },
    },
}

LootData.groups.groupSingleBooks01 = {
    items = {
        { group = 'skillMagazines', loot_prob_template = 'high', tags = 'riflesCSM,explosivesCSM,spearsCSM,salvageToolsCSM,shotgunsCSM,clubsCSM,sledgehammersCSM,harvestingToolsCSM,knucklesCSM,machineGunsCSM,bowsCSM,handgunsCSM,bladesCSM,roboticsCSM,medicalCSM,electricianCSM,trapsCSM,workstationCSM,repairToolsCSM,vehiclesCSM,armorCSM,foodCSM,seedCSM' },
        { group = 'booksAllScaled', loot_prob_template = 'medLow', tags = 'sniperProb,spearHunterProb,huntingProb,wastelandProb,batterUpProb,sledgeSagaProb,artOfMiningProb,barBrawlingProb,autoWeaponsProb,rangersProb,pistolPeteProb,enforcerProb,urbanProb,nightStalkerProb,techJunkieProb,greatHeistProb,luckyProb' },
    },
}

LootData.groups.groupSingleBooks = {
    count = 'all',
    items = {
        { group = 'groupSingleBooks01', count = 1 },
    },
}

LootData.groups.groupCrackabookShelves01 = {
    items = {
        { item = 'resourcePaper', count = { 1, 5 }, loot_prob_template = 'low' },
        { group = 'skillMagazines', count = 1, loot_prob_template = 'high', tags = 'riflesCSM,explosivesCSM,spearsCSM,salvageToolsCSM,shotgunsCSM,clubsCSM,sledgehammersCSM,harvestingToolsCSM,knucklesCSM,machineGunsCSM,bowsCSM,handgunsCSM,bladesCSM,roboticsCSM,medicalCSM,electricianCSM,trapsCSM,workstationCSM,repairToolsCSM,vehiclesCSM,armorCSM,foodCSM,seedCSM' },
        { group = 'booksAllScaled', loot_prob_template = 'medLow', tags = 'sniperProb,spearHunterProb,huntingProb,wastelandProb,batterUpProb,sledgeSagaProb,artOfMiningProb,barBrawlingProb,autoWeaponsProb,rangersProb,pistolPeteProb,enforcerProb,urbanProb,nightStalkerProb,techJunkieProb,greatHeistProb,luckyProb' },
    },
}

LootData.groups.groupCrackabookShelves02 = {
    items = {
        { group = 'booksAllScaled' },
    },
}

LootData.groups.groupCrackabookShelves = {
    count = 'all',
    items = {
        { group = 'groupCrackabookShelves01', count = 1 },
        { group = 'groupCrackabookShelves02', force_prob = true, loot_prob_template = 'veryLow' },
        { group = 'booksAllScaled', count = 1, buffs = 'buffPerkBookwormSuccess', requirements = { { class = 'RandomRoll', min_max = { 0, 100 }, operation = 'LTE', seed_type = 'Random', value = '@$perkBookwormChance' } } },
    },
}

LootData.groups.groupCrackabookCrate01 = {
    count = 'all',
    items = {
        { group = 'skillMagazines', count = 1 },
        { group = 'booksAllScaled' },
    },
}

LootData.groups.groupCrackabookCrate02 = {
    items = {
        { group = 'booksAllScaled', tags = 'sniperProb,spearHunterProb,huntingProb,wastelandProb,batterUpProb,sledgeSagaProb,artOfMiningProb,barBrawlingProb,autoWeaponsProb,rangersProb,pistolPeteProb,enforcerProb,urbanProb,nightStalkerProb,techJunkieProb,greatHeistProb,luckyProb' },
        { group = 'skillMagazines', count = 1, tags = 'riflesCSM,explosivesCSM,spearsCSM,salvageToolsCSM,shotgunsCSM,clubsCSM,sledgehammersCSM,harvestingToolsCSM,knucklesCSM,machineGunsCSM,bowsCSM,handgunsCSM,bladesCSM,roboticsCSM,medicalCSM,electricianCSM,trapsCSM,workstationCSM,repairToolsCSM,vehiclesCSM,armorCSM,foodCSM,seedCSM' },
    },
}

LootData.groups.groupCrackabookCrate03 = {
    items = {
        { group = 'booksAllScaled', tags = 'sniperProb,spearHunterProb,huntingProb,wastelandProb,batterUpProb,sledgeSagaProb,artOfMiningProb,barBrawlingProb,autoWeaponsProb,rangersProb,pistolPeteProb,enforcerProb,urbanProb,nightStalkerProb,techJunkieProb,greatHeistProb,luckyProb' },
        { group = 'skillMagazines', count = 1, tags = 'riflesCSM,explosivesCSM,spearsCSM,salvageToolsCSM,shotgunsCSM,clubsCSM,sledgehammersCSM,harvestingToolsCSM,knucklesCSM,machineGunsCSM,bowsCSM,handgunsCSM,bladesCSM,roboticsCSM,medicalCSM,electricianCSM,trapsCSM,workstationCSM,repairToolsCSM,vehiclesCSM,armorCSM,foodCSM,seedCSM' },
    },
}

LootData.groups.groupCrackabookCrate = {
    count = 'all',
    items = {
        { group = 'groupCrackabookCrate01', count = 1 },
        { group = 'groupCrackabookCrate02', force_prob = true, loot_prob_template = 'med' },
        { group = 'groupCrackabookCrate03', force_prob = true, loot_prob_template = 'veryLow' },
        { group = 'booksAllScaled', count = 1, buffs = 'buffPerkBookwormSuccess', requirements = { { class = 'RandomRoll', min_max = { 0, 100 }, operation = 'LTE', seed_type = 'Random', value = '@$perkBookwormChance' } } },
    },
}

LootData.groups.groupBackpacksBooks = {
    items = {
        { group = 'skillMagazines', loot_prob_template = 'medLow', tags = 'riflesCSM,explosivesCSM,spearsCSM,salvageToolsCSM,shotgunsCSM,clubsCSM,sledgehammersCSM,harvestingToolsCSM,knucklesCSM,machineGunsCSM,bowsCSM,handgunsCSM,bladesCSM,roboticsCSM,medicalCSM,electricianCSM,trapsCSM,workstationCSM,repairToolsCSM,vehiclesCSM,armorCSM,foodCSM,seedCSM' },
        { group = 'perkBooks', loot_prob_template = 'low', tags = 'sniperProb,spearHunterProb,huntingProb,wastelandProb,batterUpProb,sledgeSagaProb,artOfMiningProb,barBrawlingProb,autoWeaponsProb,rangersProb,pistolPeteProb,enforcerProb,urbanProb,nightStalkerProb,techJunkieProb,greatHeistProb,luckyProb' },
    },
}

LootData.groups.groupBackpacks01 = {
    items = {
        { group = 'groupArmorParts', tags = 'armorLightSkill,armorMediumSkill,armorHeavySkill' },
        { group = 'groupCupboard' },
        { group = 'survivalMedical', tags = 'medicalSkill' },
        { group = 'skillMagazines', loot_prob_template = 'medLow', tags = 'riflesCSM,explosivesCSM,spearsCSM,salvageToolsCSM,shotgunsCSM,clubsCSM,sledgehammersCSM,harvestingToolsCSM,knucklesCSM,machineGunsCSM,bowsCSM,handgunsCSM,bladesCSM,roboticsCSM,medicalCSM,electricianCSM,trapsCSM,workstationCSM,repairToolsCSM,vehiclesCSM,armorCSM,foodCSM,seedCSM' },
        { item = 'resourceGlue', count = { 1, 2 }, loot_prob_template = 'low' },
        { item = 'drinkJarEmpty', loot_prob_template = 'veryLow' },
    },
}

LootData.groups.groupBackpacks02 = {
    items = {
        { group = 'groupWeaponsT0_All', loot_prob_template = 'ProbT0', tags = 'spearSkill,clubSkill,sledgeSkill,knuckleSkill,bladeSkill,roboticsSkill,rifleSkill,shotgunSkill,handgunSkill,machinegunSkill,bowSkill' },
        { group = 'groupArmorScaled', tags = 'armorLightSkill,armorMediumSkill,armorHeavySkill' },
        { group = 'weaponParts', loot_prob_template = 'medHigh', tags = 'spearSkill,clubSkill,sledgeSkill,knuckleSkill,bladeSkill,roboticsSkill,rifleSkill,shotgunSkill,handgunSkill,machinegunSkill,bowSkill,explosivesSkill' },
        { group = 'groupWeaponModsScaled', loot_prob_template = 'medLow' },
        { group = 'groupWeaponsAllScaled', loot_prob_template = 'medLow', tags = 'spearSkill,clubSkill,sledgeSkill,knuckleSkill,bladeSkill,roboticsSkill,rifleSkill,shotgunSkill,handgunSkill,machinegunSkill,bowSkill,explosivesSkill' },
        { group = 'perkBooks', loot_prob_template = 'low', tags = 'sniperProb,spearHunterProb,huntingProb,wastelandProb,batterUpProb,sledgeSagaProb,artOfMiningProb,barBrawlingProb,autoWeaponsProb,rangersProb,pistolPeteProb,enforcerProb,urbanProb,nightStalkerProb,techJunkieProb,greatHeistProb,luckyProb' },
        { item = 'resourceRepairKit', count = { 1, 2 }, loot_prob_template = 'low' },
        { item = 'meleeToolFlashlight02', loot_prob_template = 'low' },
        { group = 'foodCandy', loot_prob_template = 'low' },
    },
}

LootData.groups.groupBackpacks = {
    count = 'all',
    items = {
        { group = 'groupBackpacks01', count = 1 },
        { group = 'groupBackpacks02', force_prob = true, loot_prob_template = 'medLow' },
        { group = 'groupBackpacksBooks', count = 1, buffs = 'buffPerkBookwormSuccess', requirements = { { class = 'RandomRoll', min_max = { 0, 100 }, operation = 'LTE', seed_type = 'Random', value = '@$perkBookwormChance' } } },
    },
}

LootData.groups.groupCampingTents01 = {
    items = {
        { group = 'groupArmorParts', tags = 'armorLightSkill,armorMediumSkill,armorHeavySkill' },
        { group = 'groupCupboard' },
        { group = 'survivalMedical', tags = 'medicalSkill' },
        { group = 'skillMagazines', loot_prob_template = 'medLow', tags = 'riflesCSM,explosivesCSM,spearsCSM,salvageToolsCSM,shotgunsCSM,clubsCSM,sledgehammersCSM,harvestingToolsCSM,knucklesCSM,machineGunsCSM,bowsCSM,handgunsCSM,bladesCSM,roboticsCSM,medicalCSM,electricianCSM,trapsCSM,workstationCSM,repairToolsCSM,vehiclesCSM,armorCSM,foodCSM,seedCSM' },
        { item = 'drinkJarEmpty', loot_prob_template = 'veryLow' },
    },
}

LootData.groups.groupCampingTents02 = {
    items = {
        { group = 'groupWeaponsT0_All', loot_prob_template = 'ProbT0', tags = 'spearSkill,clubSkill,sledgeSkill,knuckleSkill,bladeSkill,roboticsSkill,rifleSkill,shotgunSkill,handgunSkill,machinegunSkill,bowSkill' },
        { group = 'groupArmorScaled', tags = 'armorLightSkill,armorMediumSkill,armorHeavySkill' },
        { group = 'perkBooks', loot_prob_template = 'low', tags = 'sniperProb,spearHunterProb,huntingProb,wastelandProb,batterUpProb,sledgeSagaProb,artOfMiningProb,barBrawlingProb,autoWeaponsProb,rangersProb,pistolPeteProb,enforcerProb,urbanProb,nightStalkerProb,techJunkieProb,greatHeistProb,luckyProb' },
        { item = 'meleeToolFlashlight02', loot_prob_template = 'low' },
        { item = 'lanternDecorLightBlockVariantHelper', loot_prob_template = 'low' },
        { item = 'toolCookingPot', loot_prob_template = 'veryLow', random_durability = false },
        { item = 'toolCookingGrill', loot_prob_template = 'veryLow', random_durability = false },
    },
}

LootData.groups.groupCampingTents = {
    count = 'all',
    items = {
        { group = 'groupCampingTents01', count = 1 },
        { group = 'groupCampingTents02', force_prob = true, loot_prob_template = 'low' },
        { group = 'groupBackpacksBooks', count = 1, buffs = 'buffPerkBookwormSuccess', requirements = { { class = 'RandomRoll', min_max = { 0, 100 }, operation = 'LTE', seed_type = 'Random', value = '@$perkBookwormChance' } } },
    },
}

LootData.groups.groupPassNGasMagazines = {
    abundance_type = 'Magazines',
    items = {
        { item = 'harvestingToolsSkillMagazine', loot_prob_template = 'medHigh' },
        { item = 'repairToolsSkillMagazine', loot_prob_template = 'medHigh' },
        { item = 'salvageToolsSkillMagazine', loot_prob_template = 'medHigh' },
        { item = 'vehiclesSkillMagazine', loot_prob_template = 'high' },
    },
}

LootData.groups.groupPassNGas01 = {
    items = {
        { item = 'resourceRepairKit', count = { 2, 5 }, loot_prob_template = 'medLow' },
        { group = 'groupToolsTiered', loot_prob_template = 'med', tags = 'harvestingSkill' },
        { item = 'harvestingToolsSkillMagazine', loot_prob_template = 'medHigh' },
        { item = 'repairToolsSkillMagazine', loot_prob_template = 'medHigh' },
        { item = 'salvageToolsSkillMagazine', loot_prob_template = 'medHigh' },
        { item = 'vehiclesSkillMagazine', loot_prob_template = 'high' },
    },
}

LootData.groups.groupPassNGas02 = {
    items = {
        { item = 'resourceOil', count = { 1, 5 }, loot_prob_template = 'med' },
        { item = 'resourceOilShale', count = { 20, 120 }, loot_prob_template = 'med' },
        { item = 'ammoGasCan', count = { 10, 50 }, loot_prob_template = 'med' },
    },
}

LootData.groups.groupPassNGas03 = {
    items = {
        { group = 'vehiclePartsTiered', loot_prob_template = 'medLow', tags = 'vehiclesSkill' },
        { group = 'vehicleModSchematics', loot_prob_template = 'medLow' },
        { group = 'groupRareToolsTiered', loot_prob_template = 'veryLow', tags = 'harvestingSkill' },
        { item = 'harvestingToolsSkillMagazine', loot_prob_template = 'high' },
        { item = 'repairToolsSkillMagazine', loot_prob_template = 'high' },
        { item = 'salvageToolsSkillMagazine', loot_prob_template = 'high' },
    },
}

LootData.groups.groupPassNGas = {
    count = 'all',
    items = {
        { group = 'groupPassNGas01', count = 1 },
        { group = 'groupPassNGas02', count = 1 },
        { group = 'groupPassNGas03', force_prob = true, loot_prob_template = 'med' },
        { item = 'vehicleWheels', count = 1, force_prob = true, loot_prob_template = 'low' },
        { group = 'groupPassNGasMagazines', count = 1, buffs = 'buffPerkBookwormSuccess', requirements = { { class = 'RandomRoll', min_max = { 0, 100 }, operation = 'LTE', seed_type = 'Random', value = '@$perkBookwormChance' } } },
    },
}

LootData.groups.groupToilet01 = {
    items = {
        { item = 'resourcePaper', count = { 1, 3 }, loot_prob_template = 'high' },
        { item = 'resourceCloth', count = { 1, 3 }, loot_prob_template = 'high' },
        { item = 'resourceClayLump', count = { 1, 3 }, loot_prob_template = 'med' },
        { item = 'resourceBone', count = { 1, 3 }, loot_prob_template = 'med' },
        { item = 'foodRottingFlesh', count = { 1, 3 }, loot_prob_template = 'med' },
        { item = 'drinkJarEmpty', count = 1, loot_prob_template = 'med' },
        { item = 'drinkJarRiverWater', count = 1, loot_prob_template = 'low' },
    },
}

LootData.groups.groupToilet02 = {
    items = {
        { item = 'resourceScrapIron', count = { 3, 5 }, loot_prob_template = 'med' },
        { item = 'resourceMetalPipe', count = { 1, 3 }, loot_prob_template = 'med' },
        { item = 'resourceMechanicalParts', count = 1, loot_prob_template = 'med' },
        { item = 'resourceSpring', count = 1, loot_prob_template = 'med' },
        { item = 'drugPainkillers', count = 1, loot_prob_template = 'veryLow' },
        { item = 'medicalBandage', count = 1, loot_prob_template = 'veryLow' },
        { item = 'medicalFirstAidBandage', count = 1, loot_prob_template = 'veryLow' },
        { item = 'drugVitamins', count = 1, loot_prob_template = 'veryLow' },
        { item = 'drugSteroids', count = 1, loot_prob_template = 'veryLow' },
    },
}

LootData.groups.groupToilet03 = {
    items = {
        { item = 'plantedCorn1', count = 1, loot_prob_template = 'med' },
        { item = 'casinoCoin', count = { 5, 10 }, loot_prob_template = 'med' },
        { item = 'ammo9mmBulletBall', count = { 3, 5 }, loot_prob_template = 'med' },
        { item = 'ammo762mmBulletBall', count = { 3, 5 }, loot_prob_template = 'med' },
        { item = 'ammoShotgunShell', count = { 3, 5 }, loot_prob_template = 'med' },
        { item = 'ammo44MagnumBulletBall', count = { 3, 5 }, loot_prob_template = 'med' },
        { item = 'drinkJarBeer', count = 1, loot_prob_template = 'low' },
        { item = 'drinkCanMegaCrush', count = 1, loot_prob_template = 'low' },
        { item = 'gunHandgunT1Pistol', loot_prob_template = 'veryLow' },
        { item = 'meleeWpnBladeT1HuntingKnife', loot_prob_template = 'veryLow' },
        { item = 'plantedGraceCorn1', count = 1, loot_prob_template = 'veryLow' },
    },
}

LootData.groups.groupToilet = {
    count = 'all',
    items = {
        { group = 'groupToilet01', count = 1 },
        { group = 'groupToilet02', force_prob = true, loot_prob_template = 'medLow' },
        { group = 'groupToilet03', force_prob = true, loot_prob_template = 'low' },
    },
}

LootData.groups.groupSavageCountryMagazines = {
    abundance_type = 'Magazines',
    items = {
        { item = 'armorSkillMagazine' },
        { item = 'backpackSkillMagazine' },
        { item = 'bowsSkillMagazine' },
        { item = 'spearsSkillMagazine' },
        { item = 'bladesSkillMagazine' },
        { item = 'clubsSkillMagazine' },
    },
}

LootData.groups.groupSavageCountryBooks = {
    abundance_type = 'Books',
    items = {
        { item = 'bookRangersArrowRecovery' },
        { item = 'bookRangersCripplingShot' },
        { item = 'bookRangersKnockdown' },
        { item = 'bookRangersFlamingArrows' },
        { item = 'bookRangersAPAmmo' },
        { item = 'bookRangersExplodingBolts' },
        { item = 'bookRangersForestGuide' },
        { item = 'bookSpearHunter1Damage' },
        { item = 'bookSpearHunter2Maintenance' },
        { item = 'bookSpearHunter3Bleed' },
        { item = 'bookSpearHunter4KillMove' },
        { item = 'bookSpearHunter5RapidStrike' },
        { item = 'bookSpearHunter6PenetratingShaft' },
        { item = 'bookSpearHunter7QuickStrike' },
        { item = 'bookHuntingJournalBears' },
        { item = 'bookHuntingJournalCoyotes' },
        { item = 'bookHuntingJournalDeer' },
        { item = 'bookHuntingJournalMountainLions' },
        { item = 'bookHuntingJournalVultures' },
        { item = 'bookHuntingJournalWolves' },
        { item = 'bookHuntingJournalSelfDefense' },
        { item = 'bookBatterUpFoulBalls' },
        { item = 'bookBatterUpBigHits' },
        { item = 'bookBatterUpStealingBases' },
        { item = 'bookBatterUpKnockdown' },
        { item = 'bookBatterUpSlowPitch' },
        { item = 'bookBatterUpMaintenance' },
        { item = 'bookBatterUpMetalChain' },
    },
}

LootData.groups.groupHuntingRanged = {
    items = {
        { item = 'gunBowT0PrimitiveBow', loot_prob_template = 'ProbT0' },
        { item = 'gunBowT1WoodenBow', loot_prob_template = 'ProbT1' },
        { item = 'gunBowT3CompoundBow', loot_prob_template = 'ProbT3' },
        { item = 'gunBowT1IronCrossbow', loot_prob_template = 'ProbT0' },
        { item = 'gunBowT3CompoundCrossbow', loot_prob_template = 'ProbT3' },
        { item = 'gunRifleT1HuntingRifle', loot_prob_template = 'ProbT1' },
    },
}

LootData.groups.groupSavageCountryCrate01 = {
    items = {
        { item = 'armorSkillMagazine', loot_prob_template = 'high' },
        { item = 'backpackSkillMagazine', loot_prob_template = 'high' },
        { item = 'bowsSkillMagazine', loot_prob_template = 'high' },
        { item = 'spearsSkillMagazine', loot_prob_template = 'high' },
        { item = 'bladesSkillMagazine', loot_prob_template = 'high' },
        { item = 'clubsSkillMagazine', loot_prob_template = 'high' },
        { group = 'groupArmorScaled', loot_prob_template = 'low', tags = 'armorLightSkill,armorMediumSkill,armorHeavySkill' },
        { group = 'groupArmorModsScaled', loot_prob_template = 'medLow' },
        { group = 'groupArmorParts', loot_prob_template = 'low', tags = 'armorLightSkill,armorMediumSkill,armorHeavySkill' },
        { item = 'gunBowT1WoodenBowParts', count = { 1, 4 }, loot_prob_template = 'medLow' },
    },
}

LootData.groups.groupSavageCountryCrate02 = {
    items = {
        { item = 'resourceCloth', count = { 3, 5 }, loot_prob_template = 'high' },
        { group = 'groupSavageCountryBooks', loot_prob_template = 'medLow', tags = 'rangersProb,spearHunterProb,huntingProb,batterUpProb' },
        { group = 'groupSavageCountryMagazines', loot_prob_template = 'medLow', tags = 'armorLightSkill,armorMediumSkill,armorHeavySkill,bowSkill,spearSkill,bladeSkill,clubSkill' },
        { group = 'groupPlayerBackpacks', loot_prob_template = 'med', tags = 'armorLightSkill,armorMediumSkill,armorHeavySkill' },
        { group = 'groupMedicalCommon', loot_prob_template = 'med', tags = 'medicalSkill' },
        { item = 'resourceSewingKit', count = { 1, 2 }, loot_prob_template = 'low' },
    },
}

LootData.groups.groupSavageCountryCrate03 = {
    items = {
        { group = 'groupWeaponsMeleeScaled', loot_prob_template = 'med', tags = 'spearSkill,clubSkill,sledgeSkill,knuckleSkill,bladeSkill,roboticsSkill' },
        { group = 'groupHuntingRanged', loot_prob_template = 'high', tags = 'bowSkill,rifleSkill' },
        { group = 'groupAmmoLarge', loot_prob_template = 'med', tags = 'ammo9mm,ammo44Mag,ammo762mm,ammoShells' },
    },
}

LootData.groups.groupSavageCountryCrate = {
    count = 'all',
    items = {
        { group = 'groupSavageCountryCrate01', count = 1 },
        { group = 'groupSavageCountryCrate02', force_prob = true, loot_prob_template = 'med' },
        { group = 'groupSavageCountryCrate03', force_prob = true, loot_prob_template = 'low' },
        { group = 'groupSavageCountryBooks', count = 1, buffs = 'buffPerkBookwormSuccess', requirements = { { class = 'RandomRoll', min_max = { 0, 100 }, operation = 'LTE', seed_type = 'Random', value = '@$perkBookwormChance' } } },
    },
}

LootData.groups.groupZpackReg01 = {
    items = {
        { group = 'groupScrapUncommon', loot_prob_template = 'high' },
        { item = 'resourceCobblestones', count = { 10, 50 }, loot_prob_template = 'high' },
        { item = 'resourceGlue', count = { 1, 2 }, loot_prob_template = 'high' },
        { group = 'groupMedicalUncommon', loot_prob_template = 'high', tags = 'medicalSkill' },
        { group = 'groupDrinksUncommon', loot_prob_template = 'high', tags = 'foodSkill' },
        { group = 'groupFoodUncommon', loot_prob_template = 'high', tags = 'foodSkill' },
        { item = 'resourceDuctTape', count = { 1, 2 }, loot_prob_template = 'med' },
        { item = 'resourceMechanicalParts', count = { 1, 2 }, loot_prob_template = 'veryLow' },
        { item = 'resourceAcid', count = 1, loot_prob_template = 'veryLow' },
    },
}

LootData.groups.groupZpackReg02 = {
    items = {
        { group = 'skillMagazines', loot_prob_template = 'medHigh', tags = 'riflesCSM,explosivesCSM,spearsCSM,salvageToolsCSM,shotgunsCSM,clubsCSM,sledgehammersCSM,harvestingToolsCSM,knucklesCSM,machineGunsCSM,bowsCSM,handgunsCSM,bladesCSM,roboticsCSM,medicalCSM,electricianCSM,trapsCSM,workstationCSM,repairToolsCSM,vehiclesCSM,armorCSM,foodCSM,seedCSM' },
        { group = 'booksAllScaled', loot_prob_template = 'medHigh', tags = 'sniperProb,spearHunterProb,huntingProb,wastelandProb,batterUpProb,sledgeSagaProb,artOfMiningProb,barBrawlingProb,autoWeaponsProb,rangersProb,pistolPeteProb,enforcerProb,urbanProb,nightStalkerProb,techJunkieProb,greatHeistProb,luckyProb' },
        { group = 'groupChallengeRewardSkillMagazinesAll', loot_prob_template = 'high' },
    },
}

LootData.groups.groupZpackReg03 = {
    items = {
        { group = 'groupArmorParts', loot_prob_template = 'med', tags = 'armorLightSkill,armorMediumSkill,armorHeavySkill' },
        { group = 'groupCraftingRare', loot_prob_template = 'med' },
        { group = 'groupArmorPartsChests', loot_prob_template = 'low', tags = 'armorLightSkill,armorMediumSkill,armorHeavySkill' },
        { group = 'groupArmorScaled', loot_prob_template = 'medHigh', tags = 'armorLightSkill,armorMediumSkill,armorHeavySkill' },
        { group = 'groupToolsTiered', loot_prob_template = 'medHigh', tags = 'harvestingSkill,salvagingSkill' },
    },
}

LootData.groups.groupZpackReg04 = {
    items = {
        { group = 'groupRareToolsTiered', loot_prob_template = 'high', tags = 'harvestingSkill,salvagingSkill' },
        { group = 'groupWeaponsAllScaled', loot_prob_template = 'high', tags = 'spearSkill,clubSkill,sledgeSkill,knuckleSkill,bladeSkill,roboticsSkill,rifleSkill,shotgunSkill,handgunSkill,machinegunSkill,bowSkill,explosivesSkill' },
        { group = 'groupModAllScaled', loot_prob_template = 'med', tags = 'armorLightSkill,armorMediumSkill,armorHeavySkill' },
        { item = 'casinoCoin', count = { 200, 400 }, loot_prob_template = 'med' },
        { item = 'oldCash', count = { 200, 400 }, loot_prob_template = 'med' },
        { group = 'groupMedicalRare', loot_prob_template = 'medHigh', tags = 'medicalSkill' },
        { group = 'groupTreasureMaps', loot_prob_template = 'low' },
        { item = 'modArmorNightVision', loot_prob_template = 'veryLow' },
        { item = 'modArmorHelmetLight', loot_prob_template = 'veryLow' },
    },
}

LootData.groups.groupZpackReg = {
    count = 'all',
    items = {
        { group = 'groupAmmoLarge', count = 1 },
        { group = 'groupZpackReg01', count = 1 },
        { group = 'groupZpackReg02', count = 1 },
        { group = 'groupZpackReg03', force_prob = true, loot_prob_template = 'med' },
        { group = 'groupZpackReg04', force_prob = true, loot_prob_template = 'low' },
        { group = 'booksAllScaled', count = 1, buffs = 'buffPerkBookwormSuccess', requirements = { { class = 'RandomRoll', min_max = { 0, 100 }, operation = 'LTE', seed_type = 'Random', value = '@$perkBookwormChance' } } },
    },
}

LootData.groups.groupZpackNurseA = {
    count = 1,
    items = {
        { item = 'medicalBandage', loot_prob_template = 'medHigh' },
        { item = 'resourceSewingKit', loot_prob_template = 'medHigh' },
        { item = 'medicalAloeCream', loot_prob_template = 'medHigh' },
        { item = 'medicalBloodBag', loot_prob_template = 'med' },
        { item = 'resourceGlue', count = { 1, 2 }, loot_prob_template = 'med' },
        { item = 'casinoCoin', count = { 25, 100 }, loot_prob_template = 'med' },
        { item = 'oldCash', count = { 25, 100 }, loot_prob_template = 'med' },
        { group = 'groupDrinksUncommon', loot_prob_template = 'med', tags = 'foodSkill' },
        { group = 'groupFoodUncommon', loot_prob_template = 'med', tags = 'foodSkill' },
        { item = 'medicalSplint', loot_prob_template = 'low' },
    },
}

LootData.groups.groupZpackNurseB = {
    count = 1,
    items = {
        { item = 'drugVitamins', loot_prob_template = 'high' },
        { item = 'drugPainkillers', loot_prob_template = 'high' },
        { item = 'drugSteroids', loot_prob_template = 'medHigh' },
        { item = 'medicalFirstAidBandage', loot_prob_template = 'med' },
        { item = 'medicalPlasterCast', loot_prob_template = 'low' },
        { item = 'foodHoney', loot_prob_template = 'low' },
        { item = 'drugHerbalAntibiotics', loot_prob_template = 'veryLow' },
    },
}

LootData.groups.groupZpackNurse01 = {
    items = {
        { group = 'groupZpackNurseA', loot_prob_template = 'high' },
        { group = 'groupZpackNurseB', loot_prob_template = 'veryLow' },
    },
}

LootData.groups.groupZpackNurse02 = {
    items = {
        { item = 'medicalSkillMagazine' },
    },
}

LootData.groups.groupZpackNurse = {
    count = 'all',
    items = {
        { group = 'groupZpackNurse01', count = { 2, 4 } },
        { group = 'groupZpackNurse02', count = 1 },
        { group = 'groupZpackNurse02', count = 1, buffs = 'buffPerkBookwormSuccess', requirements = { { class = 'RandomRoll', min_max = { 0, 100 }, operation = 'LTE', seed_type = 'Random', value = '@$perkBookwormChance' } } },
    },
}

LootData.groups.groupZpackLab01 = {
    count = 1,
    items = {
        { item = 'resourceSpring', count = { 1, 4 }, loot_prob_template = 'high' },
        { item = 'resourceOil', count = { 1, 3 }, loot_prob_template = 'high' },
        { item = 'resourceGlue', count = { 1, 2 }, loot_prob_template = 'medHigh' },
        { item = 'casinoCoin', count = { 25, 100 }, loot_prob_template = 'medHigh' },
        { item = 'oldCash', count = { 25, 100 }, loot_prob_template = 'medHigh' },
        { group = 'groupDrinksUncommon', loot_prob_template = 'med', tags = 'foodSkill' },
        { group = 'groupFoodUncommon', loot_prob_template = 'med', tags = 'foodSkill' },
        { item = 'resourceSewingKit', loot_prob_template = 'med' },
        { item = 'drugVitamins', loot_prob_template = 'med' },
        { item = 'drugPainkillers', loot_prob_template = 'med' },
        { item = 'resourceElectricParts', count = { 1, 2 }, loot_prob_template = 'low' },
        { item = 'resourceMechanicalParts', count = { 1, 2 }, loot_prob_template = 'low' },
        { item = 'resourceDuctTape', count = { 1, 4 }, loot_prob_template = 'low' },
        { item = 'gunBotRoboticsParts', count = { 1, 2 }, loot_prob_template = 'low' },
        { item = 'medicalFirstAidBandage', loot_prob_template = 'low' },
    },
}

LootData.groups.groupZpackLab02 = {
    items = {
        { item = 'workstationSkillMagazine' },
        { item = 'roboticsSkillMagazine' },
        { item = 'electricianSkillMagazine' },
        { item = 'trapsSkillMagazine' },
        { item = 'vehiclesSkillMagazine' },
        { item = 'medicalSkillMagazine' },
        { group = 'groupTechJunkieBooks', loot_prob_template = 'low', tags = 'techJunkieProb' },
        { group = 'groupBotSchematics', loot_prob_template = 'low', tags = 'roboticsCSM' },
    },
}

LootData.groups.groupZpackLab = {
    count = 'all',
    items = {
        { group = 'groupZpackLab01', count = { 2, 4 } },
        { group = 'groupZpackLab02', count = 1 },
        { group = 'groupZpackLab02', count = 1, buffs = 'buffPerkBookwormSuccess', requirements = { { class = 'RandomRoll', min_max = { 0, 100 }, operation = 'LTE', seed_type = 'Random', value = '@$perkBookwormChance' } } },
    },
}

LootData.groups.groupZpackUtility01 = {
    count = 1,
    items = {
        { item = 'resourceNail', count = { 10, 40 }, loot_prob_template = 'high' },
        { item = 'resourceMetalPipe', count = { 1, 4 }, loot_prob_template = 'high' },
        { item = 'resourceSpring', count = { 1, 4 }, loot_prob_template = 'high' },
        { item = 'resourceOil', count = { 1, 3 }, loot_prob_template = 'high' },
        { item = 'resourceGlue', count = { 1, 2 }, loot_prob_template = 'medHigh' },
        { item = 'casinoCoin', count = { 25, 100 }, loot_prob_template = 'medHigh' },
        { item = 'oldCash', count = { 25, 100 }, loot_prob_template = 'medHigh' },
        { group = 'groupDrinksUncommon', loot_prob_template = 'low', tags = 'foodSkill' },
        { group = 'groupFoodUncommon', loot_prob_template = 'low', tags = 'foodSkill' },
        { item = 'resourceElectricParts', count = { 1, 2 }, loot_prob_template = 'low' },
        { item = 'resourceMechanicalParts', count = { 1, 2 }, loot_prob_template = 'low' },
        { item = 'resourceDuctTape', count = { 1, 4 }, loot_prob_template = 'low' },
        { item = 'meleeToolAllSteelParts', count = { 1, 2 }, loot_prob_template = 'low' },
        { item = 'meleeWpnSledgeT3SteelSledgehammerParts', count = { 1, 2 }, loot_prob_template = 'low' },
    },
}

LootData.groups.groupZpackUtility02 = {
    items = {
        { item = 'harvestingToolsSkillMagazine' },
        { item = 'repairToolsSkillMagazine' },
        { item = 'salvageToolsSkillMagazine' },
        { item = 'sledgehammersSkillMagazine' },
        { item = 'workstationSkillMagazine' },
        { group = 'groupSledgeSagaBooks', loot_prob_template = 'low', tags = 'sledgeSagaProb' },
        { group = 'groupArtOfMiningBooks', loot_prob_template = 'low', tags = 'artOfMiningProb' },
        { group = 'groupWasteTreasuresBooks', loot_prob_template = 'low', tags = 'wastelandProb' },
    },
}

LootData.groups.groupZpackUtility = {
    count = 'all',
    items = {
        { group = 'groupZpackUtility01', count = { 2, 4 } },
        { group = 'groupZpackUtility02', count = 1 },
        { group = 'groupZpackUtility02', count = 1, buffs = 'buffPerkBookwormSuccess', requirements = { { class = 'RandomRoll', min_max = { 0, 100 }, operation = 'LTE', seed_type = 'Random', value = '@$perkBookwormChance' } } },
    },
}

LootData.groups.groupZpackSoldier01 = {
    count = 1,
    items = {
        { group = 'groupAmmoLarge', count = 1, tags = 'ammo9mm,ammo44Mag,ammo762mm,ammoShells' },
        { item = 'casinoCoin', count = { 25, 100 }, loot_prob_template = 'medHigh' },
        { item = 'oldCash', count = { 25, 100 }, loot_prob_template = 'medHigh' },
        { item = 'drugPainkillers', loot_prob_template = 'med' },
        { item = 'drugSteroids', loot_prob_template = 'med' },
        { item = 'medicalFirstAidBandage', loot_prob_template = 'med' },
        { group = 'groupDrinksUncommon', loot_prob_template = 'low', tags = 'foodSkill' },
        { group = 'groupFoodUncommon', loot_prob_template = 'low', tags = 'foodSkill' },
        { item = 'armorParts', count = { 1, 2 }, loot_prob_template = 'low' },
        { item = 'resourceDuctTape', count = { 1, 4 }, loot_prob_template = 'low' },
        { item = 'gunHandgunT1PistolParts', count = { 1, 2 }, loot_prob_template = 'low' },
        { item = 'gunRifleT1HuntingRifleParts', count = { 1, 2 }, loot_prob_template = 'low' },
        { item = 'gunShotgunT1DoubleBarrelParts', count = { 1, 2 }, loot_prob_template = 'low' },
        { item = 'gunMGT1AK47Parts', count = { 1, 2 }, loot_prob_template = 'low' },
        { item = 'gunExplosivesT3RocketLauncherParts', count = { 1, 2 }, loot_prob_template = 'low' },
    },
}

LootData.groups.groupZpackSoldier02 = {
    items = {
        { item = 'handgunsSkillMagazine' },
        { item = 'shotgunsSkillMagazine' },
        { item = 'riflesSkillMagazine' },
        { item = 'machineGunsSkillMagazine' },
        { item = 'explosivesSkillMagazine' },
        { item = 'vehiclesSkillMagazine' },
        { item = 'armorSkillMagazine' },
        { item = 'backpackSkillMagazine' },
        { group = 'groupUrbanCombatBooks', loot_prob_template = 'low', tags = 'urbanProb' },
        { group = 'groupPistolBooks', loot_prob_template = 'low', tags = 'pistolPeteProb' },
        { group = 'groupEnforcerBooks', loot_prob_template = 'low', tags = 'enforcerProb' },
        { group = 'groupShotgunMessiahBooks', loot_prob_template = 'low', tags = 'shotgunMessiahProb' },
        { group = 'groupSniperBooks', loot_prob_template = 'low', tags = 'sniperProb' },
        { group = 'groupAutoWeaponsBooks', loot_prob_template = 'low', tags = 'autoWeaponsProb' },
    },
}

LootData.groups.groupZpackSoldier = {
    count = 'all',
    items = {
        { group = 'groupZpackSoldier01', count = { 2, 4 } },
        { group = 'groupZpackSoldier02', count = 1 },
        { group = 'groupZpackSoldier02', count = 1, buffs = 'buffPerkBookwormSuccess', requirements = { { class = 'RandomRoll', min_max = { 0, 100 }, operation = 'LTE', seed_type = 'Random', value = '@$perkBookwormChance' } } },
    },
}

LootData.groups.groupZpackThug01 = {
    count = 1,
    items = {
        { group = 'groupAmmoLarge', count = 1, tags = 'ammo9mm,ammo44Mag,ammo762mm,ammoShells' },
        { item = 'casinoCoin', count = { 50, 200 }, loot_prob_template = 'medHigh' },
        { item = 'oldCash', count = { 50, 200 }, loot_prob_template = 'medHigh' },
        { item = 'drugSteroids', loot_prob_template = 'med' },
        { item = 'thrownAmmoPipeBomb', count = { 1, 5 }, loot_prob_template = 'medLow' },
        { item = 'thrownAmmoMolotovCocktail', count = { 1, 5 }, loot_prob_template = 'medLow' },
        { group = 'groupDrinksUncommon', loot_prob_template = 'low', tags = 'foodSkill' },
        { group = 'groupFoodUncommon', loot_prob_template = 'low', tags = 'foodSkill' },
        { item = 'armorParts', count = { 1, 2 }, loot_prob_template = 'low' },
        { item = 'gunHandgunT1PistolParts', count = { 1, 2 }, loot_prob_template = 'low' },
        { item = 'gunRifleT1HuntingRifleParts', count = { 1, 2 }, loot_prob_template = 'low' },
        { item = 'gunShotgunT1DoubleBarrelParts', count = { 1, 2 }, loot_prob_template = 'low' },
        { item = 'gunMGT1AK47Parts', count = { 1, 2 }, loot_prob_template = 'low' },
        { item = 'gunExplosivesT3RocketLauncherParts', count = { 1, 2 }, loot_prob_template = 'low' },
    },
}

LootData.groups.groupZpackThug02 = {
    items = {
        { item = 'clubsSkillMagazine' },
        { item = 'bladesSkillMagazine' },
        { item = 'handgunsSkillMagazine' },
        { item = 'shotgunsSkillMagazine' },
        { item = 'riflesSkillMagazine' },
        { item = 'machineGunsSkillMagazine' },
        { item = 'explosivesSkillMagazine' },
        { item = 'vehiclesSkillMagazine' },
        { item = 'armorSkillMagazine' },
        { item = 'backpackSkillMagazine' },
        { group = 'groupBatterUpBooks', loot_prob_template = 'low', tags = 'batterUpProb' },
        { group = 'groupBarBrawlingBooks', loot_prob_template = 'low', tags = 'barBrawlingProb' },
        { group = 'groupLuckyLooterBooks', loot_prob_template = 'low', tags = 'luckyProb' },
        { group = 'groupUrbanCombatBooks', loot_prob_template = 'low', tags = 'urbanProb' },
        { group = 'groupPistolBooks', loot_prob_template = 'low', tags = 'pistolPeteProb' },
        { group = 'groupEnforcerBooks', loot_prob_template = 'low', tags = 'enforcerProb' },
        { group = 'groupShotgunMessiahBooks', loot_prob_template = 'low', tags = 'shotgunMessiahProb' },
        { group = 'groupSniperBooks', loot_prob_template = 'low', tags = 'sniperProb' },
        { group = 'groupAutoWeaponsBooks', loot_prob_template = 'low', tags = 'autoWeaponsProb' },
    },
}

LootData.groups.groupZpackThug = {
    count = 'all',
    items = {
        { group = 'groupZpackThug01', count = { 2, 4 } },
        { group = 'groupZpackThug02', count = 1 },
        { group = 'groupZpackThug02', count = 1, buffs = 'buffPerkBookwormSuccess', requirements = { { class = 'RandomRoll', min_max = { 0, 100 }, operation = 'LTE', seed_type = 'Random', value = '@$perkBookwormChance' } } },
    },
}

LootData.groups.groupZpackStrong01 = {
    items = {
        { group = 'groupScrapUncommon', loot_prob_template = 'high' },
        { item = 'resourceGlue', count = { 1, 2 }, loot_prob_template = 'low' },
        { group = 'groupFoodUncommon', loot_prob_template = 'high', tags = 'foodSkill' },
        { group = 'groupDrinksUncommon', loot_prob_template = 'high', tags = 'foodSkill' },
        { item = 'resourceDuctTape', count = { 1, 2 }, loot_prob_template = 'med' },
        { item = 'resourceMechanicalParts', count = { 1, 2 }, loot_prob_template = 'veryLow' },
        { group = 'groupMedicalUncommon', loot_prob_template = 'med', tags = 'medicalSkill' },
        { item = 'resourceAcid', count = 1, loot_prob_template = 'veryLow' },
    },
}

LootData.groups.groupZpackStrong02 = {
    items = {
        { group = 'skillMagazines', loot_prob_template = 'medHigh', tags = 'riflesCSM,explosivesCSM,spearsCSM,salvageToolsCSM,shotgunsCSM,clubsCSM,sledgehammersCSM,harvestingToolsCSM,knucklesCSM,machineGunsCSM,bowsCSM,handgunsCSM,bladesCSM,roboticsCSM,medicalCSM,electricianCSM,trapsCSM,workstationCSM,repairToolsCSM,vehiclesCSM,armorCSM,foodCSM,seedCSM' },
        { group = 'booksAllScaled', loot_prob_template = 'medHigh', tags = 'sniperProb,spearHunterProb,huntingProb,wastelandProb,batterUpProb,sledgeSagaProb,artOfMiningProb,barBrawlingProb,autoWeaponsProb,rangersProb,pistolPeteProb,enforcerProb,urbanProb,nightStalkerProb,techJunkieProb,greatHeistProb,luckyProb' },
        { group = 'groupChallengeRewardSkillMagazinesAll', loot_prob_template = 'high' },
    },
}

LootData.groups.groupZpackStrong03 = {
    items = {
        { group = 'groupArmorParts', loot_prob_template = 'med', tags = 'armorLightSkill,armorMediumSkill,armorHeavySkill' },
        { group = 'groupArmorPartsChests', loot_prob_template = 'low', tags = 'armorLightSkill,armorMediumSkill,armorHeavySkill' },
        { group = 'groupToolsTiered', loot_prob_template = 'medHigh', tags = 'harvestingSkill,salvagingSkill' },
        { group = 'groupArmorScaled', loot_prob_template = 'medHigh', tags = 'armorLightSkill,armorMediumSkill,armorHeavySkill' },
        { group = 'groupCraftingRare', loot_prob_template = 'med' },
    },
}

LootData.groups.groupZpackStrong04 = {
    items = {
        { group = 'groupRareToolsTiered', loot_prob_template = 'high', tags = 'harvestingSkill,salvagingSkill' },
        { group = 'groupWeaponsAllScaled', loot_prob_template = 'high', tags = 'spearSkill,clubSkill,sledgeSkill,knuckleSkill,bladeSkill,roboticsSkill,rifleSkill,shotgunSkill,handgunSkill,machinegunSkill,bowSkill,explosivesSkill' },
        { item = 'casinoCoin', count = { 400, 600 }, loot_prob_template = 'med' },
        { item = 'oldCash', count = { 400, 600 }, loot_prob_template = 'med' },
        { group = 'groupMedicalRare', loot_prob_template = 'medHigh', tags = 'medicalSkill' },
        { group = 'groupTreasureMaps', loot_prob_template = 'low' },
        { group = 'groupModAllScaled', loot_prob_template = 'med' },
        { group = 'vehiclePartsTiered', loot_prob_template = 'med', tags = 'vehiclesSkill' },
        { item = 'modArmorNightVision', loot_prob_template = 'veryLow' },
        { item = 'modArmorHelmetLight', loot_prob_template = 'veryLow' },
    },
}

LootData.groups.groupZpackStrong = {
    count = 'all',
    items = {
        { group = 'groupAmmoLarge', count = 1 },
        { group = 'groupZpackStrong01', count = 2 },
        { group = 'groupZpackStrong02', count = 2 },
        { group = 'groupZpackStrong03', count = 1 },
        { group = 'groupZpackStrong04', force_prob = true, loot_prob_template = 'low' },
        { group = 'booksAllScaled', count = 1, buffs = 'buffPerkBookwormSuccess', requirements = { { class = 'RandomRoll', min_max = { 0, 100 }, operation = 'LTE', seed_type = 'Random', value = '@$perkBookwormChance' } } },
    },
}

LootData.groups.groupZpackPlague01 = {
    items = {
        { group = 'groupScrapUncommon', loot_prob_template = 'high' },
        { item = 'resourceGlue', count = { 1, 2 }, loot_prob_template = 'low' },
        { group = 'groupFoodUncommon', loot_prob_template = 'high', tags = 'foodSkill' },
        { group = 'groupDrinksUncommon', loot_prob_template = 'high', tags = 'foodSkill' },
        { item = 'resourceDuctTape', count = { 1, 2 }, loot_prob_template = 'med' },
        { item = 'resourceMechanicalParts', count = { 1, 2 }, loot_prob_template = 'veryLow' },
        { group = 'groupMedicalUncommon', loot_prob_template = 'med', tags = 'medicalSkill' },
        { item = 'resourceAcid', count = 1, loot_prob_template = 'veryLow' },
    },
}

LootData.groups.groupZpackPlague02 = {
    items = {
        { group = 'skillMagazines', loot_prob_template = 'medHigh', tags = 'riflesCSM,explosivesCSM,spearsCSM,salvageToolsCSM,shotgunsCSM,clubsCSM,sledgehammersCSM,harvestingToolsCSM,knucklesCSM,machineGunsCSM,bowsCSM,handgunsCSM,bladesCSM,roboticsCSM,medicalCSM,electricianCSM,trapsCSM,workstationCSM,repairToolsCSM,vehiclesCSM,armorCSM,foodCSM,seedCSM' },
        { group = 'booksAllScaled', loot_prob_template = 'medHigh', tags = 'sniperProb,spearHunterProb,huntingProb,wastelandProb,batterUpProb,sledgeSagaProb,artOfMiningProb,barBrawlingProb,autoWeaponsProb,rangersProb,pistolPeteProb,enforcerProb,urbanProb,nightStalkerProb,techJunkieProb,greatHeistProb,luckyProb' },
        { group = 'groupChallengeRewardSkillMagazinesAll', loot_prob_template = 'high', tags = 'riflesCSM,explosivesCSM,spearsCSM,salvageToolsCSM,shotgunsCSM,clubsCSM,sledgehammersCSM,harvestingToolsCSM,knucklesCSM,machineGunsCSM,bowsCSM,handgunsCSM,bladesCSM,roboticsCSM,medicalCSM,electricianCSM,trapsCSM,workstationCSM,repairToolsCSM,vehiclesCSM,armorCSM,foodCSM,seedCSM' },
    },
}

LootData.groups.groupZpackPlague03 = {
    items = {
        { group = 'groupArmorParts', loot_prob_template = 'med', tags = 'armorLightSkill,armorMediumSkill,armorHeavySkill' },
        { group = 'groupArmorPartsChests', loot_prob_template = 'low', tags = 'armorLightSkill,armorMediumSkill,armorHeavySkill' },
        { group = 'groupToolsTiered', loot_prob_template = 'medHigh', tags = 'harvestingSkill,salvagingSkill' },
        { group = 'groupArmorScaled', loot_prob_template = 'medHigh', tags = 'armorLightSkill,armorMediumSkill,armorHeavySkill' },
        { group = 'groupCraftingRare', loot_prob_template = 'med' },
    },
}

LootData.groups.groupZpackPlague04 = {
    items = {
        { group = 'groupRareToolsTiered', loot_prob_template = 'high', tags = 'harvestingSkill,salvagingSkill' },
        { group = 'groupWeaponsAllScaled', loot_prob_template = 'high', tags = 'spearSkill,clubSkill,sledgeSkill,knuckleSkill,bladeSkill,roboticsSkill,rifleSkill,shotgunSkill,handgunSkill,machinegunSkill,bowSkill,explosivesSkill' },
        { item = 'casinoCoin', count = { 400, 600 }, loot_prob_template = 'med' },
        { item = 'oldCash', count = { 400, 600 }, loot_prob_template = 'med' },
        { group = 'groupMedicalRare', loot_prob_template = 'medHigh', tags = 'medicalSkill' },
        { group = 'groupTreasureMaps', loot_prob_template = 'low' },
        { group = 'groupModAllScaled', loot_prob_template = 'med' },
        { group = 'vehiclePartsTiered', loot_prob_template = 'med', tags = 'vehiclesSkill' },
        { item = 'modArmorNightVision', loot_prob_template = 'veryLow' },
        { item = 'modArmorHelmetLight', loot_prob_template = 'veryLow' },
    },
}

LootData.groups.groupZpackPlague = {
    count = 'all',
    items = {
        { item = 'resourceBeeswax', count = 1 },
        { group = 'groupAmmoLarge', count = 1 },
        { group = 'groupZpackPlague01', count = 2 },
        { group = 'groupZpackPlague02', count = 2 },
        { group = 'groupZpackPlague03', count = 1 },
        { group = 'groupZpackPlague04', force_prob = true, loot_prob_template = 'low' },
        { group = 'booksAllScaled', count = 1, buffs = 'buffPerkBookwormSuccess', requirements = { { class = 'RandomRoll', min_max = { 0, 100 }, operation = 'LTE', seed_type = 'Random', value = '@$perkBookwormChance' } } },
    },
}

LootData.groups.groupZpackBoss01 = {
    items = {
        { group = 'groupScrapUncommon', loot_prob_template = 'high' },
        { item = 'resourceGlue', count = { 1, 2 }, loot_prob_template = 'high' },
        { item = 'resourceDuctTape', count = { 1, 2 }, loot_prob_template = 'high' },
        { group = 'groupFoodUncommon', loot_prob_template = 'high', tags = 'foodSkill' },
        { group = 'groupDrinksUncommon', loot_prob_template = 'high', tags = 'foodSkill' },
        { group = 'groupMedicalUncommon', loot_prob_template = 'med', tags = 'medicalSkill' },
        { item = 'resourceMechanicalParts', count = { 1, 2 }, loot_prob_template = 'veryLow' },
        { item = 'resourceAcid', count = 1, loot_prob_template = 'veryLow' },
        { item = 'plantedGraceCorn1', count = { 2, 3 }, loot_prob_template = 'veryLow' },
        { item = 'plantedGraceCorn1', count = 1, loot_prob_template = 'low', requirements = { { class = 'Biome', biomes = 'wasteland' } } },
        { item = 'foodCropGraceCorn', count = { 1, 2 }, loot_prob_template = 'low', requirements = { { class = 'Biome', biomes = 'wasteland' } } },
    },
}

LootData.groups.groupZpackBoss02 = {
    items = {
        { group = 'skillMagazines', loot_prob_template = 'medHigh', tags = 'riflesCSM,explosivesCSM,spearsCSM,salvageToolsCSM,shotgunsCSM,clubsCSM,sledgehammersCSM,harvestingToolsCSM,knucklesCSM,machineGunsCSM,bowsCSM,handgunsCSM,bladesCSM,roboticsCSM,medicalCSM,electricianCSM,trapsCSM,workstationCSM,repairToolsCSM,vehiclesCSM,armorCSM,foodCSM,seedCSM' },
        { group = 'booksAllScaled', loot_prob_template = 'medHigh', tags = 'sniperProb,spearHunterProb,huntingProb,wastelandProb,batterUpProb,sledgeSagaProb,artOfMiningProb,barBrawlingProb,autoWeaponsProb,rangersProb,pistolPeteProb,enforcerProb,urbanProb,nightStalkerProb,techJunkieProb,greatHeistProb,luckyProb' },
        { group = 'groupChallengeRewardSkillMagazinesAll', loot_prob_template = 'high', tags = 'riflesCSM,explosivesCSM,spearsCSM,salvageToolsCSM,shotgunsCSM,clubsCSM,sledgehammersCSM,harvestingToolsCSM,knucklesCSM,machineGunsCSM,bowsCSM,handgunsCSM,bladesCSM,roboticsCSM,medicalCSM,electricianCSM,trapsCSM,workstationCSM,repairToolsCSM,vehiclesCSM,armorCSM,foodCSM,seedCSM' },
    },
}

LootData.groups.groupZpackBoss03 = {
    items = {
        { group = 'groupArmorPartsChests', loot_prob_template = 'low', tags = 'armorLightSkill,armorMediumSkill,armorHeavySkill' },
        { group = 'groupToolsTiered', loot_prob_template = 'medHigh', tags = 'harvestingSkill,salvagingSkill' },
        { group = 'groupArmorChests', loot_prob_template = 'medHigh', tags = 'armorLightSkill,armorMediumSkill,armorHeavySkill' },
        { group = 'groupCraftingRare', loot_prob_template = 'med' },
    },
}

LootData.groups.groupZpackBoss04 = {
    items = {
        { group = 'groupRareToolsTiered', loot_prob_template = 'high', tags = 'harvestingSkill,salvagingSkill' },
        { group = 'booksRareOnlyScaled', loot_prob_template = 'med' },
        { group = 'groupWeaponsAllScaledNoStone', loot_prob_template = 'high', tags = 'spearSkill,clubSkill,sledgeSkill,knuckleSkill,bladeSkill,roboticsSkill,rifleSkill,shotgunSkill,handgunSkill,machinegunSkill,bowSkill,explosivesSkill' },
        { item = 'casinoCoin', count = { 600, 800 }, loot_prob_template = 'med' },
        { item = 'oldCash', count = { 600, 800 }, loot_prob_template = 'med' },
        { group = 'groupMedicalRare', loot_prob_template = 'medHigh', tags = 'medicalSkill' },
        { group = 'groupTreasureMaps', loot_prob_template = 'low' },
        { item = 'modArmorNightVision', loot_prob_template = 'veryLow' },
        { group = 'groupModAllScaled', loot_prob_template = 'med' },
        { group = 'vehiclePartsTiered', loot_prob_template = 'med', tags = 'vehiclesSkill' },
        { item = 'modArmorHelmetLight', loot_prob_template = 'veryLow' },
        { item = 'plantedGraceCorn1Schematic', loot_prob_template = 'veryLow' },
    },
}

LootData.groups.groupZpackBoss = {
    count = 'all',
    items = {
        { group = 'groupAmmoLarge', count = 2 },
        { group = 'groupZpackBoss01', count = 2 },
        { group = 'groupZpackBoss02', count = 2 },
        { group = 'groupZpackBoss03', count = 1 },
        { group = 'groupZpackBoss04', force_prob = true, loot_prob_template = 'med' },
        { group = 'groupHolidayGear', force_prob = true, loot_prob_template = 'low', condition = 'event(\'christmas\')' },
        { group = 'booksAllScaled', count = 1, buffs = 'buffPerkBookwormSuccess', requirements = { { class = 'RandomRoll', min_max = { 0, 100 }, operation = 'LTE', seed_type = 'Random', value = '@$perkBookwormChance' } } },
    },
}

LootData.groups.groupBanditReg01 = {
    items = {
        { group = 'groupWeaponsAllScaled', loot_prob_template = 'high', tags = 'rifleSkill,shotgunSkill,handgunSkill,machinegunSkill,bowSkill,explosivesSkill,roboticsSkill,rifleSkill,shotgunSkill,handgunSkill,machinegunSkill,bowSkill,explosivesSkill' },
        { group = 'groupModAllScaled', loot_prob_template = 'medHigh' },
        { group = 'groupToolsTiered', loot_prob_template = 'med', tags = 'harvestingSkill,salvagingSkill' },
        { group = 'groupArmorScaled', loot_prob_template = 'med', tags = 'armorLightSkill,armorMediumSkill,armorHeavySkill' },
        { group = 'groupRareToolsTiered', loot_prob_template = 'med' },
    },
}

LootData.groups.groupBanditReg02 = {
    items = {
        { group = 'groupDrinksUncommon', loot_prob_template = 'high', tags = 'foodSkill' },
        { group = 'groupFoodUncommon', loot_prob_template = 'high', tags = 'foodSkill' },
        { group = 'groupMedicalUncommon', loot_prob_template = 'high', tags = 'medicalSkill' },
        { group = 'groupMedicalRare', loot_prob_template = 'medHigh', tags = 'medicalSkill' },
    },
}

LootData.groups.groupBanditReg03 = {
    items = {
        { group = 'groupArmorParts', loot_prob_template = 'med', tags = 'armorLightSkill,armorMediumSkill,armorHeavySkill' },
        { group = 'groupCraftingRare', loot_prob_template = 'med' },
        { group = 'groupArmorPartsChests', loot_prob_template = 'low', tags = 'armorLightSkill,armorMediumSkill,armorHeavySkill' },
    },
}

LootData.groups.groupBanditReg04 = {
    items = {
        { group = 'booksAllScaled', loot_prob_template = 'high', tags = 'sniperProb,spearHunterProb,huntingProb,wastelandProb,batterUpProb,sledgeSagaProb,artOfMiningProb,barBrawlingProb,autoWeaponsProb,rangersProb,pistolPeteProb,enforcerProb,urbanProb,nightStalkerProb,techJunkieProb,greatHeistProb,luckyProb' },
        { group = 'skillMagazines', loot_prob_template = 'medHigh', tags = 'riflesCSM,explosivesCSM,spearsCSM,salvageToolsCSM,shotgunsCSM,clubsCSM,sledgehammersCSM,harvestingToolsCSM,knucklesCSM,machineGunsCSM,bowsCSM,handgunsCSM,bladesCSM,roboticsCSM,medicalCSM,electricianCSM,trapsCSM,workstationCSM,repairToolsCSM,vehiclesCSM,armorCSM,foodCSM,seedCSM' },
        { item = 'casinoCoin', count = { 200, 400 }, loot_prob_template = 'med' },
        { item = 'oldCash', count = { 200, 400 }, loot_prob_template = 'med' },
        { group = 'groupTreasureMaps', loot_prob_template = 'low' },
        { item = 'modArmorNightVision', loot_prob_template = 'veryLow' },
        { item = 'modArmorHelmetLight', loot_prob_template = 'veryLow' },
    },
}

LootData.groups.groupBanditReg = {
    count = 'all',
    items = {
        { group = 'groupAmmoLarge', count = 1 },
        { group = 'groupBanditReg01', count = 1 },
        { group = 'groupBanditReg02', count = 1 },
        { group = 'groupBanditReg03', force_prob = true, loot_prob_template = 'med' },
        { group = 'groupBanditReg04', force_prob = true, loot_prob_template = 'medLow' },
        { group = 'booksAllScaled', count = 1, buffs = 'buffPerkBookwormSuccess', requirements = { { class = 'RandomRoll', min_max = { 0, 100 }, operation = 'LTE', seed_type = 'Random', value = '@$perkBookwormChance' } } },
    },
}

LootData.groups.groupBuriedTreasure = {
    count = 'all',
    items = {
        { group = 'groupValuablesExtraLarge', count = { 1, 2 } },
        { group = 'groupAmmoPileLarge', count = { 2, 3 } },
        { item = 'oldCash', count = { 100, 200 }, requirements = { { class = 'Progression', name = 'perkTreasureHunter', operation = 'GTE', value = '4' } } },
        { item = 'casinoCoin', count = { 100, 200 }, requirements = { { class = 'Progression', name = 'perkTreasureHunter', operation = 'GTE', value = '4' } } },
        { group = 'groupTreasureHunter5', count = 1, requirements = { { class = 'Progression', name = 'perkTreasureHunter', operation = 'Equals', value = '5' } } },
    },
}

LootData.groups.groupSmallSafeLoot01 = {
    items = {
        { group = 'groupWeaponsAllScaledNoStone', loot_prob_template = 'high', tags = 'spearSkill,clubSkill,sledgeSkill,knuckleSkill,bladeSkill,roboticsSkill,rifleSkill,shotgunSkill,handgunSkill,machinegunSkill,bowSkill,explosivesSkill' },
        { group = 'groupModAllScaled', loot_prob_template = 'med' },
        { group = 'groupSchematicsAll', loot_prob_template = 'low' },
    },
}

LootData.groups.groupSmallSafeLoot02 = {
    items = {
        { group = 'groupAmmoSmall', loot_prob_template = 'high', tags = 'ammo9mm,ammo44Mag,ammo762mm,ammoShells' },
        { group = 'groupAmmoMedium', loot_prob_template = 'med', tags = 'ammo9mm,ammo44Mag,ammo762mm,ammoShells' },
        { group = 'groupAmmoLarge', loot_prob_template = 'low', tags = 'ammo9mm,ammo44Mag,ammo762mm,ammoShells' },
        { group = 'groupSafeBooks', loot_prob_template = 'medLow', tags = 'luckyProb,greatHeistProb,nightStalkerProb' },
    },
}

LootData.groups.groupSmallSafeLoot03 = {
    items = {
        { item = 'oldCash', count = { 10, 300 }, loot_prob_template = 'low' },
        { group = 'rareOres', loot_prob_template = 'veryLow' },
    },
}

LootData.groups.groupSmallSafeLoot = {
    count = 'all',
    items = {
        { group = 'groupSmallSafeLoot01', count = 1 },
        { group = 'groupSmallSafeLoot02', force_prob = true, loot_prob_template = 'medHigh' },
        { group = 'groupSmallSafeLoot03', force_prob = true, loot_prob_template = 'medLow' },
        { group = 'groupSafeBooks', count = 1, buffs = 'buffPerkBookwormSuccess', requirements = { { class = 'RandomRoll', min_max = { 0, 100 }, operation = 'LTE', seed_type = 'Random', value = '@$perkBookwormChance' } } },
    },
}

LootData.groups.groupShotgunMessiahCrateMagazines = {
    abundance_type = 'Magazines',
    items = {
        { item = 'handgunsSkillMagazine' },
        { item = 'shotgunsSkillMagazine' },
        { item = 'riflesSkillMagazine' },
        { item = 'machineGunsSkillMagazine' },
        { item = 'explosivesSkillMagazine' },
    },
}

LootData.groups.groupShotgunMessiahCrateBooks = {
    abundance_type = 'Books',
    items = {
        { item = 'bookPistolPeteAPAmmo' },
        { item = 'bookPistolPeteDamage' },
        { item = 'bookPistolPeteHPAmmo' },
        { item = 'bookPistolPeteMaintenance' },
        { item = 'bookPistolPeteSteadyHand' },
        { item = 'bookPistolPeteSwissKnees' },
        { item = 'bookPistolPeteTakeAim' },
        { item = 'bookEnforcerAPAmmo' },
        { item = 'bookEnforcerApparel' },
        { item = 'bookEnforcerCriminalPursuit' },
        { item = 'bookEnforcerHPAmmo' },
        { item = 'bookEnforcerDamage' },
        { item = 'bookEnforcerIntimidation' },
        { item = 'bookEnforcerPunks' },
        { item = 'bookShotgunMessiahBreachingSlugs' },
        { item = 'bookShotgunMessiahDamage' },
        { item = 'bookShotgunMessiahLimbShot' },
        { item = 'bookShotgunMessiahMaintenance' },
        { item = 'bookShotgunMessiahMagazine' },
        { item = 'bookShotgunMessiahPartyStarter' },
        { item = 'bookShotgunMessiahSlugs' },
        { item = 'bookSniperAPAmmo' },
        { item = 'bookSniperControlledBreathing' },
        { item = 'bookSniperCripplingShot' },
        { item = 'bookSniperDamage' },
        { item = 'bookSniperHeadShot' },
        { item = 'bookSniperReload' },
        { item = 'bookSniperHPAmmo' },
        { item = 'bookAutoWeaponsDamage' },
        { item = 'bookAutoWeaponsRagdoll' },
        { item = 'bookAutoWeaponsMaintenance' },
        { item = 'bookAutoWeaponsRecoil' },
        { item = 'bookAutoWeaponsDrumMag' },
        { item = 'bookAutoWeaponsUncontrolledBurst' },
        { item = 'bookAutoWeaponsMachineGuns' },
        { item = 'bookUrbanCombatAdrenalineRush' },
        { item = 'bookUrbanCombatCigar' },
        { item = 'bookUrbanCombatRoomClearing' },
        { item = 'bookUrbanCombatJumping' },
        { item = 'bookUrbanCombatLandMines' },
        { item = 'bookUrbanCombatLanding' },
        { item = 'bookUrbanCombatSneaking' },
    },
}

LootData.groups.groupShotgunMessiahCrate01 = {
    items = {
        { group = 'groupWeaponsMedLow' },
    },
}

LootData.groups.groupShotgunMessiahCrate02 = {
    items = {
        { group = 'groupAmmoMedium', loot_prob_template = 'med', tags = 'ammo9mm,ammo44Mag,ammo762mm,ammoShells' },
        { group = 'groupAmmoResourcesMedium', loot_prob_template = 'med', tags = 'ammo9mm,ammo44Mag,ammo762mm,ammoShells' },
        { group = 'groupShotgunMessiahCrateBooks', loot_prob_template = 'medLow', tags = 'pistolPeteProb,enforcerProb,shotgunMessiahProb,sniperProb,autoWeaponsProb,urbanProb' },
        { group = 'groupShotgunMessiahCrateMagazines', loot_prob_template = 'medLow', tags = 'rifleSkill,shotgunSkill,handgunSkill,machinegunSkill,bowSkill,explosivesSkill' },
    },
}

LootData.groups.groupShotgunMessiahCrate03 = {
    items = {
        { group = 'groupAmmoSmall', loot_prob_template = 'med', tags = 'ammo9mm,ammo44Mag,ammo762mm,ammoShells' },
        { group = 'groupAmmoResourcesSmall', loot_prob_template = 'med', tags = 'ammo9mm,ammo44Mag,ammo762mm,ammoShells' },
        { group = 'weaponParts', loot_prob_template = 'medLow', tags = 'spearSkill,clubSkill,sledgeSkill,knuckleSkill,bladeSkill,roboticsSkill,rifleSkill,shotgunSkill,handgunSkill,machinegunSkill,bowSkill,explosivesSkill' },
    },
}

LootData.groups.groupShotgunMessiahCrate04 = {
    items = {
        { group = 'groupAmmoSmall', loot_prob_template = 'med' },
        { group = 'groupAmmoResourcesSmall', loot_prob_template = 'med' },
    },
}

LootData.groups.groupShotgunMessiahCrate = {
    count = 'all',
    items = {
        { group = 'groupShotgunMessiahCrate01', count = 1 },
        { group = 'groupShotgunMessiahCrate02', force_prob = true, loot_prob_template = 'high' },
        { group = 'groupShotgunMessiahCrate03', force_prob = true, loot_prob_template = 'med' },
        { group = 'groupShotgunMessiahCrate04', force_prob = true, loot_prob_template = 'low' },
        { group = 'groupShotgunMessiahCrateBooks', count = 1, buffs = 'buffPerkBookwormSuccess', requirements = { { class = 'RandomRoll', min_max = { 0, 100 }, operation = 'LTE', seed_type = 'Random', value = '@$perkBookwormChance' } } },
    },
}

LootData.groups.groupShamwayMagazines = {
    items = {
        { item = 'foodSkillMagazine', loot_prob_template = 'high' },
        { item = 'seedSkillMagazine', loot_prob_template = 'high' },
    },
}

LootData.groups.groupShamwayCrate01 = {
    items = {
        { group = 'groupFoodCommon', loot_prob_template = 'med' },
        { group = 'groupFoodUncommon', loot_prob_template = 'high' },
        { group = 'groupFoodRare', loot_prob_template = 'low' },
    },
}

LootData.groups.groupShamwayCrate02 = {
    items = {
        { group = 'groupShamwayMagazines', loot_prob_template = 'high' },
        { group = 'groupDrinksCommon', loot_prob_template = 'med' },
        { group = 'groupDrinksUncommon', loot_prob_template = 'low' },
        { group = 'groupDrinksRare', loot_prob_template = 'veryLow' },
    },
}

LootData.groups.groupShamwayCrate03 = {
    items = {
        { group = 'groupIngredientsCommon', loot_prob_template = 'med' },
        { group = 'groupIngredientsUncommon', loot_prob_template = 'high' },
        { group = 'groupIngredientsRare', loot_prob_template = 'low' },
    },
}

LootData.groups.groupShamwayCrate04 = {
    items = {
        { group = 'groupIngredientsCommon', loot_prob_template = 'med' },
        { group = 'groupIngredientsUncommon', loot_prob_template = 'high' },
        { group = 'groupIngredientsRare', loot_prob_template = 'low' },
    },
}

LootData.groups.groupShamwayCrate = {
    count = 'all',
    items = {
        { group = 'groupShamwayCrate01', count = 1 },
        { group = 'groupShamwayCrate02', force_prob = true, loot_prob_template = 'high' },
        { group = 'groupShamwayCrate03', force_prob = true, loot_prob_template = 'med' },
        { group = 'groupShamwayCrate04', force_prob = true, loot_prob_template = 'low' },
        { group = 'groupShamwayMagazines', count = 1, buffs = 'buffPerkBookwormSuccess', requirements = { { class = 'RandomRoll', min_max = { 0, 100 }, operation = 'LTE', seed_type = 'Random', value = '@$perkBookwormChance' } } },
    },
}

LootData.groups.groupPopNPillsMagazines = {
    abundance_type = 'Magazines',
    items = {
        { item = 'medicalSkillMagazine' },
        { item = 'knucklesSkillMagazine' },
    },
}

LootData.groups.groupPopNPillsBooks = {
    abundance_type = 'Books',
    items = {
        { item = 'bookBarBrawling1BasicMoves' },
        { item = 'bookBarBrawling2DropABomb' },
        { item = 'bookBarBrawling3KillerInstinct' },
        { item = 'bookBarBrawling4FinishingMoves' },
        { item = 'bookBarBrawling5AdrenalineHealing' },
        { item = 'bookBarBrawling6RageMode' },
        { item = 'bookBarBrawling7BoozedUp' },
    },
}

LootData.groups.groupPopNPillsCrate01 = {
    items = {
        { group = 'groupMedicalCommon', loot_prob_template = 'high' },
        { group = 'groupMedicalUncommon', loot_prob_template = 'med' },
        { group = 'groupMedicalRare', loot_prob_template = 'veryLow' },
    },
}

LootData.groups.groupPopNPillsCrate02 = {
    items = {
        { item = 'medicalSkillMagazine', loot_prob_template = 'high' },
        { item = 'knucklesSkillMagazine', loot_prob_template = 'high' },
        { group = 'groupMedicalCommon', loot_prob_template = 'med' },
        { group = 'groupMedicalUncommon', loot_prob_template = 'high', tags = 'medicalSkill' },
        { group = 'groupMedicalRare', loot_prob_template = 'low', tags = 'medicalSkill' },
        { group = 'groupPopNPillsBooks', loot_prob_template = 'medLow', tags = 'barBrawlingProb' },
        { group = 'groupPopNPillsMagazines', loot_prob_template = 'medLow', tags = 'knuckleSkill,medicalSkill' },
    },
}

LootData.groups.groupPopNPillsCrate03 = {
    items = {
        { group = 'groupMedicalCommon', loot_prob_template = 'med' },
        { group = 'groupMedicalUncommon', loot_prob_template = 'high' },
        { group = 'groupMedicalRare', loot_prob_template = 'low' },
        { item = 'toolBeaker', count = 1, loot_prob_template = 'low' },
    },
}

LootData.groups.groupPopNPillsCrate04 = {
    items = {
        { group = 'groupMedicalCommon', loot_prob_template = 'low' },
        { group = 'groupMedicalUncommon', loot_prob_template = 'med' },
        { group = 'groupMedicalRare', loot_prob_template = 'high' },
    },
}

LootData.groups.groupPopNPillsCrate = {
    count = 'all',
    items = {
        { group = 'groupPopNPillsCrate01', count = 2 },
        { group = 'groupPopNPillsCrate02', force_prob = true, loot_prob_template = 'high' },
        { group = 'groupPopNPillsCrate03', force_prob = true, loot_prob_template = 'med' },
        { group = 'groupPopNPillsCrate04', force_prob = true, loot_prob_template = 'low' },
        { group = 'groupPopNPillsBooks', count = 1, buffs = 'buffPerkBookwormSuccess', requirements = { { class = 'RandomRoll', min_max = { 0, 100 }, operation = 'LTE', seed_type = 'Random', value = '@$perkBookwormChance' } } },
    },
}

LootData.groups.groupLootChestBonusItems = {
    items = {
        { item = 'resourceSewingKit', count = { 5, 10 }, loot_prob_template = 'high' },
        { item = 'resourceLockPick', count = 5, loot_prob_template = 'medHigh' },
        { item = 'resourceAcid', count = { 1, 2 }, loot_prob_template = 'med' },
        { item = 'thrownTimedCharge', count = 5, loot_prob_template = 'medLow' },
        { item = 'toolBeaker', count = 1, loot_prob_template = 'medLow' },
        { item = 'harvestingToolsSkillMagazine', count = 1, loot_prob_template = 'med' },
        { item = 'repairToolsSkillMagazine', count = 1, loot_prob_template = 'med' },
        { item = 'salvageToolsSkillMagazine', count = 1, loot_prob_template = 'med' },
        { item = 'workstationSkillMagazine', count = 1, loot_prob_template = 'med' },
    },
}

LootData.groups.groupReinforcedChestT1_01 = {
    items = {
        { group = 'groupAmmoSmall' },
    },
}

LootData.groups.groupReinforcedChestT1_02 = {
    items = {
        { group = 'groupWeaponsAllScaled', tags = 'spearSkill,clubSkill,sledgeSkill,knuckleSkill,bladeSkill,roboticsSkill,rifleSkill,shotgunSkill,handgunSkill,machinegunSkill,bowSkill,explosivesSkill' },
        { group = 'groupArmorChests', tags = 'armorLightSkill,armorMediumSkill,armorHeavySkill' },
    },
}

LootData.groups.groupReinforcedChestT1_03 = {
    items = {
        { item = 'medicalFirstAidBandage', count = { 1, 2 }, loot_prob_template = 'high' },
        { item = 'medicalFirstAidKit', count = 1, loot_prob_template = 'low' },
    },
}

LootData.groups.groupReinforcedChestT1_04 = {
    items = {
        { group = 'groupReinforcedChestT1_03', count = 1, loot_prob_template = 'high', tags = 'medicalSkill' },
        { group = 'groupShamwayCrate01', count = 1, loot_prob_template = 'high', tags = 'foodSkill' },
    },
}

LootData.groups.groupReinforcedChestT1_05 = {
    items = {
        { group = 'groupModAllScaled', count = 1, loot_prob_template = 'high' },
        { group = 'perkBooks', count = 1, loot_prob_template = 'high', tags = 'sniperProb,spearHunterProb,huntingProb,wastelandProb,batterUpProb,sledgeSagaProb,artOfMiningProb,barBrawlingProb,autoWeaponsProb,rangersProb,pistolPeteProb,enforcerProb,urbanProb,nightStalkerProb,techJunkieProb,greatHeistProb,luckyProb' },
    },
}

LootData.groups.groupReinforcedChestT1 = {
    count = 'all',
    items = {
        { group = 'groupReinforcedChestT1_01', count = 1 },
        { group = 'groupReinforcedChestT1_02', count = 1 },
        { group = 'groupReinforcedChestT1_04', count = 1 },
        { group = 'groupReinforcedChestT1_05', count = 1 },
        { group = 'groupHolidayGear', force_prob = true, loot_prob_template = 'low', condition = 'event(\'christmas\')' },
        { group = 'perkBooks', count = 1, buffs = 'buffPerkBookwormSuccess', requirements = { { class = 'RandomRoll', min_max = { 0, 100 }, operation = 'LTE', seed_type = 'Random', value = '@$perkBookwormChance' } } },
    },
}

LootData.groups.groupReinforcedChestT2_01 = {
    items = {
        { group = 'groupAmmoMedium' },
    },
}

LootData.groups.groupReinforcedChestT2_02 = {
    items = {
        { group = 'groupWeaponsAllScaledNoStone', tags = 'spearSkill,clubSkill,sledgeSkill,knuckleSkill,bladeSkill,roboticsSkill,rifleSkill,shotgunSkill,handgunSkill,machinegunSkill,bowSkill,explosivesSkill' },
        { group = 'groupArmorChests', tags = 'armorLightSkill,armorMediumSkill,armorHeavySkill' },
    },
}

LootData.groups.groupReinforcedChestT2_03 = {
    items = {
        { item = 'medicalFirstAidBandage', count = { 1, 2 }, loot_prob_template = 'high' },
        { item = 'medicalFirstAidKit', count = 1, loot_prob_template = 'low' },
    },
}

LootData.groups.groupReinforcedChestT2_05 = {
    items = {
        { group = 'groupReinforcedChestT2_03', count = 1, loot_prob_template = 'high', tags = 'medicalSkill' },
        { group = 'groupShamwayCrate01', count = 1, loot_prob_template = 'high', tags = 'foodSkill' },
    },
}

LootData.groups.groupReinforcedChestT2_06 = {
    items = {
        { group = 'groupModAllScaled', count = 1 },
    },
}

LootData.groups.groupReinforcedChestT2_07 = {
    items = {
        { group = 'perkBooks', count = 1 },
    },
}

LootData.groups.groupReinforcedChestT2 = {
    count = 'all',
    items = {
        { group = 'groupReinforcedChestT2_01', count = 1 },
        { group = 'groupReinforcedChestT2_02', count = 1 },
        { group = 'groupReinforcedChestT2_05', count = 1 },
        { group = 'groupReinforcedChestT2_06', count = 1 },
        { group = 'groupReinforcedChestT2_07', count = 1 },
        { group = 'groupHolidayGear', force_prob = true, loot_prob_template = 'low', condition = 'event(\'christmas\')' },
        { group = 'perkBooks', count = 1, buffs = 'buffPerkBookwormSuccess', requirements = { { class = 'RandomRoll', min_max = { 0, 100 }, operation = 'LTE', seed_type = 'Random', value = '@$perkBookwormChance' } } },
    },
}

LootData.groups.groupReinforcedChestT3_01 = {
    items = {
        { group = 'groupAmmoLarge' },
    },
}

LootData.groups.groupReinforcedChestT3_02 = {
    items = {
        { group = 'groupWeaponsAllScaledNoStone', tags = 'spearSkill,clubSkill,sledgeSkill,knuckleSkill,bladeSkill,roboticsSkill,rifleSkill,shotgunSkill,handgunSkill,machinegunSkill,bowSkill,explosivesSkill' },
        { group = 'groupArmorChests', tags = 'armorLightSkill,armorMediumSkill,armorHeavySkill' },
    },
}

LootData.groups.groupReinforcedChestT3_03 = {
    items = {
        { item = 'medicalFirstAidBandage', count = { 1, 2 }, loot_prob_template = 'high' },
        { item = 'medicalFirstAidKit', count = 1, loot_prob_template = 'low' },
    },
}

LootData.groups.groupReinforcedChestT3_04 = {
    items = {
        { group = 'groupModAllScaled', count = 1 },
    },
}

LootData.groups.groupReinforcedChestT3_05 = {
    items = {
        { group = 'booksAllScaled', tags = 'sniperProb,spearHunterProb,huntingProb,wastelandProb,batterUpProb,sledgeSagaProb,artOfMiningProb,barBrawlingProb,autoWeaponsProb,rangersProb,pistolPeteProb,enforcerProb,urbanProb,nightStalkerProb,techJunkieProb,greatHeistProb,luckyProb' },
        { group = 'skillMagazines', loot_prob_template = 'med', tags = 'riflesCSM,explosivesCSM,spearsCSM,salvageToolsCSM,shotgunsCSM,clubsCSM,sledgehammersCSM,harvestingToolsCSM,knucklesCSM,machineGunsCSM,bowsCSM,handgunsCSM,bladesCSM,roboticsCSM,medicalCSM,electricianCSM,trapsCSM,workstationCSM,repairToolsCSM,vehiclesCSM,armorCSM,foodCSM,seedCSM' },
        { group = 'groupTreasureMaps', loot_prob_template = 'low' },
    },
}

LootData.groups.groupReinforcedChestT3_06 = {
    items = {
        { group = 'groupLootChestBonusItems' },
    },
}

LootData.groups.groupReinforcedChestT3 = {
    count = 'all',
    items = {
        { group = 'groupReinforcedChestT3_01', count = 1 },
        { group = 'groupReinforcedChestT3_02', count = 1 },
        { group = 'groupReinforcedChestT3_03', count = 1 },
        { group = 'groupReinforcedChestT3_04', count = 1 },
        { group = 'groupReinforcedChestT3_05', count = 1 },
        { group = 'groupReinforcedChestT3_06', count = 1 },
        { group = 'groupHolidayGear', force_prob = true, loot_prob_template = 'low', condition = 'event(\'christmas\')' },
        { group = 'booksAllScaled', count = 1, buffs = 'buffPerkBookwormSuccess', requirements = { { class = 'RandomRoll', min_max = { 0, 100 }, operation = 'LTE', seed_type = 'Random', value = '@$perkBookwormChance' } } },
    },
}

LootData.groups.groupHardenedChestT4_01 = {
    items = {
        { group = 'groupAmmoLarge' },
    },
}

LootData.groups.groupHardenedChestT4_02 = {
    items = {
        { group = 'groupAmmoMediumNoArrow' },
    },
}

LootData.groups.groupHardenedChestT4_03 = {
    items = {
        { group = 'groupAmmoSmallNoArrow' },
    },
}

LootData.groups.groupHardenedChestT4_04 = {
    items = {
        { group = 'groupWeaponsAllScaledNoStone', tags = 'spearSkill,clubSkill,sledgeSkill,knuckleSkill,bladeSkill,roboticsSkill,rifleSkill,shotgunSkill,handgunSkill,machinegunSkill,bowSkill,explosivesSkill' },
        { group = 'groupArmorChests', tags = 'armorLightSkill,armorMediumSkill,armorHeavySkill' },
    },
}

LootData.groups.groupHardenedChestT4_05 = {
    items = {
        { item = 'medicalFirstAidBandage', count = { 1, 2 }, loot_prob_template = 'high' },
        { item = 'medicalFirstAidKit', count = 1, loot_prob_template = 'low' },
    },
}

LootData.groups.groupHardenedChestT4_06 = {
    items = {
        { group = 'groupModAllScaled', count = 1 },
    },
}

LootData.groups.groupHardenedChestT4_07 = {
    items = {
        { group = 'booksAllScaled', tags = 'sniperProb,spearHunterProb,huntingProb,wastelandProb,batterUpProb,sledgeSagaProb,artOfMiningProb,barBrawlingProb,autoWeaponsProb,rangersProb,pistolPeteProb,enforcerProb,urbanProb,nightStalkerProb,techJunkieProb,greatHeistProb,luckyProb' },
        { group = 'skillMagazines', loot_prob_template = 'med', tags = 'riflesCSM,explosivesCSM,spearsCSM,salvageToolsCSM,shotgunsCSM,clubsCSM,sledgehammersCSM,harvestingToolsCSM,knucklesCSM,machineGunsCSM,bowsCSM,handgunsCSM,bladesCSM,roboticsCSM,medicalCSM,electricianCSM,trapsCSM,workstationCSM,repairToolsCSM,vehiclesCSM,armorCSM,foodCSM,seedCSM' },
        { group = 'groupTreasureMaps', loot_prob_template = 'low' },
    },
}

LootData.groups.groupHardenedChestT4_08 = {
    items = {
        { group = 'groupLootChestBonusItems' },
    },
}

LootData.groups.groupHardenedChestT4_09 = {
    items = {
        { item = 'oldCash', count = { 100, 500 }, loot_prob_template = 'high' },
        { item = 'casinoCoin', count = { 200, 600 }, loot_prob_template = 'medHigh' },
        { item = 'resourceSilverNugget', count = { 6, 14 }, loot_prob_template = 'med' },
        { item = 'resourceGoldNugget', count = { 3, 6 }, loot_prob_template = 'medLow' },
        { item = 'resourceRawDiamond', count = { 2, 3 }, loot_prob_template = 'low' },
    },
}

LootData.groups.groupHardenedChestT4 = {
    count = 'all',
    items = {
        { group = 'groupHardenedChestT4_01', count = 1 },
        { group = 'groupHardenedChestT4_02', count = 1 },
        { group = 'groupHardenedChestT4_03', count = 1 },
        { group = 'groupHardenedChestT4_04', count = 1 },
        { group = 'groupHardenedChestT4_05', count = 1 },
        { group = 'groupHardenedChestT4_06', count = 1 },
        { group = 'groupHardenedChestT4_07', count = 1 },
        { group = 'groupHardenedChestT4_08', count = 2 },
        { group = 'groupHardenedChestT4_09', count = 1 },
        { group = 'groupHolidayGear', force_prob = true, loot_prob_template = 'low', condition = 'event(\'christmas\')' },
        { group = 'booksAllScaled', count = 1, buffs = 'buffPerkBookwormSuccess', requirements = { { class = 'RandomRoll', min_max = { 0, 100 }, operation = 'LTE', seed_type = 'Random', value = '@$perkBookwormChance' } } },
    },
}

LootData.groups.groupHardenedChestT5_01 = {
    items = {
        { group = 'groupAmmoLarge' },
    },
}

LootData.groups.groupHardenedChestT5_02 = {
    items = {
        { group = 'groupWeaponsAllScaledNoStone', tags = 'spearSkill,clubSkill,sledgeSkill,knuckleSkill,bladeSkill,roboticsSkill,rifleSkill,shotgunSkill,handgunSkill,machinegunSkill,bowSkill,explosivesSkill' },
        { group = 'groupArmorChests', tags = 'armorLightSkill,armorMediumSkill,armorHeavySkill' },
    },
}

LootData.groups.groupHardenedChestT5_03 = {
    items = {
        { item = 'medicalFirstAidKit', count = 5 },
    },
}

LootData.groups.groupHardenedChestT5_04 = {
    items = {
        { group = 'groupModAllScaled', count = 1 },
    },
}

LootData.groups.groupHardenedChestT5_05 = {
    items = {
        { group = 'booksAllScaled', tags = 'sniperProb,spearHunterProb,huntingProb,wastelandProb,batterUpProb,sledgeSagaProb,artOfMiningProb,barBrawlingProb,autoWeaponsProb,rangersProb,pistolPeteProb,enforcerProb,urbanProb,nightStalkerProb,techJunkieProb,greatHeistProb,luckyProb' },
        { group = 'skillMagazines', loot_prob_template = 'med', tags = 'riflesCSM,explosivesCSM,spearsCSM,salvageToolsCSM,shotgunsCSM,clubsCSM,sledgehammersCSM,harvestingToolsCSM,knucklesCSM,machineGunsCSM,bowsCSM,handgunsCSM,bladesCSM,roboticsCSM,medicalCSM,electricianCSM,trapsCSM,workstationCSM,repairToolsCSM,vehiclesCSM,armorCSM,foodCSM,seedCSM' },
        { group = 'groupTreasureMaps', loot_prob_template = 'low' },
    },
}

LootData.groups.groupHardenedChestT5_06 = {
    items = {
        { group = 'groupLootChestBonusItems' },
    },
}

LootData.groups.groupHardenedChestT5_07 = {
    items = {
        { item = 'oldCash', count = { 100, 500 }, loot_prob_template = 'high' },
        { item = 'casinoCoin', count = { 200, 600 }, loot_prob_template = 'medHigh' },
        { item = 'resourceSilverNugget', count = { 6, 14 }, loot_prob_template = 'med' },
        { item = 'resourceGoldNugget', count = { 3, 6 }, loot_prob_template = 'medLow' },
        { item = 'resourceRawDiamond', count = { 2, 3 }, loot_prob_template = 'low' },
        { item = 'drinkJarGrandpasForgettingElixir', count = 1, loot_prob_template = 'low' },
    },
}

LootData.groups.groupHardenedChestT5_08 = {
    items = {
        { item = 'questRewardDartTrapBundle', count = 1 },
        { item = 'questRewardBladeTrapBundle', count = 1 },
        { item = 'questRewardSecuritySystemBundle', count = 1 },
        { item = 'questRewardShotgunTurretBundle', count = 1 },
        { item = 'questRewardAutoTurretBundle', count = 1 },
        { item = 'questRewardT4FoodBundle', count = 1 },
    },
}

LootData.groups.groupHardenedChestT5 = {
    count = 'all',
    items = {
        { group = 'groupHardenedChestT5_01', count = 5 },
        { group = 'groupHardenedChestT5_02', count = 2 },
        { group = 'groupHardenedChestT5_03', count = 1 },
        { group = 'groupHardenedChestT5_04', count = 1 },
        { group = 'groupHardenedChestT5_05', count = 2 },
        { group = 'groupHardenedChestT5_06', count = 2 },
        { group = 'groupHardenedChestT5_07', count = 1 },
        { group = 'groupHardenedChestT5_08', count = 1 },
        { group = 'groupHolidayGear', force_prob = true, loot_prob_template = 'low', condition = 'event(\'christmas\')' },
        { group = 'booksAllScaled', count = 1, buffs = 'buffPerkBookwormSuccess', requirements = { { class = 'RandomRoll', min_max = { 0, 100 }, operation = 'LTE', seed_type = 'Random', value = '@$perkBookwormChance' } } },
    },
}

LootData.groups.groupInfestedT5MeleeRanged = {
    loot_quality_template = 'qualTwitchT5Template',
    items = {
        { item = 'meleeWpnSpearT3SteelSpear' },
        { item = 'meleeWpnClubT3SteelClub' },
        { item = 'meleeWpnSledgeT3SteelSledgehammer' },
        { item = 'meleeWpnKnucklesT3SteelKnuckles' },
        { item = 'meleeWpnBladeT3Machete' },
        { item = 'meleeWpnBatonT2StunBaton' },
        { item = 'meleeToolAxeT2SteelAxe' },
        { item = 'meleeToolPickT2SteelPickaxe' },
        { item = 'meleeToolShovelT2SteelShovel' },
        { item = 'meleeToolAxeT3Chainsaw' },
        { item = 'meleeToolPickT3Auger' },
        { item = 'meleeToolRepairT3Nailgun' },
        { item = 'meleeToolSalvageT3ImpactDriver' },
        { item = 'gunBowT3CompoundCrossbow' },
        { item = 'gunRifleT2LeverActionRifle' },
        { item = 'gunMGT2TacticalAR' },
        { item = 'gunShotgunT2PumpShotgun' },
        { item = 'gunHandgunT2Magnum44' },
        { item = 'gunRifleT3SniperRifle' },
        { item = 'gunExplosivesT3RocketLauncher' },
        { item = 'gunShotgunT3AutoShotgun' },
        { item = 'gunMGT3M60' },
        { item = 'gunHandgunT3SMG5' },
        { item = 'gunHandgunT3DesertVulture' },
        { item = 'gunBotT3JunkDrone' },
        { item = 'gunBotT2JunkTurret' },
        { item = 'gunBotT1JunkSledge' },
    },
}

LootData.groups.groupInfestedT1 = {
    count = 'all',
    items = {
        { group = 'groupAmmoMunitions', count = 2 },
    },
}

LootData.groups.groupInfestedT2 = {
    count = 'all',
    items = {
        { group = 'groupAmmoMunitions', count = 3 },
    },
}

LootData.groups.groupInfestedT3 = {
    count = 'all',
    items = {
        { group = 'groupAmmoMunitions', count = 3 },
        { group = 'groupAmmoLarge', count = 2 },
    },
}

LootData.groups.groupInfestedT4 = {
    count = 'all',
    items = {
        { group = 'groupAmmoMunitions', count = 4 },
        { group = 'groupAmmoLarge', count = 4 },
        { group = 'groupHardenedChestT5_08', count = 1 },
    },
}

LootData.groups.groupInfestedT5 = {
    count = 'all',
    items = {
        { group = 'groupAmmoMunitions', count = 3 },
        { group = 'groupAmmoLarge', count = 10 },
        { group = 'groupInfestedT5MeleeRanged', count = 1 },
        { group = 'groupHardenedChestT5_05', count = 2 },
        { group = 'groupHardenedChestT5_08', count = 2 },
        { group = 'booksAllScaled', count = 1, buffs = 'buffPerkBookwormSuccess', requirements = { { class = 'RandomRoll', min_max = { 0, 100 }, operation = 'LTE', seed_type = 'Random', value = '@$perkBookwormChance' } } },
    },
}

LootData.groups.groupLaundry01 = {
    count = 'all',
    items = {
        { group = 'groupArmorParts', loot_prob_template = 'high' },
        { item = 'resourceCloth', count = { 1, 5 }, loot_prob_template = 'med' },
    },
}

LootData.groups.groupLaundry02 = {
    count = 'all',
    items = {
        { item = 'resourceCloth', count = { 1, 5 }, loot_prob_template = 'high' },
        { item = 'resourceSewingKit', count = { 1, 2 }, loot_prob_template = 'low' },
        { item = 'oldCash', count = { 1, 10 }, loot_prob_template = 'veryLow' },
        { item = 'casinoCoin', count = { 1, 10 }, loot_prob_template = 'veryLow' },
    },
}

LootData.groups.groupLaundry03 = {
    items = {
        { group = 'groupAllClothing' },
    },
}

LootData.groups.groupLaundry = {
    count = 'all',
    items = {
        { group = 'groupLaundry01', count = 1 },
        { group = 'groupLaundry03', force_prob = true, loot_prob_template = 'med' },
        { group = 'groupLaundry02', force_prob = true, loot_prob_template = 'veryLow' },
    },
}

LootData.groups.groupDesks01 = {
    items = {
        { group = 'groupArmorParts', loot_prob_template = 'high', tags = 'armorLightSkill,armorMediumSkill,armorHeavySkill' },
        { group = 'groupJunkNoBMats', loot_prob_template = 'med' },
        { group = 'booksAllScaled', loot_prob_template = 'low', tags = 'sniperProb,spearHunterProb,huntingProb,wastelandProb,batterUpProb,sledgeSagaProb,artOfMiningProb,barBrawlingProb,autoWeaponsProb,rangersProb,pistolPeteProb,enforcerProb,urbanProb,nightStalkerProb,techJunkieProb,greatHeistProb,luckyProb' },
        { group = 'skillMagazines', loot_prob_template = 'low', tags = 'riflesCSM,explosivesCSM,spearsCSM,salvageToolsCSM,shotgunsCSM,clubsCSM,sledgehammersCSM,harvestingToolsCSM,knucklesCSM,machineGunsCSM,bowsCSM,handgunsCSM,bladesCSM,roboticsCSM,medicalCSM,electricianCSM,trapsCSM,workstationCSM,repairToolsCSM,vehiclesCSM,armorCSM,foodCSM,seedCSM' },
        { group = 'groupAmmoSmall', loot_prob_template = 'veryLow', tags = 'ammo9mm,ammo44Mag,ammo762mm,ammoShells' },
    },
}

LootData.groups.groupDesks02 = {
    items = {
        { group = 'groupMedicalCommon', loot_prob_template = 'high', tags = 'medicalSkill' },
        { group = 'foodCandy', loot_prob_template = 'low' },
        { item = 'meleeToolFlashlight02', loot_prob_template = 'veryLow' },
        { item = 'modArmorCigar', loot_prob_template = 'veryLow' },
        { item = 'gunHandgunT1Pistol', loot_prob_template = 'veryLow' },
    },
}

LootData.groups.groupDesks = {
    count = 'all',
    items = {
        { group = 'groupDesks01', count = 1 },
        { group = 'groupDesks02', force_prob = true, loot_prob_template = 'lower' },
    },
}

LootData.groups.groupLuggage01 = {
    items = {
        { group = 'groupArmorParts', tags = 'armorLightSkill,armorMediumSkill,armorHeavySkill' },
        { group = 'skillMagazines', loot_prob_template = 'low', tags = 'riflesCSM,explosivesCSM,spearsCSM,salvageToolsCSM,shotgunsCSM,clubsCSM,sledgehammersCSM,harvestingToolsCSM,knucklesCSM,machineGunsCSM,bowsCSM,handgunsCSM,bladesCSM,roboticsCSM,medicalCSM,electricianCSM,trapsCSM,workstationCSM,repairToolsCSM,vehiclesCSM,armorCSM,foodCSM,seedCSM' },
    },
}

LootData.groups.groupLuggage02 = {
    items = {
        { group = 'groupFoodCommon', loot_prob_template = 'low', tags = 'foodSkill' },
        { group = 'groupDrinksCommon', loot_prob_template = 'medHigh', tags = 'foodSkill' },
        { group = 'groupArmorScaled', loot_prob_template = 'med', tags = 'armorLightSkill,armorMediumSkill,armorHeavySkill' },
        { group = 'groupMedicalCommon', loot_prob_template = 'medLow', tags = 'medicalSkill' },
        { group = 'booksAllScaled', loot_prob_template = 'low', tags = 'sniperProb,spearHunterProb,huntingProb,wastelandProb,batterUpProb,sledgeSagaProb,artOfMiningProb,barBrawlingProb,autoWeaponsProb,rangersProb,pistolPeteProb,enforcerProb,urbanProb,nightStalkerProb,techJunkieProb,greatHeistProb,luckyProb' },
        { group = 'skillMagazines', loot_prob_template = 'low', tags = 'riflesCSM,explosivesCSM,spearsCSM,salvageToolsCSM,shotgunsCSM,clubsCSM,sledgehammersCSM,harvestingToolsCSM,knucklesCSM,machineGunsCSM,bowsCSM,handgunsCSM,bladesCSM,roboticsCSM,medicalCSM,electricianCSM,trapsCSM,workstationCSM,repairToolsCSM,vehiclesCSM,armorCSM,foodCSM,seedCSM' },
        { group = 'groupAmmoSmall', loot_prob_template = 'veryLow', tags = 'ammo9mm,ammo44Mag,ammo762mm,ammoShells' },
    },
}

LootData.groups.groupLuggage = {
    count = 'all',
    items = {
        { group = 'groupLuggage01', count = 1 },
        { group = 'groupLuggage02', force_prob = true, loot_prob_template = 'veryLow' },
        { group = 'booksAllScaled', count = 1, buffs = 'buffPerkBookwormSuccess', requirements = { { class = 'RandomRoll', min_max = { 0, 100 }, operation = 'LTE', seed_type = 'Random', value = '@$perkBookwormChance' } } },
    },
}

LootData.groups.groupNightstand01 = {
    items = {
        { group = 'groupArmorParts', loot_prob_template = 'high', tags = 'armorLightSkill,armorMediumSkill,armorHeavySkill' },
        { group = 'groupJunkNoBMats', loot_prob_template = 'low' },
    },
}

LootData.groups.groupNightstand02 = {
    items = {
        { group = 'groupMedicalCommon', loot_prob_template = 'low', tags = 'medicalSkill' },
        { group = 'groupAmmoSmall', loot_prob_template = 'low', tags = 'ammo9mm,ammo44Mag,ammo762mm,ammoShells' },
        { item = 'oldCash', count = { 1, 20 }, loot_prob_template = 'low' },
        { item = 'gunHandgunT1Pistol', loot_prob_template = 'veryLow' },
    },
}

LootData.groups.groupNightstand = {
    count = 'all',
    items = {
        { group = 'groupNightstand01', count = 1 },
        { group = 'groupNightstand02', force_prob = true, loot_prob_template = 'veryLow' },
    },
}

LootData.groups.groupLocker01 = {
    items = {
        { group = 'groupArmorParts', loot_prob_template = 'high', tags = 'armorLightSkill,armorMediumSkill,armorHeavySkill' },
        { group = 'groupArmorScaled', loot_prob_template = 'low', tags = 'armorLightSkill,armorMediumSkill,armorHeavySkill' },
        { group = 'groupJunkNoBMats', loot_prob_template = 'med' },
    },
}

LootData.groups.groupLocker02 = {
    items = {
        { group = 'groupWeaponsAllScaled', loot_prob_template = 'low', tags = 'spearSkill,clubSkill,sledgeSkill,knuckleSkill,bladeSkill,roboticsSkill,rifleSkill,shotgunSkill,handgunSkill,machinegunSkill,bowSkill,explosivesSkill' },
        { group = 'groupWeaponModsScaled', loot_prob_template = 'med' },
        { group = 'groupToolsTiered', loot_prob_template = 'low', tags = 'harvestingSkill,salvagingSkill' },
        { group = 'booksAllScaled', loot_prob_template = 'veryLow', tags = 'sniperProb,spearHunterProb,huntingProb,wastelandProb,batterUpProb,sledgeSagaProb,artOfMiningProb,barBrawlingProb,autoWeaponsProb,rangersProb,pistolPeteProb,enforcerProb,urbanProb,nightStalkerProb,techJunkieProb,greatHeistProb,luckyProb' },
        { group = 'skillMagazines', loot_prob_template = 'low', tags = 'riflesCSM,explosivesCSM,spearsCSM,salvageToolsCSM,shotgunsCSM,clubsCSM,sledgehammersCSM,harvestingToolsCSM,knucklesCSM,machineGunsCSM,bowsCSM,handgunsCSM,bladesCSM,roboticsCSM,medicalCSM,electricianCSM,trapsCSM,workstationCSM,repairToolsCSM,vehiclesCSM,armorCSM,foodCSM,seedCSM' },
        { group = 'foodCandy', loot_prob_template = 'low' },
    },
}

LootData.groups.groupLocker = {
    count = 'all',
    items = {
        { group = 'groupLocker01', count = 1 },
        { group = 'groupLocker02', force_prob = true, loot_prob_template = 'lower' },
    },
}

LootData.groups.groupCloset01 = {
    items = {
        { group = 'groupArmorParts', loot_prob_template = 'high' },
    },
}

LootData.groups.groupCloset02 = {
    items = {
        { group = 'groupArmorScaled', loot_prob_template = 'low' },
    },
}

LootData.groups.groupCloset = {
    count = 'all',
    items = {
        { group = 'groupCloset01', count = 1 },
        { group = 'groupCloset02', force_prob = true, loot_prob_template = 'low' },
    },
}

LootData.groups.groupCooler01 = {
    items = {
        { group = 'groupFoodCommon', loot_prob_template = 'low' },
        { group = 'groupFoodUncommon', loot_prob_template = 'low' },
        { group = 'groupFoodRare', loot_prob_template = 'veryLow' },
        { group = 'groupDrinksCommon', loot_prob_template = 'high' },
        { group = 'groupDrinksUncommon', loot_prob_template = 'low' },
        { group = 'groupDrinksRare', loot_prob_template = 'veryLow' },
    },
}

LootData.groups.groupCooler02 = {
    items = {
        { group = 'groupIngredientsCommon', loot_prob_template = 'med' },
        { group = 'groupFoodTrashUncommon', loot_prob_template = 'med' },
    },
}

LootData.groups.groupCooler = {
    count = 'all',
    items = {
        { group = 'groupCooler01', count = 1 },
        { group = 'groupCooler02', force_prob = true, loot_prob_template = 'med' },
    },
}

LootData.groups.groupCoolerMedical01 = {
    items = {
        { item = 'foodRottingFlesh', count = { 3, 6 } },
    },
}

LootData.groups.groupCoolerMedical02 = {
    items = {
        { group = 'groupMedicalPileMed' },
        { item = 'medicalSkillMagazine', count = 1, buffs = 'buffPerkBookwormSuccess', requirements = { { class = 'RandomRoll', min_max = { 0, 100 }, operation = 'LTE', seed_type = 'Random', value = '@$perkBookwormChance' } } },
    },
}

LootData.groups.groupCoolerMedical = {
    count = 'all',
    items = {
        { group = 'groupCoolerMedical01', count = 1 },
        { group = 'groupCoolerMedical02', force_prob = true, loot_prob_template = 'low' },
    },
}

LootData.groups.groupOven01 = {
    items = {
        { item = 'toolCookingPot', loot_prob_template = 'veryLow', random_durability = false },
        { item = 'toolCookingGrill', loot_prob_template = 'veryLow', random_durability = false },
        { item = 'resourceCoal', count = { 10, 20 }, loot_prob_template = 'med' },
        { item = 'foodRottingFlesh', count = { 1, 3 }, loot_prob_template = 'medLow' },
        { item = 'foodCharredMeat', count = { 1, 2 }, loot_prob_template = 'low' },
    },
}

LootData.groups.groupOven02 = {
    items = {
        { group = 'groupFoodCommon', loot_prob_template = 'low' },
        { group = 'groupFoodUncommon', loot_prob_template = 'low' },
        { group = 'groupIngredientsCommon', loot_prob_template = 'high' },
    },
}

LootData.groups.groupOven = {
    count = 'all',
    items = {
        { group = 'groupOven01', count = 1 },
        { group = 'groupOven02', force_prob = true, loot_prob_template = 'veryLow' },
    },
}

LootData.groups.groupHiddenStash01 = {
    items = {
        { group = 'groupAmmoPileLarge', loot_prob_template = 'med', tags = 'ammo9mm,ammo44Mag,ammo762mm,ammoShells' },
        { group = 'groupModAllScaled', loot_prob_template = 'med' },
        { group = 'booksAllScaled', loot_prob_template = 'med', tags = 'sniperProb,spearHunterProb,huntingProb,wastelandProb,batterUpProb,sledgeSagaProb,artOfMiningProb,barBrawlingProb,autoWeaponsProb,rangersProb,pistolPeteProb,enforcerProb,urbanProb,nightStalkerProb,techJunkieProb,greatHeistProb,luckyProb' },
        { group = 'skillMagazines', loot_prob_template = 'high', tags = 'riflesCSM,explosivesCSM,spearsCSM,salvageToolsCSM,shotgunsCSM,clubsCSM,sledgehammersCSM,harvestingToolsCSM,knucklesCSM,machineGunsCSM,bowsCSM,handgunsCSM,bladesCSM,roboticsCSM,medicalCSM,electricianCSM,trapsCSM,workstationCSM,repairToolsCSM,vehiclesCSM,armorCSM,foodCSM,seedCSM' },
    },
}

LootData.groups.groupHiddenStash02 = {
    items = {
        { group = 'groupWeaponsAllScaledNoStone', loot_prob_template = 'med', tags = 'spearSkill,clubSkill,sledgeSkill,knuckleSkill,bladeSkill,roboticsSkill,rifleSkill,shotgunSkill,handgunSkill,machinegunSkill,bowSkill,explosivesSkill' },
        { group = 'groupArmorChests', loot_prob_template = 'med', tags = 'armorLightSkill,armorMediumSkill,armorHeavySkill' },
        { group = 'booksRareOnlyScaled', loot_prob_template = 'med' },
        { group = 'groupValuablesLarge', loot_prob_template = 'med' },
        { item = 'workstationSkillMagazine', count = 1, loot_prob_template = 'med' },
        { group = 'workstationToolsScaled', loot_prob_template = 'low' },
        { item = 'plantedGraceCorn1Schematic', loot_prob_template = 'veryLow' },
    },
}

LootData.groups.groupHiddenStash = {
    count = 'all',
    items = {
        { group = 'groupHiddenStash01', count = 1 },
        { group = 'groupHiddenStash02', force_prob = true, loot_prob_template = 'med' },
        { group = 'groupHolidayGear', force_prob = true, loot_prob_template = 'low', condition = 'event(\'christmas\')' },
        { group = 'booksAllScaled', count = 1, buffs = 'buffPerkBookwormSuccess', requirements = { { class = 'RandomRoll', min_max = { 0, 100 }, operation = 'LTE', seed_type = 'Random', value = '@$perkBookwormChance' } } },
    },
}

LootData.groups.groupPaintStuff = {
    count = 'all',
    items = {
        { item = 'meleeToolPaintTool' },
        { group = 'dyes' },
    },
}

LootData.groups.groupConstructionCrate01 = {
    items = {
        { item = 'resourceWood', count = { 50, 200 }, loot_prob_template = 'med' },
        { item = 'resourceNail', count = { 15, 30 }, loot_prob_template = 'med' },
        { item = 'resourceScrapIron', count = { 100, 200 }, loot_prob_template = 'med' },
        { item = 'frameShapes:VariantHelper', count = { 10, 20 }, loot_prob_template = 'med' },
        { item = 'resourceGlue', count = { 5, 10 }, loot_prob_template = 'low' },
        { item = 'resourceAcid', count = 1, loot_prob_template = 'low' },
        { group = 'groupPaintStuff', loot_prob_template = 'low' },
        { item = 'resourceDuctTape', count = { 3, 10 }, loot_prob_template = 'veryLow' },
    },
}

LootData.groups.groupConstructionCrate02 = {
    items = {
        { item = 'meleeToolWireTool', loot_prob_template = 'med' },
        { group = 'groupElectricalDevices', loot_prob_template = 'med', tags = 'electricianSkill' },
        { item = 'resourceForgedSteel', count = { 5, 10 }, loot_prob_template = 'medLow' },
        { item = 'resourceForgedIron', count = { 5, 10 }, loot_prob_template = 'medLow' },
        { group = 'groupToolsTiered', loot_prob_template = 'medLow', tags = 'harvestingSkill,salvagingSkill' },
        { item = 'workstationSkillMagazine', loot_prob_template = 'med' },
        { group = 'workstationToolsScaled', loot_prob_template = 'low' },
    },
}

LootData.groups.groupConstructionCrate = {
    count = 'all',
    items = {
        { group = 'groupConstructionCrate01', count = 1 },
        { group = 'groupConstructionCrate02', force_prob = true, loot_prob_template = 'med' },
        { item = 'workstationSkillMagazine', count = 1, buffs = 'buffPerkBookwormSuccess', requirements = { { class = 'RandomRoll', min_max = { 0, 100 }, operation = 'LTE', seed_type = 'Random', value = '@$perkBookwormChance' } } },
    },
}

LootData.groups.airdropfood = {
    items = {
        { group = 'cannedfood', tags = 'foodSkill' },
        { item = 'foodGrilledMeat' },
        { item = 'foodBaconAndEggs' },
        { item = 'foodBlueberryPie' },
        { item = 'foodVegetableStew' },
        { item = 'foodMeatStew', loot_prob_template = 'low' },
        { item = 'foodShamChowder', loot_prob_template = 'low' },
        { item = 'foodHoboStew', loot_prob_template = 'low' },
        { item = 'foodCornOnTheCob', count = { 2, 4 } },
        { item = 'foodBakedPotato', count = { 2, 4 } },
        { item = 'foodCornBread', count = { 2, 4 } },
    },
}

LootData.groups.airdropdrink = {
    items = {
        { item = 'drinkJarBoiledWater' },
        { item = 'drinkJarGoldenRodTea' },
        { item = 'drinkJarRedTea' },
        { item = 'drinkJarCoffee' },
        { item = 'drinkJarYuccaJuice' },
    },
}

LootData.groups.airdropfooddrink = {
    count = 'all',
    items = {
        { group = 'airdropfood', count = 1 },
        { group = 'airdropdrink', count = 1 },
    },
}

LootData.groups.airdropMedicine = {
    items = {
        { item = 'drugPainkillers', count = 1 },
        { item = 'resourceSewingKit', count = { 1, 2 } },
        { item = 'medicalFirstAidBandage', count = 1 },
        { item = 'medicalFirstAidKit', count = 1 },
        { item = 'toolBeaker', loot_prob_template = 'low' },
        { item = 'medicalPlasterCast', count = 1 },
        { item = 'drugVitamins', count = 1 },
        { item = 'drugSteroids', count = 1 },
        { item = 'foodHoney', count = 1 },
        { item = 'drugHerbalAntibiotics', count = 1 },
        { item = 'drugAntibiotics', count = 1 },
    },
}

LootData.groups.groupAirDropT1Bundles = {
    items = {
        { group = 'groupQuestT1Books', tags = 'sniperProb,spearHunterProb,huntingProb,wastelandProb,batterUpProb,sledgeSagaProb,artOfMiningProb,barBrawlingProb,autoWeaponsProb,rangersProb,pistolPeteProb,enforcerProb,urbanProb,nightStalkerProb,techJunkieProb,greatHeistProb,luckyProb' },
        { group = 'groupQuestT1MeleeMods' },
        { group = 'groupQuestT1RangedMods' },
        { group = 'groupQuestFarmPlotsT1' },
        { group = 'groupQuestT0Firearms', tags = 'rifleSkill,shotgunSkill,handgunSkill,machinegunSkill' },
        { group = 'groupQuestWrench', tags = 'harvestingSkill' },
        { group = 'groupQuestClawHammer', tags = 'repairingSkill' },
        { group = 'groupQuestWoodShapes' },
    },
}

LootData.groups.groupAirDropT2Bundles = {
    items = {
        { group = 'groupQuestAmmoCraftingBundle' },
        { group = 'groupQuestT2MeleeMods' },
        { group = 'groupQuestT2RangedMods' },
        { group = 'groupQuestFarmPlotsT2' },
        { group = 'groupQuestT1Firearms', tags = 'rifleSkill,shotgunSkill,handgunSkill,machinegunSkill' },
        { group = 'groupQuestNailgun', tags = 'repairingSkill' },
        { group = 'groupQuestForgedIron' },
        { group = 'groupQuestCobblestoneShapes' },
        { group = 'groupQuestLockPicks' },
    },
}

LootData.groups.groupAirDropT3Bundles = {
    items = {
        { group = 'groupQuestT3MeleeMods' },
        { group = 'groupQuestT3RangedMods' },
        { group = 'groupQuestFarmPlotsT3' },
        { group = 'groupQuestT2Firearms', tags = 'rifleSkill,shotgunSkill,handgunSkill,machinegunSkill' },
        { group = 'groupQuestTimedCharges' },
    },
}

LootData.groups.groupAirDropT4Bundles = {
    items = {
        { group = 'groupQuestT3MeleeMods' },
        { group = 'groupQuestT3RangedMods' },
        { group = 'groupQuestT3Firearms', tags = 'rifleSkill,shotgunSkill,handgunSkill,machinegunSkill' },
        { group = 'groupQuestConcreteShapes' },
    },
}

LootData.groups.groupAirDropT5Bundles = {
    items = {
        { group = 'groupQuestAmmoCraftingBundle' },
        { group = 'groupQuestT3MeleeMods' },
        { group = 'groupQuestT3RangedMods' },
        { group = 'groupQuestForgedSteel' },
        { group = 'groupQuestT3Firearms', tags = 'rifleSkill,shotgunSkill,handgunSkill,machinegunSkill' },
        { group = 'groupQuestSteelShapes' },
    },
}

LootData.groups.groupAirDrop01 = {
    items = {
        { group = 'groupAirDropT1Bundles', loot_prob_template = 'ProbT0' },
        { group = 'groupAirDropT2Bundles', loot_prob_template = 'ProbT1' },
        { group = 'groupAirDropT3Bundles', loot_prob_template = 'ProbT2' },
        { group = 'groupAirDropT4Bundles', loot_prob_template = 'ProbT3' },
        { group = 'groupAirDropT5Bundles', loot_prob_template = 'ProbT3' },
    },
}

LootData.groups.groupAirDrop02 = {
    items = {
        { group = 'airdropfooddrink', count = 1, tags = 'foodSkill' },
        { group = 'airdropMedicine', count = { 1, 2 }, tags = 'medicalSkill' },
    },
}

LootData.groups.groupAirDrop03 = {
    items = {
        { group = 'groupToolsTiered', tags = 'harvestingSkill,salvagingSkill' },
        { group = 'groupAmmoLarge', tags = 'ammo9mm,ammo44Mag,ammo762mm,ammoShells' },
        { group = 'groupArmorScaled', tags = 'armorLightSkill,armorMediumSkill,armorHeavySkill' },
        { group = 'groupWeaponsAllScaled', tags = 'spearSkill,clubSkill,sledgeSkill,knuckleSkill,bladeSkill,roboticsSkill,rifleSkill,shotgunSkill,handgunSkill,machinegunSkill,bowSkill,explosivesSkill' },
        { group = 'groupModAllScaled' },
        { group = 'skillMagazines', tags = 'riflesCSM,explosivesCSM,spearsCSM,salvageToolsCSM,shotgunsCSM,clubsCSM,sledgehammersCSM,harvestingToolsCSM,knucklesCSM,machineGunsCSM,bowsCSM,handgunsCSM,bladesCSM,roboticsCSM,medicalCSM,electricianCSM,trapsCSM,workstationCSM,repairToolsCSM,vehiclesCSM,armorCSM,foodCSM,seedCSM' },
        { group = 'booksAllScaled', tags = 'sniperProb,spearHunterProb,huntingProb,wastelandProb,batterUpProb,sledgeSagaProb,artOfMiningProb,barBrawlingProb,autoWeaponsProb,rangersProb,pistolPeteProb,enforcerProb,urbanProb,nightStalkerProb,techJunkieProb,greatHeistProb,luckyProb' },
        { group = 'booksRareOnlyScaled' },
        { item = 'workstationSkillMagazine' },
        { item = 'plantedGraceCorn1Schematic', loot_prob_template = 'veryLow' },
    },
}

LootData.groups.groupAirDrop = {
    count = 'all',
    items = {
        { item = 'questRewardT1SkillMagazineBundle', count = 1 },
        { group = 'groupAirDrop01', count = 1 },
        { group = 'groupAirDrop02', count = 1 },
        { group = 'groupAirDrop03', count = 1 },
        { group = 'booksAllScaled', count = 1, buffs = 'buffPerkBookwormSuccess', requirements = { { class = 'RandomRoll', min_max = { 0, 100 }, operation = 'LTE', seed_type = 'Random', value = '@$perkBookwormChance' } } },
    },
}

LootData.groups.groupCoffins01 = {
    items = {
        { item = 'foodRottingFlesh', count = { 3, 5 } },
        { item = 'resourceBone', count = { 3, 5 }, loot_prob_template = 'medLow' },
    },
}

LootData.groups.groupCoffins02 = {
    items = {
        { group = 'groupArmorParts', count = 1 },
    },
}

LootData.groups.groupCoffins03 = {
    items = {
        { item = 'oldCash', count = { 5, 20 }, loot_prob_template = 'low' },
        { item = 'casinoCoin', count = { 5, 10 }, loot_prob_template = 'veryLow' },
        { item = 'resourceSilverNugget', count = { 1, 2 }, loot_prob_template = 'veryLow' },
        { item = 'resourceGoldNugget', count = { 1, 2 }, loot_prob_template = 'veryLow' },
    },
}

LootData.groups.groupCoffins = {
    count = 'all',
    items = {
        { group = 'groupCoffins01', count = 1 },
        { group = 'groupCoffins02', count = 1, force_prob = true, loot_prob_template = 'med' },
        { group = 'groupCoffins03', count = 1, force_prob = true, loot_prob_template = 'veryLow' },
    },
}

LootData.groups.groupCaskets01 = {
    items = {
        { item = 'foodRottingFlesh', count = { 3, 5 } },
        { item = 'resourceBone', count = { 3, 5 }, loot_prob_template = 'medLow' },
    },
}

LootData.groups.groupCaskets02 = {
    items = {
        { group = 'groupArmorParts', count = 1 },
    },
}

LootData.groups.groupCaskets03 = {
    items = {
        { item = 'oldCash', count = { 5, 20 }, loot_prob_template = 'low' },
        { item = 'casinoCoin', count = { 5, 10 }, loot_prob_template = 'veryLow' },
        { item = 'resourceSilverNugget', count = { 1, 2 }, loot_prob_template = 'veryLow' },
        { item = 'resourceGoldNugget', count = { 1, 2 }, loot_prob_template = 'veryLow' },
    },
}

LootData.groups.groupCaskets = {
    count = 'all',
    items = {
        { group = 'groupCaskets01', count = 1 },
        { group = 'groupCaskets02', count = 1, force_prob = true, loot_prob_template = 'med' },
        { group = 'groupCaskets03', count = 1, force_prob = true, loot_prob_template = 'veryLow' },
    },
}

LootData.groups.twitch_tier0ammo = {
    count = 1,
    items = {
        { item = 'ammo9mmBulletBall', count = { 15, 35 } },
        { item = 'ammo762mmBulletBall', count = { 25, 50 } },
        { item = 'ammoShotgunShell', count = { 8, 15 } },
        { item = 'ammoCrossbowBoltIron', count = { 8, 15 }, prob = 0.8 },
    },
}

LootData.groups.twitch_tier1ammo = {
    count = 1,
    items = {
        { item = 'ammo9mmBulletBall', count = { 25, 50 } },
        { item = 'ammo762mmBulletBall', count = { 50, 75 } },
        { item = 'ammoShotgunShell', count = { 15, 30 } },
        { item = 'ammoCrossbowBoltIron', count = { 15, 30 }, prob = 0.8 },
    },
}

LootData.groups.twitch_tier2ammo = {
    count = 1,
    items = {
        { item = 'ammo9mmBulletBall', count = { 50, 75 } },
        { item = 'ammo762mmBulletBall', count = { 75, 100 } },
        { item = 'ammoShotgunShell', count = { 30, 45 } },
        { item = 'ammo44MagnumBulletBall', count = { 50, 75 } },
    },
}

LootData.groups.twitch_tier3ammo = {
    count = 1,
    items = {
        { item = 'ammo9mmBulletBall', count = { 50, 75 } },
        { item = 'ammo762mmBulletBall', count = { 75, 100 } },
        { item = 'ammoShotgunShell', count = { 30, 45 } },
        { item = 'ammo44MagnumBulletBall', count = { 50, 75 } },
        { item = 'ammoCrossbowBoltIron', count = { 15, 30 }, prob = 0.8 },
    },
}

LootData.groups.twitch_ammo0 = {
    count = 'all',
    items = {
        { group = 'twitch_tier0ammo' },
        { group = 'twitch_tier0ammo' },
    },
}

LootData.groups.twitch_ammo1 = {
    count = 'all',
    items = {
        { group = 'twitch_tier1ammo' },
        { group = 'twitch_tier1ammo' },
    },
}

LootData.groups.twitch_ammo2 = {
    count = 'all',
    items = {
        { group = 'twitch_tier2ammo' },
        { group = 'twitch_tier2ammo' },
    },
}

LootData.groups.twitch_ammo3 = {
    count = 'all',
    items = {
        { group = 'twitch_tier3ammo' },
        { group = 'twitch_tier3ammo' },
    },
}

LootData.groups.twitch_762ammo = {
    count = 'all',
    items = {
        { item = 'ammo762mmBulletBall', count = { 150, 200 } },
    },
}

LootData.groups.twitch_9mmammo = {
    count = 'all',
    items = {
        { item = 'ammo9mmBulletBall', count = { 100, 150 } },
    },
}

LootData.groups.twitch_shotgunammo = {
    count = 'all',
    items = {
        { item = 'ammoShotgunShell', count = { 60, 90 } },
    },
}

LootData.groups.twitch_44magnumammo = {
    count = 'all',
    items = {
        { item = 'ammo44MagnumBulletBall', count = { 100, 150 } },
    },
}

LootData.groups.twitch_specialarrows = {
    count = 1,
    items = {
        { item = 'ammoArrowSteelAP', count = { 10, 20 } },
        { item = 'ammoArrowFlaming', count = { 10, 20 } },
        { item = 'ammoArrowExploding', count = { 5, 10 } },
        { item = 'ammoCrossbowBoltSteelAP', count = { 10, 20 } },
        { item = 'ammoCrossbowBoltFlaming', count = { 10, 20 } },
        { item = 'ammoCrossbowBoltExploding', count = { 5, 10 } },
    },
}

LootData.groups.twitch_specialammo = {
    count = 1,
    items = {
        { item = 'ammo9mmBulletHP', count = { 25, 50 } },
        { item = 'ammo9mmBulletAP', count = { 25, 50 } },
        { item = 'ammo44MagnumBulletHP', count = { 25, 50 } },
        { item = 'ammo44MagnumBulletAP', count = { 25, 50 } },
        { item = 'ammo762mmBulletHP', count = { 50, 75 } },
        { item = 'ammo762mmBulletAP', count = { 50, 75 } },
        { item = 'ammoShotgunSlug', count = { 15, 30 } },
        { item = 'ammoShotgunBreachingSlug', count = { 15, 30 } },
        { item = 'ammoRocketHE', count = { 1, 5 } },
    },
}

LootData.groups.twitch_ammospecial0 = {
    count = 'all',
    items = {
        { group = 'twitch_specialarrows' },
        { group = 'twitch_specialarrows' },
    },
}

LootData.groups.twitch_ammospecial1 = {
    count = 'all',
    items = {
        { group = 'twitch_specialammo' },
        { group = 'twitch_specialammo' },
    },
}

LootData.groups.twitch_reward_tier0ammo = {
    count = 1,
    items = {
        { item = 'ammo9mmBulletBall', count = { 30, 70 } },
        { item = 'ammo762mmBulletBall', count = { 50, 100 } },
        { item = 'ammoShotgunShell', count = { 16, 30 } },
    },
}

LootData.groups.twitch_reward_tier1ammo = {
    count = 1,
    items = {
        { item = 'ammo9mmBulletBall', count = { 50, 100 } },
        { item = 'ammo762mmBulletBall', count = { 100, 150 } },
        { item = 'ammoShotgunShell', count = { 30, 60 } },
    },
}

LootData.groups.twitch_reward_tier2ammo = {
    count = 1,
    items = {
        { item = 'ammo9mmBulletBall', count = { 100, 150 } },
        { item = 'ammo762mmBulletBall', count = { 150, 200 } },
        { item = 'ammoShotgunShell', count = { 60, 90 } },
        { item = 'ammo44MagnumBulletBall', count = { 100, 150 } },
    },
}

LootData.groups.twitch_reward_tier3ammo = {
    count = 1,
    items = {
        { item = 'ammo9mmBulletBall', count = { 150, 200 } },
        { item = 'ammo762mmBulletBall', count = { 200, 250 } },
        { item = 'ammoShotgunShell', count = { 90, 120 } },
        { item = 'ammo44MagnumBulletBall', count = { 150, 200 } },
    },
}

LootData.groups.twitch_reward_ammo0 = {
    count = 'all',
    items = {
        { group = 'twitch_reward_tier0ammo' },
        { group = 'twitch_reward_tier0ammo' },
    },
}

LootData.groups.twitch_reward_ammo1 = {
    count = 'all',
    items = {
        { group = 'twitch_reward_tier1ammo' },
        { group = 'twitch_reward_tier1ammo' },
    },
}

LootData.groups.twitch_reward_ammo2 = {
    count = 'all',
    items = {
        { group = 'twitch_reward_tier2ammo' },
        { group = 'twitch_reward_tier2ammo' },
    },
}

LootData.groups.twitch_reward_ammo3 = {
    count = 'all',
    items = {
        { group = 'twitch_reward_tier3ammo' },
        { group = 'twitch_reward_tier3ammo' },
    },
}

LootData.groups.twitch_reward_specialammo = {
    count = 1,
    items = {
        { item = 'ammo9mmBulletHP', count = { 50, 100 } },
        { item = 'ammo9mmBulletAP', count = { 50, 100 } },
        { item = 'ammo44MagnumBulletHP', count = { 50, 100 } },
        { item = 'ammo44MagnumBulletAP', count = { 50, 100 } },
        { item = 'ammo762mmBulletHP', count = { 100, 150 } },
        { item = 'ammo762mmBulletAP', count = { 100, 150 } },
        { item = 'ammoShotgunSlug', count = { 30, 60 } },
        { item = 'ammoShotgunBreachingSlug', count = { 30, 60 } },
        { item = 'ammoRocketHE', count = { 1, 5 } },
    },
}

LootData.groups.twitch_reward_ammospecial1 = {
    count = 'all',
    items = {
        { group = 'twitch_reward_specialammo' },
        { group = 'twitch_reward_specialammo' },
    },
}

LootData.groups.twitch_tier0melee = {
    count = 1,
    items = {
        { item = 'meleeWpnClubT0WoodenClub', random_durability = false },
        { item = 'meleeWpnSledgeT0StoneSledgehammer', random_durability = false },
        { item = 'meleeWpnKnucklesT0LeatherKnuckles', random_durability = false },
        { item = 'meleeWpnBladeT0BoneKnife', random_durability = false },
        { item = 'meleeWpnSpearT0StoneSpear', random_durability = false },
        { item = 'meleeWpnBatonT0PipeBaton', random_durability = false },
    },
}

LootData.groups.twitch_tier1melee = {
    count = 1,
    items = {
        { item = 'meleeWpnClubT1BaseballBat', random_durability = false },
        { item = 'meleeWpnSledgeT1IronSledgehammer', random_durability = false },
        { item = 'meleeWpnKnucklesT1IronKnuckles', random_durability = false },
        { item = 'meleeWpnBladeT1HuntingKnife', random_durability = false },
        { item = 'meleeWpnSpearT1IronSpear', random_durability = false },
    },
}

LootData.groups.twitch_tier2melee = {
    count = 1,
    items = {
        { item = 'meleeWpnClubT3SteelClub', random_durability = false },
        { item = 'meleeWpnSledgeT3SteelSledgehammer', random_durability = false },
        { item = 'meleeWpnKnucklesT3SteelKnuckles', random_durability = false },
        { item = 'meleeWpnBladeT3Machete', random_durability = false },
        { item = 'meleeWpnBatonT2StunBaton', random_durability = false },
        { item = 'meleeWpnSpearT3SteelSpear', random_durability = false },
    },
}

LootData.groups.twitch_tier0pistol = {
    count = 'all',
    items = {
        { item = 'gunHandgunT0PipePistol', random_durability = false },
        { item = 'ammo9mmBulletBall', count = { 15, 30 } },
    },
}

LootData.groups.twitch_tier0machinegun = {
    count = 'all',
    items = {
        { item = 'gunMGT0PipeMachineGun', random_durability = false },
        { item = 'ammo762mmBulletBall', count = { 15, 30 } },
    },
}

LootData.groups.twitch_tier0shotgun = {
    count = 'all',
    items = {
        { item = 'gunShotgunT0PipeShotgun', random_durability = false },
        { item = 'ammoShotgunShell', count = { 6, 15 } },
    },
}

LootData.groups.twitch_tier0rifle = {
    count = 'all',
    items = {
        { item = 'gunRifleT0PipeRifle', random_durability = false },
        { item = 'ammo762mmBulletBall', count = { 6, 15 } },
    },
}

LootData.groups.twitch_bowarrow = {
    count = 'all',
    items = {
        { item = 'gunBowT0PrimitiveBow', random_durability = false },
        { item = 'ammoArrowIron', count = { 15, 30 } },
    },
}

LootData.groups.twitch_tier0ranged = {
    count = 1,
    items = {
        { group = 'twitch_tier0pistol', tags = 'handgunSkill' },
        { group = 'twitch_tier0machinegun', tags = 'machinegunSkill' },
        { group = 'twitch_tier0shotgun', tags = 'shotgunSkill' },
        { group = 'twitch_tier0rifle', tags = 'rifleSkill' },
        { group = 'twitch_bowarrow', tags = 'bowSkill' },
    },
}

LootData.groups.twitch_tier0weapon = {
    count = 'all',
    items = {
        { group = 'twitch_tier0ranged' },
        { group = 'twitch_tier0melee' },
    },
}

LootData.groups.twitch_ironcrossbow = {
    count = 'all',
    items = {
        { item = 'gunBowT1IronCrossbow', random_durability = false },
        { item = 'ammoCrossbowBoltIron', count = { 25, 50 } },
    },
}

LootData.groups.twitch_pistol = {
    count = 'all',
    items = {
        { item = 'gunHandgunT1Pistol', random_durability = false },
        { item = 'ammo9mmBulletBall', count = { 25, 50 } },
    },
}

LootData.groups.twitch_AK47 = {
    count = 'all',
    items = {
        { item = 'gunMGT1AK47', random_durability = false },
        { item = 'ammo762mmBulletBall', count = { 50, 75 } },
    },
}

LootData.groups.twitch_doubleshotgun = {
    count = 'all',
    items = {
        { item = 'gunShotgunT1DoubleBarrel', random_durability = false },
        { item = 'ammoShotgunShell', count = { 15, 30 } },
    },
}

LootData.groups.twitch_huntingrifle = {
    count = 'all',
    items = {
        { item = 'gunRifleT1HuntingRifle', random_durability = false },
        { item = 'ammo762mmBulletBall', count = { 25, 50 } },
    },
}

LootData.groups.twitch_woodenbow = {
    count = 'all',
    items = {
        { item = 'gunBowT1WoodenBow', random_durability = false },
        { item = 'ammoArrowIron', count = { 15, 30 } },
    },
}

LootData.groups.twitch_tier1ranged = {
    count = 1,
    items = {
        { group = 'twitch_ironcrossbow', tags = 'bowSkill' },
        { group = 'twitch_pistol', tags = 'handgunSkill' },
        { group = 'twitch_AK47', tags = 'machinegunSkill' },
        { group = 'twitch_doubleshotgun', tags = 'shotgunSkill' },
        { group = 'twitch_huntingrifle', tags = 'rifleSkill' },
        { group = 'twitch_woodenbow', tags = 'bowSkill' },
    },
}

LootData.groups.twitch_tier1weapon = {
    count = 'all',
    items = {
        { group = 'twitch_tier1ranged' },
        { group = 'twitch_tier1melee' },
    },
}

LootData.groups.twitch_SMG = {
    count = 'all',
    items = {
        { item = 'gunHandgunT3SMG5', random_durability = false },
        { item = 'ammo9mmBulletBall', count = { 25, 50 } },
    },
}

LootData.groups.twitch_magnum = {
    count = 'all',
    items = {
        { item = 'gunHandgunT2Magnum44', random_durability = false },
        { item = 'ammo44MagnumBulletBall', count = { 25, 50 } },
    },
}

LootData.groups.twitch_TacticalAR = {
    count = 'all',
    items = {
        { item = 'gunMGT2TacticalAR', random_durability = false },
        { item = 'ammo762mmBulletBall', count = { 50, 75 } },
    },
}

LootData.groups.twitch_pumpshotgun = {
    count = 'all',
    items = {
        { item = 'gunShotgunT2PumpShotgun', random_durability = false },
        { item = 'ammoShotgunShell', count = { 15, 30 } },
    },
}

LootData.groups.twitch_leveractionrifle = {
    count = 'all',
    items = {
        { item = 'gunRifleT2LeverActionRifle', random_durability = false },
        { item = 'ammo762mmBulletBall', count = { 50, 75 } },
    },
}

LootData.groups.twitch_compoundbow = {
    count = 'all',
    items = {
        { item = 'gunBowT3CompoundBow', random_durability = false },
        { item = 'ammoArrowIron', count = { 15, 30 } },
    },
}

LootData.groups.twitch_tier2ranged = {
    count = 1,
    items = {
        { group = 'twitch_SMG', tags = 'handgunSkill' },
        { group = 'twitch_magnum', tags = 'handgunSkill' },
        { group = 'twitch_TacticalAR', tags = 'machinegunSkill' },
        { group = 'twitch_pumpshotgun', tags = 'shotgunSkill' },
        { group = 'twitch_leveractionrifle', tags = 'rifleSkill' },
        { group = 'twitch_compoundbow', tags = 'bowSkill' },
    },
}

LootData.groups.twitch_tier2weapon = {
    count = 'all',
    items = {
        { group = 'twitch_tier2ranged' },
        { group = 'twitch_tier2melee' },
    },
}

LootData.groups.twitch_compoundcrossbow = {
    count = 'all',
    items = {
        { item = 'gunBowT3CompoundCrossbow', random_durability = false },
        { item = 'ammoCrossbowBoltIron', count = { 25, 50 } },
    },
}

LootData.groups.twitch_desertVulture = {
    count = 'all',
    items = {
        { item = 'gunHandgunT3DesertVulture', random_durability = false },
        { item = 'ammo44MagnumBulletBall', count = { 25, 50 } },
    },
}

LootData.groups.twitch_M60 = {
    count = 'all',
    items = {
        { item = 'gunMGT3M60', random_durability = false },
        { item = 'ammo762mmBulletBall', count = { 50, 75 } },
    },
}

LootData.groups.twitch_autoshotgun = {
    count = 'all',
    items = {
        { item = 'gunShotgunT3AutoShotgun', random_durability = false },
        { item = 'ammoShotgunShell', count = { 15, 30 } },
    },
}

LootData.groups.twitch_sniperrifle = {
    count = 'all',
    items = {
        { item = 'gunRifleT3SniperRifle', random_durability = false },
        { item = 'ammo762mmBulletBall', count = { 50, 75 } },
    },
}

LootData.groups.twitch_tier3ranged = {
    count = 1,
    items = {
        { group = 'twitch_compoundcrossbow', tags = 'bowSkill' },
        { group = 'twitch_desertVulture', tags = 'handgunSkill' },
        { group = 'twitch_M60', tags = 'machinegunSkill' },
        { group = 'twitch_autoshotgun', tags = 'shotgunSkill' },
        { group = 'twitch_sniperrifle', tags = 'rifleSkill' },
    },
}

LootData.groups.twitch_tier3weapon = {
    count = 'all',
    items = {
        { group = 'twitch_tier3ranged' },
        { group = 'twitch_tier2melee' },
    },
}

LootData.groups.twitch_explosivesT0 = {
    count = 2,
    items = {
        { item = 'thrownAmmoPipeBomb', count = { 2, 3 } },
        { item = 'thrownDynamite', count = { 2, 3 } },
    },
}

LootData.groups.twitch_explosivesT1 = {
    count = 2,
    items = {
        { item = 'thrownGrenade', count = { 2, 3 } },
        { item = 'thrownDynamite', count = { 2, 3 } },
    },
}

LootData.groups.twitch_explosivesT2 = {
    count = 2,
    items = {
        { item = 'thrownGrenadeContact', count = { 2, 3 } },
        { item = 'thrownAmmoMolotovCocktail', count = { 1, 3 } },
        { item = 'thrownDynamite', count = { 2, 3 } },
    },
}

LootData.groups.twitch_rocketlauncher = {
    count = 'all',
    items = {
        { item = 'gunExplosivesT3RocketLauncher', random_durability = false },
        { item = 'ammoRocketFrag', count = { 1, 5 } },
    },
}

LootData.groups.twitch_explosivesT3 = {
    count = 2,
    items = {
        { group = 'twitch_rocketlauncher', tags = 'explosivesSkill' },
        { item = 'thrownAmmoMolotovCocktail', count = { 2, 3 } },
        { item = 'thrownDynamite', count = { 2, 3 } },
    },
}

LootData.groups.twitch_pipebomb = {
    count = 'all',
    items = {
        { item = 'thrownAmmoPipeBomb', count = { 2, 3 } },
    },
}

LootData.groups.twitch_dynamite = {
    count = 'all',
    items = {
        { item = 'thrownDynamite', count = { 2, 3 } },
    },
}

LootData.groups.twitch_molotov = {
    count = 'all',
    items = {
        { item = 'thrownAmmoMolotovCocktail', count = { 1, 3 } },
    },
}

LootData.groups.twitch_robosledge = {
    count = 'all',
    items = {
        { item = 'gunBotT1JunkSledge' },
    },
}

LootData.groups.twitch_roboturret = {
    count = 'all',
    items = {
        { item = 'gunBotT2JunkTurret' },
        { item = 'ammoJunkTurretRegular', count = { 25, 50 } },
    },
}

LootData.groups.twitch_robospammo = {
    count = 1,
    items = {
        { item = 'ammoJunkTurretShell', count = { 25, 50 } },
        { item = 'ammoJunkTurretAP', count = { 25, 50 } },
    },
}

LootData.groups.twitch_roboMods = {
    count = 1,
    items = {
        { item = 'modRoboticDroneCargoMod' },
        { item = 'modRoboticDroneMedicMod' },
        { item = 'modRoboticDroneHeadlampMod' },
        { item = 'modRoboticDroneArmorPlatingMod' },
        { item = 'modRoboticDroneMoraleBoosterMod' },
        { item = 'modRoboticDroneStunWeaponMod' },
    },
}

LootData.groups.twitch_robo0 = {
    count = 1,
    items = {
        { group = 'twitch_robosledge' },
    },
}

LootData.groups.twitch_robo1 = {
    count = 1,
    items = {
        { group = 'twitch_robosledge' },
        { group = 'twitch_roboturret' },
    },
}

LootData.groups.twitch_robo2 = {
    count = 'all',
    items = {
        { group = 'twitch_robospammo' },
        { item = 'gunBotT2JunkTurret' },
    },
}

LootData.groups.twitch_robo3 = {
    count = 'all',
    items = {
        { group = 'twitch_roboMods' },
        { item = 'gunBotT3JunkDrone' },
    },
}

LootData.groups.twitch_facecoverings = {
    count = 1,
    items = {
        { item = 'modArmorPerception' },
        { item = 'modArmorStrength' },
        { item = 'modArmorFortitude' },
        { item = 'modArmorAgility' },
        { item = 'modArmorIntellect' },
        { item = 'modArmorTreasureHunter' },
        { item = 'modArmorNightVision' },
        { item = 'modArmorCigar' },
    },
}

LootData.groups.twitch_tier0armor = {
    count = 'all',
    items = {
        { group = 'groupAllArmor', count = 2 },
    },
}

LootData.groups.twitch_tier1armor = {
    count = 'all',
    items = {
        { group = 'groupAllArmor', count = 2 },
    },
}

LootData.groups.twitch_tier2armor = {
    count = 'all',
    items = {
        { group = 'groupAllArmor', count = 2 },
    },
}

LootData.groups.twitch_tier0armorplus = {
    count = 'all',
    items = {
        { group = 'twitch_tier0armor' },
        { group = 'twitch_facecoverings' },
    },
}

LootData.groups.twitch_tier1armorplus = {
    count = 'all',
    items = {
        { group = 'twitch_tier1armor' },
        { group = 'twitch_facecoverings' },
    },
}

LootData.groups.twitch_tier2armorplus = {
    count = 'all',
    items = {
        { group = 'twitch_tier2armor' },
        { group = 'twitch_facecoverings' },
    },
}

LootData.groups.twitch_tier1weaponmods = {
    count = 1,
    items = {
        { group = 'modMeleeT1' },
        { group = 'modGunT1' },
    },
}

LootData.groups.twitch_tier2weaponmods = {
    count = 1,
    items = {
        { group = 'modMeleeT2' },
        { group = 'modGunT2' },
    },
}

LootData.groups.twitch_tier3weaponmods = {
    count = 1,
    items = {
        { group = 'modMeleeT3' },
        { group = 'modGunT3' },
    },
}

LootData.groups.twitch_tier1mods = {
    count = 'all',
    items = {
        { group = 'twitch_tier1weaponmods' },
        { group = 'modArmorT1' },
    },
}

LootData.groups.twitch_tier2mods = {
    count = 'all',
    items = {
        { group = 'twitch_tier2weaponmods' },
        { group = 'modArmorT2' },
    },
}

LootData.groups.twitch_tier3mods = {
    count = 'all',
    items = {
        { group = 'twitch_tier3weaponmods' },
        { group = 'modArmorT3' },
    },
}

LootData.groups.twitch_tier1tool = {
    count = 1,
    items = {
        { item = 'meleeToolRepairT1ClawHammer', random_durability = false },
        { item = 'meleeToolAxeT1IronFireaxe', random_durability = false },
        { item = 'meleeToolPickT1IronPickaxe', random_durability = false },
        { item = 'meleeToolShovelT1IronShovel', random_durability = false },
        { item = 'meleeToolSalvageT1Wrench', random_durability = false },
    },
}

LootData.groups.twitch_tool1 = {
    count = 'all',
    items = {
        { group = 'twitch_tier1tool' },
        { item = 'resourceRepairKit', count = { 2, 4 } },
    },
}

LootData.groups.twitch_tier2tool = {
    count = 1,
    items = {
        { item = 'meleeToolRepairT3Nailgun', random_durability = false },
        { item = 'meleeToolAxeT2SteelAxe', random_durability = false },
        { item = 'meleeToolPickT2SteelPickaxe', random_durability = false },
        { item = 'meleeToolShovelT2SteelShovel', random_durability = false },
        { item = 'meleeToolSalvageT2Ratchet', random_durability = false },
    },
}

LootData.groups.twitch_tool2 = {
    count = 'all',
    items = {
        { group = 'twitch_tier2tool' },
        { item = 'resourceRepairKit', count = { 2, 4 } },
    },
}

LootData.groups.twitch_toolchainsaw = {
    count = 'all',
    items = {
        { item = 'meleeToolAxeT3Chainsaw', random_durability = false },
        { item = 'ammoGasCan', count = { 100, 300 } },
    },
}

LootData.groups.twitch_toolauger = {
    count = 'all',
    items = {
        { item = 'meleeToolPickT3Auger', random_durability = false },
        { item = 'ammoGasCan', count = { 200, 600 } },
    },
}

LootData.groups.twitch_tier3tool = {
    count = 1,
    items = {
        { group = 'twitch_toolchainsaw', tags = 'harvestingSkill' },
        { group = 'twitch_toolauger', tags = 'harvestingSkill' },
        { item = 'meleeToolSalvageT3ImpactDriver' },
    },
}

LootData.groups.twitch_tool3 = {
    count = 'all',
    items = {
        { group = 'twitch_tier3tool' },
        { item = 'resourceRepairKit', count = { 2, 4 } },
    },
}

LootData.groups.twitch_repairkits = {
    count = 'all',
    items = {
        { item = 'resourceRepairKit', count = 2 },
    },
}

LootData.groups.twitch_armorLumberjack = {
    count = 'all',
    items = {
        { item = 'armorLumberjackHelmet', random_durability = false },
        { item = 'armorLumberjackOutfit', random_durability = false },
        { item = 'armorLumberjackGloves', random_durability = false },
        { item = 'armorLumberjackBoots', random_durability = false },
    },
}

LootData.groups.twitch_armorPreacher = {
    count = 'all',
    items = {
        { item = 'armorPreacherHelmet', random_durability = false },
        { item = 'armorPreacherOutfit', random_durability = false },
        { item = 'armorPreacherGloves', random_durability = false },
        { item = 'armorPreacherBoots', random_durability = false },
    },
}

LootData.groups.twitch_armorRogue = {
    count = 'all',
    items = {
        { item = 'armorRogueHelmet', random_durability = false },
        { item = 'armorRogueOutfit', random_durability = false },
        { item = 'armorRogueGloves', random_durability = false },
        { item = 'armorRogueBoots', random_durability = false },
    },
}

LootData.groups.twitch_armorAthletic = {
    count = 'all',
    items = {
        { item = 'armorAthleticHelmet', random_durability = false },
        { item = 'armorAthleticOutfit', random_durability = false },
        { item = 'armorAthleticGloves', random_durability = false },
        { item = 'armorAthleticBoots', random_durability = false },
    },
}

LootData.groups.twitch_armorEnforcer = {
    count = 'all',
    items = {
        { item = 'armorEnforcerHelmet', random_durability = false },
        { item = 'armorEnforcerOutfit', random_durability = false },
        { item = 'armorEnforcerGloves', random_durability = false },
        { item = 'armorEnforcerBoots', random_durability = false },
    },
}

LootData.groups.twitch_armorFarmer = {
    count = 'all',
    items = {
        { item = 'armorFarmerHelmet', random_durability = false },
        { item = 'armorFarmerOutfit', random_durability = false },
        { item = 'armorFarmerGloves', random_durability = false },
        { item = 'armorFarmerBoots', random_durability = false },
    },
}

LootData.groups.twitch_armorBiker = {
    count = 'all',
    items = {
        { item = 'armorBikerHelmet', random_durability = false },
        { item = 'armorBikerOutfit', random_durability = false },
        { item = 'armorBikerGloves', random_durability = false },
        { item = 'armorBikerBoots', random_durability = false },
    },
}

LootData.groups.twitch_armorScavenger = {
    count = 'all',
    items = {
        { item = 'armorScavengerHelmet', random_durability = false },
        { item = 'armorScavengerOutfit', random_durability = false },
        { item = 'armorScavengerGloves', random_durability = false },
        { item = 'armorScavengerBoots', random_durability = false },
    },
}

LootData.groups.twitch_armorRanger = {
    count = 'all',
    items = {
        { item = 'armorRangerHelmet', random_durability = false },
        { item = 'armorRangerOutfit', random_durability = false },
        { item = 'armorRangerGloves', random_durability = false },
        { item = 'armorRangerBoots', random_durability = false },
    },
}

LootData.groups.twitch_armorCommando = {
    count = 'all',
    items = {
        { item = 'armorCommandoHelmet', random_durability = false },
        { item = 'armorCommandoOutfit', random_durability = false },
        { item = 'armorCommandoGloves', random_durability = false },
        { item = 'armorCommandoBoots', random_durability = false },
    },
}

LootData.groups.twitch_armorAssassin = {
    count = 'all',
    items = {
        { item = 'armorAssassinHelmet', random_durability = false },
        { item = 'armorAssassinOutfit', random_durability = false },
        { item = 'armorAssassinGloves', random_durability = false },
        { item = 'armorAssassinBoots', random_durability = false },
    },
}

LootData.groups.twitch_armorMiner = {
    count = 'all',
    items = {
        { item = 'armorMinerHelmet', random_durability = false },
        { item = 'armorMinerOutfit', random_durability = false },
        { item = 'armorMinerGloves', random_durability = false },
        { item = 'armorMinerBoots', random_durability = false },
    },
}

LootData.groups.twitch_armorNomad = {
    count = 'all',
    items = {
        { item = 'armorNomadHelmet', random_durability = false },
        { item = 'armorNomadOutfit', random_durability = false },
        { item = 'armorNomadGloves', random_durability = false },
        { item = 'armorNomadBoots', random_durability = false },
    },
}

LootData.groups.twitch_armorNerd = {
    count = 'all',
    items = {
        { item = 'armorNerdHelmet', random_durability = false },
        { item = 'armorNerdOutfit', random_durability = false },
        { item = 'armorNerdGloves', random_durability = false },
        { item = 'armorNerdBoots', random_durability = false },
    },
}

LootData.groups.twitch_armorRaider = {
    count = 'all',
    items = {
        { item = 'armorRaiderHelmet', random_durability = false },
        { item = 'armorRaiderOutfit', random_durability = false },
        { item = 'armorRaiderGloves', random_durability = false },
        { item = 'armorRaiderBoots', random_durability = false },
    },
}

LootData.groups.twitch_med1 = {
    count = 1,
    items = {
        { item = 'medicalBandage', count = { 1, 2 } },
        { item = 'medicalAloeCream', count = { 1, 2 } },
    },
}

LootData.groups.twitch_med2 = {
    count = 1,
    items = {
        { item = 'medicalFirstAidBandage', count = { 3, 4 } },
        { item = 'drugPainkillers', count = { 1, 2 } },
    },
}

LootData.groups.twitch_med3 = {
    count = 1,
    items = {
        { item = 'medicalFirstAidBandage', count = { 1, 2 } },
        { item = 'medicalFirstAidKit', count = { 1, 2 } },
        { item = 'drugPainkillers', count = { 1, 2 } },
    },
}

LootData.groups.twitch_medspecial = {
    count = 1,
    items = {
        { item = 'drugRecog', count = { 1, 2 } },
        { item = 'drugFortBites', count = { 1, 2 } },
        { item = 'drugVitamins', count = { 1, 2 } },
        { item = 'medicalSplint' },
        { item = 'medicalPlasterCast' },
    },
}

LootData.groups.twitch_medicine1 = {
    count = 'all',
    items = {
        { group = 'twitch_med1' },
        { item = 'drugSteroids' },
        { item = 'foodHoney', count = { 1, 2 } },
        { group = 'twitch_medspecial' },
    },
}

LootData.groups.twitch_medicine2 = {
    count = 'all',
    items = {
        { group = 'twitch_med2' },
        { item = 'drugSteroids' },
        { item = 'drugHerbalAntibiotics' },
        { group = 'twitch_medspecial' },
    },
}

LootData.groups.twitch_medicine3 = {
    count = 'all',
    items = {
        { group = 'twitch_med3' },
        { item = 'drugSteroids' },
        { item = 'drugAntibiotics' },
        { group = 'twitch_medspecial' },
    },
}

LootData.groups.twitch_bandage = {
    count = 'all',
    items = {
        { item = 'medicalBandage', count = 2 },
    },
}

LootData.groups.twitch_firstaidbandage = {
    count = 'all',
    items = {
        { item = 'medicalFirstAidBandage', count = 2 },
    },
}

LootData.groups.twitch_firstaidkit = {
    count = 'all',
    items = {
        { item = 'medicalFirstAidKit', count = 2 },
    },
}

LootData.groups.twitch_honey = {
    count = 'all',
    items = {
        { item = 'foodHoney', count = 2 },
    },
}

LootData.groups.twitch_steroids = {
    count = 'all',
    items = {
        { item = 'drugSteroids', count = 2 },
    },
}

LootData.groups.twitch_bicycleMinor = {
    count = 1,
    items = {
        { item = 'vehicleWheels', count = 1 },
    },
}

LootData.groups.twitch_bicycleMajor = {
    count = 1,
    items = {
        { item = 'vehicleBicycleHandlebars', count = 1 },
        { item = 'vehicleBicycleChassis', count = 1 },
    },
}

LootData.groups.twitch_bicycle = {
    count = 'all',
    items = {
        { group = 'twitch_bicycleMinor', count = 1 },
        { group = 'twitch_bicycleMajor', count = 1 },
    },
}

LootData.groups.twitch_minibikeMinor = {
    count = 1,
    items = {
        { item = 'smallEngine', count = 1 },
        { item = 'carBattery', count = 1 },
        { item = 'vehicleWheels', count = 1 },
    },
}

LootData.groups.twitch_minibikeMajor = {
    count = 1,
    items = {
        { item = 'vehicleMinibikeHandlebars', count = 1 },
        { item = 'vehicleMinibikeChassis', count = 1 },
    },
}

LootData.groups.twitch_minibike = {
    count = 'all',
    items = {
        { group = 'twitch_minibikeMinor', count = 1 },
        { group = 'twitch_minibikeMajor', count = 1 },
        { item = 'ammoGasCan', count = { 50, 200 } },
    },
}

LootData.groups.twitch_motorcycleMinor = {
    count = 1,
    items = {
        { item = 'smallEngine', count = 1 },
        { item = 'carBattery', count = 1 },
        { item = 'vehicleWheels', count = 1 },
    },
}

LootData.groups.twitch_motorcycleMajor = {
    count = 1,
    items = {
        { item = 'vehicleMotorcycleHandlebars', count = 1 },
        { item = 'vehicleMotorcycleChassis', count = 1 },
    },
}

LootData.groups.twitch_motorcycle = {
    count = 'all',
    items = {
        { group = 'twitch_motorcycleMinor', count = 1 },
        { group = 'twitch_motorcycleMajor', count = 1 },
        { item = 'ammoGasCan', count = { 50, 200 } },
    },
}

LootData.groups.twitch_4x4Minor = {
    count = 1,
    items = {
        { item = 'smallEngine', count = 1 },
        { item = 'carBattery', count = 1 },
        { item = 'vehicleWheels', count = 2 },
    },
}

LootData.groups.twitch_4x4Major = {
    count = 1,
    items = {
        { item = 'vehicleTruck4x4Accessories', count = 1 },
        { item = 'vehicleTruck4x4Chassis', count = 1 },
    },
}

LootData.groups.twitch_4x4 = {
    count = 'all',
    items = {
        { group = 'twitch_4x4Minor', count = 1 },
        { group = 'twitch_4x4Major', count = 1 },
        { item = 'ammoGasCan', count = { 100, 400 } },
    },
}

LootData.groups.twitch_Gyro = {
    count = 'all',
    items = {
        { item = 'vehicleGyrocopterPlaceable' },
        { item = 'ammoGasCan', count = 5000 },
    },
}

LootData.groups.twitch_gas = {
    count = 'all',
    items = {
        { item = 'ammoGasCan', count = 1000 },
    },
}

LootData.groups.twitch_foodT0 = {
    count = 1,
    items = {
        { item = 'foodCharredMeat', count = { 3, 4 } },
        { item = 'foodCanBeef', count = { 3, 4 } },
        { item = 'foodCanCatfood', count = { 3, 4 } },
        { item = 'foodCanChicken', count = { 3, 4 } },
        { item = 'foodCanChili', count = { 3, 4 } },
        { item = 'foodCanDogfood', count = { 3, 4 } },
        { item = 'foodCanSham', count = { 3, 4 } },
        { item = 'foodCanLamb', count = { 3, 4 } },
        { item = 'foodCanMiso', count = { 3, 4 } },
        { item = 'foodCanPasta', count = { 3, 4 } },
        { item = 'foodCanPeas', count = { 3, 4 } },
        { item = 'foodCanSalmon', count = { 3, 4 } },
        { item = 'foodCanSoup', count = { 3, 4 } },
        { item = 'foodCanStock', count = { 3, 4 } },
        { item = 'foodCanTuna', count = { 3, 4 } },
        { item = 'foodCanPears', count = { 3, 4 } },
    },
}

LootData.groups.twitch_foodT1 = {
    count = 1,
    items = {
        { item = 'foodBoiledMeat', count = { 2, 4 } },
        { item = 'foodGrilledMeat', count = { 2, 4 } },
        { item = 'foodBaconAndEggs', count = { 2, 4 } },
        { item = 'foodBlueberryPie', count = { 2, 3 } },
        { item = 'foodVegetableStew', count = { 2, 4 } },
    },
}

LootData.groups.twitch_foodT2 = {
    count = 1,
    items = {
        { item = 'foodMeatStew', count = { 2, 4 } },
        { item = 'foodHoboStew', count = { 2, 4 } },
        { item = 'foodChiliDog', count = { 2, 3 } },
        { item = 'foodFishTacos', count = { 2, 3 } },
        { item = 'foodPumpkinPie', count = { 2, 3 } },
        { item = 'foodPumpkinCheesecake', count = { 2, 3 } },
        { item = 'foodPumpkinBread', count = { 2, 3 } },
        { item = 'foodTunaFishGravyToast', count = { 2, 3 } },
        { item = 'foodSteakAndPotato', count = { 2, 3 } },
    },
}

LootData.groups.twitch_foodT3 = {
    count = 1,
    items = {
        { item = 'foodMeatStew', count = { 2, 4 } },
        { item = 'foodShamChowder', count = { 2, 3 } },
        { item = 'foodSpaghetti', count = { 2, 3 } },
        { item = 'foodGumboStew', count = { 2, 3 } },
        { item = 'foodShepardsPie', count = { 2, 3 } },
    },
}

LootData.groups.twitch_drink = {
    count = 1,
    items = {
        { item = 'drinkJarPureMineralWater', count = { 1, 2 } },
        { item = 'drinkJarBoiledWater', count = { 1, 2 } },
        { item = 'drinkJarRedTea', count = { 1, 2 } },
        { item = 'drinkJarYuccaJuice', count = { 1, 2 } },
        { item = 'drinkYuccaJuiceSmoothie', count = { 1, 2 } },
    },
}

LootData.groups.twitch_drinkspecial1 = {
    count = 1,
    items = {
        { item = 'drinkCanMegaCrush', count = { 1, 2 } },
        { item = 'drinkJarBeer', count = { 1, 2 } },
        { item = 'drinkJarCoffee', count = { 1, 2 } },
    },
}

LootData.groups.twitch_drinkspecial2 = {
    count = 1,
    items = {
        { item = 'drinkJarBlackStrapCoffee', count = { 1, 2 } },
        { item = 'drinkJarGrandpasMoonshine', count = { 1, 2 } },
        { item = 'drinkJarGrandpasAwesomeSauce', count = { 1, 2 } },
        { item = 'drinkJarGrandpasLearningElixir', count = { 1, 2 } },
    },
}

LootData.groups.twitch_foodanddrinkT0 = {
    count = 'all',
    items = {
        { group = 'twitch_foodT0' },
        { group = 'twitch_drinkspecial1' },
        { group = 'twitch_drink' },
    },
}

LootData.groups.twitch_foodanddrinkT1 = {
    count = 'all',
    items = {
        { group = 'twitch_foodT1' },
        { group = 'twitch_drinkspecial1' },
        { group = 'twitch_drink' },
    },
}

LootData.groups.twitch_foodanddrinkT2 = {
    count = 'all',
    items = {
        { group = 'twitch_foodT2' },
        { group = 'twitch_drinkspecial1' },
        { group = 'twitch_drinkspecial2' },
        { group = 'twitch_drink' },
    },
}

LootData.groups.twitch_foodanddrinkT3 = {
    count = 'all',
    items = {
        { group = 'twitch_foodT3' },
        { group = 'twitch_drinkspecial1' },
        { group = 'twitch_drinkspecial2' },
        { group = 'twitch_drink' },
    },
}

LootData.groups.twitch_megacrush = {
    count = 'all',
    items = {
        { item = 'drinkCanMegaCrush', count = 2 },
    },
}

LootData.groups.twitch_bitonlyfoodsmall = {
    count = 'all',
    items = {
        { item = 'foodCornBread', count = 2 },
        { item = 'foodBaconAndEggs', count = 2 },
    },
}

LootData.groups.twitch_bitonlyfoodmedium = {
    count = 'all',
    items = {
        { item = 'foodVegetableStew', count = 2 },
        { item = 'foodBlueberryPie', count = 2 },
    },
}

LootData.groups.twitch_bitonlyfoodlarge = {
    count = 'all',
    items = {
        { item = 'foodShamChowder', count = 2 },
        { item = 'foodHoboStew', count = 2 },
    },
}

LootData.groups.twitch_bitonlydrinksmall = {
    count = 'all',
    items = {
        { item = 'drinkJarBoiledWater', count = 2 },
        { item = 'drinkJarRiverWater', count = 2 },
    },
}

LootData.groups.twitch_bitonlydrinkmedium = {
    count = 'all',
    items = {
        { item = 'drinkJarGoldenRodTea', count = 2 },
        { item = 'drinkJarRedTea', count = 2 },
    },
}

LootData.groups.twitch_bitonlydrinklarge = {
    count = 'all',
    items = {
        { item = 'drinkJarPureMineralWater', count = 2 },
        { item = 'drinkYuccaJuiceSmoothie', count = 2 },
    },
}

LootData.groups.twitch_perkBooks = {
    items = {
        { item = 'bookRangersArrowRecovery' },
        { item = 'bookRangersCripplingShot' },
        { item = 'bookRangersKnockdown' },
        { item = 'bookRangersFlamingArrows' },
        { item = 'bookRangersAPAmmo' },
        { item = 'bookRangersExplodingBolts' },
        { item = 'bookRangersForestGuide' },
        { item = 'bookAutoWeaponsDamage' },
        { item = 'bookAutoWeaponsRagdoll' },
        { item = 'bookAutoWeaponsMaintenance' },
        { item = 'bookAutoWeaponsRecoil' },
        { item = 'bookAutoWeaponsDrumMag' },
        { item = 'bookAutoWeaponsUncontrolledBurst' },
        { item = 'bookAutoWeaponsMachineGuns' },
        { item = 'bookBatterUpFoulBalls' },
        { item = 'bookBatterUpBigHits' },
        { item = 'bookBatterUpStealingBases' },
        { item = 'bookBatterUpKnockdown' },
        { item = 'bookBatterUpSlowPitch' },
        { item = 'bookBatterUpMaintenance' },
        { item = 'bookBatterUpMetalChain' },
        { item = 'bookSledgeSagaKnockdown' },
        { item = 'bookSledgeSagaDegradation' },
        { item = 'bookSledgeSagaCrippledMorale' },
        { item = 'bookSledgeSagaPulverizingFinishers' },
        { item = 'bookSledgeSagaSavageReaper' },
        { item = 'bookSledgeSagaConcussiveStrike' },
        { item = 'bookSledgeSagaArmorCrusher' },
        { item = 'bookEnforcerAPAmmo' },
        { item = 'bookEnforcerApparel' },
        { item = 'bookEnforcerCriminalPursuit' },
        { item = 'bookEnforcerHPAmmo' },
        { item = 'bookEnforcerDamage' },
        { item = 'bookEnforcerIntimidation' },
        { item = 'bookEnforcerPunks' },
        { item = 'bookFiremansAlmanacSpeed' },
        { item = 'bookFiremansAlmanacAxes' },
        { item = 'bookFiremansAlmanacEquipment' },
        { item = 'bookFiremansAlmanacPrevention' },
        { item = 'bookFiremansAlmanacHarvest' },
        { item = 'bookFiremansAlmanacHeat' },
        { item = 'bookFiremansAlmanacMolotov' },
        { item = 'bookGreatHeistAdrenalineFall' },
        { item = 'bookGreatHeistGoldRush' },
        { item = 'bookGreatHeistClaimed' },
        { item = 'bookGreatHeistGems' },
        { item = 'bookGreatHeistMotionDetection' },
        { item = 'bookGreatHeistSafes' },
        { item = 'bookGreatHeistSprintSneak' },
        { item = 'bookHuntingJournalBears' },
        { item = 'bookHuntingJournalCoyotes' },
        { item = 'bookHuntingJournalDeer' },
        { item = 'bookHuntingJournalMountainLions' },
        { item = 'bookHuntingJournalVultures' },
        { item = 'bookHuntingJournalWolves' },
        { item = 'bookHuntingJournalSelfDefense' },
        { item = 'bookNightStalkerArchery' },
        { item = 'bookNightStalkerBlades' },
        { item = 'bookNightStalkerSilentNight' },
        { item = 'bookNightStalkerSlumberParty' },
        { item = 'bookNightStalkerStealthDamage' },
        { item = 'bookNightStalkerThiefAdrenaline' },
        { item = 'bookNightStalkerTwilightThief' },
        { item = 'bookPistolPeteAPAmmo' },
        { item = 'bookPistolPeteDamage' },
        { item = 'bookPistolPeteHPAmmo' },
        { item = 'bookPistolPeteMaintenance' },
        { item = 'bookPistolPeteSteadyHand' },
        { item = 'bookPistolPeteSwissKnees' },
        { item = 'bookPistolPeteTakeAim' },
        { item = 'bookShotgunMessiahBreachingSlugs' },
        { item = 'bookShotgunMessiahDamage' },
        { item = 'bookShotgunMessiahLimbShot' },
        { item = 'bookShotgunMessiahMaintenance' },
        { item = 'bookShotgunMessiahMagazine' },
        { item = 'bookShotgunMessiahPartyStarter' },
        { item = 'bookShotgunMessiahSlugs' },
        { item = 'bookSniperAPAmmo' },
        { item = 'bookSniperControlledBreathing' },
        { item = 'bookSniperCripplingShot' },
        { item = 'bookSniperDamage' },
        { item = 'bookSniperHeadShot' },
        { item = 'bookSniperReload' },
        { item = 'bookSniperHPAmmo' },
        { item = 'bookUrbanCombatAdrenalineRush' },
        { item = 'bookUrbanCombatCigar' },
        { item = 'bookUrbanCombatRoomClearing' },
        { item = 'bookUrbanCombatJumping' },
        { item = 'bookUrbanCombatLandMines' },
        { item = 'bookUrbanCombatLanding' },
        { item = 'bookUrbanCombatSneaking' },
        { item = 'bookBarBrawling1BasicMoves' },
        { item = 'bookBarBrawling2DropABomb' },
        { item = 'bookBarBrawling3KillerInstinct' },
        { item = 'bookBarBrawling4FinishingMoves' },
        { item = 'bookBarBrawling5AdrenalineHealing' },
        { item = 'bookBarBrawling6RageMode' },
        { item = 'bookBarBrawling7BoozedUp' },
        { item = 'bookSpearHunter1Damage' },
        { item = 'bookSpearHunter2Maintenance' },
        { item = 'bookSpearHunter3Bleed' },
        { item = 'bookSpearHunter4KillMove' },
        { item = 'bookSpearHunter5RapidStrike' },
        { item = 'bookSpearHunter6PenetratingShaft' },
        { item = 'bookSpearHunter7QuickStrike' },
        { item = 'bookTechJunkie1Damage' },
        { item = 'bookTechJunkie2Maintenance' },
        { item = 'bookTechJunkie3APAmmo' },
        { item = 'bookTechJunkie4Shells' },
        { item = 'bookTechJunkie5Repulsor' },
        { item = 'bookTechJunkie6BatonCharge' },
        { item = 'bookTechJunkie7Hydraulics' },
        { item = 'bookLuckyLooterDukes' },
        { item = 'bookLuckyLooterAmmunition' },
        { item = 'bookLuckyLooterBrass' },
        { item = 'bookLuckyLooterLead' },
        { item = 'bookLuckyLooterBooks' },
        { item = 'bookLuckyLooterFood' },
        { item = 'bookLuckyLooterMedical' },
        { item = 'bookWasteTreasuresHoney' },
        { item = 'bookWasteTreasuresCoffins' },
        { item = 'bookWasteTreasuresAcid' },
        { item = 'bookWasteTreasuresWater' },
        { item = 'bookWasteTreasuresDoors' },
        { item = 'bookWasteTreasuresCloth' },
        { item = 'bookWasteTreasuresSinks' },
        { item = 'bookArtOfMiningLuckyStrike' },
        { item = 'bookArtOfMiningDiamondTools' },
        { item = 'bookArtOfMiningPallets' },
        { item = 'bookArtOfMiningCoffee' },
        { item = 'bookArtOfMiningBlackStrap' },
        { item = 'bookArtOfMiningAvalanche' },
        { item = 'bookArtOfMiningDamage' },
    },
}

LootData.groups.twitch_schematics1 = {
    count = 1,
    items = {
        { group = 'schematicsVehiclesT0' },
        { group = 'schematicsModsAndGeneralT0' },
    },
}

LootData.groups.twitch_schematics2 = {
    count = 1,
    items = {
        { group = 'schematicsVehiclesT1' },
        { group = 'schematicsModsAndGeneralT1' },
    },
}

LootData.groups.twitch_schematics3 = {
    count = 1,
    items = {
        { group = 'schematicsVehiclesT2' },
        { group = 'schematicsModsAndGeneralT2' },
    },
}

LootData.groups.twitch_books1 = {
    count = 'all',
    items = {
        { group = 'twitch_perkBooks' },
        { group = 'twitch_schematics1' },
        { group = 'skillMagazines' },
    },
}

LootData.groups.twitch_books2 = {
    count = 'all',
    items = {
        { group = 'twitch_perkBooks' },
        { group = 'twitch_schematics2' },
        { group = 'skillMagazines' },
    },
}

LootData.groups.twitch_books3 = {
    count = 'all',
    items = {
        { group = 'twitch_perkBooks' },
        { group = 'twitch_schematics3' },
        { group = 'skillMagazines' },
    },
}

LootData.groups.twitch_utilitylockpicks1 = {
    count = 1,
    items = {
        { item = 'resourceLockPick', count = { 3, 6 } },
    },
}

LootData.groups.twitch_utilitylockpicks2 = {
    count = 1,
    items = {
        { item = 'resourceLockPick', count = { 5, 10 } },
        { item = 'thrownTimedCharge', count = { 2, 4 } },
    },
}

LootData.groups.twitch_utilitypaint = {
    count = 'all',
    items = {
        { item = 'resourcePaint', count = { 10, 20 } },
        { item = 'meleeToolPaintTool', count = 1 },
    },
}

LootData.groups.twitch_utilitysupplies1 = {
    count = 'all',
    items = {
        { item = 'resourceRepairKit', count = { 2, 4 } },
        { group = 'twitch_utilitylockpicks1' },
    },
}

LootData.groups.twitch_utilitysupplies2 = {
    count = 'all',
    items = {
        { item = 'resourceRepairKit', count = { 2, 4 } },
        { group = 'twitch_utilitylockpicks2' },
    },
}

LootData.groups.twitch_natresources1 = {
    count = 1,
    items = {
        { item = 'resourceWood', count = 100 },
        { item = 'resourceScrapIron', count = 50 },
        { item = 'resourceRockSmall', count = 100 },
    },
}

LootData.groups.twitch_natresources2 = {
    count = 1,
    items = {
        { item = 'resourceCoal', count = 50 },
        { item = 'resourcePotassiumNitratePowder', count = 50 },
        { item = 'resourceOilShale', count = 50 },
        { item = 'resourceCobblestones', count = 50 },
        { item = 'resourceScrapBrass', count = { 10, 30 } },
        { item = 'resourceScrapLead', count = { 10, 30 } },
    },
}

LootData.groups.twitch_craftresources1 = {
    count = 1,
    items = {
        { item = 'resourceCloth', count = { 10, 20 } },
        { item = 'resourceDuctTape', count = { 2, 4 } },
        { item = 'resourceMetalPipe', count = { 2, 4 } },
        { item = 'resourceSewingKit', count = { 2, 4 } },
        { item = 'resourceGlue', count = { 1, 5 } },
    },
}

LootData.groups.twitch_craftresources2 = {
    count = 1,
    items = {
        { item = 'resourceForgedIron', count = { 5, 20 } },
        { item = 'resourceMechanicalParts', count = { 4, 8 } },
        { item = 'resourceElectricParts', count = { 2, 4 } },
        { item = 'resourceSpring', count = { 2, 4 } },
    },
}

LootData.groups.twitch_chemresources1 = {
    count = 1,
    items = {
        { item = 'resourceOil', count = { 1, 5 } },
        { item = 'resourceAcid', count = { 1, 5 } },
    },
}

LootData.groups.twitch_resources0 = {
    count = 'all',
    items = {
        { group = 'twitch_natresources1' },
        { group = 'twitch_natresources1' },
        { group = 'twitch_craftresources1' },
        { group = 'twitch_craftresources1' },
    },
}

LootData.groups.twitch_resources1 = {
    count = 'all',
    items = {
        { group = 'twitch_natresources1' },
        { group = 'twitch_natresources2' },
        { group = 'twitch_craftresources1' },
        { group = 'twitch_craftresources2' },
    },
}

LootData.groups.twitch_resources2 = {
    count = 'all',
    items = {
        { group = 'twitch_natresources1' },
        { group = 'twitch_natresources2' },
        { group = 'twitch_craftresources1' },
        { group = 'twitch_craftresources2' },
        { group = 'twitch_craftresources2' },
        { group = 'twitch_chemresources1' },
        { item = 'resourceConcreteMix', count = 100 },
    },
}

LootData.groups.twitch_resources3 = {
    count = 'all',
    items = {
        { group = 'twitch_natresources1' },
        { group = 'twitch_natresources2' },
        { group = 'twitch_craftresources1' },
        { group = 'twitch_craftresources2' },
        { group = 'twitch_craftresources2' },
        { group = 'twitch_chemresources1' },
        { group = 'twitch_chemresources1' },
        { item = 'resourceForgedSteel', count = { 5, 20 } },
        { item = 'resourceConcreteMix', count = 200 },
    },
}

LootData.groups.twitch_builder_box1 = {
    count = 'all',
    loot_quality_template = 'QLTemplateT0',
    items = {
        { item = 'resourceWood', count = 100 },
        { item = 'resourceNail', count = { 30, 50 } },
        { item = 'woodShapes:VariantHelper', count = { 10, 20 } },
        { item = 'meleeToolRepairT1ClawHammer', count = 1 },
    },
}

LootData.groups.twitch_builder_box2 = {
    count = 'all',
    items = {
        { item = 'resourceClayLump', count = 100 },
        { item = 'resourceRockSmall', count = 100 },
        { item = 'resourceCobblestones', count = 100 },
        { item = 'cobblestoneShapes:VariantHelper', count = { 10, 20 } },
    },
}

LootData.groups.twitch_builder_box3 = {
    count = 'all',
    items = {
        { item = 'resourceCement', count = 100 },
        { item = 'resourceRockSmall', count = 100 },
        { item = 'resourceCrushedSand', count = 100 },
        { item = 'resourceConcreteMix', count = 100 },
        { item = 'concreteShapes:VariantHelper', count = { 10, 20 } },
    },
}

LootData.groups.twitch_farmer_box1 = {
    count = 'all',
    items = {
        { group = 'seedsNoFlowers', count = 3 },
        { item = 'farmPlotBlockVariantHelper', count = { 3, 5 } },
    },
}

LootData.groups.twitch_farmer_box2 = {
    count = 'all',
    items = {
        { group = 'seedsNoFlowers', count = 1 },
        { item = 'farmPlotBlockVariantHelper', count = 1 },
    },
}

LootData.groups.twitch_lights1 = {
    count = 1,
    items = {
        { item = 'ceilingLight01_player', count = 1 },
        { item = 'industrialLight01_player', count = 1 },
        { item = 'industrialLight02_player', count = 1 },
    },
}

LootData.groups.twitch_lights2 = {
    count = 1,
    items = {
        { item = 'ceilingLight01_player', count = 1 },
        { item = 'industrialLight01_player', count = 1 },
        { item = 'industrialLight02_player', count = 1 },
        { item = 'spotlightPlayer', count = 1 },
    },
}

LootData.groups.twitch_components1 = {
    count = 1,
    items = {
        { item = 'electricwirerelay', count = { 2, 4 } },
        { item = 'switch', count = 1 },
        { item = 'tripwirepost', count = { 2, 4 } },
        { item = 'speaker', count = 1 },
        { group = 'twitch_lights1', tags = 'electricianSkill' },
    },
}

LootData.groups.twitch_components2 = {
    count = 1,
    items = {
        { item = 'motionsensor', count = 1 },
        { item = 'electrictimerrelay', count = 1 },
        { group = 'twitch_lights2', tags = 'electricianSkill' },
    },
}

LootData.groups.twitch_dart = {
    count = 'all',
    items = {
        { item = 'dartTrap', count = 1 },
        { item = 'ammoDartIron', count = { 25, 50 } },
    },
}

LootData.groups.twitch_trap1 = {
    count = 1,
    items = {
        { item = 'electricfencepost', count = { 2, 4 } },
        { group = 'twitch_dart' },
    },
}

LootData.groups.twitch_autoturret = {
    count = 'all',
    items = {
        { item = 'autoTurret' },
        { item = 'ammo9mmBulletBall', count = { 50, 100 } },
    },
}

LootData.groups.twitch_shotgunturret = {
    count = 'all',
    items = {
        { item = 'shotgunTurret' },
        { item = 'ammoShotgunShell', count = { 50, 100 } },
    },
}

LootData.groups.twitch_trap2 = {
    count = 1,
    items = {
        { item = 'bladeTrap', count = 1 },
        { group = 'twitch_autoturret', count = 1, tags = 'trapsSkill' },
        { group = 'twitch_shotgunturret', count = 1, tags = 'trapsSkill' },
        { group = 'twitch_dart', tags = 'trapsSkill' },
    },
}

LootData.groups.twitch_electrical1 = {
    count = 'all',
    items = {
        { item = 'meleeToolWireTool', count = 1 },
        { group = 'twitch_components1' },
        { group = 'twitch_components1' },
        { group = 'twitch_trap1' },
        { group = 'twitch_trap1' },
    },
}

LootData.groups.twitch_electrical2 = {
    count = 'all',
    items = {
        { item = 'meleeToolWireTool', count = 1 },
        { group = 'twitch_components1' },
        { group = 'twitch_components2' },
        { group = 'twitch_trap1' },
        { group = 'twitch_trap2' },
    },
}

LootData.groups.twitch_treasuresupplies = {
    count = 'all',
    items = {
        { item = 'casinoCoin', count = { 1000, 1500 } },
        { item = 'resourceSilverNugget', count = { 1, 3 } },
        { item = 'resourceGoldNugget', count = { 1, 3 } },
        { item = 'resourceRawDiamond', count = { 1, 3 } },
    },
}

LootData.groups.twitch_candysupplies01 = {
    count = 1,
    items = {
        { item = 'drugHealthBar' },
        { item = 'drugJailBreakers' },
        { item = 'drugEyeKandy' },
        { item = 'drugSugarButts' },
    },
}

LootData.groups.twitch_candysupplies02 = {
    count = 1,
    items = {
        { item = 'drugOhShitzDrops' },
        { item = 'drugSkullCrushers' },
        { item = 'drugRockBusters' },
        { item = 'drugNerdTats' },
    },
}

LootData.groups.twitch_candysupplies03 = {
    count = 1,
    items = {
        { item = 'drugAtomJunkies' },
        { item = 'drugCovertCats' },
        { item = 'drugHackers' },
    },
}

LootData.groups.twitch_candysupplies = {
    count = 'all',
    items = {
        { group = 'twitch_candysupplies01' },
        { group = 'twitch_candysupplies02' },
        { group = 'twitch_candysupplies03' },
    },
}

LootData.groups.twitch_Home_Run_Books = {
    items = {
        { item = 'bookBatterUpFoulBalls' },
        { item = 'bookBatterUpBigHits' },
        { item = 'bookBatterUpStealingBases' },
        { item = 'bookBatterUpKnockdown' },
        { item = 'bookBatterUpSlowPitch' },
        { item = 'bookBatterUpMaintenance' },
        { item = 'bookBatterUpMetalChain' },
    },
}

LootData.groups.twitch_Home_Run_Gear = {
    items = {
        { item = 'armorAthleticHelmet' },
        { item = 'armorAthleticOutfit' },
        { item = 'armorAthleticGloves' },
        { item = 'armorAthleticBoots' },
    },
}

LootData.groups.twitch_T1_Home_Run_Rewards = {
    count = 'all',
    loot_quality_template = 'qualTwitchT2Template',
    items = {
        { item = 'meleeWpnClubT1BaseballBat' },
        { item = 'casinoCoin', count = { 200, 500 } },
    },
}

LootData.groups.twitch_T2_Home_Run_Rewards = {
    count = 'all',
    loot_quality_template = 'qualTwitchT3Template',
    items = {
        { group = 'twitch_Home_Run_Gear', count = 1 },
        { item = 'meleeWpnClubT1BaseballBat' },
        { item = 'drinkCanMegaCrush', count = { 1, 2 } },
        { item = 'casinoCoin', count = { 500, 1000 } },
    },
}

LootData.groups.twitch_T3_Home_Run_Rewards = {
    count = 'all',
    loot_quality_template = 'qualTwitchT4Template',
    items = {
        { group = 'twitch_Home_Run_Gear', count = 1 },
        { group = 'twitch_Home_Run_Books', count = 1 },
        { item = 'meleeWpnClubT1BaseballBat' },
        { item = 'drinkCanMegaCrush', count = { 1, 2 } },
        { item = 'casinoCoin', count = { 1000, 1500 } },
    },
}

LootData.groups.twitch_T4_Home_Run_Rewards = {
    count = 'all',
    loot_quality_template = 'qualTwitchT5Template',
    items = {
        { group = 'twitch_Home_Run_Gear', count = 1 },
        { group = 'twitch_Home_Run_Books', count = 2 },
        { item = 'meleeWpnClubT1BaseballBat' },
        { item = 'drinkCanMegaCrush', count = { 1, 2 } },
        { item = 'casinoCoin', count = { 2000, 3000 } },
    },
}

LootData.groups.twitch_T5_Home_Run_Rewards = {
    count = 'all',
    loot_quality_template = 'qualTwitchT6Template',
    items = {
        { group = 'twitch_Home_Run_Gear', count = 1 },
        { group = 'twitch_Home_Run_Books', count = 3 },
        { item = 'meleeWpnClubT1BaseballBat' },
        { item = 'drinkCanMegaCrush', count = { 1, 2 } },
        { item = 'casinoCoin', count = { 3000, 5000 } },
    },
}

LootData.groups.twitch_T1_Rewards = {
    count = 'all',
    items = {
        { group = 'twitch_reward_ammo0' },
        { item = 'casinoCoin', count = { 200, 500 } },
    },
}

LootData.groups.twitch_T2_Rewards = {
    count = 'all',
    items = {
        { group = 'twitch_reward_ammo1' },
        { item = 'drinkCanMegaCrush', count = { 1, 2 } },
        { item = 'casinoCoin', count = { 500, 1000 } },
        { item = 'resourceSilverNugget', count = { 1, 3 } },
    },
}

LootData.groups.twitch_T3_Rewards = {
    count = 'all',
    items = {
        { group = 'twitch_reward_ammo2' },
        { item = 'drinkCanMegaCrush', count = { 1, 2 } },
        { item = 'casinoCoin', count = { 1000, 1500 } },
        { item = 'resourceSilverNugget', count = { 2, 3 } },
        { item = 'resourceGoldNugget', count = { 2, 3 } },
    },
}

LootData.groups.twitch_T4_Rewards = {
    count = 'all',
    items = {
        { group = 'twitch_reward_ammo3' },
        { item = 'drinkCanMegaCrush', count = { 1, 2 } },
        { group = 'twitch_reward_ammospecial1' },
        { item = 'casinoCoin', count = { 2000, 3000 } },
        { item = 'resourceSilverNugget', count = { 3, 5 } },
        { item = 'resourceGoldNugget', count = { 3, 5 } },
        { item = 'resourceRawDiamond', count = { 3, 5 } },
    },
}
