name 'orp-billing'
version '0.1.1'
author 'Steel Hull Studio'
description 'Billing: EMS, mechanics and taxi drivers on duty send invoices; players pay them from the bank into the job account'
game_version '3.5'

config 'config.lua'
dependencies { 'orp-core' }
server_scripts { 'server/*.lua' }
