-- Roadside assistance calls and the "your car is ready" message to the customer.
Config.Dispatch = {
    enabled = true,

    -- ===== roadside assistance ===============================================
    -- Anyone can call a mechanic: the command below, the client export
    -- exports.p_mechanic:callMechanic(message), the client event
    -- TriggerEvent('p_mechanic:callMechanic', message) (phones) or the server export
    -- exports.p_mechanic:callMechanic(playerId, message). Mechanics answer in the tablet's
    -- Assistance app ('assistance.respond' permission).
    calls = {
        enabled = true,
        command = 'mechanic',          -- /mechanic [message]; false = no command
        cancelCommand = 'mechaniccancel', -- the caller takes back their own call; false = none
        cooldown = 60,                 -- seconds a player waits between two calls
        maxOpenPerCaller = 1,          -- calls one player can have open at the same time
        expireMinutes = 15,            -- a call nobody accepted disappears after this
        acceptedExpireMinutes = 45,    -- an accepted call that is never closed disappears after this
        maxMessage = 120,              -- characters of the caller's message
        vehicleRange = 6.0,            -- the car the caller stands next to counts as theirs (m)
        -- only workshop employees on duty get the call and can take it
        requireDuty = true,
        -- refuse the call when no mechanic is there to get it ('no mechanic available')
        requireResponder = true,
        -- jobs (Config.Jobs) that get the calls; nil = every workshop job
        jobs = nil,
        -- a mechanic marks "arrived" / "done" only this close to the caller or the call spot (m)
        arriveDistance = 40.0,
        -- how the caller follows the mechanic: the server sends the mechanic's position every
        -- `trackInterval` ms, and only when they moved more than `trackMinMove` metres
        trackInterval = 3000,
        trackMinMove = 5.0,
        alertSound = true,             -- short beep for mechanics when a call comes in
        -- blip of the call on the responding mechanic's map (with a GPS route)
        callBlip = { sprite = 280, color = 47, scale = 0.9 },
        -- blip of the mechanic on the caller's map
        mechanicBlip = { sprite = 446, color = 47, scale = 0.85 }
    },

    -- ===== phone app =========================================================
    -- The roadside app for 17mov_Phone (resource 17mov_Phone_app_roadside; other phones can
    -- use the same callbacks, see modules/dispatch/server.lua "phone"): customers call with
    -- the kind of trouble and follow their mechanic, mechanics answer calls without the tablet
    phone = {
        enabled = true,
        respond = true,       -- mechanics take, finish and drop calls from the phone
        duty = true,          -- mechanics clock in / out from the phone ('duty.toggle' permission)
        -- the kinds of trouble a caller picks from (labels and icons: the phone app's
        -- locale 'Category:<id>' and web/src/lib/categories.ts)
        categories = { 'breakdown', 'tyre', 'fuel', 'battery', 'accident', 'tow', 'other' },

        -- the customer's own tabs (modules/customerapp): their cars in the workshop (tuning
        -- orders and work orders, live install progress, "ready for pickup"), their bills
        -- (estimates to sign - see Config.Estimates.phoneSign - and invoices to pay) and bookings
        repairs = true,
        bills = true,
        recentDays = 3,       -- finished repairs and paid bills stay on the list this many days
        bookings = {
            enabled = true,
            days = 6,             -- how far ahead a visit can be booked (days, today included)
            open = 10,            -- first slot of the day (hour, server time)
            close = 22,           -- the workshop closes at this hour (the last slot ends here)
            slotMinutes = 60,
            perSlot = 2,          -- bookings one workshop takes for the same slot
            maxActive = 2,        -- open bookings one customer can have
            maxNote = 160,        -- characters of "what needs doing"
            -- confirming a booking also puts it on the tablet's Work orders board
            workOrder = true
        }
    },

    -- ===== car ready =========================================================
    -- When a work order or a tuning order is finished, the owner of the car (owned cars) and
    -- the customer on the order get "Your <car> (<plate>) is ready for pickup at <workshop>"
    carReady = {
        enabled = true,
        notifyOwner = true,
        notifyCustomer = true
    }
}
