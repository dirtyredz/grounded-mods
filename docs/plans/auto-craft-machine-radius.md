## Chosen scope (lead, 2026-12-01; weighs the plan-trimmer's cut list, .tmp/radius-trim.md)

Mode: prototype; owner said "explore ... first", so S1 stands alone and S2 is gated on its result. Build base: branch off autocraft-keybinds after S3 lands. Owner rows 1-3 kept whole.
- **S1 KEPT as a standalone experiment** (signature/ABI + aobcheck uniqueness, new `stationSource` experiment mode, read-only sweep, dry run `commit:false`, one native call, distant timer observation, independent read-only observations). Also records eligible chest membership and ingredient counts (answers owner row 2) and, offline, the r15 class / OutputInventoryGenerator question (is there a stock "automatic output" to replace our drain). Result is recorded in this plan BEFORE S2 is authorised. One batch proves that batch's timer only, not repeated production.
- **Owner observation (2026-12-01, verbatim): "i checked in game i dont see that option it must be a hidden/dev feature".** The UGC `BP_OutputInventoryGenerator` / trigger-production set is creator-tool/hidden, not buildable in normal play. It is NOT a replacement path by default: reuse its native code only if S1's offline read shows it can be driven without the building; otherwise our drain-to-chest stays. This must not slow S1.
- **S2 GATED on S1 Go; global configuration only:** `route` (default vanilla) gains the B1 value and global `stationRadius` (default 2000 cm); one sufficient chest per batch; post-call guard; integrity-fault preserved across rescans (KEPT, mutation safety); sliced complete-snapshot discovery with identity/range revalidation, scan schedule chosen from S1's measured cost (the fixed 30 s commitment is DEFERRED).
- **DEFERRED to Docket (after S1/owner preference):** per-station route override and the SOURCE button, `RuntimeBottomButton` extraction, route fields / sidecar version bump, source-command dispatch and tests, prebuilt limiter snapshot interface. B2 pooling stays follow-up.
- **Baseline-before-dispatch ordering CUT** (baseline measurement kept; preserve artifact + world copy). Validation: S1 evidence is independent read-only observations; S2 live acceptance (successive batches while distant, out-of-range exclusion, single-chest sufficiency, capacity stop, no-output-chest, vanilla still correct) is one consolidated owner walk; whether sign-off needs a validator compare PASS for this plan is Skippy's call (the keybinds/limiter bars both demanded one: plan for one at S2 on the staged build).
- **Limiter:** counts the B1 chest set once B1 lands; until then the limiter plan records source semantics only (see its amendment).
- **Docs:** DECISIONS/GOTCHAS/FEATURES entries + README paragraph; unrelated architecture cleanup deferred.
- Owner questions already answered by recommendation: radius 2000 cm global; no automatic fallback; single-chest limitation accepted for the prototype (Skippy puts it to the owner).

## Owner asks (verbatim)

| # | Owner's words (verbatim, with source) | Slice | Real-data acceptance check | Status |
|---|---|---|---|---|
| 1 | “lets explore the ability for a machine to see chest within its range first” — BRIEF, owner ask | S1–S3 | In a copy of the owner’s world, enumerate actual storage around a station, then consume one complete batch from an in-range chest through the machine’s real production queue. | kept |
| 2 | “where its deciding to find those material numbers? is it whats visible to that machine?” — BRIEF, earlier owner question | S2–S3 | Compare B1 source membership and limiter input counts against the same real chests; exclude player inventory and out-of-range storage. | kept |
| 3 | “did we ever check if the machine still works when im not near it?” — BRIEF, earlier owner question | S1, S3 | Keep the host more than 50 m away; observe exact source consumption, one new queue entry and completion after production time + 2 seconds. | kept |

## Goal

Prove, then add, host-only station-centered sourcing for Refinery and Spinning Wheel: choose one chest within a configurable radius and call the native machine-production path at `exe+0x1785940`. Preserve timed production, assigned-output behavior and selectable vanilla player-relative sourcing.

