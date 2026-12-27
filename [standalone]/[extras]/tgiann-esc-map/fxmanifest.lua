fx_version "cerulean"
game "gta5"
lua54 "yes"
version '1.2.0'

dependencies {
	"ox_lib",
	"tgiann-core",
	"tgiann-esc-map-assets",
}

ui_page "ui/build/index.html"

files {
	"ui/build/**.*",
	"MINIMAP_LOADER.gfx",
	"data/postals.json",
}

escrow_ignore {
	"configs/*.lua",
	"languages/*.lua",
	"shared/type.lua",
}

shared_scripts {
	"@ox_lib/init.lua",
	"configs/config.lua",
	"configs/configMap.lua",
	"configs/configLegend.lua",
	"configs/configPostals.lua",
	"languages/*.lua",
	"shared/*.lua",
}

client_scripts {
	"client/**/*.lua"
}

server_scripts {
	"server/*.lua",
}

dependency '/assetpacks'