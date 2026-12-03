## Owner decision + Chosen scope amendment (lead, 2026-12-02)


**Owner decision 2026-12-02 (verbatim): "include the input reserve on the old near-player route in this build too."** Supersedes the "vanilla route input reserve DEFERRED" bullet below (dk-88f8c5e4 un-deferred). The vanilla-route reserve counts the exact player-relative pool vanilla crafting consumes (accepted point 1). New **slice C** (after A and B): (1) static diagnosis finds the engine's own aggregate ingredient count for the player's craft pool (the number the stock crafting screen/CanCraft uses: backpack + nearby/hauling sources, range rules); (2) slice C builds InventoryCounts' vanilla pool on that contract and removes the "not supported" wait; (3) live proof at the owner test (count vs real inventory, one vanilla station). Still one owner trip, after C lands. If the diagnosis finds no safe aggregate contract, report the blocker; no silent reduction.

**Owner answer (via Skippy choice card, 2026-12-02): accepted all 6 recommendations as written** (counts scope, per machine, steppers, 0 = Off with hard whole-batch bounds, pause-not-off, sidecar v2). Build order, owner decision 2026-12-02: B1 first, then the limiter on top of it. Base: `autocraft-radius-b1` 0993972 (B1 route + key-poller fix + evidence logging). B2 stays held.

Owner asks row 1 (above) stays kept whole; its status is now **accepted, building**. Mode: prototype.

Chosen scope amendment (supersedes the build base and count-source wording above):
- **Base** = `autocraft-radius-b1` 0993972, branch `autocraft-limiter` in its own worktree. Sidecar version: B1 added NO sidecar change (config-only), so limiter v2 is the next version; older DLLs reject v2.
- **Input reserve counts the B1 chest set** (the same cached eligible-chest snapshot and fresh counts the source selection uses; player inventory, station inventory and out-of-range storage excluded; unreadable/incomplete snapshot waits). Pool totals drive the reserve arithmetic; B1's one-sufficient-chest rule stays a separate admission condition. Reuse the existing ingredient aggregation (AutoCraftRules); do not write a second aggregator.
- **Vanilla route in this slice:** the output cap works on both routes; the input reserve on the vanilla route is DEFERRED (its source-fidelity proof, plan S1, is not built): with a reserve set on vanilla, the station waits with a clear reason rather than guessing. Filed to Docket.
- **Output cap** counts assigned chest + machine inventory + production queue units, deduplicated, per the plan.
- **S3 steppers** are in this build; fit/legibility on both machines is verified live at the next owner test (S1 layout proof folded in). `RuntimeBottomButton` extraction only as needed.
- Validation: the live test also supplies the B1 hard evidence (player distance + counts logged per batch/queue change); one validator compare at S4 per the amendment above.
## Chosen scope (lead, 2026-12-01; weighs the plan-trimmer's cut list, .tmp/limiter-trim.md)

Mode: prototype. Owner row 1 kept whole. Build order: after keybinds S2/S3 are accepted, on a branch off autocraft-keybinds; one game at a time.
- **S1 KEPT** (live proof that the input count matches what vanilla crafting actually consumes, incl. nearby/hauling sources and range; two readable steppers fit on both machines). Go/no-go gate kept; no-go returns to owner, no silent reduction.
- **S2 KEPT** (persist two values via StationApi; fresh counts before both production calls; committed output counted; whole-batch arithmetic; version-1 sidecar loads disabled; save failure leaves state unchanged). Reuse the existing ingredient aggregation in AutoCraftRules (watch int overflow), do NOT write a second aggregator in CraftLimits.
- **S3 KEPT** (two steppers, AUTO-only visibility, saved-recipe association). `RuntimeBottomButton` extraction DEFERRED: extract only the minimum the implementation shows is duplicated. Geometry reservation DEFERRED unless S1 shows a shifting problem.
- **S4 KEPT, consolidated:** one owner live-acceptance sequence (the seven Validation steps run as one pass on both machines incl. restart, queue accounting, save-failure, keybind regression). The pre-dispatch independent baseline report is CUT as a developer-dispatch prerequisite; baseline observations are captured in that same sequence. Whether sign-off will still demand an independent validator compare PASS (as the keybinds bar check did) is Skippy's call; if required, run one validator pass on the staged build at S4, not before dispatch.
- **Docs:** concise DECISIONS entry, GOTCHAS (player-relative ingredient availability, batch remainder, v2 downgrade), FEATURES status, one README paragraph; broad M4/F8/F10 cleanup DEFERRED to Docket.
- **Owner product answers needed (recommendations in "Owner questions" below):** counts scope, per machine, steppers, 0 = Off, pause-not-off, sidecar v2.

