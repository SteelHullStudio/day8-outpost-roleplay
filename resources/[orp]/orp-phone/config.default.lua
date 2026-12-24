-- orp-phone settings (copy to config.lua to change them)
Config = {
    Key = 'K',
    RequirePhoneItem = false, -- set true + PhoneItem = 'orpPhone' once your shop sells phones
    PhoneItem = 'resourceElectricParts',
    -- The Directory app lists everyone in town with their number; false: numbers go by word of mouth and contacts
    PublicDirectory = true,
    -- The 911 app: a job id from orp-core's Config.Jobs and its name on the phone (a job that does not exist is left out)
    Services = {
        { id = 'police', label = 'Police' },
        { id = 'ambulance', label = 'EMS' },
        { id = 'mechanic', label = 'Mechanic' },
    },
    MessagesKept = 150,       -- per character; the oldest go first
    ContactsMax = 100,
    MaxTransfer = 100000,     -- dollars in one bank transfer
    FeedMaxPosts = 25,
    -- Seconds between two posts, messages, transfers and calls to a service from one player
    PostCooldownSec = 15,
    SmsCooldownSec = 2,
    TransferCooldownSec = 5,
    CallCooldownSec = 30,
    -- Calls between phones (with orp-voice and Day8's voice on): how long a call rings before it is a missed call
    RingSeconds = 25,
}
