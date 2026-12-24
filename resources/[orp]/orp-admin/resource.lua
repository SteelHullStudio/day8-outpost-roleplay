name 'orp-admin'
version '0.4.0'
author 'Steel Hull Studio'
description 'Creative item spawn menu (to one player or everyone, also /giveitem), staff panel, player reports, announcements, kick and ban for ORP servers'
game_version '3.5'

config 'config.lua'
ui_page 'html/index.html'
files { 'html/index.html', 'html/orp.css', 'html/style.css', 'html/app.js', 'html/fonts/*', 'html/orp-rig.js', 'html/orp-icons.js', 'html/grime.png', 'html/tape.png', 'html/blood.png', 'html/crack.svg' }
dependencies { 'orp-ui' }
client_scripts { 'client/*.lua' }
server_scripts { 'server/fallback.lua', 'server/give.lua', 'server/main.lua' }
