# Character System

Identity, character selection and spawn system for FiveM, with a built in appearance
editor, animated loading screen and framework agnostic bridges.


## Features

**Loading screen**
- Optional themed loading screen with slideshow, social links and progress stages.
- Music player shared with the character selection screen, configured once in
  `config/loading.js`.


**Character selection**
- Localisation support (`en`, `es`, `fr` & `more`).
- Cinematic character scenes with per slot ped coords, camera framing and idle
  animations. Build new scenes in game with `/scenebuilder` and paste the exported
  block into `config/scenes.lua`.
- Optional animated intro sequence before the selection screen.
- Character creation form with configurable nationality list, minimum name length
  and job coloured badges.
- Optional character deletion, gated by config.

**Character slots**
- Default slot count per player plus permanent per identifier overrides.
- Temporary slots with an expiry in days.
- Discord role based slots, resolved through the Discord API with a cached lookup.
- Admin commands: `/slots_add`, `/slots_remove`, `/slots_get`.

**Spawn**
- Spawn locations grouped into categories, with optional per job restrictions.
- Last location spawning, forced last location on death, and an anti combat log
  window that pins reconnecting players to where they disconnected.
- Optional starting motel or apartment selection for new characters.
- Configurable spawn effect: post FX, sound and a particle burst at the spawn point.

**Appearance editor**
- Self contained clothing, barber, tattoo and plastic surgeon menus, styled to match
  the rest of the UI. No external clothing resource required when enabled.
- Ped model switching, heritage and head blend, twenty face feature sliders, head
  overlays, hair, components, props and tattoos.
- Store zones with blips and interaction points, per context section toggles and
  optional pricing through the inventory bridge.
- Outfit saving with a configurable cap per character.
- Component and drawable blacklists per gender.
- Thumbnail previews for every drawable, read from a local `preview/` pack. Generate one
  with the standalone [uz_AutoShot](https://uz-scripts.com/scripts/uz-autoshot) resource
  (same folder layout) or drop in an existing pack. Missing images fall back to numbered
  tiles.

**Logging**
- Discord webhook or `ox_lib` logging, selectable in `config/server.lua`.

## Requirements

| Resource | Purpose |
| --- | --- |
| [ox_lib](https://github.com/overextended/ox_lib) | callbacks, commands, locales |
| [oxmysql](https://github.com/overextended/oxmysql) | database access |
| [uz_AutoShot](https://uz-scripts.com/scripts/uz-autoshot) | optional, generates the clothing thumbnail pack |

Tables are created automatically on first start.

## Compatibility

Every integration is detected at runtime through the bridges in `bridge/`. Only the
resources you actually run are used, and nothing needs to be uncommented.

**Frameworks**
- qbx_core
- qb-core
- es_extended (ESX)

**Clothing** (used when `Config.Appearance.enabled = false`)
- illenium-appearance
- bl_appearance
- crm-appearance
- dx_clothing
- karma_clothing
- onex-creation
- qb-clothing
- rcore_clothing
- tgiann-clothing
- skinchanger / esx_skin

**Inventory**
- ox_inventory
- qb-inventory
- ps-inventory
- lj-inventory
- one_inventory

**Housing and properties**
- qbx_properties
- ps-housing
- qs-housing
- qb-houses
- bnl-housing
- vms_housing
- nolag_properties
- kartik-properties

**Motels and apartments**
- qb-apartments
- qbx_properties
- ps-housing
- snipe-motel
- vms_housing

## Installation

1. Ensure `ox_lib` and `oxmysql` start before this resource.
2. Drop `cad-characters` into your resources folder and add `ensure cad-characters`
   to your server config.
3. Configure the files in `config/` (see the Configuration table below).
4. To enable the loading screen, uncomment the `loadscreen` lines in `fxmanifest.lua`
   and edit `config/loading.js`.

## Configuration

| File | Contents |
| --- | --- |
| `config/shared.lua` | core toggles, starting coords, combat log and spawn flags |
| `config/ui.lua` | character UI: server name, logo, nationalities, job badges |
| `config/spawn.lua` | spawn locations, categories and the spawn effect |
| `config/appearance.lua` | appearance editor settings, components, props, blacklists |
| `config/tattoos.lua` | tattoo overlay list |
| `config/scenes.lua` | character selection scenes, ped and camera setup |
| `config/client.lua` | loadscreen shutdown, hidden spawn coords, minimum name length |
| `config/server.lua` | slots, Discord roles, starter items, logging, permissions |
| `config/loading.js` | loading screen and music player |

## Documentation

- [Clothing menu](%5Bdocs%5D/CLOTHING.md)
- [Loading screen](%5Bdocs%5D/LOADING.md)
- [Motels and apartments](%5Bdocs%5D/MOTELS.md)

## Support

Configuration lives entirely in the `config/` files above, no coding required. If you get
stuck, check the documentation links, else reach out on discord.
