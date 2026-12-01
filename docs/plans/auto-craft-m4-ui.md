# docs/plans/auto-craft-m4-ui.md

## Chosen scope (lead, 2026-12-01; trimmer report .tmp/m4-trim.md)
Build order stays: M2c fix build, owner F8 retest, then M4. Four slices, no owner row cut.
1. **S1 spike (kept, timeboxed):** prove active station, highlighted recipe identity, bottom-bar label, row marker, key text on both machines; normal Craft/Take All/Close intact; pak route vs DLL-only chosen on evidence; NO-GO stops M4. Reuses the M2c fix's widget evidence.
2. **S2 AUTO end to end (merges old S3-S5, S7 for AUTO):** direct toggle via EditRecipe/Commit; off preserves chest; marker after successful save; keys on the existing input boundary. Packaging only as needed.
3. **S3 CHEST end to end (merges old S6-S7 for CHEST):** arm from the screen, look-and-press chest, armed press routed before world-clear; invalid target rejected.
4. **S4 validate + hand off (old S8):** remove spike controls; autocraft_check cases; one independent validator run on the final build on both machines covering rows 8/3/6 evidence; docs limited to the research/contract record, README workflow, STRUCTURE entry.
**Cut:** old S2 shared packaging extraction (touches working transplant tools); the SelectionActions extraction (route at Input.cpp, extract only if it crowds); per-slice worktrees and 3-file caps (one worktree per repo, record final SHA pair); full before-build replay (reuse M2c evidence, note UI baseline absent); the expanded fault/config matrix (kept in code: save-before-present, host gating, missing-widget refusal, input exclusions); the multi-repo doc sweep.
**S1 offline finding (2026-12-01, .tmp/m4-s1-pak.md, GroundedQoL branch autocraft-m4-s1 e47a931):** NO pak is needed for AUTO and the row icon: the stock Refinery/Wheel screen (UI_ProductionRecipeInterface_C) already ships a hidden `AutocraftRecipe` bottom button and a hidden `SelectedAutoCraftGears` icon per recipe row (with `SetSelectedForAutoCraft`). Route = stock widgets toggled by the DLL (show, relabel "F8 AUTO", set row icon). CHEST: bar has 6 buttons, all used; route = DLL-created CHEST button at runtime (alt: one AUTO label carrying the CHEST hint). Hazards: mouse click on AUTO runs the game's own AutoCraftSelectedRecipe (forbidden by the plan: make unclickable or intercept and run our toggle); clear stray gears after list rebuilds; check station type (all production machines share the screen). Pak slices (old S2/S3 packaging) are therefore dropped; the pak work is the stock-contract check only. Live proof still the S1 spike.
**Skippy decisions (2026-12-01):** intercept `AutoCraftSelectedRecipe` so a real mouse click on the game's own AUTO button runs our toggle (hotkey stays as backup); show our AUTO only on the Refinery and Spinning Wheel (shared screen: station-class allowlist, hidden elsewhere).
**Deferred (dk):** fully in-UI chest picker; fault/config matrix; doc sweep.
**Kept despite trimmer:** key-collision check in the owner's bindings, station-specific row matching and recycled-row cleanup, package-overlap check with installed QoL overrides (backpack trio).
**Validation bar:** checked once by Sol sign-off 2026-12-01: BAR OK (.tmp/m4-bar.md). Baseline = validator on the accepted M2c SHA before M4 dispatch (pending the fix build). Note: the Validation section's pak-without-native / non-authoritative-client legs are deferred with the fault matrix (dk-9cce7861); sign-off listed them, so if final sign-off demands them they run then.

## Owner asks (verbatim)

No asks are narrowed. PASS evidence is pending independent live validation.

