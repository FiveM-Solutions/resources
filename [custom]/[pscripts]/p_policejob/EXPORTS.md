# p_policejob - Exports Reference

Complete reference of every export exposed by `p_policejob`, grouped by module.

- **Side** - where the export runs. Call **Client** exports from client scripts and **Server** exports from server scripts.
- ✨ marks exports added in the latest update.

### How to call

```lua
-- Server example: write a ticket from another resource (e.g. an MDT)
local record = exports['p_policejob']:createTicket({
    citizenName  = 'John Doe',
    citizenId    = 'char1:abc123',
    violations   = { { id = 'speeding' }, { id = 'no_insurance' } },
    vehiclePlate = 'ABC1234',
    issuedBy     = 'Officer Smith',
})

-- Client example: open the ticket UI
exports['p_policejob']:openTickets()
```

> Item-handler exports (used by `ox_inventory` `server.exports` hooks such as `body_cam`,
> `breathalyzer`, `photo`, `drug_test_kit`, `tracking_vehicle`, `handcuffs`) are listed at the
> end for completeness - they are wired up internally and are not meant for general use.

---

## New exports (Dec 2026)

| Side | Export | Returns | What |
| --- | --- | --- | --- |
| client | ✨ `confiscateItems(targetId)` | - | Opens the "confiscate to evidence" picker for a nearby suspect. |
| client | ✨ `getHandsUpPose()` | `'basic' \| 'kneel' \| 'head' \| 'lie' \| nil` | Current surrender pose. |
| client | ✨ `useVehiclePA()` | - | Toggles the vehicle PA (Config.Megaphone.VehiclePA). |
| client | ✨ `pickUnit()` | - | Opens the callsign / status picker (Config.GPS.units). |
| client | ✨ `PickBandZone(targetId)` | - | Opens the house-arrest radius picker. |
| server | ✨ `setUnit(playerId, callsign?, status?)` | `boolean` | Sets an officer's callsign and status. |
| server | ✨ `getUnit(playerId)` | `{ callsign, status }` | |
| server | ✨ `SetBandZone(officerId, targetId, radius)` | `boolean` | Radius 0 clears the zone. |

| client | ✨ `openPayTickets()` | - | Lets the player pay their own unpaid tickets (`Config.Tickets.SelfPay`). |
| server | ✨ `payTicket(playerId, ticketId)` | `boolean` | Pays one ticket from the player's money. |
| server | ✨ `getUnpaidTickets(citizenId)` | `table[]` | Unpaid tickets of a citizen. |
| server | ✨ `postBolo(data)` | `id?` | Posts a BOLO from another script (`{ kind = 'person'\|'vehicle', reason, name? (person), plate? (vehicle) }`). |
| server | ✨ `ImpoundEntity(entity, opts?)` | `boolean` | Impounds an owned vehicle entity (`opts.reason`, `opts.price`, `opts.hours`, `opts.officerName`). |
| client | ✨ `openEvidenceAudit()` | - | Evidence audit list (bags out too long / not touched for days). |
| client | ✨ `openPhotoGallery()` | - | Camera photo gallery (`Config.Camera.GalleryCommand`). |
| client | ✨ `QuickChangeOutfit()` | - | Quick outfit change inside a station (`Config.Wardrobe.QuickChange`). |
| client | ✨ `openLockerMenu()` | - | Locker menu: own locker, shared lockers, access list. |
| client | ✨ `openSceneTemplates()` | - | Scene templates (roadblock, crime scene...) placed in one go. |
| client/server | ✨ `IsOnDuty()` / `GetDutyStatus()` | `boolean` | Also answered under the qb/qbx/esx/wasabi police resource names (compat). |

Player state bags set by these features: `handsUpPose`, `callsign`, `unitStatus`, `pjDivingSuit`, `pjWaterAt`; vehicle state bag `pjDriven` (warm engines in thermal).

---

## Server events

Listen with `AddEventHandler` in a server script. They fire after the action is done on the server, so the data can be trusted.

