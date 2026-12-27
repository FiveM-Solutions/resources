-- Exposes the configured apartments (id + label) so other resources (like
-- airport-start) can build a menu without needing their own copy of
-- shared/config.lua. Read-only, doesn't touch any purchase/room logic.

exports('GetApartmentsList', function()
    local list = {}

    for id, apt in pairs(Config.Apartments) do
        list[#list + 1] = { id = id, label = apt.label }
    end

    table.sort(list, function(a, b) return a.id < b.id end)

    return list
end)

-- Optional helper for callers that want to walk the player straight into
-- their new room instead of leaving them wherever they were.
--
-- IMPORTANT: entering a room and entering the apartment complex are two
-- separate steps in this resource, tracked by two separate client-side
-- variables:
--   - Client.Player.inApartment  <- set by GetIntoApartmentCorridor
--     (normally triggered by walking through the building's front door)
--   - Client.Player.inRoom       <- set by GetIntoApartmentRoom
--     (normally triggered by picking a room off the elevator floor)
-- Calling GetIntoApartmentRoom on its own (skipping the corridor step)
-- leaves Client.Player.inApartment nil, which breaks the stash/exit
-- interactions (both concatenate apartmentId into a string/routing bucket
-- id) and leaves the player missing from Server.Apartments[id].players
-- server-side. So we do both steps here, in the same order a normal
-- player would.
exports('EnterRoom', function(apartmentId, roomId)
    apartmentId = tonumber(apartmentId)
    roomId = tonumber(roomId)

    CreateThread(function()
        local corridorDone = false
        local corridorFailed = false

        Client.Functions.TriggerServerCallback('pa-apartment:Server:GetIntoApartmentCorridor', function(response)
            if response and response.error then
                corridorFailed = true
            end
            corridorDone = true
        end, apartmentId)

        local waited = 0
        while not corridorDone and waited < 5000 do
            Wait(50)
            waited = waited + 50
        end

        if not corridorDone then
            print('[pa-apartment/starter] EnterRoom: GetIntoApartmentCorridor callback never returned, aborting room entry.')
            return
        end

        if corridorFailed then
            print('[pa-apartment/starter] EnterRoom: GetIntoApartmentCorridor reported an error, aborting room entry.')
            return
        end

        Client.Functions.GetIntoApartmentRoom(apartmentId, roomId)
    end)
end)
