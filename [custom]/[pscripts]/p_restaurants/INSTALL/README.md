# p_restaurants - self-order kiosks, kitchen screens and hands-on cooking

## Requirements
ox_lib and p_bridge. Framework, inventory, target, society and notifications all go through p_bridge.
p_billing is **optional**: when it is running, kiosk payments go through it (VAT, transaction log in the billing
panel). Without it the money is taken by this script and put on the job's society account.

This resource replaces `p_kiosk`: remove `p_kiosk` from your resources (both stream the same kiosk models).

## Install
1. Put `p_restaurants` in your resources and `ensure p_restaurants` after `p_bridge`.
2. Add the items to your inventory: pick your inventory's file in `INSTALL/ITEMS` (ox_inventory, qb-inventory, ps-inventory, qs-inventory, core_inventory, ak47_inventory, ak47_qb_inventory, esx-database for the ESX `items` table, other-inventories for the rest).
3. Every restaurant is a file in `maps/` (`maps/burgershot.lua`), loaded when its name is listed in `Config.Maps`
   (`config/restaurants.lua`). Make or edit one in game with `/restaurantcreator` (admins, `config/creator.lua`): place
   every point where you aim, add stations and the menu, then save the file or copy its code. Each restaurant needs a
   job with a society account (`INSTALL/JOBS.md`: the jobs of the included maps for ESX, QBCore and Qbox).
   With p_billing: the job also has to be listed in p_billing's `Config.Jobs`.
   The included maps are set up for these interiors. List in `Config.Maps` only the ones your server streams:

   | Map file | Restaurant | Interior (MLO) | Job |
   |---|---|---|---|
   | `burgershot` | Burger Shot | Prompt Burger Shot (`prompt_burger_shot`) | `burgershot` |
   | `bean_machine` | Bean Machine | Cfx.re Bean Machine (`cfx-fm-bean-machine`) | `beanmachine` |
   | `al_dente` | Al Dente | Cfx.re Al Dente (`cfx-fm-aldente`) | `aldente` |
   | `lucky_plucker` | Lucky Plucker | Cfx.re Lucky Plucker (`cfx-fm-lucky-plucker`) | `luckyplucker` |
   | `hornys` | Horny's (Mirror Park) | Prompt Horny's (`prompt_hornys`) | `hornys` |

   Where a map uses the interior's own machines (a fryer, a grill) it hides nothing; where its own station props stand in
   for the interior's decoration, `hide` in the map file hides those few props near the player.
4. Recipes, cooking times and ingredients are in `config/kitchen.lua`; what eating gives in `config/consume.lua`.
5. Manager panel and ratings: `config/manager.lua`; delivery: `config/delivery.lua`; NPC customers: `config/npc.lua`
   (off until you give a restaurant its spots there).
6. The database tables are made on the first start (oxmysql): `p_restaurants_progress`, `p_restaurants_hygiene`,
   `p_restaurants_sales` and `p_restaurants_sale_lines` (sales for the figures), `p_restaurants_menu` (what managers
   changed on the menu), `p_restaurants_ratings`.

## How a restaurant works
- **Kiosk:** the customer orders and pays on the kiosk's own screen and gets a number.
- **Kitchen screen:** every order shows up as a ticket. Employees click *Start* on it; the board in the dining room
  shows the numbers in preparation and the ones ready.
- **Menu boards:** screens over the counter (`menuBoards`) show the menu as a slideshow: categories with photos and
  prices, single dishes big, meals, the promo and the running happy hour. Prices follow happy hours and the manager's
  menu; a dish taken off disappears; a closed restaurant shows "Closed". Boards in a row change together (or in a wave,
  `delay`), the same for every player. Without `slides` a board builds its rotation from the menu.
