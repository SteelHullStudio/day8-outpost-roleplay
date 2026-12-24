-- orp-admin settings. Staff need the ace orp.staff, admins orp.admin (7DTD admins always have both).
-- In day8.cfg, for example:  add_ace group.staff orp.staff allow   /   add_ace group.admin orp.admin allow
Config = {
    -- Seconds a player has to wait between two /report messages
    ReportCooldown = 60,
    -- Open reports kept at most (the oldest is dropped first)
    MaxOpenReports = 100,
    -- Longest report text
    MaxReportLength = 300,
    -- Prefix of announcements in chat (colour codes work)
    AnnouncePrefix = '[ff8800]Announcement:[-] ',
    -- Ban duration when /ban gets none: 30m, 12h, 7d, 2w or permanent
    DefaultBanDuration = '7d',
    -- ACE permission required to open the Staff Panel and handle reports/moderation
    StaffAce = 'orp.staff',
    -- ACE permission required for admin actions (ban, give money, set job, weather)
    AdminAce = 'orp.admin',
    -- ACE permission required to open and spawn items from the Creative Item Spawn Menu
    SpawnAce = 'orp.admin',
    -- Default keybind for the Creative Item Spawn Menu (RegisterKeyMapping; set false to disable)
    CreativeKey = 'U',
    -- Optional keybind for the Staff Panel (set e.g. 'F10' to enable, or false to disable)
    StaffKey = false,
    -- Maximum item count allowed in a single spawn request
    MaxSpawnCount = 10000,
    -- Milliseconds to wait for client AddLocalItem acknowledgement before falling back to GiveItem
    DeliveryFallbackMs = 3500,
    -- Number of items shown per page in the Creative Menu grid
    PageSize = 72,
    -- Weather presets shown in Quick Tools when d8-weather is running. d8-weather knows: clear, rain, storm, snow,
    -- blizzard, fog, sandstorm, acid, hail, ashfall, aurora, rainbow
    WeatherPresets = { 'clear', 'rain', 'storm', 'fog', 'snow', 'blizzard', 'sandstorm' },
    -- Giving items with /giveitem <player | all> <item> [amount] [quality] (also from the console) and "Everyone" in the
    -- item menu. One player: the spawn right above; everyone at once also EveryoneAce (admins always may).
    Give = {
        Enabled = true,
        EveryoneAce = 'orp.giveall',
        MaxAmount = 10000,          -- the most at a time (the item menu keeps MaxSpawnCount)
        Tell = true,                -- the player gets a line about it
        Message = 'Staff gave you {amount}x {item}.',
        Never = {},                 -- items that may never be given
    },
}
