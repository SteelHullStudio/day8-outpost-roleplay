-- orp-bank settings. Locations are for Navezgane; on another map, put your own positions here.
-- type 'bank': deposit, withdraw, transfer and statement. type 'atm': deposit and withdraw.
-- shape: { type = 'box', min = {x,y,z}, max = {x,y,z} } or { type = 'sphere', center = {x,y,z}, radius = r }
-- point: where to stand to press E (a sphere's centre when left out)
Config = {
    -- Show the banks on the map and the compass (Day8Core 0.7.44+; ATMs are not shown)
    Blips = true,
    Locations = {
        { id = 'navezgane_bank', label = 'City Bank', type = 'bank', point = { x = -1616, y = 82, z = 1822 },
          shape = { type = 'box', min = { x = -1629, y = 70, z = 1810 }, max = { x = -1604, y = 100, z = 1835 } } },
        { id = 'atm_bob',  label = 'ATM at Trader Bob',  type = 'atm', shape = { type = 'sphere', center = { x = 971,   y = 66, z = -1536 }, radius = 20 } },
        { id = 'atm_hugh', label = 'ATM at Trader Hugh', type = 'atm', shape = { type = 'sphere', center = { x = -927,  y = 76, z = 1747 },  radius = 20 } },
        { id = 'atm_jen',  label = 'ATM at Trader Jen',  type = 'atm', shape = { type = 'sphere', center = { x = 220,   y = 74, z = -114 },  radius = 20 } },
        { id = 'atm_joel', label = 'ATM at Trader Joel', type = 'atm', shape = { type = 'sphere', center = { x = -1556, y = 66, z = -1185 }, radius = 20 } },
        { id = 'atm_rekt', label = 'ATM at Trader Rekt', type = 'atm', shape = { type = 'sphere', center = { x = 458,   y = 61, z = 674 },   radius = 20 } },
    },
    -- Fee on transfers to another player, in percent (0 = free). The fee leaves the economy.
    TransferFeePercent = 0,
    -- Highest amount per withdrawal at an ATM (banks have no limit)
    AtmMaxWithdraw = 5000,
    -- Lines kept on a player's statement
    StatementLines = 50,
}
