while not Config do Citizen.Wait(1) end

-- Developer test tools. In game: /pdev opens a menu with every test action, grouped by feature;
-- /pdev <action> [args] runs one directly; /pdev help prints the full list to the F8 console.
-- Made for one tester alone: police job, NPC suspects and cars, items, teleports to every point.
-- Everything is checked on the server: only the groups / ace below can use it.
-- Off by default. To use /pdev add `setr p_policejob_dev 1` to server.cfg (setr, not set:
-- clients read it too) and restart; leave it out on a live server.
Config.DevMode = {
    -- on only when server.cfg has `setr p_policejob_dev 1`; nobody can open /pdev without it
    enabled = GetConvarInt('p_policejob_dev', 0) == 1,
    command = 'pdev',

    -- who may use the tools: framework groups (p_bridge checkPermissions: ESX getGroup(),
    -- QB/Qbox permissions, ox/ND groups)...
    groups = { admin = true, superadmin = true, god = true },
    -- ...or anyone with this ace (server.cfg: add_ace group.admin p_policejob.dev allow)
    ace = 'p_policejob.dev',

    -- /pdev gear: one of each (skipped when you already have one). Names are the ones in
    -- INSTALL/ITEMS; 'radio' is your radio resource's item, drop it if you have none
    gear = {
        'handcuffs', 'cuffs_key', 'cable_ties', 'headbag', 'mouthtape', 'body_cam', 'radio', 'gps',
        'police_drone', 'camera', 'breathalyzer', 'drug_test_kit', 'fingerprint_scanner', 'megaphone',
        'nightvision', 'thermalvision', 'rappel_kit', 'police_shield', 'battering_ram', 'tracking_band',
        'tracking_vehicle', 'wheel_clamp', 'roadcone', 'barrier', 'consign', 'spikestrip',
        'police_diving_suit', 'evidence_kit', 'swab_kit', 'fingerprint_kit', 'evidence_reconstructor',
    },

    -- models the NPC tools spawn
    suspectModel = 'a_m_y_downtown_01',
    npcCarModel = 'sultan',
    policeCarModel = 'police',
}
