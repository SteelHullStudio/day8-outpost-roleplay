name 'orp-dispatch'
version '0.2.2'
author 'Steel Hull Studio'
description 'Dispatch: players and resources call a job, everyone of that job on duty sees the call with distance and direction'
game_version '3.5'

config 'config.lua'
dependencies { 'orp-core' }
server_scripts { 'server/*.lua' }
