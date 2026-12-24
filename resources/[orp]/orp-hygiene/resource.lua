name 'orp-hygiene'
version '0.1.4'
author 'Steel Hull Studio'
description 'Optional survival hygiene per character: it drops over time and faster with heat, hard work and blood, shows on the ORP HUD next to injuries, makes you smell to others when low, and comes back with a wash at a shower, sink or water, in the rain or with soap'
game_version '3.5'

config 'config.lua'
dependencies { 'orp-core' }
content_scripts { 'content/*.lua' }
shared_scripts { 'shared/*.lua' }
client_scripts { 'client/*.lua' }
server_scripts { 'server/*.lua' }
