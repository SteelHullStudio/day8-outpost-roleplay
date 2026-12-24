# orp-loot

Outpost Roleplay has its own loot system: its own loot containers, sorted by what they are in the city (kitchen, trash, home, office, workshop, vehicles, shops, supply piles, medical, military and police, valuables, outdoors), plus caches for jobs. orp-loot puts them **in the game itself** while the server runs, points every container block of the game at them, and lets the game roll them with its own code. Out of the box the values are the game's own, so the loot is what players know; from there a server changes it in readable Lua tables, without XML.

Needs a Day8Core with the loot natives (`SetLootMode`, `RegisterLootHandler`) and the direct layer (`RegisterLootContainer`, `SetBlockLootList`; see day8-core `docs/LOOT.md` and `docs/CONTENT_API.md`). With an older Day8Core it falls back to the game's containers, rolled in Lua.

## How it works
- **At start** orp-loot registers ORP's containers (`data/system.lua`), the job caches and their groups (`data/caches.lua`) in the game's own loot tables (`RegisterLootGroup`, `RegisterLootContainer`), and points every container block of the game at its ORP container (`SetBlockLootList`). No `loot.xml`, no restart: `day8 restart orp-loot` reloads it all, and stopping orp-loot gives the game its own containers back.
- **Containers in the world** follow their block: a new one uses ORP's container at once, one already in the world when it is first opened (or first opened after a refill). A container that still holds loot keeps its list until then.
- **Who rolls.** orp-core switches the game's loot system off (`VanillaSystems.loot = false`); orp-loot takes loot over with `SetLootMode('day8')`, which keeps containers searchable, and registers its loot handler. For every container, zombie loot bag and air drop the handler decides:
  - in a safe zone, or a category switched off: empty;
  - a setting or rule changes this roll (abundance, a category's or town's amount, blocked items, a rule's extra loot, an override, a hook): orp-loot rolls it in Lua with the game's rules (the number of picks, probabilities and templates by loot stage, groups in groups, quality templates, abundance, loot stage count modifiers, requirements, the POI tier bonus);
  - otherwise: the game rolls ORP's container itself, with its own code (perks, requirements and loot bundles exactly as in the game).
- The items go into the container on the server and players take them out in the game's loot window.
- Zombie loot bags and air drops keep the game's lists (`zPackReg`, `airDrop`, ...); the handler and settings work on them the same way.
- A loot list orp-loot does not know (a container of another mod) is left to the game (`Unknown = 'game'`).

## ORP's containers: `data/system.lua` and `data/caches.lua`
```lua
LootSystem.containers.orpKitchenCupboard = {
    category = 'kitchen', lists = { 'cupboard' },
    count = 1, size = { 6, 3 },
    sound_open = 'UseActions/open_cupboard', sound_close = 'UseActions/close_cupboard',
    loot_quality_template = 'qualBaseTemplate',
    items = {
        { group = 'groupCupboard' },
    },
}
```
- `category`: one of `LootSystem.categories` (id, label, what is in it).
- `lists`: the game's loot lists whose blocks use this container. Lists with exactly the same definition in the game share one ORP container.
- The other keys are `loot.xml`'s attribute names, as in Day8's `RegisterLootContainer`; a range is a list. `items` name the game's loot groups (`data/groups.lua`) or ORP's own.
- 146 containers cover the 149 loot lists the game's blocks use, except player storage, editor and test boxes, quest satchels and buried treasure (those stay the game's).
- `data/caches.lua` has ORP's own groups and the job caches (`orpCachePolice`, `orpCacheMedical`, `orpCacheMechanic`, `orpCacheFarmer`, each with the `job` it is for). They are not on any block: a job resource fills a crate with one, e.g. `FillLootContainer(pos, exports['orp-loot']:RollCache('orpCachePolice', 50, source))`.
- The game's own `loot.xml` as Lua tables (`data/containers.lua`, `data/groups.lua`, `data/templates.lua`, `data/items.lua`) stays: it is what the Lua roller uses, and the shape of Day8's content API.

Edit `data/system.lua` and `data/caches.lua` to change ORP's loot for good. They were made once from the game's files with a converter (kept out of this repository); after a game update they can be made again.

