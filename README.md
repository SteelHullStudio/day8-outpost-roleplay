# Outpost Roleplay (ORP)

Outpost Roleplay turns a 7 Days to Die server into a roleplay town: every player makes a character, gets a phone,
a bank account and a job, and the police, medics, mechanics, electricians and railway crews are other players.
It is a set of Lua resources for [Day8](https://day8.steelhullstudio.nl), the free platform for modded 7 Days to Die
servers, and it runs on a normal Day8 server next to the game as you know it.

**Download:** [Nexus Mods](https://www.nexusmods.com/7daystodie/mods/2717) · [CurseForge](https://www.curseforge.com/sdtd/mods/outpost-roleplay) · [GitHub releases](https://github.com/SteelHullStudio/day8-outpost-roleplay/releases)
**More about it:** https://day8.steelhullstudio.nl/resources/r/1-outpost-roleplay-orp

## The screens
- **Character screen:** up to three characters per player (`MaxSlots` in orp-core), each with a name, a date of birth and a starter kit.
- **Spawn picker:** the last place or a spawn point; nobody sees you until you pick.
- **HUD:** vitals, compass, place and time, money, job and duty, weather.
- **Inventory** on TAB: toolbelt, bag and what you wear, loot windows, stashes, giving to a player.
- **Phone** on K: messages, calls, contacts, bank, 911, city feed, directory.
- **Map** on M and a **minimap** above the vitals, with the server's blips and a waypoint.
- **Look-at menu** (E): bank, police actions, revive, invoices, doors, shops.
- **Casino:** blackjack, roulette, slots, poker, craps and the Vault, with chips and a jackpot.
- **Job screens:** the electrician's grid and work orders, power panels, the railway depot and dispatcher console.
- **Chat** with local range, /me, /do and /ooc, a **scoreboard**, and notifications in the same style.

## Not in it yet
- Places are set for the world Navezgane. On another world the banks, shops, job spots and homes have to be moved
  in the config files first.
- No vehicle shop models or clothing of its own: ORP uses the game's vehicles, items and clothes.
- Every job is played by players; there are no computer-run police or medics.
- `orp-railways` works only with d8-rails 0.7.1 and Day8Core 0.7.258 or newer (on the development channel until it
  is stable). Without them it stays off and the rest runs.

## Resources
All 37 are in `resources/[orp]/`.

| Resource | What | Docs |
|---|---|---|
| `orp-core` | characters, money (cash, bank, black), jobs and grades, duty, society accounts, paychecks | [docs/CORE.md](docs/CORE.md) |
| `orp-identity` | character registration (name, date of birth), unique names | [docs/IDENTITY.md](docs/IDENTITY.md) |
| `orp-spawn` | where a character starts after the character screen: the last location or a spawn point | [docs/SPAWN.md](docs/SPAWN.md) |
| `orp-items` | every item and recipe of the game, defined in Lua: ORP owns both configs | [docs/ITEMS.md](docs/ITEMS.md) |
| `orp-inventory` | the inventory on TAB: toolbelt, bag and what you wear, loot windows, stashes, giving to a player | [docs/INVENTORY.md](docs/INVENTORY.md) |
| `orp-crafting` | ORP's own workbenches in place of the game's crafting: recipes per bench, job benches on duty | [docs/CRAFTING.md](docs/CRAFTING.md) |
| `orp-loot` | ORP's own loot containers by category and job caches, put in the game and on the game's container blocks; safe zones, towns, rules and overrides | [docs/LOOT.md](docs/LOOT.md) |
| `orp-logs` | ORP logs to Discord webhooks, in batches | [docs/LOGS.md](docs/LOGS.md) |
| `orp-admin` | /report, staff list, announcements, kick, ban | [docs/ADMIN.md](docs/ADMIN.md) |
| `orp-bank` | banks and ATMs: deposit, withdraw, transfer, statement | [docs/BANK.md](docs/BANK.md) |
| `orp-billing` | invoices from EMS, mechanics and taxi drivers, paid into the job account | [docs/BILLING.md](docs/BILLING.md) |
| `orp-jobcenter` | job centre (public jobs) and hiring, firing and promotion by bosses | [docs/JOBCENTER.md](docs/JOBCENTER.md) |
| `orp-jobs` | trucker deliveries and job lockers | [docs/JOBS.md](docs/JOBS.md) |
| `orp-dispatch` | calls to jobs (/911, /ems, /mechanic, /taxi), /calls, /respond, /panic | [docs/DISPATCH.md](docs/DISPATCH.md) |
| `orp-police` | cuffs, search, fines, jail, police record | [docs/POLICE.md](docs/POLICE.md) |
| `orp-ems` | medics: death alerts, the downed state and revives (`day8_downed true`), hospital bill, medical supplies | [docs/EMS.md](docs/EMS.md) |
| `orp-health` | injuries and illnesses from the game's own (bleeding, sprain, broken leg, concussion, infection, dysentery, food poisoning), cured with the game's medical items or by a medic | [docs/HEALTH.md](docs/HEALTH.md) |
| `orp-hygiene` | optional hygiene per character: it drops over time, others notice the smell, and filthy costs a little stamina | [docs/HYGIENE.md](docs/HYGIENE.md) |
| `orp-electrician` | the electrician job on Day8's power grid: the plant and substations, faults to repair, a workshop, work orders, the connection of every property | [docs/ELECTRICIAN.md](docs/ELECTRICIAN.md) |
| `orp-railways` | the railway job on Day8 trains: driving, freight contracts and routes, a dispatcher console, depots, licences (needs d8-rails) | [docs/RAILWAYS.md](docs/RAILWAYS.md) |
| `orp-vehicles` | dealer, gas stations, registration papers, plates, car keys and locks | [docs/VEHICLES.md](docs/VEHICLES.md) |
| `orp-fuel` | petrol pumps that fill a vehicle's tank for money | [docs/FUEL.md](docs/FUEL.md) |
| `orp-housing` | houses and rooms to rent or buy, keys, rent and eviction, protection and a break-in alarm | [docs/HOUSING.md](docs/HOUSING.md) |
| `orp-power` | electricity without a cable to every lamp: panels, circuits, timers, hidden wires, meters and bills | [docs/POWER.md](docs/POWER.md) |
| `orp-trader` | traders, shops, black market and job buyers: stock, moving prices, deals, reputation, licences, robberies | [docs/TRADER.md](docs/TRADER.md) |
| `orp-casino` | a casino with chips: blackjack, roulette, slots, poker, craps and the Vault, with a progressive jackpot; every result is decided on the server | [docs/CASINO.md](docs/CASINO.md) |
| `orp-ui` | the shared look of every ORP screen (colours, type, panels, buttons, fields) and the item icons | [docs/UI.md](docs/UI.md) |
| `orp-hud` | the HUD in place of the vanilla one: vitals, compass, place and time, money, job and duty | [docs/UI.md](docs/UI.md) |
| `orp-notify` | notifications and Press-E prompts in the ORP style | [docs/UI.md](docs/UI.md) |
| `orp-chat` | the chat window, roleplay chat (local range, /me, /do, /ooc) | [docs/UI.md](docs/UI.md) |
| `orp-target` | look at something, or press E, and pick from a menu | [docs/UI.md](docs/UI.md) |
| `orp-scoreboard` | who is in town: players, and the police, EMS and mechanics on duty | [docs/UI.md](docs/UI.md) |
| `orp-map` | the world map on M: roads, water and relief, every POI by tier, the server's blips, a waypoint | [docs/MAP.md](docs/MAP.md) |
| `orp-minimap` | a small map above the vitals: the terrain around you, blips, players near you, the waypoint | [docs/MAP.md](docs/MAP.md) |
| `orp-phone` | a smartphone on K: messages, calls (with orp-voice), contacts, bank, 911, city feed, directory | [docs/PHONE.md](docs/PHONE.md) |
| `orp-weather` | the weather line of the HUD: condition, temperature, wind and shelter | |
| `orp-voice` | Day8 voice in town: job radios on duty, phone calls, whisper, normal or shout | [orp-voice/README.md](resources/%5Borp%5D/orp-voice/README.md) |

## Install it on your server
You need a Day8 server. If you have none yet: on Linux (Debian or Ubuntu) first
`sudo apt install curl tar unzip python3 lib32gcc-s1`, then `curl -fsSL https://day8.steelhullstudio.nl/downloads/server/install.sh | bash`,
on Windows (PowerShell) `irm https://day8.steelhullstudio.nl/downloads/server/install.ps1 | iex`, or the
[hosting guide](https://day8.steelhullstudio.nl/host/) for Pterodactyl and by hand. Use the world Navezgane and the
game mode `vanilla` (both are the default).

1. Stop the server: `shutdown` in the server console (see step 5), or stop it in your host's panel.
2. Unpack the ORP zip. Copy its `resources/[orp]` folder, with the brackets, into the server's `resources` folder, so you get
   `resources/[orp]/orp-core`, `resources/[orp]/orp-ui` and so on.
3. Open `resources/resources.cfg` and add these lines at the end (leave out `orp-railways` without d8-rails):
   ```
   ensure orp-core
   ensure orp-ui
   ensure orp-notify
   ensure orp-target
   ensure orp-items
   ensure orp-inventory
   ensure orp-identity
   ensure orp-spawn
   ensure orp-hud
   ensure orp-chat
   ensure orp-map
   ensure orp-minimap
   ensure orp-weather
   ensure orp-scoreboard
   ensure orp-phone
   ensure orp-voice
   ensure orp-bank
   ensure orp-billing
   ensure orp-dispatch
   ensure orp-jobcenter
   ensure orp-jobs
   ensure orp-police
   ensure orp-ems
   ensure orp-health
   ensure orp-hygiene
   ensure orp-crafting
   ensure orp-loot
   ensure orp-trader
   ensure orp-vehicles
   ensure orp-fuel
   ensure orp-housing
   ensure orp-power
   ensure orp-electrician
   ensure orp-casino
   ensure orp-admin
   ensure orp-logs
   ensure orp-railways
   ```
4. Open `day8.cfg` and add the downed state (players who go down wait for a medic) and your staff:
   ```
   day8_downed true
   add_ace group.staff orp.staff allow
   add_ace group.admin orp.admin allow
   add_principal identifier.steam:76561198000000000 group.admin
   ```
   Put your own Steam id (17 digits, on your Steam profile page under Account details) in the last line. The game's own
   admins have these rights already.
5. Start the server (with the Linux installer: `~/day8-server/start.sh`). Type `resources` in the server console: every
   ORP resource should say `running`, and the last line `0 with an error`; `orp-railways` says `stopped` and why when
   d8-rails is not there. The console is your host's console, or on the server machine itself `telnet localhost 8081`.
   The server's log (`logs/latest.log` with the Linux installer) has a line for every resource too, and a `storage:`
   line that says where ORP keeps its data. Stop the server with `shutdown` in the console.
6. Players join with the [Day8 Launcher](https://day8.steelhullstudio.nl/launcher/) and see the character screen first.

Each resource writes a `config.lua` next to its files on the first start. Change your server there (prices, jobs,
places, texts), never in the code: an update of ORP keeps your `config.lua`.

## What it needs
- 7 Days to Die 3.5 with Day8Core 0.7.247 (stable) or newer. `orp-railways` needs Day8Core 0.7.258 and d8-rails 0.7.1.
- Navezgane (see "Not in it yet").
- **No database.** Day8 keeps characters, money, homes, stashes and records in the server's own storage, in the save
  folder, and keeps them through restarts. `sql/orp.sql` is only for owners who also run MariaDB or MySQL through
  [d8-mysql](https://github.com/SteelHullStudio/day8-mysql): ORP then keeps a copy of the stashes there. Without it
  nothing is missing. With it: import `sql/orp.sql` into an empty database, set up d8-mysql as its own README says, and
  put `ensure d8-mysql` above `ensure orp-core`; the `storage:` line in the log then says that the stashes are copied.
- Players: the game on Steam and the Day8 Launcher.

## Places in the world
Every ORP place has a spot to stand on with "Press E": banks and ATMs, the job centre, duty at the police
station and hospital (for that job only), supplies, the depot and delivery points, job lockers, the vehicle dealer, gas stations,
every home, and every shop. Messages show as short notifications. The spots are in each resource's `config.lua` (`point`).

## Configuration
Each ORP resource has a `config.lua` with commented settings: prices, jobs, cooldowns, texts. Server owners change those and never the code. See day8-core `docs/RESOURCES.md` for how config files work.

## License
MIT, see [LICENSE](LICENSE). Everyone may change ORP for their own server, also privately.

## Models, icons and sounds
ORP ships only assets that can be MIT licensed with it: our own work, or assets under CC0 or MIT.
- ORP does not bundle or depend on the Feel models or other asset-pack models. Their licences do not allow redistribution or relicensing.
- Feel is a separate Day8 content pack that works without ORP. A server may run it next to ORP; ORP can mention it as an optional extra, never require it.
