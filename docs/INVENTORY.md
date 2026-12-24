# Inventory (orp-inventory)

The inventory on **TAB** (`Config.Key`; players can change it in the game's key settings, "Open the inventory").
The same key or **Esc** closes it again.

## Windows

| Window | What |
|---|---|
| Inventory | Toolbelt, bag and what you wear, with weight, food, water and temperature. Drag between slots (Shift moves one), right-click for a menu (wear, split, give, drop), Sort. |
| Toolbelt bar | Bottom centre in place of the game's, with the ammo of what you hold (`Toolbelt`). Hidden while a screen is open. |
| Loot window | Crates, trash, corpses, backpacks and vehicles open in the ORP style (`LootWindow`). The game still opens them (one player at a time, code locks). **R** takes everything and closes; **E**, **TAB** or **Esc** closes. |
| Stash | A storage of a resource (a house, a locker). Opens next to the inventory; drag items in and out. |
| Search | Police on duty (or anyone, at a downed player) look into someone's pockets through orp-target. Looking only. |

**Give** (drag onto Give, or the menu) hands the item to the nearest player within `GiveDistance` metres.

Icons come from the player's own game in parts (orp-ui's `orp-icons.js`). One that is too big for one answer (some
content packs ship very large icons) is left out and shows by name; before, it took every other icon of that request
with it.

## Stashes

- Everyone who has the same stash open sees every change at once.
- A weapon or tool keeps its quality, and gets a slot of its own; other items stack.
- An item with mods attached stays in the bag (the game does not hand it over); the player is told why.
- What does not fit goes back to the player, who is told the stash is full.
- A stash is used within `StashReach` metres of the place it was opened.
- Kept over a restart.
- From Day8Core 0.7.218 a weapon or tool also keeps its wear, in a stash (also over a restart) and when given to a
  player; the stash window shows its condition. On an older Day8Core it comes out as new.

## Settings (`config.lua`)

| Setting | Default | |
|---|---|---|
| `Key` | `'TAB'` | Key to open and close the inventory |
| `MaxWeight`, `DefaultItemWeight`, `Weights` | 45, 0.25 | Carry weight in kg, shown in the inventory |
| `GiveDistance` | 4 | Metres to the player you give to |
| `StashSlots`, `StashReach` | 24, 8 | Slots of a stash without its own size; metres from where it was opened |
| `SearchReach` | 3 | Metres to the player you search |
| `Toolbelt`, `LootWindow` | `true` | The ORP toolbelt bar and loot window in place of the game's |
| `LootReach` | 8 | Metres from an open container |

## For other resources (server exports)

```lua
exports['orp-inventory']:RegisterStash('house:12', 'House storage', 40)          -- label and size
exports['orp-inventory']:OpenStash(source, 'house:12', 'House storage', 40)      -- opens it where the player stands
local stash = exports['orp-inventory']:GetStash('house:12')                      -- { id, label, slots, items }
```

Client: `exports['orp-inventory']:HasToolbelt()`.

## Storage

The resource's own KVP: `stash:<id>`; with the database also the `orp_stashes` table.

Tests: `luajit resources/[orp]/orp-inventory/tests/stub_run.lua resources/[orp]/orp-inventory`.