- **Stations:** employees target a station and work it with the mouse. The camera moves over the surface.
  - *Grill:* put a patty down, flip it when the bar reaches the green zone, take it off when the second side is green.
    The two squares under the bar show both sides. Too long and it burns.
  - *Fryer:* drop a portion in, lift it in the green zone.
  - *Drinks:* put a cup under a nozzle, hold the mouse on it to pour, let go in the green zone. Over the brim spills.
    *Ice* (chip or key I, before the green zone): the cup glides to the machine's ice chute and back, the cubes drop in.
    Ice takes room, so the drink reaches the green zone sooner. Only stations with an `ice` spot offer it (the test
    diner's `drinks_1`); a menu line with `ice = true / false` asks for it on the ticket.
  - *Cutting board:* put a vegetable down and stop the marker in the green for every cut.
  - *Assembly board:* click ingredients to stack them, bottom first, following the recipe card. *Wrap it up* turns
    the stack into the dish. Right ingredients in the wrong order still make the dish, at lower quality.
    Pizzas are built here too (dough, sauce, cheese, toppings) and come off the board raw.
  - *Pizza oven:* slide a raw pizza in, turn it once while the mark under the bar is yellow, take it out in the
    green zone. It needs a pizza box in your pockets.
  - *Espresso machine:* put a cup under a group head, hold to brew, let go in the green zone (it is a short pour:
    the zone is in the middle of the cup). Click the milk on the tray to make it a latte.
  - *Shake machine:* pick a shake cup or a cone on the tray, put it under a flavour, hold to pour.
  - *Wok:* click the ingredients on the tray in the order of the recipe. Click the wok to toss it before the lower
    bar leaves the green: every late second costs quality, too many and it is burnt. Right click boxes it up
    (needs a noodle box).
  - *Fryer sides:* nuggets, onion rings, mozzarella sticks and wings fry like fries and come out loose; drag them
    onto the assembly board and *wrap it up*: they go into their nugget box / snack cup.
  - *Griddle:* breakfast, heat + flip like the grill. An egg: press on a free spot and drag down, it cracks onto
    the plate. Pancake batter: hold the button on a free spot and circle the cursor round it; the longer you hold,
    the bigger it gets (the gauge shows size and roundness), the rounder, the better. Flip once bubbles show.
    Hash browns and sausage patties: a click, like a patty. Muffins and pancake plates are built on the board.
  - *Hot dog roller:* a click on a free roller puts a sausage on; it turns and roasts on one timer (no flipping).
    Put a bun on the spot in front (chip *Bun from the warmer*), click a done sausage and it drops into the bun.
    Pick mustard or ketchup on the tray, hold the button on the hot dog and draw along the sausage: the more of
    its length the sauce covers (80 %), the better. *Serve it* packs it in its tray.
  - *Panini press:* build a raw panini on the board, put it on the press, click again: the lid comes down and it
    toasts (only while the lid is down). Lift the lid in the green zone and take it: it comes wrapped in paper.
  - *Taco line:* tortillas warm on the small plancha (flip once); a done one clicked lands on the prep board. Add
    fillings from the tray or click their insert in the bain-marie. A taco is folded with a click; a burrito is
    rolled: press on it and drag forward in one smooth curve (the smoother, the better). Nachos: chips on the tray,
    hold the button on them to pour the cheese sauce (let go in the green zone), jalapenos with a click, serve.
  - *Kebab grill:* a cone goes on the spit, turns and browns band by band. Hold the button on the cone and move the
    knife down it: every band you pass comes off into the drip tray and starts browning again. Slice the browned
    bands (raw or charred ones give poor meat). Scoop servings out of the tray, or build the wrap on the board: pita,
    meat (straight from the tray), lettuce, tomato, garlic sauce, wrap it up.
  - *Donut fryer:* dough rings fry in the oil (flip once), a done one clicked goes onto the screen. Hold the button on
    the glaze or chocolate tray: the donut sinks in; let go in the green band. Click the shaker for sprinkles (three
    shakes cover it), box it.
  - *Blender:* pick a fruit on the tray (or click its bin), it follows the cursor: click the jug to drop it in.
    Click the jug for the lid, hold on it to blend until smooth (green band; too long turns it watery). A smoothie
    cup on its spot, hold on it to pour from the jug, take it in the green zone.
  - *Topping bar:* make soft serve at the shake machine in a sundae cup first. Put the cup under a sauce pump and
    hold to pump; toppings are shaken on with a click on the tray or their bin. A swirl: the cup on the mixer
    spindle, two shakes of cookie crumbs or candy bits, hold to spin it in.
- **Fryer oil:** every portion wears the oil of that fryer. From half-worn on the food gets worse and the oil
  darker. With empty baskets, click the oil jug on the tray: one jug (`fryer_oil`), a few seconds, fresh oil.
- **Freshness:** ingredients ordered at the storage carry a best-before date. Close to the date they cook a
  little worse, past it much worse, long past it they are refused. The storage is a fridge: in it time passes
  three times slower. The oldest piece in your pockets is used first. All of it is `Config.Freshness`
  (`enabled = false` turns it off); inventories without metadata just never spoil anything.
- **Smoke and fire:** something left burning on a grill, fryer, oven or wok smokes. Left for over a minute the
  station catches fire: what was on it is gone and nobody can use it until the fire is out. Spray it with the
  fire extinguisher, or use the *Put out the fire* target option with an extinguisher in your pockets
  (`Config.Fire`). `Config.Fire.dispatch` is the place to call your dispatch script.
- **Recipe card:** the paper note on the right. Click a dish on an order to pin its recipe; on the assembly board
  the layers are crossed off as they go down.
- **Quality:** everything cooked carries a quality (0-100) in its metadata. It follows the ingredient into the dish
  and the dish into the order, decides how much the food gives when eaten and the employee's bonus.
- **Pass:** when all dishes of an order are in the employee's pockets, they pack it at the pass (or press *Ready* on
  the kitchen screen). The customer is notified and collects it at the pickup point.
