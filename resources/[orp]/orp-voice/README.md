# orp-voice

Day8's voice in the town: radios for the jobs, phone calls, and whisper, normal or shout. It needs Day8Core 0.7.222 or
newer with `day8_voice true` in `day8.cfg`; each player switches their own microphone on in Day8's Voice window (pause
menu). Talking itself is Day8's: hold `,` to talk to who is near, `.` for the radio, `/` to mute (players choose other
keys in Options, Controls, Day8).

## What players get

- **Job radios.** On duty, police, EMS and mechanics are on the channel of their job, and police and EMS also on
  Dispatch, wherever they are. The radio key talks on the job's channel; `/radiochannel` switches it to Dispatch and
  back. Off duty, downed, dead or cuffed: no radio until that is over.
- **Phone calls** (orp-phone 0.4 or newer): Call on a contact, a conversation or the Directory; once the call is
  answered, the two callers are on a channel of their own until one hangs up, goes down or dies, is cuffed, plays
  another character or leaves. The radio key talks into the phone while the call lasts; the job radio is still heard.
  Who stands next to a caller hears them as normal speech, as Day8 does with every radio.
- **Whisper, normal, shout** on one key, `;` unless you change it: 3 metres, the server's own range (`day8_voiceRange`,
  20) and 40 metres. Every character starts on normal.
- **A sign in the HUD** (orp-hud), left of the job panel: how far you are heard, the radio channel or the phone call,
  green while you talk, orange on the radio, red while silenced, dimmed while your microphone is off. It changes at
  most four times a second and only when something changed, without animation.

## Without voice

When voice is switched off on the server, or the Day8Core is older, orp-voice writes one line in the server log and
stays silent: no key, no sign, no radio, and orp-phone offers no calls. The phone, the jobs and everything else work as
before. When the owner switches `day8_voice` while the server runs, orp-voice follows within 15 seconds, with a line
in the log.

## What is kept

Nothing that is said. Day8 passes speech on and keeps nothing; orp-voice only says who is on which channel and how far
a voice carries. It does not listen to speech, and it does not log who talked or called.

## Settings (`config.lua`)

- `Ranges`: the steps of the key, each with `id`, `label` and `metres` (1 to 60; none is the server's own range).
- `RangeKey`: the default key (`SEMICOLON`). Day8 lists it on the Day8 tab of the game's Controls.
- `Radio.Jobs`: job id from orp-core and the name of its channel. `Radio.Shared`: the channel several jobs share
  (Dispatch: police and ambulance). `Radio.Item`: an item the radio needs in the bag or toolbelt, for example from a
  content pack (`false`: none; ORP has no radio item).
- `PhoneCalls = false`: orp-phone offers no calls.

## For resource developers

Exports: `IsActive()` (voice is there and on), `CallsAvailable()`, `GetRadioChannels(source)`. Event
`orp-voice:changed` (on) when voice goes on or off. Channels are named `orp:<job>`, `orp:dispatch` and
`orp:call:<number>`; a resource of your own can use Day8's voice natives next to them.

orp-voice reacts to `orp:dutyChanged`, `orp:jobChanged`, `orp:playerLoaded` and `orp:playerUnloaded` (orp-core),
`orp-police:cuffChanged` (orp-police 0.4.2), `orp-phone:callStarted` and `orp-phone:callEnded` (orp-phone 0.4), and
Day8's `playerDowned`, `playerRevived`, `playerDied` and `playerSpawned`.
