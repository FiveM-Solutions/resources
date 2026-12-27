



fx_version 'cerulean'
game 'gta5'
lua54 'yes'

author 'ButterChilly'
description 'A vehicle rental resource for your FiveM server'
version '1.0.2'

shared_scripts {
    '@ox_lib/init.lua',
    'shared/config.lua',
}

client_scripts {
    'modules/utils/client.lua',
    'bridge/**/client/*.lua',
    'modules/main/client.lua',
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'modules/utils/server.lua',
    'bridge/**/server/*.lua',
    'modules/main/server.lua',
}

ui_page 'web/index.html'
files {
    'web/index.html',
    'web/**/*',
}

dependencies {
    'ox_lib'
}

escrow_ignore {
    'bridge/**/**/*',
    'shared/**/*',
}
dependency '/assetpacks'



