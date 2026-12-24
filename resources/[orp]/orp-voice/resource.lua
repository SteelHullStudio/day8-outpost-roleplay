name 'orp-voice'
version '0.1.0'
author 'Steel Hull Studio'
description 'Day8 voice in the town: job radios on duty (police, EMS, mechanic and a dispatch channel), phone calls of orp-phone, and whisper, normal or shout on one key'
game_version '3.5'

dependencies { 'orp-core' }
config 'config.lua'
server_scripts { 'server/*.lua' }
client_scripts { 'client/*.lua' }