## Owner asks (verbatim)

| # | Owner's words (verbatim, with source) | Slice | Real-data acceptance check | Status |
|---|---|---|---|---|
| 1 | "we also need to work on adding a limiter to the machine screen shown when autocrafting is enabled, that will allow for two settings / dont craft if X of the base material is remaining or if y of the output material exists." — BRIEF, Owner ask | S1–S4 | On real Refinery and Spinning Wheel stations in a copy of the owner's world, set both limits in-screen; observe ingredient preservation, output stopping, automatic resumption, and persistence after restart. | kept |

The recommendations below resolve unspecified behavior; they are not recorded owner rulings. If either count access or in-screen controls cannot be proven, report the blocker rather than deliver a reduced feature.

## Goal

Add two persistent, per-machine AUTO limits: an input reserve and an output cap, editable on the machine screen while AUTO is enabled. Limit satisfaction pauses new automatic batches without disabling AUTO or obstructing finished-output collection.

Diagnosis: none (new feature; no reported regression requiring diagnosis).

Build order: **queue behind accepted keybinds S2/S3**, then implement against `autocraft-keybinds`. The inspected reading baseline is `autocraft-m2` at `19741d2b479dfe09cebd721e1a59b6f13f4585d7`; it is not the eventual implementation base.

## Placement

`G` = `~\projects\Grounded`. Source paths below are relative to the implementation worktree based on accepted `autocraft-keybinds`.

| New or changed file | Responsibility and reason |
|---|---|
| `src/autocraft/rules/CraftLimits.{hpp,cpp}` — new | Limit values, validation, ingredient aggregation and pure batch-admission decisions. No engine access. |
| `src/autocraft/InventoryCounts.{hpp,cpp}` — new | Read the proven vanilla ingredient pool and destination output totals on the game thread. Reuse existing inventory/production-queue readers; keep new counting responsibility out of `AutoCraftWorld.cpp`. |
| `src/autocraft/rules/StationLinks.{hpp,cpp}` | Store, parse, serialize and edit per-machine limits while preserving unrelated station settings. |
| `src/autocraft/ui/StationApi.{hpp,cpp}` | Expose limiter edits through the existing copy → atomic save → live replacement transaction. |
| `src/autocraft/AutoCraftLoop.cpp` | Call the limiter immediately before automatic crafting; retain existing draining, scheduling and authority checks. |
| `src/autocraft/rules/AutoCraftRules.{hpp,cpp}` | Name transient input-reserve, output-limit and unavailable-count waiting states. Arithmetic remains in `CraftLimits`. |
| `src/autocraft/ui/screen/LimiterControls.{hpp,cpp}` — new | Own the two steppers, saved-value presentation, widget lifetimes and click identification. |
| `src/autocraft/ui/screen/RuntimeBottomButton.{hpp,cpp}` — extraction | Extract only construction, labeling and click identification genuinely shared with `ChestButton`; leave chest-specific behavior in `ChestButton`. |
| `src/autocraft/ui/screen/ChestButton.cpp` | Adopt the extracted button primitives. |
| `src/autocraft/ui/screen/CraftingScreen.cpp`, completed keybinds `ScreenCommands.{hpp,cpp}` | Connect limiter presentation/lifecycle and dispatch through the accepted screen-context boundary. Do not repeat the keybinds extraction. |
| `tools/reflection_check/LimiterChecks.cpp` — new; `Checks.hpp`, `main.cpp` | Inspect ingredient-count contracts and required widget layout. Read-only inspection is not proof that calling an engine function works. |
| `tools/autocraft_check.cpp`, `CMakeLists.txt` | Add behavioral checks and register new sources in their actual consumers. |
| `G/docs/plans/auto-craft-limiter.md`, documentation under Docs | Specification, decisions and verified operating instructions. |

