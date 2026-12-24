local core = exports['orp-core']

-- The chat's own markup is not for players: colours ([rrggbb], [rrggbbaa], [-]) and styles ([b], [i], [u], [s], [c],
-- [sub], [sup], [url=...] and their closing tags). Again until nothing changes, so [[ff0000]ff0000] leaves nothing.
local function strip(text)
    text = text:gsub('%[%x%x%x%x%x%x%x%x%]', ''):gsub('%[%x%x%x%x%x%x%]', ''):gsub('%[%-%]', '')
    text = text:gsub('%[/?[bBiIuUsScC]%]', ''):gsub('%[/?[sS][uU][bBpP]%]', ''):gsub('%[/?[uU][rR][lL][^%]]*%]', '')
    return text
end

local function clean(text)
    text = tostring(text or ''):sub(1, tonumber(Config.MaxLength) or 250)
    for _ = 1, 10 do
        local before = text
        text = strip(text)
        if text == before then break end
    end
    return (text:gsub('^%s+', ''):gsub('%s+$', ''))
end

local lastOoc = {}
AddEventHandler('playerDropped', function(player) if player and player.source then lastOoc[player.source] = nil end end)

local function characterName(source)
    local ok, c = pcall(function() return core:GetCharacter(source) end)
    if ok and c and c.firstname and c.lastname then return c.firstname .. ' ' .. c.lastname end
    return GetPlayerName(source) or ('#' .. tostring(source))
end

local function within(source, range)
    local me = GetPlayer(source)
    if not me or not me.position then return { source } end
    local list, r2 = {}, range * range
    for _, s in ipairs(GetPlayers()) do
        local p = GetPlayer(s)
        if p and p.position then
            local dx, dy, dz = p.position.x - me.position.x, p.position.y - me.position.y, p.position.z - me.position.z
            if dx * dx + dy * dy + dz * dz <= r2 then list[#list + 1] = s end
        end
    end
    return list
end

local function send(targets, line)
    for _, s in ipairs(targets) do SendChatMessage(s, line) end
end

local function colour(key) return Config.Colors and Config.Colors[key] or 'eceef1' end

AddEventHandler('chatMessage', function(player, message)
    if not Config.LocalChat or type(player) ~= 'table' then return end
    local text = clean(message)
    if text == '' then return true end
    send(within(player.source, Config.LocalRange or 20),
        ('[%s]%s[-]: [%s]%s[-]'):format(colour('Name'), characterName(player.source), colour('Local'), text))
    return true
end)

RegisterCommand('me', function(source, args)
    local text = clean(table.concat(args, ' '))
    if text == '' or source <= 0 then return end
    send(within(source, Config.ActionRange or 20), ('[%s]* %s %s[-]'):format(colour('Me'), characterName(source), text))
end, { help = 'Describe what your character does', params = { { name = 'action', help = 'e.g. opens the door' } } })

RegisterCommand('do', function(source, args)
    local text = clean(table.concat(args, ' '))
    if text == '' or source <= 0 then return end
    send(within(source, Config.ActionRange or 20), ('[%s]* %s ((%s))[-]'):format(colour('Do'), text, characterName(source)))
end, { help = 'Describe the scene or the result of an action', params = { { name = 'description', help = 'e.g. the door is locked' } } })

RegisterCommand('ooc', function(source, args)
    if not Config.Ooc or source <= 0 then return end
    local text = clean(table.concat(args, ' '))
    if text == '' then return end
    local now = GetGameTimer()
    if lastOoc[source] and now - lastOoc[source] < (tonumber(Config.OocCooldownSec) or 5) * 1000 then
        return SendChatMessage(source, 'Wait a moment before the next OOC message.')
    end
    lastOoc[source] = now
    SendChatMessage(-1, ('[%s](OOC) %s: %s[-]'):format(colour('Ooc'), GetPlayerName(source) or '?', text))
end, { help = 'Out of character, to everyone', params = { { name = 'message', help = 'what you want to say' } } })
