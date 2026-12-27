fx_version 'cerulean'
game 'gta5'
author 'pScripts [pscripts-store.com]'
description 'Police Job v3'
lua54 'yes'
version '3.5.1'

ui_page 'web/build/index.html'
-- FiveM for GTA V Enhanced blocks NUI callbacks called from another resource's frame by default.
-- The case board runs as a page inside p_mdt's frame and calls this resource's callbacks, so
-- keep them open (every callback is still checked on the server). Legacy ignores this line.
nui_callback_strict_mode 'false'

dependencies {
	'p_bridge', -- https://github.com/PiotreeQ/p_bridge
	'ox_lib' -- https://github.com/overextended/ox_lib
}
-- Optional: 'object_gizmo' (https://github.com/DemiAutomatic/object_gizmo) for
-- placementMode = 'gizmo'; without it every placement falls back to raycast.

client_scripts {
	'editable/client.lua',
	'modules/**/client.lua',
	'modules/prison/client_mugshot.lua',
	'modules/prison/client_management.lua',
	'modules/prison/client_shops.lua',
	'modules/prison/client_npcs.lua',
	'modules/prison/client_worldgames.lua',
	'modules/prison/client_worldgames_jobs.lua',
	'modules/prison/client_yard.lua',
	'modules/prison/client_yard_plates.lua',
	'modules/prison/client_yard_garden.lua',
	'modules/prison/client_yard_carwash.lua',
	'modules/evidences/client_games.lua',
	'modules/evidences/client_lab.lua',
	'modules/evidences/client_cases.lua',
	'modules/evidences/client_recon.lua',
	'modules/evidences/client_audit.lua',
	'modules/prison/client_jobs.lua',
	'modules/prison/client_officer_tasks.lua',
	'modules/prison/client_community.lua',
	'modules/prison/client_cell_stash.lua',
	'modules/departments/client_armoury.lua',
	'modules/bodycam/client_clips.lua',
	'modules/bossmenu/client_certs.lua',
}

server_scripts {
	'@oxmysql/lib/MySQL.lua',
	'config/server.lua',
	'modules/utils/server_cache.lua', -- PlayerCache: must load before editable + modules
	'modules/utils/server_police.lua', -- Police.guard / rateLimit / log / emit (uses PlayerCache)
	'editable/server.lua',
	'modules/**/server.lua',
	'modules/departments/server_armoury.lua',
	'modules/bodycam/server_clips.lua',
	'modules/bossmenu/server_certs.lua',
	'modules/bossmenu/server_audit.lua',
	'modules/evidences/server_lab.lua',
	'modules/evidences/server_vehicle.lua',
	'modules/evidences/server_exports.lua',
	'modules/evidences/server_forensics.lua',
	'modules/evidences/server_cases.lua',
	'modules/evidences/server_recon.lua',
	'modules/evidences/server_audit.lua',
	'modules/interactions/server_confiscate.lua',
	'modules/radio/server_channels.lua',
	'modules/prison/server_jobs.lua',
	'modules/prison/server_lockers.lua',
	'modules/prison/server_exports.lua',
	'modules/prison/server_commands.lua',
	'modules/prison/server_shops.lua',
}

escrow_ignore {
	'config/server.lua',
	'editable/client.lua',
	'editable/server.lua',
	'modules/handsup/client.lua',
	'modules/garage/server.lua',
	'config/shared.lua',
	'modules/**/config.lua',
	'modules/vehicleshop/server.lua',
	'modules/vests/client.lua',
	'maps/departments/*.lua',
	'maps/prisons/*.lua',
}

files {
	'web/handradar.html',
	'web/dui/*.html',
	'web/dui/*.png',
	'web/build/index.html',
	'web/build/**/*',
	'web/build/sounds/*.ogg',
	'web/build/assets/*.webp',
	'web/build/assets/*.png',
  	'locales/*.json',
	'maps/departments/*.lua',
	'maps/prisons/*.lua',
	'trunks.json',
	'stream/meta/*.meta',
	'stream/meta2/*.meta',
}

shared_scripts {
	'@ox_lib/init.lua',
	'@p_bridge/imports.lua',
	'config/shared.lua',
	'modules/utils/shared.lua',
	'modules/utils/maps.lua', -- department / prison maps, Config.Jobs and Config.DepartmentData
	'modules/**/config.lua'
}

-- prison job station props (modules/prison/client_worldgames.lua)
-- prison yard jobs: plate press, garden plot, fleet wash (prop_pj_sponge.ytyp is listed with the kitchen ones)
data_file 'DLC_ITYP_REQUEST' 'stream/prop_pj_press_frame.ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/prop_pj_press_ram.ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/prop_pj_press_needle.ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/prop_pj_plate_stamped.ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/prop_pj_plate_painted.ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/prop_pj_ink_roller.ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/prop_pj_garden_bed.ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/prop_pj_furrow.ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/prop_pj_weed_a.ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/prop_pj_weed_b.ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/prop_pj_weed_bucket.ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/prop_pj_wheel_brush.ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/prop_pj_wash_towel.ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/prop_pj_plate_shear.ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/prop_pj_plate_shear_arm.ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/prop_pj_plate_strip.ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/prop_pj_plate_cut.ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/prop_pj_plate_deburred.ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/prop_pj_plate_file.ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/prop_pj_seedling.ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/prop_pj_garden_leaves.ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/prop_pj_trowel.ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/prop_pj_watering_can.ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/prop_pj_hose_nozzle.ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/prop_pj_suds.ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/prop_pj_binbag_empty.ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/prop_pj_binbag_full.ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/prop_pj_binbag_tied.ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/prop_pj_cutting_board.ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/prop_pj_detergent_jug.ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/prop_pj_dumpster.ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/prop_pj_fold_table.ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/prop_pj_work_table.ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/prop_pj_kitchen_counter.ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/prop_pj_knife.ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/prop_pj_ladle.ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/prop_pj_laundry_basket.ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/prop_pj_laundry_bundle.ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/prop_pj_pot.ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/prop_pj_shirt_flat.ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/prop_pj_shirt_fold1.ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/prop_pj_shirt_fold2.ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/prop_pj_shirt_folded.ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/prop_pj_soup_surface.ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/prop_pj_stove.ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/prop_pj_stove_knob.ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/prop_pj_trash_bottle.ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/prop_pj_trash_box.ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/prop_pj_trash_can.ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/prop_pj_trash_cup.ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/prop_pj_trash_foodbag.ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/prop_pj_trash_paper.ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/prop_pj_trash_pile.ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/prop_pj_veg_carrot.ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/prop_pj_veg_carrot_chopped.ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/prop_pj_veg_onion.ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/prop_pj_veg_onion_chopped.ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/prop_pj_veg_pepper.ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/prop_pj_veg_pepper_chopped.ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/prop_pj_veg_potato.ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/prop_pj_veg_potato_chopped.ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/prop_pj_veg_tomato.ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/prop_pj_veg_tomato_chopped.ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/prop_pj_veg_tray.ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/prop_pj_washer_body.ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/prop_pj_washer_dial.ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/prop_pj_washer_door.ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/prop_pj_washer_drum.ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/prop_pj_washer_lid.ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/prop_pj_food_tray.ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/prop_pj_food_tray_dirty.ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/prop_pj_prep_bowl.ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/prop_pj_dish_rack.ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/prop_pj_sponge.ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/prop_pj_bread_roll.ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/prop_pj_frying_pan.ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/prop_pj_rag.ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/prop_pj_wash_tub.ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/prop_pj_spatula.ytyp'
-- evidence system props; the ytyp also lists ev_bottle, ev_fp_card_blank, ev_scale_ruler and
-- ev_uvlamp, which nothing spawns and whose .ydr are not shipped
data_file 'DLC_ITYP_REQUEST' 'stream/pj_ev_props.ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/prop_trackingband_01.ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/e_ducktape.ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/e_ch.ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/prop_pj_wheel_clamp.ytyp'
data_file "DLC_ITYP_REQUEST" 'stream/cuffs_main.ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/rambar.ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/prop_pj_breathalyzer.ytyp' -- breathalyzer device (modules/breathalyzer)
data_file 'DLC_ITYP_REQUEST' 'stream/prop_pj_fpscanner.ytyp' -- handheld fingerprint scanner (DUI txd prop_pj_fpscanner / tex pj_fps_screen)

data_file 'WEAPON_METADATA_FILE' 'stream/meta/weaponarchetypes.meta'
data_file 'WEAPON_ANIMATIONS_FILE' 'stream/meta/weaponanimations.meta'
data_file 'PED_PERSONALITY_FILE' 'stream/meta/pedpersonality.meta'
data_file 'WEAPONINFO_FILE' 'stream/meta/weapons.meta'

data_file 'WEAPON_METADATA_FILE' 'stream/meta2/weaponarchetypes.meta'
data_file 'WEAPON_ANIMATIONS_FILE' 'stream/meta2/weaponanimations.meta'
data_file 'PED_PERSONALITY_FILE' 'stream/meta2/pedpersonality.meta'
data_file 'WEAPONINFO_FILE' 'stream/meta2/weapons.meta'
data_file 'LOADOUTSFILE' 'stream/meta2/loadouts.meta'
data_file 'CONTENT_UNLOCKING_META_FILE' 'stream/meta2/contentunlocks.meta'
dependency '/assetpacks'