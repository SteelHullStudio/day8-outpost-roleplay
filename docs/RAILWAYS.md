# orp-railways

The railway career on Day8 trains (d8-rails) for Outpost Roleplay: modular 11-vehicle depot consists, specialized
freight contracts, passenger express routes and tickets, armed wasteland escort convoys with automatic crew pay,
driver career streaks, dispatcher remote control, depots, licences, refuelling and repairs. Needs d8-rails, orp-core
and orp-ui.

## Rolling stock & consist builder
In the **Depots & Fleet** tab, players with a rented or owned depot slot can buy, customize (up to 8 wagons), spawn,
store and sell consists built from all `d8-rails` vehicles available on the server:
- **Locomotives:** Diesel Shunter (`shunter`), Armored Motor Railbus (`railcar`), Heavy Freight Locomotive (`freightloco`, Grade 2+).
- **Wagons:** Mine Cart (`minecart`), Flatbed Cargo Wagon (`flatbed`), Freight Boxcar (`boxcar`), Fuel Tanker (`tanker`),
  Armored Passenger Coach (`passenger`), Armored Observation Caboose (`caboose`), Armored Gun Wagon (`gunwagon`, Grade 2+
  & Escort permit), Heavy Rail Cannon Wagon (`cannonwagon`, Grade 3+ & Escort permit).

## Contracts, passenger routes & co-op crew pay
- **Matched wagon bonus (+20%):** hauling a contract with its preferred wagon (`flatbed` for timber/steel, `boxcar` for
  grain/medical, `tanker` for fuel, `minecart` for ore/coal) pays extra.
- **Caboose bonus (+10%) & multi-wagon scale (+5% per extra cargo wagon, up to +20%).**
- **Armed escort convoys:** high-value munitions and artillery contracts require a `gunwagon` or `cannonwagon` coupled
  to the train and an **Armored rail escort permit**.
- **Co-op crew & gunner shares:** players manning turrets (`gunwagon`/`cannonwagon`) earn a 30% escort payout on
  arrival; on-duty railway crew riding along earn a 20% assist payout (without reducing driver pay).
- **Passenger routes & tickets:** scheduled passenger routes reward pulling a `passenger` coach, `caboose` or `railcar`
  (+20%) plus a per-player fare bonus at every stop. Any player can buy a ticket with `/railticket` or the Freight &
  Routes board.
- **On-time streak:** consecutive on-time deliveries and route stops build up to a +25% career streak bonus.

## Panel and keys
- `F6` (`PanelKey`) or `/railpanel [tab]` opens the railway panel; `F7` (`DispatchKey`) or `/raildispatch` opens the
  dispatch console. Players change both in the game's Controls settings, Day8 tab.
- The dispatch console shows live consist composition, crew counts, active assignments, switches, crossing barriers,
  **Remote Rerail** for derailed trains and **Emergency Stop** for moving trains.
- Escape or the panel's own keys close it.

## In the world
- Left Alt (`orp-target`) on a station post, an open sign or a bulletin board: Rail Freight Board. On a gas pump:
  Refuel Locomotive.
- Accepting a contract or starting a route sets `orp-map`'s waypoint to the destination, and every cleared stop to the
  next one.
- With `DiscoverD8Stations = true`, stations built via `d8-rails` or generated on a world railway are automatically
  discovered alongside `Config.Stations`.

## Commands
| Command | What it does |
|---|---|
| `/railduty` | On or off duty (railways job). |
| `/railticket` | Buy a passenger rail ticket (funds go to the railways society account). |
| `/railrefuel [units\|full]`, `/railrepair` | Refuel (amount or full tank) or repair the nearest locomotive. |
| `/raildeliver` | Deliver cargo or check in a scheduled route stop at the current station. |
| `/raillend <player>`, `/railunlend <player>` | Lend your own train to another player, or end it; next to the train. |
| `/railgrantlicence <id> <driver\|escort\|dispatcher>`, `/railrevokelicence ...` | Supervisors (grade `SupervisorMinGrade`) and staff. |

## For owners
- Keys: `PanelKey` and `DispatchKey` in `config.lua`; an empty key binds none (the commands still work).
- Stations, routes and depots default to Navezgane positions; on custom/RWG worlds, `DiscoverD8Stations = true` also
  picks up `d8-rails` stations automatically.
- Licences (`Licenses.Driver`, `Licenses.Escort`, `Licenses.Dispatcher`) are kept by `orp-core`.

Tests: `luajit resources/[orp]/orp-railways/tests/stub_run.lua resources/[orp]/orp-railways`.
