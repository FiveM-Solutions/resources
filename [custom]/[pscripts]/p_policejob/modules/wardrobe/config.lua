while not Config do Citizen.Wait(1) end

Config.Wardrobe = {
    ---@field Enabled: boolean [master toggle for the police wardrobe feature]
    Enabled = true,

    ---@field ManageGrade: number [minimum job grade required to create/manage shared outfits]
    ManageGrade = 3,

    ---@field RestoreClothesOffDuty: boolean [automatically restore the player's private (saved) clothes when they go off duty while wearing duty clothing from the wardrobe]
    RestoreClothesOffDuty = true,

    -- Quick change from the action menu: within `radius` metres of a wardrobe point the officer picks one of the
    -- outfits their grade may wear (or their own clothes) without opening the wardrobe. The last one used is on top.
    QuickChange = { enabled = true, radius = 60.0 },
}