- **Carrying orders:** with counter slots set up (`counter`), packing puts the order into the employee's hands: a tray
  for eat-in, a bag for take-away and drive-thru (no running or driving with a tray). They carry it to the counter
  and press **[E]** at a free slot: it stands there with its number above it and the customer takes it with **[E]**.
  Standing next to the customer, **[G]** hands it over directly; **[E]** at the pass puts it back. Without counter
  slots nothing changes: customers press [E] at the pickup point.
- **Cash register:** an employee targets the register and rings the order up on its screen (same menu as the kiosk).
  *Charge* sends the bill to the customer standing closest to the register: they see what was rung up and choose
  *card* or *cash at the counter* themselves. Nobody is charged without accepting; a bill left unanswered runs out
  (`Config.Register.payTimeout`), `/restaurantbill` shows an open bill again. The paid order gets a number like a
  kiosk order.
- **Drive-thru:** the driver stops at the order post, presses **[E]** and orders on its screen from the seat. The
  order is packed into a bag; the employee puts it on the window shelf (or hands it over) and the driver collects it
  with **[E]** at the window without getting out.
- **Happy hours and meals:** `happyHours` lowers prices inside a time window (in-game or real clock, a percentage,
  for some categories or the whole menu); every screen shows the new price with the old one crossed out. `combos`
  are meals at a fixed price; the kitchen gets the dishes they are made of. In-game windows need the server to know
  the game time: see `Config.Deals.gameClock` in `config/main.lua`.
- **Storage:** an ingredient stash for the job, and supply orders paid from the society account.
- **Cook levels:** every employee earns XP for the restaurant's job: products off a station (better quality, more
  XP), orders packed, plates washed, stations wiped, fires put out. A station left to catch fire costs XP. Levels
  run from trainee to head chef and are kept per character and job. A level gives small perks (a wider green zone
  on the grill, fryer, oven and wok, a few quality points) and opens stations and dishes
  (`Config.Progress.gates`: by default the pizza oven and the double burger from level 2, the wok from level 3).
  The level and the XP bar are in the corner while working a station; `/staffrank` or *Staff ranking* at the pass
  opens the ranking. All numbers: `config/progress.lua`.