If S1 requires a new native count binding, place its count-specific binding in `InventoryCounts`, register its signature in `AutoCraftSignatures.hpp`, and include it in `aobcheck`. Prefer a verified reflected contract.

Current relevant files are below 800 lines: loop approximately 502, screen 472, station store 236. `AutoCraftWorld.cpp` is already approximately 635 lines with several responsibilities; do not grow it with proximity discovery. Keep each resulting code file below approximately 800 lines.

## Owner questions

### 1. Where are counts taken?

**Recommendation:** count inputs from the exact pool vanilla crafting can consume; count output in the assigned destination plus this machine's committed output.

| Location | What code can read today | Cost and limitation |
|---|---|---|
| Assigned output chest | Cached inventory, `ReadItems`, `CountRow` | A stack scan; cheap, but this is not necessarily an ingredient source. |
| Player inventory | `InventoryOf(PawnOf(pc))`, `ReadItems` | A stack scan; not proven to include equipment, hauling or delegated nearby sources. |
| Machine | Inventory and `ReadProductionQueue` | Small scans. `ProductionCount` counts queue entries, not output units. |
| Nearby storage | Experimental global discovery only | Full object scanning is expensive and does not reproduce vanilla eligibility or player-relative ranges. No production aggregate-count API is established. |
| Explicit `containerCraft` source chest | Already read by `FireContainer` | A stack scan; accurate for that existing alternative route. |

For vanilla input reserve, S1 must prove access to the actual craft-source aggregate, including applicable hauling/pallet and nearby-storage contributions. The known pawn offset `+0x1728` identifies a source component, not a verified aggregate count API. Do not substitute a station-radius search.

For output, sum matching output-item units in the assigned chest, machine inventory and production queue, including unfinished batches. Without a chest, count only the machine. Deduplicate any item represented in multiple collections. Exclude player inventory and unrelated chests.

**Tradeoff:** input totals follow the player's actual crafting access; output totals describe this machine's destination, not worldwide stock. Exact input access requires a bounded proof gate, but avoids displaying a reserve that protects the wrong inventory.

### 2. Per machine or per recipe?

**Recommendation:** one pair of limits per machine. Retain them through AUTO toggles, recipe changes and chest reassignment.

Apply them to the saved AUTO recipe, never the temporarily highlighted recipe. Recipe data has no “base material” marker: apply the same reserve independently to every distinct required ingredient, combining repeated requirements for the same item.

**Tradeoff:** this fits the existing single-recipe station record and avoids a recipe-settings catalogue. Changing recipes retains numbers whose usefulness may differ; the screen must make that association clear.

### 3. Number fields or steppers?

**Recommendation:** two mouse-operated steppers, labeled **Input reserve** and **Output cap**, visible only while saved AUTO is on, including while limit-paused. Use decrement/increment buttons with the saved value in their labels; one click changes one item.

Existing code proves creation and interception of `UI_BottomButton_C`, not editable text or spin-box contracts. Four compact buttons reuse that path. Prove bar fit at the owner's resolution/UI scale before committing to placement.

**Tradeoff:** steppers avoid new text-entry, focus and keybinding behavior, but large values require many clicks. If they cannot fit legibly, investigate a second in-screen row; config-only controls do not satisfy the ask.

Reserve geometry on supported screens where necessary to prevent existing buttons shifting; hidden controls must not accept clicks. Do not add limiter bindings or modify the Controls companion pak.

### 4. Does 0/blank mean no limit? What are the boundaries?

**Recommendation:** zero disables that individual limit and displays **Off**. Missing persisted fields also default to zero. Steppers have no blank entry.

