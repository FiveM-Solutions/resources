---@diagnostic disable: duplicate-set-field
Dispatch = Dispatch or {}

--- Fire an alert through your dispatch resource.
--- The data table arrives with these keys (all optional except message):
---   message, code, icon, coords, jobs, priority, time, blipData, vehicle, plate
---@param data table
Dispatch.SendAlert = function(data)
    -- Build the payload your dispatch resource expects and send it.
    -- This can be an export call, a server event, or a client event
    -- depending on how your resource is designed.
end

--- Return the resource name used in the GetResourceState check.
---@return string
Dispatch.GetResourceName = function()
    return 'custom'
end

Bridge.RegisterModule("Dispatch", Dispatch)

return Dispatch
