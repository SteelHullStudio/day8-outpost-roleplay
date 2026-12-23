name 'orp-police'
version '0.4.3'
author 'Steel Hull Studio'
description 'Police: duty at the station, cuffs, search and confiscate, fines to the police account, jail with time served'
game_version '3.5'

config 'config.lua'
dependencies { 'orp-core' }
content_scripts { 'content/*.lua' }
server_scripts { 'server/*.lua' }
