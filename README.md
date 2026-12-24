# Outpost Roleplay (ORP)

The roleplay framework for [Day8](https://day8.steelhullstudio.nl), the platform for modded 7 Days to Die servers. ORP is a set of Lua resources with the `orp-` prefix:
- identity and characters, money, jobs, permissions;
- its own HTML interface: HUD, inventory, phone.

**More about it:** https://day8.steelhullstudio.nl/resources/r/1-outpost-roleplay-orp · **Download:** [Nexus Mods](https://www.nexusmods.com/7daystodie/mods/14633) or the [releases](https://github.com/SteelHullStudio/day8-outpost-roleplay/releases) here.

It runs on a normal Day8 server: the base is the vanilla game with every system on, and each ORP resource switches off only the vanilla system it replaces (orp-trader the vanilla traders), and turns it back on when it stops.

## Status
Early development. The roadmap is in this repository's [milestones](https://github.com/SteelHullStudio/day8-outpost-roleplay/milestones):
- **ORP 0.1:** orp-core, plus bridges for the Feel mods.
- **ORP 0.2:** the ORP UI.

## Resources
All 38 are in `resources/[orp]/`.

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
| `orp-daily` | a daily reward with a streak: more for every day in a row, in a week screen | [docs/DAILY.md](docs/DAILY.md) |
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
1. [Set up a Day8 server](https://day8.steelhullstudio.nl/host/) with the world Navezgane and the game mode `vanilla`.
2. Download ORP (the [releases](https://github.com/SteelHullStudio/day8-outpost-roleplay/releases) here) and copy its `resources/[orp]` folder into your server's `resources/` folder.
3. In `resources/resources.cfg`, write `ensure orp-core` first, then an `ensure` line for each other ORP resource. Leave out `orp-railways` if you do not run d8-rails.
4. Give your staff their rights in `day8.cfg`. The game's own admins have them already.
   ```
   add_ace group.staff orp.staff allow
   add_ace group.admin orp.admin allow
   add_principal identifier.steam:7656… group.admin
   ```
5. Add `day8_downed true` to `day8.cfg` for the downed state.
6. Restart, and type `resources` in the server console to see what runs. Each resource writes a `config.lua` on its first start: change your server there, never in the code.

## What it needs
- 7 Days to Die 3.5 and Day8Core, stable 0.7.214 or newer.
- Navezgane. Every ORP place is set for it; another world means moving those places in the config files.
- No database: Day8 keeps the data. MySQL through d8-mysql is optional.
- d8-rails, for `orp-railways` only.
- For players: the game on Steam and the Day8 Launcher.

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
