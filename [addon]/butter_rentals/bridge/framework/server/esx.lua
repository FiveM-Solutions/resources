if not detectCore('es_extended') then
    return
end
local ESX = exports['es_extended']:getSharedObject()

local function formatPlayerData(PlayerData)
    if not PlayerData or not next(PlayerData) then
        return false
    end
     local accounts = {}
    for _, acc in ipairs(PlayerData.accounts) do
        accounts[acc.name] = acc.money
    end
    return {
        source = PlayerData.source,
        license = PlayerData.identifier,
        citizenId = PlayerData.identifier,
        firstName = PlayerData.variables.firstName,
        lastName = PlayerData.variables.lastName,
        name = PlayerData.variables.firstName .. " " .. (PlayerData.variables.lastName or ""),
        phone = "0000000000",
        metadata = PlayerData.metadata,
        licences = PlayerData.metadata.licences,
        bank = accounts["bank"] or 0,
        cash = accounts["money"] or 0,
        jobData = {
            name = PlayerData.job.name,
            label = PlayerData.job.label,
            grade = {
                name = PlayerData.job.grade_name,
                level = PlayerData.job.grade
            },
            isBoss = PlayerData.job.isBoss or false
        }
    }
end

function GetPlayerData(source)
    local player = ESX.GetPlayerFromId(source)
    if not player then
        return false
    end
    return formatPlayerData(player)
end



function RemovePlayerCash(src, totalCash, reason, moneyType)
    local player = ESX.GetPlayerFromId(src)
    if not player then return false end
    if moneyType == 'cash' then moneyType = 'money' end
    local balance = player.getAccount(moneyType).money
    if balance < totalCash then
        return false
    end
    player.removeAccountMoney(moneyType, totalCash)
    return true
end

function AddPlayerCash(src, totalCash, reason, moneyType)
    local player = ESX.GetPlayerFromId(src)
    if not player then return false end
    if moneyType == 'cash' then moneyType = 'money' end
    player.addAccountMoney(moneyType, totalCash)
    return true
end
