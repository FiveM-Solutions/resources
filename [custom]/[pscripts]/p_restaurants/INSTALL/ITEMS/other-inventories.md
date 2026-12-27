# Other inventories

p_restaurants works with every inventory p_bridge supports. The dishes and ingredients are plain items, so any inventory that lets you add an item with a name, a label, a weight and an image will do.

| Inventory | Use |
|---|---|
| `ox_inventory` (also Qbox, ox_core, ND Core) | `ox_inventory.md` |
| `qb-inventory`, `jpr-inventory` | `qb-inventory.md` |
| `ps-inventory` | `ps-inventory.md` |
| `qs-inventory` | `qs-inventory.md` |
| `core_inventory` | `core_inventory.md` |
| `ak47_inventory` | `ak47_inventory.md` |
| `ak47_qb_inventory` | `ak47_qb_inventory.md` |
| ESX default inventory, or any inventory that reads the ESX `items` table | `esx-database.md` |
| `tgiann-inventory`, `origen_inventory`, `codem-inventory`, `one_inventory`, `jaksam_inventory`, `S-inventory`, `hex_4_inventory` | see below |

## The others
Add the items the way that inventory's own documentation describes, and use the data from `qb-inventory.md` (QB layout) or `ox_inventory.md` (ox layout): `name`, `label`, `weight` and `description` are the same in both. Put `INSTALL/IMAGES/*.png` where that inventory keeps the images of its default items.

Two rules for every inventory:
- Do not add `consume` (not even `consume = 0`), `client` or `server` use handlers to these items. The dishes are eaten through p_restaurants.
- Keep the item names exactly as they are. Recipes, the menu and the stations refer to them.

Need a ready file for another inventory? Ask on our Discord.
