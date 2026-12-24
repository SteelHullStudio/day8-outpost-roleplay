# orp-minimap

The minimap in the ORP HUD style: the blocks around the player (walls, doors, water, plants, containers), heading, coordinates and zoom, with the server blips, players nearby and the orp-map waypoint.

It sits directly above the orp-hud vitals, on the same left edge and at the same width (25vh), and moves up when orp-health lists injuries or illnesses there. Size, offsets, rotation, zoom steps and what it shows are in `config.lua` (copied from `config.default.lua` on first start).

## Keys and commands

| Key | Command | |
| --- | --- | --- |
| N | `/minimap` | show or hide |
| = | | zoom in |
| - | | zoom out |

Players can rebind the keys in the Day8 key settings. M stays with orp-map.

Exports: `exports['orp-minimap']:SetMinimapVisible(bool)`, `exports['orp-minimap']:IsMinimapVisible()`.

## Do not run d8-minimap alongside it

orp-minimap replaces d8-minimap. With both started there are two maps bottom left, and both take the `/minimap` command. Remove `d8-minimap` from the server's start list (or stop it with `day8 stop d8-minimap`).

## Needs

Day8Core 0.7.156 or newer for `GetRadarVoxels` (without it the map shows no terrain), orp-ui. Works with orp-hud, orp-health, orp-map and orp-identity when they run.

`html/preview.html` shows the map beside the ORP HUD in a browser (serve the `[orp]` folder over http; `?conditions=2` lists two injuries).
