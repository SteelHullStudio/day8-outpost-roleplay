-- orp-voice client: the key for whisper, normal and shout; which channel Day8's radio key talks on (your job, the
-- dispatch channel or a phone call); and the voice sign of orp-hud: how far you are heard, whether you talk and on
-- which radio. The sign goes to orp-hud at most four times a second, and only when it changed: every frame the HUD page
-- paints costs the engine CPU.

local function native(name) return rawget(_G, name) end
local hasVoice = native('GetVoiceState') ~= nil and native('SetVoiceRadioChannel') ~= nil

local serverOn = false   -- the server said voice is on
local radios = {}        -- { { id, label }, ... }: the job channels the server put this player on
local talkIndex = 1      -- which of them the radio key talks on
local call = nil         -- { channel } while a phone call lasts
local range = { id = 'normal', label = 'Normal' }
local talking, talkingOn = false, nil

local function now() local t = native('GetGameTimer') return t and t() or os.time() * 1000 end
local function notify(text, kind) local n = native('Notify') if n then pcall(n, text, { type = kind or 'info' }) end end

local function talkChannel()
    if call then return call.channel end
    local r = radios[talkIndex] or radios[1]
    return r and r.id or nil
end

local function applyRadio()
    local ch = talkChannel()
    if ch and hasVoice then pcall(SetVoiceRadioChannel, ch) end
end

-- ------------------------------------------------------------------------------------------------ the HUD sign
local GAP = 250   -- ms between two signs: at most four a second
local sentKey, lastSent, waiting = nil, -GAP, false

local function signNow()
    local st = {}
    if hasVoice then
        local ok, s = pcall(GetVoiceState)
        if ok and type(s) == 'table' then st = s end
    end
    if not (hasVoice and serverOn and st.available == true) then return { shown = false } end
    local r = radios[talkIndex] or radios[1]
    return {
        shown = true,
        on = st.on == true,                 -- the player switched the microphone on (only they can)
        silenced = st.silenced == true,
        range = range.label, metres = tonumber(st.range),
        talking = talking, onRadio = talking and talkingOn ~= nil,
        radio = call and 'Phone call' or (r and r.label) or nil,
    }
end

local function keyOf(s)
    if not s.shown then return 'hidden' end
    return table.concat({ tostring(s.on), tostring(s.silenced), s.range or '', tostring(s.metres), tostring(s.talking),
        tostring(s.onRadio), s.radio or '' }, '|')
end

local push
push = function()
    local s = signNow()
    local key = keyOf(s)
    if key == sentKey then return end
    local t = now()
    if t - lastSent < GAP then
        if not waiting then
            waiting = true
            SetTimeout(GAP - (t - lastSent), function() waiting = false push() end)
        end
        return
    end
    lastSent, sentKey = t, key
    TriggerEvent('orp-hud:voice', s)
end

-- ------------------------------------------------------------------------------------------------ from the server
RegisterNetEvent('orp-voice:state', function(s)
    if type(s) ~= 'table' then return end
    if s.on ~= nil then serverOn = s.on == true end
    if type(s.range) == 'table' then range = s.range end
    if s.call ~= nil or s.on == false then call = type(s.call) == 'table' and s.call or nil end
    applyRadio()
    push()
end)

RegisterNetEvent('orp-voice:radio', function(list)
    local before = talkChannel()
    radios = {}
    for _, c in ipairs(type(list) == 'table' and list or {}) do
        if type(c) == 'table' and c.id then radios[#radios + 1] = { id = c.id, label = tostring(c.label or c.id) } end
    end
    -- stay on the channel the player chose, when it is still there
    talkIndex = 1
    for i, c in ipairs(radios) do if c.id == before then talkIndex = i end end
    applyRadio()
    push()
end)

RegisterNetEvent('orp-voice:call', function(c)
    call = type(c) == 'table' and c.channel and { channel = c.channel } or nil
    applyRadio()
    push()
end)

RegisterNetEvent('orp-voice:range', function(r)
    if type(r) ~= 'table' then return end
    range = { id = r.id, label = tostring(r.label or r.id) }
    push()
end)

-- ------------------------------------------------------------------------------------------------ from Day8's voice
AddEventHandler('voiceTalking', function(entityId, isTalking, ch)
    local me = native('PlayerPedId')
    if not me then return end
    local ok, id = pcall(me)
    if not ok or entityId ~= id then return end
    talking, talkingOn = isTalking == true, isTalking and ch or nil
    push()
end)

AddEventHandler('voiceStateChanged', function() push() end)

-- ------------------------------------------------------------------------------------------------ keys and commands
if hasVoice then
    RegisterCommand('orp_voice_range', function()
        if not serverOn then return end
        TriggerServerEvent('orp-voice:range')
    end)
    RegisterKeyMapping('orp_voice_range', 'Voice: whisper, normal or shout', 'keyboard', Config.RangeKey or 'SEMICOLON')

    -- which of your radio channels the radio key talks on (your job's or dispatch); a phone call goes first
    RegisterCommand('radiochannel', function()
        if #radios == 0 then return notify('You have no radio: only on duty, for the jobs that have one.', 'error') end
        if call then return notify('You are on the phone: the radio key talks into the call until you hang up.') end
        talkIndex = talkIndex % #radios + 1
        applyRadio()
        notify(('The radio key talks on %s.'):format(radios[talkIndex].label), 'success')
        push()
    end)
end

AddEventHandler('onClientResourceStart', function(name)
    if name ~= GetCurrentResourceName() then return end
    if hasVoice then TriggerServerEvent('orp-voice:ready') end
end)

AddEventHandler('onClientResourceStop', function(name)
    if name ~= GetCurrentResourceName() then return end
    TriggerEvent('orp-hud:voice', { shown = false })
end)
