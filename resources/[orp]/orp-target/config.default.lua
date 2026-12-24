-- orp-target settings (copy to config.lua to override).
--
-- Look at something and press the target key: a menu in the ORP style shows what you can do with it.
-- The same menu is opened by other resources from the server (a bank, a shop, the job centre) with
-- exports['orp-target']:OpenMenu(source, menu), so players click instead of typing chat commands.
--
-- Options on players and vehicles live here, so a server owner can add, remove or rename them.
-- An option runs a chat command as the player who picked it; the command itself still checks
-- everything (job, duty, distance, money), so a menu never gives more rights than typing it.
--   label, description, icon: what the player sees (icon: one or two characters)
--   command: the command without '/', with {target} (the player looked at, server id) and
--            {name} for every input below
--   inputs: fields asked before running: { name, label, type = 'number'|'text'|'select', min, max,
--           default, placeholder, maxLength, options = { 'cash', 'bank' } }
--   confirm: a question; the player has to click twice
--   job: only for this job (or a list of jobs); onDuty = true: only while on duty
--   downed = true/false: only when the player looked at is (not) downed
--   cuffed = true/false: only when the player looked at is (not) cuffed (orp-police)
-- Options whose command does not exist on the server (resource not started) or that the player may
-- not use (aces) are left out automatically.
Config = {
    Key = 'LMENU',         -- Left Alt
    MaxDistance = 4.0,     -- default raycast distance in metres
    PlayerReach = 4.0,     -- how close you must be to a player for the player options
    VehicleReach = 6.0,    -- how close you must be to a vehicle for the vehicle options

    PlayerOptions = {
        { label = 'Give cash', icon = '$', command = 'pay {target} {amount}',
          inputs = { { name = 'amount', label = 'Amount', type = 'number', min = 1, max = 1000000 } } },
        { label = 'Send an invoice', icon = '#', command = 'bill {target} {amount} {reason}',
          job = { 'ambulance', 'mechanic', 'taxi' }, onDuty = true,
          inputs = { { name = 'amount', label = 'Amount', type = 'number', min = 1, max = 10000 },
                     { name = 'reason', label = 'Reason', type = 'text', maxLength = 80, placeholder = 'Repair, treatment, ride...' } } },
        { label = 'Revive', icon = '+', command = 'revive {target}', job = 'ambulance', onDuty = true, downed = true },
        { label = 'Cuff', icon = '!', command = 'cuff {target}', job = 'police', onDuty = true, cuffed = false },
        { label = 'Uncuff', icon = '!', command = 'uncuff {target}', job = 'police', onDuty = true, cuffed = true },
        { label = 'Search', icon = '?', command = 'search {target}', job = 'police', onDuty = true },
        { label = 'Write a fine', icon = '!', command = 'fine {target} {amount} {reason}', job = 'police', onDuty = true,
          inputs = { { name = 'amount', label = 'Amount', type = 'number', min = 1, max = 100000 },
                     { name = 'reason', label = 'Reason', type = 'text', maxLength = 80, placeholder = 'Speeding, trespassing...' } } },
        { label = 'Jail', icon = '!', command = 'jail {target} {minutes} {reason}', job = 'police', onDuty = true, cuffed = true,
          inputs = { { name = 'minutes', label = 'Minutes', type = 'number', min = 1, max = 120, default = 10 },
                     { name = 'reason', label = 'Reason', type = 'text', maxLength = 80 } } },
        { label = 'Records', icon = '?', command = 'records {target}', job = 'police', onDuty = true },
        { label = 'Offer a job', icon = '+', command = 'hire {target}',
          description = 'Bosses: offers this person a job in your company' },
        { label = 'Give a key of your vehicle', icon = 'K', command = 'givekeys {target}',
          description = 'Stand next to a vehicle you own' },
    },

    VehicleOptions = {
        { label = 'Lock / unlock', icon = 'L', command = 'lock' },
        { label = 'Fill up', icon = 'F', command = 'refuel', description = 'At a gas station' },
        { label = 'Put in the garage', icon = 'G', command = 'garage store', description = 'At a garage' },
        { label = 'Impound', icon = '!', command = 'impound', job = 'police', onDuty = true,
          confirm = 'Tow this vehicle to the impound lot?' },
    },
}
