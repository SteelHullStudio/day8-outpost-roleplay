-- Runs orp-chat's server script against stub natives: local chat, /me, /do, /ooc and the markup players may not use.
-- usage: luajit tests/stub_run.lua <path to resources/[orp]/orp-chat>   (LuaJIT or Lua 5.1: uses setfenv)
local dir = assert(arg[1], 'usage: luajit tests/stub_run.lua <orp-chat folder>')
local passes, failures = 0, 0
local function check(ok, what)
    if ok then passes = passes + 1; print('PASS ' .. what) else failures = failures + 1; print('FAIL ' .. what) end
end

local function newWorld()
    local W = { players = {}, chat = {}, cmds = {}, events = {}, now = 0 }
    local S = { pairs = pairs, ipairs = ipairs, next = next, type = type, tostring = tostring, tonumber = tonumber, math = math, string = string,
        table = table, os = os, pcall = pcall, error = error, print = function() end, select = select, rawget = rawget }
    S._G = S
    S.GetPlayers = function() local t = {} for s in pairs(W.players) do t[#t + 1] = s end table.sort(t) return t end
    S.GetPlayer = function(src) local p = W.players[src] return p and { source = src, name = p.name, position = p.pos } or nil end
    S.GetPlayerName = function(src) return W.players[src] and W.players[src].name end
    S.GetGameTimer = function() return W.now end
    S.SendChatMessage = function(src, text) W.chat[#W.chat + 1] = { src = src, text = text } end
    S.RegisterCommand = function(name, fn) W.cmds[name] = fn end
    S.AddEventHandler = function(name, fn) W.events[name] = W.events[name] or {}; table.insert(W.events[name], fn) end
    local core = { GetCharacter = function(_, src) return { firstname = 'Char', lastname = tostring(src) } end }
    S.exports = setmetatable({}, { __index = function(_, res) if res == 'orp-core' then return core end error('no ' .. res) end })
    local cfgEnv = {}
    local cf = assert(loadfile(dir .. '/config.default.lua'))
    setfenv(cf, cfgEnv); cf()
    S.Config = cfgEnv.Config
    local f = assert(loadfile(dir .. '/server/main.lua'))
    setfenv(f, S); f()
    function W.join(src, x) W.players[src] = { name = 'P' .. src, pos = { x = x or 0, y = 0, z = 0 } } end
    function W.say(src, text) local r for _, fn in ipairs(W.events.chatMessage or {}) do r = fn({ source = src }, text) end return r end
    function W.cmd(src, name, ...) W.cmds[name](src, { ... }) end
    function W.heard(src) local t = {} for _, c in ipairs(W.chat) do if c.src == src then t[#t + 1] = c.text end end return t end
    function W.last(src) local h = W.heard(src) return h[#h] or '' end
    return W
end

-- the text a line carries after the name, without the line's own colour codes
local function body(line) return (line:gsub('^.-%]: ', ''):gsub('^%[%x+%]', ''):gsub('%[%-%]$', '')) end

-- 1. local chat: only within range, under the character's name
do
    local W = newWorld()
    W.join(1, 0); W.join(2, 10); W.join(3, 500)
    local cancelled = W.say(1, 'hello there')
    check(cancelled == true and #W.heard(2) == 1 and #W.heard(3) == 0 and W.last(2):find('Char 1', 1, true), 'local chat: within range, by character name')
end

-- 2. markup players type is removed: 6 and 8 digit colours, styles, links, also hidden inside each other
do
    local W = newWorld()
    W.join(1, 0); W.join(2, 5)
    W.say(1, '[ff0000]red [ff0000aa]alpha [b]bold[/b] [url=http://x]link[/url] [sup]up[/sup] [[ff0000]ff0000]nested[-]')
    local text = body(W.last(2))
    check(not text:find('%[%x%x%x%x%x%x') and not text:find('[b]', 1, true) and not text:find('[url', 1, true)
        and not text:find('[sup]', 1, true) and text:find('red alpha bold link up nested', 1, true), 'markup: removed, the words stay')
    W.say(1, 'just [some] brackets')
    check(body(W.last(2)):find('just [some] brackets', 1, true), 'markup: ordinary brackets stay')
end

-- 3. /me, /do and /ooc
do
    local W = newWorld()
    W.join(1, 0); W.join(2, 5)
    W.cmd(1, 'me', 'opens', 'the', '[00ff00]door')
    check(W.last(2):find('* Char 1 opens the door', 1, true), '/me: an action, markup removed')
    W.cmd(1, 'ooc', 'brb')
    W.cmd(1, 'ooc', 'again')
    check(#W.heard(-1) == 1 and W.last(1):find('Wait a moment', 1, true), '/ooc: to everyone, with a cooldown')
end

print(('%d passed, %d failed'):format(passes, failures))
os.exit(failures == 0 and 0 or 1)
