Config = {}

Config.Brand = 'LUX ROLEPLAY' -- Server name shown at the top left of the inventory

-- Default clothes layout. Players can change it in the inventory settings (gear icon next to ESC).
-- 'skeleton': body figure with connector lines
-- 'grid': diamond grid without the body
-- 'ped': the player's own character (only available after the ox_inventory edit described in README.md)
Config.ClothesStyle = 'skeleton'

-- Clothing slots shown in the CLOTHES panel.
-- prop: ped prop index, removed by clearing it (-1).
-- component: ped component index, removed by setting the drawable to the gender's off value.
-- anim: played while taking the piece off or putting it back on. flag defaults to 51 (upper body, can move).
Config.Clothing = {
    hat = {
        prop = 0,
        anim = { dict = 'mp_masks@standard_car@ds@', clip = 'put_on_mask', duration = 600 },
    },
    glasses = {
        prop = 1,
        anim = { dict = 'clothingspecs', clip = 'take_off', duration = 1400 },
    },
    watch = {
        prop = 6,
        anim = { dict = 'nmt_3_rcm-10', clip = 'cs_nigel_dual-10', duration = 1200 },
    },
    jacket = {
        component = 11,
        off = { male = 15, female = 15 },
        anim = { dict = 'clothingtie', clip = 'try_tie_neutral_a', duration = 1200 },
    },
    shirt = {
        component = 8,
        off = { male = 15, female = 14 },
        anim = { dict = 'clothingtie', clip = 'try_tie_negative_a', duration = 1200 },
    },
    vest = {
        component = 9,
        off = { male = 0, female = 0 },
        anim = { dict = 'clothingtie', clip = 'try_tie_negative_a', duration = 1200 },
    },
    gloves = {
        component = 3,
        off = { male = 15, female = 15 },
        anim = { dict = 'nmt_3_rcm-10', clip = 'cs_nigel_dual-10', duration = 1200 },
    },
    pants = {
        component = 4,
        off = { male = 61, female = 15 },
        anim = { dict = 're@construction', clip = 'out_of_breath', duration = 1300 },
    },
    shoes = {
        component = 6,
        off = { male = 34, female = 35 },
        anim = { dict = 'random@domestic', clip = 'pickup_low', duration = 1200, flag = 0 },
    },
}