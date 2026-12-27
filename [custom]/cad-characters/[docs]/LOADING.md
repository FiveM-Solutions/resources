# Loading screen

If you want the loading screen to work then change below lines in `fxmanifest.lua`

### FROM
```lua
-- loadscreen 'web/loading.html'
-- loadscreen_cursor 'yes'
-- loadscreen_manual_shutdown 'yes'
```

### TO
```lua
loadscreen 'web/loading.html'
loadscreen_cursor 'yes'
loadscreen_manual_shutdown 'yes'
```

## Configuring it

All loading screen settings live in **`config/loading.js`**.

It holds the server name/logo, theme + accent, overlays, slideshow images, social
links, progress stage labels, and the music tracks.

## Music player

The music player on the character selection screen reads the **same** file
(`showMusicPlayer`, `theme`, `accent`, `musics`), so tracks only have to be configured
once in `config/loading.js` and both screens stay in sync.

A streamable `url` is required for a track to actually play; `volume` is `0`-`1`.
