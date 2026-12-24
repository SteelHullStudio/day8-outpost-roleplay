# orp-admin

Player reports and staff tools. Staff need the ace `orp.staff`, admins `orp.admin` (7DTD admins
always have both). In `day8.cfg`, for example:
```
add_ace group.staff orp.staff allow
add_ace group.admin orp.admin allow
add_principal identifier.steam:7656119xxxxxxxxxx group.staff
```

| Command | Who | What |
|---|---|---|
| `/report <text>` | everyone | sends a report to the staff (cooldown `ReportCooldown`) |
| `/staff` | everyone | which staff members are online |
| `/reports` | staff | the open reports (10 at a time) |
| `/closereport <number> [note]` | staff | closes a report; the reporter gets the note when online |
| `/announce <text>` | staff | an announcement to everyone |
| `/kick <id> <reason>` | staff | kicks a player |
| `/ban <id> [30m\|12h\|7d\|2w\|permanent] <reason>` | admin | bans (Steam id and the licence owner, so Family Sharing copies too) |
| `/unban <SteamID64>` | admin | lifts a ban |
| `/bans` | admin | the last bans |

- Staff who join get a line with the number of open reports, once; a later spawn (a teleport, a respawn) repeats it only when there are more than before.
- Reports survive restarts (resource value `reports`, at most `MaxOpenReports`, oldest dropped first).
- Every staff action and report goes to `orp:log` (Discord through orp-logs).
- Exports: `GetOpenReports()`, `AddReport(source, text)`, `CloseReport(id)`.

## Staff panel
`/admin [players|reports|tools|creative]` opens the panel (staff); `CreativeKey` (U) and `/items` open the item menu
(`SpawnAce`), `StaffKey` (off by default) the staff tabs. The key that opens the panel closes it again, except while
typing in a field; Esc always closes.

- **Heal** gets a downed player back up (orp-ems ends the bleed-out and the medics' call when Day8 reports the
  revive), cures every orp-health injury and illness, and takes the game's own bad buffs away (bleeding, infection,
  dysentery, fire, radiation ...). The player is told who healed them.
- **Teleport to / bring / to reporter** go through Day8's `SetPlayerPosition`; a refused teleport says why.
- **Reports** reach open staff panels at once (new, claimed, closed); the reporter gets a notification when theirs is
  handled. The `/report` cooldown is kept per Steam account, so leaving and joining again does not reset it.
- **Weather** applies a d8-weather preset to every biome (`WeatherPresets`, names d8-weather knows) or goes back to the
  natural weather; without d8-weather running the panel says so. The old default list (with cloudy and bloodmoon, which
  d8-weather does not have) is replaced by the current one, with a line in the log.
- **Ban** from the panel or `/ban` reports a refusal (for example a player who left) instead of claiming success.
- **Spawning items**: when the game did not put them in the bag, they go to the player's feet; a refusal there reaches
  the staff member who spawned them.

Item icons in the panel come in parts through orp-ui's `orp-icons.js`: one icon too big for one answer is left out and the
others still show.

## Giving items

`/giveitem <player | all> <item> [amount] [quality]`, in chat or from the server console. The player is a number or
(a part of) the name when only one fits; the item is its name or its label, also in the player's own language. When an
item or player is unknown or more than one fits, the close ones are named. `all` gives to everybody in the game now,
one player per tick, with one line back ("given to 12 players, 1 had a full bag (it lies at their feet)").

The item menu has "Everyone in the game" next to the players. Rights: the spawn right for one player, and
`Config.Give.EveryoneAce` (default `orp.giveall`, admins always) for everyone at once. `Config.Give` also holds the most
at a time, whether the player gets a line and its text, and items that may never be given. The server checks right,
item, amount and quality again, and everything goes to the log with who gave what to whom. The same code gives items in
d8-admin for servers without the roleplay.

## Not yet
- Spectate.
- Refunds and a staff tag.