- **Dirty plates:** the food of an eat-in order is handed out on plates. A guest who finishes a dish in the
  dining room leaves the dirty plate where they sat (anyone can pick it up); eaten elsewhere, the plate stays in
  their pockets. Plates go back at the **dish return**, and employees wash them at the **sink**: hold the mouse
  and scrub back and forth until the plate is clean. Clean plates return to the restaurant's stock; with none
  left, eat-in food goes out in its wrapper. `Config.Hygiene.plates.stock = false` makes plates infinite.
- **Cleanliness:** every restaurant has a score from 0 to 100. Cooking wears it down slowly; fires, burnt food,
  spilled drinks, kitchen accidents and plates left lying cost points. Washing plates and wiping a dirty station
  (*Wipe the station down* on the station) bring it back. Under 60 points everything cooked loses a little quality.
  Wiping is a minigame: the camera looks down at the station, its dirt (grease, sauce, crumbs, dried soda, burnt-on
  crust: more the dirtier it is) lies on the top, and you hold the left mouse button and scrub it off with the
  sponge; stubborn dirt takes several passes, Esc stops. The surface per station type: `Config.Hygiene.wipe.areas`.
- **Health inspection:** about once a day (real time, `Config.Hygiene.inspection.interval`) the score becomes a
  grade from A to D. A D costs a fine from the society account; a second D in a row closes the kiosks for half
  an hour (the cash register still works). Admins: `/rsinspect <restaurant id>`.
- **Sounds:** grills sizzle, fryers bubble, drinks pour, the oven hums and a fire crackles for everyone nearby,
  quieter with distance and panned left or right. A bell rings at the pass when an order is ready. `/rsvolume 0-100`
  sets the volume for yourself; `config/audio.lua` the master volume and what sounds like what.
- **Manager panel:** employees from `Config.Manager.manageGrade` up (a restaurant may set its own `manageGrade`) open
  it with `/restaurantmanager`, a key you can bind (`Config.Manager.key`) or *Manager panel* at the pass. Tabs:
  - *Live orders:* every open order with its channel, where it is, its age, quality and total.
  - *Figures:* today, 7 days or `historyDays`: revenue, orders, average quality, tips, best sellers, orders per
    employee and per driver, day by day. Every paid order goes into the sales tables when it is paid and is completed
    when it leaves the restaurant; money that was given back (an NPC walked out, a delivery was called off) leaves them.
  - *Menu:* switch dishes and meals on and off, move prices between `Config.Manager.price.min` and `max` times the
    config's price, make meals (`combo` limits) and happy hours (`happy` limits). All of it is checked on the server,
    kept in `p_restaurants_menu`, laid over `config/restaurants.lua` at every start, and shown at once on every kiosk,
    register, drive-thru post and in the delivery menu. A dish taken off the menu takes its meals with it.
  - *Staff:* who of the job is online, their grade, cook level and XP (with `Config.Progress` on), orders packed today.
  - *Storage:* what is in the restaurant's stash, with the ingredients running low (`lowStock`).
  - *Ratings:* the average, how the stars are spread, every rating with its comment.
  - The switch at the top opens and closes the kiosks (the same as the pass menu); it survives a restart.
  `Config.Manager.remote = false` keeps the panel to `range` metres around the restaurant. `Config.Manager.log` is
  called for every change (your Discord or txAdmin log).
- **Ratings:** a customer who got an order (pickup, counter, drive-thru, handed over, delivered) is asked a few seconds
  after the first bite, or after `fallback` seconds anyway: a small card in the corner. It takes no input until they
  press the rating key (`Config.Ratings.key`, default F9; `/raterestaurant`): 1-5 stars and an optional comment. One
  rating per order and one per restaurant every `cooldown` seconds; employees do not rate their own place. The server
  cleans the comment (no colour codes, no markup, `maxComment` characters, `blocked` words starred out). The average
  of the last `days` days shows on the kiosks, drive-thru posts and number boards from `minCount` ratings on.