Use nonnegative integral values up to `INT32_MAX`, with wider arithmetic for totals. Reject fractional, negative, nonfinite, overflowing and wrong-type persisted values.

Recommended whole-batch semantics:

- **Input reserve X:** when enabled, block if any ingredient's available count is `<= X`, or if consuming the next batch would leave fewer than X.
- **Output cap Y:** when enabled, block if existing plus committed output is `>= Y`, or if the next whole batch would exceed Y.
- Both enabled conditions must allow the batch. Existing ingredient, queue, player-distance and capacity checks still apply.

**Tradeoff requiring an explicit owner choice:** these are hard bounds. Literal pre-craft threshold checks alone could consume below X or overshoot Y by a batch. Hard bounds can stop below Y when the remaining allowance is smaller than one batch. Plan under the hard-bound recommendation.

Already queued batches are not canceled; manual crafting and external inventory changes can cross either threshold.

### 5. Pause AUTO or turn it off?

**Recommendation:** pause new batches and retain `autoOn`, recipe, gears and preselection. Recheck on the existing one-second production tick; resume when inputs rise sufficiently or destination output falls sufficiently.

Continue finished-output draining to the assigned chest and allow manual take. A count-read failure also waits without crafting, but does not become a sticky fault.

**Tradeoff:** AUTO remains visibly enabled while waiting. Provide a concise waiting reason through existing feedback/state presentation; changing counts must not require another AUTO click.

### 6. Sidecar persistence and compatibility?

**Recommendation:** add per-station `inputReserve` and `outputCap`; read versions 1 and 2, write version 2 on the next successful edit. Version 1 loads with both disabled.

Persist through `StationApi::Commit`. Save failure leaves effective and displayed values unchanged. Preserve limits through existing recipe/chest edits and reload them through the existing revision mechanism.

**Tradeoff:** older sidecars work without manual migration, but older DLLs reject version 2. Keeping version 1 would let older DLLs silently ignore limits and erase them on rewrite. Back up the sidecar before a deliberate downgrade.

## Sequence

### S1 — essential — Prove counting and layout after keybinds S2/S3

Pin the accepted keybinds base and obtain the independent baseline before developer dispatch.

Inspect the real craft-source interface, then prove its count behavior on a copy of the owner's world using backpack-only, split nearby chests, mixed sources, applicable hauling/pallet inputs and player movement across storage ranges. Compare against actual inventory quantities and vanilla consumption. Include any forced-relevant sources the selected contract exposes.

Prefer an engine aggregate query; otherwise enumerate only verified eligible sources, deduplicated. No recurring global object sweep.

In the same staged session, prove two readable steppers on both supported machines without obscuring stock or chest controls. Record actual widget contracts and layout.

**Go:** correct source totals and usable controls are demonstrated.  
**No-go:** record the missing contract and return the decision; do not silently remove the reserve or move editing outside the game.

### S2 — essential — Implement stored policy and craft admission

Add pure rules, schema compatibility and the narrow StationApi edit. Then implement `InventoryCounts` and integrate both production callers:

- `TickStation` continues to drain linked output first.
- `FireVanilla` reads fresh enabled-limit counts immediately before `CallCraftImpl`.
- `FireContainer` checks its explicit source/destination immediately before `CallContainerCraft`.
- Evaluate each station serially using fresh counts so earlier stations' changes are visible.
- Zero/zero bypasses new count reads.
- Waiting states remain nonsticky; do not add a new scheduler or persist transient pause state.

Count pending output in units. Re-read after drain rather than adding pre-drain and post-drain snapshots. Limit changes must use the actual queue after `Links().Revision()` rebuilds; rebuilding cannot authorize an extra batch or forget committed output.

Keep experiment craft calls outside normal AUTO policy.

### S3 — essential — Add screen controls through completed command routing

Extract shared button mechanics and implement `LimiterControls`. Dispatch edits using the completed keybinds screen-context checks and StationApi transaction.

