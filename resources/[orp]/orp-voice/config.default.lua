-- orp-voice settings (copied to config.lua on first start; change them there)
Config = {
    -- How far a voice carries, in metres (1 to 60). Normal has no metres: the server's own range (day8_voiceRange, 20).
    -- One key steps through them, in this order; every player starts on Normal.
    Ranges = {
        { id = 'whisper', label = 'Whisper', metres = 3 },
        { id = 'normal',  label = 'Normal' },
        { id = 'shout',   label = 'Shout',   metres = 40 },
    },
    -- The default key; players choose their own in Options, Controls, Day8. Day8's own voice keys are , . and /
    RangeKey = 'SEMICOLON',

    -- Job radios: on duty, a job in Jobs is on a channel of its own; the radio key (Day8's, . by default) talks on it.
    -- Off duty, downed, dead or cuffed: no radio.
    Radio = {
        Jobs = { police = 'Police', ambulance = 'EMS', mechanic = 'Mechanic' },   -- job id from orp-core = name of its channel
        -- One channel these jobs share; /radiochannel switches the radio key between the job's channel and this one.
        Shared = { id = 'dispatch', label = 'Dispatch', jobs = { 'police', 'ambulance' } },
        -- An item the radio needs in the bag or toolbelt, for example from a content pack (false: no item needed).
        Item = false,
        ItemCheckSeconds = 10,
    },

    -- Phone calls of orp-phone: while a call lasts, the two callers are on a channel of their own and the radio key
    -- talks into the phone. false: orp-phone offers no calls.
    PhoneCalls = true,
}
