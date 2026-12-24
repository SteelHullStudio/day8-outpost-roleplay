# orp-power

Electricity without a cable to every lamp. A relay is an electrical panel: it lists the lamps and
switches around it and groups them into circuits. A lamp on a circuit gets its power from the relay
without a wire, and every switch of the circuit works it. With orp-housing, every property has a
meter and gets a bill.

Needs Day8Core 0.7.138 or newer with `day8_power day8` (the default) in day8.cfg.

## For players
1. Give a relay power as usual: wire it to a generator, a battery bank or solar.
2. Aim at the relay and press the target key (Left Alt), then choose Electrical panel; `/powerpanel`
   does the same. A server can give the panel its own key with `Key` in config.lua (none by default,
   because K is the phone).
3. Add a circuit (Living room), then pick that circuit for each lamp and switch in the list on the
   right. Point at a row to see a marker over that lamp in the room.
4. The lamps follow the circuit: its button in the panel, any switch on it, and its timer (dusk to
   dawn or fixed hours of the game's day).

A lamp keeps its own on and off. A lamp or switch is on one circuit of one panel at a time, and must
be within `Radius` (14 m) of the panel; a generator, battery bank or solar panel is never on a circuit.
When a relay is picked up or moved, its old panel lets go of its lamps and switches, so the panel of
the new spot can take them. `Hide this panel's cables` hides the wires that leave the relay, for
everyone; they keep working.

Escape or the panel's own key (`Key`) closes it. A change that arrives just after you closed it does
not open it again.

| Command | What |
|---|---|
| `/powerpanel` | opens the panel of the relay you aim at |
| `/powerbill` | pays what is open for your properties and reconnects them |

## Who may change a panel
On a property of orp-housing: its residents and key holders. Anywhere else: the player who used the
panel first. Staff (`orp.staff`, `orp.admin`) always. Everyone else can open a panel and look. A lamp
inside somebody else's property cannot be put on a circuit, from any panel.

## The power company
With `Meters` on, every property of orp-housing has a meter over its plot. Every `BillPeriodHours`
(24 real hours) the kWh used are charged at `PricePerKwh` from the bank of the property's first
resident, to the `Society` account when one is set. A bill that cannot be paid counts as arrears; at
`MaxArrears` (3) the property is cut off: its lamps and devices stay dark until `/powerbill` pays
what is open. `/powerbill` without the money changes nothing: it is not counted as another unpaid
bill. The panel shows the usage now, since the last bill and over the last 24 hours.

Paying switches on only what the cut switched off: a device that was off before stays off, and a device placed
during the cut goes dark with it. While City Power (orp-electrician) keeps the property disconnected or shut off,
paying switches nothing on; reconnecting the property does that. What City Power connected or restored during the
cut comes on with the payment. A cut from orp-power 0.2.4 or older has no list of its devices: paying switches on
every device of that property, as it did then.

The grid's clock stands still while the server is empty, so nobody is billed for hours nobody played.

## Settings
`config.default.lua` explains every setting; copy what you change to `config.lua`.

Tests: `luajit resources/[orp]/orp-power/tests/stub_run.lua resources/[orp]/orp-power`.

## For other resources
| Export | What |
|---|---|
| `Open(player, pos)` | opens the panel at a relay; returns `true, key` or `false, reason` |
| `Action(player, key, action, data)` | what the panel's buttons do: `newCircuit`, `renameCircuit`, `deleteCircuit`, `assign`, `unassign`, `toggle`, `timer`, `wires`, `rename` |
| `GetPanel(key)`, `GetPayload(player, key)` | a panel as stored, and as the page gets it |
| `ReadMeter(property)`, `AddUsage(property, kWh)` | a property's meter; add or take off usage |
| `Bill(property)`, `PayOpen(player)` | bill a property now; pay a player's open bills |

Event: `orp-power:reconnected` (property), on the server, once a paid property's meter is saved without its cut.
orp-electrician then switches on what City Power has connected.
