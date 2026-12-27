Config = {}

Config.Identifier = "roadside"  -- the app's id on the phone
Config.DefaultApp = true        -- true: on every phone (can't be removed), false: players install it from the App Store
Config.Developer = "pScripts"
Config.Lang = "en"              -- the app's name, store text and notifications; inside, the app follows the phone's language

-- the job resource the app works with (its roadside calls and customer tabs)
Config.JobResource = "p_mechanic"

-- phone notifications for what happens to a call, a bill or a booking
Config.Notifications = {
    enabled = true,
    app = nil,      -- nil: shown as the Roadside app; or the identifier of another app to post them under
    save = true,    -- true: kept in the phone's notification list, false: only shown when they come in
}