- **Kiosk notices:** the kiosk's welcome screen, the drive-thru post and the number board show the rating average and
  the last inspection grade as a small inspection card. While the inspector keeps the kiosks closed, the kiosk and the
  drive-thru post show "closed by the health inspector until HH:MM" instead of the menu (HH:MM in each player's
  own clock); closed by the staff, they show that the kiosks are closed.
- **Delivery:** `/restaurantdelivery` (or your phone app, see below) lists the restaurants that deliver to where the
  player stands, with the distance and the fee (`fee` + `feePerKm` per started kilometre, between `minDistance` and
  `maxDistance`). They order, pick a tip and pay up front (card or cash, through p_billing when it runs). The order goes
  through the kitchen like any other (channel `delivery`, take-away). Once it is packed, *Deliveries* at the pass
  shows it: an employee takes it, gets the bag on their back and a GPS route to where the customer stood when they
  ordered. Within `handover` metres of the customer, **[E]** hands it over (it does not have to be at the door). If the
  customer is not there, the driver waits `drop.wait` seconds at the marked point and can then leave it there: it
  stays `drop.keep` seconds, marked on the customer's map, and they take it with **[E]**. The driver is paid from
  the society account (`Config.Delivery.driver`: parts of the fee, the tip and the food). A delivery the kitchen never
  packs (`kitchenMinutes`) or that never arrives (`maxMinutes`) is called off and paid back. *Give delivery back* at
  the pass returns a bag a driver can not bring. `delivery = false` on a restaurant turns it off there,
  `delivery = { fee = 40, feePerKm = 10, addresses = { ... } }` gives it its own numbers.
  NPC deliveries (`Config.Delivery.npc.enabled`): while employees are online and no player waits for a delivery, the
  restaurant sometimes gets an order to one of `npc.addresses`; a customer waits at the door, tips a good, quick
  delivery and may rate it. The example addresses are by eye: stand on each before turning this on.
- **NPC customers** (`config/npc.lua`, off by default): give a restaurant an `entry` (out of sight, outside the door),
  `order` spots (in front of a kiosk or the register), `wait` spots and optionally `seats`, and set `enabled = true`.
  While `minStaff` employees are online, guests walk in every `interval` seconds (at most `max`, never more than wait
  spots), order (the order is on the kitchen screen like any other, paid into the society at the current menu price),
  wait, and take their food when an employee carrying it presses **[G]** next to them, or fetch it themselves when it is
  put on a counter slot (or waits at the pickup point). They eat (sitting when there is a free seat), sometimes leave a
  rating by quality and waiting time, and walk out. Unserved after `patience` seconds they leave and get their money
  back. When the last employee goes off duty they all leave. The server only keeps a small table per guest; every
  player near the restaurant plays the guests with peds of their own (not networked), so they cost no network
  entities and nothing is left behind when the resource stops.
  NPCs only fill in for players (`Config.Npc.yield`): no new guest walks in and no NPC car drives up while a player
  customer ordered in the last `minutes`, still waits for an order (`open`), or stands within `front` metres of where
  customers order. The orders of player customers come first on the order ticket and the kitchen screen, marked
  **Guest**.
- **Tables and seats** (`tables` and `seats` on a restaurant, set in `/restaurantcreator` under Dining tables and
  Seats): players sit down on a seat (target) and stand up with **[X]**; they can eat while seated. An employee carrying
  the order of a seated customer sees their table marked and puts the order down on it with **[E]**; the customer
  takes it from there with **[E]**. A seat belongs to the nearest table (within 3 m). NPC customers without seats of
  their own in `config/npc.lua` use these seats too.
