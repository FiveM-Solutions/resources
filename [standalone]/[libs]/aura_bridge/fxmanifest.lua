

---@diagnostic disable: undefined-global
fx_version 'cerulean'
game 'gta5'
lua54 'yes'
author 'Aura Development'
name 'aura_bridge'

version '0.1.31'

shared_scripts {
    '@ox_lib/init.lua',
    'lib/utility/shared/ids.lua',
    'lib/utility/shared/tables.lua',
    'lib/utility/shared/prints.lua',
    'lib/utility/shared/math.lua',
    'lib/utility/shared/la.lua',
    'lib/callback/shared/callback.lua',
    'lib/entities/shared/behaviors.lua',
    'modules/clothing/**/shared.lua',
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'config/sv_cfg.lua',
    'lib/logs/server/logs.lua',
    'lib/versioncheck/server/versioncheck.lua',
    'lib/markers/server/server.lua',
    'lib/particles/server/particles.lua',
    'lib/shells/server/shells.lua',
    'lib/entities/server/server_entity.lua',
    'lib/bootstrap.lua',
    'bootstrap.lua',
    'lib/entities/shared/behaviors/*.lua',
    'modules/framework/**/server.lua',
    'modules/inventory/**/server.lua',
    'modules/phone/**/server.lua',
    'modules/banking/**/server.lua',
    'modules/dispatch/**/server.lua',
    'modules/clothing/**/server.lua',
    'modules/skills/**/server.lua',
}

client_scripts {
    'lib/points/client/points.lua',
    'lib/utility/client/utility.lua',
    'lib/scaleform/client/scaleform.lua',
    'lib/raycast/client/raycast.lua',
    'lib/anim/client/client.lua',
    'lib/cutscenes/client/cutscene.lua',
    'lib/particles/client/particles.lua',
    'lib/markers/client/markers.lua',
    'lib/entities/client/client_entity_actions.lua',
    'lib/entities/client/client_entity_actions_ext.lua',
    'lib/entities/client/client_entity.lua',
    'lib/vehicles/client.lua',
    'lib/placers/client/object_Placer.lua',
    'lib/placers/client/placeable_object.lua',
    'lib/shells/client/config.lua',
    'lib/shells/client/shells.lua',
    'lib/bootstrap.lua',
    'bootstrap.lua',
    'lib/entities/shared/behaviors/*.lua',
    'modules/framework/**/client.lua',
    'modules/inventory/**/client.lua',
    'modules/phone/**/client.lua',
    'modules/weather/**/client.lua',
    'modules/vehicleKey/**/client.lua',
    'modules/fuel/**/client.lua',
    'modules/target/**/client.lua',
    'modules/dispatch/**/client.lua',
    'modules/progressbar/**/client.lua',
    'modules/clothing/**/client.lua',
    'modules/input/**/client.lua',
    'modules/menu/**/client.lua',
    'modules/textui/**/client.lua',
    'modules/notify/**/client.lua',
    'modules/skills/**/client.lua',
    'modules/zones/**/client.lua',
}

files {
    'lib/**/**/*.lua',
    'lib/**/**/**/*.lua',
    'modules/**',
    'config/*.lua',
    'lib/bootstrap.lua',
}

escrow_ignore {
    'config/sv_cfg.lua',
    'modules/**/_custom/**',
}

dependencies {
    '/server:7290',
    '/onesync',
    'ox_lib',
}

dependency '/assetpacks'

