name 'orp-minimap'
version '0.2.10'
author 'Steel Hull Studio'
description 'The ORP minimap: terrain around the player, heading, coordinates, zoom, blips, players and the orp-map waypoint, above the ORP vitals'
game_version '3.5'

config 'config.lua'
ui_page 'html/index.html'
files { 'html/index.html', 'html/orp.css', 'html/style.css', 'html/blocks.js', 'html/app.js', 'html/colors.js', 'html/fonts/*', 'html/orp-rig.js', 'html/orp-icons.js', 'html/grime.png', 'html/tape.png', 'html/blood.png', 'html/crack.svg' }
dependencies { 'orp-ui' }
client_scripts { 'client/*.lua' }
server_scripts { 'server/*.lua' }
