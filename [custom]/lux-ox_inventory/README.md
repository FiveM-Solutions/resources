# LUX Inventory: Installation Guide

This package installs a new interface and extra features on top of ox_inventory without replacing it.
The server side (server.lua, hooks, anti-cheat changes) is **not touched at all**.

## Package contents

| Folder | Purpose |
| --- | --- |
| `lux-ox_inventory/` | Clothes panel, player settings, character preview and config. A separate resource. |
| `ox_inventory/web/build/` | The new inventory interface. Replaces the same folder in your own ox_inventory. |
| `optional/ox_inventory/client.lua` | Original ox_inventory 2.47.9 `client.lua` with the two optional edits from step 3 applied. |

## Requirements

- **ox_inventory 2.47.9** (the interface was built against this version; much older versions may not be compatible)
- **ox_lib**

## Installation

### 1. Replace the interface

1. Back up your own `ox_inventory/web/build` folder.
2. Copy the `ox_inventory/web/build` folder from this package into your `ox_inventory/web/` folder and overwrite the old one.

Only `web/build` changes. Your `data/items.lua`, `web/images` and every other file stay as they are.

### 2. Add the lux-ox_inventory resource

1. Put the `lux-ox_inventory` folder into your `resources` folder.
2. Add it to `server.cfg` **after** ox_inventory:

```cfg
ensure ox_lib
ensure ox_inventory
ensure lux-ox_inventory
```

> **Do not rename** the resource. The interface talks to it by the name `lux-ox_inventory`.

### 3. (Optional) ox_inventory client.lua edits

Everything works without these edits. They are only needed for two features:

- **Character preview (Ped mode).** Without the edit the **Ped** option is hidden automatically in the settings.
- **Item category** (the "Food", "Weapon" label on the right click card). Without the edit the category line is simply not shown.

Pick **one** of the two options below.

#### Option A: replace the file (unmodified ox_inventory 2.47.9 only)

If you never edited your `ox_inventory/client.lua`, copy `optional/ox_inventory/client.lua` from this package over your own. It is the original 2.47.9 file with only the two edits below applied.

> Do **not** use this option if you made your own changes to `client.lua` (anti-cheat, custom checks...). They would be lost. Use option B instead.

#### Option B: edit your own file

Open your `ox_inventory/client.lua` and replace these two parts.

**a) Ped mode:** replace the whole `canOpenInventory` function (near the top of the file) with:

```lua
local function canOpenInventory()
    if not PlayerData.loaded then
        return shared.info('cannot open inventory', '(player inventory has not loaded)')
    end

    if (IsPauseMenuActive() and not LocalPlayer.state.invPedPreview) or invOpen == nil then return end

    if invBusy or (currentWeapon?.timer or 0) > 0 then
        return shared.info('cannot open inventory', '(is busy)')
    end

    if PlayerData.dead or IsPedFatallyInjured(playerPed) then
        return shared.info('cannot open inventory', '(fatal injury)')
    end

    if PlayerData.cuffed or IsPedCuffed(playerPed) then
        return shared.info('cannot open inventory', '(cuffed)')
    end

    return true
end
```

The only changed line is the `IsPauseMenuActive()` check. If your function has extra checks of your own, keep them and only change that one line.

**b) Item category:** find the `ItemData[v.name] = {` block and replace it with:

```lua
ItemData[v.name] = {
    label = v.label,
    stack = v.stack,
    close = v.close,
    count = 0,
    description = v.description,
    buttons = buttons,
    ammoName = v.ammoname,
    image = v.client?.image,
    category = v.category or (v.weapon and 'Weapon') or (v.ammo and 'Ammo') or (v.component and 'Attachment')
}
```

#### Item categories

After the edit you can give your items a category in `data/items.lua`. Weapons, ammo and attachments get one automatically.

```lua
['burger'] = {
    label = 'Burger',
    category = 'Food',
    ...
},
```

> **Updating ox_inventory:** a new ox_inventory version replaces `client.lua` and removes these edits. The Ped option and categories then disappear until you apply option B again.

### 4. Restart the server

`restart ox_inventory` and `ensure lux-ox_inventory` are enough.

## Config (`lux-ox_inventory/shared/config.lua`)

| Option | Description |
| --- | --- |
| `Config.Brand` | Server name shown at the top left of the inventory. |
| `Config.ClothesStyle` | Default clothes panel layout: `'skeleton'`, `'grid'` or `'ped'`. Players can change it in their own settings. |
| `Config.Clothing` | Clothing slots: prop/component indexes, the values left on the character when a piece is removed, and animations. |

**Important:** the `off` values (what stays on the character when a piece is taken off) depend on your clothing pack. If the wrong piece shows up after removing pants or a shirt, put your own pack's "empty" drawable numbers here.

## Player settings

Opened with the gear icon next to the ESC button in the inventory:

- Clothes panel: on / off
- Clothes panel position: left / middle / right (locked to middle in Ped mode)
- Clothes layout: Skeleton / Grid / Ped
- Hotbar panel: on / off
- Color theme: preset colors or a color picker

Settings are saved on each player's own computer, nothing is sent to the server.

## Troubleshooting

**The clothes panel is empty, there is no server name at the top left, settings are not saved**
`lux-ox_inventory` is not started or it was renamed. Check the `ensure lux-ox_inventory` line and the folder name. If the folder name is wrong, a red warning is printed in the server console on startup.

**"ox_inventory is NOT using the LUX interface" warning in the server console**
The `web/build` copy from step 1 was not done or was copied into the wrong folder.

**The old inventory still shows up**
The `web/build` folder was not copied to the right place, or there are two copies of ox_inventory on the server. Clear the game cache and try again.

**The inventory closes immediately when Ped mode is selected**
The `client.lua` edit from step 3 was not made, or it was made on the wrong line. Restart `ox_inventory` first, then `lux-ox_inventory`.

**In Ped mode the character does not line up perfectly with the lines**
The character is drawn inside the game's own menu, so its position can shift by a few pixels depending on GTA's display and safe zone settings. It is aligned for 16:9 screens.