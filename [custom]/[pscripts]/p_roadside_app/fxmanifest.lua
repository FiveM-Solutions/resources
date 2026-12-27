fx_version "cerulean"
game "gta5"
lua54 "yes"

title "Roadside - LB Phone app"
description "Roadside assistance app for LB Phone: call a mechanic, answer calls, sign estimates, pay bills and book visits (p_mechanic)"
author "pScripts"
version "1.0.0"

dependencies {
    "ox_lib",
}

escrow_ignore {
    "config.lua",
    "shared/locale.lua",
    "locale/*.lua"
}

shared_scripts {
    "@ox_lib/init.lua",
    "config.lua",
    "shared/locale.lua",
    "locale/*.lua",
}

client_script "client/**.lua"
server_script "server/**.lua"

files {
    "ui/dist/**/*",
}

-- ui_page "http://localhost:3000/" -- live preview while developing (npm run dev in ui/)
ui_page "ui/dist/index.html"

dependency '/assetpacks'