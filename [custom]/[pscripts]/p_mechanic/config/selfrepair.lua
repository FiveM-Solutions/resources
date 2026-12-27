Config.SelfRepair = {
    enabled = true,

    -- true = kits only work while there are fewer mechanics on duty than
    -- `minMechanics` (players fix themselves when the workshop is empty);
    -- false = kits always work
    onlyWhenNoMechanics = true,
    minMechanics = 1,

    -- usable items in any inventory supported by p_bridge (create them in your inventory's items, see INSTALL/ITEMS).
    -- engine/body = health restored (1000 = full); the item is consumed on use
    kits = {
        repair_kit = { label = locale('selfrepair_kit_repair_kit'), engine = 400, body = 0, duration = 15000 },
        advanced_repair_kit = { label = locale('selfrepair_kit_advanced_repair_kit'), engine = 1000, body = 1000, duration = 25000 }
    }
}
