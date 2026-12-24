-- orp-power settings. Needs Day8Core 0.7.138 or newer and day8_power day8 (the default) in day8.cfg; the wire tool
-- locking the game's own settings windows needs 0.7.231 (older cores open those windows without the tool).
--
-- How it works for players: hold the wire tool, aim at a relay (or one of its lamps or switches), use the
-- target menu (or the panel key) and the electrical panel opens. It lists the lamps and switches around
-- the relay. Put them in circuits (living room, kitchen): the lamps get their power from the relay without a
-- cable, and every switch of a circuit works it. The relay itself still needs power: wire it to a generator,
-- or to the street when the town has a grid.
Config = {
    -- Key that opens the panel of the relay you aim at (players can change it in their key settings).
    -- nil (the default): no own key; aim at the relay and use the target key (Left Alt, orp-target) or
    -- /powerpanel. K used to be the default but is the phone's key.
    Key = nil,
    -- Blocks that can be a panel. A panel feeds its circuits, so pick blocks that pass power on.
    PanelBlocks = { 'electricwirerelay' },

    -- The wire tool is the key to the electricity. With it in the hand the target menu (orp-target) offers the panel
    -- on a relay and on every lamp, switch and other power block around (a lamp opens the panel it is on, or the
    -- nearest one), and the game's own settings windows of the blocks in ToolWindows open. Without it they do not.
    -- false: no tool needed (as before 0.3.0).
    Tool = 'meleeToolWireTool',
    -- Staff (ace orp.staff or orp.admin) open panels without the tool (with /powerpanel)
    StaffWithoutTool = true,
    -- Power blocks whose own window (the game's) opens only with the tool in the hand: their settings. Generators,
    -- battery banks and solar banks keep opening without it, for fuel and batteries; add 'generatorbank',
    -- 'batterybank' or 'solarbank' to lock those too.
    ToolWindows = { 'electrictimerrelay', 'motionsensor', 'pressureplate', 'tripwirepost' },
    -- How far around a player holding the tool the target menu offers the panel on power blocks, in metres
    ToolReach = 24,

    -- What the wire tool lays (Day8Core 0.7.241 or newer; older cores lay the game's own wires):
    --   'orp'   a lamp, switch or device wired to a relay goes on that relay's panel, without a wire (on its first
    --           circuit with room, or a new one, Text.WiredCircuit); any other wire (a generator, battery or solar bank to a
    --           relay, a relay to a relay) becomes a link of orp-power: it carries the power, no wire on screen
    --   'lamps' only lamps, switches and devices go on a panel; other wires stay the game's
    --   'game'  the game's own wires for everything, as before 0.4.0
    Wires = 'orp',
    -- The wire tool's positions come from the player's game: one end must be within WireReach metres of the player,
    -- the other within WireLength more (the game's wire length plus room)
    WireReach = 10,
    WireLength = 30,
    -- Old wires of the game are taken over once, as players come near them: a lamp wired straight to a relay goes on
    -- that relay's panel (Text.WiredCircuit) and its old wire is held open. The wire stays in the world's save, so nothing
    -- is lost: /powerwires restore gives every one back. false: old wires stay as they are, and keep working.
    TakeOver = true,
    -- Which blocks are taken over: names with one of these in them (any case). TakeOverAll = true: every device
    -- wired to a relay (doors, traps, speakers too, then switched with the lights).
    TakeOverMatch = { 'light', 'lamp', 'lantern' },
    TakeOverAll = false,
    -- Around each player, once for every part of the map this size (metres) they come into
    TakeOverRadius = 64,
    -- How far above and below the player the takeover looks, in metres
    TakeOverHeight = 32,
    -- How often the players' places are looked at, in seconds
    TakeOverSeconds = 20,
    -- Hide the old wires of a panel that was taken over (open, they carry nothing); the panel can show them again
    TakeOverHides = true,

    -- The panel's overview of its grid: sources, batteries and breakers this far from the panel (metres), at most this
    -- many of each in the list
    OverviewRadius = 64,
    OverviewMost = 8,
    -- What players read
    Text = {
        NeedTool = 'Hold the wire tool to open the electrical settings.',
        NeedToolWindow = 'Hold the wire tool to change the settings of the %s.',
        NoPanel = 'No panel near this block: aim at a relay with the wire tool to make one.',
        PanelOption = 'Electrical panel',
        SettingsOption = 'Electrical settings',
        WiredCircuit = 'Lights',    -- the circuit a wired lamp goes on when its panel has none with room
        OnPanel = '%s is on %s of %s now: no wire needed. Change its circuit in the panel.',
        Linked = 'Linked %s to %s.',
        WireRefused = 'No wire: %s.',
    },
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
