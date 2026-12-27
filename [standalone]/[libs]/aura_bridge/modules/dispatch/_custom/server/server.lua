Dispatch = Dispatch or {}

--- If your dispatch resource requires server-side handling (e.g. server events
--- or exports to relay alerts), register the handler here. Most resources only
--- need the client file — leave this file empty or minimal if that's the case.

--- Return the resource name used in the GetResourceState check.
---@return string
Dispatch.GetResourceName = function()
    return 'custom'
end

Bridge.RegisterModule("Dispatch", Dispatch)

return Dispatch
