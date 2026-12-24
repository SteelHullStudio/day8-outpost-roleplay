-- orp-chat settings
Config = {
    -- Key that opens the chat (key names: T, Y, RETURN, ...). Players can change it in their key settings.
    OpenKey = 'T',
    -- Lines kept on screen and in the scroll-back
    MaxLines = 80,
    -- Seconds before the lines fade out when the chat is closed (0 = never fade)
    FadeSeconds = 12,
    -- Longest line a player may type
    MaxLength = 250,
    -- Lines typed with arrow up/down remembered per session
    History = 30,

    -- Roleplay chat. true: a normal line is only heard by players within LocalRange metres, under the
    -- character's name. false: every line goes to everyone, as in the vanilla game.
    LocalChat = true,
    LocalRange = 20,
    -- /me (an action) and /do (a description) are seen within this many metres
    ActionRange = 20,
    -- /ooc: out of character, to everyone, under the player's own (Steam) name. Set to false to turn it off.
    Ooc = true,
    -- Seconds between two /ooc messages from one player
    OocCooldownSec = 5,
    -- Colours of the lines (hex, without #)
    Colors = { Local = 'eceef1', Name = 'f5ebe2', Me = 'c58af9', Do = '8ab4f8', Ooc = '9aa1ab' },
}
