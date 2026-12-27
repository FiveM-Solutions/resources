Config = {}

Config.Debug = false -- Prints extra debug information in the server console

Config.Framework = 'auto' -- 'auto' (automatic detection) | 'esx' | 'qb'

Config.Locale = 'en' -- Language of the chat and the admin panel: 'en' | 'es' | 'de' | 'fr' | 'it' | 'pt' | 'ru' | 'zh' (players can write in any language)

Config.AdminCommand = 'a' -- Staff chat command (only admins can read and write in it). Set '' to disable it

Config.AdminPanelCommand = 'chatadmin' -- Opens the admin panel to create and edit chat commands (admins only: Config.Groups or ace 'jc_chat.admin')

Config.MessageFitContent = true -- true: each message box is as wide as its text | false: every message uses the full chat width

Config.MessageLimit = { -- Maximum length of a message
  enabled = true, -- Limit the number of characters players can type
  maxLength = 100 -- Maximum characters per message
}

Config.TypingIndicator = { -- Dots shown above a player's head while they type (uses some client resources)
  enabled = true, -- Show the typing indicator
  showDistance = 2.0 -- Distance in metres at which other players see it
}

Config.DefaultPositions = { -- Default chat position, in % of the screen (players can move it in the chat settings)
  input = { x = 0.8, y = 28 }, -- Input bar
  messages = { x = 0.8, y = 1.5 } -- Messages window
}

Config.FadeTimeout = 8000 -- Time in ms that messages stay visible after the chat closes (players can change it in the chat settings)

Config.DefaultMessageColor = { 255, 255, 175 } -- RGB colour used when a message has no colour of its own
