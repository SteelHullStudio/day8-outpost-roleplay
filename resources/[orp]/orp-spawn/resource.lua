name 'orp-spawn'
version '0.3.3'
author 'Steel Hull Studio'
description 'NUI spawn selector with Last Location and safe terrain-height teleports'
game_version '3.5'

dependencies { 'orp-core' }
config 'config.lua'
ui_page 'ui/index.html'
server_scripts { 'server/*.lua' }
client_scripts { 'client/*.lua' }
files { 'ui/*', 'ui/fonts/*' }
