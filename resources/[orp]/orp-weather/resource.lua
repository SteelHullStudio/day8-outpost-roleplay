name 'orp-weather'
version '0.2.5'
author 'Steel Hull Studio'
description 'The weather line of the ORP HUD: condition, temperature, wind and shelter under the compass, with d8-weather events when it runs'
game_version '3.5'

config 'config.lua'
ui_page 'html/index.html'
files { 'html/index.html', 'html/orp.css', 'html/style.css', 'html/app.js', 'html/fonts/*', 'html/orp-rig.js', 'html/grime.png', 'html/tape.png', 'html/blood.png', 'html/crack.svg' }
dependencies { 'orp-ui' }
client_scripts { 'client/*.lua' }
server_scripts { 'server/*.lua' }