| Event | Arguments | When |
| --- | --- | --- |
| ✨ `p_policejob:cuffChanged` | `{ playerId, officer?, cuffed, type?, forced? }` | A player is cuffed or uncuffed (`forced` = export, admin `/uncuff`, prison or persisted cuffs). |
| ✨ `p_policejob:jailed` | `{ playerId, identifier, officer?, minutes, reason, communityService }` | A player is sent to prison or community service. |
| ✨ `p_policejob:tackled` | `{ playerId, officer }` | A tackle went through. |
| ✨ `p_policejob:itemsConfiscated` | `{ playerId, officer, items = {{ name, label, count, metadata }}, bag }` | Items were seized during a search (see `Config.Interactions.Confiscate`). |
| ✨ `p_policejob:bandTampered` | `{ playerId, identifier, cut, coords }` | Someone tried to cut a tracking band (`cut` = it came off). |
| ✨ `p_policejob:bandZoneLeft` | `{ playerId, identifier, coords, zone }` | A banded player left their house-arrest zone. |
| ✨ `p_policejob:unitStatus` | `playerId, { callsign, status }` | An officer changed callsign or status (GPS). |
| ✨ `p_policejob:cuffResisted` | `{ playerId, officer }` | A suspect won the resist minigame (`Config.Interactions.Cuffs.resist`). |
| ✨ `p_policejob:alert` | `{ playerId?, title, code?, coords? }` | A police alert went out (band tamper, house arrest, ...). The civilian scanner listens to it. |
| ✨ `p_policejob:log` | `src, category, action, fields` | Every structured log line (`Config.Logs`). |
| `p_policejob:dutyChanged` | `playerId, onDuty, job` | Clock in / out. |
| `p_policejob:jobChanged` | `playerId, newJob, oldJob` | The cached job of a player changed. |
| `p_policejob:ticketStatusChanged` | `data` | See Tickets below. |
| `p_policejob:prisonReleased` / `p_policejob:prisonEscaped` | `data` | Sentence ended / escape. |
| `p_policejob:evidenceCollected` / `p_policejob:evidenceAnalyzed` | `data` | Evidence bagged / lab result. |
| `p_policejob:caseClosed` / `p_policejob:warrantIssued` | `data` | Case board. |
| `p_policejob:fingerprintScanned` | `{ target, officer }` | Fingerprint scanner used. |
| `p_policejob:mugshotTaken` | `data` | Mugshot saved. |
| `p_policejob:panic` | `{ playerId, name, coords }` | Panic button / panic radio code. |
| `p_policejob:radioCode` | `src, code, coords, recipients` | Radio code sent. |
| `p_policejob:k9SniffAlert` | `{ officer, kind, target, results }` | K9 found something. |
| `p_policejob:OnRadarHit` | `data` | Speed camera caught a vehicle. |
| `p_policejob:OnBandLocationUpdate` | `data` | Tracking band position update. |
| `p_policejob:deliveryFinished` / `p_policejob:deliveryLooted` | `data` | Department deliveries. |
| ✨ `p_policejob:ticketEscalated` | `{ ticketId, ticketNumber, citizenId, fine }` | An unpaid ticket went past its due date (`Config.Tickets.Escalation`). |
| ✨ `p_policejob:vehicleAuctioned` | `{ plate, owner }` | An impounded car was never collected and went to auction. |
| ✨ `p_policejob:doorBreached` | `{ playerId, door, caseId?, warrant? }` | A door gave way to the battering ram (breach log). |

```lua
AddEventHandler('p_policejob:jailed', function(data)
    print(('%s jailed for %d min: %s'):format(data.identifier, data.minutes, data.reason))
end)
```

---

## Tickets

| Export | Side | Signature | Description |
| --- | --- | --- | --- |
| `openTickets` | Client | `()` | Open the ticket-issuing UI for the local officer. |
| `isTicketsOpen` | Client | `() → boolean` | Whether the ticket UI is currently open. |
| ✨ `createTicket` | Server | `(data) → record\|nil` | Create a ticket programmatically. `data` = `{ citizenName, citizenId, violations = {{id=...}}, vehiclePlate?, vehicleModel?, location?, notes?, issuedBy?, officerId?, job? }`. Returns the formatted record or `nil` on validation failure. |
| ✨ `getAllTickets` | Server | `() → table` | Array of every stored ticket record. |
| ✨ `getTicket` | Server | `(ticketId) → record\|nil` | Fetch a single ticket by id. |
| ✨ `getPlayerTickets` | Server | `(citizenId) → table` | All tickets issued to a citizen id. |
| ✨ `markTicketPaid` | Server | `(ticketId) → boolean` | Mark a ticket paid and apply any license penalty points. |
| ✨ `deleteTicket` | Server | `(ticketId) → boolean` | Delete a ticket by id. |
| ✨ `getLicensePoints` | Server | `(citizenId) → number` | Current driver-license penalty points for a citizen. |

