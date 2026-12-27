# Prison yard jobs

![Studio render of the streamed yard props](prison-yard.png)

The three jobs appear in the existing prison job menu when prison work is enabled. The included `prompts-prison` map has eight yard stations. For another prison map, add the same job IDs under `jobLocations`, or place points in the prison creator. A `vec4` fixes the position and heading of the front of a station. Leave room for the player on that side and clear space above for the camera.

| Job ID | Interaction | Test at the first mapped point |
| --- | --- | --- |
| `plates` | Drag a blank into the die, hold the button and release inside the pressure band, roll over each raised character, then stack the plate. | `/prisondev point plates 1 1` |
| `garden` | Dig at the markers, drag the seedlings into the holes, hold to water each one and drag the harvest into the tray. | `/prisondev point garden 1 1` |
| `carwash` | Apply foam to each panel, scrub back and forth and rinse each panel. The car is local, locked and removed with the station. | `/prisondev point carwash 1 1` |

The commands above are for admins and move the character to the test point. Change the last argument to 2 or 3 for higher difficulties. Use `/prisondev stop` to leave a test. Test rounds do not pay, change sentences or supply produce.

## Configuration

- In `modules/prison/config.lua`, set pay per stop, cooldown and sentence reduction per shift in `PrisonJobs.defaultJobs`. The shipped settings use five stops.
- One confirmed garden stop supplies one shared batch. The server persists batches in resource KVP under `prison:gardenBatches`. The default capacity is 50. A full store still allows garden work.
- A kitchen shift starting with prep or soup reserves one available batch. It prioritizes compatible fresh vegetables and consumes the batch after that stop succeeds. Pantry ingredients keep kitchen work available with no harvest. No inventory items or database migration are needed.
- The wash uses `PrisonJobs.world.washVehicle`. Leave about 7 × 4 m of clear floor for the default sedan. Check bonnet, roof and boot targets after changing the vehicle.
- Deploy the client and server scripts, map, locales, rebuilt web UI, manifest and stream files together. When updating a running server, run `refresh` before `restart p_policejob` so FiveM picks up the new client script and asset dictionary. Schedule that restart between shifts.

