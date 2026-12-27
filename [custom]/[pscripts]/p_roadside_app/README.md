# Roadside – LB Phone app (p_mechanic)

The Roadside app for LB Phone. Players call a mechanic and follow the call, while mechanics answer calls from the phone.
Customers can also see their repairs, sign estimates, pay invoices and book visits.
All of it is driven by p_mechanic's roadside callbacks (`modules/dispatch`, `modules/customerapp`).

## Install

1. Put the resource next to `lb-phone`, `ox_lib` and `p_mechanic`, then `ensure p_roadside_app` after them.
2. Set the options you want in `config.lua`:
   - `Config.DefaultApp`: installed on every phone, or offered in the App Store.
   - `Config.Lang`: language for the app's name, store text and notifications.
   - `Config.Notifications`: whether and how notifications are sent.
3. The built page is in `ui/dist`, so nothing has to be built to run it.

## Changing the app

```
cd ui
npm i
npm run dev     # browser preview with fake data on http://localhost:3000
npm run build   # type check + build into ui/dist
```

The preview has a toolbar to switch between mechanic and customer, dark and light, and English and Polish.
It can also simulate a new roadside call.
To work inside the game, switch the two `ui_page` lines in `fxmanifest.lua` and restart the resource.

Translations are in `locale/*.lua`. Inside, the app follows the phone's language and falls back to `Config.Lang`.
