# Props to model

The script draws everything as coloured discs until a model is set (`visual.model` in `config/kitchen.lua`,
`props` of a station in `config/restaurants.lua`). Rules for every prop:

- origin where the script places it: station props at the centre of the work surface, food props at their bottom centre
- Y+ points away from the cook
- no pure white (255, 255, 255) in textures: it glows in game. Keep light colours a little grey
- embedded collision only on station props; food props need none

| # | Model name | What it is | Used by | Notes |
|---|---|---|---|---|
| 1 | `p_rs_grill` | Flat-top griddle, 4 cooking zones | grill station | Surface about 1.2 x 0.5 m. Zones 30 cm apart, matching `Config.Stations.grill.slots` |
| 2 | `p_rs_fryer` | Twin-basket fryer | fryer station | Origin at oil level between the baskets, baskets 36 cm apart |
| 3 | `p_rs_fryer_basket` | Fryer basket, empty | fryer | Separate so it can be lifted out later |
| 4 | `p_rs_soda_fountain` | 3-nozzle drink dispenser with drip tray | drinks station | Nozzles 20 cm apart. A flat panel above each nozzle for the drink logo (own texture slot) |
| 5 | `p_rs_cutting_board` | Cutting board | cutting station | About 40 x 28 cm |
| 6 | `p_rs_knife` | Chef's knife | cutting | For the hand, origin at the grip |
| 7 | `p_rs_wrap_station` | Assembly board with two wrapping papers | board station | Two marked spots 30 cm apart |
| 8 | `p_rs_pass_shelf` | Heated pass shelf with a ticket rail | pass | Flat quad on the rail for a ticket texture |
| 9 | `p_rs_recipe_holder` | Stand with a recipe card | all stations | Flat quad about 15 x 20 cm for a live page, own texture slot |
| 10 | `p_rs_patty_raw` | Raw beef patty | grill, state `raw` | Same size for all three states |
| 11 | `p_rs_patty_done` | Grilled patty with grill marks | grill `done`, board layer | 11 cm across, 2 cm high |
| 12 | `p_rs_patty_burnt` | Burnt patty | grill `burnt` | |
| 13 | `p_rs_bacon_raw` | Raw bacon strips | grill `raw` | |
| 14 | `p_rs_bacon_done` | Crispy bacon strips | grill `done`, board layer | 0.7 cm high |
| 15 | `p_rs_bacon_burnt` | Burnt bacon | grill `burnt` | |
| 16 | `p_rs_bun_bottom` | Bottom half of a bun | board layer | 12 cm across, 2.2 cm high |
| 17 | `p_rs_bun_top` | Top half with sesame | board layer | 3 cm high |
| 18 | `p_rs_cheese` | Cheese slice, corners hanging | board layer | 0.5 cm high |
| 19 | `p_rs_lettuce_leaf` | Lettuce leaf | board layer | 0.8 cm high |
| 20 | `p_rs_tomato_slice` | Two tomato slices | board layer | 0.8 cm high |
| 21 | `p_rs_onion_slice` | Onion rings | board layer | 0.6 cm high |
| 22 | `p_rs_pickles` | Three pickle slices | board layer | 0.5 cm high |
| 23 | `p_rs_sauce` | Sauce swirl | board layer | 0.3 cm high |
| 24 | `p_rs_chicken_raw` | Breaded raw fillet | fryer `raw` | |
| 25 | `p_rs_chicken_done` | Fried fillet | fryer `done`, board layer | 2.4 cm high |
| 26 | `p_rs_chicken_burnt` | Burnt fillet | fryer `burnt` | |
| 27 | `p_rs_fries_raw` | Pale fries in a basket | fryer `raw` | Fits `p_rs_fryer_basket` |
| 28 | `p_rs_fries_done` | Golden fries in a basket | fryer `done` | |
| 29 | `p_rs_fries_burnt` | Dark fries in a basket | fryer `burnt` | |
| 30 | `p_rs_tomato` | Whole tomato | cutting | |
| 31 | `p_rs_onion` | Whole onion | cutting | |
| 32 | `p_rs_lettuce` | Lettuce head | cutting | |
| 33 | `p_rs_cup` | Empty paper cup | drinks | 12 cm high, 7 cm across |
| 34 | `p_rs_cup_full` | Cup with lid and straw | eating animation, pickup | One texture per drink |
| 35 | `p_rs_fries_box` | Fries in a carton | eating animation, pickup | |
| 36 | `p_rs_burger_wrapped` | Burger in wrapping paper | board (finished), eating | |
| 37 | `p_rs_burger_box` | Burger box, closed | pickup | Logo on its own texture slot |
| 38 | `p_rs_bag` | Paper takeaway bag, closed | pickup, carried in hand | Logo on its own texture slot |
| 39 | `p_rs_tray` | Tray | pickup, carried with both hands | 45 x 30 cm |
| 40 | `p_rs_spatula` | Spatula | grill, in the hand | |
| 41 | `p_rs_tongs` | Tongs | fryer, in the hand | |
| 42 | `p_rs_sauce_bottle` | Squeeze bottle | board, in the hand | |
| 43 | `p_rs_heat_lamp` | Heat lamp over the pass | decoration | |
| 44 | `p_rs_ingredient_bin` | Steel ingredient container | decoration at the board | Six in a row look right |
| 45 | `p_rs_fridge` | Upright kitchen fridge | storage | Door as a separate part |
| 48 | `p_rs_coffee_machine` | Two-group espresso machine | coffee station | Origin on the drip tray under the left group; cup spots at x = 0 and 0.22 |
| 49 | `p_rs_coffee_cup` | Takeaway coffee cup | coffee | 11 cm high |
| 50 | `p_rs_shake_machine` | Shake / soft-serve machine, two levers | shake station | Origin at the left cup spot; spots at x = 0 and 0.2 |
| 51 | `p_rs_shake_cup` | Shake cup with dome lid | shake | 14 cm high |
| 52 | `p_rs_icecream_cone` | Soft serve in a wafer cone | shake | Origin at the tip of the cone |
| 53 | `p_rs_pizza_oven` | Counter-top deck oven | pizza_oven station | Origin = pizza spot on the deck, mouth to -Y |
| 54 | `p_rs_pizza_raw` / `_done` / `_burnt` | 30 cm pizza | pizza oven, finished stack on the board | One set for every pizza |
| 55 | `p_rs_pizza_box` | Closed pizza box | pickup | |
| 56 | `p_rs_pizza_peel` | Pizza peel | pizza oven, in the hand | |
| 57 | `p_rs_wok_burner` | Wok burner | wok station | Origin = centre of the ring top |
| 58 | `p_rs_wok` | Wok | wok (stands on the slot) | Origin = lowest point of the bowl |
| 59 | `p_rs_wok_food_raw` / `_done` / `_burnt` | Stir-fry in the wok | wok | |
| 60 | `p_rs_noodle_box` | Noodle box | pickup | |
| 61 | `p_rs_oil_jug` | Jug of frying oil | fryer oil change, in the hand | |
| 62 | `p_rs_register` | Cash register with a touch screen | registers | Screen 30 x 20 cm facing -Y; its corners go into `Config.ScreenQuads.register` |
| 63 | `p_rs_drive_speaker` | Drive-thru order post | drive-thru | Screen 32 x 18 cm facing -Y; corners in `Config.ScreenQuads.drive` |
| 64 | `p_rs_sink` | Counter-top double sink with tap | sinks (`Config.Hygiene.places`, `sinkProps = true`) | Origin = centre of the top rim between the bowls; the plate lies in the left bowl (`Config.Hygiene.sink.plate`) |
| 65 | `p_rs_plate_dirty` / `p_rs_plate_clean` | Dinner plate, 26 cm | dirty plates left by guests, the plate in the sink | Stock stand-in while not streamed: `prop_cs_plate_01` |
| 66 | `p_rs_delivery_bag` | Insulated delivery backpack, 40 x 40 x 42 cm | on the back of a driver with a delivery (`Config.Delivery.bag`) | Origin bottom centre. Attached to the spine (bone 24818) at placeholder `pos` / `rot`: tune them in game. Stock stand-in while not streamed: `p_michael_backpack_s` |
| 67 | `p_rs_sponge` | Kitchen sponge, yellow foam on a green scourer, 9.6 x 6.4 x 3.6 cm | wiping a station (`Config.Hygiene.wipe.model`) | Origin = centre of the bottom (scourer) face, no collision. Fallback `prop_sponge_01`, else a drawn yellow block |
| 46 | `p_kiosk` | Self-order kiosk | kiosks | Done |
| 47 | `p_kiosk_display` | Wall screen | kitchen screen, number board | Done |

Hand tools (`Config.HandTools` in `config/kitchen.lua`) are attached to the right hand at the prop's origin; `pos`
and `rot` there are zero until they are tuned in game for the finished models.
