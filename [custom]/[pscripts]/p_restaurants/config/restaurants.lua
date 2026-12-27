---@class Restaurant
---@field label string            [name on every screen]
---@field job string              [job that runs it; the money goes to its society account (with p_billing: the job must also be in its Config.Jobs)]
---@field theme table             [colours, logo and radius of the kiosk, kitchen and board pages]
---@field methods table           [what the kiosk accepts: card = bank, cash = pocket]
---@field categories table        [tabs on the kiosk]
---@field menu table              [what can be ordered; `item` = inventory item the customer gets]
---@field cooking boolean         [true = employees cook and pack every order; false = items are handed out as on a plain kiosk]
---@field autoServe boolean       [with cooking: orders placed while no employee is online are made by the kitchen itself]
---@field kiosks vector4[]        [kiosk props: floor position + heading the screen faces]
---@field kitchen vector4[]       [wall screens for the kitchen: wall point at screen centre height + heading]
---@field boards vector4[]        [wall screens with order numbers for the customers]
---@field pickup vector3|false    [where customers collect a ready order; false = handed over by the employee]
---@field pass vector3|false      [where employees pack orders from what they cooked]
---@field storage table|false     [ingredient stash (a fridge: food keeps longer in it) + supply orders: { coords = vec3, slots = 60, weight = 200000, prop? = { model = 'p_rs_fridge', coords = vec4 } }]
---@field tipJar? vector4         [config/staff.lua: the tips jar on the counter (the jar's bottom, facing the customer)]
---@field clock? vector4          [config/staff.lua shifts: the punch clock (a target on the wall where employees clock in)]
---@field roles? table<number, string> [config/staff.lua roles: this restaurant's job grade -> role (else Config.Roles.grades)]
---@field stations Station[]      [cooking stations]
---@field registers? vector4[]     [cash registers (p_rs_register): position of the prop + its heading; the screen looks the other way, at the employee]
---@field counter? vector4[]       [slots of the pickup counter: where a packed order is put down (bottom of the tray / bag + heading). None = customers collect with [E] at `pickup`]
---@field drive? table|false       [drive-thru: { post = vec4 (p_rs_drive_speaker on the ground + heading, the screen looks the other way), window = vec3 (where the car stops to collect), shelf? = vector4[] (slots at the window for packed orders) }]
---@field happyHours? HappyHour[]  [time windows with a discount]
---@field combos? Combo[]          [meals: several menu lines at one price]
---@field suggest? string[]        [menu ids the kiosk basket offers first under "Anything else?". None = the cheapest dishes the basket lacks]
---@field tables? vector4[]        [dining tables: the spot on the top where an employee puts an eat-in order down for a seated customer (+ heading)]
---@field seats? vector4[]         [chairs players (and NPC customers without seats of their own) sit on: the point on the seat + the way the sitter looks. A seat belongs to the nearest table]
---@field furniture? table[]       [plain props that belong to the place (a counter under the register): { model, coords = vec4 }]
---@field hide? table[]          [props of the MLO that your own stations replace, hidden near the player: { model = 'prop_coffee_mac_01', coords = vec3, radius = 0.5 }]
---@field menuBoards? MenuBoard[]  [digital menu boards over the counter: a slideshow of the menu with live prices]
---@field ownScreens? table      [screens of the MLO itself: { registers = { size = vec2, tilt? }, kitchen = ..., boards = ... }. No prop is spawned for these lists, the page is drawn onto the MLO's screen (coords = glass centre + the heading it faces)]
---@field supplies? table        [supply orders (Config.Supply): { courier = vec4 where the courier appears, path = { vec3, ... } points he walks through to the storage, items = { item, ... } what can be ordered (default: what the stations use) }]

---@class MenuBoard
---@field coords vector4          [wall point at the screen's centre height + the heading the screen faces (as `boards`)]
---@field model? string           [display prop. None = p_kiosk_display (76 x 43 cm). A model of your own needs its `quad`]
---@field quad? vector3[]         [own model: display corners in prop space, TL, TR, BL, BR seen from the front, a few mm off the glass]
---@field size? vector2           [the MLO has a screen of its own: no prop, the page is drawn onto it. Width x height in m (keep it 16:9), centred on coords]
---@field slides? MenuSlide[]     [what the board shows, in order. None = a rotation from the menu: each category, its dearest dish, the meals, the deal while a happy hour runs, the promo]
---@field interval? number        [seconds per slide, default 8]
---@field transition? 'slide'|'fade'|'zoom' [how one slide gives way to the next, default 'slide']
---@field delay? number           [seconds this board's clock runs behind: boards in a row with 0, 0.3, 0.6 change one after another. All boards share the same clock]

---@class MenuSlide
---@field type 'category'|'hero'|'combo'|'promo'|'deal'|'image'
---@field category? string        [category: its dishes (and meals) with photos and prices, more than 8 over several slides]
---@field item? string            [hero: one dish (menu or combo id) big. A happy hour adds its "-20%" badge]
---@field badge? string           [hero: 'new' = the NEW badge in the server's language, or a text of your own ('2 for 1')]
---@field id? string              [combo: the meal, its dishes put together, its price and what it saves]
---@field image? string           [image: your own artwork, a file in dui/img or an https link, shown full screen (16:9)]
---@field title? string           [category: a heading instead of the category's name]
---@field duration? number        [seconds for this slide instead of the board's interval]
-- promo = the restaurant's `promo`; deal = the running happy hours, left out while none runs.
-- A dish the manager takes off the menu leaves the boards; while the restaurant is closed every board says so.

---@class HappyHour
---@field label string            [shown on the kiosk, register and drive-thru]
---@field clock 'game'|'real'     [which clock from / to are read on: the in-game clock (Config.Deals.gameClock) or the server's real time]
---@field from string             ['HH:MM']
---@field to string               ['HH:MM'; earlier than `from` = past midnight]
---@field days? number[]          [real clock only: weekdays it runs on, 1 = Sunday ... 7 = Saturday. None = every day]
---@field percent number          [off the menu price, 1-90. The server rounds to whole money]
---@field categories? string[]    [category ids it applies to. None = the whole menu. Combos keep their fixed price]

---@class Combo
---@field id string               [unique, and different from every menu id]
---@field label string
---@field price number            [fixed price of the whole meal]
---@field lines table[]           [{ id = menu id, qty = 1, choose? = { menu ids } }: what it is made of. The kitchen gets these dishes.
---                               `choose`: the customer picks one of these for the part (kiosk, till, drive-thru); id = the default]
---@field category? string        [category tab it is listed under. None = an own "Meals" tab in front]
---@field description? string     [None = its dishes are listed]
---@field item? string            [inventory item whose picture is shown; image = own picture]

---@class Station
---@field id string               [unique inside the restaurant]
---@field type string             [a key of Config.Stations: grill, fryer, drinks, cutting, board, coffee, shake, pizza_oven, wok, or a type of your own]
---@field coords vector4          [origin of the station prop (INSTALL/PROPS.md: mostly the centre of the work surface) + the heading the cook looks at]
---@field drinks? string[]        [pour stations: what every nozzle pours, left to right (keys of Config.Drinks). Espresso and shake machines have a default]
---@field ice? table|false        [drinks: { spot = vec3, chute = vec3 }: where a cup stands under the machine's ice chute and where the cubes leave it (from the spot). Without it the station has no ice (Config.Stations.drinks.ice)]
---@field props? table|true       [true = the station prop of its type (Config.Stations[type].props). Or an own list: { model, offset = vec3, heading = 0.0, alt? = { model, offset } (used while `model` is not streamed) }. Leave out when your MLO already has the furniture]
---@field slotProp? table|false   [the type's prop on every slot (fryer baskets): false = the MLO's machine has its own]
---@field itemOffset? vector3     [where the food lies from its slot, instead of the type's (food half in an MLO fryer's oil)]
---@field vat? vector2            [fryers: the size of one oil vat around its slot, instead of the type's (an MLO's own fryer)]
---@field oilBucket? vector3      [fryers: where the bucket for the old oil stands during an oil change (its height is found)]
---@field oilCam? table           [fryers: the camera of the oil change { pos, look, fov }, instead of the type's]
-- Positions: /setup prop (p_bridge) gives vec4 coordinates for any model.

-- Every restaurant is a file of its own in maps/: maps/<id>.lua returns its table (the fields above), the file name is
-- the restaurant's id. /restaurantcreator (config/creator.lua) makes and edits these files in game. A map is only
-- loaded when its id is listed here.
-- The maps that come with the script are set up for these interiors (MLOs): list only the ones your server streams,
-- or the stations stand in the air where the interior would be.
Config.Maps = {
    'burgershot',    -- Burger Shot, Prompt (prompt_burger_shot)
    'bean_machine',  -- Bean Machine, Cfx.re (cfx-fm-bean-machine)
    'al_dente',      -- Al Dente, Cfx.re (cfx-fm-aldente)
    'lucky_plucker', -- Lucky Plucker, Cfx.re (cfx-fm-lucky-plucker)
    'hornys',        -- Horny's Mirror Park, Prompt (prompt_hornys)
}

Config.Restaurants = {}
for _, id in ipairs(Config.Maps) do
    if type(id) ~= 'string' or not id:match('^[%w_%-]+$') then
        print(('[p_restaurants] Config.Maps: %s is not a map file name'):format(tostring(id)))
    else
        local ok, map = pcall(lib.load, ('maps.%s'):format(id))
        if ok and type(map) == 'table' then
            Config.Restaurants[id] = map
        else
            print(('[p_restaurants] Failed to load maps/%s.lua: %s'):format(id, ok and 'it does not return a table' or tostring(map)))
        end
    end
end
