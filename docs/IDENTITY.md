# orp-identity

Character registration: first name, last name and date of birth. For now with a chat command; the
HTML character creator (and several characters per player) comes with NUI in ORP 0.2 and uses the same
checks.

## For players
- On your first join you get a message: `/register <first name> <last name> <YYYY-MM-DD>`, for example
  `/register Mia Kowalski 1990-04-12`. The reminder comes back every few minutes until you register.
- `/id` shows your character's name, date of birth and age.
- You register once. To change it, ask the staff.

## Rules (config.lua)
- Names: letters, `-` and `'`; 2 to 20 characters; one word each (so no spaces in a last name yet; the
  HTML creator will allow them). Capitals are set for you: `mIA-lOUISE o'neil` becomes `Mia-Louise O'Neil`.
  Letters with accents are not accepted yet.
- Date of birth: a real date (leap years included), age `MinAge` to `MaxAge` (18 to 90).
- `UniqueNames = true`: every full name exists only once on the server (claimed atomically, so two
  players cannot take the same name at the same moment). A deleted character frees its name again, also when it is
  deleted outside the character screen (orp-core's `DeleteCharacter`); its look goes with it.

## Starter kit
New characters pick one starter pack in the character screen, after the clothing step and before the
review. Each pack shows its items the way the inventory does: the game's own icons, counts, the quality
stripe for tools and weapons, and a tooltip with the name and description. The icons come in parts; one that is too
big for one answer (some content packs ship very large icons) is left out, the others still show.

- The packs live in `config.lua` under `StarterKits.Packs`: `id`, `label`, `description`, `suits`
  (small tags such as jobs), `money` (cash) and `items` (`name` from the game's items, `count`,
  `quality` 1 to 6). The defaults are Survivor, Builder, Medic, Farmer and Mechanic.
- The screen only sends the pack id; the server checks it against the config and stores the choice with
  the character. The pack is handed over once, a few seconds after the first spawn (after the spawn
  menu when orp-spawn is running): items go into the bag and toolbelt, what does not fit drops at the
  player's feet. Choice and hand-over are logged (orp-logs, category `player`).
- A character that is deleted and made again in the same slot gets no second pack, unless
  `StarterKits.AgainAfterDelete = true`. `StarterKits.Enabled = false` removes the step.

## Safe while making a character
While the character screen is open, and until the player has spawned (orp-spawn's menu included), the
player is kept safe through Day8's `SetPlayerSafe` (no damage, cold, heat, hunger, thirst, zombies,
animals or players). On a Day8 version without it, `SetPlayerHeld` still keeps the player out of the
game while a screen is open.

## Staff
`/resetidentity <player id>` (`orp.admin`): clears name and date of birth so the player registers
again. Money and job stay. The old name becomes free again.

## For resource developers
| Export | Returns |
|---|---|
| `IsRegistered(player)` | true when the character has a name and date of birth |
| `Register(player, first, last, dob)` | `true, full name` or `false, reason` |
| `ResetIdentity(player)` | `true` or `false, reason` |
| `CheckName(s)`, `CheckDateOfBirth(s)` | the cleaned value, or `nil, reason` (for the HTML creator) |
| `GetStarterKits()` | the packs from the config |
| `GetStarterKit(player)` | `{ pack, chosenAt, given, givenAt }` or nil |
| `ChooseStarterKit(player, packId)` | `true` or `false, reason` (one pack per character) |
| `ResetStarterKit(player)` | lets the character pick and receive a pack again |

Event: `orp:identityRegistered` (player, full name, date of birth). The data itself is stored by
orp-core (`UpdateCharacterInfo`, `ClearCharacterInfo`).

Tests: `luajit resources/[orp]/orp-identity/tests/stub_run.lua resources/[orp]/orp-identity`.
