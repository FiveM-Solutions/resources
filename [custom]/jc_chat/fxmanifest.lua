fx_version 'bodacious'
game 'gta5'
Autor 'Jota Dev'

Descripcion '[JOTA DEV] Chat System | https://store.jotadev.site/'

lua54 'yes'

version '2.0.01'

dependencies {
  'oxmysql'
}

ui_page 'Nui/index.html'

files {
  'Nui/**/*.*'
}

shared_scripts {
  'Config/Setting.lua',
  'Locales/*.lua'
}

client_scripts {
  'Client/*.lua'
}

server_scripts {
  '@oxmysql/lib/MySQL.lua',
  'Config/SettingS.lua',
  'Server/SLogs.lua',
  'Server/SAdmin.lua',
  'Server/SMain.lua'
}

escrow_ignore {
  'Config/*.lua',
  'Locales/*.lua'
}
dependency '/assetpacks'