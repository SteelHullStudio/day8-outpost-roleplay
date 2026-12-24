# orp-ems

Medics. A death alerts every medic on duty with the position, a respawn costs a hospital bill that goes
to the EMS account, and medics on duty take medical supplies at the hospital, paid by that account.
Medics are hired through `orp-jobcenter` (`/hire` by the chief of medicine) and go on duty with
`/duty` at the hospital (orp-core).

## For players
| Command | What |
|---|---|
| `/ems <message>` | calls an ambulance (orp-dispatch) |
| `/medics` | how many medics are on duty |
| `/giveup` | when downed (later, see below): respawn after `BleedOutSeconds` |

When you die, the medics on duty get your position and the cause, and you see how many got it. When
you respawn, the hospital bills `RespawnFee` (250) from your bank, or what is left there.

The medics' call for a person (orp-dispatch, with its map blip) closes by itself once there is nothing left to do:
the person is revived, respawns, or leaves. A downed player who gives up or bleeds out stays one call, not two.
Every revive counts, not only a medic's: after staff heal somebody (orp-admin) or another resource calls
`RevivePlayer`, the call closes and the bleed-out stops. Before a bleed-out or `/giveup` ends a life, the game is asked
whether that player is really still down, and a player who bleeds out is told so.
Results (revived, the hospital bill, supplies) show as notifications.

**The cause, on screen.** The downed screen's first line names what took the player down, and the death itself is
named in a notification and a chat line ("You died: a zombie."), because the game's own death screen cannot show it.
The medics' call and the logs carry the same cause. It is the killer when there is one (another player, a zombie, an
animal); otherwise the last hit Day8 reported (a fall, fire, drowning ...), where orp-health names its own conditions
(Bleeding, Infection (stage 4)); otherwise the first game buff from `DeathCauseBuffs` the player has (Starving,
Dehydrated ...). A bleed-out is told as such once; a `/giveup` needs no notice.

## For medics
| Command | Where | What |
|---|---|---|
| `/duty` | hospital | on or off duty (orp-core) |
| `/calls`, `/respond <call>`, `/closecall <call>`, `/panic` | anywhere | orp-dispatch |
| `/supplies` | anywhere | the supply list with prices |
| `/takesupplies <number>` | hospital | the items drop at your feet; once per `SupplyCooldownMinutes` |
| `/revive <id>` | within `ReviveDistance` | later, see below |

Medics heal other players with the game's own items (bandages and first aid kits used on someone
else) and charge the treatment with `/bill <id> <amount> <reason>` (orp-billing).

## What waits for Day8 (day8-core#42)
- **Hospital respawn:** with `SetPlayerPosition` players wake up at `RespawnPoint` (check it in game).
- **Downed instead of dead:** with the `playerDowned` event and `RevivePlayer`/`KillPlayer`, a lethal
  hit downs the player, medics `/revive` them for `ReviveFee` (no hospital bill), and after
  `BleedOutSeconds` the player may `/giveup`.

orp-ems switches these on by itself; the start line in the server log says which natives it waits for.

## Location (Navezgane)
`hospital_01` at (1151, 61, 637), 100 x 100 blocks, in the east, near the auto mechanic.

## For resource developers
`ReportDeath(player, pos, cause)`, `ChargeRespawn(player)`, `GetLastDeath(player)`,
`TakeSupplies(medic, index)`, `GetSupplies()`, `Revive(medic, target)`, `IsDowned(player)`.
Everything goes to `orp:log` category `ems`.

Tests: `luajit resources/[orp]/orp-ems/tests/stub_run.lua resources/[orp]/orp-ems`.

## Database
`sql/orp-ems.sql`: `orp_ems_deaths`, `orp_ems_supplies`. See CONTRIBUTING.md, "Database".
