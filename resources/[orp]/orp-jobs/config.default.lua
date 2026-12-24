-- orp-jobs settings. Positions are Navezgane POIs; on another map, put your own here.
local function sphere(x, y, z, r) return { type = 'sphere', center = { x = x, y = y, z = z }, radius = r } end

Config = {
    -- Trucker deliveries: /startdelivery at the depot gives cargo crates and a destination; /deliver at
    -- the destination hands them in. Pay = BasePay + PayPerKm x distance (straight line), into the bank.
    Deliveries = {
        Job = 'trucker',
        Depot = { id = 'depot', label = 'Depot (warehouse, south-west town)', shape = sphere(-1501, 81, 1876, 30) },
        Destinations = {
            { id = 'dest_factory',   label = 'Factory, industrial park (south-west)', shape = sphere(-1583, 54, -669, 45) },
            { id = 'dest_warehouse', label = 'Warehouse, industrial park',            shape = sphere(-1738, 54, -827, 30) },
            { id = 'dest_sawmill',   label = 'Sawmill (north-east)',                  shape = sphere(1670, 81, 1612, 50) },
            { id = 'dest_farm',      label = 'Big farm (north)',                      shape = sphere(819, 61, 938, 50) },
            { id = 'dest_autoparts', label = 'Auto parts store (south-east)',         shape = sphere(1671, 66, -1063, 35) },
            { id = 'dest_coal',      label = 'Coal factory (far south)',              shape = sphere(444, 69, -2116, 30) },
            { id = 'dest_mine',      label = 'Mine (east)',                           shape = sphere(1421, 63, -427, 50) },
        },
        CargoItem = 'orpCargoCrate',
        CargoCount = 3,
        BasePay = 100,
        PayPerKm = 150,
        -- The job's account gets this percent on top (paid by the state), for the haulage owner
        SocietyPercent = 10,
        -- Faster than this (metres per second, straight line) is not a drive; the delivery is refused
        MaxSpeed = 40,
        -- Time limit: seconds per km plus a margin
        SecondsPerKm = 240,
        ExtraSeconds = 600,
        -- Minutes between two routes of the same player
        CooldownMinutes = 2,
        -- A work truck appears next to the trucker at /startdelivery when they have none yet (Day8Core 0.7.46+).
        -- It is theirs while they are a trucker and goes when they leave or quit. nil: no truck, drive your own.
        Truck = { item = 'vehicleTruck4x4Placeable', platePrefix = 'JOB' },
    },

    -- Buyers for the gathering jobs (lumberjack, miner, farmer) are shops in orp-trader.

    -- Job lockers: members of the job on duty take supplies, paid by the job's account. Items drop at
    -- their feet. point = where to press E.
    Lockers = {
        { id = 'garage', label = 'Garage (auto mechanic)', job = 'mechanic', point = { x = 1403, y = 77, z = 656 },
          shape = { type = 'box', min = { x = 1373, y = 64, z = 626 }, max = { x = 1433, y = 100, z = 686 } },
          items = {
              { item = 'resourceRepairKit', count = 5, cost = 150 },
              { item = 'ammoGasCan',        count = 50, cost = 150 },
          } },
    },
    LockerCooldownMinutes = 10,
}
