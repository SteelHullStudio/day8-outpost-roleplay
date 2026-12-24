name 'orp-target'
version '0.3.6'
author 'Steel Hull Studio'
description 'Look-at interaction on a key (Day8 GetAimTarget, zero cost while idle) and the shared ORP context menu other resources open from the server'
game_version '3.5'

config 'config.lua'
ui_page 'ui/index.html'
client_scripts { 'client/*.lua' }
server_scripts { 'server/*.lua' }
files { 'ui/*', 'ui/fonts/*' }