### Ticket lifecycle event

Every committed ticket state change is broadcast as a server event (and mirrored to the `Config.Tickets.OnTicketStatusChanged` editable hook with the same payload). It fires only **after** the database write completes, so the payload is authoritative and safe to persist externally.

```lua
AddEventHandler('p_policejob:ticketStatusChanged', function(data)
    -- data.ticketId       stable DB id (string) - deduplicate on this across restarts
    -- data.status         'issued' | 'signed' | 'paid' | 'contested' | 'dismissed' | 'cancelled'
    -- data.previousStatus status before this change (nil for 'issued'); 'signed' and 'paid'
    --                     fire back-to-back when a citizen signs at the roadside
    -- data.officerSource  issuing officer's server id, nil when offline
    -- data.officerCitizenId / officerName / issuedJob   always set ('system' / '' for programmatic tickets)
    -- data.targetSource / targetCitizenId / targetName
    -- data.totalFine / totalPoints / violations / violationIds / signed
    -- data.createdAt / updatedAt / paidAt
end)
```

`dismissed` = a contested ticket was deleted (contest upheld); `cancelled` = any other ticket was deleted.

## Prison / Jail

| Export | Side | Signature | Description |
| --- | --- | --- | --- |
| `isInPrison` | Client | `() → boolean` | Whether the local player is currently jailed. |
| `getPrisonSentence` | Client | `() → table` | The local player's active sentence data. |
| `sendToJail` | Server | `(targetId, time, reason[, isCommunityService]) → boolean` | Jail a player for `time` minutes as System (officer ID `0`). Pass `true` for community service. The original `(officerId, targetId, time, reason, isCommunityService)` form is also supported. |
| `releasePrisoner` | Server | `(identifier) → boolean` | Release a prisoner by unique identifier. |
| ✨ `EscapeJail` | Server | `(ref) → boolean` | Clear an active sentence as a prison break: marks it `escaped`, frees the cell and alerts on-duty officers. No teleport. `ref` = server id or identifier. |
| `reduceSentence` | Server | `(identifier, minutes) → boolean` | Reduce a sentence by N minutes. |
| `increaseSentence` | Server | `(identifier, minutes) → boolean` | Increase a sentence by N minutes. |
| `isPlayerInPrison` | Server | `(playerId) → boolean` | Whether a player (server id) has an active sentence. |
| `getAllPrisoners` | Server | `() → table` | Map of identifier → sentence for all prisoners. |
| ✨ `getPrisonerInfo` | Server | `(ref) → table\|nil` | Full sentence record. `ref` = server id **or** unique identifier. |
| ✨ `getRemainingTime` | Server | `(ref) → number` | Remaining seconds (`-1` for life, `0` if not jailed). `ref` = server id or identifier. |
| `openPrisonManagement` | Client | `()` | Open the prison management menu. |
| `openPrisonOfficerTasks` | Client | `()` | Open the prison officer-tasks menu. |
| `openPrisonJobs` | Client | `()` | Open the prison-jobs (labour) menu. |

## GPS

| Export | Side | Signature | Description |
| --- | --- | --- | --- |
| `isGpsActive` | Client | `() → boolean` | Whether the local player's GPS is active. |
| `triggerPanic` | Client | `()` | Trigger a panic signal from the local player. |
| `getClosestOfficer` | Client | `() → table\|nil` | Closest tracked officer to the local player. |
| ✨ `getGpsPlayers` | Server | `() → table` | Map of serverId → live GPS data (label, coords, heading, type, speed, sirens). |
| ✨ `isGpsActive` | Server | `(playerId) → boolean` | Whether a player has GPS tracking on. |
| ✨ `toggleGps` | Server | `(playerId)` | Toggle a player's GPS tracking (respects job access). |
| ✨ `triggerPanic` | Server | `(playerId)` | Broadcast a panic signal from a player to all tracked officers. |

## Scanner

| Export | Side | Signature | Description |
| --- | --- | --- | --- |
| `scanFingerprint` | Client | `(targetId)` | Run the fingerprint scan flow against a target. |
| ✨ `getPlayerIdentity` | Server | `(targetId) → table\|nil` | Resolve `{ firstName, lastName, gender, mugshot }` for a player. No distance/job checks - caller authorizes. |

## Police tape

| Export | Side | Signature | Description |
| --- | --- | --- | --- |
| ✨ `placeTape` | Client | `()` | Start putting up police tape (also `/tape` and the `/scene` list). |