Diagnosis: none (feature exploration; the supplied static spike leaves native consumption and distant production timing to prove live).

### Limit the owner will feel

**B1 needs ONE chest to hold a whole batch. Ingredients split across chests will not craft, even when their combined total is sufficient.**

Limiter input totals cover the whole eligible chest set, but batch admission additionally requires one individually sufficient chest. B2 pooling requires owned remove/add transactions and recovery; it is a follow-up, not part of this prototype.

## Placement

`G` = `~/projects/Grounded`. Native paths below are relative to the implementation worktree branched from accepted keybinds S3.

| File | Responsibility and reason |
|---|---|
| `G/docs/plans/auto-craft-machine-radius.md` | This specification, in the workspace’s existing plans directory. |
| New `src/autocraft/sourcing/StationChestCache.{hpp,cpp}` | Sliced storage discovery, cache lifecycle and per-station eligible-chest snapshots. Keep proximity discovery out of the already mixed `AutoCraftWorld.cpp`. |
| New `src/autocraft/sourcing/StationSourceCraft.{hpp,cpp}` | Guarded `0x1785940` binding and one-batch source/queue verification, shared by experiment and loop. No ingredient transfer implementation. |
| New `src/autocraft/experiments/StationSourceExperiment.{hpp,cpp}` | Own the one-shot discovery → craft → distant-timer experiment. |
| `src/autocraft/experiments/AutoCraftExperiments.cpp` | Dispatch the new mode and service its pending observation without blocking other game-thread callbacks. |
| `src/autocraft/AutoCraftSignatures.hpp` | Image-derived signature and expected RVA for the new native. Existing `aobcheck` and `BindWorld` already traverse this table. |
| `src/autocraft/AutoCraftLoop.cpp` | Effective-route dispatch, cache servicing, timed-route admission and station fault handling. Keep source implementation in `sourcing/`. |
| `src/autocraft/rules/AutoCraftRules.{hpp,cpp}` | New route, global radius validation and shared overflow-safe requirement/delta arithmetic. Reuse existing aggregation rather than duplicating it. |
| `src/autocraft/rules/StationLinks.{hpp,cpp}` | Optional per-station route override, schema compatibility and pure route edits. |
| `src/autocraft/ui/StationApi.{hpp,cpp}` | Route lookup and copy → atomic save → live replacement transaction. |
| New `src/autocraft/ui/screen/SourceRouteButton.{hpp,cpp}` | One source-selection control and its presentation/lifecycle. |
| New `src/autocraft/ui/screen/RuntimeBottomButton.{hpp,cpp}`; change `ChestButton.{hpp,cpp}` | Extract only widget construction/presentation primitives actually shared by chest and source buttons. |
| `src/autocraft/ui/screen/CraftingScreen.{hpp,cpp}`, `src/autocraft/ui/ScreenCommands.{hpp,cpp}`, `src/autocraft/rules/ScreenRules.{hpp,cpp}` | Integrate source selection through accepted S3 command eligibility and presentation refresh. |
| Limiter’s `src/autocraft/InventoryCounts.{hpp,cpp}`, when present | Consume the B1 snapshot supplied by sourcing; do not create another discovery path. |
| `tools/autocraft_check.cpp`, `CMakeLists.txt` | Behavioral checks and registration of new sources in their actual consuming targets. |
| `G/docs/plans/auto-craft-limiter.md`, documentation listed below | Amend count scope, route-specific acceptance and operating instructions. |

Preserve `FindActorsOfClasses`’ exact-class contract: loop endpoint resolution, SHOW ATTACHED CHEST and the reflection checker depend on it. Storage-subclass discovery belongs in the new cache.

Tradeoff: existing loop drain/resolution responsibilities remain together; this change adds narrow coordination there rather than undertaking an unrelated loop rewrite. Keep every resulting code file below approximately 800 lines.

## Sequence

### S1 — essential — One experiment bundled with the keybinds relaunch

Prepare the harness addition for the already scheduled keybinds relaunch. Product integration branches from accepted S3. Deploy only with Grounded closed; run one game process at a time.

