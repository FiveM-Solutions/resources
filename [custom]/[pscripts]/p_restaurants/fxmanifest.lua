fx_version 'cerulean'
game 'gta5'
author 'pScripts [pscripts-store.com]'
description 'pScripts Restaurants Creator - self-order kiosks, kitchen screens and hands-on cooking'
lua54 'yes'
version '1.0.1'

ui_page 'web/build/index.html'

shared_scripts {
	'@ox_lib/init.lua',
	'@p_bridge/imports.lua',
	'config/main.lua',
	'config/kitchen.lua',
	'config/restaurants.lua',
	'config/progress.lua',
	'config/hygiene.lua',
	'config/devmode.lua',
	'config/audio.lua',
	'config/manager.lua',
	'config/delivery.lua',
	'config/npc.lua',
	'config/staff.lua',
	'config/creator.lua',
	'modules/kitchen/shared.lua',
	'modules/dev/lab.lua',
	-- stations of their own: modules/kitchen/stations/<type>/shared.lua (optional), client.lua, server.lua
	'modules/kitchen/stations/press/shared.lua',
	'modules/kitchen/stations/kebab/shared.lua'
}

client_scripts {
	'modules/core/client.lua',
	'modules/dev/client.lua',
	'modules/screens/client.lua',
	'modules/labels/client.lua',
	'modules/orders/client.lua',
	'modules/carry/client.lua',
	'modules/seats/client.lua',
	'modules/register/client.lua',
	'modules/drivethru/client.lua',
	'modules/kitchen/fx.lua',
	'modules/kitchen/liquid.lua',
	'modules/kitchen/anim.lua',
	'modules/kitchen/gauge.lua',
	'modules/kitchen/wear.lua',
	'modules/kitchen/client.lua',
	'modules/kitchen/oil.lua',
	'modules/kitchen/stations/griddle/client.lua',
	'modules/kitchen/stations/hotdog/client.lua',
	'modules/kitchen/stations/press/client.lua',
	'modules/kitchen/stations/taco/client.lua',
	'modules/kitchen/stations/kebab/client.lua',
	'modules/kitchen/stations/donut/client.lua',
	'modules/kitchen/stations/blender/client.lua',
	'modules/kitchen/stations/sundae/client.lua',
	'modules/consume/client.lua',
	'modules/pager/client.lua',
	'modules/audio/client.lua',
	'modules/progress/client.lua',
	'modules/hygiene/client.lua',
	'modules/hygiene/wipe.lua',
	'modules/manager/client.lua',
	'modules/supplies/client.lua',
	'modules/menuboards/client.lua',
	'modules/ratings/client.lua',
	'modules/delivery/client.lua',
	'modules/npc/client.lua',
	'modules/npccars/client.lua',
	'modules/staff/client.lua',
	'modules/staff/tablet_client.lua',
	'modules/creator/client.lua'
}

server_scripts {
	'@oxmysql/lib/MySQL.lua',
	'config/consume.lua', -- server-only: framework calls
	'config/logs.lua', -- server-only: webhook links
	'modules/core/server.lua',
	'modules/logs/server.lua',
	'modules/dev/server.lua',
	'modules/deals/server.lua',
	'modules/orders/server.lua',
	'modules/register/server.lua',
	'modules/drivethru/server.lua',
	'modules/kitchen/freshness.lua',
	'modules/kitchen/server.lua',
	'modules/kitchen/stations/griddle/server.lua',
	'modules/kitchen/stations/hotdog/server.lua',
	'modules/kitchen/stations/press/server.lua',
	'modules/kitchen/stations/taco/server.lua',
	'modules/kitchen/stations/kebab/server.lua',
	'modules/kitchen/stations/donut/server.lua',
	'modules/kitchen/stations/blender/server.lua',
	'modules/kitchen/stations/sundae/server.lua',
	'modules/consume/server.lua',
	'modules/pager/server.lua',
	'modules/audio/server.lua',
	'modules/progress/server.lua',
	'modules/hygiene/server.lua',
	'modules/supplies/server.lua',
	'modules/manager/server.lua',
	'modules/ratings/server.lua',
	'modules/delivery/server.lua',
	'modules/npc/server.lua',
	'modules/npccars/server.lua',
	'modules/staff/server.lua',
	'modules/staff/tablet.lua',
	'modules/reports/server.lua',
	'modules/creator/server.lua'
}

files {
	'locales/*.json',
	'maps/*.lua',
	'dui/img/*',
	'web/build/index.html',
	'web/build/**/*',
	'stream/*.ytyp'
}

escrow_ignore {
	'config/*.lua',
	'maps/*.lua',
	'stream/*'
}

dependencies {
	'ox_lib',
	'oxmysql',
	'p_bridge'
}

data_file 'DLC_ITYP_REQUEST' 'stream/p_kiosk_props.ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/p_restaurants_props.ytyp'

dependency '/assetpacks'