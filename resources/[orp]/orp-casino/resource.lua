name 'orp-casino'
version '0.2.5'
author 'Steel Hull Studio'
description 'Server-authoritative multiplayer casino with chips economy, cashier, progressive jackpot and six games'
game_version '3.5'

config 'config.lua'
ui_page 'html/index.html'
files { 'html/index.html', 'html/orp.css', 'html/style.css', 'html/app.js', 'html/fonts/*', 'html/orp-rig.js', 'html/grime.png', 'html/tape.png', 'html/blood.png', 'html/crack.svg' }
dependencies { 'orp-core', 'orp-ui' }
client_scripts { 'client/*.lua' }
server_scripts {
    'server/economy.lua',
    'server/blackjack.lua',
    'server/roulette.lua',
    'server/slots.lua',
    'server/poker.lua',
    'server/craps.lua',
    'server/vault.lua',
    'server/main.lua',
}
