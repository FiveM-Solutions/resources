---@diagnostic disable: duplicate-set-field
Banking = Banking or {}

--- Return the display name of your banking system (used for logging/identification).
---@return string
Banking.GetManagmentName = function()
    return 'custom'
end

--- Return the actual resource name that will be checked via GetResourceState.
---@return string
Banking.GetResourceName = function()
    return 'custom'
end

--- Fetch the current balance for the given society/bank account.
---@param account string
---@return number
Banking.GetAccountMoney = function(account)
    -- Hook into your resource's export to retrieve the balance.
    -- Make sure to return a number (default 0 if not found).
    return 0
end

--- Deposit funds into the specified account.
---@param account string
---@param amount number
---@param reason string
---@return boolean
Banking.AddAccountMoney = function(account, amount, reason)
    -- Call your resource's add-money export here.
    -- Return true on success, false on failure.
    return false
end

--- Withdraw funds from the specified account.
---@param account string
---@param amount number
---@param reason string
---@return boolean
Banking.RemoveAccountMoney = function(account, amount, reason)
    -- Call your resource's remove-money export here.
    -- Return true on success, false on failure.
    return false
end

Bridge.RegisterModule("Banking", Banking)

return Banking
