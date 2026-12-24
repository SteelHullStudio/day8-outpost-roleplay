# orp-vehicles

Buying, owning and fuelling vehicles. The vehicles are the game's own: the dealer hands over the
placeable item (bicycle, minibike, motorcycle, 4x4 truck, gyrocopter), the buyer places it and drives.
orp-vehicles keeps the registration papers: owner and plate. With Day8Core 0.7.45 or newer, a placed
vehicle is bound to its papers and gets car keys.

## For players
| Command | Where | What |
|---|---|---|
| `/dealer` | anywhere | the catalog with prices |
| `/buyvehicle <model>` | dealer | paid from the bank; the vehicle drops at your feet with a plate on the papers |
| `/sellvehicle <plate>` | dealer | pick the vehicle up first; the dealer pays `SellBackPercent` (50%) of the price |
| `/myvehicles` | anywhere | your registered vehicles and plates |
| `/transfervehicle <id> <plate>` | next to the new owner | hands the papers over |
| `/fuel <cans>` | gas station | gas cans (`ammoGasCan`) for cash, at most `FuelMaxPerPurchase` |
| `/refuel` | gas station, next to your vehicle | fills the tank: `RefuelPricePerPercent` (2) per percent, paid in `FuelAccount` (Day8Core 0.7.45+) |

Police on duty: `/runplate <plate>` shows the model and the registered owner.
Admins (`orp.admin`): `/givevehicle <id> <model>` gives and registers a vehicle.
Results (bought, sold, papers handed over, gas cans) show as notifications; lists stay in the chat.

## Locations (Navezgane)
- **Navezgane Motors:** `carlot_02` at (913, 61, -1812), south, near Trader Bob.
- **Gas stations:** the nine `gas_station` POIs, each a sphere of 25 to 30 m.

## Settings
`Catalog` (model, label, item, price), `SellBackPercent`, `DealerSociety` (a job account that receives
sales, or nil), `MaxVehicles` (5), `PlatePrefix` ('NAV': plates like NAV-0042), `FuelItem`,
`FuelPrice` (4 per can), `FuelMaxPerPurchase`, `FuelAccount` ('cash'), `GasStations`.

## Keys and locks (Day8Core 0.7.45+)
When a bought vehicle is placed, it gets its owner and plate, and it is locked. The owner and anyone
with a key can still drive it; anyone else can't get in. A vehicle that was picked up and placed again gets its
plate, owner, lock and keys back.

| Command | Where | What |
|---|---|---|
| `/lock` | next to the vehicle | locks or unlocks the nearest vehicle you own or have a key for |
| `/givekeys <id>` | next to your vehicle | gives that player a key |
| `/takekeys <id>` | next to your vehicle | takes the key back |

A transfer of the papers gives new keys: the seller and the seller's key holders can no longer use the vehicle or
pick it up. Settings: `LockOnPlace` (true), `KeyRange` (6 m).

The game knows players, not characters: the vehicle's owner and key holders are Steam accounts. So every character of
the owner's account may use it, and a character on slot 2 or higher owns and holds keys like one on slot 1.

## Map
The dealer and the gas stations are on the map and the compass (Day8Core 0.7.44+, `Blips`).

## Garages and impound (Day8Core 0.7.46+)
| Command | Where | What |
|---|---|---|
| `/garage` | anywhere | your stored and impounded vehicles |
| `/garage store` | at a garage, next to your vehicle | puts it away, with its contents, fuel, damage, lock and keys |
| `/garage take <plate>` | at any garage | brings it back next to you (`GarageFee` from the bank, 0 by default) |
| `/impound` | next to a registered vehicle | police on duty tow it to the impound lot |
| `/unimpound <plate>` | at the impound lot | the owner pays `Impound.fee` (500) into the police account and gets it back |

Garages: Navezgane Motors and the auto mechanic. The impound lot is at the police station. All three are on the
map. A stored vehicle can only come back once, so it can't be doubled.

## What comes next
Garage slots per player and towing fees that grow with time.

## For resource developers
`BuyVehicle(player, model)`, `SellVehicle(player, plate)` (returns the result, or `true, 'pending'`
followed by the event `orp:vehicleSold` (SteamID64, plate, ok, amountOrReason), because Day8 exports
cannot carry functions), `RegisterVehicle(player, model, price)`, `TransferVehicle(from, to, plate)`,
`GetVehicles(player)`, `FindPlate(plate)`, `BuyFuel(player, cans)`, `GetCatalog()`. Everything goes to
`orp:log` category `vehicles`.

## How it stores data
Player data `vehicles` (plate, model, label, price, time, the entity id, garage or impound); resource values
`plateCounter`, `plate:<plate>` (owner and model, for `/runplate`), `keys:<plate>` and `impound:<plate>`. The
counter wraps at 10000; a plate that is still registered or impounded is skipped, so no two vehicles share one.
`orp:characterDeleted` frees a player's plates and keys.

Tests: `luajit resources/[orp]/orp-vehicles/tests/stub_run.lua resources/[orp]/orp-vehicles`.

## Database
`sql/orp-vehicles.sql`: `orp_vehicles` (with room for the entity id and the garage blob). See
CONTRIBUTING.md, "Database".
