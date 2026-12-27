---@diagnostic disable: duplicate-set-field
local resourceName = "custom"
if GetResourceState(resourceName) == 'missing' then return end

Notify = Notify or {}

--- Resource name of the notification handler being bridged.
---@return string
Notify.GetResourceName = function()
    return resourceName
end

--- Send a simple message notification.
---@param message string
---@param _type string|nil
---@param time number|nil
---@return nil
Notify.SendNotify = function(message, _type, time)
end

--- Send a titled notification.
---@param title string
---@param message string
---@param _type string|nil
---@param time number|nil
---@param props table|nil
---@return nil
Notify.SendNotification = function(title, message, _type, time, props)
end

Bridge.RegisterModule("Notify", Notify)

return Notify
