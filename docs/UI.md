# The ORP screens: HUD, notifications and chat

On an ORP server the vanilla HUD makes way for ORP's own, in the orp-ui style. It needs Day8Core 0.7.42 or newer;
with an older Day8 nothing changes and the vanilla UI stays.

## orp-hud
- **Bottom left:** health, stamina, food and water. A bar blinks when it runs low (`LowVital`).
- **Top centre:** a compass, with the place (the POI you are in, or the biome), the day, the time and the
  temperature below it.
- **Top right:** cash, bank, black money (only when you have some), job, grade and duty, with money changes as
  they happen.
- **Voice** (with orp-voice), left of the job panel: whisper, normal or shout and how many metres, the radio channel or
  the phone call; green while you talk, orange on the radio, red while silenced, dimmed while your microphone is off.
  It changes at most four times a second, only when something changed, and has no animation
  ([orp-voice/README.md](../resources/%5Borp%5D/orp-voice/README.md)).
- **Above the vitals:** your injuries and illnesses from orp-health, with the game's icon of what cures them, the
  stage of an infection and the time left; green when treated. One that takes health right now has a red edge
  that pulses.
- **The game's own buffs that take health** (Starving, Dehydrated, on fire, freezing, radiation, drowning, storms
  and biome hazards, and the game's own injuries and illnesses when orp-health does not replace them) were part of the
  vanilla HUD that orp-hud hides. They are in the same list, and a notification says what helps when one starts
  ("Starving: you lose health. Eat something."). `GameBuffs` sets which buffs, their item icon and the help text;
  `false` turns it off. orp-minimap hears how many lines the list has (`orp-hud:conditionsShown`).
- `/hud` hides or shows it.
- It hides the vanilla HUD, except what `KeepVanilla` keeps (nothing by default). The toolbelt and the ammo display
  are orp-inventory's toolbelt bar ([INVENTORY.md](INVENTORY.md)); without it (orp-inventory not running, or its
  `Toolbelt = false`) the game's toolbelt and `itemStats` (ammo and vehicle bars) come back by themselves. The vanilla
  challenges and the intro tutorial are switched off (`DisableChallenges`, `DisableTutorial`).
- **F5** (`ViewKey`) switches between first and third person, as far as the server's camera setting allows.
- The icons of map points and cures come from the player's game in parts (orp-ui's `orp-icons.js`): an icon too big
  for one answer is left out and the others still show. A map point without an icon is a dot in its own colour (Day8
  gives colours from 0 to 1; they were drawn nearly black).
- Settings: `ShowVitals`, `ShowCompass`, `ShowMoney`, `ShowTemperature`, `ClockFormat` (24 or 12),
  `TemperatureUnit` ('C' or 'F').

## orp-notify
Every notification from any resource (Day8's `Notify`) and every "Press E to ..." prompt, drawn in the ORP style:
a coloured mark per type, an optional title, a line that runs down until it closes, the key in a chip, and a bar
that fills while you hold a key. Settings: `Notifications`, `Prompts`, `Position` ('top-left', 'top-right',
'bottom-right'), `MaxVisible`.

## orp-chat
The chat window, in place of the vanilla one.
- `T` (or `OpenKey`) opens it; players can change the key.
- Lines fade out after `FadeSeconds`; while the chat is open you can scroll back.
- Arrow up and down bring back what you typed before.
- Commands work as always.

Roleplay chat, on the server:
- **Normal lines** are only heard within `LocalRange` metres (20), under the character's name. `LocalChat = false`
  makes every line global again.
- **`/me <action>`** describes what your character does, and **`/do <description>`** describes the scene. Both are
  seen within `ActionRange`.
- **`/ooc <message>`** is out of character, to everyone, under the player's own name (`Ooc`).
- The chat's markup that players type is removed: colour codes (6 and 8 digits, also hidden inside each other) and
  styles (`[b]`, `[i]`, `[u]`, `[s]`, `[sub]`, `[sup]`, `[url]`), so nobody can dress a line up as a server message.
  Ordinary brackets stay. The colours of each kind of line are in `Colors`.
  Tests: `luajit resources/[orp]/orp-chat/tests/stub_run.lua resources/[orp]/orp-chat`.

## orp-scoreboard
**F9** (`Key`) or **I** (`PlayersKey`) shows who is in town: how many players, the police, EMS and mechanics on duty,
and everyone with their character name and job (at most `MaxListRows`). The same keys or **Esc** close it again. The
board takes the keyboard only once the server answered, so a board that does not come up never holds the keyboard.
Tests: `luajit resources/[orp]/orp-scoreboard/tests/stub_run.lua resources/[orp]/orp-scoreboard`.

## orp-target: look at something, or press E, and pick from a menu
- **Left Alt** (`Key`) while looking at a player, a vehicle or a block opens a menu of what you can do with it. On a
  player: give cash, and for your job send an invoice, revive, cuff, search, fine, jail, records. On a vehicle: lock,
  fill up, garage, impound. Which options exist is in `PlayerOptions` and `VehicleOptions` in config.lua; an option
  only shows when its job and duty match and its command exists for you.
- **E points** of the bank and ATMs, the job centre, shops, the vehicle dealer, garages, the impound lot, properties,
  job lockers and the EMS supplies open the same menu: click an option (or press 1-9, or arrows and Enter), fill in an
  amount where asked, and confirm big steps with a second click. Esc goes back or closes; Left Alt (`Key`) closes the
  menu too. Shops show the game's own item names and icons (asked in parts, so one icon too big for an answer is left
  out and the rest still show). The chat commands keep working.
