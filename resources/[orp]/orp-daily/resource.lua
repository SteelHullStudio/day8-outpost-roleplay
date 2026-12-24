name 'orp-daily'
version '0.3.0'
author 'Steel Hull Studio'
description 'Daily reward: once a day money or items, more for every day in a row'
game_version '3.5'

config 'config.lua'
ui_page 'html/index.html'
files { 'html/index.html', 'html/orp.css', 'html/style.css', 'html/app.js', 'html/fonts/*', 'html/orp-rig.js', 'html/orp-icons.js', 'html/grime.png', 'html/tape.png', 'html/blood.png', 'html/crack.svg' }
dependencies { 'orp-core', 'orp-ui' }
client_scripts { 'client/*.lua' }
server_scripts { 'server/*.lua' }
