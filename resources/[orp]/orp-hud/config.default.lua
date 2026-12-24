-- orp-hud settings
Config = {
    -- true: hide the game's own HUD (stat bars, compass with day and time, location box, quest tracker,
    -- tooltips) and show the ORP HUD instead. Needs Day8Core 0.7.42 or newer.
    HideVanillaHud = true,
    -- Vanilla parts that stay visible while the rest is hidden.
    -- Names: toolbelt, statbars, itemStats (ammo, vehicle), compass, location, questTracker, party, tooltips
    -- The toolbelt and the ammo display (itemStats) are orp-inventory's toolbelt bar now. Without it (orp-inventory
    -- not running, its Toolbelt = false, or a Day8Core without toolbelt natives) the game's toolbelt and itemStats
    -- come back by themselves.
    KeepVanilla = {},
    -- The game's own buffs that take health or hold you back (Starving, Dehydrated, on fire, radiation ...) were in the
    -- vanilla HUD hidden above. The ORP HUD lists them with the injuries (orp-health) instead, and a notification says
    -- what helps when one starts. match: a Lua pattern on the buff name; hurts: it takes health (marked on the HUD);
    -- icon: an item icon for the line (the game's buff icons are no item icons); help: what the notification says
    -- helps (without it: the items the game says cure it). Every injury and illness of the game is listed as well
    -- (when orp-health does not replace them). false: none of this.
    GameBuffs = {
        { match = '^buffStatusHungry03$', hurts = true, icon = 'foodCanChili', help = 'Eat something.' },
        { match = '^buffStatusHungry02$', icon = 'foodCanChili', help = 'Eat something.' },
        { match = '^buffStatusThirsty03$', hurts = true, icon = 'drinkJarBoiledWater', help = 'Drink something.' },
        { match = '^buffStatusThirsty02$', icon = 'drinkJarBoiledWater', help = 'Drink something.' },
        { match = '^buffIsOnFire$', hurts = true, help = 'Get away from the fire.' },
        { match = '^buffElementFreezing$', hurts = true, help = 'Warm up: warmer clothes, a fire or shelter.' },
        { match = '^buffElementSweltering$', hurts = true, help = 'Cool down: shade, water or lighter clothes.' },
        { match = '^buffRadiation', hurts = true, help = 'Leave the radiated area.' },
        { match = '^buffDrowning', hurts = true, help = 'Swim up for air.' },
        { match = '_Storm_Stage0', hurts = true, help = 'Find shelter from the storm.' },
        { match = '_Hazard0', hurts = true, help = 'Leave this area, or wear protection against it.' },
    },

    -- Turn off the vanilla challenges (list, tracker, popups) and the intro tutorial on this server
    DisableChallenges = true,
    DisableTutorial = true,

    -- Parts of the ORP HUD
    ShowVitals = true,      -- health, stamina, food and water, bottom left
    ShowCompass = true,     -- compass with location, day and time, top centre
    ShowMoney = true,       -- cash, bank, black money, job and duty, top right
    ShowTemperature = true, -- temperature next to the time

    -- Clock: 24 (14:05) or 12 (2:05 PM)
    ClockFormat = 24,
    -- Temperature in 'C' or 'F'
    TemperatureUnit = 'C',
    -- Below this share (0-1) a vital bar warns
    LowVital = 0.25,
    -- true: the HUD appears only once the player is in the world with a character (orp-identity says so); false without orp-identity
    WaitForCharacter = true,
    -- Key that switches between first and third person (players can change it in the key settings); false: no key
    ViewKey = 'F5',
}