1. Read the actual executable bytes and ABI evidence for `0x1785940`. Add its signature; require exactly one match at the expected RVA through `aobcheck`. Require the binding explicitly before either experiment or B1 execution; `BindWorld` success alone is insufficient.

2. Add `mode: "stationSource"` to `AutoCraft.m1.json`, using existing `runId`, `commit`, station/recipe/source-chest descriptors and radius. A changed runId starts one experiment. Reject a second request while observation is active.

3. Use a disposable owner-world copy, host/solo, a supported timed station and a real chest containing a complete batch. Disable AUTO on the target and any competing stations sharing its materials. Start with an empty station inventory/queue. Keep the host **more than 5000 cm and more than 2R away** throughout; default R is 2000 cm.

4. First perform a genuinely read-only storage sweep. List every discovered storage actor’s identity/class, distance to station and player, eligibility and inventory readability. Record object slots visited, storage count, total scan CPU milliseconds, largest slice milliseconds and elapsed wall time. Exclude detailed log-writing time from scan CPU measurements.

   Use `StorageBuilding` subclasses with valid inventories; exclude production buildings, players and ground items. Reuse this scanner in S2.

5. Snapshot recipe requirements, source contents, station inventory/queue and player inventory. `commit:false` ends here without craft, `CreateItem`, add/remove, take or drain calls.

6. With `commit:true`, revalidate authority, identities, radius, queue space and complete ingredients; call the native **once** with the source inventory and empty modifier. Immediately log:
   - Each source-row delta against aggregated recipe requirements.
   - Queue count before/after and the unique new entry’s identity, output row and quantity.
   - Player-inventory and station-inventory deltas.
   - Native fault/read status.

7. Continue observing on game-thread ticks without sleeping or relying on the harness’s existing delayed-move path. Track minimum sampled host distance and validate cached identities. At call time + production duration + 2 seconds, require the same queue entry and `IsItemFinished == 1` while still far away. Never drain or move the experimental output.

Existing `Craft`, `CapacityCheck` and `ScheduleMove` are unsuitable: they require an output chest, can create probe items during dry runs, or watch station inventory instead of the production queue.

**Go:** unique signature; distant storage resolves; exactly the required source ingredients disappear; unrelated source rows and player inventory stay unchanged; exactly one correct queue entry appears; its timer finishes while the host remains far away.

**No-go:** failed prerequisites prevent mutation. A native fault, delta mismatch or unfinished timer stops advancement and preserves evidence. Lost objects, approach within the distance boundary or interference make the run inconclusive. Do not substitute instant `containerCraft`, pooling or a weakened distance requirement.

The spike’s 15.77 ms figure came from the existing UI object sweep, not a measured storage sweep with world-location reads. Treat S1 timing as diagnostic evidence, not a promised performance result.

### S2 — essential — Integrate B1, persistence and the smallest selector

**Discovery and cache**

- Service one shared, sliced storage sweep through the existing game-thread listener. Start on first B1 resolution and refresh approximately every 30 seconds.
- Cache actor and inventory pointer/index pairs. Publish completed generations atomically; never craft from a partial initial scan.
- Derive each station’s chest set using actual world positions and distance `<= R`. Deduplicate inventory identities.
- Revalidate cached liveness and current positions before counting or consuming. Moved-out chests stop contributing immediately; newly built or moved-in chests become discoverable on refresh.
- Clear staged/published caches and class verdicts on world/controller replacement. Do not add an object sweep to each station’s one-second evaluation.

Tradeoff: new or moved-in storage can take approximately 30 seconds plus scan completion to become available.

**Loop and transaction**

