-- orp-vehicles settings. Positions are for Navezgane; on another map, put your own here.
-- shape: { type = 'box', min = {x,y,z}, max = {x,y,z} } or { type = 'sphere', center = {x,y,z}, radius = r }
Config = {
    -- Vehicles are locked when they are placed; the owner and key holders (/givekeys) can still use them
    -- (Day8Core 0.7.45+). /lock locks or unlocks the nearest vehicle you own or have a key for, within KeyRange metres.
    LockOnPlace = true,
    KeyRange = 6,
    -- Show the dealer and the gas stations on the map and the compass (Day8Core 0.7.44+)
    Blips = true,
    -- The dealer: carlot_02 in the south, near Trader Bob
    -- point: where to press E
    Dealer = { id = 'vehicle_dealer', label = 'Navezgane Motors', point = { x = 913, y = 62, z = -1812 },
        shape = { type = 'box', min = { x = 892, y = 50, z = -1833 }, max = { x = 934, y = 90, z = -1791 } } },
    -- What the dealer sells. item = the 7DTD placeable item (it drops at the buyer's feet; place it to
    -- drive). price is paid from the bank.
    Catalog = {
        { model = 'bicycle',    label = 'Bicycle',      item = 'vehicleBicyclePlaceable',    price = 500 },
        { model = 'minibike',   label = 'Minibike',     item = 'vehicleMinibikePlaceable',   price = 2500 },
        { model = 'motorcycle', label = 'Motorcycle',   item = 'vehicleMotorcyclePlaceable', price = 8000 },
        { model = 'truck4x4',   label = '4x4 Truck',    item = 'vehicleTruck4x4Placeable',   price = 20000 },
        { model = 'gyrocopter', label = 'Gyrocopter',   item = 'vehicleGyrocopterPlaceable', price = 35000 },
    },
    -- Part of the price the dealer pays back for a registered vehicle (the item must be in your bag)
    SellBackPercent = 50,
    -- Job account that receives dealer sales (nil: the money leaves the economy)
    DealerSociety = nil,
    -- Most registered vehicles per player
    MaxVehicles = 5,
    -- Plates: prefix, a dash and a number, such as 'NAV-0042' (keep the prefix at 3 letters: 8 characters)
    PlatePrefix = 'NAV',

    -- Gas stations: /fuel <cans> buys gas cans (ammoGasCan) with cash
    FuelItem = 'ammoGasCan',
    FuelPrice = 4,
    FuelMaxPerPurchase = 250,
    FuelAccount = 'cash',
    GasStations = {
        { id = 'gas_01', label = 'Gas station (north-east)',  shape = { type = 'sphere', center = { x = 581,   y = 61, z = 1357 },  radius = 25 } },
        { id = 'gas_03', label = 'Gas station (east)',        shape = { type = 'sphere', center = { x = 1781,  y = 76, z = 1065 },  radius = 25 } },
        { id = 'gas_04', label = 'Gas station (north)',       shape = { type = 'sphere', center = { x = 963,   y = 81, z = 1761 },  radius = 30 } },
        { id = 'gas_05', label = 'Gas station (hospital)',    shape = { type = 'sphere', center = { x = 1516,  y = 71, z = 658 },   radius = 30 } },
        { id = 'gas_06', label = 'Gas station (west town)',   shape = { type = 'sphere', center = { x = -1924, y = 82, z = 1759 },  radius = 25 } },
        { id = 'gas_07', label = 'Gas station (west)',        shape = { type = 'sphere', center = { x = -1652, y = 71, z = 1228 },  radius = 30 } },
        { id = 'gas_08', label = 'Gas station (east road)',   shape = { type = 'sphere', center = { x = 2192,  y = 73, z = -6 },    radius = 25 } },
        { id = 'gas_09', label = 'Gas station (south-east)',  shape = { type = 'sphere', center = { x = 2226,  y = 63, z = -2012 }, radius = 30 } },
        { id = 'gas_11', label = 'Gas station (south-west)',  shape = { type = 'sphere', center = { x = -416,  y = 71, z = -1074 }, radius = 25 } },
    },

    -- Garages (Day8Core 0.7.46+): /garage store puts the vehicle you own (within KeyRange) away, /garage take <plate>
    -- brings it back next to you, at any garage. /garage lists what is stored. The vehicle keeps its contents, fuel,
    -- damage, lock and keys. GarageFee is paid from the bank when you take a vehicle out (0 = free).
    -- Pressing E anywhere in a garage (or the impound lot) opens a menu to store, take or get back a vehicle;
    -- give a garage point = { x, y, z } to show that prompt at one spot with a marker instead.
    Garages = {
        { id = 'garage_dealer',   label = 'Garage at Navezgane Motors', shape = { type = 'sphere', center = { x = 913,  y = 62, z = -1812 }, radius = 30 } },
        { id = 'garage_mechanic', label = 'Garage at the auto mechanic', shape = { type = 'sphere', center = { x = 1403, y = 76, z = 656 },  radius = 25 } },
    },
    GarageFee = 0,
    -- Impound: police on duty tow the vehicle they stand next to with /impound. The owner gets it back at the lot
    -- with /unimpound <plate>, for fee (from the bank, into the society account of `society`).
    Impound = { id = 'impound_lot', label = 'Impound lot (police station)', fee = 500, society = 'police',
                shape = { type = 'sphere', center = { x = -452, y = 77, z = 1742 }, radius = 35 } },

    -- /refuel at a gas station fills the nearest vehicle you own or have a key for (Day8Core 0.7.45+).
    -- Off by default: orp-fuel owns /refuel (pumps, litres). Turn this on only on a server without orp-fuel.
    RefuelCommand = false,
    -- Price per percent of the tank, paid in FuelAccount: 2 means an empty tank costs $200.
    RefuelPricePerPercent = 2,
}
