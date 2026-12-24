# Phone (orp-phone)

A smartphone on **K** (change it in the game's key settings, "Toggle smartphone"). **K** or **Esc** puts it away again;
Esc first goes back one screen.

## Apps

| App | What it does |
|---|---|
| Messages | Conversations per number: sent and received, unread badges, bank transfers in the conversation. A text also reaches a character who is not in town; they read it the next time they open the phone. |
| Contacts | Numbers saved with a name. A saved number shows by that name everywhere on the phone. |
| Bank | Bank and cash balance, and a transfer to a number or contact. The receiver has to be in town. |
| 911 | The services of `Config.Services` that exist as jobs in orp-core, with how many are on duty. The caller's location goes with the call (to orp-dispatch when it runs, else to everyone on duty). |
| City Feed | Posts everyone in town sees, kept over a restart. A post's number can be texted from the feed. |
| Directory | Everyone in town with their number (`Config.PublicDirectory = false` turns it off: numbers then go by word of mouth). |

The home screen shows the in-game day and time, up to two conversations with new messages and the latest feed post.

## Calls

With orp-voice and Day8's voice on (Day8Core 0.7.222 or newer, `day8_voice true`), a conversation, a contact and a
name in the Directory have a **Call** button. The other phone rings for `RingSeconds` (a notification says who calls,
also with the phone put away); **Answer** or `/answer` takes it, **Decline**, **Hang up** or `/hangup` ends it. While
the call lasts the two hear each other wherever they are: hold the radio key (`.` unless you changed it) to talk into
the phone. Who stands next to you hears you too, as normal speech. A call ends when one hangs up, goes down, dies, is
cuffed, plays another character or leaves; a call nobody answers is a missed call. One call at a time: a phone that
rings or is on a call is busy.

Without voice (switched off, or an older Day8Core) the phone has no Call buttons and works as before. Nothing about a
call is stored or logged, and nothing that is said: orp-voice only puts the two callers on a channel of their own.

## Phone numbers

Every character gets a number of its own (555-1000 to 555-9999), kept for good and never given to two characters.
A character from version 0.2 keeps the number it showed then, unless another character already had it.

## Settings (`config.lua`)

| Setting | Default | |
|---|---|---|
| `Key` | `'K'` | Key to open and close the phone |
| `RequirePhoneItem`, `PhoneItem` | `false` | Need an item to use the phone |
| `PublicDirectory` | `true` | The Directory app |
| `Services` | Police, EMS, Mechanic | `{ id = '<job>', label = '<name>' }` per 911 service |
| `MessagesKept` | `150` | Messages kept per character (the oldest go first) |
| `ContactsMax` | `100` | Contacts per character |
| `MaxTransfer` | `100000` | Dollars in one bank transfer |
| `FeedMaxPosts` | `25` | Posts on the feed |
| `PostCooldownSec`, `SmsCooldownSec`, `TransferCooldownSec`, `CallCooldownSec` | 15, 2, 5, 30 | Seconds between two of each from one player (`CallCooldownSec`: 911) |
| `RingSeconds` | `25` | How long a call rings before it is a missed call |

## For other resources (server exports)

```lua
local number = exports['orp-phone']:GetPhoneNumber(source)          -- '555-1234', or nil without a character
local player = exports['orp-phone']:GetPlayerByNumber('555-1234')   -- server id when that character is in town
exports['orp-phone']:SendText(source or '555-1234', 'Bank', 'Your loan is due tomorrow.')
```

`SendText` leaves a message from a service (it cannot be answered); it reaches characters who are not in town too.

Calls: `GetCall(source)` (`{ state = 'ringing'|'active', incoming, number }` or nil) and `GetActiveCalls()`
(`{ { id, a, b }, ... }`, the answered ones). Events `orp-phone:callStarted` (id, caller, receiver) when a call is
answered and `orp-phone:callEnded` (id, caller, receiver, reason: `hangup`, `down`, `cuffed`, `left`, `novoice`)
when it ends; orp-voice listens to them.

## Storage

The resource's own KVP: `num:<character>` and `owner:<number>` (the number book), `msgs:<character>`,
`contacts:<character>` and `feed`. Version 0.2's received texts (`sms:<character>`) become one old conversation the
first time the phone opens.

Tests: `luajit resources/[orp]/orp-phone/tests/stub_run.lua resources/[orp]/orp-phone`.