- Resolve the effective route once per station. Update `ConfigProblem`, `ResolveDue` and `TickStation`; named `sourceChest` remains specific to legacy `containerCraft`.
- Retain local-controller/world-presence and host-authority checks. Remove no global authority checks.
- Share existing timed queue/drain behavior between vanilla and B1. Keep the distance check inside `FireVanilla`; B1 does not apply it.
- Require positive production time. The native’s instant branch has different destination behavior and is outside B1.
- Drain assigned output before taking source snapshots. Read inventories fresh for each station, serially, so shared-chest consumers see previous consumption.
- Select the first individually sufficient chest in deterministic distance/identity order. Aggregate repeated requirement rows. Never combine chests to satisfy a batch.
- Retain whole-output-batch capacity checks and existing queue rules: one queued batch with an assigned output chest; otherwise fill only to `MaxProductionItems`.
- Capture source and queue immediately around the native call. Require exact ingredient decreases, unchanged unrelated source rows, queue count `+1`, and one new entry matching the expected output row/quantity.
- Any post-call unreadability, fault or mismatch pauses that station and logs complete evidence. Never retry automatically or attempt speculative rollback.

Preserve the new integrity fault across rescans and unrelated station edits: current `Rebuild` otherwise clears every sticky state. Clear it only after an explicit off/on cycle for that station or process restart; log that reset.

**Assigned output chest and drain**

The assigned chest remains an output destination, independent of input-radius membership. It may also supply ingredients when it belongs to the eligible B1 set; count it once. Do not extend legacy `containerCraft`’s source-equals-output prohibition to B1.

**The existing drain treats every station-inventory item as finished output.** B1 must never stage ingredients there. The native’s temporary station-inventory work occurs synchronously before the mod resumes; subsequent output uses the real production queue.

Without an assigned chest, preserve manual collection and queue-full stopping. Keep the existing pre-craft capacity check conservative even when consuming from the output chest would free space.

**UI/configuration**

- Keep global `route` defaulting to `vanilla`.
- Add global `stationRadius`, default **2000 cm**, validated as finite and positive.
- Add optional per-station `route`: `stationRadius` or `vanilla`; missing means inherit the global route.
- Add one mouse-only button: **SOURCE: NEARBY CHESTS** / **SOURCE: PLAYER**. It operates independently of the highlighted recipe and preserves AUTO, saved recipe and output assignment.
- Accurately label inherited diagnostic routes. First click from a non-B1 route selects B1; subsequent clicks alternate B1/vanilla.
- Dispatch source commands before the current non-AUTO branch that forwards commands to chest actions. Reuse the existing command refresh; create widgets only where `mayCreate` permits.
- Save through `StationApi::Commit`; refusal leaves route, label and live behavior unchanged. No new hotkey or Controls-pak change.

Use sidecar v2 if radius lands before the planned limiter schema. Coordinate both serializers so route and limits survive every edit. If a limiter v2 has already shipped without route support, use a later version that the older DLL rejects. Do not silently reuse a version whose old serializer erases route selection.

**Limiter integration**

B1’s input reserve must consume the **same eligible chest snapshot and fresh counts used for source selection**. Exclude player inventory, station inventory and out-of-radius storage. An unreadable required snapshot waits without crafting.

Pool totals govern reserve arithmetic; individual-chest sufficiency remains a separate condition. Preserve the limiter’s output-cap scope: assigned destination plus committed machine output, deduplicated.

If the limiter is not yet implemented, expose the snapshot boundary and amend its plan now; do not pull its controls into this slice. Its eventual vanilla source-fidelity proof remains required. Change its far-away acceptance to distinguish vanilla waiting from B1 production.

### S3 — essential — Acceptance, independent validation and documentation

Run the fast gate, freeze native SHA and DLL/companion hashes, then exercise normal AUTO on both supported machines using the validation below.

Confirm source switching, restart persistence, capacity stops, no-output-chest operation, cache refresh and existing keybind/chest behavior. Record actual outcomes and limitations. No push.

## Tests

Extend `tools/autocraft_check.cpp` alongside implementation:

