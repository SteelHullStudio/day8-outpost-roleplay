# orp-railways

The railway job on Day8 trains (d8-rails) for Outpost Roleplay: driving, freight contracts and routes between
stations, a dispatcher console, depots, licences, refuelling and repairs. Needs d8-rails, orp-core and orp-ui.

## Panel and keys
- `F6` (`PanelKey`) or `/railpanel [tab]` opens the railway panel; `F7` (`DispatchKey`) or `/raildispatch` opens the
  dispatch console. Players change both in the game's Controls settings, Day8 tab.
- A key asks the server, which decides what you may see: the dispatch console needs a dispatcher (the railways job
  with a boss grade, grade `DispatcherMinGrade` or the dispatcher licence), from its key as from `/raildispatch`.
- Escape or the panel's own keys close it.
- Day8 cannot bind F1, F8 or Escape. A key Day8 refuses costs only that key and one line in the log: the other key,
  the commands and the Left Alt options keep working.

## In the world
- Left Alt (orp-target) on a station post, an open sign or a bulletin board: Rail Freight Board. On a gas pump:
  Refuel Locomotive. The blocks are in `TargetBlocks` (the game's block names, and d8-rails' `d8railStationPost`); a
  list that is still the old default with names the game does not have gets the current one, with a line in the log.
- Accepting a contract or starting a route sets orp-map's waypoint (map, compass and minimap) to the destination, and
  every cleared stop to the next one.

## Commands
| Command | What it does |
|---|---|
| `/railduty` | On or off duty (railways job). |
| `/railrefuel [units]`, `/railrepair` | Refuel or repair the nearest locomotive, for money. |
| `/raildeliver` | Deliver the cargo at the station you stand at. |
| `/raillend <player>`, `/railunlend <player>` | Lend your own train to another player, or end it; next to the train. |
| `/railgrantlicence <id> <driver\|dispatcher>`, `/railrevokelicence ...` | Supervisors (grade `SupervisorMinGrade`) and staff. |

## For owners
- Keys: `PanelKey` and `DispatchKey` in `config.lua`; an empty key binds none (the commands still work).
- Stations, routes and depots are Navezgane positions; on another map, replace them with your own coordinates.
- Licences (`Licenses.Driver`, `Licenses.Dispatcher`) are kept by orp-core.

Tests: `luajit resources/[orp]/orp-railways/tests/stub_run.lua resources/[orp]/orp-railways`.
