# Map (orp-map)

The world map on **M** (`Config.Key`; players can change it in the game's key settings, "Open the map"). The same key
or **Esc** closes it again.

- The real map of the world (roads, water, relief; a sharper version on request), every POI by tier with a filter and
  a search, the server's blips (banks, shops, calls of your job, ...) and your position. **C** centres on you.
- Click a spot for a waypoint: a blip on the map and the compass that only you see; it goes when you get within
  `WaypointReachedDistance` metres, or with Clear, on the map and on orp-minimap at once. An `ensure` of this resource
  keeps it.

## Settings (`config.lua`)

| Setting | Default | |
|---|---|---|
| `Key` | `'M'` | Key to open and close the map |
| `WaypointReachedDistance` | 20 | Metres at which a waypoint is reached |
| `ShowTiers` | 0 to 5 | POI tiers shown when the map opens |

Tests: `luajit resources/[orp]/orp-map/tests/stub_run.lua resources/[orp]/orp-map`.

# Minimap (orp-minimap)

A small map above the vitals: the terrain around you, the server's blips, players near you (`ShowPlayers`), hostiles
(`ShowHostiles`) and the orp-map waypoint, held at the edge when it is off the map. **N** (`ToggleKey`) or `/minimap`
shows or hides it; `=` and `-` zoom. It follows the waypoint at once when it is set, reached or cleared, also after an
`ensure` of either resource. Icons come in parts (orp-ui's `orp-icons.js`); one too big for one answer is left out.
A blip whose icon does not load is a dot in the blip's own colour: Day8 gives colours from 0 to 1 (they were drawn
nearly black); 0 to 255 and `{ r, g, b }` work as well. With `FollowConditions` the minimap sits above every line
orp-hud shows, the game's buffs that take health included (`orp-hud:conditionsShown`).

Settings: `VisibleByDefault`, `WaitForCharacter`, `Width`, `Height`, `OffsetX`, `OffsetY`, `FollowConditions`,
`Rotate`, `Zooms`, `DefaultZoom`, `ShowBlips`, `ShowPlayers`, `ShowHostiles`, `ShowWaypoint`, `VoxelRadius`,
`RefreshMs`, `ToggleKey`, `ZoomInKey`, `ZoomOutKey`.

Tests: `luajit resources/[orp]/orp-minimap/tests/stub_run.lua resources/[orp]/orp-minimap` and
`node resources/[orp]/orp-minimap/tests/colors_test.js`.
