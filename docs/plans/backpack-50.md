# Plan: backpack 40 -> 50 slots (5 rows), pak-only, in zzGroundedQoL

Mode: prototype. Smallest thing that meets the acceptance. No UE4SS, ever.
Game build: Steam 18247588 (Grounded 1.4.7.x), UE 4.27, IoStore. Evidence: `.tmp/backpack-slots/` (legacy JSON of every asset below), `.tmp/backpack-slots/mod-research.md`.

## Chosen scope

Weighed against the plan-trimmer report (2026-11-29). No Owner-ask row is cut or narrowed.

**Keep**
- Probe first (count-only `MaxSize` 40->50 via the existing `EDITS` row, V1): proves the premise; stop and report if it fails.
- Slice A: player `MaxSize` 50, main screen (`IntConst` 4->5 plus the offsets), `UI_InventoryGridSection_Backpack` `MaxRows` 5, death pack `BP_Backpack_Player` + 5 LD twins to 60 (V5 needs it; "nothing breaking on drop").
- Tooling generalised to N assets with per-chunk exactly-once, size and readback checks and a multi-entry header. Smallest shape: keep the declarative table inside `transplant-bp.js`; extract `zen-transplant.js` only if the file grows past ~300 lines (structure rule, not speculation).
- Validation V1-V5 plus V6 (uninstall on a save COPY, record-only: Skippy/owner asked for it), validator run on V2/V4/V5 (outcome claim), baseline = known 40 slots/4 rows with one screenshot.
- Fast gate; README uninstall note ("empty 41-50 first", with V6 result); `qol-values.json` `backpackSlots`.
- One station smoke check inside V3 (open one station screen: no crash, items usable).

**Cut**
- `transplant-crosshair.js` migration (optional; no failure motivates it).
- `-Manual` scripted harness on `solo-test.ps1`: shrink to a short checklist plus manual SaveGames backup and `install-paks.ps1 -Undo`. Revisit only if the owner must run the checks.