| # | Owner's words (verbatim, with source) | Slice | Real-data acceptance check | Status |
|---|---|---|---|---|
| 8 | "the recipes shown in the machine dont match the recipes in the list when cycling through f8 / however i would prefer to have a ui visual inside the machine, a button shown at the bottom like the space(craft) button that selects a recipe for auto crafting, with an icon indicating that for that recipe / the auto craft started performing the work but is not outputing into the chest" - owner live test relayed by Skippy 2026-12-01 | S1 verifies M2c inputs; S3â€“S7 deliver M4; S8 validates all three parts | On both real machines, compare memorized rows and displayed names; mark the highlighted recipe using the bottom bar; observe its row icon and output arriving in the assigned chest. PASS requires screenshots, inventory counts and independent report references for (a), (b), and (c). | kept |
| 9 | “ive closed, it did not show the real name but im not concerned about that with the ui changes we wont need f8 and that code will need to be removed” — owner live test relayed by Skippy 2026-12-01 | M4 S2/S3 | When the in-machine AUTO button lands, the F8 recipe-select/cycle code and its messages are REMOVED (not hidden); the F8 display-name chase is dropped (moot; names were still row names on 621D3765, the game UI shows the real names). Kept: the chest flow only. Chosen key: F10 = CHEST (arm from the machine screen, then F10 while looking at the chest assigns); F8 is gone entirely (no F8 AUTO hotkey backup; AUTO is the mouse-clicked game button); station-clear is not kept (AUTO off preserves the chest; assigning another chest replaces it) unless the owner asks. | PASS = grep shows no F8 key poll, no recipe cycle code, no cycle messages in the DLL; AUTO + CHEST work in-screen; owner confirms. | open |
| 10 | “Auto should work without a chest, bo chest means no output i can manually pick it up” — owner live test relayed by Skippy 2026-12-01 | M4 (loop rule) | A station with AUTO on and no chest keeps crafting; output stays in the machine's own production queue for the player to take; it stops (no ingredient use) when the machine's queue is full and resumes when the player takes items. With a chest linked behaviour is unchanged (drain to the chest). The “no output chest yet” hint is removed or softened to a one-time “output stays in the machine” note. | PASS = owner sets AUTO on a machine with no chest: it crafts until its queue is full, items are takeable, crafting resumes after take; log shows the queue-full stop with zero ingredient use. | open |
| 11 | “if a machine is auto the recipe should already be selected instead of the default 1st option” — owner live test on 24D83110, relayed by Skippy 2026-12-01 | M4 (screen adapter) | Opening the screen of a machine that has AUTO on pre-selects/highlights its auto recipe (not the default first). Related owner bugs same test: “opening an existing auto machined has the auto button greyed out so i cant stop it” and “the auto buttons disapeaed again” (AUTO must always be clickable and stay visible on Refinery/Wheel). | PASS = owner opens an AUTO machine: its recipe is highlighted, AUTO is clickable and turns it off; buttons stay across reopen/alt-tab. | owner PASS 2026-12-01 on fix7 EB1D8534 (commit 347470b): "so far auto looks great" (AUTO never grey, recipe highlighted, no shift, buttons never lost over a full session); watch the sweep line `found a screen no event reported` |
| 12 | “is there no way to get the buttons added before opening the screen? seeing them come in moves the buttons around and is distracting” — owner live test (fix4) relayed by Skippy 2026-12-01 | M4 (screen adapter) | AUTO and CHEST buttons are present the instant a Refinery/Wheel screen is first drawn; no visible shift or late appearance. | PASS = owner opens several machines repeatedly: buttons appear with the screen, nothing moves; log shows apply within the same frame as `tracking`. fix5 (C7981999) is the attempt. | owner PASS 2026-12-01 (fix5: buttons no longer shift or flash in) |
| 3 | output goes to ONE assigned chest; production stops when that chest is full - brief ask 3 | S4, S7â€“S8 | Assign chest A through the UI workflow. A refinery batch requiring five spaces consumes nothing with capacity for four; capacity for five permits exactly one batch. A nearer machine and unassigned chest receive nothing. PASS requires before/after UI counts. | kept |
| 6 | "Config? Thats dumb we need it in game not out of the game hpw are we going to select chests and recipes optins out of the game" - owner correction relayed by Skippy 2026-12-01 | S4â€“S8 | Select and toggle a recipe inside its machine; arm CHEST, close the screen, look at a chest and press again. Fully restart and confirm both selections persist without editing files. PASS requires a continuous interaction recording and restart evidence. | kept |

