while not Config do Citizen.Wait(1) end

Config.Bolo = {
    ---@field Enabled: boolean [master toggle: the BOLO board screens at every `bolo` point of the department maps + the "Add to BOLO" / "Manage BOLOs" targets]
    Enabled = true,

    ---@field Screen: table [resolution of the board (a DUI drawn on the `screen` corners of each `bolo` point) - keep it 16:9]
    Screen = { width = 1280, height = 720 },

    ---@field DrawDistance: number [players closer than this (metres) to a board see it; the DUI browser only exists while a player is this close]
    DrawDistance = 25.0,

    ---@field Refresh: number [time (ms) between two data refreshes of a board while somebody is near it]
    Refresh = 8000,

    ---@field ScreenOffset: number [metres the picture floats in front of the wall / TV glass]
    ScreenOffset = 0.01,

    ---@field Label: string [department name in the board header; a map point can override it with `label`]
    Label = 'Mission Row PD',

    ---@field Sources: table [what the board lists besides the BOLOs posted at the board: warrants = p_mdt warrants when p_mdt is started, else the warrants issued on the evidence case board; mdt = the active BOLOs created in p_mdt (people and vehicles); watchlist = the CCTV facial recognition watchlist (modules/cctv)]
    Sources = { warrants = true, mdt = true, watchlist = true },

    ---@field Danger: table [threat level shown for entries that have none of their own - 'low' | 'armed' | 'extreme']
    Danger = { warrant = 'armed', mdt = 'low', watchlist = 'low' },

    ---@field Expiry: table [hours a posted BOLO stays on the board (choices in the form); a BOLO tied to a case can also stay until the case is closed]
    Expiry = { 6, 24, 72 },

    ---@field MaxActive: number [max BOLOs posted at the same time (warrants and the watchlist do not count)]
    MaxActive = 30,

    -- The poster is warned this many minutes before their BOLO runs out (and can extend it from the board's
    -- "Manage" list by ExtendHours). /boloseen lets any officer on duty mark a BOLO as seen where they stand:
    -- it updates "last seen" on the board and pings the location to every officer.
    WarnMinutes = 30,
    ExtendHours = 24,
    SeenCommand = 'boloseen',
}
