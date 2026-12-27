# UI redesign notes

Work in progress. Nothing is committed yet. `web/` is already rebuilt with all of this.

## Done

**Look and feel (all in-game screens)**
- Font is Geist on in-game screens (Geist Mono for coords), Inter as fallback.
- Dark panels with thin borders, blue only for main actions and selections.
- Removed glows, shimmer, italic uppercase text and "sci-fi" wording.
- Shared styles live in `web-source/src/index.css` (`ui-panel`, `ui-btn-*`, `ui-input`, `ui-kbd`).
- No background blur on in-game panels. FiveM draws it as a black box.

**Character select**
- Left: bigger server logo and name, then the character list (with empty "New character" slots).
- Middle: empty, so the ped stays fully visible.
- Camera rotate/zoom controls removed, along with `CameraControls.tsx`, the `controlCamera` NUI callback
  in `modules/characters/client.lua` and the `ui.rotate_*` / `ui.zoom_*` text keys.
- Right: music player on top, selected character details and Play button at the bottom.
- Keys: Up/Down to switch, Enter to play.
- Locked characters show a red notice with the unlock timer.
- Create form and delete dialog restyled.
- New file `CharacterList.tsx`. Removed `CharacterCarousel.tsx` and `CharacterCard.tsx`.

**Spawn picker**
- Server name top left. Bottom: big location name with the "Spawn here" button right beside it, category chips, scrolling location cards.
- No overall background or screen shading. Instead every block has its own dark fill, like the character list rows:
  location title with Spawn button, chips, cards, arrows and key hints.
- Server logo and name top left have no box and use the same bigger size as character select.
  (A text shadow alone was not readable over bright ground in game.)
- Keys: Left/Right (or A/D) to browse, Enter or double-click to spawn.

**Scene builder**
- Progress bar for 4 steps: name, hidden spot, ped slots, intro cameras.
- Numbered sections that turn green when done, with short hints.
- Clearer slot editor. Reset asks for a second click.

**Clothing menu (all shops, creation, barber, tattoo, surgeon)**
- One 560px panel on the left: shop name and close button, text tabs across the top, then the content.
- Q / E or the small arrows at both ends of the tab bar switch tabs (the next and previous tab names show at the bottom of the panel).
- Heritage, Features, Appearance, Clothing and Accessories all use the same layout: a column of tiles on the left
  (icon and name, a small dot when something is set), the selected tile's editor on the right.
  - Picture tiles (parents, hair, overlays, clothing): number inputs on top, the picture grid fills the rest.
    The grid loads 60 pictures at a time and adds more as you scroll down. Typing a number jumps straight to it.
  - Hair and colored overlays have a "Color and opacity" bar between the inputs and the grid. It is closed by default and shows the current
    color and opacity. Click it to open the sliders and swatches (up to 45% of the panel height, scrolls past that). It closes again when you switch tile, tab or reopen the menu.
    Overlays without a color just show the opacity slider. Overlay opacity and color only show when a style other than None is picked.
  - Slider tiles (Resemblance, each Features group, Eyes): a scrolling list of sliders or swatches.
- Heritage: Father, Mother (with the chosen parent's name under the tile), Resemblance.
- Features: one tile per group (Nose, Brows, Cheeks, Eyes, Lips, Jaw, Chin, Neck), each with a "Reset group" button.
  If the Lua side sends no groups, all sliders show under one "Features" tile.
- Appearance: Hair, Eyes (freemode peds only), then one tile per head overlay.
- Picking a tile also moves the camera to that tile's camera. Opening a tab uses its first tile's camera.
- Lua config: `Config.AppearanceFeatureGroups` (id, label, camera), a `group` on each face feature and an optional `camera` on head overlays (default `head`).
  Clothing and accessory slots already had a `camera`, it is now used.
- Footer: Randomize and Reset as plain text, Confirm button on the right. Cancel is the X (or Esc).
- Camera controls are a small column on the right edge (framing, turn, zoom, "Drag to turn").
- Flat look: white for selections, blue only for Confirm, no icons on tabs, no boxes around every control.
- Tattoos have checkboxes. Outfit delete button shows on hover.
- New text keys `appearance.drag_rotate`, `appearance.reset_group` and `appearance.color_opacity`.
- Debug menu has a "Clothing Menu" button with sample data for the browser preview.

**Music player (character menu only)**
- New simpler look with a progress bar instead of the waveform.

**Notifications**
- Shown at the top center, so they no longer cover the music player.
- Same flat dark card as the menus, with a small colored icon and a close button.
- At most 3 at once. A new one pushes out the oldest.
- A thin line along the bottom shows the time left. Hovering pauses it.

**Loading screens**
- Connect loading screen: old layout and old music player, only the font changed to Inter.
- Intro loader (before character select): simplified, shows logo, status text and a step bar.

**Text**
- New keys added to `locales/en.json`, `es.json`, `fr.json`.
- Some English text reworded to be plainer (delete dialog, spawning message).

## To check in-game

- Black box behind the scene builder is gone.
- Panels do not cover the ped at your resolution.
- Up/Down/Enter on character select, Left/Right/Enter on spawn.
- Spawn chips, cards and Left/Right move the spawn camera. Text is readable over bright areas.
- Scene builder free-cam captures and the Walk / F1 toggle.
- Geist font loads (falls back to Inter, then a system font, if offline).
- Clothing menu: panel and camera column do not cover the ped.
- Clothing menu: drag on empty space still turns the ped, Enter saves, Esc cancels, Q/E switch tabs.

## Open questions

- Revert the intro loader too, or keep the new one?
- Translate the scene builder text (English only right now)?
- Make panels larger on 1080p if they feel small?
- Bring back Space to pause music on the loading screen?

## Before committing

- `.claude/launch.json` is a new local file for the browser preview. Delete it or keep it out of the commit.
- Rebuild with `npm run build` in `web-source` if anything changes.
