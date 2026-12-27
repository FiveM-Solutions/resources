-- Discord logs. Server-only file: the webhook links never reach a player's game.
-- Every category goes to `webhook` unless it has a link of its own; false turns a category off.
Config.Logs = {
    enabled = false,
    webhook = '',          -- https://discord.com/api/webhooks/...
    name = 'p_restaurants',
    categories = {
        -- the manager panel: prices, menu, meals, happy hours, open / closed, supplies, deposit / withdraw,
        -- hire / fire / grade changes, the tips split
        manager = true,
        -- every payment in or out of a restaurant's society account (refunds, bonuses, shift pay, supplies...)
        money = true,
        -- sales into the society (one line per order: many on a busy server)
        sales = false,
        -- clock in / out with minutes worked and pay
        shifts = true,
        -- orders of player customers: placed and cancelled
        orders = false,
    },
}
