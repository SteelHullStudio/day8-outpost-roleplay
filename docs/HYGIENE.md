# orp-hygiene

Optional survival hygiene per character, from 0 (filthy) to 100 (just washed). It drops over time and faster in the
heat, with hard work and with blood; it never blocks play. Below `Stink.Below` (30) others close by notice the smell,
below `Penalty.Below` (15) the character is Filthy: the game's `buffOrpFilthy` buff (a small stamina penalty).

## Washing
- Use a shower, sink, bathtub or water block with the game's use key, or look at one and type `/wash`
  (`Wash.Key` binds a key; none by default, because K is the phone: an old `Key = 'K'` binds nothing, with a line in
  the server log). `/washblock` names the block you look at.
- A wash takes `Wash.Seconds` (6) and gives `Wash.Restore` (60) points. Soap from your bag (`orpSoap`) adds
  `Soap.Bonus` (40), and is only used when it adds something: a wash that gets you clean on its own keeps the soap.
- A press while washing (also while the game takes the soap) says so and starts no second wash.
- Swimming and rain wash you slowly (rain up to 70, water up to 90).

## On screen
The ORP HUD shows a line from Dirty on (`Filthy · hygiene 10%`), next to orp-health's conditions. `/hygiene` shows the
value; every message is a notification.

## The filthy buff
The game keeps buffs with the player (in its save), not with the character. When a player stands in the world, the
buff is set as their current character needs it: a clean character loses one left from another character or from
before, a filthy one gets it back after death or a character switch. An `ensure` takes it off on stop and puts it back
on start. With `Enabled = false`, a buff left from before goes when the player spawns.

## For admins and other resources
`/sethygiene <player id> <0-100>` (ace). Exports: `GetHygiene(source)`, `SetHygiene(source, value)`,
`AddHygiene(source, delta)`, `Wash(source, points)`, `IsSmelly(source)`.

Tests: `luajit resources/[orp]/orp-hygiene/tests/stub_run.lua resources/[orp]/orp-hygiene`.
