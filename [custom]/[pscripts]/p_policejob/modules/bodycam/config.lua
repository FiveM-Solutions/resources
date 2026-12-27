while not Config do Citizen.Wait(1) end

Config.Bodycam = {
    ---@field Enabled: boolean [master toggle for the bodycam feature]
    Enabled = true,

    ---@field jobRestricted: boolean [if true players can only view bodycams from their own job]
    jobRestricted = true,

    ---@field requireItem: boolean [the bodycam only runs while its owner has the body_cam item - it turns off when the item is dropped, given away or confiscated. Set false if another script (radial menu etc.) turns bodycams on without the item]
    requireItem = true,

    ---@field Recording: table [footage recording settings (requires the `screencapture` resource)]
    Recording = {
        ---@field Enabled: boolean [allow the watcher to record footage]
        Enabled = true,
        ---@field Key: number [control id the watcher presses to start/stop recording (default 47 = G)]
        Key = 47,
        ---@field MaxWidth: number [max recording width in pixels]
        MaxWidth = 1280,
        ---@field MaxHeight: number [max recording height in pixels]
        MaxHeight = 720,
    },

    ---@field Clips: table [bodycam clips: shots fired, a taser shot or cuffing someone while the own bodycam is on saves a "clip" = a few screenshots over the incident + metadata (incident, time, officer, location, involved player). Screenshots use screenshot-basic / screencapture through the photo upload of config/server.lua (camera module) - without them only the metadata is saved. Clips are browsed in the clip library (bodycam points / Command) and attached to cases on the evidence case board]
    Clips = {
        ---@field Enabled: boolean [save clips on incidents]
        Enabled = true,
        ---@field Incidents: table [which incidents save a clip; manual = the officer saves one with SaveCommand / its key. Only by key: turn the other three off]
        Incidents = { shooting = true, taser = true, cuffing = true, manual = true },
        ---@field SaveCommand: string|false [command that saves a clip by hand while the own bodycam is on; players can bind it in Settings > Key Bindings]
        SaveCommand = 'saveclip',
        ---@field SaveKey: string [default key of SaveCommand, e.g. 'F9' ('' = no key, the player binds one)]
        SaveKey = '',
        ---@field TaserWeapons: table [weapons whose shots count as "taser" instead of "shots fired"]
        TaserWeapons = { 'WEAPON_STUNGUN', 'WEAPON_STUNGUN_MP' },
        ---@field Frames: number [screenshots taken per clip (0 = metadata only). Clip length = (Frames - 1) * FrameInterval, e.g. 11 frames every 3000 ms = 30 seconds]
        Frames = 3,
        ---@field FrameInterval: number [ms between two screenshots of a clip]
        FrameInterval = 3000,
        ---@field Cooldown: number [seconds after a saved clip before the next incident saves another one]
        Cooldown = 20,
        ---@field RetentionHours: number [clips that are not attached to a case are deleted after this many hours (checked on resource start, 0 = keep forever)]
        RetentionHours = 72,
        ---@field Command: string|false [chat command that opens the clip library (false = only from the bodycam points)]
        Command = 'clips',
    },

    ---@field AutoOn: table [turn the own bodycam on by itself (needs the body_cam item when requireItem is on)]
    AutoOn = {
        ---@field weaponDrawn: boolean [when the officer draws a weapon (melee and unarmed do not count)]
        weaponDrawn = true,
        ---@field clockIn: boolean [when the officer goes on duty]
        clockIn = true,
    },

    ---@field Multi: table [watch up to four feeds from the list: the view cycles through them, arrow keys switch by hand. GTA renders one camera at a time, so four feeds share the screen by turns, not side by side]
    Multi = {
        ---@field Enabled: boolean
        Enabled = true,
        ---@field Max: number [feeds in one session]
        Max = 4,
        ---@field CycleSeconds: number [seconds per feed before the next one (0 = only by hand)]
        CycleSeconds = 8,
    },

    ---@field onStartWatching: function [CLIENT - called when this player starts watching a bodycam]
    onStartWatching = function()
    end,

    ---@field onStopWatching: function [CLIENT - called when this player stops watching a bodycam]
    onStopWatching = function()
    end,

    ---@field onStartWatching_Server: function [SERVER - called when a player starts watching a bodycam - (playerId: number)]
    onStartWatching_Server = function(playerId)
    end,

    ---@field onStopWatching_Server: function [SERVER - called when a player stops watching a bodycam - (playerId: number)]
    onStopWatching_Server = function(playerId)
    end
}
