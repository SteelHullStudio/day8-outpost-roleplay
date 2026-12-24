# orp-housing

Homes at real places on the map. Players rent a house or a room in a motel or apartment block, or buy
a house, and give keys to friends. Rent comes from the bank every period; after too many missed
payments the tenant is evicted. Who may build, break and open doors inside a house comes with Day8's
protected areas (day8-core#44).

## For players
| Command | Where | What |
|---|---|---|
| `/properties` | anywhere | every property: free or taken, rent, price, distance |
| `/rent` | on the property | pays the first period; rooms get a number |
| `/buyproperty` | on a house | paid from the bank |
| `/myproperties` | anywhere | your homes, rent paid until, unpaid periods |
| `/moveout <property>` | anywhere | ends a rent |
| `/sellproperty <property>` | anywhere | sells a bought house to the city for `SellBackPercent` (70%) |
| `/givekey <id> <property>`, `/takekey <id or SteamID64> <property>` | anywhere | houses only |

Walking onto a free property shows its prices. With `TrespassAlert` a resident who is online hears
when someone without a key walks onto their house (once per `TrespassCooldownMinutes` per visitor).
Admins (`orp.admin`): `/evict <id or SteamID64> <property>`.

## Rent
Rent is charged every `RentPeriodHours` (24 real hours) from the bank, also while the tenant is
offline (checked every 5 minutes, so nothing is lost over a restart). A missed payment counts as
arrears and the tenant is told; after more than `MaxArrears` (3) unpaid periods the tenant is evicted.
Missed rent stays owed: the next collection takes it as well, as far as the bank allows, and only what is paid comes
off the count (skipping three periods and paying the fourth no longer makes the three free).

Results (rented, bought, moved out, sold, keys given or taken, rent paid or missed, evicted) show as notifications,
also to the other player; lists (`/properties`, `/myproperties`) stay in the chat.

## Properties (Navezgane)
- **South-west town** (bank, job centre, courthouse): six houses for rent or sale, rent 180 to 220,
  price 40000 to 55000.
- **East town** (hospital): four houses, rent 140 to 170, price 32000 to 42000.
- **Rooms:** Motel South by the dealer and Motel East by the hospital (6 rooms, 50), apartments on
  Station Street near the police station (4 rooms, 80).

Each property is its POI's plot with the basement (`box(x, y, z, sizeX, sizeY, sizeZ)` in the config,
from the map's prefabs.xml). On another map, list your own.

## Protection and the break-in alarm (Day8Core 0.7.43+)
Every rented or owned house is a protected area. Only the residents and key holders may build, break,
dig or open anything inside, and keys given or taken update it at once. Rooms (motel, apartments) stay
unprotected. The start line in the server log says whether protection is on.

When someone without a key tries anyway, the residents and key holders who are online get an alarm,
and the police get a dispatch call (at most once per house every `AlarmCooldownSeconds`). Settings:
`BreakInAlarm`, `BreakInCallsPolice`, `AlarmCooldownSeconds` (120).

Properties are on the map and the compass with their rent (Day8Core 0.7.44+, `Blips`).

## For resource developers
`Rent(player, property)` (returns the room number for rooms), `Buy`, `MoveOut`, `Sell`,
`Evict(property, player, reason)`, `GiveKey(resident, target, property)`, `TakeKey`,
`HasAccess(player, property)`, `GetHoldings(player)`, `GetResidents(property)`, `GetProperties()`,
`CollectRent(now)` (charges everything due at `now`). Everything goes to `orp:log` category `housing`.

## How it stores data
One resource value per property, `prop:<id>`, with its residents (rent or own, room, paid until,
arrears) and keys. `orp:characterDeleted` moves a deleted character out and takes their keys.

## Database
`sql/orp-housing.sql`: `orp_housing_residents`, `orp_housing_keys`. See CONTRIBUTING.md, "Database".

Tests: `luajit resources/[orp]/orp-housing/tests/stub_run.lua resources/[orp]/orp-housing`.
