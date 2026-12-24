-- orp-hygiene content: the "filthy" buff (a small penalty, with an icon in the game's buff list)
-- and, when Config.Soap.DefineItem is on, a bar of soap crafted in the backpack.

local penalty = (Config and Config.Penalty) or {}
local regen = tonumber(penalty.StaminaRegen) or -0.1

local effects = { 'effect_group' }
if regen ~= 0 then
    effects[#effects + 1] = { 'passive_effect', name = 'StaminaChangeOT', operation = 'perc_add', value = regen }
end

PatchXml('buffs.xml', 'append', '/buffs', { 'buff', name = 'buffOrpFilthy', name_key = 'buffOrpFilthy', description_key = 'buffOrpFilthyDesc',
    icon = 'ui_game_symbol_exclamation', icon_color = '160,140,60', remove_on_death = 'true',
    { 'stack_type', value = 'replace' },
    { 'duration', value = 0 },
    effects,
})

Text('buffOrpFilthy', { en = 'Filthy', nl = 'Smerig', de = 'Verdreckt' })
Text('buffOrpFilthyDesc', {
    en = 'You have not washed in a long time. You tire a little faster and people notice. Wash at a shower, a sink or in water.',
    nl = 'Je hebt je lang niet gewassen. Je raakt iets sneller moe en mensen merken het. Was je bij een douche, een wastafel of in water.',
    de = 'Du hast dich lange nicht gewaschen. Du ermüdest etwas schneller und andere merken es. Wasch dich an einer Dusche, einem Waschbecken oder im Wasser.',
})

local soap = (Config and Config.Soap) or {}
if soap.DefineItem ~= false then
    Item('orpSoap', {
        extends = 'resourceCloth',
        name = { en = 'Bar of Soap', nl = 'Stuk zeep', de = 'Stück Seife' },
        description = {
            en = 'Makes a wash at a shower, sink or water count for more. One is used per wash.',
            nl = 'Een wasbeurt bij een douche, wastafel of water telt meer. Eén per wasbeurt.',
            de = 'Eine Wäsche an Dusche, Waschbecken oder Wasser zählt mehr. Eins pro Wäsche.',
        },
        properties = {
            CustomIcon = 'resourceCloth',
            CustomIconTint = 'F2E6C2',
            Stacknumber = '20',
            EconomicValue = '20',
            Group = 'Resources',
        },
    })
    local ingredients = {}
    for item, count in pairs(type(soap.Recipe) == 'table' and soap.Recipe or { resourceAnimalFat = 2, resourceCloth = 1 }) do
        ingredients[item] = tonumber(count) or 1
    end
    Recipe('orpSoap', { count = 1, craft_time = tonumber(soap.CraftTime) or 10, ingredients = ingredients })
end
