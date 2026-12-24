local active = false
local typing = false

local function hideVanilla()
    local fn = rawget(_G, 'SetHudComponentVisible')
    if not fn or not rawget(_G, 'SendChatLine') then return false end
    local ok, err = pcall(fn, 'chat', false)
    if not ok then print(('[orp-chat] chat: %s'):format(tostring(err))) end
    return ok
end

active = hideVanilla()

local function open()
    if not active then return end
    SendNUIMessage({ action = 'open' })
    SetNuiFocus(true, false)
    typing = true
end

RegisterCommand('+orp_chat', open)
RegisterCommand('-orp_chat', function() end)
if active then RegisterKeyMapping('+orp_chat', 'Open the chat', 'keyboard', Config.OpenKey or 'T') end

-- Another resource (a showcase, a cutscene) can keep the lines on screen without opening the input: hold(true/false).
AddEventHandler('orp-chat:hold', function(on)
    SendNUIMessage({ action = 'hold', on = on ~= false })
end)

AddEventHandler('chatLineReceived', function(line)
    if not active or type(line) ~= 'table' then return end
    SendNUIMessage({ action = 'line', author = line.author, text = line.text, color = line.color, channel = line.channel })
end)

RegisterNUICallback('send', function(data, cb)
    SetNuiFocus(false, false)
    typing = false
    local text = type(data) == 'table' and data.text or nil
    if type(text) == 'string' then
        text = text:gsub('^%s+', ''):gsub('%s+$', '')
        if #text > 0 then
            if #text > (Config.MaxLength or 250) then text = text:sub(1, Config.MaxLength or 250) end
            local ok, err = pcall(SendChatLine, text)
            if not ok then print(('[orp-chat] SendChatLine: %s'):format(tostring(err))) end
        end
    end
    cb({ ok = true })
end)

RegisterNUICallback('close', function(_, cb)
    SetNuiFocus(false, false)
    typing = false
    cb({ ok = true })
end)

RegisterNUICallback('ready', function(_, cb)
    cb({ ok = true })
    SendNUIMessage({ action = 'config', enabled = active, maxLines = Config.MaxLines, fade = Config.FadeSeconds,
        maxLength = Config.MaxLength, history = Config.History })
end)


-- An ensure while typing must not leave the keyboard caught by a page that is gone; stopped for good the vanilla
-- chat comes back (a restart hides it again at once).
AddEventHandler('onClientResourceStop', function(name)
    if name ~= GetCurrentResourceName() then return end
    if typing then SetNuiFocus(false, false) end
    if active then pcall(SetHudComponentVisible, 'chat', true) end
end)
