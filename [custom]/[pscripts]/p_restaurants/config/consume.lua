-- Eating and drinking what the kitchen makes. Server-only file.
-- Turn it off (enabled = false) when another script already makes these items usable.
Config.Consume = {
    enabled = true,

    -- how much a dish gives at quality 100 (percent of a full bar). A worse dish gives less:
    -- at quality 0 it still gives `floor` of the value.
    floor = 0.4,

    ---@type table<string, { hunger?: number, thirst?: number, kind: 'eat'|'drink', time?: number }>
    items = {
        classic_burger = { hunger = 45, kind = 'eat' },
        cheese_burger = { hunger = 48, kind = 'eat' },
        double_burger = { hunger = 70, kind = 'eat' },
        chicken_burger = { hunger = 45, kind = 'eat' },
        portion_fries = { hunger = 25, kind = 'eat' },
        cup_cola = { thirst = 40, kind = 'drink' },
        cup_sprunk = { thirst = 40, kind = 'drink' },
        cup_orange = { thirst = 45, kind = 'drink' },
        cup_cola_light = { thirst = 40, kind = 'drink' },
        espresso = { thirst = 20, kind = 'drink' },
        latte = { thirst = 35, hunger = 5, kind = 'drink' },
        shake_vanilla = { thirst = 35, hunger = 15, kind = 'drink' },
        shake_strawberry = { thirst = 35, hunger = 15, kind = 'drink' },
        icecream_vanilla = { hunger = 15, thirst = 10, kind = 'eat' },
        icecream_strawberry = { hunger = 15, thirst = 10, kind = 'eat' },
        pizza_margherita = { hunger = 65, kind = 'eat' },
        pizza_pepperoni = { hunger = 75, kind = 'eat' },
        noodle_box_chicken = { hunger = 60, kind = 'eat' },
        noodle_box_veg = { hunger = 50, kind = 'eat' },
        pasta_pomodoro = { hunger = 55, kind = 'eat' },
        pasta_chicken = { hunger = 65, kind = 'eat' },
        chicken_burger_grilled = { hunger = 45, kind = 'eat' },
        veggie_burger = { hunger = 40, kind = 'eat' },
        nugget_box = { hunger = 35, kind = 'eat' },
        onion_ring_cup = { hunger = 25, kind = 'eat' },
        mozza_cup = { hunger = 28, kind = 'eat' },
        wings_cup = { hunger = 40, kind = 'eat' },
        breakfast_muffin = { hunger = 42, kind = 'eat' },
        pancake_plate = { hunger = 50, kind = 'eat' },
        hash_brown_bag = { hunger = 20, kind = 'eat' },
        hotdog = { hunger = 38, kind = 'eat' },
        panini_ham = { hunger = 45, kind = 'eat' },
        panini_caprese = { hunger = 40, kind = 'eat' },
        taco = { hunger = 30, kind = 'eat' },
        burrito = { hunger = 60, kind = 'eat' },
        nachos = { hunger = 35, kind = 'eat' },
        kebab_wrap = { hunger = 55, kind = 'eat' },
        donut_glazed = { hunger = 20, kind = 'eat' },
        donut_chocolate = { hunger = 22, kind = 'eat' },
        donut_sprinkles = { hunger = 22, kind = 'eat' },
        smoothie_strawberry = { thirst = 45, hunger = 10, kind = 'drink' },
        smoothie_mango = { thirst = 45, hunger = 10, kind = 'drink' },
        smoothie_berry = { thirst = 45, hunger = 10, kind = 'drink' },
        sundae_chocolate = { hunger = 20, thirst = 10, kind = 'eat' },
        sundae_caramel = { hunger = 20, thirst = 10, kind = 'eat' },
        sundae_strawberry = { hunger = 20, thirst = 10, kind = 'eat' },
        swirl_cookie = { hunger = 24, thirst = 10, kind = 'eat' },
        swirl_candy = { hunger = 24, thirst = 10, kind = 'eat' },
        burnt_food = { hunger = 4, kind = 'eat' },
        food_mess = { hunger = 10, kind = 'eat' },
    },
}

--- Feeds the player. hunger / thirst are percent of a full bar (0-100).
--- p_bridge fills the bars on any framework it supports (ESX status, QBCore / Qbox metadata, ox_core statuses,
--- ND_Core metadata). Change this when your server keeps hunger and thirst somewhere else (a HUD of its own).
function Config.Consume.apply(source, hunger, thirst)
    local add = Bridge.Framework and Bridge.Framework.addStatus
    if type(add) ~= 'function' then
        lib.print.warn('p_bridge has no Framework.addStatus: update p_bridge to fill hunger and thirst')
        return
    end
    add(source, { hunger = hunger > 0 and hunger or nil, thirst = thirst > 0 and thirst or nil })
end
