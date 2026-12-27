-- Grants a room for free (used for the "starter apartment" choice on first
-- character creation). Deliberately mirrors the checks in the real
-- "pa-apartment:Server:PurchaseRoom" callback (server/events.lua) but skips
-- Server.Functions.DoesPlayerHaveMoney / PlayerRemoveMoney, since this is a
-- one-time freebie rather than a purchase.
--
-- Each apartment building (Config.Apartments entry) has its own pool of
-- ~30 independent rooms (Config.Rooms) — the same room_id numbering is
-- reused across buildings, but IsRoomSold/SoldRooms is keyed per
-- apartmentId, so e.g. "room 1" can be sold once under Shelly Apart AND
-- once under Richman Apart independently. Because of that, the player only
-- picks a building — we auto-assign them the first free room in it.
--
-- Fired by: starter_apts (client.lua)
-- Replies with: starter_apts:client:starterRoomResult(success, roomId)

local function GetFirstFreeRoomId(apartmentId)
    local ids = {}
    for roomId in pairs(Config.Rooms) do
        ids[#ids + 1] = roomId
    end
    table.sort(ids)

    for _, roomId in ipairs(ids) do
        if not Server.Functions.IsRoomSold(apartmentId, roomId) then
            return roomId
        end
    end

    return nil
end

-- Waits for a real player identity (citizenid/identifier) to be resolvable
-- before we let a starter room go through. This is fired extremely early —
-- right during brand-new character creation — unlike a normal purchase,
-- which only ever happens once a player is fully loaded and playing.
-- If the framework's player object isn't fully ready yet, GetPlayerIdentity
-- can return nil/blank, which would let a DB write happen with a bad owner
-- (or fail outright) — it still looks like it "worked" in the same session
-- because our own in-memory Server.SoldRooms insert doesn't care whether
-- the DB write actually succeeded, but the room vanishes on next restart
-- when Server.SoldRooms gets rebuilt straight from the DB.
local function WaitForValidIdentity(src, maxAttempts)
    maxAttempts = maxAttempts or 10 -- ~5s total at 500ms each
    for attempt = 1, maxAttempts do
        local identity = Server.Functions.GetPlayerIdentity(src)
        local name = Server.Functions.GetPlayerCharacterName(src)
        if identity and identity ~= '' and name and name ~= '' then
            return identity, name
        end
        Wait(500)
    end
    return nil, nil
end

RegisterNetEvent('pa-apartment:Server:GiveStarterRoom', function(apartmentId)
    local src = source
    apartmentId = tonumber(apartmentId)

    if #Server.Functions.GetPlayerRooms(src, apartmentId) >= Config.MaxRoomLimitPerPlayer then
        Server.Functions.SendNotify(src, 'Apartment', 'error', 4000, nil, 'You already own the maximum number of rooms.')
        TriggerClientEvent('starter_apts:client:starterRoomResult', src, false)
        return
    end

    local roomId = GetFirstFreeRoomId(apartmentId)
    if not roomId then
        Server.Functions.SendNotify(src, 'Apartment', 'error', 4000, nil, 'That apartment is completely full right now.')
        TriggerClientEvent('starter_apts:client:starterRoomResult', src, false)
        return
    end

    local owner, customer = WaitForValidIdentity(src)
    if not owner then
        print(('[pa-apartment/starter] GiveStarterRoom: identity never resolved for src=%s, aborting grant (not writing a room we can\'t attribute).'):format(src))
        Server.Functions.SendNotify(src, 'Apartment', 'error', 4000, nil, 'Could not set up your apartment right now — try again from the tablet later.')
        TriggerClientEvent('starter_apts:client:starterRoomResult', src, false)
        return
    end

    -- rentDay = 0, lifeTime = true -> treated exactly like an outright
    -- purchase (never expires), same as the paid path, just without the
    -- DoesPlayerHaveMoney / PlayerRemoveMoney charge.
    Server.Functions.OnNewRoomSold(src, apartmentId, roomId, owner, customer, 0, true)

    Server.Functions.SendNotify(src, 'Apartment', 'success', 4000, nil, 'Your starter apartment key has been added.')
    TriggerClientEvent('starter_apts:client:starterRoomResult', src, true, roomId)
end)
