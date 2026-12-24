# orp-casino

A casino with chips: a cashier, six games (blackjack, European roulette, slots, five-card draw poker, craps and the
Vault) and a progressive jackpot that slots and the Vault share. Every card, roll and spin is decided on the server;
the page only shows it.

## Getting in
- `/casino [tab]` (`AllowCommand`) opens it; Left Alt (orp-target) on a station or on the casino's blocks
  (`TargetBlocks`) opens the matching table.
- With `CommandRequireLocation = true` it opens only inside the casino zone (`Location`), from the command, a station or
  a Left Alt option alike.
- The server only takes a bet or a cashier request from a player it opened the casino for (and, with
  `CommandRequireLocation`, who is still at the casino): a modified client cannot play from elsewhere.

## Chips
- The cashier buys chips with cash or bank money and cashes them out to either, at `ChipRate` per chip. Buying rounds
  the price up and cashing out rounds down, so no chip rate makes money out of nothing (at 2.5, two chips bought one
  at a time cost 3 each and pay 5 back together). `CashoutFeePercent` goes off a cash-out.
- Chips are kept per character. A deleted character's chips, rounds, free spins and Vault runs are gone; a new
  character in the same slot starts with nothing.
- Amounts count in whole chips (a fraction as the whole chips below it); `nan` or infinity from a client is refused
  everywhere (a bet, the cashier, the exports) and changes nothing.
- The page sends one request per game, and one at the cashier, until the answer is back: a double click deals, spins
  or buys once.

## Rounds
- A round belongs to the character who started it. Leaving the server or switching character keeps an open hand,
  bet or Vault run for that character; only finished tables are let go. Another character of the same player cannot
  take it over.
- Free spins and the jackpot are on disk. On an `ensure` of orp-casino every open stake (poker, craps, blackjack,
  roulette, a Vault run) goes back to its character, also to one who is not online, and is told; a second `ensure`
  pays nothing twice.
- Roulette: bets on the same field add up, and the per-field limit holds for the sum. Everybody at the table sees a new
  number as soon as it falls; whoever spun sees it when the wheel stops.
- Craps: a come point stays on the table until it is made or a 7 takes it; a come point made on the come-out roll pays.
- `SocietyJob` gets `SocietyCutPercent` of every decided bet; a craps bet taken back down pays no cut.
- The jackpot takes `JackpotContributionPercent` of every slots bet (4%) and of every Vault stake (3%).

## For other resources
Server exports: `GetChips(source)`, `AddChips(source, amount, reason)`, `RemoveChips(source, amount, reason)`,
`GetJackpot()`. Amounts are chips above 0.

Tests: `luajit resources/[orp]/orp-casino/tests/stub_run.lua resources/[orp]/orp-casino`.
