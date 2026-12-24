# Fuel (orp-fuel)

Petrol pumps that fill a vehicle's tank for money (Day8 `SetVehicleFuel`). Gas cans for the game's own refuelling are
sold at the gas stations of orp-vehicles (`/fuel <cans>`).

## For players

- **Press E at a pump** (or `/refuel` within 8 m of one): fills the vehicle you sit in, or else the vehicle nearest to
  the pump within `MaxDistance` metres.
- The price is `PricePerLitre` per percent of the tank that is empty (a full tank is 100), paid from cash, or from the
  bank when the cash is not enough. A tank that is already full costs nothing.
- Filling takes a few seconds (`RefuelMsPerUnit` per percent).
- One payment per tank: while a vehicle is being filled, nobody else can pay for it.
- Paid is paid: the tank fills also when you leave or the resource stops meanwhile. When it cannot (the vehicle is
  gone), the money goes back to your character.

## Settings (`config.lua`)

| Setting | Default | |
|---|---|---|
| `PricePerLitre` | 2 | Price per percent of the tank |
| `MaxDistance` | 8 | Metres from the pump to the vehicle |
| `RefuelMsPerUnit` | 35 | Milliseconds per percent (a full tank: 3.5 s) |
| `BlipIcon` | gas | Map icon of the pumps |
| `Stations` | four in Navezgane | `{ id, name, pos }` per pump |

Tests: `luajit resources/[orp]/orp-fuel/tests/stub_run.lua resources/[orp]/orp-fuel`.
