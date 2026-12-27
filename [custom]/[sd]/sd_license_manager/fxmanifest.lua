fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'sd_license_manager'
author 'Server Staff'
version '1.0.0'
description 'sd-phone custom app: staff license manager (give/revoke citizen licenses)'

shared_scripts {
    '@ox_lib/init.lua',
    'config.lua',
}

client_scripts {
    'client.lua',
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server.lua',
}

files {
    'ui/**/*',
}

-- ui_page does two jobs: client.lua reads it (GetResourceMetadata) to build the ui field for
-- addCustomApp, and FiveM also renders it as this resource's own fullscreen NUI layer. The page
-- keeps <body> visibility hidden so that layer never paints over the game; the phone reveals the
-- body when it loads the page inside the app iframe.
ui_page 'ui/index.html'

dependencies {
    'ox_lib',
    'oxmysql',
    'qb-core',
    'sd-phone',
}