- **Pager** (`Config.Pager`, `config/main.lua`): a player who orders at a kiosk or the register gets a
  `restaurant_pager` item. It buzzes when the order is ready (again a few times while it waits) and goes back by itself
  when the order is handed out or cancelled; used, it tells how far the order is.
- **Special requests at the register**: the cashier presses **Request** on a dish in the order to go through the
  requests it can take (`Config.Requests`: no pickles, extra cheese, an allergy...); the ticket shows it like an NPC's.
- **Who cooked it**: a dish handed to a customer says its quality, the cook and the restaurant in its description.
- **One cook per station** (`Config.StationLock`, `config/kitchen.lua`): a station somebody works is taken until they
  leave it. `false` lets several cooks share one.
- **Difficulty** (`Config.Difficulty`, `config/kitchen.lua`): `'easy'` gives more time between done and burnt, wider
  green zones and fewer knife strokes, `'hard'` the other way; or a table `{ burn, band, cuts }` of your own.
- **Discord logs** (`config/logs.lua`, server-only): the manager panel, every payment in or out of a society account,
  shifts, and optionally every sale and every player order. One webhook for all, or one per category.
- `cooking = false` on a restaurant turns it into a plain kiosk: items are handed out without anyone cooking.
  `autoServe = true` lets the kitchen serve by itself while no employee is online.

## Commands
| Command | Who | What |
| --- | --- | --- |
| `/restaurantmanager` | managers | the manager panel (`Config.Manager.command`, key `Config.Manager.key`) |
| `/restaurantdelivery` | everyone | order a delivery to where you stand (`Config.Delivery.command`) |
| `/raterestaurant` | customers | answer the rating card on screen (`Config.Ratings.command`, key F9) |
| `/staffrank` | employees | the staff ranking (`Config.Progress.command`) |
| `/restaurantbill` | customers | show an open bill from the register again |
| `/rsvolume 0-100` | everyone | kitchen sound volume |
| `/rsinspect <id>` | admins | a health inspection now |
| `/rsdev [on\|off]` | developers | developer mode for yourself (`config/devmode.lua`, off by default) |
| `/rsdev order <id> [menu id] [qty]` | developers | a test order on the kitchen screen, nobody pays |
| `/rsdev give <item> [count]` | developers | items (ingredients with a fresh date) |
| `/rsdev lab` | developers | one of every station type around you, to test them all |
| `/rsdrive [id]` | developers | an NPC car at the drive-thru right away, it orders at the speaker (nearest lane without an id) |
| `/rsrate [id]` | developers | the rating card of a restaurant right away, no order, job or cooldown (nearest without an id) |
| `/rsspot` | developers (dev mode on) | the station-space offset of the point you look at, from the nearest station (for `slots` / `nozzle`), copied to the clipboard |

## Placing things
`/setup prop` (p_bridge) gives a `vec4` for any model:
- kiosk: model `p_kiosk`, floor position, the screen faces the heading
- kitchen screen / number board / menu board: model `p_kiosk_display`, a wall point at screen centre height. A menu
  board can also be drawn straight onto an MLO's own screen: `size = vec2(width, height)` in metres (16:9), `coords` =
  the screen's centre + the heading it faces, no prop
- stations: `coords` is the origin of the station prop (the centre of the work surface for most; the left cup
  spot of the espresso and shake machine, the oil level of the fryer, the stone deck of the pizza oven, the top
  of the wok ring: see `INSTALL/PROPS.md`) and the heading the cook looks at. `props = true` spawns the station
  prop of that type; leave `props` out when your MLO already has a grill, a fryer and so on.
- storage: `prop = { model = 'p_rs_fridge', coords = vec4(...) }` adds the fridge.
- sinks and dish returns: `Config.Hygiene.places` in `config/hygiene.lua`, per restaurant: `sinks` (vec4: the top
  rim of the sink between the bowls + the heading the washer looks at; `sinkProps = true` spawns `p_rs_sink`),
  `dishReturns` (vec3) and optionally `dining` (centre and radius of the dining room).
