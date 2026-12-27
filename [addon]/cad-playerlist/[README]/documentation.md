# Playerlist / Scoreboard

A clean player list and scoreboard for FiveM. It shows online players, players who left recently, players near you and how many people are on duty for each job.

Full docs: https://bytecode-studios.gitbook.io/cadburry

## Features
- Modern UI with the Barlow Condensed font
- Search players by name or ID
- Ping signal bars, avatars from Discord or Steam, and a "You" tag on your own card
- Colors for staff and priority players
- Online, Recent and Nearby tabs
- Jobs tab with on duty counts
- Text above player heads (turns blue when they talk)
- Works with qbx_core, qb-core, ESX, ox_core or no framework

## Requirements
- [ox_lib](https://github.com/overextended/ox_lib)
- OneSync

## Install
1. Put `cad-playerlist` in your resources folder.
2. Add this to your `server.cfg` after `ox_lib` and your framework:
   ```
   ensure cad-playerlist
   ```
3. Set your options in `config/client.lua`, `config/server.lua` and `web/config.json`.
4. Restart the server.

Press **U** in game to open the list. Players can change the key in the game settings (Key Bindings > FiveM).

## config/client.lua
| Option | What it does |
| --- | --- |
| `Config.Keybind.key` | Key that opens the list |
| `Config.Keybind.toggle` | `true`: press to open and close. `false`: hold to keep open |
| `Config.ShowHeadText` | Show text above heads while the list is open |
| `Config.HeadText` | Size, font and colors of the head text |
| `Config.AnimationEnabled` | Play an emote while the list is open |
| `Config.DisableControls` | Block shooting and camera while the list is open |
| `Config.DisableMessages` | Hide the chat message after copying a player |

## config/server.lua
| Option | What it does |
| --- | --- |
| `Config.UseIdentifier` | `steam`, `discord`, `license` or `fivem` |
| `Config.SteamAPIKey` | Needed for Steam avatars |
| `Config.DiscordBotToken` | Needed for Discord avatars |
| `Config.MaxPlayers` | Server slots (read from `sv_maxclients`) |
| `Config.TextFormat` | Text shown in the list |
| `Config.TextOverHeadFormat` | Text shown above heads |
| `Config.Jobs` | Jobs shown in the Jobs tab |

### Text formats
| Format | Example |
| --- | --- |
| `identifier` | discord:123456789 |
| `name_identifier` | PlayerName (discord:123456789) |
| `name_ping` | PlayerName (45) |
| `name` | PlayerName |
| `id` | 1 |
| `character_name` | John Doe (character name from your framework) |
| `citizenid` | Character id from your framework |

### Jobs
The key must match the job name in your framework.
```lua
Config.Jobs = {
    police = { label = 'Police', icon = 'shield-halved', image = 'https://...', color = '#3b82f6' },
}
```
- `icon`: any free [Font Awesome](https://fontawesome.com/search?ic=free) icon name
- `image` and `color` are optional

Only on duty players are counted on qbx_core and qb-core.

### Player colors
Edit `GetPlayerColor` in `bridge/server.lua`. By default:
- Staff (ace `command` or `admin`) are red
- If `cad-queue` is running, police and ambulance priority get their own color

## web/config.json
Change the title, position, width, colors, texts and which tabs are shown. Every option is explained in [config-json.md](config-json.md).

## Editing the UI
The UI source is in `web-source`. After changing it, build it again:
```
cd web-source
npm install
npm run build
```
The build goes to the `web` folder. `web/config.json` is copied from `web-source/public/config.json`, so edit that one if you rebuild.

## Support
Discord: https://discord.gg/qxGPARNwNP