Source: `docs/plans/auto-craft.md`, Owner asks rows 8, 3 and 6.

## Goal

Add host-operated AUTO and CHEST key labels to the Refinery and Spinning Wheel crafting screens. AUTO toggles the highlighted memorized recipe and marks its row; CHEST begins the existing look-and-press chest assignment workflow, with persistence through `AutoCraft.stations.json` and world F8/F10 controls retained.

Diagnosis: none for M4â€™s new UI. Row 8â€™s recipe-list and output-drain bugs belong to the parallel M2c fix; its verified results are prerequisites, not fixes claimed by this plan. If those prerequisites fail, return the bug to its diagnosis workflow rather than expanding M4.

## Placement

Path prefixes:

- **R:** the RecycleToInventory implementation worktree, based on `~\projects\.worktrees\RecycleToInventory\autocraft-m2` plus the accepted M2c changes.
- **Q:** a GroundedQoL worktree based on the approved pak branch, incorporating relevant `smithing-backpack-row` changes.
- **G:** this Grounded documentation repository.

| New or changed path | Responsibility and reason |
|---|---|
| `R/src/autocraft/experiments/AutoCraftExperiments.cpp` | Temporary opt-in spike using the existing experiment entry point. Verify live widget identities and setters; remove temporary mutation controls before integration. |
| `Q/tools/pak/autocraft-ui/widgets.js` | Feature-specific asset patch specification, stock assertions and read-back assertions. Target package paths come from S1 evidence. |
| `Q/tools/pak/zen-package.js` | Extract genuinely shared stock Zen parsing/packing/read-back mechanics used by the existing transplant tools and M4 where applicable. No UI policy. |
| `Q/tools/pak/transplant-bp.js`, `Q/tools/pak/transplant-crosshair.js` | Change callers to the extracted mechanics; retain their existing feature-specific patch tables. |
| `Q/scripts/pak/build-autocraft-ui.ps1` | Build the separate `zzGroundedQoL_AutoCraftUI_P` trio, verify it and record hashes/build identity. Reuse `scripts/lib/owner-run.ps1`. |
| `R/src/autocraft/ui/StationApi.hpp`, `.cpp` | Add direct highlighted-recipe toggling through the existing copy â†’ atomic save â†’ live replacement boundary. Preserve chest assignment when turning AUTO off. |
| `R/src/autocraft/ui/CraftingScreen.hpp`, `.cpp` | Screen adapter: identify the active machine, read highlighted/row recipe identities, and update labels/icons through verified reflected setters. |
| `R/src/autocraft/ui/SelectionActions.hpp`, `.cpp` | Selection workflow and context routing. Extract world selection/clear actions from `Input.cpp`; own screen actions and pending chest assignment. |
| `R/src/autocraft/ui/Input.cpp` | Retain key polling and game-thread dispatch; forward actions to `SelectionActions`. Do not accumulate widget reflection here. |
| `R/CMakeLists.txt` | Register the two new native modules explicitly. |
| `R/tools/autocraft_check.cpp` | Extend established offline checks for recipe-off/chest-preservation and persistence invariants. |
| `G/docs/research/auto-craft-m4-ui.md` | Verified widget contract, spike verdict, exact reproduction commands and acceptance evidence index. |
| Documentation paths listed under Docs | Explain the delivered workflow, limitations and layout. Update in separate small documentation slices. |

**Pak versus DLL:** choose hidden pak templates for two bottom-bar labels and one recipe-row icon, with the DLL controlling their text/visibility. Reuse existing game artwork. All templates start collapsed and have no inherited vanilla auto-craft action.

The DLL owns eligibility, input, selected recipe identity, chest arming and persistence. It must use a verified widget setter such as reflected `SetVisibility`; a raw property-byte write alone may not update Slate.

A DLL-only approach is a bounded fallback during S1, permitted only if it proves the same bottom-bar placement and row icon using existing widget construction/attachment functions. A floating HUD message does not satisfy the ask. Record the selected route before proceeding and omit unused pak work if the DLL-only route wins.

