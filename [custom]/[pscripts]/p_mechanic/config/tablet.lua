Config.Tablet = {
    itemName = 'mechanic_tablet', -- inventory item that opens the tablet
    connectionRadius = 6.0,
    orderDeliveryTime = 300,
    -- an order placed within this many seconds of the previous one (same workshop, job and
    -- delivery type) joins that delivery: one courier for all of them. 0 = every order alone
    orderMergeWindow = 120,
    historyLimit = 50,
    maxOrderPerItem = 20,
    maxTransfer = 1000000,
    maxInvoiceAmount = 250000,
    -- how the customer of an invoice is chosen:
    --  'nearby' -> pick from the players standing around ("#12 John Smith"), the invoice goes
    --              straight to that player
    --  'name'   -> type the first and last name
    --  'both'   -> pick from the list or type a name
    invoiceCustomer = 'nearby',
    invoiceRange = 8.0, -- metres for the 'nearby' list

    -- hiring: the person must stand next to the boss and accept the offer on their own screen
    hireRange = 5.0,          -- metres between the boss and the person hired
    hireOfferTimeout = 30,    -- seconds they have to answer
    hireOfferCooldown = 60,   -- seconds before the same boss can ask the same person again after a no

    -- dyno runs above these never get saved (anti-cheat for the leaderboard); raise them if your
    -- server has add-on cars that really measure more
    dynoLimits = { power = 3000, topSpeed = 600, accel = 1.0 },

    -- multijob support: called when someone is fired, so your multijob script can drop the job
    -- from its own list too. targetId is nil when the player is offline. Example:
    -- onFire = function(targetId, identifier, jobName)
    --     exports['my_multijob']:RemoveJob(identifier, jobName)
    -- end,
    onFire = nil,

    -- workshop storage is a real stash (any inventory supported by p_bridge); stock and
    -- work-order parts are read from and consumed out of it (items must exist in your inventory)
    stashSlots = 60,
    stashWeight = 500000,

    -- how 'deliver to workshop' orders arrive:
    --  'npc'      -> a courier walks the crate to the storage, then stock lands
    --  'teleport' -> stock appears in the storage instantly with a notification
    deliveryMode = 'npc',
    npcArriveDelay = 25000, -- ms between the courier appearing and the stock landing

    -- players around see the real tablet screen on the prop in the holder's hands
    mirror = {
        enabled = true,
        distance = 8.0,          -- how close you must be to see someone's screen
        maxScreens = 4,          -- at most this many live screens at once (the nearest ones)
        resolution = { 1032, 624 }, -- DUI size, same aspect as the tablet screen
        -- part of the prop's face covered by the display (the rest is bezel)
        screenWidth = 0.9,
        screenHeight = 0.86,
        -- how far the picture sits from the prop's outer face in metres: negative lays it into
        -- the bezel onto the glass, positive lifts it off. Raise it a little (-0.002) if the
        -- picture flickers or disappears at an angle, lower it if it still floats
        surfaceOffset = -0.004,
        flip = false             -- set true if the picture shows upside down on your tablet prop
    }
}