**Defer (Docket item each)**
- Slice B, the 7 station screens (stay vanilla 4 rows; the acceptance names only the main and shared screens). Tell the owner via Skippy, since "main player inventory" could be read to include them.
- V7 (stations) rides with Slice B. V8 multiplayer stays owner-gated and out of the solo test; the "matching paks on all four PCs" note stays.
- Four-PC rollout choreography (needs the owner's go-ahead anyway): one sentence only until then.

**Constraints:** no game launches or heavy work on host7 until Skippy clears it (owner is in-game; a Command Deck release follows).

## Owner asks (verbatim)

| # | Ask | Plan row | Pass when |
|---|---|---|---|
| 1 | "look into increaseing storage slots in the backback (main player inventory)" | Feasibility done (findings below); this plan | Plan exists with a pak-only route |
| 2 | "check if other mods have done this in the past first" | Done: Nexus 167 "100 Inventory Slots" is count-only (slots 41+ hidden on the main screen), unmaintained, crash reports; no pak-only UI-fixing mod exists. Report: `.tmp/backpack-slots/mod-research.md` | Report written (done) |
| 3 | "Build ours, 50 slots (5 rows): plan first, then build and test solo on host7" | Slice A (count, death pack, main screen, shared section), Slice B (7 station screens), Validation (solo on host7) | All Validation checks pass solo on host7 |

## Goal and acceptance

The player backpack holds 50 slots shown as 5 clean rows of 10 on every screen that shows it, saves and reloads, and survives death. Delivered inside the existing pak set (`zzGroundedQoL_P` + `zzGroundedQoL_BP_P`, no new pak file), so join/drop and install scripts are unchanged.

- Count: `InventoryComponent.MaxSize` 40 -> 50 (`BP_SurvivalPlayerCharacter` export 164; plain int, not replicated, not saved).
- Death pack: `BP_Backpack_Player` `InventoryComponent.MaxSize` 50 -> 60, plus the `LD_Backpack_Player*` twins (stock: base 50, the four gendered variants 40) all -> 60, so 50 items + full gear drop into one pack.
- Main screen `UI_InventoryInterface`: `PopulateItemGrid(IntConst 4, IntConst 10)` -> `(5, 10)` (bytecode `1D 04000000 1D 0A000000`, same size); `ItemGridInvalidationBox` slot (CanvasPanelSlot_3, Offsets T-232 B360) -> T-322 B450; `BackpackHeader` (CanvasPanelSlot_16, T-424.54) and `InvalidationBox_17` (CanvasPanelSlot_21, T-427.2) move up 90.
- Shared section `UI_InventoryGridSection_Backpack` `PlayerInventoryGrid.MaxRows` 4 -> 5 (covers Lost & Found, Resource Analyzer, Item Duplicator, Item Enhancement).
- Station screens (Slice B): `PlayerInventoryGrid`/`PlayerInventory` `MaxRows` 4 -> 5 in UI_DisplayCase (exp 103), UI_GardenInterface (235), UI_ItemProcessingInterface (121), UI_PetHomeInterface (161), UI_ProductionInterface (105), UI_RecycleInterface (85), UI_WaftInterface (147), plus a slot-offset fix only where the 5th row clips.
- Already fine, untouched: chest backpack side (`UI_Container_BackpackSide`), hotbar quick-slot picker, PheromoneBroadcaster (3-row default, leave).
- Every value is a same-size in-place edit on the stock zen chunk (all are serialized int/float tags or IntConst bytecode), so nothing goes through `retoc to-zen` (GOTCHAS: to-zen corrupts the player BP and splits widget bundles).
- Slot counts must stay multiples of 10 (rows of 10). The value lives once, in `tools/pak/qol-values.json` (`backpackSlots: 50`); rows = slots / 10 feeds the UI edits.

## Tooling change (first part of Slice A, after the probe)

`tools/pak/transplant-bp.js` handles one fixed asset (`BP_ID`) with a fixed 3-row `EDITS` list and a one-package container header.

1. Extract the zen-chunk mechanics into `tools/pak/zen-transplant.js` (library, no CLI): parse name map / export map / bundle order to find an export's data region; `editTag(export, base, value, int|float)` (existing 13-byte tag pattern, exactly once in the export region); `editBytes(export, stockHex, newHex)` (raw pattern, exactly once, same length; for the IntConst pair); build a container header with N store entries (each entry copied from the stock header, imported-id arrays repacked after the entry table with offsets rewritten); pack-raw twice for the container id; verify.
2. `transplant-bp.js` becomes the CLI over a declarative table `tools/pak/transplant-table.js`: per asset {package path, chunk id hex, edits[]}, with values read from `qol-values.json`. The current three player-BP rows move into it unchanged, plus MaxSize; then the death pack, LD twins and UI assets. Same output name `zzGroundedQoL_BP_P`, so `build-groundedqol.ps1`, `install-paks.ps1` and `sync-kids-paks.ps1` need no change beyond its log text.
3. Verify per asset: chunk differs from stock only inside the listed edits, size unchanged, readback equals patched; container header lists every chunk id once; `retoc verify` passes. Ends OK/FAILED as today.
4. `transplant-crosshair.js` duplicates the parser: move it onto the library only if it is a few-line change; otherwise leave it and file a Docket item.

Size: the library ~150 lines, the table ~60; both well under the 800-line cap.

## Slice A: count + death pack + main screen + shared section (one developer, ~120k tokens)

0. **Probe first (cheap, decides the slice):** add only the `MaxSize 40 -> 50` row to the existing `EDITS` in `transplant-bp.js` (no tooling change), build, install solo on host7 (UE4SS off, copied world), open a chest. Pass: the chest's backpack side shows 5 rows and items move into slots 41-50. Also record what the main inventory screen shows (expected: 4 rows, slots 41+ hidden, matching mod 167). If the probe fails (no 5th row, crash, slots refuse items), stop and report: the count is not the only gate.
1. Tooling change above; port the probe row and the existing three rows onto the table; build; check the BP chunk bytes are identical to the probe build.
2. Add rows: death pack (BP + 5 LD), `UI_InventoryInterface` (IntConst + 4 offsets), `UI_InventoryGridSection_Backpack` MaxRows. Look up each chunk id once from `retoc list` on the stock utoc.
3. Build, fast gate, then solo in-game checks V2-V5 (Validation).
4. Docs: GOTCHAS asset table rows, FEATURES, README uninstall note (after V6 result), CHANGELOG.

## Slice B: the 7 station screens (one developer, ~80k tokens)

1. Add the 7 `MaxRows 4 -> 5` rows to the table; build; fast gate.
2. Solo in-game: open each station with 50 items in the backpack; screenshot each. Pass per screen: 5 rows of 10, none clipped, the station's own panels (recipe list, ingredients, production grid) not covered, scroll or click reaches slot 50.
3. Where a screen clips: one offset row per affected CanvasPanelSlot (same method as the main screen), re-check that screen only. A screen that cannot fit without a redesign stays at MaxRows 4 with a scroll check (can slots 41-50 be reached?) and is reported, not redesigned.
4. Lost & Found, Resource Analyzer, Duplicator, Enhancement are covered by Slice A's shared section; check them here too (one screenshot each).

## Validation

- Metric: in-game behaviour of the 50-slot backpack per check below, each pass/fail with a screenshot or written observation.
- Baseline (stock pak set, measured once on the same copied world before installing the new build): backpack 40 slots, 4 rows on main, chest and station screens; death pack holds 50.
- Target: every check below passes; V6 outcome recorded (it is a measurement, not pass/fail).
- Method: all on host7, solo, UE4SS off (`dwmapi.dll.off`), on a **copied world** (SaveGames folder backed up first and restored after). Install via `scripts\install\install-paks.ps1`. Owner-run steps are one command: extend `scripts/test/solo-test.ps1` with `-Manual` (back up SaveGames, install, launch, wait for the game to exit, restore paks and saves; `-DryRun`; ends OK/FAILED); the owner (or the developer via screenshots in an interactive session) follows the checklist below in game. Launch only when the owner is not playing.

| # | Check | Pass |
|---|---|---|
| V1 | Probe (Slice A step 0): count-only pak, open a chest | Backpack side shows 5 rows; items go into slots 41-50 |
| V2 | Main inventory with 50 items | 5 clean rows of 10, header and grid not overlapping, slot 50 clickable, sort works |
| V3 | Shared section screens (Lost & Found, Resource Analyzer, Duplicator, Enhancement) | 5 rows, nothing clipped |
| V4 | Save, quit to menu, reload; also full game restart | Items in slots 41-50 still there |
| V5 | Die with 50 items + full gear equipped, recover the pack | Every item recovered, one pack |
| V6 | Uninstall on a **copy** of the save: fill 41-50, save, quit, `install-paks.ps1 -Undo`, load the copy | Record what happens to slots 41-50 (kept hidden / dropped / lost); reinstall and reload, record again. Result goes in the README |
| V7 | Station screens (Slice B), each of the 7 | 5 clean rows, station panels intact |
| V8 | Multiplayer: host7 hosts or joins host3 with matching paks, both at 50 slots, play 10 min, client death + recover | **Only after owner approval** (host3 is the owner's wife's PC). No crash; both see 5 rows |

Who measures: the validator re-runs V2, V4, V5 from the plan, not the developer's report; V6 and V8 are owner-gated.

## Install / rollout (all four PCs together)

Inventory size is not replicated: a mismatched PC shows wrong rows or unreachable slots (mod 167 page). So the release goes to all four PCs in one sitting, game closed everywhere:
1. host7 and host3: `scripts\install\install-paks.ps1 -GameDir <GameDir>` (`-DryRun` first; SHA256 of the tested binaries in the release notes, per GOTCHAS "to-zen not deterministic").
2. host6 and host5: `scripts\install\sync-kids-paks.ps1` (mirrors host3's `*_P` set).
3. Update `07-our-setup.md`. host3 install only on the owner's go-ahead.

## README uninstall note

`mods/GroundedQoL/README.md` "Uninstall": empty backpack slots 41-50 into a chest before removing the mod, then the V6 result in one line (what happens if you do not). All players remove it together.

## Risks

- Native code may cap at 40 somewhere the UI does not show (sorting, auto-pickup, crafting pulls). V1/V2 catch it; mod 167 suggests the count works.
- Uninstall with items in 41-50 may lose them (V6 measures; README warns).
- The gendered death-pack LD variants are stock 40, not 50; which one spawns at runtime is unknown, so all are edited and V5 decides.
- Main-screen 90 px shift may collide with other main-screen widgets (equipment, crafting tabs) at some resolutions; check at the owner's resolution only.
- Game patch makes every transplanted chunk stale: the exactly-once stock-value check fails the build (existing behaviour).
- Mods touching the same assets (mod 167, Absolute Perfect Block) conflict; none are installed (07-our-setup.md).

## Out of scope

More than 50 slots or a configurable count beyond editing `qol-values.json`; scroll boxes; PheromoneBroadcaster; chest/container capacity; Grounded 2; running mod 167; migrating `transplant-crosshair.js` beyond a trivial move; any host3 or kids' PC change before the owner approves.

## Fast gate (per slice, < 2 min, no game launch)

`node --check` on the touched JS; `scripts\pak\build-groundedqol.ps1 -GameDir <stock-only copy>` ends OK (includes the per-chunk diff/readback/`retoc verify` and the stock-value baseline); `install-paks.ps1 -DryRun` lists the same six files.
