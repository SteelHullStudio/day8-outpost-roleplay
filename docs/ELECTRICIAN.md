# orp-electrician

The electrician job: the city's power plant and substations on Day8's power grid, faults to repair, an electrical
workshop, work orders from citizens, and the breaker tier and connection of every orp-housing property. Needs
orp-core, orp-ui and orp-power, and Day8Core with `day8_power day8` for the grid; without the grid, the workshop, work
orders and customers still work.

## The tablet
- `F10` (`PanelKey`; players change it in the game's Controls settings, Day8 tab) or `/elecpanel [grid|faults|workshop|customers]`.
  Day8 cannot bind F1, F8 or Escape: a `config.lua` that still says F8 gets F10. Any key Day8 refuses costs only the
  key and one line in the log: the menu options (Grid Monitor, Inspect / Repair Grid, Electrical Workshop) and
  `/elecpanel` keep working.
- Press E at the plant, the workshop, the parts counter and the substations; Left Alt on the blocks in `TargetBlocks`.
- Escape or the tablet's own key closes it. The grid tab updates every 5 seconds, the faults tab as soon as a fault or
  work order changes. What you typed in a form stays through an update, and an update that arrives just after closing
  does not open the tablet again.
- The GPS buttons set orp-map's waypoint (map, compass and minimap); without orp-map you are told so.

## Work
| What | How |
|---|---|
| Faults | Claim one in the tablet: the claim holds while you play; leaving or switching character lets it go. Repair it at the site with its parts (a substation fuse takes 2 `resourceElectricParts`): the parts are taken once, the reward is paid once, and a second press while the game takes the parts is refused. |
| The plant | `/elecref` at the plant: 50 gas cans, or `refuelCost` ($250) for a depot delivery without them. One delivery at a time, and only when all of it fits (`refuelWh`, 350 kWh; an empty plant always takes one): a nearly full plant is refused with how full it is. `refuelReward` ($180) for an electrician on duty. |
| Workshop | At the bench, on duty, by grade. The ingredients are taken from your inventory first; without them nothing is made. A tool finished after you left comes when you next spawn as that character; an `ensure` during a craft gives the ingredients back. |
| Work orders | A citizen submits an order with a fee between 0 and `MaxFee` ($15000). Completing it sends an invoice of that fee through orp-billing (without orp-billing the customer pays it directly, shared between the electrician and the society). Your own order pays nothing; an order another resource made without a requester is paid by the city. |
| Customers | Grade 2 and up: breaker tier, connection and shutoff of a property. A resident is billed only with an invoice through orp-billing. A property orp-power cut off for unpaid bills stays dark until `/powerbill`, also after a restore; a disconnected or shut-off property stays dark when its bills are paid (export `IsPropertyOff`). |

Rewards are paid into the bank; with `SocietyCutPercent` (20) the city adds that share for the society. Money a
customer paid is split instead, so none is made up.

## Commands
`/elecpanel`, `/elecduty` (duty), `/elecfix` (the nearest fault), `/elecref` (refuel the plant), `/elecorder <type> [notes]`.

## For other resources
Exports: `GetGridStatus()`, `GetSubstations()`, `CreateWorkOrder(spec)`, `GetActiveFaults()`,
`GetPropertyBreakerTier(property)`, `SetPropertyBreakerTier(property, tier)`, `RegisterWindFeed(node, substation)`,
`IsPropertyOff(property)` (City Power holds it disconnected or shut off; orp-power asks this when a bill is paid).
It listens to `orp-power:reconnected`: a connection or restore made during orp-power's cut comes on then.
Events: `orp-electrician:faultCreated`, `orp-electrician:faultResolved`, `orp-electrician:workOrderCompleted`,
`orp-electrician:gridOutage`.

Tests: `luajit resources/[orp]/orp-electrician/tests/stub_run.lua resources/[orp]/orp-electrician`.
