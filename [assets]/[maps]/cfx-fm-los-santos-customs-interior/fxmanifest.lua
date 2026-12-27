fx_version 'bodacious'
game 'gta5'
lua54      'yes'

author 'FM'
description 'Los Santos Customs - Interior'
version '1.2'

this_is_a_map 'yes'


data_file 'TIMECYCLEMOD_FILE' 'fm_timecycle_list_lscinterior.xml'
data_file 'AUDIO_GAMEDATA' 'audio/lscustom_int_game.dat'

files {
    'fm_timecycle_list_lscinterior.xml',
    'audio/lscustom_int_game.dat151.rel',
}

client_scripts {
    'client.lua',
}
dependency '/assetpacks'