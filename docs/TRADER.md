# orp-trader

ORP's own traders and shops. A Day8 server is a normal 7 Days to Die server with every system on; orp-trader
switches the vanilla traders off while it runs (`DisableVanillaTraders`, with Day8's `SetWorldSystem('traders', false)`; back on when it stops) and replaces them. It works with ORP money, jobs, licences and the police, and is more alive than
the vanilla trader:
- **Stock:** limited stock that sells out and refills over time.
- **Prices:** they move with the stock, and every shop has a daily deal.
- **Discounts:** reputation for regulars, and job discounts for staff on duty.
- **Licences and black money:** weapons need a licence, and there is a black market for black money.
- **Robberies:** stores can be robbed, with an alarm to the police.

## Shops (Navezgane)
| Shop | Where | Sells | Extra |
|---|---|---|---|
| Bob's Trading Post | Trader Bob, south | tools, building, food, drinks | |
| Hugh's Outfitters | Trader Hugh, west | ammo, bows (hunting licence), food, drinks | police -10% |
| Jen's Supplies | Trader Jen, centre | medical, food, drinks | EMS -15% |
| Joel's Workshop | Trader Joel, south-west | parts, gas, repair kits, tools, building | mechanics -15% |
| Rekt's Pawn & Trade | Trader Rekt, east | food, drinks, parts | buys tools, medical, ammo and weapons too |
| Station Street Bakery | by the police station | food, drinks | police -20%, robbable |
| Northside Pharmacy | north | medical | EMS -20%, robbable |
| Liberty Arms | between the towns | weapons (weapon licence), ammo | police -20%, robbable |
| East End Hardware | east | tools, building, parts | mechanics -15%, robbable |
| Southside Grocery | south | food, drinks | robbable |
| The black market | hidden | weapons without licence, ammo, drugs | black money only, no blip |
| Lumber yard, Mine office, Quarry office, Farmers market | sawmill, mine, quarry, big farm | (buy only) | the gathering jobs' buyers |

## For players
| Command | What |
|---|---|
| `/shops` | every trader, shop and buyer with its distance |
| `/shop` | what the shop you stand in sells: price, stock, the daily deal, your discounts |
| `/buy <number or item> [count] [cash\|bank]` | buys; pays cash when it covers the price, else bank (black market: black money). The goods drop at your feet. |
| `/sell <item> <count\|all>` | sells to the trader, shop or buyer you stand in; one sale at a time, and the money goes to the character that sold, also when the game answers after you left |
| `/prices` | what the place you stand in pays per piece |
| `/robstore` | robs the store you stand in (see below) |

Once Day8 has native prompts and markers (day8-core#45), every shop gets a marker where to stand, a
map blip, and "Press E to open ..." top left. The menu then opens with E, and messages show as
notifications. Until then the commands work anywhere inside the shop's area and messages go to chat.

## How prices work
- **Stock:** every item has a full stock (`DefaultStock` or the catalog's `stock`). It refills
  `RestockPercentPerHour` (10%) of that per hour, also for one-of-a-kind items.
- **Price and stock:** full stock costs `PriceAtFull` (0.9) x the base price, an empty shelf
  `PriceAtEmpty` (1.4) x. When players sell more than full stock back, the price drops towards
  `PriceFloor` (0.6). Rare goods are expensive, common goods get cheap.
- **Selling back:** traders and stores buy their own goods back at `SellPercent` (35%) of the current
  price, in cash, up to `MaxStockFactor` x full stock. Goods a pawn shop only buys leave its stock again
  at the same pace.
- **Piece by piece:** a purchase of several pieces pays each at the price the shelf asks when it is its turn, and a
  sale is paid the same way as the shelf fills; a sale stops at the piece that would fetch nothing. Buying a shelf
  empty and selling it back always costs money.
- **Daily deal:** one item per shop per day, `DealPercent` (25%) off.
- **Reputation:** money spent at one shop gives Regular (2000, -5%), Loyal (10000, -10%) or VIP
  (50000, -15%) there.
- **Job discounts:** for staff on duty (`jobDiscounts`). All discounts together stop at `MaxDiscount` (40%).
- **Licences:** a shop can ask a licence per catalog (`license = { weapons = 'weapon' }`). Police give
  licences in orp-police (`/givelicense`).
- **Job buyers:** a buyer (`kind = 'buyer'`) only buys, only from its job (`job`), at fixed prices into
  the bank. A player earns at most `BuyerDailyCap` (5000) a day from them.

## Robberies
`/robstore` in a robbable store needs `Robbery.MinPolice` (2) police on duty online and works once
per `CooldownMinutes` (60) per store. Every officer on duty gets a silent alarm with the place
(orp-dispatch). The robber must stay in the store for `Seconds` (90). Leaving fails the robbery; staying
pays 800 to 2500 in black money.

Tests: `luajit resources/[orp]/orp-trader/tests/stub_run.lua resources/[orp]/orp-trader`.

## For resource developers
`GetShops()`, `GetStock(shop)`, `QuoteBuy(player, shop, item|number, count)`, `Buy(player, shop, item,
count, account)`, `QuoteSell(player, shop, item, count)`, `PayoutSell(player, shop, quote)` (after the
items were taken), `GetDeal(shop)`, `GetReputation(player, shop)`, `CanRob(player, shop)`,
`ChangeStock(shop, item, delta)`. Events:
- `orp:traderBuy` (SteamID64, shop, item, count, total, account);
- `orp:traderSell`;
- `orp:storeRobbed` (SteamID64, shop, take).

Everything goes to `orp:log` category `trader`.

## Database
`sql/orp-trader.sql`: `orp_trader_stock`, `orp_trader_reputation`, `orp_trader_sales`,
`orp_trader_robberies`. See CONTRIBUTING.md, "Database".