Existing `AutoCraftWorld.cpp` is approximately 597 lines and already spans several responsibilities. Add no screen logic there. Keep every code file below approximately 800 lines; extract by responsibility before crossing the cap.

## Sequence

Every slice gets its own branch and worktree under `~\projects\.worktrees\<repo>\autocraft-m4-sN`. Cross-repository slices use matching suffixes and record the exact SHA pair. Limits below count tracked files; generated assets and evidence captures remain ignored.

### S1 â€” essential â€” Go/no-go spike

**Files, maximum three:** `Q/.../widgets.js`, `R/.../AutoCraftExperiments.cpp`, `G/.../auto-craft-m4-ui.md`.

First pin the M2c SHA and evidence establishing:

- Memorized recipe source and exact display names.
- Crafting widget class chain, active station reference and highlighted-recipe property.
- Bottom-bar widget identities, recipe-row class and live row enumeration.
- Successful output delivery to the assigned chest.

The inspected tree still uses crafting-tag recipe enumeration; these contracts are not already proven.

On a copy world, prove:

1. The actual screen package can display an additional bottom-bar label and a hidden row marker after packaging, boot and screen opening.
2. The DLL reads the highlighted recipeâ€™s stable row identity correctly while the owner changes selection on both machines.
3. The DLL can identify rows belonging to that active screen and show/hide the marker without changing another screen.
4. Label text can reflect the actual configured key names.
5. The screen closes, reopens and rebuilds its rows successfully; ordinary Craft, Take All and Close still work.

Investigate the previously reported hidden `AutocraftRecipe` widget first, but verify it live. Do not invoke its existing `AutoCraftSelectedRecipe`/trigger-production behavior as the sidecar write path.

**Fast gate:** stock assertions, package read-back/import/bundle checks, native build.  
**Owner-visible check:** one live label and one correctly matched row marker, with highlighted-row identity evidence.

**GO:** both machines meet all five checks. Record exact package paths, property/function names, parameter layouts and chosen packaging route.  
**NO-GO:** stop M4 expansion if neither template nor DLL-only placement works. Report the missing contract without substituting world-only controls.

Timebox to one short spike session. Do not turn widget serialization repair into an open-ended prerequisite.

### S2 â€” essential on the pak route â€” Extract shared packaging mechanics

**Files:** `Q/tools/pak/zen-package.js`, `transplant-bp.js`, `transplant-crosshair.js`.

Extract only mechanics M4 actually shares. Both existing transplant callers change here; their patch specifications remain local.

**Fast gate:** rebuild against the same stock input and prove patched chunks/header content matches the pre-extraction results.  
**Owner-visible check:** existing backpack and crosshair presentation is unchanged.

Tradeoff: keep feature-specific conversion and repair assertions local; do not build a general Unreal asset framework.

### S3 â€” essential on the pak route â€” Finish hidden templates and packaging

**Files:** `Q/.../widgets.js`, `Q/scripts/pak/build-autocraft-ui.ps1`, `Q/STRUCTURE.md`.

Create or repurpose neutral templates for AUTO, CHEST and the row marker. Preserve the stock Space CRAFT, W TAKE ALL and Esc CLOSE controls. Default visibility is collapsed, including when the DLL is absent.

Compare the package set with installed QoL overrides. Any overlapping package must contain the combined approved edits; load order must not silently discard backpack changes.

**Fast gate:** baseline assertions, exact package allowlist, template read-back, import/bundle/arc checks and hashes.  
**Owner-visible check:** the screen loads normally with the pak alone; experimental enabling shows readable controls without covering existing content.

### S4 â€” essential â€” Add direct recipe toggle

**Files:** `R/.../StationApi.hpp`, `StationApi.cpp`, `tools/autocraft_check.cpp`.

Add a game-thread API taking the station and verified highlighted recipe identity:

- Same currently enabled recipe â†’ off.
- Different eligible memorized recipe â†’ replace the selected recipe and enable AUTO.
- Invalid station/recipe â†’ reject without mutation.
- Off preserves the assigned chest.

