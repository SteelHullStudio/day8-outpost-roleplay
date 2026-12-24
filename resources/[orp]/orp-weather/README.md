# orp-weather

The weather in the ORP HUD style: condition, temperature (°C or °F), wind with its direction, and whether the player is sheltered, as a second line under the orp-hud compass. While d8-weather runs an event (tornado, earthquake, ...) a red line appears under it.

It reads the weather with the Day8 natives (`GetBiomeAt`, `GetBiomeWeather`, `GetWindAt`, `IsUnderRoof`), so it works on its own. When d8-weather runs, it also takes the condition, temperature, phenomena and events from d8-weather's state (`d8-weather:syncState`).

Settings are in `config.lua` (copied from `config.default.lua` on first start): place (`Anchor`, offsets), temperature and wind units, shelter and events.

## Turn off the d8-weather card

d8-weather draws its own weather card top right, over the ORP job and money panels. Another resource cannot hide it, so turn it off in d8-weather itself; the weather, rain and snow effects and events keep running:

1. In `d8-weather/config.lua` set `UI.ShowHudBadge = false`.
2. `day8 restart d8-weather`

Until then orp-weather prints a reminder in the client console.

## Notes

The temperature next to the clock on the orp-hud compass comes from the player's stats (what the player feels); this line shows the air temperature of the biome. To show only one, set `ShowTemperature = false` in `orp-hud/config.lua`.

`html/preview.html` shows the line under the ORP compass in a browser (serve the `[orp]` folder over http; `?event=1` adds an event).
