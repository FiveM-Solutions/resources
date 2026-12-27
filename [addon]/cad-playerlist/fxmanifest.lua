fx_version 'cerulean'
game 'gta5'
lua54 'yes'
author 'Cadburry'
description 'Playerlist / Scoreboard'
version '2.2'

shared_script '@ox_lib/init.lua'

client_scripts {
	'config/client.lua',
	'bridge/client.lua',
	'module/client.lua',
}

server_scripts {
	'config/server.lua',
	'bridge/server.lua',
	'module/server.lua'
}

ui_page 'web/index.html'

files {
	'web/index.html',
	'web/**/*',
}

escrow_ignore {
	'bridge/*.lua',
    'config/*.lua',
}

dependencies {
	'ox_lib',
    '/onesync',
    '/native:0xA61C8FC6'
}
dependency '/assetpacks'