fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'kael_radio'
author 'Kael Radio'
version '3.0.0'
description 'Kael Radio - tactical handheld radio for FiveM'

ui_page 'html/index.html'

shared_scripts {
    '@ox_lib/init.lua',
    'config.lua',
    'shared/utils.lua',
    'shared/framework.lua',
    'bridge/qbox.lua',
    'bridge/qbcore.lua',
    'bridge/esx.lua',
    'bridge/standalone.lua',
}

client_scripts {
    'client/voice.lua',
    'client/nui.lua',
    'client/prop.lua',
    'client/radio.lua',
    'client/main.lua',
}

server_scripts {
    'server/radio.lua',
    'server/battery.lua',
    'server/callbacks.lua',
    'server/main.lua',
}

files {
    'html/index.html',
    'html/css/*.css',
    'html/js/*.js',
    'html/js/screens/*.js',
    'html/assets/*',
    'locales/*.json',
}

dependencies {
    '/onesync',
    'ox_lib',
}

escrow_ignore {
    'config.lua',
    'locales/*.json',
    'bridge/*.lua',
    'client/radio.lua',
    'client/prop.lua',
    'server/radio.lua',
}

dependency '/assetpacks'