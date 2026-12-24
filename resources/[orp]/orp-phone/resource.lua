name 'orp-phone'
version '0.4.1'
author 'Steel Hull Studio'
description 'Smartphone: messages (also to characters not in town), calls between phones (with orp-voice), contacts, bank transfers, 911 services, the city feed and a directory; every character keeps a phone number of its own.'
game_version '3.5'

dependencies { 'orp-core' }
config 'config.lua'
ui_page 'ui/index.html'
server_scripts { 'server/*.lua' }
client_scripts { 'client/*.lua' }
files { 'ui/*', 'ui/fonts/*' }