## The game's loot.xml as Lua: `data/*.lua`
| File | What |
|---|---|
| `containers.lua` | `LootData.containers.<name>`: every loot container (`cntBirdnest`, `gunSafe`, `airDrop`, the zombie bags, ...) |
| `groups.lua` | `LootData.groups.<name>`: every loot group |
| `templates.lua` | `LootData.probTemplates`, `LootData.qualityTemplates`, `LootData.settings` (POI tier bonus) |
| `items.lua` | the loot kind of each item (food, ammo, ...) for the abundance per kind, and which items never stack |

The keys are the attribute names of `loot.xml` and a range is a list:
```lua
LootData.groups.groupBirdnest = {
    count = { 1, 2 },
    items = {
        { item = 'resourceFeather', count = { 1, 3 } },
        { item = 'foodEgg', count = 1, loot_prob_template = 'med' },
    },
}
```
They were made once with a converter from the game's `loot.xml` (kept out of this repository); after a game update they can be made again.

The same shape is Day8's content API. orp-loot does not use it: no XML is made and the game's `loot.xml` is not replaced; ORP's containers go into the game through the direct layer while the server runs. (`content/loot.lua` is only there for a test that checks these tables against the game's own `loot.xml`.)

## Settings: `config.lua`
| Setting | Default | What |
|---|---|---|
| `Mode` | `'day8'` | `'day8'` (orp-loot decides: safe zones, rules, else the game rolls), `'vanilla'` (the game rolls everything, ORP's containers too), `'off'` (no loot) |
| `System` | `true` | register ORP's own containers and point the game's blocks at them; `false`: the game's own containers |
| `Categories` | `{}` | how much loot per category (`{ valuables = 0.5 }`), `false` = always empty; with `System = false` (or without the direct layer) for the game's lists of that category |
| `Towns`, `TownAbundance`, `WildAbundance`, `TownBlocked` | `{}`, `1`, `1`, `{}` | zones where the city is; the amount of loot inside and outside them; items or groups that never drop in a town |
| `Unknown` | `'game'` | loot lists orp-loot does not know: `'game'` or `'empty'` |
| `UseGameSettings` | `true` | start from the server's own loot options (abundance, abundance per kind, max tier, treasure map chance) |
| `Abundance` | `1.0` | how much loot: 0.5 half, 2 double, 0 none |
| `AbundanceByKind` | `{}` | per kind: `{ ammo = 0.5, food = 1.5 }` (food, drinks, ammo, medical, resources, armor, melee, ranged, dukes, magazines, books) |
| `MaxQuality` | `6` | highest quality loot can have |
| `LootStage` | `Scale 1, Bonus 0, Min 1, Max 10000` | the loot stage used: the game's loot stage times Scale plus Bonus |
| `RespawnHours` | the game's | hours after a container was looted until it fills again; 0 = never |
| `RespawnOnlyWhenEmpty`, `RespawnBlockedByPlayers` | `true` | the game's refill rules; set to `false` they also work with `RespawnHours = nil` (then after the game's `loot_respawn_days`) |
| `Items` | `{}` | per item, everywhere (job caches too): `false` (never), `{ probScale = 0.5 }`, `{ countScale = 2 }`, `{ count = { 5, 30 }, prob = 0.2 }`, `{ quality = { 1, 3 } }` |
| `Groups` | `{}` | per group: `false`, `{ count = ..., add = { entries }, remove = { names }, items = { ... } }` |
| `Containers` | `{}` | per container (the game's list name, e.g. `gunSafe`, or ORP's, `orpValuablesGunSafe`): the same as groups, plus `respawnHours`, `abundance`, `use = 'otherContainer'`, `bonus = { entries tried once each }`, or `false` (always empty) |
| `Zones` | `{}` | named places: `{ center = { x = ..., y = ..., z = ... }, radius = 60 }` or `{ min = { x = ..., ... }, max = { ... } }`; `{ x, y, z }` lists work too |
| `SafeZones` | `{}` | zones where containers stay empty (spawn, towns, the police station) |
| `Rules` | `{}` | conditions (`biome`, `zone`, `poi`, `poiTier`, `hours`, `kind`, `containers` (ORP or game list names), `job`, `onDuty`) with changes (`abundance`, `lootStageScale`, `lootStageBonus`, `empty`, `chance`, `remove`, `add`) |
| `Sandbox`, `Events` | | values some loot entries look at (harvest output options, the christmas event) |

