# Changelog

## 2.8 — development
- Refactor state, UI, movement, timers and activities into separately scoped modules to avoid Luau's local register limit.
- Preserve Factory > Fruit > Gacha > selected farm priority.
- Direct flight only; no obstacle detours.
- Rebuild single-file distribution using tools/build.py.
- Runtime behavior in Blox Fruits remains unverified.

### 2.8 boss hotfix
- Broader objective HUD matching and F9 diagnostics.
- Conservative carried-fruit guard, HP retreat and recovery threshold.
- Emergency retreat priority; HP and safety UI indicators.

### 2.8.2
- Remove fruit inventory restriction (including equipped Control).
- Boss retreat below 40% HP; resume at 95% after retreat.
- Sync Gacha cooldown from readable purchase response or new HUD text; otherwise retry after 10 minutes.
- Preserve countdown when toggling Gacha off/on.

### 2.8.3
- Interpret Zioles two-component cooldown text as HH:MM, not MM:SS. Three-component time remains HH:MM:SS; explicitly named time units remain supported.

### 2.8.4
- Observe changed HUD time messages throughout the purchase confirmation window even when a server cooldown is available; prefer HUD time. Log raw HUD and competing parsed time values for diagnosis. Do not guess the unit of generic remaining-time numeric fields.

### 2.8.5
- Boss hover follows target with adaptive 6/4/3-stud heights.
- Try Tool activation and alternative M1 input methods if boss HP does not decrease. Preserve 40% HP retreat and 95% recovery. No server-side range modification or guaranteed damage.

### 2.8.6
- Follow the boss overhead every heartbeat, even if a weapon is missing. Fixed configurable 6/10/14/18 stud height, default 10. Add measured hover position diagnostics. HP protection and priority checks retained. No range modification; live behavior untested.

### 2.8.7
- Face down in a horizontal hover directly above the boss; continue existing M1 loop. Temporarily disable humanoid AutoRotate, restore upright pose on fight exit and priority changes. Existing HP guard remains active. Live behavior untested.

### 2.8.8
- Hold the face-down rotation before simulation and rendering while boss pose is active; preserve HP/priority guards. Default 6-stud height, 4-stud option. M1 attempts every 0.20 seconds near target, use available click input, log accepted calls and measured pitch. Calls are not proof of damage; live behavior untested.

### 2.8.9
- Factory Core now uses shared face-down hover and M1 combat, with separate attack state and diagnostics. Detect Core or Factory Core in Enemies. Factory-specific retreat below 40% HP and resume at 95%; safety overrides normal jobs. No live test or guaranteed raid reward.

### 2.8.10
- Attempt NPC prompt/click and recognized Gacha dialog buttons if the purchase request produces neither a fruit, payment nor readable cooldown. Preserve priority cancellation, cooldown parsing and purchase checks. Actual dialog layout and executor input support are unverified.

### 2.8.11
- Scan configured eligible bosses for live models; never choose an absent boss just as fallback. Switch recognized boss quests when the current target is absent and another is visible; preserve unrelated quests. Rescan after two seconds if none are visible. Client streaming can hide distant bosses; no global spawn guarantee. Existing combat, safety and Gacha retained.

### 2.8.12
- Forgotten Island fallback farming when no eligible visible boss is available: Water Fighter (1450, quest 2) or Sea Soldier (1425, quest 1). Recognize plural quest targets, track mob kills separately, rescan bosses during mob combat and switch quests. Keep existing HP protection and priority order. NPC quest indices and actual client streaming behavior untested; use existing island quest giver coordinates for approach.

### 2.8.13
- Disable local Humanoid Seated state during active jobs; automatically stand up if seated, check before flight and combat. Restore original state setting when idle, character changes or shutdown. Does not modify map seats. Live behavior untested.

### 2.8.14
- Separate Forgotten Island mob spawn coordinates from quest giver (community reference, not verified in live game). Search around the mob spawn if not currently replicated. Select nearest live matching enemy, including nested enemy models. Retain quest matching, boss priority, and HP safety.

### 2.8.15
- Replace the 10-stud hover option with 8 studs; default remains 6.

### 2.8.16
- Reduce redundant client work: shared one-second enemy index, batched non-overlapping workspace scans every six seconds, coalesced fruit events, remove duplicate RenderStepped rotation. No reconnect, enforcement bypass, or guaranteed disconnect fix. Live behavior untested.

