function Notify(message, type)
    if Config.Notify == 'qb' then
        return exports['qb-core']:Notify(message, type)
    elseif Config.Notify == 'ox' then
        return lib.notify({ description = message, type = type or 'info' })
    end
end