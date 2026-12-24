# orp-daily

A daily reward with a streak. Once a day a character claims money, items or both; every day in a row
gives the next, bigger reward. Miss a day and the streak starts again at day 1.

## For players
| Command | What |
|---|---|
| `/daily` | opens the week screen: the reward per day, your streak, and a button to claim today |
| `/streak` | your streak, best streak and how often you claimed, in chat |

The screen closes with Esc or Close. Today's card is marked; days you already claimed this week
have a tick. The button says how many minutes you still have to wait when `MinOnlineMinutes` has not
passed yet. When a reward is ready you get a reminder in chat (`Remind`).

Items land at your feet. When a part of the reward cannot be given (an item name in the settings that
does not exist, for example), you get the rest, the day counts, and a notice names what is missing.
Staff find it with your name, the day and the reason in the server log and in `orp:log` category
`daily`, so they can hand it out.

## Settings
- `ResetHour` (6): the hour, in the server's clock, at which a new day starts.
- `MinOnlineMinutes` (10): minutes online in this session before you can claim, against quick alt logins.
- `GraceDays` (0): days you may skip without losing the streak.
- `Rewards`: one entry per day: `money`, `account` ('cash' or 'bank') and `items`
  (`{ name = '7DTD item name', count = n }`).
- `Cycle` (true): after the last day start again at day 1; false stays on the last day.
- `Remind` (true): the chat reminder.
- `UseNui` (true): false makes `/daily` claim straight away from chat, without the screen.

## For resource developers
`player` is a player number or a character id.
`GetDailyStatus(player)` returns `claimed`, `streak`, `next`, `reward`, `waitMinutes` and `total`, or
nothing when there is no such character.
`ClaimDaily(player)` claims as if the player pressed the button and returns `ok, streak, reward, missing`
(or `false, reason`). The character has to be online, also when you give its id. `missing` lists the parts
that could not be given, each with `text`, `reason` and either `item` and `count` or `money` and `account`;
it is empty when everything arrived, and the player is told either way.
Event `orp:dailyClaimed` (characterId, streak, reward); every claim goes to `orp:log` category `daily`.

The screen only asks; the server checks everything again (loaded character, time online, already
claimed) and a claim is written atomically with `UpdatePlayerData`, so a double click or a second
client cannot claim twice. Claim requests from one player are ignored for two seconds after the last.

## How it stores data
Player data `daily` per character: `last` (day number), `streak`, `best`, `total`.
`orp:characterDeleted` removes it.

Tests: `luajit resources/[orp]/orp-daily/tests/stub_run.lua resources/[orp]/orp-daily` and, for the screen,
`node resources/[orp]/orp-daily/tests/page_test.js`.

## Database
`sql/orp-daily.sql`: `orp_daily_streaks`. See CONTRIBUTING.md, "Database".
