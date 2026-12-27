Config = Config or {}

-- Which identifier to use for avatars and text
Config.UseIdentifier = 'discord'

Config.SteamAPIKey = 'YOUR_API_KEY' -- Needed only when using 'steam'
Config.DiscordBotToken = 'YOUR_BOT_TOKEN' -- Needed only when using 'discord'

Config.PingDisplay = false -- Show player ping
Config.MaxPlayers = GetConvarInt('sv_maxclients', 48) -- Server slots

-- Text formats:
-- 'identifier'      = discord:123456789
-- 'name_identifier' = PlayerName (discord:123456789)
-- 'name_ping'       = PlayerName (45)
-- 'name'            = PlayerName
-- 'id'              = 1
-- 'character_name'  = Character name from your framework
-- 'citizenid'       = Character id from your framework
Config.TextFormat = 'character_name' -- Text in the list

Config.TextOverHeadFormat = 'id' -- Text above heads

-- Jobs shown in the Jobs tab (key must match the job name in your framework)
Config.Jobs = {
    -- job_name = { label = 'Name', icon = 'fontawesome icon', image = 'url (optional)', color = 'hex (optional)' }
    police = { label = 'Police', icon = 'shield-halved', image = 'https://ru.gtalogo.com/img/4705.webp', color = '#3b82f6' },
    ambulance = { label = 'EMS', icon = 'user-doctor', image = 'https://images.vexels.com/media/users/3/208755/isolated/preview/38b7c15fe7bad7d35ec385d84026f105-emergency-medical-services-badge.png', color = '#ef4444' },
    mechanic = { label = 'Mechanic', icon = 'wrench', image = 'https://static.wikigta.org/nl/images/8/8e/Los_Santos_Customs_logo.png', color = '#FF8044EF' },
    realestate = { label = 'Real Estate', icon = 'house', image = 'https://static.wikia.nocookie.net/degta/images/b/b8/Dynasty8.png/revision/latest/scale-to-width/360?cb=20150427191745', color = '#63ff44ef' },
    cardealer = { label = 'Car Dealer', icon = 'car', image = 'https://legacyrp.company/blips/pdm.png', color = '#ef446cff' },
}