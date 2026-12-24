name 'orp-crafting'
version '0.2.6'
author 'Steel Hull Studio'
description 'Custom Lua workbench crafting with job-gated stations, server-side ingredient checks, timers and NUI recipe book'
game_version '3.5'

dependencies { 'orp-core' }
config 'config.lua'
ui_page 'ui/index.html'
server_scripts { 'server/*.lua' }
client_scripts { 'client/*.lua' }
files { 'ui/*', 'ui/fonts/*' }
