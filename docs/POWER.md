# orp-power

Electricity without a cable to every lamp. A relay is an electrical panel: it lists the lamps and
switches around it and groups them into circuits. A lamp on a circuit gets its power from the relay
without a wire, and every switch of the circuit works it. With orp-housing, every property has a
meter and gets a bill.

Needs Day8Core 0.7.138 or newer with `day8_power day8` (the default) in day8.cfg. The wire tool's lock on the
game's own settings windows needs 0.7.231 or newer; older cores open those windows without the tool.

## For players
1. Give a relay power as usual: wire it to a generator, a battery bank or solar.
2. Take the wire tool in your hand, aim at the relay and press the target key (Left Alt), then choose
   Electrical panel; `/powerpanel` does the same. With the wire tool in the hand every lamp, switch
   and other power block around offers Electrical settings as well: it opens the panel that lamp is
   on, with the lamp marked in the list, or else the nearest relay's. Without the wire tool the panel
   does not open; staff open it with `/powerpanel`. A server can give the panel its own key with `Key`
   in config.lua (none by default, because K is the phone).
3. Add a circuit (Living room), then pick that circuit for each lamp and switch in the list on the
   right. Point at a row to see a marker over that lamp in the room.
4. The lamps follow the circuit: its button in the panel, any switch on it, and its timer (dusk to
   dawn or fixed hours of the game's day).

The top of the panel is an overview of the grid the relay is on (everything connected through closed
switches): the load against what its sources can give (yellow above 80%, red when it is more or load is
shed), its generators, solar and battery banks with their output and fuel or charge, the batteries
together, and every breaker that tripped (point at it to see where; switch it on to reset it), within
`OverviewRadius` (64 m). Every circuit shows what its lamps draw and how many are lit. All on, All off and
Night (every circuit dusk to dawn; pressed again, no timers) work the whole panel.

A lamp keeps its own on and off. A lamp or switch is on one circuit of one panel at a time, and must
be within `Radius` (14 m) of the panel; a generator, battery bank or solar panel is never on a circuit.
When a relay is picked up or moved, its old panel lets go of its lamps and switches, so the panel of
the new spot can take them. `Hide this panel's cables` hides the wires that leave the relay, for
everyone; they keep working.

## The wire tool lays orp-power's wires
With Day8Core 0.7.241 or newer the wire tool works on orp-power instead of the game's wires (`Wires` in
config.lua):

- A lamp, switch or device wired to a relay goes on that relay's panel, without a wire: on its first
  circuit with room, or a new circuit Lights. The player reads where it went; the panel moves it to
  another circuit. A panel that is not yours, or a lamp more than `Radius` away, is refused with the
  reason.
- Any other wire (a generator, battery or solar bank to a relay, a relay to a relay) becomes a link of
  orp-power: it carries the power without a wire on screen, after the same length and voltage check as
  the game's wire. Links come back after a restart. The relay's panel lists its links and the ones
  around it (an end within `Radius`): point at one to see its far end, × takes it away. Who may change
  the panel removes the relay's links; a link around it needs both ends to be yours.
- The player must stand near the wire: one end within `WireReach` (10 m), the other within `WireLength`
  (30 m) more. The positions come from the player's game, so the server checks them.
- `Wires = 'lamps'` sends only lamps, switches and devices to panels; `'game'` keeps the game's own wires,
  as before 0.4.0. Older cores always lay the game's wires.

Old worlds keep their wires and are taken over once, as players come near them (`TakeOver`): every lamp
wired straight to a relay goes on that relay's panel (circuit Lights), its old wire is held open and hidden.
The wire stays in the world's save, so nothing is lost. Switches before a relay, doors, traps and other
devices stay wired (`TakeOverMatch`, `TakeOverAll`). Cutting a taken-over wire with the wire tool cuts it for
real; its lamp stays on the panel. The map is looked at in squares of `TakeOverRadius` (64 m), the whole square
a player comes into, `TakeOverHeight` (32 m) above and below; a crowded square is looked at in quarters.

At a start, links and taken-over wires that cannot be made yet (the world's power still loading, a block
not there for a moment) are kept and tried again every `TakeOverSeconds`. One is dropped only when its block
is really gone (its chunk loaded and no power block there, three looks in a row), or when both its blocks
are there and it still cannot be made (a wire cut while orp-power was stopped).

| Command (staff) | What |
|---|---|
| `/powerwires` | what the wire tool lays, how many old wires were taken over, how many links |
| `/powerwires restore` | gives every old wire back: closed again, its lamp off the panel the takeover made; no takeover until the next command |
| `/powerwires takeover` | takes old wires over again as players come near them |

The game's own settings windows of timer relays, motion sensors, pressure plates and trip wires open
only with the wire tool in the hand too (`ToolWindows`). Generators, battery banks and solar banks open
without it, for fuel and batteries. `Tool = false` in config.lua turns the wire tool rule off.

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
| `Open(player, pos)` | opens the panel at a relay, or the panel a lamp or switch at `pos` is on; for a player it needs the wire tool in the hand (`Tool`); returns `true, key` or `false, reason` |
| `Action(player, key, action, data)` | what the panel's buttons do: `newCircuit`, `renameCircuit`, `deleteCircuit`, `assign`, `unassign`, `toggle`, `timer`, `wires`, `rename`, `allOn`, `allOff`, `night`, `unlink` (`{ id }`) |
| `GetPanel(key)`, `GetPayload(player, key)` | a panel as stored, and as the page gets it (with `grid`: supply, demand, served, sources, batteries, tripped; and `links`) |
| `ReadMeter(property)`, `AddUsage(property, kWh)` | a property's meter; add or take off usage |
| `Bill(property)`, `PayOpen(player)` | bill a property now; pay a player's open bills |
| `TakeOver(pos, radius)` | takes the old wires around a point over now; returns how many |
| `RestoreWires()` | what `/powerwires restore` does; returns how many wires were given back |
| `GetLinks()`, `Unlink(id)` | the wire tool's links (`id` -> `{ from, to, by }`); remove one |
| `GetTakenOver()` | the old wires held open: lamp key -> `{ from = relay key }` |

Event: `orp-power:reconnected` (property), on the server, once a paid property's meter is saved without its cut.
orp-electrician then switches on what City Power has connected.