## Evidences

| Export | Side | Signature | Description |
| --- | --- | --- | --- |
| `openEvidenceLab` | Client | `()` | Open the evidence lab UI. |
| `openEvidenceStorage` | Client | `(id)` | Open a specific evidence storage locker. |
| `openEvidenceStoragePrompt` | Client | `()` | Open the storage-locker selection prompt. |
| `useEvidenceReconstructor` | Client | `()` | Start the evidence reconstruction flow. |
| ✨ `analyzeVehicle` | Client | `(vehicle?)` | Analyze a vehicle for linked evidence (fingerprints/blood/casings). Defaults to the vehicle you are in / nearest when `vehicle` is omitted. |
| ✨ `FindForensicRecord` | Server | `(id) → { identifier, name, kind, fingerprint, dna }\|nil` | Who a print / DNA id belongs to, by the forensic records only. |
| ✨ `GetForensicRecord` | Server | `(identifier) → table\|nil` | A citizen's prints / DNA on file. |
| `createEvidence` | Server | `(data) → ...` | Create an evidence entry. |
| `getNearbyEvidences` | Server | `(coords, range) → table` | Evidence entries near `coords` within `range`. |
| ✨ `addVehicleEvidence` | Server | `(plate, type, data) → record\|nil` | Attach evidence to a vehicle plate so it surfaces in the analyze-vehicle flow. `type` = any `Config.Evidences.Types` key (e.g. `fingerprint`, `blood`, `bullet_casing`). `data` = `{ model?, owner?, expire?, metadata? }` - `metadata` fields (`fingerprintId`/`dna`/`bloodType`/`weaponName`/…) feed the lab analysis. Returns the record or `nil` on invalid input. |

## Interactions (cuffs / mouth tape)

| Export | Side | Signature | Description |
| --- | --- | --- | --- |
| `isInCuffProcess` | Client | `() → boolean` | Whether a cuff/uncuff animation is in progress. |
| `isMouthTaped` | Client | `() → boolean` | Whether the local player is mouth-taped. |
| `forceCuff` | Server | `(...)` | Force-cuff a player. |
| `forceUncuff` | Server | `(...)` | Force-uncuff a player. |
| `setPlayerMouthTape` | Server | `(playerId, state)` | Set a player's mouth-tape state. |
| `isPlayerMouthTaped` | Server | `(playerId) → boolean` | Whether a player is mouth-taped. |

## Body camera

| Export | Side | Signature | Description |
| --- | --- | --- | --- |
| `isBodycamActive` | Client | `() → boolean` | Whether the local bodycam overlay is active. |
| `ToggleBodyCam` | Client | `(state, data)` | Toggle the bodycam overlay. |
| `OpenBodyCamList` | Client | `()` | Open the list of available bodycams. |
| `StartWatchBodyCam` | Client | `(targetId)` | Start watching a target's bodycam feed. |
| `useBodyCamItem` | Server | `(playerId)` | Trigger the bodycam item use for a player. |

## CCTV

| Export | Side | Signature | Description |
| --- | --- | --- | --- |
| `cameraManager` | Client | `(create?: 'cctv' \| 'speed')` | Open the camera manager (CCTV + speed cameras: list/map, create, edit, delete, repair, view, teleport). `create` opens the new-camera form. Also `/camera_manager`. |
| `cctvCreator` | Client | `()` | Open the camera manager on the new CCTV camera form. |
| `cctvMenu` | Client | `()` | Open the CCTV menu. |
| `cctvEditor` | Client | `()` | Open the camera manager (replaced the old CCTV manage menu). |
| `cctvWatch` | Client | `(data)` | Watch a CCTV feed. |
| `getCCTVCameras` | Server | `() → table` | All registered CCTV cameras. |
| `repairCCTV` | Server | `(id)` | Repair a CCTV camera by id. |

## Camera (photo)

| Export | Side | Signature | Description |
| --- | --- | --- | --- |
| `isCameraActive` | Client | `() → boolean` | Whether the photo camera is active. |

## Breathalyzer

| Export | Side | Signature | Description |
| --- | --- | --- | --- |
| `isBreathalyzerActive` | Client | `() → boolean` | Whether the breathalyzer UI is active. |
| `useBreathalyzer` | Client | `(targetId)` | Use the breathalyzer on a target. |
| `OpenBreathalyzer` | Client | `(targetId)` | Open the breathalyzer UI for a target. |
| `CloseBreathalyzer` | Client | `()` | Close the breathalyzer UI. |
| `useBreathalyzerItem` | Server | `(playerId, targetId)` | Trigger breathalyzer item use. |

