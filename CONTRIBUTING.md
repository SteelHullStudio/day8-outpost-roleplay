# Working on ORP

## Branches
| Branch | What it holds | Update channel |
|---|---|---|
| **`main`** | All work lands here, in small commits. | **development**: servers with `day8_channel development` and players who chose "Development updates" |
| **`stable`** | Only tested releases, each tagged `vX.Y.Z`. | **stable**: everyone, by default |

The channel names say what a server owner gets. `development` is clearer to them than `main`.

## Roadmap and issues
- **Issues are the backlog.** Every bug, idea and task is an issue with three labels:
  - an area: `area: core`, `area: launcher`, `area: lua-api`, `area: content`, `area: nui`, ...
  - a type: `type: bug`, `type: feature`, `type: task`
  - a priority: `priority: high`, `medium` or `low`
  - Waiting on something else: `status: blocked`.
- **A milestone is a release**, for example *Day8Core 0.7*. Every issue that should be in it gets that milestone. The milestones together are the roadmap (see `docs/ROADMAP.md` in day8-core).
- **Commits refer to their issue:** `Fixes #12` closes it when the commit reaches `main` on GitHub.
- Questions and help go to the [Day8 forum](https://day8.steelhullstudio.nl/forum/), not the issue tracker.

## Releasing
1. All issues in the milestone are closed, or moved to the next milestone.
2. The release runs on a server with the development channel.
3. Move `stable` to the tested commit of `main` (fast-forward) and tag it `vX.Y.Z`.
4. Close the milestone.

## Assets (models, icons, sounds)
ORP is MIT licensed, and everything in this repository must be too.
- Add only your own work, or assets under CC0 or MIT. Name the source and licence in the commit.
- No models, icons or sounds from asset packs (Synty and the like) or from Feel: their licences do not allow redistribution or relicensing.
- A resource may support Feel as an optional extra (for example, use a Feel block when that resource is running), but never depend on it.

## Database
Every resource that keeps data ships its own schema: `sql/<resource>.sql`.
- MariaDB 10.5+ / MySQL 8, `utf8mb4`, InnoDB; table names start with the resource's prefix (`orp_`).
- Idempotent: only `CREATE TABLE IF NOT EXISTS` (and later `ALTER` steps in new numbered files
  `sql/<resource>-002.sql`, ...), so a new server can run it at any time and an existing one again.
- Money and counts that may never go below 0 get a `CHECK` constraint.
- New servers: Day8's database resource (d8-mysql) applies the files of every ensured resource in
  order and remembers what ran. Until that exists, server owners import them by hand.
- Give every server its own database and user, reachable only from the game server. Database
  credentials never go in git or a `config.lua` (players receive config files).
- Until Day8 has its database layer, the resources store the same data in Day8's own storage
  (day8data); the column names already match.

## Code style
- Comments only where server owners change something: the settings in `config.default.lua`, in plain
  words for people who do not program. Code, content scripts, manifests and SQL have none; names and
  the docs explain them.
- One style in every resource: the same helpers (`notify`, `steamId`, `sourceOf`), the same command
  messages, and the same `config.lua` layout.
- Events from players: a `RegisterNetEvent` handler gets only what the client sent; the sender is the
  global `source`. Start the handler with `local source = source` and never take the
  player from the arguments, or a modified client can act as any other player:
  `RegisterNetEvent('orp-phone:sms', function(targetId, text) local source = source ... end)`.

## Efficient by rule
Day8 offers the same result at several levels, for creative freedom: per-frame
client loops (`Wait(0)`, `DrawMarker`, `IsControlJustPressed`), event-driven ones (`RegisterKeyMapping`,
client zones), and declarative natives from the server (`AddInteraction`, `AddMarker`, `AddBlip`,
`Notify`). Server owners and modders may use any of them. **ORP and the base resources use only the efficient level:**
- No per-frame loops. Places, prompts and markers are declared once from the server with the
  declarative natives; keys go through `RegisterKeyMapping`, never through polling.
- Server work runs on events and timers with a real interval (`SetTimeout`), never a busy loop.
  State that changes over time is computed on read where it can be (shop stock, rent due).
- Every stored change goes through the atomic updates (`UpdatePlayerData`, `UpdateResourceKvp`).
- Check the cost with `day8 resmon` (once Day8 has it) before a release. An ORP resource stays well
  under 0.1 ms per tick on the server, with 64 players online.
