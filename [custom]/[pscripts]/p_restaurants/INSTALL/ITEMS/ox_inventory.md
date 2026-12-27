# ox_inventory

Paste the snippet below inside `ox_inventory/data/items.lua` (inside the `return { ... }` table).

> **Important:** keep these items exactly as written: no `consume` field (not even `consume = 0`) and no `client`/`server` export blocks. ox_inventory skips the framework usable-item callback for any item that has `consume` set, so the dishes would silently stop being eatable.

Items marked "cooked" carry their quality in the metadata, so pieces of different quality do not stack with each other. That is intended.

```lua
['burger_bun'] = {
    label = 'Burger bun',
    weight = 60,
    stack = true,
    close = true,
    description = 'A soft bun, cut in half.',
},

['raw_patty'] = {
    label = 'Raw beef patty',
    weight = 120,
    stack = true,
    close = true,
    description = 'Goes on the grill.',
},

['grilled_patty'] = {
    label = 'Grilled beef patty',
    weight = 110,
    stack = true,
    close = true,
    description = 'Straight off the grill.',
},

['raw_bacon'] = {
    label = 'Raw bacon',
    weight = 40,
    stack = true,
    close = true,
    description = 'Goes on the grill.',
},

['grilled_bacon'] = {
    label = 'Grilled bacon',
    weight = 30,
    stack = true,
    close = true,
    description = 'Crispy bacon strips.',
},

['raw_chicken_fillet'] = {
    label = 'Raw chicken fillet',
    weight = 130,
    stack = true,
    close = true,
    description = 'Breaded, goes in the fryer.',
},

['fried_chicken_fillet'] = {
    label = 'Fried chicken fillet',
    weight = 120,
    stack = true,
    close = true,
    description = 'Crispy chicken fillet.',
},

['cheese_slice'] = {
    label = 'Cheese slice',
    weight = 20,
    stack = true,
    close = true,
    description = 'A slice of cheddar.',
},

['lettuce_head'] = {
    label = 'Lettuce',
    weight = 300,
    stack = true,
    close = true,
    description = 'A whole head. Cut it on the board.',
},

['lettuce_leaf'] = {
    label = 'Lettuce leaf',
    weight = 15,
    stack = true,
    close = true,
    description = 'A crisp leaf.',
},

['tomato'] = {
    label = 'Tomato',
    weight = 120,
    stack = true,
    close = true,
    description = 'Cut it on the board.',
},

['tomato_slice'] = {
    label = 'Tomato slice',
    weight = 25,
    stack = true,
    close = true,
    description = 'A slice of tomato.',
},

['onion'] = {
    label = 'Onion',
    weight = 110,
    stack = true,
    close = true,
    description = 'Cut it on the board.',
},

['onion_slice'] = {
    label = 'Onion slice',
    weight = 20,
    stack = true,
    close = true,
    description = 'Rings of onion.',
},

['pickle_slice'] = {
    label = 'Pickle slices',
    weight = 15,
    stack = true,
    close = true,
    description = 'A few slices of pickle.',
},

['burger_sauce'] = {
    label = 'Burger sauce',
    weight = 400,
    stack = true,
    close = true,
    description = 'A squeeze bottle of house sauce. It is not used up.',
},

['frozen_fries'] = {
    label = 'Frozen fries',
    weight = 150,
    stack = true,
    close = true,
    description = 'One portion, goes in the fryer.',
},

['paper_cup'] = {
    label = 'Paper cup',
    weight = 10,
    stack = true,
    close = true,
    description = 'An empty cup with a lid.',
},

['classic_burger'] = {
    label = 'Classic Burger',
    weight = 320,
    stack = true,
    close = true,
    description = 'Beef, lettuce, tomato.',
},

['cheese_burger'] = {
    label = 'Cheeseburger',
    weight = 330,
    stack = true,
    close = true,
    description = 'Beef, cheese, pickles, onion.',
},

['double_burger'] = {
    label = 'Double Bacon Burger',
    weight = 480,
    stack = true,
    close = true,
    description = 'Double beef, double cheese, bacon.',
},

['chicken_burger'] = {
    label = 'Chicken Burger',
    weight = 330,
    stack = true,
    close = true,
    description = 'Crispy chicken, salad.',
},

['portion_fries'] = {
    label = 'Fries',
    weight = 150,
    stack = true,
    close = true,
    description = 'A portion of fries.',
},

['cup_cola'] = {
    label = 'eCola',
    weight = 350,
    stack = true,
    close = true,
    description = 'A cup of eCola.',
},

['cup_sprunk'] = {
    label = 'Sprunk',
    weight = 350,
    stack = true,
    close = true,
    description = 'A cup of Sprunk.',
},

['cup_orange'] = {
    label = 'Orang-O-Tang',
    weight = 350,
    stack = true,
    close = true,
    description = 'A cup of orange soda.',
},

['cup_cola_light'] = {
    label = 'eCola Light',
    weight = 350,
    stack = true,
    close = true,
    description = 'A cup of eCola Light, no sugar.',
},

['burnt_food'] = {
    label = 'Burnt food',
    weight = 100,
    stack = true,
    close = true,
    description = 'Somebody forgot about it.',
},

['food_mess'] = {
    label = 'Kitchen accident',
    weight = 200,
    stack = true,
    close = true,
    description = 'It matches no recipe.',
},

['coffee_cup'] = {
    label = 'Coffee cup',
    weight = 15,
    stack = true,
    close = true,
    description = 'An empty takeaway cup with a lid.',
},

['milk'] = {
    label = 'Milk',
    weight = 250,
    stack = true,
    close = true,
    description = 'A carton of milk. One makes one latte.',
},

['espresso'] = {
    label = 'Espresso',
    weight = 120,
    stack = true,
    close = true,
    description = 'A short, strong coffee.',
},

['latte'] = {
    label = 'Latte',
    weight = 300,
    stack = true,
    close = true,
    description = 'Espresso with steamed milk.',
},

['shake_cup'] = {
    label = 'Shake cup',
    weight = 15,
    stack = true,
    close = true,
    description = 'An empty shake cup with a dome lid.',
},

['wafer_cone'] = {
    label = 'Wafer cone',
    weight = 10,
    stack = true,
    close = true,
    description = 'An empty cone for soft serve.',
},

['shake_vanilla'] = {
    label = 'Vanilla shake',
    weight = 380,
    stack = true,
    close = true,
    description = 'A thick vanilla shake.',
},

['shake_strawberry'] = {
    label = 'Strawberry shake',
    weight = 380,
    stack = true,
    close = true,
    description = 'A thick strawberry shake.',
},

['icecream_vanilla'] = {
    label = 'Vanilla cone',
    weight = 120,
    stack = true,
    close = true,
    description = 'Vanilla soft serve in a cone.',
},

['icecream_strawberry'] = {
    label = 'Strawberry cone',
    weight = 120,
    stack = true,
    close = true,
    description = 'Strawberry soft serve in a cone.',
},

['pizza_dough'] = {
    label = 'Pizza dough',
    weight = 250,
    stack = true,
    close = true,
    description = 'A ball of dough, enough for one pizza.',
},

['pizza_sauce'] = {
    label = 'Tomato sauce',
    weight = 500,
    stack = true,
    close = true,
    description = 'A bottle of pizza sauce. It is not used up.',
},

['grated_cheese'] = {
    label = 'Grated cheese',
    weight = 80,
    stack = true,
    close = true,
    description = 'A handful of grated mozzarella.',
},

['pepperoni_stick'] = {
    label = 'Pepperoni',
    weight = 200,
    stack = true,
    close = true,
    description = 'A whole stick. Cut it on the board.',
},

['pepperoni'] = {
    label = 'Pepperoni slices',
    weight = 40,
    stack = true,
    close = true,
    description = 'Enough slices for one pizza.',
},

['pizza_box'] = {
    label = 'Pizza box',
    weight = 60,
    stack = true,
    close = true,
    description = 'An empty pizza box.',
},

['raw_pizza_margherita'] = {
    label = 'Raw Margherita',
    weight = 380,
    stack = true,
    close = true,
    description = 'Goes in the pizza oven.',
},

['raw_pizza_pepperoni'] = {
    label = 'Raw Pepperoni pizza',
    weight = 420,
    stack = true,
    close = true,
    description = 'Goes in the pizza oven.',
},

['pizza_margherita'] = {
    label = 'Pizza Margherita',
    weight = 420,
    stack = true,
    close = true,
    description = 'Tomato sauce and cheese, in a box.',
},

['pizza_pepperoni'] = {
    label = 'Pizza Pepperoni',
    weight = 460,
    stack = true,
    close = true,
    description = 'Tomato sauce, cheese and pepperoni, in a box.',
},

['noodles'] = {
    label = 'Noodles',
    weight = 120,
    stack = true,
    close = true,
    description = 'A portion of fresh noodles for the wok.',
},

['wok_vegetables'] = {
    label = 'Wok vegetables',
    weight = 120,
    stack = true,
    close = true,
    description = 'A portion of cut vegetables for the wok.',
},

['chicken_strips'] = {
    label = 'Chicken strips',
    weight = 130,
    stack = true,
    close = true,
    description = 'Raw chicken, cut for the wok.',
},

['soy_sauce'] = {
    label = 'Soy sauce',
    weight = 400,
    stack = true,
    close = true,
    description = 'A bottle of soy sauce. It is not used up.',
},

['noodle_box'] = {
    label = 'Noodle box',
    weight = 20,
    stack = true,
    close = true,
    description = 'An empty noodle box with chopsticks.',
},

['noodle_box_chicken'] = {
    label = 'Chicken noodles',
    weight = 380,
    stack = true,
    close = true,
    description = 'Stir-fried noodles with chicken.',
},

['noodle_box_veg'] = {
    label = 'Vegetable noodles',
    weight = 350,
    stack = true,
    close = true,
    description = 'Stir-fried noodles with vegetables.',
},

['spaghetti'] = {
    label = 'Spaghetti',
    weight = 120,
    stack = true,
    close = true,
    description = 'A portion of spaghetti for the wok.',
},

['pasta_sauce'] = {
    label = 'Tomato pasta sauce',
    weight = 120,
    stack = true,
    close = true,
    description = 'Tomato sauce for pasta.',
},

['pasta_plate'] = {
    label = 'Pasta plate',
    weight = 40,
    stack = true,
    close = true,
    description = 'An empty plate for pasta.',
},

['pasta_pomodoro'] = {
    label = 'Spaghetti pomodoro',
    weight = 350,
    stack = true,
    close = true,
    description = 'Spaghetti with tomato sauce.',
},

['pasta_chicken'] = {
    label = 'Chicken spaghetti',
    weight = 400,
    stack = true,
    close = true,
    description = 'Spaghetti with chicken and tomato sauce.',
},

['fryer_oil'] = {
    label = 'Frying oil',
    weight = 9000,
    stack = true,
    close = true,
    description = 'A 10 l jug. Changes the oil of one fryer.',
},

['dirty_plate'] = {
    label = 'Dirty plate',
    weight = 400,
    stack = true,
    close = true,
    description = 'It belongs at the dish return.',
},

-- expansion 1: fryer and grill extras, griddle, hot dog roller, panini press
['frozen_nuggets'] = {
    label = 'Frozen nuggets',
    weight = 150,
    stack = true,
    close = true,
    description = 'Six breaded nuggets. Go in the fryer.',
},

['frozen_onion_rings'] = {
    label = 'Frozen onion rings',
    weight = 140,
    stack = true,
    close = true,
    description = 'One portion. Goes in the fryer.',
},

['frozen_mozza_sticks'] = {
    label = 'Frozen mozzarella sticks',
    weight = 140,
    stack = true,
    close = true,
    description = 'One portion. Goes in the fryer.',
},

['raw_wings'] = {
    label = 'Raw chicken wings',
    weight = 200,
    stack = true,
    close = true,
    description = 'One portion. Goes in the fryer.',
},

['raw_chicken_breast'] = {
    label = 'Raw chicken breast',
    weight = 150,
    stack = true,
    close = true,
    description = 'Goes on the grill.',
},

['veggie_patty'] = {
    label = 'Veggie patty',
    weight = 110,
    stack = true,
    close = true,
    description = 'Goes on the grill.',
},

['egg'] = {
    label = 'Egg',
    weight = 60,
    stack = true,
    close = true,
    description = 'Crack it onto the griddle.',
},

['pancake_batter'] = {
    label = 'Pancake batter',
    weight = 120,
    stack = true,
    close = true,
    description = 'Enough for one pancake. Pour it on the griddle.',
},

['frozen_hash_brown'] = {
    label = 'Frozen hash brown',
    weight = 80,
    stack = true,
    close = true,
    description = 'Goes on the griddle.',
},

['raw_sausage_patty'] = {
    label = 'Raw sausage patty',
    weight = 70,
    stack = true,
    close = true,
    description = 'Goes on the griddle.',
},

['english_muffin'] = {
    label = 'English muffin',
    weight = 60,
    stack = true,
    close = true,
    description = 'Split, for a breakfast muffin.',
},

['raw_sausage'] = {
    label = 'Raw sausage',
    weight = 70,
    stack = true,
    close = true,
    description = 'Goes on the hot dog roller.',
},

['hotdog_bun'] = {
    label = 'Hot dog bun',
    weight = 50,
    stack = true,
    close = true,
    description = 'A long split bun.',
},

['sandwich_bread'] = {
    label = 'Sandwich bread',
    weight = 80,
    stack = true,
    close = true,
    description = 'Two slices for a panini.',
},

['ham_slice'] = {
    label = 'Ham',
    weight = 40,
    stack = true,
    close = true,
    description = 'A few slices for a panini.',
},

['mozzarella'] = {
    label = 'Mozzarella',
    weight = 50,
    stack = true,
    close = true,
    description = 'Sliced, for a panini.',
},

['mustard'] = {
    label = 'Mustard',
    weight = 400,
    stack = true,
    close = true,
    description = 'A squeeze bottle. It is not used up.',
},

['ketchup'] = {
    label = 'Ketchup',
    weight = 400,
    stack = true,
    close = true,
    description = 'A squeeze bottle. It is not used up.',
},

['nuggets'] = {
    label = 'Nuggets',
    weight = 130,
    stack = true,
    close = true,
    description = 'Six, fresh out of the fryer. Box them on the board.',
},

['onion_rings'] = {
    label = 'Onion rings',
    weight = 120,
    stack = true,
    close = true,
    description = 'Fresh out of the fryer. Cup them on the board.',
},

['mozza_sticks'] = {
    label = 'Mozzarella sticks',
    weight = 120,
    stack = true,
    close = true,
    description = 'Fresh out of the fryer. Cup them on the board.',
},

['wings'] = {
    label = 'Chicken wings',
    weight = 180,
    stack = true,
    close = true,
    description = 'Fresh out of the fryer. Cup them on the board.',
},

['grilled_chicken_breast'] = {
    label = 'Grilled chicken breast',
    weight = 140,
    stack = true,
    close = true,
    description = 'Straight off the grill.',
},

['grilled_veggie_patty'] = {
    label = 'Grilled veggie patty',
    weight = 100,
    stack = true,
    close = true,
    description = 'Straight off the grill.',
},

['fried_egg'] = {
    label = 'Fried egg',
    weight = 55,
    stack = true,
    close = true,
    description = 'Straight off the griddle.',
},

['pancakes'] = {
    label = 'Pancake',
    weight = 90,
    stack = true,
    close = true,
    description = 'One pancake off the griddle. Three make a plate.',
},

['hash_brown'] = {
    label = 'Hash brown',
    weight = 75,
    stack = true,
    close = true,
    description = 'Straight off the griddle.',
},

['sausage_patty'] = {
    label = 'Sausage patty',
    weight = 65,
    stack = true,
    close = true,
    description = 'Straight off the griddle.',
},

['roasted_sausage'] = {
    label = 'Roasted sausage',
    weight = 65,
    stack = true,
    close = true,
    description = 'Off the roller, ready for a bun.',
},

['raw_panini_ham'] = {
    label = 'Raw ham panini',
    weight = 220,
    stack = true,
    close = true,
    description = 'Goes in the panini press.',
},

['raw_panini_caprese'] = {
    label = 'Raw caprese panini',
    weight = 220,
    stack = true,
    close = true,
    description = 'Goes in the panini press.',
},

['chicken_burger_grilled'] = {
    label = 'Grilled Chicken Burger',
    weight = 260,
    stack = true,
    close = true,
    description = 'Grilled chicken breast, lettuce, tomato.',
},

['veggie_burger'] = {
    label = 'Veggie Burger',
    weight = 240,
    stack = true,
    close = true,
    description = 'Veggie patty, lettuce, tomato, onion.',
},

['nugget_box'] = {
    label = 'Nuggets (6)',
    weight = 150,
    stack = true,
    close = true,
    description = 'Six crispy nuggets in a box.',
},

['onion_ring_cup'] = {
    label = 'Onion Rings',
    weight = 130,
    stack = true,
    close = true,
    description = 'Crispy onion rings in a cup.',
},

['mozza_cup'] = {
    label = 'Mozzarella Sticks',
    weight = 130,
    stack = true,
    close = true,
    description = 'Molten mozzarella sticks in a cup.',
},

['wings_cup'] = {
    label = 'Chicken Wings',
    weight = 200,
    stack = true,
    close = true,
    description = 'Crispy chicken wings in a cup.',
},

['breakfast_muffin'] = {
    label = 'Breakfast Muffin',
    weight = 180,
    stack = true,
    close = true,
    description = 'Sausage, egg and cheese in an English muffin.',
},

['pancake_plate'] = {
    label = 'Pancakes',
    weight = 300,
    stack = true,
    close = true,
    description = 'Three pancakes with syrup.',
},

['hash_brown_bag'] = {
    label = 'Hash Brown',
    weight = 80,
    stack = true,
    close = true,
    description = 'A crispy hash brown in a paper bag.',
},

['hotdog'] = {
    label = 'Hot Dog',
    weight = 160,
    stack = true,
    close = true,
    description = 'A roasted sausage in a bun, with sauce.',
},

['panini_ham'] = {
    label = 'Ham Panini',
    weight = 210,
    stack = true,
    close = true,
    description = 'Toasted, with ham and mozzarella.',
},

['panini_caprese'] = {
    label = 'Caprese Panini',
    weight = 200,
    stack = true,
    close = true,
    description = 'Toasted, with mozzarella and tomato.',
},

-- expansion 2: taco line, kebab grill, donut fryer, blender, topping bar
['tortilla'] = {
    label = 'Tortilla',
    weight = 50,
    stack = true,
    close = true,
    description = 'A flour tortilla. Warm it on the plancha.',
},

['taco_meat'] = {
    label = 'Taco meat',
    weight = 120,
    stack = true,
    close = true,
    description = 'Seasoned minced beef for the bain-marie.',
},

['rice'] = {
    label = 'Rice',
    weight = 120,
    stack = true,
    close = true,
    description = 'Mexican rice, one spoonful.',
},

['beans'] = {
    label = 'Beans',
    weight = 120,
    stack = true,
    close = true,
    description = 'Refried beans, one spoonful.',
},

['salsa'] = {
    label = 'Salsa',
    weight = 80,
    stack = true,
    close = true,
    description = 'Tomato salsa, one spoonful.',
},

['sour_cream'] = {
    label = 'Sour cream',
    weight = 80,
    stack = true,
    close = true,
    description = 'One spoonful.',
},

['jalapenos'] = {
    label = 'Jalapenos',
    weight = 50,
    stack = true,
    close = true,
    description = 'Sliced, for nachos.',
},

['cheese_sauce'] = {
    label = 'Cheese sauce',
    weight = 150,
    stack = true,
    close = true,
    description = 'Warm cheese sauce for one tray of nachos.',
},

['tortilla_chips'] = {
    label = 'Tortilla chips',
    weight = 100,
    stack = true,
    close = true,
    description = 'A bag of chips for one tray of nachos.',
},

['kebab_meat'] = {
    label = 'Kebab meat cone',
    weight = 3500,
    stack = true,
    close = true,
    description = 'A whole cone for the vertical spit.',
},

['pita'] = {
    label = 'Pita',
    weight = 70,
    stack = true,
    close = true,
    description = 'A flat bread for a kebab wrap.',
},

['garlic_sauce'] = {
    label = 'Garlic sauce',
    weight = 400,
    stack = true,
    close = true,
    description = 'A squeeze bottle. It is not used up.',
},

['donut_dough'] = {
    label = 'Donut dough',
    weight = 60,
    stack = true,
    close = true,
    description = 'One dough ring. Goes in the donut fryer.',
},

['glaze'] = {
    label = 'Glaze',
    weight = 60,
    stack = true,
    close = true,
    description = 'Enough to dip one donut.',
},

['chocolate_dip'] = {
    label = 'Chocolate dip',
    weight = 60,
    stack = true,
    close = true,
    description = 'Enough to dip one donut.',
},

['sprinkles'] = {
    label = 'Sprinkles',
    weight = 200,
    stack = true,
    close = true,
    description = 'A shaker. It is not used up at the fryer.',
},

['strawberry'] = {
    label = 'Strawberries',
    weight = 80,
    stack = true,
    close = true,
    description = 'A handful for the blender.',
},

['banana'] = {
    label = 'Banana',
    weight = 120,
    stack = true,
    close = true,
    description = 'Sliced, for the blender.',
},

['mango'] = {
    label = 'Mango',
    weight = 120,
    stack = true,
    close = true,
    description = 'Cubed, for the blender.',
},

['berries'] = {
    label = 'Berries',
    weight = 80,
    stack = true,
    close = true,
    description = 'A handful of mixed berries.',
},

['yogurt'] = {
    label = 'Yogurt',
    weight = 150,
    stack = true,
    close = true,
    description = 'One cup, for a smoothie.',
},

['chocolate_sauce'] = {
    label = 'Chocolate sauce',
    weight = 600,
    stack = true,
    close = true,
    description = 'A pump bottle for the topping bar. It is not used up.',
},

['caramel_sauce'] = {
    label = 'Caramel sauce',
    weight = 600,
    stack = true,
    close = true,
    description = 'A pump bottle for the topping bar. It is not used up.',
},

['strawberry_sauce'] = {
    label = 'Strawberry sauce',
    weight = 600,
    stack = true,
    close = true,
    description = 'A pump bottle for the topping bar. It is not used up.',
},

['cookie_crumbs'] = {
    label = 'Cookie crumbs',
    weight = 60,
    stack = true,
    close = true,
    description = 'One portion of topping.',
},

['candy_bits'] = {
    label = 'Candy bits',
    weight = 60,
    stack = true,
    close = true,
    description = 'One portion of topping.',
},

['nuts'] = {
    label = 'Chopped nuts',
    weight = 60,
    stack = true,
    close = true,
    description = 'One portion of topping.',
},

['sundae_cup'] = {
    label = 'Sundae cup',
    weight = 10,
    stack = true,
    close = true,
    description = 'An empty paper cup for soft serve.',
},

['smoothie_cup'] = {
    label = 'Smoothie cup',
    weight = 15,
    stack = true,
    close = true,
    description = 'An empty cup with a lid and a straw.',
},

['warm_tortilla'] = {
    label = 'Warm tortilla',
    weight = 50,
    stack = true,
    close = true,
    description = 'Off the plancha, ready to fill.',
},

['kebab_shavings'] = {
    label = 'Kebab meat',
    weight = 150,
    stack = true,
    close = true,
    description = 'One serving, sliced off the spit.',
},

['donut_plain'] = {
    label = 'Plain donut',
    weight = 70,
    stack = true,
    close = true,
    description = 'Fried, ready to dip.',
},

['soft_serve_cup'] = {
    label = 'Soft serve cup',
    weight = 150,
    stack = true,
    close = true,
    description = 'Soft serve from the machine, for the topping bar.',
},

['taco'] = {
    label = 'Taco',
    weight = 150,
    stack = true,
    close = true,
    description = 'Taco meat, cheese, salsa and lettuce.',
},

['burrito'] = {
    label = 'Burrito',
    weight = 380,
    stack = true,
    close = true,
    description = 'Rice, beans, meat, cheese and sour cream, rolled.',
},

['nachos'] = {
    label = 'Nachos',
    weight = 260,
    stack = true,
    close = true,
    description = 'Tortilla chips with cheese sauce and jalapenos.',
},

['kebab_wrap'] = {
    label = 'Kebab Wrap',
    weight = 330,
    stack = true,
    close = true,
    description = 'Kebab meat, lettuce, tomato and garlic sauce in a pita.',
},

['donut_glazed'] = {
    label = 'Glazed Donut',
    weight = 90,
    stack = true,
    close = true,
    description = 'A fresh donut with a sugar glaze.',
},

['donut_chocolate'] = {
    label = 'Chocolate Donut',
    weight = 95,
    stack = true,
    close = true,
    description = 'A fresh donut dipped in chocolate.',
},

['donut_sprinkles'] = {
    label = 'Sprinkle Donut',
    weight = 100,
    stack = true,
    close = true,
    description = 'A dipped donut with sprinkles.',
},

['smoothie_strawberry'] = {
    label = 'Strawberry Smoothie',
    weight = 400,
    stack = true,
    close = true,
    description = 'Strawberry, banana and yogurt.',
},

['smoothie_mango'] = {
    label = 'Mango Smoothie',
    weight = 400,
    stack = true,
    close = true,
    description = 'Mango, banana and yogurt.',
},

['smoothie_berry'] = {
    label = 'Berry Smoothie',
    weight = 400,
    stack = true,
    close = true,
    description = 'Berries, strawberry and yogurt.',
},

['sundae_chocolate'] = {
    label = 'Chocolate Sundae',
    weight = 200,
    stack = true,
    close = true,
    description = 'Soft serve with chocolate sauce.',
},

['sundae_caramel'] = {
    label = 'Caramel Sundae',
    weight = 200,
    stack = true,
    close = true,
    description = 'Soft serve with caramel sauce.',
},

['sundae_strawberry'] = {
    label = 'Strawberry Sundae',
    weight = 200,
    stack = true,
    close = true,
    description = 'Soft serve with strawberry sauce.',
},

['swirl_cookie'] = {
    label = 'Cookie Swirl',
    weight = 220,
    stack = true,
    close = true,
    description = 'Soft serve mixed with cookie crumbs.',
},

['swirl_candy'] = {
    label = 'Candy Swirl',
    weight = 220,
    stack = true,
    close = true,
    description = 'Soft serve mixed with candy bits.',
},

```

