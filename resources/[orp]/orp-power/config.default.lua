-- orp-power settings. Needs Day8Core 0.7.138 or newer and day8_power day8 (the default) in day8.cfg.
--
-- How it works for players: aim at a relay, press the panel key (or use the target menu) and the
-- electrical panel opens. It lists the lamps and switches around the relay. Put them in circuits
-- (living room, kitchen): the lamps get their power from the relay without a cable, and every
-- switch of a circuit works it. The relay itself still needs power: wire it to a generator, or to
-- the street when the town has a grid.
Config = {
    -- Key that opens the panel of the relay you aim at (players can change it in their key settings).
    -- nil (the default): no own key; aim at the relay and use the target key (Left Alt, orp-target) or
    -- /powerpanel. K used to be the default but is the phone's key.
    Key = nil,
    -- Blocks that can be a panel. A panel feeds its circuits, so pick blocks that pass power on.
    PanelBlocks = { 'electricwirerelay' },
    -- How far from the panel a lamp or switch may be, in metres
    Radius = 14,
    -- Most circuits on one panel, and most lamps and switches in one circuit
    MaxCircuits = 8,
    MaxPerCircuit = 24,
    -- A new panel hides its cables for everyone (the owner can show them again in the panel)
    HideWires = false,

    -- Who may change a panel: on a property of orp-housing its residents and key holders; anywhere
    -- else the player who used it first. Staff (ace orp.staff or orp.admin) always may.

    -- The power company. Needs orp-housing: every property gets a meter over its plot.
    Meters = true,
    -- Price of one kWh, and how many kWh per bill are free
    PricePerKwh = 25,
    FreeKwh = 0,
    -- Real hours between two bills; a bill is taken from the first resident's bank account
    BillPeriodHours = 24,
    -- Unpaid bills before the power is cut off. /powerbill pays what is open and reconnects.
    MaxArrears = 3,
    -- Job account that receives the money (nil: the city; the money leaves the economy)
    Society = 'electrician',
    -- Minutes between two meter readings being stored
    SaveMinutes = 5,
}
