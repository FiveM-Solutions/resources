Config = {}

-- ============================================================
--  APP REGISTRATION (copied into addCustomApp, see client.lua)
-- ============================================================
Config.Identifier  = 'sd_license_manager'
Config.Name        = 'Licenses'
Config.Description = 'Search citizens and issue or revoke their licenses.'
Config.Developer   = 'Server Staff'
Config.DefaultApp  = true   -- pre-installed for anyone who clears the gate below; irrelevant to
                             -- everyone else, since `requires` hides the icon entirely for them

-- ============================================================
--  WHO CAN OPEN THIS APP
--  Admin/god ACE, OR a job listed below. This is the ONLY gate -
--  it decides both whether the icon is drawn (client.lua's
--  `requires = { check = ... }`) and whether every server
--  callback in server.lua answers a request. See server.lua's
--  hasManagementPermission().
-- ============================================================
Config.ManagementJobs = {
    ['police']  = true,
    ['sheriff'] = true,
    -- add more jobs here if needed
}

-- ============================================================
--  LICENSE CATALOG
--  Keys MUST match sd-phone's own configs/id.lua `Licences`
--  table (or your edited version of it) - that's what makes a
--  license granted here show up as a card in the ID app. Labels
--  here are just for this app's own UI list.
-- ============================================================
Config.Licenses = {
    driver   = { label = 'Driver License' },
    weapon   = { label = 'Weapon License' },
    business = { label = 'Business License' },
    hunting  = { label = 'Hunting License' },
    fishing  = { label = 'Fishing License' },
    pilot    = { label = 'Pilot License' },
}
