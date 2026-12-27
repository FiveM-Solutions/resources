Config = {}

Config.DrawText = 1 -- 1 = 3D Text, 2 = GTA 5 Notification, 3 = Modern Draw Text
Config.Debug = false -- Set to false to disable debug prints
Config.OldESX = false -- Set to true if you are using an old version of ESX (1.2 or earlier)
Config.LicenseType = "license" -- Options: "license", "xbl", "discord", "steam", "live", "fivem"
Config.PhotoType = "steam" -- Options: "steam", "discord", "none"
Config.NoImage = "https://avatar.iran.liara.run/public/1"
Config.SqlTimeout = 10000 -- ms. If the SQL driver gives no answer in this time (usually a query error), the call returns nil and logs the query instead of hanging the thread forever.
Config.CallbackTimeout = 15000 -- ms. How long a client waits for a server callback before giving up.
Config.ScreenshotTimeout = 30000 -- ms. If the screenshot upload gives no answer in this time, TakeScreenshot returns nil instead of blocking the caller forever.