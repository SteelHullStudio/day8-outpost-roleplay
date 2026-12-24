# Crafting (orp-crafting)

Workbenches of ORP's own in place of the game's crafting: each bench has its recipes, a job may own it (on duty only),
and the server checks the ingredients and takes them from the bag.

## For players

- **Press E** at a bench for its recipe book: every recipe with its ingredients, how many you have, and which you can
  make now. **Esc** closes it.
- A craft takes the ingredients first, runs its timer (a progress bar), then puts the result in your bag (Day8 drops
  it at your feet when the bag is full). One craft at a time.
- Nothing is lost when you leave halfway, switch character or the server restarts during a craft: the result of a
  paid craft, or the ingredients of one that could not finish, wait for your character and come once you stand in the
  world again (after the spawn choice, with orp-spawn). Ingredients that come back keep their quality, and from
  Day8Core 0.7.218 their wear.
- Icons come from your own game in parts (orp-ui's `orp-icons.js`); one too big for one answer is left out.

## Settings (`config.lua`)

`Stations`: per bench `id`, `label`, `job` (nil for a public bench), `pos`, `radius`, `blip`, and `recipes` with `id`,
`item`, `count`, `label`, `timeMs` and `ingredients` (`{ item, count }`).

## For other resources (server exports)

`exports['orp-crafting']:OpenStation(source, stationId)` opens a bench's recipe book for a player.

## Storage

The resource's own KVP: `craft:<source>` while a craft runs (an `ensure` settles it), `owed:<character>` for what a
player is still owed.

Tests: `luajit resources/[orp]/orp-crafting/tests/stub_run.lua resources/[orp]/orp-crafting`.
