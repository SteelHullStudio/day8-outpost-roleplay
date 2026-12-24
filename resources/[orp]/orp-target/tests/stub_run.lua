-- Runs orp-target's client script against stub natives: look-at options on blocks, the option on every block
-- (AddGlobalBlockOption) and canInteract.
-- usage: luajit tests/stub_run.lua <path to resources/[orp]/orp-target>   (LuaJIT or Lua 5.1: uses setfenv)
local dir = assert(arg[1], 'usage: luajit tests/stub_run.lua <orp-target folder>')
local passes, failures = 0, 0
local function check(ok, what)
    if ok then passes = passes + 1; print('PASS ' .. what) else failures = failures + 1; print('FAIL ' .. what) end
end

local function newGame()
    local W = { commands = {}, nui = {}, net = {}, events = {}, exports = {}, toServer = {}, triggered = {}, sent = {}, focus = false }
    local S = { pairs = pairs, ipairs = ipairs, next = next, type = type, tostring = tostring, tonumber = tonumber, math = math,
        string = string, table = table, os = os, pcall = pcall, error = error, print = function() end, select = select,
        rawget = rawget, setmetatable = setmetatable }
    S._G = S
    S.GetCurrentResourceName = function() return 'orp-target' end
    S.RegisterCommand = function(name, fn) W.commands[name] = fn end
    S.RegisterKeyMapping = function() end
    S.GetAimTarget = function() return W.hit end
    S.SetNuiFocus = function(on) W.focus = on end
    S.SendNUIMessage = function(msg) W.sent[#W.sent + 1] = msg end
    S.RegisterNUICallback = function(name, fn) W.nui[name] = fn end
    S.RegisterNetEvent = function(name, fn) W.net[name] = fn end
    S.AddEventHandler = function(name, fn) W.events[name] = fn end
    S.TriggerServerEvent = function(name, ...) W.toServer[#W.toServer + 1] = { name = name, args = { ... } } end
    S.TriggerEvent = function(name, ...) W.triggered[#W.triggered + 1] = { name = name, args = { ... } } end
    S.exports = function(name, fn) W.exports[name] = fn end
    S.GetGameTimer = function() return 0 end
    S.Notify = function() end
    S.SendChatLine = function() return true end
    for _, f in ipairs({ 'config.default.lua', 'client/main.lua' }) do
        local chunk = assert(loadfile(dir .. '/' .. f))
        setfenv(chunk, S)
        chunk()
    end
    -- press Left Alt looking at hit: the options of the menu that opens (nil when none opens)
    function W.press(hit)
        W.hit = hit
        local before = #W.sent
        W.commands['+orp_target']()
        local msg = W.sent[#W.sent]
        if #W.sent == before or not msg or msg.action ~= 'open' then return nil end
        local labels = {}
        for i, o in ipairs(msg.options) do labels[i] = o.label end
        return labels, msg
    end
    function W.pick(index) W.nui.select({ index = index }, function() end) end
    function W.close() if W.focus then W.nui.close({}, function() end) end end
    return W
end

local chair = { kind = 'block', block = 'officeChair01Black', name = 'Office Chair', distance = 2.0, pos = { x = 10.4, y = 41.6, z = 20.5 },
                blockPos = { x = 10, y = 41, z = 20 } }
local wall = { kind = 'block', block = 'concreteBlock', name = 'Concrete', distance = 2.0, pos = { x = 11, y = 41.5, z = 20 },
               blockPos = { x = 11, y = 41, z = 20 } }
local far = { kind = 'block', block = 'officeChair01Black', name = 'Office Chair', distance = 3.8, pos = { x = 10.4, y = 41.6, z = 20.5 },
              blockPos = { x = 10, y = 41, z = 20 } }

do -- an option on every block, shown where canInteract says so
    local W = newGame()
    check(type(W.exports.AddGlobalBlockOption) == 'function', 'AddGlobalBlockOption is exported')
    local picked, asked = nil, {}
    local ok = W.exports.AddGlobalBlockOption({
        id = 'd8-sit:sit', label = 'Sit', icon = 'S', distance = 3.2,
        canInteract = function(hit) asked[#asked + 1] = hit.block return hit.block:lower():find('chair') ~= nil end,
        action = function(hit) picked = hit end,
    })
    check(ok == true, 'AddGlobalBlockOption takes the option')
    local labels = W.press(chair)
    check(labels and #labels == 1 and labels[1] == 'Sit', 'looking at a chair: the menu shows Sit')
    check(asked[#asked] == 'officeChair01Black', 'canInteract gets the block looked at')
    W.pick(1)
    check(picked and picked.block == 'officeChair01Black' and picked.blockPos.x == 10 and picked.blockPos.z == 20,
        'picking it runs action with the block looked at')
    check(W.focus == false, 'and the menu closes')
    check(W.press(wall) == nil, 'looking at a wall: canInteract says no, no menu opens')
    check(W.press(far) == nil, 'farther than its distance (3.2 m): not shown')

    -- the same id again replaces the option instead of adding a second one
    W.exports.AddGlobalBlockOption({ id = 'd8-sit:sit', label = 'Sit down', distance = 3.2,
        canInteract = function(hit) return hit.block:lower():find('chair') ~= nil end, action = function() end })
    labels = W.press(chair)
    check(labels and #labels == 1 and labels[1] == 'Sit down', 'the same id again: one option, the new one')
    W.close()

    -- a block's own options and the options on every block show together
    W.exports.AddBlockTarget('officeChair01Black', { id = 'orp-test:spin', label = 'Spin the chair', event = 'orp-test:spin' })
    labels = W.press(chair)
    check(labels and #labels == 2 and labels[1] == 'Spin the chair' and labels[2] == 'Sit down', 'own options first, then the ones on every block')
    W.pick(1)
    check(W.triggered[#W.triggered].name == 'orp-test:spin' and W.triggered[#W.triggered].args[1].block == 'officeChair01Black',
        'an event option still gets the hit')

    -- canInteract works on every kind of look-at option; one that fails hides only itself
    W.exports.AddBlockTarget('officeChair01Black', { id = 'orp-test:never', label = 'Never', canInteract = function() return false end, event = 'x' })
    W.exports.AddGlobalBlockOption({ id = 'orp-test:broken', label = 'Broken', canInteract = function() error('boom') end, event = 'x' })
    W.exports.AddGlobalBlockOption({ id = 'orp-test:odd', label = 'Odd', canInteract = 'yes', event = 'x' })
    labels = W.press(chair)
    check(labels and #labels == 2 and labels[1] == 'Spin the chair' and labels[2] == 'Sit down',
        'canInteract false, an error in it or not a function: that option is hidden, the others show')
    W.close()

    -- a resource that stops takes its options along (ids start with its name); RemoveTarget takes one out
    W.events.onClientResourceStop('d8-sit')
    labels = W.press(chair)
    check(labels and #labels == 1 and labels[1] == 'Spin the chair', 'd8-sit stops: its option on every block is gone')
    W.close()
    W.exports.RemoveTarget('orp-test:spin')
    check(W.press(chair) == nil, 'RemoveTarget takes an option out')
end

do -- kept over an ensure of orp-target: only plain options (an id and events); options with functions are added again
    local W = newGame()
    W.exports.AddGlobalBlockOption({ id = 'orp-test:plain', label = 'Look closer', event = 'orp-test:look' })
    W.exports.AddGlobalBlockOption({ id = 'd8-sit:sit', label = 'Sit', canInteract = function() return true end, action = function() end })
    local kept = {}
    for _, m in ipairs(W.toServer) do
        if m.name == 'orp-target:keep' then kept[#kept + 1] = m.args end
    end
    check(#kept == 1 and kept[1][1] == 'block' and kept[1][2] == '*' and kept[1][3].id == 'orp-test:plain' and kept[1][3].event == 'orp-test:look',
        'a plain option on every block is handed to the server to keep; one with functions is not')
    -- after an ensure the server gives the plain one back
    local W2 = newGame()
    W2.net['orp-target:restore']({ { kind = 'block', key = '*', opt = kept[1][3] } })
    local labels = W2.press(wall)
    check(labels and #labels == 1 and labels[1] == 'Look closer', 'the plain option on every block comes back after an ensure')
end

do -- the menu closes on the key that opens it (the page has the keyboard), and asks for icons in parts
    local W = newGame()
    W.exports.AddBlockTarget('officeChair01Black', { id = 'orp-test:sit2', label = 'Sit', event = 'orp-test:sit' })
    local labels, msg = W.press(chair)
    check(labels and msg.key == 'LMENU', 'the open message names the key (Config.Key)')
    local fh = assert(io.open(dir .. '/ui/index.html', 'r'))
    local page = fh:read('*a')
    fh:close()
    check(page:find('closeKey = keyName(d.key)', 1, true) ~= nil and page:find("=== closeKey) { e.preventDefault(); post('close')", 1, true) ~= nil,
        'the page closes on that key')
    check(page:find('ORPIcons.request', 1, true) ~= nil and page:find('__day8_icons', 1, true) == nil and page:find('orp-icons.js', 1, true) ~= nil,
        'icons come in parts through orp-icons.js')
end

print(('%d passed, %d failed'):format(passes, failures))
os.exit(failures == 0 and 0 or 1)