- register: model `p_rs_register`, on the counter. Its screen looks away from the heading (at the employee), the
  customer stands on the other side within `Config.FrontRanges.customer`.
- counter slots (`counter`) and window shelf (`drive.shelf`): the spot on the counter where a tray / bag stands
  (place `p_rs_tray` there), about 50 cm apart.
- drive-thru: `drive.post` = model `p_rs_drive_speaker` on the ground, screen away from the heading (towards the
  lane); `drive.window` = a point on the lane where the car stops to collect.
- `furniture = { { model = ..., coords = vec4(...) } }` adds plain props (a counter under the register).
- NPC customers (`config/npc.lua`): every point is a standing player's position and heading (`/setup prop` or your
  coords tool): `entry` where they appear and leave, `order` facing the kiosk or register, `wait`, and `seats` (the
  point on the chair, tune the height by eye). NPC delivery addresses (`config/delivery.lua`): a vec4 at a door.
- The screen corners of the register and the order post are placeholders until the models are measured:
  `Config.ScreenQuads` in `config/main.lua`. The same goes for how the tray and bag sit in the hand (`Config.Carry`).

## Your own station types
A station type is one entry in `Config.Stations` (`config/kitchen.lua`): a `behaviour` (`heat`, `pour`, `cut` or
`stack`), its slots, camera, and what it makes. A second grill for fish, a juice bar, a pizza bench of its own:
copy a type, change the items, add `rs_station_<type>` and `rs_ui_hint_<type>` to the locales. No code.
The tool in the cook's hand is `tool` on the type (`Config.HandTools`).
A station that works in a way of its own (a lid, a gesture, a dressing spot) is a behaviour of its own in
`modules/kitchen/stations/<type>/` (the griddle, hot dog roller, panini press, taco line, kebab grill, donut fryer,
blender and topping bar are). `CONTRIBUTING.md` lists the hooks.

## Props
Every `visual.model` in `config/kitchen.lua` names a prop of `INSTALL/PROPS.md`. A model that is not streamed is
drawn as a flat coloured disc instead, so the script is playable without the custom props.

## For other scripts
```lua
AddEventHandler('p_restaurants/server/ordered', function(restaurant, number, source, total) end)
-- a station handed out a product (not fired for burnt food)
AddEventHandler('p_restaurants/server/cooked', function(source, restaurant, station, item, count, quality) end)
-- a station caught fire (`by` = who left it burning, may be nil) / the fire is out (`by` nil = it burnt out)
AddEventHandler('p_restaurants/server/stationFire', function(restaurant, station, coords, by) end)
AddEventHandler('p_restaurants/server/stationFireOut', function(restaurant, station, by) end)
-- something was eaten (metadata.plate = restaurant id when it was served on a plate)
AddEventHandler('p_restaurants/server/consumed', function(source, item, metadata, def) end)
-- a kitchen accident: kind = 'burnt' | 'spill' | 'mess'; a health inspection happened
AddEventHandler('p_restaurants/server/kitchenMess', function(source, restaurant, station, kind) end)
AddEventHandler('p_restaurants/server/inspected', function(restaurant, grade, score, closed) end)
-- cook levels, cleanliness, sounds
exports.p_restaurants:addXp(source, 'burgershot', 25)
local level = exports.p_restaurants:cookLevel(source, 'burgershot')
local grade, score = exports.p_restaurants:inspect('burgershot')     -- an inspection right now
local points = exports.p_restaurants:cleanliness('burgershot')
exports.p_restaurants:playSound('order_bell', coords)                -- server: for everyone nearby; client: for yourself
-- best-before metadata for ingredients your own shop or farm job hands out (nil for things that never spoil)
local metadata = exports.p_restaurants:freshMeta('raw_patty')
-- an order is packed / its dishes left the restaurant. order: n, items, sold, total, quality, packer, customer,
-- identifier, channel ('kiosk' | 'register' | 'drive' | ...), service ('eatin' | 'takeaway' | 'drive'), where
AddEventHandler('p_restaurants/server/orderReady', function(restaurant, order) end)
AddEventHandler('p_restaurants/server/orderDone', function(restaurant, order) end)
-- an order nobody pays for at a till (your delivery app, NPC customers): returns its number
local number = exports.p_restaurants:createOrder('burgershot', { { id = 'classic', qty = 2 } }, { channel = 'delivery' })
-- take it once it is ready: the player gets the dishes (leave the id out and they are simply gone)
exports.p_restaurants:completeOrder('burgershot', number, courierServerId)
-- an order nobody will come for: out of the book without events (pay the customer back yourself)
exports.p_restaurants:cancelOrder('burgershot', number)
```