Use existing `EditRecipe` and `Commit`; never use `ClearStation` for AUTO-off. Leave `CycleRecipe` available to the fallback workflow.

**Fast gate:** native build and existing checker with added preservation/rejection cases.  
**Owner-visible check:** through the opt-in spike entry point, toggle a real highlighted row on/off and confirm its chest remains assigned after restart.

### S5 â€” essential â€” Add the active-screen adapter

**Files:** `R/.../CraftingScreen.hpp`, `CraftingScreen.cpp`, `CMakeLists.txt`.

Implement the S1 contract without guessed names or offsets.

Eligibility requires an active local crafting screen, host authority and `AllowedStationClass` for its actual station. `KindOf == Station` is insufficient because it includes unsupported machines.

Scope row access to that screenâ€™s widget tree. Match stable recipe identity, never row index or display text. Collapse all nonmatching markers, including recycled rows. Recompute on screen/selection changes and link-store revision changes.

Use existing object-array lifetime checks before accessing cached objects. Discard screen caches on close/world change. Avoid a global object scan on every `ProcessEvent`.

**Fast gate:** native build and explicit missing-property/missing-template refusal.  
**Owner-visible check:** only supported host screens display controls; changing highlight does not move the AUTO marker until a selection is committed.

### S6 â€” essential â€” Extract and implement selection workflows

**Files:** `R/.../SelectionActions.hpp`, `SelectionActions.cpp`, `CMakeLists.txt`.

Prepare the extracted world actions and new screen routing; activate them in S7.

Use existing configured keys:

- Default **F8 AUTO** inside the supported screen.
- Default **F10 CHEST** inside the supported screen.
- Existing world F8 select/cycle/assign and F10 clear remain available.

S1 must inspect the real ownerâ€™s game bindings and test these keys for secondary actions. They are candidates, not proven universally unbound keys. A collision blocks that pair; select a verified unused pair through the existing key configuration and display the actual names. General automatic conflict detection is P2.

CHEST captures the screen stationâ€™s endpoint, gives an on-screen instruction, and survives closing the crafting screen. The next CHEST press while looking at a valid chest calls `AssignChest` for that captured station. Existing F8-at-chest also completes the armed assignment.

While armed, consume CHEST before world-clear handling. Reject machines/non-chests without changing links. Clear arming after success, world change, or selecting another station. Pressing CHEST again while still in the same screen cancels arming.

**Fast gate:** compile the extracted workflow without changing active callers yet.  
**Owner-visible check:** no behavior change before activation.

### S7 â€” essential â€” Connect input and presentation

**Files:** `R/.../Input.cpp`, `SelectionActions.cpp`, `CraftingScreen.cpp`.

Change the input caller to the extracted router. Dispatch supported-screen actions before the existing cursor/menu rejection; retain that rejection for ordinary world actions.

Keep input handling on the existing game-thread listener, independently of the 1 Hz production loop. Refresh presentation after successful persistence, never optimistically after a failed save. Missing highlighted recipe disables AUTO while leaving CHEST available for a valid station.

**Fast gate:** native build; verify one press produces one action and holding a key does not repeat.  
**Owner-visible check:** complete AUTO toggle, recipe replacement, CHEST assignment, restart and fallback workflows on both machines. Verify normal Space/W/Esc behavior.

### S8 â€” essential â€” Independent acceptance and handoff

**Files:** remove spike-only mutation code in `R/.../AutoCraftExperiments.cpp`; update `G/.../auto-craft-m4-ui.md`. Documentation follows in batches of at most three files, each in its own `autocraft-m4-docs-N` worktree/branch.

**Fast gate:** final native/pak checks and exact artifact hashes.  
**Owner-visible check:** independent Validation below; map each owner row to PASS evidence.

Before implementation item writes, run `docket guide`, then use filtered `dk list --json` and `dk show --json`. Claim work in the appropriate worktree and release it when finished; run `dk check` before pushing.

File the deferred **fully in-UI chest picker** through Docket, linking this milestone. Do not design it here. This plan-only session creates no item or repository file.

## Tests

