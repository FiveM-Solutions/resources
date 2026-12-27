if not detectCore('qbx_core') then return end

local function formatPlayerData(PlayerData)
    if not PlayerData or not next(PlayerData) then return false end
    local money = PlayerData.money or {}
    return {
        source = PlayerData.source,
        citizenId = PlayerData.citizenid,
        license = PlayerData.license,
        firstName = PlayerData.charinfo.firstname,
        lastName =  PlayerData.charinfo.lastname,
        name = PlayerData.charinfo.firstname .. " " .. PlayerData.charinfo.lastname,
        phone = PlayerData.charinfo.phone,
        licences = PlayerData.metadata.licences,
        bank = money.bank or 0,
        cash = money.cash or 0,
        jobData = {
            name = PlayerData.job.name,
            label = PlayerData.job.label,
            grade = {
                name = PlayerData.job.grade.name,
                level = PlayerData.job.grade.level
            },
            isBoss = PlayerData.job.isboss
        },
        gangData = {
            name = PlayerData.gang.name,
            label = PlayerData.gang.label,
            grade = {
                name = PlayerData.gang.grade.name,
                level = PlayerData.gang.grade.level
            },
            isBoss = PlayerData.gang.isboss,
        }
    }
end


function GetPlayerData(source)
    local player = exports.qbx_core:GetPlayer(source)
    if not player then return false end
    return formatPlayerData(player.PlayerData)
end

function RemovePlayerCash(src, totalCash, reason, moneyType)
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return false end
    local balance = player.Functions.GetMoney(moneyType)
    if balance < totalCash then
        return false
    end
    player.Functions.RemoveMoney(moneyType, totalCash, reason)
    return true
end

function AddPlayerCash(src, totalCash, reason, moneyType)
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return false end
    player.Functions.AddMoney(moneyType, totalCash, reason)
    return true
end