## Drug test

| Export | Side | Signature | Description |
| --- | --- | --- | --- |
| `OpenDrugTestKit` | Client | `(targetId)` | Open the drug-test kit UI for a target. |
| `useDrugTestKit` | Client | `(targetId)` | Use the drug-test kit on a target. |
| `runDrugTestTarget` | Client | `(targetId)` | Run a drug test against a target. |
| `useDrugTestKitItem` | Server | `(playerId, targetId)` | Trigger the drug-test kit item use. |

## Mugshot

| Export | Side | Signature | Description |
| --- | --- | --- | --- |
| `isMugshotActive` | Client | `() → boolean` | Whether the mugshot UI is active. |
| `openMugshotMenu` | Client | `(pointName)` | Open the mugshot capture menu at a point. |
| `openMugshotGallery` | Client | `()` | Open the mugshot gallery. |

## Helicam

| Export | Side | Signature | Description |
| --- | --- | --- | --- |
| `isHelicamActive` | Client | `() → boolean` | Whether the helicopter camera is active. |
| `toggleHelicam` | Client | `()` | Toggle the helicopter camera. |

## Vehicle radar

| Export | Side | Signature | Description |
| --- | --- | --- | --- |
| `isVehicleRadarActive` | Client | `() → boolean` | Whether the vehicle radar is active. |
| `toggleVehicleRadar` | Client | `()` | Toggle the vehicle radar. |
| `lockVehicleRadar` | Client | `(side)` | Lock the radar reading on a side (front/rear). |
| `cycleVehicleRadarMode` | Client | `()` | Cycle the radar mode. |
| `openVehicleRadarConfig` | Client | `()` | Open the radar configuration editor. |
| `showVehicleRadarWanted` | Client | `(...)` | Show a wanted overlay on the radar. |
| `hideVehicleRadarWanted` | Client | `()` | Hide the wanted overlay. |

## Vehicle tracker

| Export | Side | Signature | Description |
| --- | --- | --- | --- |
| `SetVehicleTracker` | Server | `(playerId, netId, plate, state)` | Attach/detach a tracker to a vehicle. |
| `HasVehicleTracker` | Server | `(plate) → boolean` | Whether a plate is being tracked. |
| `GetTrackedVehicles` | Server | `() → table` | All tracked vehicles. |

## Vehicle shop

| Export | Side | Signature | Description |
| --- | --- | --- | --- |
| `GetVehicleShopVehicles` | Server | `() → table` | All vehicle-shop vehicles. |
| `GetVehicleShopShops` | Server | `() → table` | All configured vehicle shops. |

## Traffic zones

| Export | Side | Signature | Description |
| --- | --- | --- | --- |
| `createTrafficZone` | Client | `(name, radius, speed) → id` | Create a traffic/speed zone. |
| `removeTrafficZone` | Client | `(zoneId)` | Remove a traffic zone. |
| `updateTrafficZone` | Client | `(zoneId, radius, speed)` | Update a zone's radius/speed. |
| `getActiveZones` | Client | `() → table` | All active traffic zones. |
| `getZoneInfo` | Client | `(zoneId) → table` | Info for a single zone. |
| `applyTrafficPreset` | Client | `(presetIndex)` | Apply a configured traffic preset. |

## K9

| Export | Side | Signature | Description |
| --- | --- | --- | --- |
| `GetK9Ped` | Client | `() → ped` | The local K9 ped handle. |
| `IsK9Active` | Client | `() → boolean` | Whether a K9 is spawned for the local player. |
| `GetK9State` | Client | `() → string` | The current K9 state. |
| `SetK9State` | Client | `(state, target)` | Set the K9 state (optionally with a target). |
| `GetActiveK9` | Server | `(playerId) → table\|nil` | Active K9 data for a player. |
| `IsK9Active` | Server | `(playerId) → boolean` | Whether a player has an active K9. |

## Ankle band (tracker)

| Export | Side | Signature | Description |
| --- | --- | --- | --- |
| `isBandTracking` | Client | `() → boolean` | Whether the local band tracker is active. |
| `SetPlayerBand` | Client | `(playerId, state)` | Set the band overlay state for a player. |
| `RemovePlayerBand` | Client | `(playerId)` | Remove a player's band overlay. |
| `SetPlayerBand` | Server | `(playerId, targetId, state)` | Set a target's band state. |
| `HasPlayerBand` | Server | `(playerId) → boolean` | Whether a player has a band. |
| `GetPlayersWithBand` | Server | `() → table` | All players wearing a band. |

