# orp-core

The heart of Outpost Roleplay: characters, money, jobs with grades, society accounts and paychecks.
The heart of ORP, on Day8's Lua API. Server side only (no client part yet).

## For server owners
- `ensure orp-core` before every other `orp-` resource.
- Settings are in `config.lua` (made from `config.default.lua` on the first start): start money, paycheck
  interval, whether salaries come out of the society account, and the jobs with their grades and salaries.
- **Duty:** a job with `duty = { label, shape }` (police: the police station, EMS: the hospital) clocks
  in with `/duty` at that place. Only on duty does it get paychecks and dispatch calls. Jobs without
  `duty` are always on duty while online. Duty is not saved: leaving the server or changing jobs ends
  it, a promotion keeps it. `DutyAnywhere = true` allows `/duty` everywhere.
  **Upgrading from orp-core 0.1:** add the `duty` lines of `config.default.lua` to police and ambulance
  in your `config.lua`.
- **Jobs in the default config:** unemployed, police, ambulance (EMS), mechanic, taxi, trucker, and
  the gathering jobs lumberjack, miner and farmer (a small salary; they earn by selling, orp-jobs).
  **Upgrading from orp-core 0.2.0:** copy the new jobs and `Licenses` from `config.default.lua` into
  your `config.lua`, and import `sql/orp-core-002.sql`.
- **Character slots:** every player may have `MaxSlots` characters (3 by default, Day8Core 0.7.58+). Each has
  its own money, job, licences and identity; the game's own save (backpack, position, skills) is still shared.
- **The game's own systems:** `VanillaSystems` switches off the game's systems that ORP replaces with its own:
  the backpack, crafting, workstations (workbench, forge, ...), skills and perks, the character window, quests,
  the map and the player list, XP and learning from books, loot, parties, sleepers and the blood moon.
  orp-inventory (TAB), orp-crafting, orp-map (M) and orp-scoreboard (F9 or I) take their place. With every
  screen of the game's tab bar off, the tab bar is gone too (Day8Core 0.7.94+). Set an entry to `true` to keep
  it. Names: `inventory`, `crafting`, `workstations`, `skills`, `character`, `quests`, `map`, `players`, `xp`,
  `books`, `loot`, `party`, `sleepers`, `bloodmoon`. A bare Day8 server keeps all of them: this is ORP's choice, not Day8's.
  Loot comes back through orp-loot, which puts ORP's own containers in the game and decides for every container ([LOOT.md](LOOT.md)); without orp-loot, `loot = false` means no loot at all.
- Permissions: the admin commands need the ace `orp.admin` (7DTD admins always have it). Give it to staff
  with `add_ace group.staff orp.admin allow` in day8.cfg.

### Chat commands
| Command | Who | What |
|---|---|---|
| `/money` | everyone | your cash, bank and black money |
| `/job` | everyone | your job, grade and salary |
| `/pay <id> <amount>` | everyone | hand cash to a player within `PayDistance` metres (both are told, by character name) |
| `/duty` | jobs with a duty place | on or off duty, at the job's duty place |
| `/licenses` | everyone | your licences |
| `/coords` | admins (`CoordsAdminOnly`), or everyone | shows or hides your position and heading on screen (Day8Core 0.7.28+; older: one chat line) |
| `/society [job]` | bosses (and admins for any job) | the job's shared account |
| `/setjob <id> <job> <grade>` | `orp.admin` | sets a job |
| `/givemoney <id> <cash\|bank\|black> <amount>` | `orp.admin` | gives money |
| `/removemoney <id> <cash\|bank\|black> <amount>` | `orp.admin` | takes money |

## For resource developers
A *player* is an online source (number) or a SteamID64 (string), which also works for offline
players. Every call returns `ok, result` or `false, reason`; nothing throws.

```lua
local core = exports['orp-core']
local ok, balance = core:AddMoney(source, 'bank', 250, 'fishing job')
if not core:RemoveMoney(source, 'cash', price, 'shop') then return Notify(source, 'Not enough cash') end
core:SetJob(source, 'police', 1, 'hired by the chief')
local job = core:GetJob(source)        -- { name, grade, label, gradeName, gradeLabel, salary, boss }
for _, s in ipairs(core:GetPlayersWithJob('ambulance')) do ... end
core:AddSocietyMoney('mechanic', 500, 'repair invoice')
```

| Export | Returns |
|---|---|
| `GetCharacter(player)` | a copy of the character, or nil |
| `LoadCharacter(player, name)` | loads or creates the character |
| `UpdateCharacterInfo(player, { firstname, lastname, dob })` | for orp-identity |
| `ClearCharacterInfo(player)` | for orp-identity; clears name and date of birth, keeps money and job |
| `DeleteCharacter(player)` | for orp-identity; removes the character |
| `GetMoney(player, account)` | balance (account: cash, bank, black) |
| `AddMoney / RemoveMoney(player, account, amount, reason)` | `true, balance` or `false, reason` (never below 0) |
| `TransferMoney(from, to, account, amount, reason)` | `true` or `false, reason` (rolled back on failure) |
| `GetJob(player)`, `SetJob(player, job, grade, reason)` | job info / `true` or `false, reason` |
| `GetPlayersWithJob(job)`, `GetJobs()`, `GetOnlinePlayers()` | lists |
| `IsOnDuty(player)`, `SetDuty(player, on)`, `GetPlayersOnDuty(job)` | duty (online sources on duty) |
| `HasLicense(player, kind)`, `AddLicense / RemoveLicense(player, kind, by)`, `GetLicenses(player)`, `GetLicenseTypes()` | licences (`Licenses` in the config: weapon, driver, hunting, business) |
| `Notify(source, text, kind)` | a short notification (`info`, `success`, `error`); chat on an older Day8 |
| `GetSocietyMoney(job)`, `AddSocietyMoney / RemoveSocietyMoney(job, amount, reason)` | for jobs with `society = true` |

### Events
| Event | Arguments |
|---|---|
| `orp:playerLoaded` | source, character, created (true for a new character) |
| `orp:playerUnloaded` | source, SteamID64 |
| `orp:moneyChanged` | player, account, delta, balance, reason |
| `orp:jobChanged` | player, job, grade, oldJob, oldGrade |
| `orp:societyMoneyChanged` | job, delta, balance, reason |
| `orp:dutyChanged` | SteamID64, job, onDuty |
| `orp:licenseChanged` | player, kind, given |
| `orp:characterDeleted` | SteamID64 (remove your resource's own data for this player) |
| `orp:log` | category, message, data (for orp-logs: Discord) |

## How it stores data
- The character is one document per player (`SetPlayerData`, key `character`), with name, date of
  birth, job and the three accounts.
- Society accounts are resource values `society:<job>`.
- Every change uses Day8's atomic update (`UpdatePlayerData`, `UpdateResourceKvp`), so two events at
  the same moment never lose each other's change.
- **Money is never an item.** Items live on the player's machine and a cheating client could fake
  them; money stays on the server.


Paychecks and cash handed over (also "Give cash" in the player menu) show as notifications.

Tests: `luajit resources/[orp]/orp-core/tests/stub_run.lua resources/[orp]/orp-core`.

## Not yet (ORP 0.1 continues)
- Several characters per player and a creator screen: `orp-identity` (needs NUI for the screen).
- Offline admin commands by Steam id; Discord logs (`orp-logs`).