- Extend `R/tools/autocraft_check.cpp`: recipe replacement preserves the single chest; off preserves the chest; invalid recipe rejection preserves serialized state; round-trip retains the final recipe/chest pair. These support invariants, not owner PASS evidence.
- Put pak baseline/read-back assertions in `Q/tools/pak/autocraft-ui/widgets.js`: expected exports, neutral actions, collapsed defaults, row marker presence and allowed package changes.
- Record live cases in `G/docs/research/auto-craft-m4-ui.md`: both stations, multiple memorized recipes, scrolling/recycled rows, another station of the same class, unsupported shared-screen users, menu/chat exclusion, invalid chest target, restart and world fallback keys.
- Exercise an unwritable sidecar in the disposable test environment: rejection must leave the icon and live selection unchanged.
- No new CTest framework. M2c bug reproductions remain in that fixâ€™s evidence.

## Verification

The planner has read sources only; no build or test is claimed.

From the native worktree, the implementer runs the documented commands:

- `powershell -File scripts\build.ps1`
- `out\aobcheck.exe C:\Tools\ghidra-proj\Maine-Win64-Shipping.exe`
- `out\autocraft_check.exe`
- `out\reflection_check.exe` with the copy world running. Its zero-exit `SKIPPED` result is not PASS.

Preview native staging with `powershell -File scripts\deploy.ps1 -AutoCraft -GameDir <staged-game>`; apply the prepared deployment with `-Apply`, game closed.

For pak extraction regression, run the documented `powershell -File scripts\pak\build-groundedqol.ps1 -GameDir <stock-only-game>` and the existing crosshair build.

S3 introduces the new command `powershell -File scripts\pak\build-autocraft-ui.ps1 -GameDir <stock-only-game>`. It must include read-back verification and publish hashes. Test the exact resulting trio; do not rebuild after acceptance and substitute new binaries.

Keep UE4SS disabled while retaining the native AutoCraft `dwmapi.dll` proxy. Existing pak smoke scripts that rename every `dwmapi.dll` cannot be used unchanged for this hybrid test.

## Validation

- **Claim:** The host can select a machineâ€™s memorized auto recipe inside its crafting screen, see the correct row marker, assign its sole output chest in game, and retain those choices after restart while full-chest protection remains effective.
- **Metric:** Deterministic PASS/FAIL per owner-ask checkpoint; ingredient/output deltas in items; count of unintended destinations and incorrect row markers.
- **Method:** Independent `validator` following `~\.claude\agents\validator.md`. The orchestrator stages builds on host7; the validator does not install them. Use a disposable copy of the ownerâ€™s real world, no production secrets, identical game build/QoL configuration, and recorded native/pak SHA pairs and artifact hashes.
  1. Freeze a save with a Refinery, a Spinning Wheel, two same-class stations with different selections, assigned chests, a closer unassigned chest and a closer competing machine. Record memorized rows, names and actual recipe quantities through the game UI.
  2. On each SHA, open both target screens and record whether AUTO/CHEST exist. On the after build, select two different real rows, toggle the active row off/on, scroll away/back, close/reopen and switch stations. Require exactly the appropriate station-specific marker. Check an unsupported screen sharing the identified widget class.
  3. Arm CHEST, close with Esc, reject a machine target, then assign chest A by pressing CHEST at it. Repeat with chest B to prove replacement. Confirm Space CRAFT, W TAKE ALL and Esc CLOSE still function. Confirm world F8/F10 fallback separately.
  4. With an empty production queue and real refinery ingredients, give the assigned chest capacity for four of the five outputs. Observe for ten seconds: no new batch and no ingredient consumption. Free capacity for five, provide exactly one batchâ€™s ingredients, and observe one completed batch reaching that chest. Count the station, assigned chest, competing machine, unassigned chest and player inventory. Confirm the wheel also delivers its selected output.
  5. Save, fully exit, restart and reopen both machines. Require the same recipe markers and chest assignments; run another real batch without file edits.
  6. Test the pak without the native feature and a non-authoritative client: controls remain hidden/inert. Test the native feature without the UI pak: world fallback remains usable.
  
  For the before SHA, record absent UI checkpoints explicitly and use its existing world controls for the output/capacity checks. A failure of M2c recipe-list or delivery prerequisites blocks M4 acceptance. If the real recipe quantity differs from five, or the environment cannot reproduce the stated fixture, report INCONCLUSIVE and revise the method before implementation.
