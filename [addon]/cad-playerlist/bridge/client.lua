---@class RGB
---@field r integer
---@field g integer
---@field b integer

---@class OverHeadTextData
---@field coords vector3
---@field font_size number
---@field font_style integer
---@field color RGB
---@field text string|number

-- Controls blocked while the list is open (edit as you like)
local BLOCKED_CONTROLS = { 1, 2, 24, 25, 37, 38, 45, 46, 140, 141, 142, 143, 245, 257, 263, 264, 322 }

---Runs every frame while the list is open
function ControlsDisabled()
    DisablePlayerFiring(PlayerPedId(), true)
    HudWeaponWheelIgnoreSelection()
    for i = 1, #BLOCKED_CONTROLS do
        DisableControlAction(0, BLOCKED_CONTROLS[i], true)
    end
end

---Shows a chat message after a player is copied
---@param message string
---@param data table
function SendMessage(message, data)
    if Config.DisableMessages then return end
    print('Player: ' .. json.encode(data, { indent = true }))
    TriggerEvent('chat:addMessage', {
        templateId = 'default',
        multiline = true,
        args = { 'Player List', message }
    })
end

---Draws text in the world
---@param data OverHeadTextData
function OverHeadText(data)
    local onScreen, screenX, screenY = World3dToScreen2d(data.coords.x, data.coords.y, data.coords.z)
    if not onScreen then return end

    -- Keep text size steady with distance and zoom
    local distance = #(data.coords - GetGameplayCamCoords())
    local fov = (1 / GetGameplayCamFov()) * 75
    local scale = (1 / distance) * 4 * fov * data.font_size

    SetTextScale(0.0, scale)
    SetTextFont(data.font_style)
    SetTextProportional(true)
    SetTextColour(data.color.r, data.color.g, data.color.b, 255)
    SetTextOutline()
    SetTextEntry('STRING')
    SetTextCentre(true)
    AddTextComponentString(tostring(data.text))
    DrawText(screenX, screenY)
end