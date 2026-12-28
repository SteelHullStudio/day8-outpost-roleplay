name 'orp-railways'
version '0.3.0'
author 'Steel Hull Studio'
description 'Full railway career on d8-rails: 11-vehicle fleet builder, specialized freight, passenger service, armed escort convoys, crew pay, career streaks, depots, licences and dispatcher console'
game_version '3.5'

config 'config.lua'
ui_page 'html/index.html'
files { 'html/index.html', 'html/orp.css', 'html/style.css', 'html/app.js', 'html/fonts/*', 'html/orp-rig.js', 'html/grime.png', 'html/tape.png', 'html/blood.png', 'html/crack.svg' }
dependencies { 'd8-rails', 'orp-core', 'orp-ui' }
shared_scripts { 'shared/*.lua' }
client_scripts { 'client/*.lua' }
server_scripts { 'server/state.lua', 'server/depots.lua', 'server/contracts.lua', 'server/dispatch.lua', 'server/breakdowns.lua', 'server/main.lua' }
