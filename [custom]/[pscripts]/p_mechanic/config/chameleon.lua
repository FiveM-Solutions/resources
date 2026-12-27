-- Chameleon paints. On game build 2612+ the base game declares ids 161-222
-- (anodized pearls, flips, pearls/prismatics/holo); ids 223+ come from the
-- gen9 carcols pack (carcols_gen9.meta / carmodcols_gen9.meta) whose display
-- names are registered in modules/tuning/client_names.lua.
-- Fully removable: the vehicle's previous colors are saved server-side when a
-- chameleon goes on and the 'Remove chameleon' option restores them.
-- If your carcols pack adds more colors (e.g. the Fubuki-jo Specials set),
-- append them here with the ids matching your meta.
-- `hex`: the paint's main colour, roughly (the game has no RGB for these): the
-- paint job fades the car towards it while the base coat goes on, then the real
-- chameleon shows.
Config.Chameleon = {
    enabled = true,
    price = 25000,      -- applying any chameleon paint
    removePrice = 2500, -- removing it (restores the saved colors)
    firstId = 161,      -- lowest color id that counts as a chameleon (b2612+)
    paints = {
        -- anodized pearls (base game, b2612+)
        { id = 161, label = locale('chameleon_161'), hex = '#8e1b1f' },
        { id = 162, label = locale('chameleon_162'), hex = '#5b1428' },
        { id = 163, label = locale('chameleon_163'), hex = '#4b2470' },
        { id = 164, label = locale('chameleon_164'), hex = '#1f3f8f' },
        { id = 165, label = locale('chameleon_165'), hex = '#1e6b3a' },
        { id = 166, label = locale('chameleon_166'), hex = '#7fb526' },
        { id = 167, label = locale('chameleon_167'), hex = '#a2552c' },
        { id = 168, label = locale('chameleon_168'), hex = '#8a6233' },
        { id = 169, label = locale('chameleon_169'), hex = '#c9b48a' },
        { id = 170, label = locale('chameleon_170'), hex = '#c9a033' },
        -- flips
        { id = 171, label = locale('chameleon_171'), hex = '#1f7a6a' },
        { id = 172, label = locale('chameleon_172'), hex = '#5a5a2a' },
        { id = 173, label = locale('chameleon_173'), hex = '#4f5a2a' },
        { id = 174, label = locale('chameleon_174'), hex = '#1f8a6e' },
        { id = 175, label = locale('chameleon_175'), hex = '#3f5a5a' },
        { id = 176, label = locale('chameleon_176'), hex = '#2a5a7a' },
        { id = 177, label = locale('chameleon_177'), hex = '#3a7a7a' },
        { id = 178, label = locale('chameleon_178'), hex = '#2f6f8f' },
        { id = 179, label = locale('chameleon_179'), hex = '#2f7fb0' },
        { id = 180, label = locale('chameleon_180'), hex = '#5a4fb0' },
        { id = 181, label = locale('chameleon_181'), hex = '#1f5f8f' },
        { id = 182, label = locale('chameleon_182'), hex = '#6a2050' },
        { id = 183, label = locale('chameleon_183'), hex = '#4a3a6a' },
        { id = 184, label = locale('chameleon_184'), hex = '#8a2f7a' },
        { id = 185, label = locale('chameleon_185'), hex = '#b0407a' },
        { id = 186, label = locale('chameleon_186'), hex = '#5a1a2a' },
        { id = 187, label = locale('chameleon_187'), hex = '#8a3fa0' },
        { id = 188, label = locale('chameleon_188'), hex = '#8a4a4a' },
        { id = 189, label = locale('chameleon_189'), hex = '#b0405a' },
        { id = 190, label = locale('chameleon_190'), hex = '#c0301f' },
        { id = 191, label = locale('chameleon_191'), hex = '#b0602a' },
        { id = 192, label = locale('chameleon_192'), hex = '#c0702a' },
        { id = 193, label = locale('chameleon_193'), hex = '#d8d0e8' },
        { id = 194, label = locale('chameleon_194'), hex = '#b02a2a' },
        { id = 195, label = locale('chameleon_195'), hex = '#2a3fb0' },
        -- pearls / prismatics / holographics
        { id = 196, label = locale('chameleon_196'), hex = '#143a24' },
        { id = 197, label = locale('chameleon_197'), hex = '#123f44' },
        { id = 198, label = locale('chameleon_198'), hex = '#13234f' },
        { id = 199, label = locale('chameleon_199'), hex = '#2a1640' },
        { id = 200, label = locale('chameleon_200'), hex = '#2a2f3a' },
        { id = 201, label = locale('chameleon_201'), hex = '#8fd0a0' },
        { id = 202, label = locale('chameleon_202'), hex = '#90b8e0' },
        { id = 203, label = locale('chameleon_203'), hex = '#b8a0d8' },
        { id = 204, label = locale('chameleon_204'), hex = '#e8b0c8' },
        { id = 205, label = locale('chameleon_205'), hex = '#ece8df' },
        { id = 206, label = locale('chameleon_206'), hex = '#f08cb4' },
        { id = 207, label = locale('chameleon_207'), hex = '#f4e48a' },
        { id = 208, label = locale('chameleon_208'), hex = '#a8e0a0' },
        { id = 209, label = locale('chameleon_209'), hex = '#9cc8f0' },
        { id = 210, label = locale('chameleon_210'), hex = '#efe2c2' },
        { id = 211, label = locale('chameleon_211'), hex = '#eef0f4' },
        { id = 212, label = locale('chameleon_212'), hex = '#4a4c52' },
        { id = 213, label = locale('chameleon_213'), hex = '#2f5fd0' },
        { id = 214, label = locale('chameleon_214'), hex = '#7a3fd0' },
        { id = 215, label = locale('chameleon_215'), hex = '#f03c96' },
        { id = 216, label = locale('chameleon_216'), hex = '#d02a2a' },
        { id = 217, label = locale('chameleon_217'), hex = '#2fb04a' },
        { id = 218, label = locale('chameleon_218'), hex = '#141518' },
        { id = 219, label = locale('chameleon_219'), hex = '#303848' },
        { id = 220, label = locale('chameleon_220'), hex = '#b06ad0' },
        { id = 221, label = locale('chameleon_221'), hex = '#1a1a20' },
        { id = 222, label = locale('chameleon_222'), hex = '#e8eaf0' },
        -- gen9 custom pack (carcols_gen9.meta, names via client_names.lua)
        { id = 223, label = locale('chameleon_223'), hex = '#808080' },
        { id = 224, label = locale('chameleon_224'), hex = '#3a3f5a' },
        { id = 225, label = locale('chameleon_225'), hex = '#8a2f2f' },
        { id = 226, label = locale('chameleon_226'), hex = '#3fb04a' },
        { id = 227, label = locale('chameleon_227'), hex = '#e85aa8' },
        { id = 228, label = locale('chameleon_228'), hex = '#6a2fb0' },
        { id = 229, label = locale('chameleon_229'), hex = '#a07a3a' },
        { id = 230, label = locale('chameleon_230'), hex = '#c03f7a' },
        { id = 231, label = locale('chameleon_231'), hex = '#f29ac8' },
        { id = 232, label = locale('chameleon_232'), hex = '#c05aa0' },
        { id = 233, label = locale('chameleon_233'), hex = '#e0703a' },
        { id = 234, label = locale('chameleon_234'), hex = '#6a4aa0' },
        { id = 235, label = locale('chameleon_235'), hex = '#2f8f3f' },
        { id = 236, label = locale('chameleon_236'), hex = '#7a3fb0' },
        { id = 237, label = locale('chameleon_237'), hex = '#b02a2a' },
        { id = 238, label = locale('chameleon_238'), hex = '#d0602a' },
        { id = 239, label = locale('chameleon_239'), hex = '#2f5fd0' },
        { id = 240, label = locale('chameleon_240'), hex = '#3fd0e0' },
        { id = 241, label = locale('chameleon_241'), hex = '#3f9f5a' },
        { id = 242, label = locale('chameleon_242'), hex = '#e8e8f0' }
    }
}
