# orp-jobcenter

The job centre, and hiring by bosses. Jobs themselves (names, grades, salaries) live in orp-core's
`config.lua`; this resource decides who may get which job. Every change goes through orp-core
`SetJob`, so the job log and the `orp:jobChanged` event stay in one place.

## For players
| Command | Where | What |
|---|---|---|
| `/jobs` | anywhere | the public jobs, their pay, and which jobs hire through a boss |
| `/takejob <job>` | job centre | take a public job (once per `ChangeCooldownMinutes`) |
| `/quitjob` | anywhere | back to unemployed |
| `/acceptjob`, `/declinejob` | anywhere | answer a boss's job offer |

Press E at the job centre for a menu of the public jobs. Outside it, `/takejob` tells you how far away it is.
Someone in a hired job (police, EMS) must `/quitjob` before taking a public job, so nobody loses a
whitelisted job by accident; the menu says so on each job, and during the cooldown it shows the minutes left.
Every result (hired, quit, an offer, fired, promoted) shows as a notification, also to the other player.

## For bosses
A boss is a grade with `boss = true` in orp-core (police chief, chief of medicine, mechanic and taxi
owners). A boss manages only their own job, and only grades below their own.

| Command | What |
|---|---|
| `/hire <id> [grade]` | offers an online player a job (default grade 0); they have `OfferSeconds` to `/acceptjob` |
| `/fire <id or SteamID64>` | back to unemployed |
| `/promote <id or SteamID64>`, `/demote ...` | one grade up or down, never up to your own grade |
| `/employees` | everyone in your job, online with their id, offline with their SteamID64 |

Hiring is an offer, never a forced change: a boss cannot push someone out of their current job.
Admins can still set any job directly with orp-core's `/setjob`.

## Location (Navezgane)
The courthouse (`courthouse_med_01`) at (-1566, 81, 1828), 60 x 60 blocks, next to the Navezgane
Bank. On another map, put your own location(s) in `config.lua` (box or sphere).

## Settings
`PublicJobs` (job, starting grade, description; default taxi, mechanic, trucker, lumberjack, miner
and farmer; their work is in orp-jobs), `QuitJob`,
`ChangeCooldownMinutes` (30), `OfferSeconds` (120). New jobs are added in orp-core first and then listed
in `PublicJobs`. At start the resource prints public jobs that orp-core
does not know.

## For resource developers
Exports (no location check, for NUI and a phone later; a player is a source or a SteamID64; each
returns `true, ...` or `false, reason`): `TakeJob(player, job)`, `QuitJob(player)`,
`OfferJob(boss, target, grade)`, `AcceptOffer(player)`, `DeclineOffer(player)`, `Fire(boss, target)`,
`Promote(boss, target)`, `Demote(boss, target)`, `GetEmployees(job)`, `GetPublicJobs()`,
`GetCooldown(player)` (seconds), `ResetCooldown(player)`.

## How it stores data
- The cooldown: player data `jobcenter` (`taken`, `job`).
- The employee list: resource value `staff:<job>`, kept up to date from `orp:jobChanged`, so it also
  lists offline employees. Stale entries (fired elsewhere, deleted characters) drop out when the list is
  read. Staff hired before this resource ran appear once they are online.
- `orp:characterDeleted` removes the cooldown and any open offer.
- Open offers live in memory; an `ensure` of this resource keeps them (resource value `offers` while it is down).

Tests: `luajit resources/[orp]/orp-jobcenter/tests/stub_run.lua resources/[orp]/orp-jobcenter`.

## Database
`sql/orp-jobcenter.sql`: `orp_jobcenter_cooldowns`. With SQL the employee list is a query on
`orp_characters` (`job`, `job_grade`). See CONTRIBUTING.md, "Database".
