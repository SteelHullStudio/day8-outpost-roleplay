name 'orp-electrician'
version '0.2.10'
author 'Steel Hull Studio'
description 'Electrician job, city power grid, substations, live faults, electrical workshop, citizen work orders, property breaker tiers, and grid monitor NUI'
game_version '3.5'

config 'config.lua'
ui_page 'html/index.html'
files { 'html/index.html', 'html/orp.css', 'html/style.css', 'html/app.js', 'html/fonts/*', 'html/orp-rig.js', 'html/grime.png', 'html/tape.png', 'html/blood.png', 'html/crack.svg' }
dependencies { 'orp-core', 'orp-ui', 'orp-power' }
client_scripts { 'client/*.lua' }
server_scripts { 'server/state.lua', 'server/grid.lua', 'server/faults.lua', 'server/workshop.lua', 'server/customers.lua', 'server/main.lua' }
