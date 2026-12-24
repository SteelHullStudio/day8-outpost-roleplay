# orp-jobs

Work for the public jobs anyone can take at the job centre:
- **Truckers** deliver cargo across the map and are paid by distance.
- **Lumberjacks, miners and farmers** gather the game's own resources and sell them at the job buyers in orp-trader.
- **Job lockers** give staff on duty supplies paid by their job account (mechanics: repair kits and gas).

## Truckers
| Command | Where | What |
|---|---|---|
| `/startdelivery` | the depot | `CargoCount` (3) cargo crates drop at your feet and you get a destination |
| `/route` | anywhere | destination, distance and direction, time left, pay |
| `/deliver` | the destination | hands in all crates (the game takes them from your bag) and pays you, once |
| `/canceldelivery` | anywhere | ends the route; the crates are worthless then |

Press E at the depot and the destination for the same; every result shows as a notification. A route past its time
limit makes way for a new one at the depot. Between two routes the depot says how long to wait.

Pay is `BasePay + PayPerKm` x the distance in km (straight line from the depot), into the bank. The
haulage job's account gets `SocietyPercent` (10%) on top for the owner. A delivery faster than
`MaxSpeed` (40 m/s) is refused and logged, and one after the time limit
(`SecondsPerKm` x km + `ExtraSeconds`) is not paid. Crates can be stolen on the way: a thief with
their own route can hand them in. Leaving the server ends the route.

**Navezgane:** the depot is the warehouse in the south-west town (next to the bank). The seven
destinations are the two industrial-park sites, the sawmill, the big farm, the auto parts store, the coal factory and the mine.

## Gathering jobs
Lumberjacks, miners and farmers sell at the job buyers in orp-trader (lumber yard, mine, quarry, farmers
market): `/prices`, `/sell <item> <count|all>`, fixed prices into the bank, 5000 a day. See
[TRADER.md](TRADER.md).

## Job lockers
`/locker` at a locker lists it; `/locker <number>` takes the supplies (members of the job on duty,
paid by the job account, once per `LockerCooldownMinutes`; it says how long until the next time). Navezgane: the garage at the auto
mechanic (repair kits, gas cans) for mechanics.

## Content
`content/items.lua` adds `orpCargoCrate`, a crate with the cardboard box icon, no value at traders.


## Work truck (Day8Core 0.7.46+)
At `/startdelivery` a work truck (`Truck.item`, the game's 4x4 truck `vehicleTruck4x4Placeable`) appears next to the trucker when they have none yet:
theirs, with a `JOB` plate and a full tank. It stays for the next routes, so the trucker can drive back to the
depot. It goes when they leave the server or switch to another character (both also end the route), or stop being a
trucker; a truck with someone in it goes once they step out. `Truck = nil` turns it off. A `config.lua` that still has
the old name `vehicle4x4TruckPlaceable` (no item of this game) gets `vehicleTruck4x4Placeable`, with a line in the log.

## For resource developers
`GetRoute(destination)` (distance, pay, minimum and limit seconds), `StartDelivery(player, destination?)`,
`GetActiveRoute(player)`, `SettleDelivery(player, destination, startedAt, now)`,
`TakeFromLocker(player, locker, index)`. Event
`orp:deliveryDone` (SteamID64, destination, metres, seconds, pay); everything goes to `orp:log`
category `jobs`.

## Database
`sql/orp-jobs.sql`: `orp_jobs_deliveries` (and `orp_jobs_sales`, unused since the buyers moved to orp-trader). See CONTRIBUTING.md, "Database".

Tests: `luajit resources/[orp]/orp-jobs/tests/stub_run.lua resources/[orp]/orp-jobs`.
