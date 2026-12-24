name 'orp-jobs'
version '0.2.7'
author 'Steel Hull Studio'
description 'Work jobs: trucker deliveries paid by distance and supply lockers for jobs such as mechanics'
game_version '3.5'

config 'config.lua'
dependencies { 'orp-core' }
content_scripts { 'content/*.lua' }
server_scripts { 'server/*.lua' }
