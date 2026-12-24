name 'orp-power'
version '0.2.6'
author 'Steel Hull Studio'
description 'Electricity without a cable to every lamp: a panel at a relay to group lamps and switches into circuits, timers, hidden wires, and a power company with meters and bills'
game_version '3.5'

config 'config.lua'
ui_page 'html/index.html'
files { 'html/index.html', 'html/orp.css', 'html/style.css', 'html/app.js', 'html/fonts/*', 'html/orp-rig.js', 'html/grime.png', 'html/tape.png', 'html/blood.png', 'html/crack.svg' }
dependencies { 'orp-core', 'orp-ui' }
client_scripts { 'client/*.lua' }
server_scripts { 'server/*.lua' }