### 2.8.17
- Auto Store for identifiable physical fruit tools; separate Drop if Storage Full toggle. Store job runs after safety and Factory, before fruit pickup and Gacha. Drop only after explicit storage-limit text and recognition of fruit action menu; never select Eat. Suppress recollection near a dropped fruit. Storage and drop APIs/UI are unverified in live play. Ambiguous failures keep the fruit.

### 2.8.18
- Attempt to close recognized Gacha dialog after purchase/cooldown, before releasing Gacha job priority to auto storage or farming. Ignore Gacha UI in quest detection. Explicit Forgotten Island return for fallback quest from distant areas. Synchronize prior store busy guard into bundle. Second Sea only; actual UI and travel untested.

### 2.8.19
- Replace Auto Boss Quest with Auto Level / Quest Farm. Cover 22 regular Second Sea quests and six configured boss quests; choose highest eligible level, considering bosses only when alive. Re-evaluate as player level increases. Add Cursed Ship region entrance handling. Quest coordinates and entrance calls from community references; live behavior untested.

### 2.8.20
- Detect newly displayed roll result overlays in addition to NPC dialogue; wait for late reveal animation and attempt recognized close/continue buttons. Keep Gacha job busy through cleanup so Auto Store follows. If cleanup remains unconfirmed after bounded attempts, allow storage to try rather than block indefinitely. UI layout and input support untested live.

### 2.8.21
- Read level independently of active farm job; support local player Data, attributes, named stat containers and unambiguous own HUD level. Show source and wait rather than guessing when unavailable. Live verification pending.

### 2.8.22
- Support Second and Third Sea with automatic place detection. Third Sea has 38 regular quest entries through Skull Slayer (2575); later Submerged Island quests and Third Sea quest bosses not yet implemented. Add announcement-driven Castle Raid with local enemy detection, shared HP protection, 75-minute estimate, and return to normal jobs. Third Sea Gacha fallback Mansion; Cursed Ship entrance logic only in Second Sea. Community coordinates, live verification pending.

### 2.8.23
- One loader for all three seas; add 26 First Sea regular quest entries and Jungle Gacha fallback, Underwater City entrance handling, disable Factory/Castle Raid in First Sea. Unknown place opens UI without starting automation. First Sea quest bosses, special access routes and newer Third Sea quests are not fully implemented. Community coordinates and live behavior untested.

### 2.8.24
- Recognize alternate public PlaceIds for all three seas. Print detected place and sea on startup. For unrecognized places initialize passive fruit scan/ESP without automated movement or purchases. Public server behavior not live tested; ESP can only show replicated objects.

### 2.8.25
- Repair stale Fruit ESP markers; recognize additional explicit fruit attributes, permit handle-less models with known fruit identity. Isolate registration errors during scans. Show active marker count, scan age and error count. Replace non-replicated PrivateServerId startup diagnostic with StreamingEnabled. Rebuild distribution from source modules. No live game validation; ESP is limited to replicated instances.

### 2.8.26
- Add Equipped Fruit weapon option; resolve the active fruit combat Tool from character/backpack, distinguish physical fruit items and avoid activating ambiguous inventory fruit tools. Use existing M1 input methods for mastery farming and display detected fruit/mastery. Keep previous default weapon. No skill-key casting or live validation; mastery depends on damage and kill credit in game.

### 2.8.27
- Prefer Tool:Activate/Deactivate for M1; remove global mouse1click and only use virtual input fallback while Roblox is focused. Use Tool only in background; game/executor may still require focus. Bound quest and entrance remote waits to 12 seconds without duplicating pending same-command requests. Clean combat state after worker exceptions and show worker step age and window focus. Purchase/storage requests unchanged to avoid duplicate irreversible actions. Live validation pending.

### 2.8.28
- Require X then F8 to intentionally stop; avoid simulated combat clicks overlapping Hub. Reuse list rows, prune disconnected event connections, log periodic heartbeat and explicit stop reasons. No recovery after external process termination; live test pending.

### 2.8.29
- Separate unexpected GUI removal from intentional shutdown. Recover missing GUI within same active runtime, preserving mode/config and recreating fruit markers. Stop old runtime if another Hub GUI exists. Rebind close key, throttle restoration attempts, log UI loss and teleport events with JobId. No recovery across client/executor termination or teleport to new session. Live validation pending.

### 2.8.30
- Preserve existing Gacha purchase requests. Narrow HUD cooldown scope and distinguish newly acquired physical fruit from active fruit abilities. Log purchase route, NPC arrival, and dialog clicks. Temporarily hide Hub frame during purchase/result UI interaction and restore it afterwards. Skip UI clicks when Roblox is unfocused. No live validation; remote and UI compatibility still depend on game/executor.
