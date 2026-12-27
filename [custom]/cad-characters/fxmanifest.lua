fx_version 'cerulean'
game 'gta5'
lua54 'yes'

author 'Cadburry & Guardian & Snappy'
description 'Identity, Character and Spawn'
version '0.9.9'

shared_scripts {
	'@ox_lib/init.lua',
	'config/shared.lua',
	'config/ui.lua',
	'config/spawn.lua',
	'config/appearance.lua',
	'config/tattoos.lua',
	-- '@qb-apartments/config.lua',
	-- '@ps-housing/shared/config.lua',
}

client_scripts {
	'config/client.lua',
	'config/scenes.lua',
	'bridge/**/client.lua',
	'modules/**/client.lua',
}

server_script {
	'@oxmysql/lib/MySQL.lua',
	'config/server.lua',
	'bridge/**/server.lua',
	'modules/**/server.lua',
}

ui_page 'web/index.html'

loadscreen 'web/loading.html'
loadscreen_cursor 'yes'
loadscreen_manual_shutdown 'yes'

files {
	'web/index.html',
	'web/loading.html',
	'config/loading.js',
	'web/assets/**/*',
	'web/*.wav',
	'web/music/**/*',
	'locales/*.json',
	'preview/**/*',
}

escrow_ignore {
	'stream/*',
	'bridge/**/*',
	'config/*',
}

dependencies {
	'/onesync',
	'oxmysql',
	'ox_lib',
}

dependency '/assetpacks'