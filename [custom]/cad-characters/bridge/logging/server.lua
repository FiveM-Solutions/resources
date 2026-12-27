---Function to send logs
---@param source number source of the player
---@param action string can be Player Dropped or Player Joined
---@param data any player data to send
function Logging.SendLog(source, action, data)
    if Config.Logging and Config.Logging.api ~= '' then
        local title = ('[%d] - %s - Identifier: %s - %s'):format(source, GetPlayerName(source), data.playerData.identifier, action)
        local headers = { ['Content-Type'] = 'application/json' }
        local _data = json.encode({
            username = "Characters",
            embeds = {
                {
                    title = title,
                    color = 10650848,
                    author = {
                        name = "cad-characters",
                    },
                    description = "\n** Player Identifiers :** "..json.encode(data.playerIds).." \n **Character Name : ** "..data.playerData.firstName.." "..data.playerData.lastName.." ",
                    footer = {
                        text = os.date('%c'),
                    },
                }
            }
        })
        PerformHttpRequest(Config.Logging.api, function() end, 'POST', _data, headers)
    end

    if GetResourceState('ox_lib') == 'started' then
        lib.logger(source, action, data)
    end
end