- A menu option runs the same chat command a player could type, so every check (money, job, distance) stays on the
  server.

For resource authors (server):
```lua
exports['orp-target']:OpenMenu(source, {
    title = 'Bakery', subtitle = 'Fresh today',
    items = {
        { header = true, label = 'Bread' },
        { item = 'foodBakedPotato', right = '$12', command = 'buy 1 {count}',
          inputs = { { name = 'count', label = 'How many', type = 'number', min = 1, max = 10, default = 1 } } },
        { label = 'Close the shop', command = 'closeshop', confirm = 'Close for today?' },
        { label = 'Sold out', disabled = true },
    },
})
```
Item fields: `label`, `description`, `right` (a price or value), `icon` (one or two characters), `item` (a game item:
its name and icon), `header`, `disabled`, `confirm`, `command` (without `/`, with `{name}` for each input), `inputs`
(`name`, `label`, `type` = `number`/`text`/`select`, `min`, `max`, `default`, `placeholder`, `maxLength`, `options`).
`exports['orp-target']:IsReady()` tells whether menus are available; `CloseMenu(source)` closes one. Client scripts
can open a menu with `exports['orp-target']:OpenMenu(menu)`, with `event`, `serverEvent` or `action` on an item, and
add look-at options with `AddBlockTarget`, `AddEntityTypeTarget` and `AddEntityTarget`.

A resource that works on many blocks by its own rules (every chair and bed, every crop) adds one option for all blocks
and says when it shows (client, orp-target 0.3.3+):
```lua
exports['orp-target']:AddGlobalBlockOption({
    id = 'my-resource:inspect',          -- the same id again replaces it; dropped when my-resource stops
    label = 'Inspect', icon = '?', distance = 3.0,
    canInteract = function(hit) return hit.block:find('^planted') ~= nil end,
    action = function(hit) print('looking at', hit.block, hit.blockPos.x, hit.blockPos.y, hit.blockPos.z) end,
})
```
`hit` is the block looked at (`block`, `name`, `distance`, `pos`, `blockPos`). Every look-at option may have
`canInteract(hit)`; it runs in the resource that added the option, and an error hides the option. Options with functions
are not kept over an ensure of orp-target: add them again on `onClientResourceStart` for `'orp-target'`. d8-sit adds
Sit, Lie down and Stand up this way when orp-target runs.

## orp-ui: item icons in parts (`orp-icons.js`)
Pages show the game's own item icons through Day8's built-in `__day8_icons`. One answer has to stay under 128 KB, and
some content packs ship item icons of 140 KB and more: one such icon made Day8 replace the whole answer with an error
("a NUI callback answer is 182 KB ... send it in parts"), and every icon of that request stayed blank. Every ORP page
that shows icons asks through `orp-icons.js` (a copy next to the page, the same as orp-ui's):

```js
// <script src="orp-icons.js"></script> before the page's own script
ORPIcons.request(post, ['gunPistol', 'foodCanChili'], (icons) => { Object.assign(myIcons, icons); repaint(); });
```

It asks at most 100 names per question (Day8 reads 200), follows `more`, and asks a failed batch again one icon at a
time, so only the icon that is too big stays missing (`null`). `post(name, data)` is the page's own helper; leave it
out to post to the page's resource. Test: `node resources/[orp]/orp-ui/tests/icons_test.js resources/[orp]/orp-ui`
(it also checks that no ORP page asks `__day8_icons` itself and that every copy is the same).
