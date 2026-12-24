name 'orp-trader'
version '0.1.5'
author 'Steel Hull Studio'
description 'Traders and shops: stock that runs out and restocks, prices that move with stock, daily deals, reputation and job discounts, licences, black market, job buyers, store robberies'
game_version '3.5'

config 'config.lua'
dependencies { 'orp-core', 'orp-dispatch' }
server_scripts { 'server/*.lua' }
