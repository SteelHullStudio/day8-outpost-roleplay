name 'orp-loot'
version '0.2.1'
author 'Steel Hull Studio'
description 'Outpost Roleplay loot: its own container system in the game (containers by category, the game container blocks pointed at them, job caches), rolled by the game, with safe zones, towns, rules and overrides rolled in Lua'
game_version '3.5'

config 'config.lua'
server_scripts { 'data/*.lua', 'server/roller.lua', 'server/system.lua', 'server/main.lua' }
