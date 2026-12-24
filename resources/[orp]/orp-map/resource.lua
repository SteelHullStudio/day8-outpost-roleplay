name 'orp-map'
version '0.3.5'
author 'Steel Hull Studio'
description 'The ORP map: the real world map with roads, water and relief, every POI by tier, the server blips and waypoints'
game_version '3.5'

dependencies { 'orp-core', 'orp-ui' }
config 'config.lua'
ui_page 'ui/index.html'
server_scripts { 'server/*.lua' }
client_scripts { 'client/*.lua' }
files { 'ui/*', 'ui/fonts/*' }