## Wheel clamp

| Export | Side | Signature | Description |
| --- | --- | --- | --- |
| `applyWheelClamp` | Client | `(entity)` | Apply a wheel clamp to a vehicle. |
| `removeWheelClamp` | Client | `(entity)` | Remove a wheel clamp from a vehicle. |

## Diving suit

| Export | Side | Signature | Description |
| --- | --- | --- | --- |
| `isDivingSuitActive` | Client | `() → boolean` | Whether the diving suit is on. |
| `toggleDivingSuit` | Client | `()` | Toggle the diving suit. |

## Megaphone

| Export | Side | Signature | Description |
| --- | --- | --- | --- |
| `isMegaphoneActive` | Client | `() → boolean` | Whether the megaphone is active. |
| `useMegaphone` | Client | `()` | Toggle/use the megaphone. |

## Siren

| Export | Side | Signature | Description |
| --- | --- | --- | --- |
| `isSirenMenuOpen` | Client | `() → boolean` | Whether the siren menu is open. |
| `openSirenMenu` | Client | `()` | Open the siren menu. |

## Radio

| Export | Side | Signature | Description |
| --- | --- | --- | --- |
| `OpenRadioAnimMenu` | Client | `()` | Open the radio animation menu. |

## Trunks

| Export | Side | Signature | Description |
| --- | --- | --- | --- |
| `inTrunk` | Client | `() → boolean` | Whether the local player is in a trunk. |
| `enterTrunk` | Client | `(entity)` | Place the local player into a vehicle's trunk. |
| `exitTrunk` | Client | `()` | Exit the trunk. |
| `TrunkEditor` | Client | `()` | Open the trunk-offset editor. |

## Trash

| Export | Side | Signature | Description |
| --- | --- | --- | --- |
| `openTrash` | Client | `(trashId)` | Open a trash container. |
| `clearTrash` | Client | `(trashId)` | Clear a trash container. |

## Locker

| Export | Side | Signature | Description |
| --- | --- | --- | --- |
| `openLocker` | Client | `(lockerId)` | Open a specific locker. |
| `openLockerWithInput` | Client | `()` | Open a locker after prompting for its id. |

## Wardrobe

| Export | Side | Signature | Description |
| --- | --- | --- | --- |
| `OpenWardrobe` | Client | `()` | Open the wardrobe UI. |

## Objects (placeable props)

| Export | Side | Signature | Description |
| --- | --- | --- | --- |
| `ObjectMenu` | Client | `()` | Open the placeable-objects menu. |
| `isObjectsOpen` | Client | `() → boolean` | Whether the objects menu is open. |

## Impound

| Export | Side | Signature | Description |
| --- | --- | --- | --- |
| `openImpoundMenu` | Client | `()` | Open the impound menu. |

## Small items (vision)

| Export | Side | Signature | Description |
| --- | --- | --- | --- |
| `isNightVisionActive` | Client | `() → boolean` | Whether night vision is on. |
| `isThermalVisionActive` | Client | `() → boolean` | Whether thermal vision is on. |

## Rappel

| Export | Side | Signature | Description |
| --- | --- | --- | --- |
| `startRappel` | Client | `()` | Begin rappelling from a helicopter. |
| `isRappelling` | Client | `() → boolean` | Whether the local player is rappelling. |

## Hands up / Tackle / Battering ram

| Export | Side | Signature | Description |
| --- | --- | --- | --- |
| `isHandsUp` | Client | `() → boolean` | Whether the local player has hands up. |
| `isTackling` | Client | `() → boolean` | Whether the local player is mid-tackle. |
| `useBatteringRam` | Client | `()` | Use the battering ram on the targeted door. |

---

## Item-handler exports (internal)

These are registered for `ox_inventory` item use / hooks and are not intended to be called directly:

| Export | Side | Module |
| --- | --- | --- |
| `handcuffs` | Client | interactions |
| `body_cam` | Server | bodycam |
| `breathalyzer` | Server | breathalyzer |
| `photo` | Server | camera |
| `drug_test_kit` | Server | drug_test |
| `tracking_vehicle` | Server | vehicle_tracker |

---

*Generated for `p_policejob`. ✨ = added in the latest update (tickets, prison, GPS, scanner).*
