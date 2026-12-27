





fx_version "cerulean"
lua54 "yes"
game "gta5"
name "PA-apartment"
author "PA Store"
version "1.2.4"
description "Fivem, apartment script"

shared_scripts {
	"@ox_lib/init.lua",
	"shared/**/*"
}

client_scripts {
	"client/utils.lua",
	"client/functions.lua",
	"client/events.lua",
	"client/nui.lua",
	"client/threads.lua",
	"client/starter.lua",
	"modules/bridge/**/client.lua",
}

server_scripts {
	"@oxmysql/lib/MySQL.lua",
	"server/utils.lua",
	"server/functions.lua",
	"server/events.lua",
	"server/commands.lua",
	"server/starter.lua",
	"modules/bridge/**/server.lua",
}

ui_page "ui/build/index.html"

files {
	"locales/**/*",
	"ui/build/index.html",
	"ui/build/**/*",
}

dependencies {
	"pa_lib"
}

escrow_ignore {
	"client/**/*",
	"locales/**/*",
	"server/**/*",
	"shared/**/*",
	"modules/**/*"
}

dependency '/assetpacks'





