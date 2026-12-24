# orp-billing

Invoices from jobs to players. A medic, mechanic or taxi driver on duty sends an
invoice; the customer pays it from the bank; the job's account gets the money and the sender a
commission. Police write fines in orp-police instead.

## For players
| Command | What |
|---|---|
| `/bills` | your unpaid invoices |
| `/paybill <number\|all>` | pays from your bank (all: only when the bank covers all of them) |

You get a message when an invoice arrives and, while any are unpaid, every time you join.

## For jobs
| Command | What |
|---|---|
| `/bill <id> <amount> <reason>` | on duty, within `BillDistance` metres, at most the job's `max` |
| `/cancelbill <id or SteamID64> <number>` | the sender, or a boss of that job |

Every step shows as a notification on both sides: the invoice sent (with the amount and the customer's name), the
invoice received, paid (with the sender's commission) and cancelled. `/bills` lists in the chat.

## Settings
- `BillingJobs`: which jobs may bill and their highest invoice (EMS 5000, mechanic 10000, taxi 1000).
  The job needs `society = true` in orp-core.
- `CommissionPercent` (10): the sender's part of every paid invoice; the rest goes to the job account.
- `MaxOpenBills` (10): most unpaid invoices per player, against invoice spam.

## For resource developers
`SendBill(sender, target, amount, reason)` (returns the invoice number), `GetBills(player)`,
`PayBill(player, number|'all')`, `CancelBill(player, target, number)`. Events `orp:billSent`
(id, job, sender, target, amount) and `orp:billPaid` (id, job, sender, payer, amount); everything goes
to `orp:log` category `billing`.

## How it stores data
Player data `bills` on the player who pays; resource value `nextBill`. `orp:characterDeleted` removes
a player's invoices.

## Database
`sql/orp-billing.sql`: `orp_billing_invoices`. See CONTRIBUTING.md, "Database".

Tests: `luajit resources/[orp]/orp-billing/tests/stub_run.lua resources/[orp]/orp-billing`.
