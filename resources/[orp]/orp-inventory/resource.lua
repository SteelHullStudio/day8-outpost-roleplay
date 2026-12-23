name 'orp-inventory'
version '0.6.8'
author 'Steel Hull Studio'
description 'Custom NUI inventory with weight, drag-and-drop slots, toolbelt bar with ammo, loot window, stashes, drops and player-to-player give'
game_version '3.5'

dependencies { 'orp-core', 'orp-ui' }
config 'config.lua'
ui_page 'ui/index.html'
server_scripts { 'server/*.lua' }
client_scripts { 'client/*.lua' }
files { 'ui/index.html', 'ui/orp.css', 'ui/fonts/*', 'ui/orp-rig.js', 'ui/orp-icons.js', 'ui/grime.png', 'ui/tape.png', 'ui/blood.png', 'ui/crack.svg' }