Create/reparent widgets only at safe game-thread boundaries, respecting `mayCreate`; never from widget Tick/Slate paint. Handle pooled screens, rebuilt parents and stale object indices using existing patterns.

`CraftingScreen::Apply` reads committed limits for the saved AUTO machine. Its discovery sweep/reassertion repairs presentation only; its heartbeat is diagnostic. Neither may craft, take output or write settings.

Preserve preselection, gears, clickable AUTO-off, chest actions and stock controls. A save refusal restores the previous displayed value.

Use `SetText` only when the saved threshold changes. **Prototype tradeoff:** existing `WidgetCalls` retains FText entries for distinct strings; threshold edits increase that cache. Do not add continuously changing inventory-count labels or claim bounded cache ownership.

### S4 — essential — Verify, validate and document

Run the fast gate, stage the exact build with the accepted keybinds package, and execute the independent validation below. Record native SHA, companion-pak identity, artifact hashes and game build. Update documentation with observed results. No push.

## Tests

Extend `tools/autocraft_check.cpp`:

- Disabled limits; equality boundaries; exact-fit batches; insufficient remainder; both limits composing.
- Repeated ingredient rows, multiple ingredients and output quantities greater than one.
- Pending-output units counted once; unavailable required counts reject new crafting.
- Invalid settings and overflow-safe arithmetic.
- Version 1 defaults, version 2 round-trip, future-version rejection and invalid parse preserving the previous store.
- Limit edits preserve recipe/AUTO/chests; recipe toggles and chest edits preserve limits.
- Existing queue and preselection checks remain passing.

Exercise snapshot aggregation/deduplication through production pure helpers rather than duplicated test logic. Unit fixtures establish arithmetic only; they do not replace real-data acceptance.

Verify the atomic-save failure path leaves both live settings and UI unchanged. Avoid a general inventory simulator or new test framework.

## Verification

The implementer runs from the implementation worktree:

- `powershell -File scripts\build.ps1` — required build, `aobcheck` and `autocraft_check`; do not skip the executable check.
- `out\reflection_check.exe` — with the staged game/world loaded for S1 contract inspection. `SKIPPED` is not success.

Use the documented deployment workflow with Grounded closed. Preserve the accepted keybinds DLL/pak pairing; only one game process may run at a time.

Confirm on both machines: AUTO-only visibility, saved values after reopen/restart, limit pause/resume, output take/drain, recipe preselection and existing mouse/keyboard operations. Recheck all five keybind actions, the second binding slot and an intentionally cleared binding.

## Validation

- **Claim:** Both machine screens provide persistent input/output limits that stop new AUTO batches at the recommended whole-batch bounds and resume without toggling AUTO.
- **Metric:** Deterministic PASS/FAIL for control visibility, quantities consumed/produced, pause/resume, queued-output accounting and persistence.
- **Method:** Independent `validator`, following `~/.claude/agents/validator.md`, on host7. The orchestrator prepares isolated packaged before/after environments using the same disposable copy of the owner's real world and actual stored items; the validator does not install them. Record source SHAs, artifact hashes, game build, sidecar snapshots and independent UI/video observations. Producer logs are supplemental.

  1. On each machine, select a real available recipe. Record actual per-batch ingredient requirement `q`, output quantity `b` and production duration. Keep the player within proven crafting range and destination capacity available.
  2. Baseline: record absent limiter controls and normal AUTO consuming/producing through the proposed thresholds under the same inventory arrangement. Do not label unavailable limiter-specific checkpoints as passed.
  3. After: set reserve `X = 2q`, disable output cap and place exactly `X + q` usable input units across the proven source pool. Require one batch, then no further consumption for ten seconds after production settles. Add q units; require one additional batch without toggling AUTO.
  4. Set reserve Off and cap `Y = 2b`, with b matching output units initially in the assigned destination. Supply ample input. Require one batch, then a stop; remove b units and require one replacement batch. For a recipe producing multiple units, test a remaining allowance smaller than b: no batch starts.
  5. Repeat the output case without a chest. Observe unfinished and finished queue quantities; queued batches count toward the cap, manual take permits resumption, and no output is lost. Lower a cap while a batch is pending: that batch finishes, but no additional automatic batch starts.
  6. Enable both limits and independently block each. Reopen the screen, browse another recipe, toggle AUTO off/on and fully restart. Verify persisted values, saved-recipe association, hidden controls while off, and preserved chest assignment.
  7. Verify existing AUTO preselection, gears, chest commands, rebound keys and stock Craft/Take All/Close. Confirm finished-output draining remains possible while new crafting is limited.

  Use sequential launches only. If count access, required fixtures or independent observations are unavailable, return INCONCLUSIVE rather than substitute producer evidence.

