Config.EngineSwap = {
    enabled = true,

    -- Engine swaps are sold in the vehicle tuning menu (performance > engine swap) and
    -- installed as a job round the workshop with its hoist (modules/minigames/games/swapjob.lua;
    -- the spots are in the map file, engineSwap = { hoist, stand, pallet }).

    -- Each engine: `audio` is an AUDIO GAME OBJECT name passed to
    -- ForceUseAudioGameObject. Two kinds of values work:
    --
    --  1. Any base-game vehicle model name ('dominator', 'banshee', ...) - the
    --     car will sound like that vehicle. Used as safe defaults below.
    --
    --  2. REAL-LIFE ENGINE SOUNDS: install custom engine sound packs (streamed
    --     .awc + audioconfig .dat files) as their own resource and use the pack's
    --     audio name here. The default list below uses the audio names from the
    --     LENT-EngineSwap sound packs (github.com/Lanzaned-Enterprises/LENT-EngineSwap):
    --     copy its `sfx/` + `audioconfig/` into a streamed resource (or run that
    --     resource for its audio) and ensure it in server.cfg. Make sure you have
    --     the rights to stream whatever packs you use.
    --     An invalid/missing audio name simply keeps the vehicle's current sound.
    -- `pops` picks the rhythm of the ECU pops & bangs flames for the swapped engine
    -- (Config.Ecu.popRhythm): 'i4' | 'vtec' | 'i6' | 'rotary' | 'flat6' | 'v6' | 'v8' | 'big' | 'none'
    engines = {
        { id = 'i4_vtec', label = 'Inline 4 VTEC (F20C)', audio = 'f20c', pops = 'vtec', power = 1.02, price = 20000 },
        { id = 'i4_turbo', label = 'Inline 4 Turbo (4G63T)', audio = 'n4g63t', pops = 'i4', power = 1.08, price = 30000 },
        { id = 'boxer', label = 'Boxer 4 (EJ20)', audio = 'subaruej20', pops = 'i4', power = 1.08, price = 30000 },
        { id = 'i5_audi', label = 'Inline 5 20V (Audi 7A)', audio = 'audi7a', pops = 'i6', power = 1.06, price = 28000 },
        { id = 'i5_quattro', label = 'Inline 5 Turbo (Ur-quattro)', audio = 'audiwx', pops = 'i6', power = 1.1, price = 38000 },
        { id = 'i5_tfsi', label = 'Inline 5 TFSI (RS3)', audio = 'audiea855', pops = 'i6', power = 1.14, price = 50000 },
        { id = 'rotary', label = 'Twin-Rotor Turbo (13B)', audio = 'rotary7', pops = 'rotary', power = 1.1, price = 40000 },
        { id = 'i6_rb', label = 'Inline 6 TT (RB26)', audio = 'r34sound', pops = 'i6', power = 1.15, price = 55000 },
        { id = 'i6_2jz', label = 'Inline 6 TT (2JZ-GTE)', audio = 'aq2jzgterace', pops = 'i6', power = 1.18, price = 60000 },
        { id = 'v6_eco', label = 'V6 Twin Turbo', audio = 'ecoboostv6', pops = 'v6', power = 1.12, price = 45000 },
        { id = 'flat6', label = 'Flat 6 (GT3 RS)', audio = 'gt3rstun', pops = 'flat6', power = 1.18, price = 70000 },
        { id = 'v8_ls', label = 'V8 (LS7)', audio = 'aqls7raceswap', pops = 'v8', power = 1.2, price = 70000 },
        { id = 'v8_hemi', label = 'V8 Hemi Hellcat', audio = 'dodgehemihellcat', pops = 'v8', power = 1.22, price = 80000 },
        { id = 'v8_amg', label = 'V8 (C63 AMG)', audio = 'mbnzc63eng', pops = 'v8', power = 1.2, price = 75000 },
        { id = 'v10_viper', label = 'V10 (Viper)', audio = 'ta028viper', pops = 'big', power = 1.26, price = 95000 },
        { id = 'v10_lambo', label = 'V10 (Huracan)', audio = 'lambov10', pops = 'big', power = 1.28, price = 100000 },
        { id = 'v12_lambo', label = 'V12 (Murcielago)', audio = 'lgcy04murciv12', pops = 'big', power = 1.32, price = 120000 },
        { id = 'v12_zonda', label = 'V12 (Zonda)', audio = 'm297zonda', pops = 'big', power = 1.34, price = 130000 },
        { id = 'v12_svj', label = 'V12 (Aventador SVJ)', audio = 'lamavgineng', pops = 'big', power = 1.36, price = 145000 },
        { id = 'w16', label = 'W16 Quad Turbo', audio = 'bgw16', pops = 'big', power = 1.38, price = 160000 },
        { id = 'electric', label = locale('engineswap_electric'), audio = 'voltic', pops = 'none', power = 1.15, price = 80000 }
    },
    stockPrice = 2500 -- putting the original engine back in
}
