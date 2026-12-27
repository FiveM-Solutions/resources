# 📻 Kael Radio - Complete Architecture & Voice Integration Guide (A to Z)

A comprehensive reference manual detailing the architecture of `kael_radio`, its deep integration with `pma-voice`, file relationships, dual prop system, channel permissions, inventory/battery setups, authentic TokoVOIP click audio, and server configuration.

---

## 📑 Table of Contents
1. [System Architecture & Data Flow](#1-system-architecture--data-flow)
2. [File-by-File Dependency Map](#2-file-by-file-dependency-map)
3. [Deep pma-voice Integration & TokoVOIP Audio](#3-deep-pma-voice-integration--tokovoip-audio)
4. [Dual Prop & Animation Systems](#4-dual-prop--animation-systems)
5. [Channel Permissions & Access Control](#5-channel-permissions--access-control)
6. [Inventory, Battery & Metadata System (ox_inventory)](#6-inventory-battery--metadata-system-ox_inventory)
7. [Server Setup & server.cfg Startup Order](#7-server-setup--servercfg-startup-order)
8. [Commands & Keybinds](#8-commands--keybinds)
9. [Troubleshooting & FAQs](#9-troubleshooting--faqs)

---

## 1. System Architecture & Data Flow

FiveM voice and radio communication operates across **two distinct layers**:

```
+-------------------------------------------------------------+
|                         PLAYER / UI                         |
+-------------------------------------------------------------+
         |                                           |
  (Open UI & Frequency Select)             (Push-To-Talk / Speaking)
         v                                           v
+------------------+                       +------------------+
|    kael_radio    |  --- exports/events-> |    pma-voice     |
+------------------+                       +------------------+
| - Tactical NUI   |                       | - Voice Routing  |
| - Frequency Hub  |                       | - TokoVOIP Clicks|
| - Channel Access |                       | - Hand-to-Ear    |
| - Hand Prop (UI) |                       | - Ear Radio Prop |
| - Battery Logic  |                       | - Transmit State |
+------------------+                       +------------------+
```

1. **`kael_radio` (Control Plane / UI Layer):**
   - Renders the tactical handheld NUI device on screen.
   - Enforces channel permissions (Police, EMS, Gangs, Job Grades, On-Duty state).
   - Manages battery levels, frequency presets, and the live handheld prop when the UI is visible.
   - Communicates frequency changes to `pma-voice`.

2. **`pma-voice` (Audio Engine / Transmission Layer):**
   - Transmits encrypted Mumble audio between players subscribed to the same frequency.
   - Handles the push-to-talk key mapping (`+radiotalk`).
   - Plays authentic TokoVOIP mic clicks on start and release (`tokovoip_click_on.ogg` / `tokovoip_click_off.ogg`).
   - Plays the hand-to-ear talk animation (`random@arrests` -> `generic_radio_enter`).
   - Spawns and attaches the radio prop directly into the raised hand next to the ear.

---

## 2. File-by-File Dependency Map

### 📂 Inside `[voice]/kael_radio/`:

| File | Depends On | Purpose & Responsibility |
|---|---|---|
| `config.lua` | Root Config | Master configuration (`Config.Framework = 'qbox'`, `Config.Inventory.system = 'ox'`, `Config.Voice.system = 'pma-voice'`, default volume 80). |
| `client/voice.lua` | `pma-voice` | Voice provider abstraction layer. Invokes `pma-voice` exports (`setRadioChannel`, `getRadioVolume`) and listens to radio active events. |
| `client/radio.lua` | NUI + `client/voice.lua` | Core radio state management, frequency tuning, power toggle, and UI open/close routines. |
| `client/prop.lua` | GTA V Ped Bone | Spawns the handheld radio prop when viewing the UI; contains the live `/radioprop` calibration tool. |
| `client/nui.lua` | `html/` UI Pages | Bridge between the JavaScript NUI interface and client-side Lua handlers. |
| `client/main.lua` | Framework & Exports | Handles client lifecycle, keybinds, and exports (`OpenRadio`, `rechargeRadio`, `JoinRadio`). |
| `server/radio.lua` | Framework Bridge | Validates server-side channel permissions, handles player connections/disconnections, and broadcasts roster updates. |
| `server/battery.lua` | `battery.json` | Calculates battery consumption over time, persists charges to disk, and processes `/rechargeradio`. |
| `server/main.lua` | Framework & Exports | Handles server bootstrap, usable item registrations, `rechargeRadio` export, and `kael_radio:server:recharge` net event. |
| `bridge/qbox.lua` | `qbx_core` | Adapter for QBox framework; fetches jobs, duty states, gangs, citizen IDs, and inventory methods. |

---

## 3. Deep pma-voice Integration & TokoVOIP Audio

### A. Frequency Subscription Flow
When a player dials a channel inside the radio UI (e.g. `1.0 MHz`):
1. `kael_radio/client/radio.lua` validates permissions with `server/radio.lua`.
2. Once authorized, `kael_radio/client/voice.lua` executes:
   ```lua
   exports['pma-voice']:setRadioChannel(channel)
   ```
3. `pma-voice` immediately syncs channel status to the NUI (`voice.radioChannel`) and adds the player's Mumble client to the matching target voice room on the server.

### B. Push-to-Talk (Transmission) Flow
1. The player presses their push-to-talk key (default: `Left Alt` / `LMENU`).
2. FiveM triggers the `+radiotalk` command inside `[voice]/pma-voice/client/module/radio.lua`:
   - **TokoVOIP Click Audio:** Triggers `playMicClicks(true)` playing authentic `tokovoip_click_on.ogg` at **100% volume (`1.0`)**.
   - **Hand-to-Ear Gesture:** Loads animation dict `random@arrests` and triggers `generic_radio_enter`.
   - **Prop Attachment:** Creates `prop_cs_hand_radio` and mounts it onto Left Hand Bone `60309` right beside the ped's ear.
   - **Audio Stream:** Flags the player as talking over radio and broadcasts voice to everyone tuned into the frequency.
3. Upon releasing the key, `-radiotalk` executes:
   - Deletes the ear prop cleanly (`deleteRadioProp`).
   - Triggers `playMicClicks(false)` playing `tokovoip_click_off.ogg` at **100% volume (`1.0`)**.
   - Halts the animation task.

### C. TokoVOIP Audio Files Configuration
In `[voice]/pma-voice/ui/`, the click audio files are configured as:
- `mic_click_on.ogg` & `tokovoip_click_on.ogg` (8,197 bytes - authentic TokoVOIP on click)
- `mic_click_off.ogg` & `tokovoip_click_off.ogg` (7,153 bytes - authentic TokoVOIP off click)
- `pma-voice/client/init/main.lua` plays them with `volume = 1.0` so both click sounds are crisp, clear, and loud.

---

## 4. Dual Prop & Animation Systems

The system uses **two independent props and animations** designed for two distinct scenarios:

```
[Scenario A: UI Open]                  [Scenario B: Talking on Radio]
Hold radio in front of chest            Hold radio up to the ear
Controlled by: kael_radio               Controlled by: pma-voice
Bone: 57005 (Right Hand)                Bone: 60309 (Left Hand)
```

### 1. The UI Inspection Prop (`kael_radio/config.lua`)
- **When Active:** While the player has the radio screen open on their display.
- **Animation:** `cellphone@` -> `cellphone_text_read_base` (right hand held in front of chest).
- **Bone & Offsets:**
  ```lua
  Config.Prop = {
      enabled = true,
      model = 'prop_cs_hand_radio',
      bone = 57005,                   -- SKEL_R_Hand (Right Hand)
      offset = vec3(0.14, 0.01, -0.02),
      rotation = vec3(110.0, 120.0, -15.0),
      rotationOrder = 2,
  }
  ```
- **Live In-Game Adjuster:** Type `/radioprop` in chat to open a live slider menu to modify X, Y, Z offsets and rotations in real-time.

### 2. The Speaking/Transmit Prop (`pma-voice/client/module/radio.lua`)
- **When Active:** While holding the Push-to-Talk radio key.
- **Animation:** `random@arrests` -> `generic_radio_enter` (raised arm with hand at the ear).
- **Bone & Offsets:**
  ```lua
  local boneIndex = GetPedBoneIndex(ped, 60309) -- PH_L_Hand (Left Hand)
  AttachEntityToEntity(
      radioPropObj, ped, boneIndex,
      0.056, 0.047, 0.011,
      -43.83, 164.67, -7.56,
      true, true, false, true, 1, true
  )
  ```
- **Auto Cleanup:** Automatically detaches and deletes when releasing the talk key, on player death, when entering vehicles with disabled anims, when toggling animations off via `toggleRadioAnim`, or when the resource stops.

---

## 5. Channel Permissions & Access Control

Restricted frequencies are declared in `kael_radio/config.lua` under `Config.Channels`:

```lua
Config.Channels = {
    -- Channels 1.00 through 1.99 restricted to Police, Sheriff, & EMS
    [1]   = { label = 'LSPD TAC #1',  jobs = { 'police', 'sheriff', 'ambulance' }, minGrade = 0, requireDuty = true, emergency = true },
    [2]   = { label = 'LSPD TAC #2',  jobs = { 'police', 'sheriff' }, minGrade = 1, requireDuty = true, emergency = true },
    [3]   = { label = 'LSPD Command', jobs = { 'police', 'sheriff' }, minGrade = 3, requireDuty = true, emergency = true },
    [4]   = { label = 'EMS Primary',  jobs = { 'ambulance' }, minGrade = 0, requireDuty = true, emergency = true },
    [5]   = { label = 'EMS TAC #2',   jobs = { 'ambulance' }, minGrade = 1, requireDuty = true, emergency = true },
    [6]   = { label = 'Fire Dispatch',jobs = { 'fire', 'ambulance' }, minGrade = 0, requireDuty = true, emergency = true },
    [7]   = { label = 'State Police', jobs = { 'state', 'police' }, minGrade = 2, requireDuty = true, emergency = true },
    [8]   = { label = 'LSPD Air #1',  jobs = { 'police', 'sheriff' }, minGrade = 2, requireDuty = true, emergency = true },
    [9]   = { label = 'LSPD Air #2',  jobs = { 'police', 'sheriff' }, minGrade = 2, requireDuty = true, emergency = true },
    [10]  = { label = 'High Command', jobs = { 'police', 'sheriff', 'ambulance' }, minGrade = 4, requireDuty = true, emergency = true },
    [155.10] = { label = 'Police Dispatch', jobs = { 'police', 'sheriff', 'state' }, minGrade = 0, requireDuty = true, emergency = true },
    [420] = { label = 'Ballas CH#1', gangs = { 'ballas' } },
    [421] = { label = 'LostMC CH#1', gangs = { 'lostmc' } },
    [422] = { label = 'Vagos CH#1',  gangs = { 'vagos' } },
}
```

> **Note:** Any frequency not listed in `Config.Channels` behaves as an open public channel accessible by any civilian.

---

## 6. Inventory, Battery & Metadata System (ox_inventory)

The server is integrated with **`ox_inventory`**:

### A. Items in `ox_inventory/data/items.lua`
```lua
['radio'] = {
    label = 'Radio',
    weight = 1000,
    stack = false,
    allowArmed = true,
    client = {
        export = 'kael_radio.OpenRadio'
    }
},

['radiocell'] = {
    label = 'Radio Battery Cell',
    weight = 200,
    stack = true,
    close = true,
    client = {
        export = 'kael_radio.rechargeRadio'
    }
},
```
- **Radio Device:** Double-clicking or using `radio` in the inventory calls `exports['kael_radio']:OpenRadio()`.
- **Battery Cell:** Using `radiocell` in the inventory or typing `/rechargeradio` recharges the radio to 100% and consumes 1 cell.
- **Item Image:** `ox_inventory/web/images/radiocell.png` provides an inventory UI icon for the cell.

### B. Battery Configuration (`config.lua`)
```lua
Config.Battery = {
    enabled = true,
    drain = 1,                      -- Percentage drained per cycle
    interval = 1,                   -- Drain interval in minutes
    drainWhileDisconnected = false, -- Only drain while connected to a channel
    saveInterval = 5,               -- Minutes between database autosaves
}
```
- When battery reaches 0%, the radio automatically disconnects from voice channels.
- Run `/rechargeradio` while holding a `radiocell` in your inventory to restore 100% charge.

---

## 7. Server Setup & server.cfg Startup Order

Configure your **`server.cfg`** as follows:

```cfg
# -------------------------------------------------------------
# 1. pma-voice Convars (Must be placed before starting resources)
# -------------------------------------------------------------
setr voice_useNativeAudio 1
setr voice_useSendingRangeOnly 1
setr voice_enableRadios 1
setr voice_enableRadioAnim 1
setr voice_defaultRadio "LMENU"
setr voice_enableSubmix 1

# -------------------------------------------------------------
# 2. Resource Startup Order (pma-voice MUST start first)
# -------------------------------------------------------------
ensure ox_lib
ensure oxmysql
ensure qbx_core
ensure ox_inventory

ensure pma-voice
ensure kael_radio
```

---

## 8. Commands & Keybinds

| Command | Permission | Description |
|---|---|---|
| `/radio` | Everyone | Opens or closes the radio UI. |
| `/radioprop` | Everyone / Admin | Opens live in-game slider to calibrate the UI radio prop position. |
| `/rechargeradio` | Everyone | Consumes a `radiocell` to recharge the currently active radio. |
| `/remradiodata` | Everyone | Resets personal saved radio settings and theme preferences. |

### Default Key Mappings (Customizable in FiveM Key Bindings)
- **Open Radio UI:** `=` (Equals) or use `radio` item in inventory.
- **Radio Push-to-Talk:** `Left Alt` (LMENU) or `Caps Lock`
- **Next Frequency:** `.` (Period)
- **Previous Frequency:** `,` (Comma)

---

## 9. Troubleshooting & FAQs

### Q: Why do I hear no mic click sound when speaking on the radio?
- Verify `Config.Voice.micClicks = true` in `kael_radio/config.lua`.
- If you previously disabled clicks in your personal settings, open the Radio UI -> Settings -> Toggle **Mic Clicks** to ON.
- Audio files `mic_click_on.ogg` and `mic_click_off.ogg` in `[voice]/pma-voice/ui/` are configured to play at `volume = 1.0`.

### Q: Why does the radio prop or animation not trigger when pressing push-to-talk?
- You must be actively connected to a frequency (`channel > 0`). If disconnected, the talk key does nothing.
- The animation will not trigger if your ped is dead (`isDead` state is true) or shooting.

### Q: How do I reload changes made to configs or scripts?
Run the following commands in your server console or F8 menu:
```bash
restart pma-voice
restart kael_radio
```
*(After restarting, reconnect to your frequency once to re-sync voice rooms).*
