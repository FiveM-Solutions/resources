-- Manager panel, sales figures and customer ratings.
-- The panel shows live orders, today's and past figures, the menu editor, the staff on shift, the
-- storage and the ratings. Everything it changes is checked on the server and kept in the database
-- (tables p_restaurants_sales, p_restaurants_sale_lines, p_restaurants_menu, p_restaurants_ratings).
Config.Manager = {
    -- lowest job grade that may open the boss menu. A restaurant can set its own: `manageGrade = 3`
    -- on its entry in config/restaurants.lua
    manageGrade = 2,

    -- what each part of the boss menu needs: a job grade, or 'boss' (the job's highest grade)
    --   supplies   order ingredients, cancel orders     autoOrder   set up auto order
    --   finance    the society balance, deposit / withdraw, money history
    --   staff      hire people standing next to you, change grades, fire (only below your own grade unless boss)
    --   tips       split the tips jar among the staff (config/staff.lua)
    permissions = { supplies = 2, autoOrder = 'boss', finance = 'boss', staff = 'boss', tips = 2 },
    hireRange = 5.0,       -- metres between the boss and the person hired
    hireTimeout = 30,      -- seconds they have to accept
    unemployed = 'unemployed', -- the job someone who is fired gets
    maxTransfer = 1000000, -- the most one deposit / withdrawal moves
    -- multijob support: called when someone is fired (targetId is nil when they are offline)
    -- onFire = function(targetId, identifier, jobName) exports['my_multijob']:RemoveJob(identifier, jobName) end,
    onFire = nil,

    -- /restaurantmanager opens the panel of the restaurant the player works in (false = no command)
    command = 'restaurantmanager',
    -- default key of the same (players change it in the game's key bindings). '' = not bound, false = no key binding at all
    key = '',

    -- false = the panel only opens (and only takes changes) within `range` metres of the restaurant;
    -- true = from anywhere
    remote = false,
    range = 60.0,

    -- Prices: a manager may move a menu price between these parts of the price in config/restaurants.lua
    -- (0.5 = half, 2.0 = double). Happy hours are taken off the manager's price.
    price = { min = 0.5, max = 2.0 },

    -- Meals added in the panel: how many per restaurant, how many different dishes in one, and the
    -- lowest price as a part of what its dishes cost one by one (it can never cost more than them)
    combo = { max = 8, maxLines = 6, minPrice = 0.5 },

    -- Happy hours added in the panel: how many per restaurant and the highest discount in percent
    happy = { max = 6, maxPercent = 50 },

    -- how many days "history" covers, and how long sales are kept in the database (0 = for ever)
    historyDays = 30,
    keepDays = 180,

    -- storage tab: an ingredient with this many or fewer left is marked as running low
    lowStock = 5,

    -- Called after every change made in the panel: the place for your own log (Discord, txAdmin...).
    -- action: 'price' | 'toggle' | 'combo_add' | 'combo_remove' | 'happy_add' | 'happy_remove' | 'closed' | 'supply_order'
    --         | 'supply_auto' | 'deposit' | 'withdraw' | 'grade' | 'fire' | 'hire' | 'tips_split'
    log = function(source, restaurantId, action, detail)
    end,
}

-- Customer ratings. After eating something from an order (or a while after getting it) the customer is
-- asked for 1-5 stars and a short comment. One rating per order; the restaurant's average is shown on
-- its kiosks and number boards and in the manager panel.
Config.Ratings = {
    enabled = true,

    -- seconds after the first bite before the question shows, and after how long it shows anyway when
    -- the customer never eats what they got (false = only after eating)
    afterEating = 8,
    fallback = 300,
    -- seconds the question stays on screen before it goes away unanswered
    promptTime = 45,
    -- an order can be rated for this many minutes after it was handed out
    validMinutes = 30,

    -- /raterestaurant (and this key) answers the question on screen. Players change the key in the
    -- game's key bindings; '' = not bound
    command = 'raterestaurant',
    key = 'F9',

    -- longest comment (characters) and words that are starred out (lower case, plain text)
    maxComment = 120,
    blocked = {},

    -- one player rates the same restaurant at most once in this many seconds (several small orders in
    -- a row do not count several times)
    cooldown = 600,
    -- employees of a restaurant do not rate their own place
    staffMayRate = false,

    -- the average counts the ratings of the last `days` days (0 = all of them) and is shown on the
    -- screens from `minCount` ratings on
    days = 30,
    minCount = 3,
}
