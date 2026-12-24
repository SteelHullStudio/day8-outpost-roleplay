# orp-logs

Sends ORP logs to Discord: money, society accounts, jobs, staff actions, reports and joins/leaves.
Every ORP resource raises `orp:log` (category, message, data); orp-logs collects them and sends one
embed per category every few seconds, so Discord's rate limit (about 30 per minute per webhook) is
never hit.

## Setup (server owner)
The webhook addresses are secrets: anyone who has one can post in your channel. **They do not go in
`config.lua`**, because players receive that file. Put them in `day8.cfg`, which stays on the server:
```
day8_httpAllow "discord.com"
set orp_logs_webhook        "https://discord.com/api/webhooks/..."   # every category
set orp_logs_webhook_money  "https://discord.com/api/webhooks/..."   # optional: own channel per category
```
Categories: `money`, `society`, `job`, `admin`, `report`, `player`, `core` are listed in `config.lua`, where you can
switch one off, change its colour and title, the batch interval and the sender name. A category that is not listed is
not sent, so a new one never starts posting by itself. The other resources log `police`, `ems`, `health`, `hygiene`,
`billing`, `daily`, `dispatch`, `housing`, `jobs`, `power`, `trader`, `vehicles`, `duty` and `license`: list the ones you want
(`police = true` sends it under its own name, or give it a colour and title), or set `OtherCategories = true` to send
every category. A `config.lua` that orp-logs 0.1.2 wrote has `OtherCategories = true`: set it to `false` there to
get this. Each category can have its own channel: `set orp_logs_webhook_<category> "..."`.
Without a webhook, logs are dropped quietly (only the server log keeps them).


## For resource developers
`TriggerEvent('orp:log', 'admin', 'Mia closed report #4')`, or `exports['orp-logs']:Log(category, message)`.
Messages longer than 900 characters are cut; a queue holds at most 200 messages per category while
Discord is unreachable. A batch Discord did not take (its rate limit: a pause of 15 s; unreachable: 30 s) is sent again;
one it refused (a wrong or deleted webhook) is dropped. Lines still waiting survive an `ensure`.

Tests: `luajit resources/[orp]/orp-logs/tests/stub_run.lua resources/[orp]/orp-logs`.
