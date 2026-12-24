# orp-police

The police job: cuffs, searching and confiscating, fines that go to the police account, and jail with
time served. Officers go on duty with orp-core's `/duty` at the station; `/911` and the other calls are
orp-dispatch. Police are hired through `orp-jobcenter` (`/hire` by the
chief); the jobs that count as police are in `PoliceJobs`.

## For players
| Command | What |
|---|---|
| `/911 <what is happening>` | calls every officer on duty, with your position (orp-dispatch) |
| `/cops` | how many police are on duty |
| `/fines`, `/payfine <number\|all>` | your unpaid fines, paid from your bank |
| `/jailtime` | time left in jail; it only counts while you are online |

## For officers
| Command | Where | What |
|---|---|---|
| `/duty` | station | on or off duty (orp-core); everything below needs duty |
| `/cuff <id>`, `/uncuff <id>` | within `InteractDistance` | |
| `/search <id>` | within `InteractDistance`, suspect cuffed | lists their bag and toolbelt |
| `/confiscate <id> <item> [count]` | within `InteractDistance`, suspect cuffed | takes items into evidence |
| `/fine <id> <amount> <reason>` | within `FineDistance` | writes a fine (at most `MaxFine`) |
| `/cancelfine <id> <number>` | anywhere | cancels a wrong fine |
| `/jail <id> <minutes> <reason>` | suspect inside the jail zone | at most `MaxJailMinutes`; takes the cuffs off |
| `/unjail <id>` | anywhere | releases a prisoner (also `orp.admin`) |
| `/records <id or SteamID64>` | anywhere | unpaid fines, jail, cuffs, licences and the last 8 record lines |
| `/givelicense <id> <weapon\|driver\|hunting>`, `/revokelicense ...` | anywhere | from grade `LicenseGrade` (2); shops such as Liberty Arms ask for them |
| `/calls`, `/respond <call>`, `/closecall <call>`, `/panic` | anywhere | orp-dispatch |

Officers go off duty when they leave the server or the police job, and are only paid on duty.
Every result shows as a notification, to the officer and to the suspect (cuffed, fined, jailed, released, a licence);
lists (a search, `/fines`, `/records`) stay in the chat.

## Teleport and cuffs (Day8Core 0.7.18 or newer)
- **Cuffs** put the buff `buffOrpCuffed` on the player (`content/buffs.lua`): no items at all (weapons,
  tools, food, medicine, placing, bare hands), no looting, slow walking, no real running, no jumping.
  Death does not take it off, the game keeps it across a reconnect, and orp-police puts it back on join.
  The game keeps the buff with the player, not the character: playing another character takes it off, and coming
  back to the cuffed character puts it back.
  Opening one's own backpack is still possible, but nothing in it can be used.
- **Jail** puts the prisoner in `JailCell`, brings them back when they walk out of the jail zone, and
  releases them at `ReleasePoint`. Check both positions in game for your station.

On an older Day8Core, orp-police still runs: jail is a record with a timer and an escape alert to every
officer on duty, and cuffs are only a state. The start line in the server log says which it is
(`ready, with teleport and cuff buff`).

## Location (Navezgane)
`police_station_03` at (-452, 76, 1742), 60 x 60 blocks, in the south-west town. The jail is the same
building by default; `prison_01` (683, 76, 1836, 100 x 100) is an option once its zombies are cleared.

## For resource developers
A player is a source or a SteamID64; officer actions need the officer on duty; no distance checks.
`IsPolice`, `SetDuty(player, on)`, `IsOnDuty`, `GetOnDuty()`, `CountOnDuty()`, `Cuff(officer, target)`,
`Uncuff`, `IsCuffed`, `Fine(officer, target, amount, reason)` (returns the fine number), `GetFines`,
`PayFine(player, number|'all')`, `CancelFine(officer, target, number)`, `Jail(officer, target, minutes,
reason)`, `Release(player, reason)`, `GetJail`, `GetRecord`. Calls for robberies, alarms or zombie
incidents: `exports['orp-dispatch']:AddCall('police', ...)`. Everything goes to `orp:log` category `police`, so
orp-logs can send it to a Discord channel (`orp_logs_webhook_police`). When cuffs go on or off (jail takes them
off too), `orp-police:cuffChanged` fires with the player's source (nil when not in town), true or false, and the
character id; orp-voice and orp-phone use it to take the radio and end a phone call.

## How it stores data
Player data `fines`, `jail`, `cuffed`, `record` (the last `RecordLines`); resource values `nextFine`
and `evidence` (the last 200). `orp:characterDeleted` removes a
player's police data.

Tests: `luajit resources/[orp]/orp-police/tests/stub_run.lua resources/[orp]/orp-police`.

## Database
`sql/orp-police.sql`: `orp_police_fines`, `orp_police_jail`, `orp_police_cuffs`, `orp_police_records`,
`orp_police_evidence`. See CONTRIBUTING.md, "Database".