- **Runs:** One per SHA for this deterministic acceptance sequence.
- **Target:** All after checkpoints PASS; zero wrong-row markers, wrong-station edits or unintended transfers; zero ingredient consumption during insufficient capacity; recipe/chest persistence on both machines. The before run records the missing in-machine UI.
- **Baseline:** pending. The orchestrator obtains the validatorâ€™s pre-M4 report on the accepted M2c SHA before developer dispatch.

## Docs

Update only delivered behavior and verified findings:

- `G/docs/research/auto-craft-m4-ui.md`: widget contract, spike verdict, reproduction steps and owner-row evidence links.
- `G/docs/plans/auto-craft.md`: link M4 and its eventual acceptance report.
- `G/docs/ARCHITECTURE.md`: correct the stale â€œour own mods are pak-onlyâ€ statement.
- `G/docs/DECISIONS.md`: hidden templates plus DLL control, contextual keys and deferred chest picker.
- `G/docs/GOTCHAS.md`: shared-widget scope, packaging uncertainty and preserving the native proxy during tests.
- `G/docs/FEATURES.md`: mark M4 validated only after the independent report.
- `G/STRUCTURE.md`: add the M4 plan/research locations and native mod entry.
- `R/README.md`: screen workflow, fallback keys, sidecar persistence and verified status.
- `Q/STRUCTURE.md`, `Q/docs/ARCHITECTURE.md`, `Q/docs/GOTCHAS.md`: optional UI package, shared packaging module, exact build route and overlap restrictions.

## Open questions / assumptions

- Exact widget/package/property names remain S1 inputs. Earlier research names are leads, not established contracts.
- The pak pipelineâ€™s proven widget work uses same-size stock Zen edits. Structural widget additions are unproven; DoorPost arc repair alone does not establish safety for this screen.
- The root architecture is stale about native mods. The native READMEâ€™s â€œnot run in gameâ€ status predates the owner report; the smithing worktreeâ€™s package-count documentation also trails its code.
- V1 uses keyboard labels, an existing icon and existing HUD confirmation. Mouse-click activation, controller prompts, localization expansion and general bind discovery are P2.
- AUTO-off prevents future batches; it does not cancel production already queued. Existing M2c handling of queued output remains authoritative.
- Persistence retains the existing sidecar schema and identity limitations. M4 adds no save migration, world-identity redesign or AFK guarantee.
- Shared widgets must remain collapsed outside an eligible active host screen. An unproven class-name match is insufficient.
- A failed feasibility gate or missing independent evidence leaves the milestone incomplete; it does not narrow the ownerâ€™s ask.

## Validation amendment (lead, 2026-12-01; scope unchanged, aligns Validation to Chosen scope; tell Skippy)
- **Obsolete, dropped:** leg 3 "confirm world F8/F10 fallback" (F8 removed in S2, F10 replaced by the Assign Chest flow, docs/plans/assign-chest.md); leg 6 "native feature without the UI pak: world fallback remains usable" (no UI pak exists; the UI is the stock widgets, S1 finding).
- **Pending owner decision:** leg 6 "non-authoritative client: controls remain hidden/inert". Deferred with the fault matrix (dk-9cce7861) in Chosen scope but still listed here; Skippy takes it to the owner.
- **Evidence method:** the validator cannot click the game. Legs 2-5 run as ONE scripted owner walk (docs/plans/auto-craft-validation-walk.md) on the after build 205712B5 (autocraft-m2 @ 19741d2), with the lead capturing AutoCraft.log and checker dumps at each step; the validator reads those captures plus the before identities (030F51BB, 95c023e: no UI) and issues PASS/FAIL per checkpoint.
- **Baseline:** before = 030F51BB (owner-verified M2c, no in-machine UI); UI checkpoints recorded as absent. Pending the validator's compare report.