### Delivery from a phone app
Client side, the simplest: open the delivery screen of this resource from your app's button.
```lua
exports.p_restaurants:openDelivery()
```
Server side, for an app with its own screens. Everything is checked as if the player ordered here (where they
stand, the menu, the prices, their money) and the delivery runs the same way. Rate-limit the calls in your app.
```lua
-- restaurants that deliver to where the player stands:
-- { { id, label, distance, fee, open, why = false | 'closed' | 'range', menu = { { id, label, price, was?, category, combo?, size? } },
--     categories, methods = { 'card', 'cash' }, maxItems }, ... }
local places = exports.p_restaurants:deliveryRestaurants(source)
-- order: cart = { { id = menu or meal id, qty = 1 } }, opts = { method = 'card' | 'cash', tip = 0, shown? = the total you
-- showed (the order is refused when the price changed meanwhile) }. Returns { ok, number, total } or { error } with
-- error = 'method' | 'too_many' | 'range' | 'closed' | 'cart' | 'funds' | 'failed'
local result = exports.p_restaurants:orderDelivery(source, 'burgershot', { { id = 'classic', qty = 2 } }, { method = 'card', tip = 10 })
-- the player's delivery on its way: { token, n, label, state = 'cooking' | 'ready' | 'out' | 'dropped', total } or false
local status = exports.p_restaurants:deliveryStatus(source)
```
The customer is told what happens by notifications; your app can listen to the client event
`p_restaurants/client/deliveryState` ({ state, n, label, ... }, state: ready, out, arrived, delivered, dropped, gone,
refunded, failed).

### Manager panel and ratings
```lua
exports.p_restaurants:openManager('burgershot')   -- client: the panel (the server checks the grade and the distance)
```
GlobalState `p_restaurants/ratings/<restaurant>` = `{ avg, count }`; `p_restaurants/menu/<restaurant>` = what the
managers changed (`{ prices, off, combos }`).

## Developer mode
`config/devmode.lua`: **turn it off on a live server.** With `enabled = true`, a player in one of `groups` (p_bridge's
permission check, on every framework) or with the ace `p_restaurants.dev` switches it on for
themselves with `/rsdev`. While it is on: stations use no ingredients, containers or oil (the tray shows everything), no job,
grade, level or station gate, free supplies, fires go out at once, plus `/rsdev order` and `/rsdev give`. Distances and the
anti-spam limits stay. A restart switches it off for everyone.

## Camera and animations
`Config.KitchenMotion` (`config/kitchen.lua`): how long the camera glides into and out of a station, how far it pans to a
slot, and the timing of every animation (placing, taking off, throwing away, flipping with the spatula, turning, tossing,
stacking, wrapping, the fryer basket, cups sliding under the nozzle). Pour stations have a `stream` (how the drink runs from
the nozzle: width, speed, foam, drips) and their containers a `visual.liquid` (the inside the drink rises in); the fryer's
`oil.stream` is the oil poured in when it is changed. All of it is drawn only within `distance` metres and costs nothing
while nothing moves.

## Testing alone
With developer mode on, `/rsdev lab` builds one of every station type around you (until the resource restarts):
cook every station without a restaurant, a job or ingredients.
