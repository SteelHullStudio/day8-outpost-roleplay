-- orp-weather settings
Config = {
    -- true: the line appears only once the player is in the world with a character (orp-identity says so); false without orp-identity
    WaitForCharacter = true,

    -- Where the line sits: 'compass' (under the ORP compass, top centre) or 'top' (at the very top, for orp-hud with ShowCompass = false)
    Anchor = 'compass',
    -- Move it from there, in vh (right and down are positive)
    OffsetX = 0,
    OffsetY = 0,

    -- Temperature in 'C' or 'F' (keep it the same as TemperatureUnit in orp-hud)
    TemperatureUnit = 'C',
    -- Wind in 'm/s', 'km/h' or 'mph'; false hides the wind
    WindUnit = 'm/s',
    ShowShelter = true,  -- Sheltered / Exposed
    ShowEvents = true,   -- a red line under it while d8-weather runs an event (tornado, earthquake, ...)

    -- How often the weather is read (ms)
    RefreshMs = 1000,
}