- Radius parsing, route inheritance/override, invalid values and sidecar compatibility.
- Recipe/chest edits preserve route; route edits preserve recipe, AUTO, links and limits.
- One chest sufficient versus combined-only sufficiency; repeated requirements; exact radius boundary; duplicate inventories.
- Overflow-safe aggregation and exact source/queue verification, including wrong output quantity, unrelated source changes and unreadable snapshots.
- Stale/moved-out candidates cannot supply or inflate counts; incomplete scans cannot authorize crafting.
- A fault survives unrelated link revisions and clears only through the documented reset.
- Source-command eligibility and failed persistence leave effective state unchanged.
- Existing queue and keybind checks remain passing.

Use focused pure helpers already consumed by production code. Offline fixtures test decisions; they do not prove native ABI, distant ticking or inventory conservation.

## Verification

The implementer runs:

- `powershell -File scripts\build.ps1` — required build, `aobcheck` and `autocraft_check`; do not skip the executable check.
- `out\reflection_check.exe` — live binding/layout inspection when useful; `SKIPPED` is not evidence of success.

Deploy using the accepted S3 `scripts\deploy.ps1 -AutoCraft -Apply` workflow with Grounded closed and its matching companion trio.

Verify visibly on Refinery and Spinning Wheel: readable source control without layout movement, exact output destination, AUTO without a chest, full-chest stopping, source selection after restart, preselection/gears, all five existing keybind actions and stock Craft/Take All/Close.

## Validation

- **Claim:** B1 AUTO consumes a complete batch exclusively from an eligible station-range chest and finishes timed production while the host remains distant; vanilla retains its player-distance behavior.
- **Metric:** Deterministic PASS/FAIL for exact item deltas, queue/output progression, range exclusion, route persistence and capacity stops.
- **Method:** Independent `validator`, following `~/.claude/agents/validator.md`, measures packaged builds on host7 using a disposable copy of the owner’s real world. The orchestrator stages builds; the validator does not install them. Record full SHAs, DLL/trio hashes, game build, real recipes/quantities, positions, sidecars and independent captures.

  1. Before radius developer dispatch, observe the pre-change SHA: real AUTO station, empty queue, complete ingredients in nearby storage, host more than 50 m away. Capture the queue through the read-only reflection checker while still far; require no new batch. Observe absent source-selection control separately.
  2. On the after build, independently conduct S1’s single bundled experiment. Inspect actual before/after inventories and queue through independent read-only process observations; producer logs supplement those observations. Record the far-timer result explicitly.
  3. Exercise normal B1 AUTO on each machine with exactly one batch in one in-range chest, an empty assigned destination and no competing consumer. Remain beyond 50 m and 2R. Independently observe source decrease and finished output reaching the destination before approaching the station. Record actual quantities through game UI afterward.
  4. Supply ingredients only outside R: no consumption. Move them into an eligible chest, allow cache refresh and require automatic resumption. Where a real recipe needs more than one input unit, split a batch across chests and require no craft until consolidated; do not manufacture recipe data for this leg.
  5. Repeat with full output capacity and then available whole-batch capacity; require zero consumption while blocked. Unassign the output chest and verify bounded queue filling and manual collection.
  6. Switch one station to vanilla: distant firing stops and nearby behavior resumes. Reopen/restart and verify each station’s saved route. Check source-button save refusal and existing chest/keybind operations.
  7. When limiter integration is present, compare B1 input totals with independently counted members of the exact eligible chest set, then exercise reserve stop/resume. Retain the separate vanilla fidelity checks.

  A producer-only far-timer or inventory claim is insufficient. If independent distant observation cannot be obtained, report INCONCLUSIVE. Preserve failing evidence. Scan timings remain diagnostic; no speed claim is made.

- **Runs:** One deterministic sequence per SHA; after-only feature checkpoints are recorded as unavailable on baseline.
- **Target:** Baseline distant vanilla station starts no batch. After build passes all applicable checkpoints with exact ingredient/output conservation, zero player-inventory changes, no out-of-range consumption and completed distant production.
- **Baseline:** pending. The orchestrator records the validator’s pre-change observation/report before radius developer dispatch.

## Docs

