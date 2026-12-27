while not Config do Citizen.Wait(1) end

Config.SetupCheck = {
    ---@field Enabled: boolean [print a short setup report (items, dependencies, database tables, config coordinates) to the server console on resource start]
    Enabled = true,

    ---@field Delay: number [ms after resource start before the check runs, so the modules have created their database tables]
    Delay = 8000,
}
