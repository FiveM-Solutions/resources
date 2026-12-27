Config = Config or {}

-- Key to open the list (key list: https://docs.fivem.net/docs/game-references/input-mapper-parameter-ids/keyboard/)
Config.Keybind = {
    key = 'U',
    description = 'Toggle Playerlist',
    toggle = true
}

-- Show text (like player id) above heads while the list is open
Config.ShowHeadText = true

Config.HeadText = {
    font_size = 0.5,
    font_style = 2,
    normal_color = { r = 255, g = 255, b = 255 }, -- Color when not talking
    speaking_color = { r = 31, g = 169, b = 255 }, -- Color when talking
}

-- Play an emote while the list is open
Config.AnimationEnabled = true
Config.AnimDict = "misscarsteal4@aliens"
Config.AnimEmote = "rehearsal_base_idle_director"

-- Block shooting, attacking and camera while the list is open (see bridge/client.lua)
Config.DisableControls = true

-- Hide the chat message shown after copying a player
Config.DisableMessages = false