- `G/docs/plans/auto-craft-machine-radius.md`: save this specification and subsequent gate results.
- `G/docs/plans/auto-craft-limiter.md`: route-specific source pools, shared B1 snapshots and corrected far-away checks.
- `G/docs/DECISIONS.md`: B1 native timed route, single-chest limitation, per-station selector and no automatic fallback.
- `G/docs/GOTCHAS.md`: drain/staging trap, delayed discovery, fault reset, schema downgrade and unproven-versus-measured sweep cost.
- `G/docs/FEATURES.md`: prototype scope and evidence status.
- `G/STRUCTURE.md`: add this plan and accurately identify the native mod under the enforced layout bullets.
- Native `README.md`: source button, radius units, persistence, waiting reasons and experiment procedure.

Flag stale guidance: root architecture still says own mods are pak-only; older auto-craft drafts describe own removal and `AutoCraft.links.json`; current code uses `AutoCraft.stations.json` and vanilla sourcing by default. Current command extraction is under `ui/ScreenCommands`, not the older planned `ui/screen` path.

## Open questions / assumptions

| Owner question | Recommendation and planning assumption |
|---|---|
| Default radius? | 2000 cm / 20 m, independent of the player’s QoL-expanded radius. |
| Per station or global? | Per-station source choice; one global configurable radius for this prototype. |
| Fall back when no chest qualifies? | No automatic fallback. Wait with a clear reason; the source button explicitly selects vanilla. This keeps consumption and limiter scope predictable. |
| Show the radius in-world? | Defer a radius ring; source label and documented units suffice for exploration. |
| Is single-chest sourcing enough? | Deliver the requested B1 exploration with its limitation prominent. B2 is follow-up work. |

These are defaults for proceeding, not new authorization gates.

The inspected worktree was at `3b9c9baa2b1fb1d56a14431737b3cbed439936af` with active, uncommitted S3 changes. Re-read accepted S3 before implementation; do not treat that SHA as the final feature base.

This read-only planning session wrote no files and ran no builds, tests or game experiments. The Markdown is intended for `G/docs/plans/auto-craft-machine-radius.md`.
## Validation amendment (lead, 2026-12-01; Skippy: one validator compare PASS at S2 on the staged build; supersedes `## Validation` method/baseline where it differs)
- **S1 evidence:** independent read-only observations of the station/chest/queue state (reflection checker) supporting the experiment log; result recorded in this plan before S2.
- **S2 claim/target unchanged** (B1 AUTO consumes a complete batch only from an eligible in-range chest and completes timed production while the host is distant; vanilla keeps its player-distance behaviour).
- **Baseline:** the validator's own observation on the pre-change (accepted keybinds) build: a real AUTO station with complete ingredients in nearby storage and the host 50+ m away starts no batch. The "before developer dispatch" ordering is CUT; the measurement stays. After: one compare PASS naming both SHAs, run once at S2 on the staged build as one consolidated sequence (steps 2-7 of the Validation section with the global route switch instead of the per-station button; step 6 becomes: set route back to vanilla -> distant firing stops, nearby behaviour resumes; restart persistence = the config route).
- **Cuts (Chosen scope):** per-station selector legs; separate packaged environments.

## S1 RESULT (2026-12-01, ~6:10 PM CT): GO, with a stated limit

