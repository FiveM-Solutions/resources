

fx_version 'cerulean'
game 'gta5'
lua54 'yes'
use_fxv2_oal 'yes'

author "Aura Development"
description 'Allows players to zoom in with their camera'
version '0.1.11'

server_scripts {
    'server/versioncheck.lua',
    'server/main.lua',
}

client_scripts {
    'client/main.lua',
}

shared_scripts {
    '@ox_lib/init.lua',
    'shared/config.lua',
}

dependencies { 'ox_lib', 'aura_bridge' }

files {
    'modules/**/*.lua',
}

escrow_ignore {
    'client/main.lua',
    'server/main.lua',
    'shared/config.lua',
    'modules/**/*.lua',
}

dependency '/assetpacks'