- **Runs:** One deterministic sequence per SHA.
- **Target:** Baseline demonstrates missing limit behavior; every applicable after checkpoint passes, with no new automatic batch violating the configured bounds. Pre-existing batches and manual/external changes are explicitly excluded from a hard-total guarantee.
- **Baseline:** pending. The orchestrator records the validator's report on the accepted keybinds base before developer dispatch.

## Docs

- `G/docs/DECISIONS.md`: chosen count scopes, per-machine retention, whole-batch boundaries, pause/resume and schema version.
- `G/docs/FEATURES.md`: in-screen limits and independently verified delivery status.
- `G/docs/GOTCHAS.md`: player-relative ingredient availability, committed-output counting, batch remainder behavior and downgrade compatibility.
- `G/STRUCTURE.md`: add `docs/plans/auto-craft-limiter.md` under the existing plans layout.
- Implementation `README.md`: controls, counting scope, source-module layout and verification instructions.

Flag stale guidance: the original auto-craft draft describes station-centered removal and `AutoCraft.links.json`; current code uses vanilla player-relative crafting and `AutoCraft.stations.json`. Older M4 sections describe superseded F8/F10 and pak UI work. Root architecture still calls the mods pak-only.

## Open questions / assumptions

- Proceed under the six recommendations above unless the owner rules otherwise, particularly exact vanilla input scope, one reserve for every ingredient, and hard whole-batch bounds.
- Limits constrain automatic new production only. No cancellation of queued work, interception of manual crafting, global stock accounting or AFK crafting redesign.
- A failed count/layout proof does not authorize output-only delivery or config-only editing; either would need recorded owner approval.
- Re-read the completed keybinds S2/S3 APIs before implementation; the reading worktree does not contain their final integration.
- This is the Markdown deliverable for `G/docs/plans/auto-craft-limiter.md`. The planning session was read-only: no file was written, and no build, test or game launch was performed.
## Validation amendment (lead, 2026-12-01; Skippy: one validator compare PASS at S4; supersedes `## Validation` method/baseline where it differs)
- **Claim, metric, target:** unchanged (both machine screens: persistent input reserve + output cap; no new auto batch violates the bounds; pause/resume without toggling AUTO; persists across restart).
- **Baseline:** the validator's OWN observation that the pre-change build (the accepted keybinds build, SHA recorded at S1) shows no limiter controls and crafts through the proposed thresholds; no pre-dispatch baseline report is required before developer dispatch.
- **After:** one independent validator compare PASS naming both SHAs, run once at S4 on the staged build (DLL + companion trio hashes recorded), executing the seven Validation steps as ONE consolidated sequence on a Refinery and a Spinning Wheel; captures in `.tmp\limiter-walk-<step>.txt` (+ AutoCraft.log, sidecar snapshots, screenshots/video).
- **Cuts (Chosen scope):** pre-dispatch baseline report; separate packaged before/after environments (staged builds on host7 are enough).