Live on host7 (Oak Hill world copy, DLL BA090C20 = autocraft-radius-s1 49e2cf8; Spinning Wheel, recipe WovenFiberWheel = in-game "Crude Rope", 1 Plant Fiber -> 1 Crude Rope, 1.2 s).
- Native `exe+0x1785940` (aobcheck unique) called once with the host ~26,900 cm (269 m) away: returned ok; exactly 1 Plant Fiber removed from the nearest whole-batch chest (127 -> 126, reflected read agrees); a new vanilla queue entry appeared (queue 0 -> 1); player and station inventory unchanged.
- The craft clock did NOT advance while the host was far (entry unfinished through the 4 s observation; a second wheel's queue also did not drain far away). After the owner returned the entry showed finished and TAKE ALL delivered it ("That worked", owner). So the native entry is a real, collectable vanilla craft that only progresses while the player is near.
- Owner row 3 ("does the machine still work when I'm not near it"): NO, vanilla machines produce only while the player is near; B1/B2 change the ingredient SOURCE (chests around the machine instead of around the player), not that limit.
- Cost: storage sweep 348,646 object slots, 15 storage actors, scan 10.4 ms total, largest slice 1.9 ms.
- Run notes: the owner's wheel had AUTO on during the first attempt (queue grew 3 -> 5; commit refused on non-empty queue, correct); the commit ran on the wheel next to it. Offline: r15 in handler 0x1a7af80 is a StorageBuilding (+0x790 container); the production building holds the trigger recipe/mod at +0x888/+0x8B0; no separate drivable "automatic output" to reuse (.tmp/station-radius-s1-offline.md).
- Owner row 1 (see chests in range): eligible-chest membership + counts recorded per run in AutoCraft.m1.result.json / log. B2 decision (go/hold) pending the owner; S2.1 HELD.

### CORRECTION to the S1 result (dig .tmp/machines-away-dig.md, static, 2026-12-01 ~6:25 PM CT)
The "crafts only progress while the player is near" reading above is NOT established and is probably wrong. S1 observed only 1.2 + 2 s (4 s); ProductionTime is in calendar units (~120 real seconds each), so a Crude Rope batch needs ~144 s. The entry stores a finish time against the world calendar (entry+0x30, IsItemFinished 0x1793d40 has no tick/distance input), so far-away production should keep running; the owner returned ~2 min later and found it finished, which fits. The other wheel "not draining" is explained by it having no output chest. Open: one read-only live probe (entry+0x30 vs Calendar+0x15C over ~3 min with the host far) and whether extra queue entries beyond the slot cap (+0x7F4) need TickProduction when far. The S1 GO on the native call stands; owner row 3 ("works when I'm not near") is NOT answered "no": likely yes already, to be proven.

### S1 PROBE RESULT (2026-12-01 6:53 PM CT, DLL 9E7E4D9E = autocraft-radius-s1 2d48148): machines DO produce while the player is away
Spinning Wheel, Crude Rope x3 batches queued by the native call (3 Plant Fiber taken, queue 0 -> 3), host held at 5400 cm (54 m) the whole observation (slot cap 1). All 3 entries finished at their calendar times: entry 0 at +144.2 s, entry 1 scheduled at +144.2 s and finished at +288.2 s, entry 2 scheduled at +288.2 s and finished at +432.3 s (1.2 units x 120 s = 144 s each; finish time == calendar at completion). Entries beyond the slot cap were unscheduled (+0x30 = -1) while far and were scheduled and finished on time, so the game's own scheduler runs for a far station (no TickProduction call needed). Result: "go: exact consumption, every entry finished while far". LIMIT: tested at 54 m only (earlier 269 m run observed only 4 s, inconclusive); a larger distance (streaming/relevancy) is unproven. Owner row 3: yes at 54 m. Owner TAKE ALL collecting the 3 Crude Rope: pending.

## B1 LIVE RESULT (2026-12-02, ~11:25 AM CT): owner PASS, validator pending
Build autocraft-radius-b1 3de8b19, DLL 4A9FB5B2, config route stationRadius / 2000 cm, Oak Hill, Spinning Wheel (5033, 24497, 6478), Crude Rope, no output chest. Log: storage generation 1 = 15 chests (scan 18 ms); 5 batches fired from BP_Storage_Big_C at 181 cm (queue 1/5..5/5, one per second), no INTEGRITY FAULT. Owner walked well beyond 2R and returned after ~20 min: "all crude rope was finished" (no counts given; distance readout in-game, not logged). Limits: distance not independently logged (the owner's statement + S1 probe at 54 m); the vanilla baseline was not re-observed; the key-poller bug (dk-2df4986e, A = strafe) toggled AUTO by key press, not by distance. Validator report: .tmp\b1-validation-report.md.
