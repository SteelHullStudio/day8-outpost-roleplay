name 'orp-identity'
version '0.5.11'
author 'Steel Hull Studio'
description 'Characters: the character screen (create, choose), first and last name, date of birth, appearance; unique names per server'
game_version '3.5'

config 'config.lua'
ui_page 'html/index.html'
files { 'html/index.html', 'html/orp.css', 'html/style.css', 'html/app.js', 'html/fonts/*', 'html/orp-rig.js', 'html/orp-icons.js', 'html/grime.png', 'html/tape.png', 'html/blood.png', 'html/crack.svg' }
dependencies { 'orp-core', 'orp-ui' }
client_scripts { 'client/*.lua' }
server_scripts { 'server/*.lua' }