## Validation-bar check result (Sol/high, 2026-12-01; .tmp/limiter-bar-check.md) — BAR GAPS, folded in
- Baseline at S4 ACCEPTED, but the validator must personally run the accepted keybinds build (full SHA recorded at S1), observe no limiter controls and AUTO crafting through the proposed thresholds. 19741d2 is not the baseline SHA.
- **Added legs:** (a) independent source-pool fidelity: limiter counts vs vanilla consumption for backpack-only, split nearby storage, mixed sources, hauling/pallet sources, and movement across the crafting-range boundary (developer S1 evidence is insufficient); (b) forced save refusal on both machines (effective, displayed and sidecar values unchanged) — add as step 8 of the sequence.
- **Legs sign-off demands (11):** real recipe q/b/duration/capacity on both machines; minimal baseline; AUTO-only readable controls on Refinery + Wheel; source-pool matrix; reserve X+q stop/resume without toggling; output cap with chest (equality, removal, remainder < b); no-chest queue units, lower cap while pending, manual take, no loss; both limits independently; reopen/recipe browse/AUTO off-on/restart/saved-recipe association/hidden-off/chest kept; forced save refusal; existing preselection/gears/draining/chest commands/rebound keys/stock Craft/Take All/Close. Plus the owner's far-away question: add a FAR-AWAY leg (player beyond maxPlayerDistance: no new batch, resumes on return).
- Cuts accepted: pre-dispatch baseline timing, separate packaged environments, full seven steps on the before build, performance/scale/retention.
- Validator inputs: this plan; before SHA = accepted keybinds HEAD (S1); after SHA = reviewed limiter HEAD; DLL/trio hashes, game build, disposable-world identity; literal captures `.tmp\limiter-walk-01-setup-source-pool.txt` .. `limiter-walk-07-regression.txt`, `limiter-AutoCraft-before.log`/`-after.log`, sidecar snapshots `limiter-sidecar-pre-edit/post-edit/post-restart/save-refused.json`, plus literal paths of every screenshot/video.

## Amendment: machine-radius sourcing (lead, 2026-12-01; plan docs/plans/auto-craft-machine-radius.md)
- Owner direction: machines sourcing from chests within their range comes FIRST; the limiter waits behind it.
- Count scope becomes ROUTE-SPECIFIC: on the vanilla route the limiter counts the player-relative pool (S1 source-fidelity proof still required); on the machine-radius (B1) route it counts the SAME cached eligible chest set used for source selection (fresh counts, player inventory and out-of-range storage excluded; unreadable snapshot waits). B1 batch admission additionally needs one individually sufficient chest; pool totals drive only the input reserve arithmetic.
- The far-away acceptance leg distinguishes vanilla (waits when the player is beyond maxPlayerDistance) from B1 (produces while the player is distant).
- No limiter snapshot interface is prebuilt in the radius slice; the limiter adopts the B1 snapshot when it is implemented.

## Live result: limiter UI v2 (swap36-swap40, 2026-12-03) - ACCEPTED by owner
- Branch `autocraft-limiter-ui2` in the RecycleToInventory worktree (not pushed; dk-8fd94c66 on hold). Commits: 6e9fdf7, 6a0b3b0 (v2 rows), cea160d (glyph box, HAVE, fill), d41dbae (auto-width steps), 137ad5d (collapse whole Overlay_0: the empty 58 px glyph SizeBox pushed text right), dd5f7dc (fixed label min width 230; cap/HAVE count nearby storage).
- Swap40 hashes (first 8): dwmapi (RecycleNativeAutoCraft) C52FC783; controls trio ucas 79D2C9C7; DoorPost combined A8C93939; BP 0BBC1C71; QoL C6030A14; AutoCraft.json stationRadius 2000. Owner OK on swap40 at 10:01 AM CT 2026-12-03: "Cap is working all"; screenshot showed rows aligned, equal label widths, "CAP: OFF (HAVE 117)".
- **Bug fixed:** the output cap counted only the assigned chest + machine + queue, never nearby storage, so with 110 in a nearby chest and ~2 queued it never stopped. On the vanilla route the cap and HAVE now count the output item over the in-range pool (one extra GetItemCount on the reserve's CacheInventories, once per fire attempt) plus machine and queue, never below the old figure.
- Controller/gamepad use is out of scope (owner).
- Deferred (Docket): typed number box; HAVE includes the backpack; stationRadius/containerCraft routes keep the old cap counting; reserve clamp / hold / walk-away not yet confirmed live.
