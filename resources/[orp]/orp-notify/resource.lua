name 'orp-notify'
version '0.2.4'
author 'Steel Hull Studio'
description 'Notifications and Press-E prompts in the ORP style, in place of the Day8 defaults'
game_version '3.5'

config 'config.lua'
ui_page 'html/index.html'
files { 'html/index.html', 'html/orp.css', 'html/style.css', 'html/app.js', 'html/fonts/*', 'html/orp-rig.js', 'html/grime.png', 'html/tape.png', 'html/blood.png', 'html/crack.svg' }
dependencies { 'orp-ui' }
client_scripts { 'client/*.lua' }
