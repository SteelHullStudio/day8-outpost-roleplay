-- orp-minimap settings
Config = {
    -- Shown when the player joins; the toggle key or /minimap switches it
    VisibleByDefault = true,
    -- true: the map appears only once the player is in the world with a character (orp-identity says so); false without orp-identity
    WaitForCharacter = true,

    -- Size in vh (share of the screen height). 25 is the width of the ORP vitals, so both line up.
    Width = 25,
    Height = 20,
    -- Move the map from its place above the vitals, in vh (right and up are positive)
    OffsetX = 0,
    OffsetY = 0,
    -- true: the map moves up when orp-health shows injuries or illnesses above the vitals
    FollowConditions = true,

    -- true: the map turns with the player (heading up); false: north up
    Rotate = true,
    -- Zoom steps and the one to start on (index into Zooms). At 1.0 the map shows 48 blocks across.
    Zooms = { 0.75, 1.0, 1.35, 1.8 },
    DefaultZoom = 2,

    ShowBlips = true,    -- server blips (AddBlip), as on the ORP compass
    ShowPlayers = true,  -- other players near you
    ShowHostiles = false, -- zombies and other hostiles near you
    ShowWaypoint = true, -- the orp-map waypoint, held at the edge when it is off the map

    -- Blocks scanned around the player for the terrain (4-32), and how often the map updates (ms)
    VoxelRadius = 28,
    RefreshMs = 200,

    -- Default keys; players can rebind them in the Day8 key settings. M is the ORP map.
    ToggleKey = 'N',
    ZoomInKey = 'EQUALS',
    ZoomOutKey = 'MINUS',
}
