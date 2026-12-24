-- orp-jobcenter settings. The location is for Navezgane; on another map, put your own position here.
-- shape: { type = 'box', min = {x,y,z}, max = {x,y,z} } or { type = 'sphere', center = {x,y,z}, radius = r }
-- point: where to stand to press E
Config = {
    -- Show the job centre on the map and the compass (Day8Core 0.7.44+)
    Blips = true,
    Locations = {
        -- the courthouse (courthouse_med_01) next to the Navezgane Bank
        { id = 'jobcenter_navezgane', label = 'Job Centre', point = { x = -1566, y = 82, z = 1828 },
          shape = { type = 'box', min = { x = -1596, y = 70, z = 1798 }, max = { x = -1536, y = 110, z = 1858 } } },
    },

    -- Jobs anyone can take at the job centre, with the grade they start at. Jobs that are not listed
    -- here (police, EMS) can only be joined when their boss hires you. The job must exist in orp-core.
    PublicJobs = {
        { job = 'taxi',     grade = 0, description = 'Drive people around town. Paid per paycheck, tips are yours.' },
        { job = 'mechanic', grade = 0, description = 'Repair and tow vehicles for the garage.' },
        { job = 'trucker',    grade = 0, description = 'Load cargo at the depot and deliver it across the map. Paid per delivery.' },
        { job = 'railways',   grade = 0, description = 'Operate locomotives, haul specialized freight and passenger trains, run armored rail convoys, and manage dispatch.' },
        { job = 'electrician', grade = 0, description = 'Maintain the city power grid, craft electrical equipment, connect properties, and repair outages.' },
        { job = 'lumberjack', grade = 0, description = 'Chop wood and sell it at the lumber yard (sawmill).' },
        { job = 'miner',      grade = 0, description = 'Mine ore and sell it at the mine or the quarry.' },
        { job = 'farmer',     grade = 0, description = 'Grow crops and sell them at the farmers market.' },
    },

    -- The job you get when you quit or are fired (the same as orp-core's DefaultJob)
    QuitJob = { job = 'unemployed', grade = 0 },

    -- Minutes between taking two jobs at the job centre (stops job hopping for paychecks)
    ChangeCooldownMinutes = 30,

    -- Seconds a job offer from a boss stays open (/acceptjob)
    OfferSeconds = 120,
}
