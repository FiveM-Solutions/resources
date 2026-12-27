---@diagnostic disable: duplicate-set-field
local resourceName = "custom"
if GetResourceState(resourceName) == 'missing' then return end

ProgressBar = ProgressBar or {}

--- Display a progress bar and return the result via callback.
---@param options table
---@param cb function|nil
---@param isQBInput boolean|nil
---@return boolean
function ProgressBar.Open(options, cb, isQBInput)
    if cb then cb(false) end
    return false
end

--- Resource name of the progress bar handler being bridged.
---@return string
ProgressBar.GetResourceName = function()
    return resourceName
end

Bridge.RegisterModule("ProgressBar", ProgressBar)

return ProgressBar
