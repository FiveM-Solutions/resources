
function Clothing.GetSkinData(identifier)
    if Config.Appearance.enabled then
        return exports['cad-characters']:GetAppearanceSkin(identifier) or {}
    end

    if GetResourceState('bl_appearance') == 'started' then
        local result = MySQL.query.await("SELECT * FROM `appearance` WHERE `id` = ?", { identifier })
        if result and result[1] then
            return {
                skin = json.decode(result[1].skin),
                clothes = json.decode(result[1].clothes),
                tattoos = json.decode(result[1].tattoos)
            }
        end
        return {}
    end

    if GetResourceState('crm-appearance') == 'started' then
        local result = MySQL.query.await("SELECT * FROM `playerskins` WHERE `citizenid` = ? AND active = 1", { identifier })
        if result and result[1] and result[1].skin then
            return json.decode(result[1].skin)
        end
        return {}
    end

    if GetResourceState('esx_skin') == 'started' or GetResourceState('skinchanger') == 'started' then
        local result = MySQL.query.await('SELECT skin FROM users WHERE identifier = ?', { identifier })
        if result and result[1] and result[1].skin then
            return json.decode(result[1].skin)
        end
        return {}
    end

    if GetResourceState('dx_clothing') == 'started' then
        local skinData = {
            skin = false,
            tattoos = false
        }

        local result = MySQL.query.await("SELECT * FROM `playerskins` WHERE `citizenid` = ? AND active = 1", { identifier })
        if result and result[1] and result[1].skin then
            skinData.skin = json.decode(result[1].skin)
        end

        skinData.tattoos = exports['dx_clothing']:getTattoosByIdentifier(identifier)
        return skinData
    end

    if GetResourceState('illenium-appearance') == 'started' then
        local skinData = {}
        local result = MySQL.query.await('SELECT * FROM playerskins WHERE citizenid = ? AND active = ?', { identifier, 1 })
        if result and result[1] then
            skinData = json.decode(result[1].skin)
            skinData.model = result[1].model
        end
        return skinData
    end

    if GetResourceState('karma_clothing') == 'started' then
        local result = MySQL.query.await("SELECT * FROM `playerskins` WHERE `citizenid` = ? AND active = 1", { identifier })
        if result and result[1] then
            local skin = {
                newSkin = json.decode(result[1].skin),
                newHead = {}
            }

            local headData = MySQL.single.await("SELECT * FROM karma_head_clothing WHERE citizenid = ? LIMIT 1", { identifier })
            if headData then
                skin.newHead = {
                    headblend = json.decode(headData.head_blend),
                    features = json.decode(headData.head_features),
                    overlays = json.decode(headData.head_overlays),
                    eyeColor = headData.eye_color,
                    fade = headData.fade,
                    tattoos = json.decode(headData.tattoos)
                }
            end

            return skin
        end
        return {}
    end

    if GetResourceState('kartik-clothing') == 'started' then
        local skinData = exports['kartik-clothing']:getPlayerAppearance(identifier)
        if skinData and next(skinData) then
            return skinData
        end
        local result = MySQL.query.await("SELECT `skin` FROM `kc_player_skins` WHERE `citizenid` = ? AND `active` = 1", { identifier })
        if result and result[1] and result[1].skin then
            return json.decode(result[1].skin)
        end
        return {}
    end

    if GetResourceState('onex-creation') == 'started' then
        local skinData = {}
        local result = MySQL.query.await('SELECT * FROM playerskins WHERE citizenid = ? AND active = ?', { identifier, 1 })
        if result and result[1] then
            skinData = json.decode(result[1].skin)
            skinData.model = result[1].model
        end
        return skinData
    end

    if GetResourceState('qb-clothing') == 'started' then
        local skinData = {}
        local result = MySQL.query.await('SELECT * FROM playerskins WHERE citizenid = ? AND active = ?', { identifier, 1 })
        if result and result[1] then
            skinData = json.decode(result[1].skin)
            skinData.model = tonumber(result[1].model)
        end
        return skinData
    end

    if GetResourceState('rcore_clothing') == 'started' then
        local rcoreSkin = exports["rcore_clothing"]:getSkinByIdentifier(identifier)
        if rcoreSkin then
            return {
                skin = rcoreSkin.skin,
                model = rcoreSkin.ped_model
            }
        end
        return {}
    end

    if GetResourceState('tgiann-clothing') == 'started' then
        local result = MySQL.query.await("SELECT * FROM tgiann_skin WHERE citizenid = ?", { identifier })
        if result and result[1] then
            return {
                skin = json.decode(result[1].skin),
                model = tonumber(result[1].model)
            }
        end
        return {}
    end
end