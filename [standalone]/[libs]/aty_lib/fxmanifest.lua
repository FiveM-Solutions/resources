



fx_version 'cerulean'
game 'gta5'
author 'atiysu'
description 'Library for aty scripts'
lua54 'yes'
version '1.2.9'
discord 'https://discord.gg/dvPMYsRFNx'

client_scripts {
    'client/bridge.lua',
    'client/modules.lua',
    'client/checker.lua',
}

server_scripts {
    'server/version.lua',
    'server/bridge.lua',
    'server/checker.lua',
    'server/modules.lua',
    'server/open.lua',
    'server/upload.js',
    'serverconfig.lua',
}

shared_scripts {
    'shared.lua',
    'config.lua',
}

ui_page 'ui/index.html'

files {
    'ui/index.html',
    'ui/screenshot.js'
}

-- escrow_ignore is appended at package time from upload-config.json; keeping a
-- second copy here would put a duplicate block in the shipped manifest.


escrow_ignore {
  'shared.lua',
  'config.lua',
  'serverconfig.lua',
  'server/open.lua',
  'server/bridge.lua'
}

dependency '/assetpacks'