Examples are in `config.default.lua`. A few notes:
- `add` in a group or container puts entries in the list the game picks from (as in `loot.xml`). For something extra on top, use `bonus` (containers) or a rule's `add`: those entries are tried once each, after the container's own loot.
- Entries that need a perk, a quest or a book perk do not drop: ORP has no perks (skills are off), as in a game where nobody has them.
- A name in `Groups` or `Containers` that is no loot group or container is reported in the server console at start (it would change nothing).
- Game lists that share one ORP container share its settings: `charcoalGrill` and `gasGrill`, `trashShelves` and `junk`, `mailbox` and `PObox`. `Containers = { junk = false }` empties the trash shelves too.

## For other resources
| Export | What |
|---|---|
| `Roll(container, lootStage, { slots, abundance })` | a roll of a container's loot: `{ { name, count, quality, mods, durability }, ... }` (to fill a crate with `FillLootContainer`, or give a job reward) |
| `RollGroup(group, lootStage)` | a roll of one group |
| `RollFor(container, player)` | what orp-loot would put in a container for that player (all settings and rules; the game's roll where the game would roll) |
| `RollCache(name, lootStage, source)` | a roll of a job cache (`orpCachePolice`, ...): the game's code, or the Lua roller when a setting changes the roll (`Items`, `Groups`, `Containers`, `Abundance`, `MaxQuality`, ...), as for containers; in `vanilla` mode always the game's |
| `GetSystem()` | ORP's categories, containers (with their category and game lists), job caches, and whether they are registered |
| `GetContainer(name)`, `GetGroup(name)` | the data |
| `SetOverride(kind, name, value)` | change `Items`, `Groups` or `Containers` while the server runs (e.g. an event doubles the ammo); `value` nil takes it back, with the refill rule it set |
| `AddRule(rule, resource)` / `RemoveRule(id)` | a rule as in `Rules`, while the server runs; with `resource` (`GetCurrentResourceName()`) it goes when that resource stops, so a restart of it does not add it twice |
| `OnBeforeRoll(fn, resource)` / `OnAfterRoll(fn, resource)` / `RemoveHook(id)` | `fn(ctx)` before a roll: return false (empty), a list of items (use these), or nil (the first answer counts); `fn(ctx, items)` after: return a new list or nil, each after hook gets the list the one before returned. A hook goes when its resource stops. `ctx` has the container (`lootList`: ORP's container, `gameLists`: the game's lists it covers), loot stage, place and player |
| `Stats()` | rolls, stacks, empty containers, safe zone hits |

```lua
exports['orp-loot']:OnAfterRoll(function(ctx, items)
    if ctx.lootList == 'orpShopsCashRegister' then   -- ORP's container for the game's cashRegister
        items[#items + 1] = { name = 'casinoCoin', count = 25 }
        return items
    end
end, GetCurrentResourceName())
```
Hooks, rules and overrides live in orp-loot while it runs: after `ensure orp-loot` they are gone, so a resource that adds them does that again on `onResourceStart` for `orp-loot`. Ids are never handed out twice, also over a restart, so an old id never removes another resource's hook or rule. An override stays until it is set to nil (do that on your resource's `onResourceStop`).

Day8's loot events (`lootContainerOpened`, `lootContainerFilled`, `lootContainerEmptied`) work next to it, for jobs and alarms.

## Admin
`/loot` shows the statistics (rolls in Lua, rolls left to the game, ORP's containers); `/loot roll <container> [loot stage]` shows a roll, a long one over several chat lines (ace `orp.admin`). `day8 loot` in the server console lists every direct-layer change and any that no longer applies.

Tests: `luajit resources/[orp]/orp-loot/tests/stub_run.lua resources/[orp]/orp-loot`.
