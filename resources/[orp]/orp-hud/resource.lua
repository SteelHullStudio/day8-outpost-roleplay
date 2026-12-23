name 'orp-hud'
version '0.4.11'
author 'Steel Hull Studio'
description 'The ORP HUD in place of the vanilla one: health, stamina, food and water, compass with location and time, cash, bank, job and duty, injuries and illnesses (orp-health)'
game_version '3.5'

config 'config.lua'
ui_page 'html/index.html'
files { 'html/index.html', 'html/orp.css', 'html/style.css', 'html/app.js', 'html/fonts/*', 'html/orp-rig.js', 'html/orp-icons.js', 'html/grime.png', 'html/tape.png', 'html/blood.png', 'html/crack.svg' }
dependencies { 'orp-core', 'orp-ui' }
client_scripts { 'client/*.lua' }
server_scripts { 'server/*.lua' }
