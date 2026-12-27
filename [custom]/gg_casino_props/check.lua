local CASINO = "gg_casino"
local WARN_EVERY = 60000
local DISCORD = "https://discord.gg/SdGaVsdYuT"

local NEEDS = {
    {
        name = "oxmysql",
        how = "Download oxmysql from https://github.com/overextended/oxmysql/releases, put it in your resources and add \"ensure oxmysql\" at the top of server.cfg.",
    },
    {
        name = "gg_lib",
        how = "Download gg_lib 1.1.1 or newer from https://github.com/GGStudioCFX/gg_lib/releases, put the gg_lib folder in your resources and add \"ensure gg_lib\" above \"ensure gg_casino\" in server.cfg.",
    },
}

local function missing()
    local out = {}

    for _, need in ipairs(NEEDS) do
        if GetResourceState(need.name) == "missing" then out[#out + 1] = need end
    end

    return out
end

local function warn(gone)
    local names = {}

    for _, need in ipairs(gone) do names[#names + 1] = need.name end

    print("^3==========================================^0")
    print(("^1[%s] The casino can't start: %s %s not installed.^0"):format(CASINO, table.concat(names, " and "), #names > 1 and "are" or "is"))

    for _, need in ipairs(gone) do print(("^3[%s] %s^0"):format(CASINO, need.how)) end

    print(("^3[%s] Then restart the server. Until then the casino is off.^0"):format(CASINO))
    print(("^3[%s] GG Studio Discord: %s^0"):format(CASINO, DISCORD))
    print("^3==========================================^0")
end

CreateThread(function()
    while GetResourceState(CASINO) ~= "missing" do
        local gone = missing()

        if #gone == 0 then return end

        warn(gone)
        Wait(WARN_EVERY)
    end
end)
