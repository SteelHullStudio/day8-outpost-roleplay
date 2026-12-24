name 'orp-scoreboard'
version '0.2.4'
author 'Steel Hull Studio'
description 'On-demand NUI scoreboard showing online count, on-duty Police/EMS/Mechanic and player list without broadcast floods'
game_version '3.5'

dependencies { 'orp-core' }
config 'config.lua'
ui_page 'ui/index.html'
server_scripts { 'server/*.lua' }
client_scripts { 'client/*.lua' }
files { 'ui/*', 'ui/fonts/*' }