Item icons: put a 256 x 256 transparent PNG named like the item (`classic_burger.png`, ...) in the images folder of your inventory. The kiosk and the kitchen tray show these pictures.

## Freshness
Ingredients ordered at the storage get a best-before date in their metadata (`expires`, shown as a line in the
description). Do **not** add ox_inventory's own `degrade` / `decay` to these items: p_restaurants reads its own date.
Stacks with different dates do not merge; deliveries within `Config.Freshness.bucket` minutes share one date.

## Fire extinguisher
Putting out a kitchen fire uses the stock `WEAPON_FIREEXTINGUISHER` item of ox_inventory. Nothing to add.

## Manager panel, ratings, delivery, NPC customers
No new items. A delivery hands the customer the dishes of the order (the menu's items, with their quality), exactly
as the pickup point would. The bag on the driver's back is a prop (`p_rs_delivery_bag`), not an item. NPC customers
take their food without any item changing hands.

## Staff tablet (config/staff.lua)
One item, used from the inventory (every employee of a restaurant can open it):

```lua
['restaurant_tablet'] = {
    label = 'Restaurant tablet',
    weight = 600,
    stack = false,
    close = true,
    description = 'Orders, deliveries, storage, reports and the staff chat.',
},
```

The tips jar, shifts, roles, daily reports, machine wear, prep bins and the training need no items.

## Pager (Config.Pager, config/main.lua)
Handed to a player who orders at a kiosk or the register, taken back by itself when the order is handed out:

```lua
['restaurant_pager'] = {
    label = 'Restaurant pager',
    weight = 150,
    stack = false,
    close = true,
    description = 'Buzzes when your order is ready.',
},
```
