fx_version 'cerulean'
game 'gta5'

author 'Lux Scripts | discord.gg/luxscripts | luxscripts.tebex.io'
description 'Created by Lux Sripts | Ox_Inventory Redesign'
version '1.0.1'

escrow_ignore {
  'shared/*.lua',
}

dependencies {
    'ox_lib',
    'ox_inventory',
}

shared_scripts {
    '@ox_lib/init.lua',
    'shared/config.lua',
}

client_scripts {
    'client/preview.lua',
    'client/clothing.lua',
    'client/main.lua',
}

server_scripts {
    'server/main.lua',
}

lua54 'yes'
dependency '/assetpacks'