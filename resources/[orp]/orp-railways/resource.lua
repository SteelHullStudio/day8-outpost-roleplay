name 'orp-railways'
version '0.2.11'
author 'Steel Hull Studio'
description 'Train driver job, dispatcher panel, freight contracts, rail depots, licences, maintenance and business freight hooks on top of d8-rails'
game_version '3.5'

config 'config.lua'
ui_page 'html/index.html'
files { 'html/index.html', 'html/orp.css', 'html/style.css', 'html/app.js', 'html/fonts/*', 'html/orp-rig.js', 'html/grime.png', 'html/tape.png', 'html/blood.png', 'html/crack.svg' }
dependencies { 'd8-rails', 'orp-core', 'orp-ui' }
shared_scripts { 'shared/*.lua' }
client_scripts { 'client/*.lua' }
server_scripts { 'server/state.lua', 'server/depots.lua', 'server/contracts.lua', 'server/dispatch.lua', 'server/main.lua' }
