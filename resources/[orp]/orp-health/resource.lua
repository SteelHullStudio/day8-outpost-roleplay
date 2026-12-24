name 'orp-health'
version '0.1.3'
author 'Steel Hull Studio'
description 'Injuries and illnesses for roleplay, built from the game\'s own: bleeding, sprains, broken legs, concussion, infection, dysentery and food poisoning, caught from hits, falls, zombies, food and water, cured with the game\'s medical items or by a medic, shown on the ORP HUD'
game_version '3.5'

config 'config.lua'
dependencies { 'orp-core' }
client_scripts { 'client/*.lua' }
server_scripts { 'server/*.lua' }
