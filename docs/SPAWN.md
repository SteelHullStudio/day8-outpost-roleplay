# Spawn (orp-spawn)

After the character screen, players pick where they start: **Last Location** (where this character left the world)
or one of the spawn points in `Config.Locations`.

## How a join goes

1. A joining player waits at `WaitingSpot`, high in the air, unseen, frozen and safe (Day8 `SetJoinHold`), so the world
   around their last position is not loaded or shown before they choose it. `HoldJoins = false` lets them join where
   they were saved instead.
2. The character is chosen (orp-identity); the spawn picker opens.
3. The player is moved to the chosen place and stays safe for `SafeAfterSpawnSeconds` while the ground loads.

A player who died, joined dead or left while downed is only offered the hospital (orp-ems).
If the picker never opens, the player is let go at their last position after `SafeTimeoutSeconds`.

## Last location

- Saved per character every 15 seconds, when the player leaves, and when they switch to another character: the old
  character keeps the exact spot it left, and the new character saves nothing until it has spawned somewhere itself.
- The waiting spot is never saved as a last location.
- Without a saved position yet, Last Location is where the game had the player before the join.

## Settings (`config.lua`)

| Setting | Default | |
|---|---|---|
| `OpenOnCharacterReady` | `true` | The picker after the character screen |
| `SpawnCommandAce` | `'orp.admin'` | Who may open the picker with `/spawn` (a teleport); `false` for nobody |
| `AllowLastLocation` | `true` | Offer Last Location |
| `HoldJoins`, `WaitingSpot` | `true`, high above Diersville | Where joining players wait |
| `SafeAfterSpawnSeconds`, `SafeTimeoutSeconds` | 3, 120 | |
| `Locations` | Navezgane towns, hospital, police | `{ id, name, subtitle, x, z }` (`y` optional: the ground otherwise) |

## For other resources (server exports)

`OpenSpawnMenu(source)`, `HandlesSpawn()`, `IsWaiting(source)` (still has to pick a spawn point). Event
`orp-spawn:spawned` (source, location id).

## Storage

The resource's own KVP: `lastpos:<character id>`; `pending:<source>` while a player picks (an `ensure` brings the
picker back to exactly those players).

Tests: `luajit resources/[orp]/orp-spawn/tests/stub_run.lua resources/[orp]/orp-spawn`.
