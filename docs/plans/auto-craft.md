## Chosen scope (lead, 2026-12-01; trimmer report weighed against the Astra draft; approved by Skippy 2026-12-01; REVISED same day for an owner correction, see below)

**Revision (owner correction, 2026-12-01):** the owner rejected a config-file-only UX (row 6 below, verbatim). The in-game link tool moves from Cut to Kept as M2b; the sidecar JSON stays only as internal storage. M1 is unchanged (risk spike, no UI). All six Owner-asks rows stay as written; nothing is cut or narrowed. Prototype mode. Build order is trimmer's M1 -> M2 -> M3, with the draft's S1 risk list as M1's gates.

**Revision 2 (owner clarification, row 7, 2026-12-01):** the mod's job is recipe selection + assigned output chest + auto-repeat that stops on a full chest; ingredients use the GAME'S OWN craft path (craft impl exe+0x1861500 and the vanilla nearby-storage pull). M1's stand-in-controller side try is promoted to the main route (gate A, measured near/far); own station-centred removal is demoted to a documented fallback, built later only if the owner wants it AFK. Plain statement of the tradeoff: the vanilla pull is player-relative (the player's ProximityInventoryComponent), so auto-craft may only work while a player is within range of the station; M1 measures that range. Row 4's wording ('no player standing there needed') is therefore NOT guaranteed by the vanilla route: if M1 shows a player must be near, I report it to the owner and let them choose between 'works while you are near' and building own removal.

**Kept**
- **M1 risk spike (S1, ~1 day, GO/NO-GO gate), REVISED order:** (A) MAIN: call the craft impl 0x1861500 for a chosen station + recipe from a game-thread callback, with the real local controller and with a stand-in/null one; log which containers it pulls from and measure the maximum player-to-station distance at which ingredients are found; (B) move the finished output from the station to the ONE assigned chest with a whole-batch CanAddItem check BEFORE firing (item-lifetime/rollback contract via Execute_CanAddItem/AddItem/RemoveItem); (C) location+class re-resolution after a full restart using WORLD location (not RelativeLocation); (D) own station-centred removal = fallback only. Stop and report the missing contract if ownership, rollback or capacity can't be established. Reason: retires the largest risk first (kept from both).
- **M2 minimal feature (S2-S4 merged, ~2 days; with the vanilla craft path the recipe-interpreter and own removal/restore work shrink to the output-transfer + capacity logic, ~1.5 days):** one new file (AutoCraft.cpp, + AutoCraftSignatures.hpp only if large) in the existing flat src/, reusing Scan/Pattern/Log and copying what is needed from the probe; sidecar JSON per station (class, position, chest class+position, recipe row, radius, auto); 1 Hz serial game-thread loop, one batch per station per tick, no catch-up; whole-batch capacity check on the linked chest BEFORE any removal; restore ingredients on short removal; pause on unresolved/ambiguous link; clear cached pointers on world teardown (reachable stale-pointer crash). Reason: the minimum that serves rows 1-5.
- **M2b in-game selection tool (row 6, ~2.5-3 days incl. its own mini-spike; replaces the cut S6):** from inside the game the owner (a) looks at a Refinery/Wheel and presses a key to select it, (b) presses a key to cycle that station's auto recipe among the recipes it can craft (off -> recipe 1 -> ... -> off), (c) looks at a chest and presses a key to assign it as that station's ONE output chest; each step gives an on-screen confirmation, and a rejection for a machine or a non-chest target; it writes the sidecar through the same code the loop reads, so no hand-editing. Mini-spike FIRST (0.5-1 day, can run offline in parallel with M1): confirm a usable native route for (1) key input in-game without UE4SS, (2) a look-at trace to the targeted actor, (3) an on-screen message (game notification/chat/HUD text). If no on-screen route exists, fall back to log feedback + a sound/effect and tell the owner; do not drop the in-game selection. Host-only effect (plain clients need no mod; the host owner presses the keys).
- **Recipe rows read from the loaded Table_CraftingRecipes at runtime for the two target rows only (WovenFiberWheel, FiberRawGrassPlank)**, not hardcoded: owner overrides must give correct quantities. No general catalogue. (Cheap compromise on the trimmer's own doubt.)
- **Output goes straight into the linked chest** (no station staging) unless M1 shows direct add can't be made safe; then fall back to staging. Reason: fewer states; staging is the draft's own deferred option.
- **M3 live acceptance (~1 day):** on a copy of a real world: (1) Refinery -> chest A -> Wheel -> chest B, no player nearby; (2) chest with room for 4 of a 5-output batch consumes nothing, room for 5 runs exactly one batch; (3) closer competing machine + unlinked chest receive nothing; (4) restart: links survive; (5) one quick recipe regression check; (6) one plain-client look at chest B on a listen server (replication).
- **Validation, reduced:** one independent validator run of M3 steps 1-4 with counts from the game UI, one run, no throughput baseline (the pre-change SHA has no feature). review-signoff to confirm the validation bar ("acceptance checklist, one run") before the validator runs.
- **Docs, 3 only:** update docs/research/auto-craft-feasibility.md with proven contracts; GOTCHAS entries (relative vs world coordinates, item lifetime after removal, whole-batch capacity); mod README section for the sidecar. Plus the one-line stale "pak-only" fix in ARCHITECTURE if trivial.

**Cut**
- Recycle refactor / HookInstaller / Signature.hpp / src/recycle moves (no failure shown from blanket MH_ALL_HOOKS; own file satisfies the accretion rule).
- Five new modules (ObjectAccess, WorldAccess, InventoryAccess, RecipeAccess, split signatures): one caller.
- General RecipeAccess catalogue and "unresolved semantics" blocking.
- CTest suite + inventory doubles (they don't prove ABI, ownership, replication or save). Keep only a standalone pure-function check (batch/capacity planning) if it runs under a minute.
- Faulted/pending-output state machine, re-entrancy guard (unless M1 shows re-entry), persistent-ID decode and tolerance study, separate discovery inventory file, Log.hpp/aobcheck group split.
- Validator's 3-run median, steps 5 and 7, 120 s throughput target.

**Deferred to Docket:** modded-client-on-unmodded-host check; ARCHITECTURE/DECISIONS/FEATURES/STRUCTURE/AUTOCRAFT-TESTING docs; the recycle-code structure refactor (only if Hooks.cpp gets awkward); persistent-ID identity; AFK with no loaded player; other stations; rollout to host6.

**Never cut:** whole-batch capacity check, restore on short removal, restart persistence test (the data-safety legs behind rows 2-3).

**ETA:** ~6.5-7 working days (M1 1, M2 2, M2b 2.5-3 with its mini-spike overlapping M1, M3 1), vs the draft's 5.5-7.5 that already had the link tool optional. Owner-live needs: M1 one session (restart check), M2b one short in-game session to try the keys, M3 one session. M3 now configures the stations through the in-game tool, not the JSON.

---

## Owner asks (verbatim)

| # | Owner's words (verbatim, with source) | Slice | Real-data acceptance check | Status |
|---|---|---|---|---|
| 1 | â€œmark one recipe on a station as 'auto'; the host fires that craft while ingredients remainâ€ â€” brief ask 1, attributed to the ownerâ€™s feasibility idea | S2â€“S4 | Configure two real stations independently; each repeatedly crafts its selected recipe and stops when ingredients run out. | kept |
| 2 | â€œa machine should output to a specific chest never into another machineâ€ â€” brief ask 2 | S1, S3â€“S5 | Place another machine and an unlinked chest closer than the assigned chest; neither receives output. | kept |
| 3 | output goes to ONE assigned chest; production stops when that chest is full â€” brief ask 3 | S1, S3â€“S5 | A refinery batch requiring five spaces consumes nothing with capacity for four; capacity for five permits exactly one batch. | kept |
| 4 | ingredients pulled from nearby chests (no player standing there needed) â€” brief ask 4 | S1, S3â€“S5 | Real chest ingredients decrease while all players remain outside ingredient-pull range and the station remains loaded; player inventories remain unchanged. | kept |
| 5 | Chains run chest to chest (Grinder/Refinery output chest feeds the Spinning Wheel input chest). Prototype scope: Refinery (BP_Refinery) + Spinning Wheel (BP_SpinningWheel) only. â€” brief ask 5 | S3â€“S5 | Refinery â†’ assigned chest A â†’ wheel â†’ assigned chest B converts real stored ingredients with exact recipe quantities and no machine-to-machine transfer. | kept |
| 6 | â€œConfig? Thats dumb we need it in game not out of the game hpw are we going to select chests and recipes optins out of the gameâ€ â€” owner correction relayed by Skippy 2026-12-01 | M2b | The owner selects a station's auto recipe and its output chest entirely inside the game (look-and-press), restarts, and the selection persists; no file is edited. | kept (new) |
| 7 | â€œThe default game already has crafting from chests we need output and recipe selectionâ€ â€” owner clarification relayed by Skippy 2026-12-01 | M1 (vanilla path), M2, M2b | The mod only adds (1) in-game recipe selection per station, (2) an assigned output chest, (3) auto-repeat crafting that stops when that chest is full; ingredients come from the game's own craft path. | kept (new) |
| 8 | â€œthe recipes shown in the machine dont match the recipes in the list when cycling through f8 / however i would prefer to have a ui visual inside the machine, a button shown at the bottom like the space(craft) button that selects a recipe for auto crafting, with an icon indicating that for that recipe / the auto craft started performing the work but is not outputing into the chestâ€ â€” owner live test relayed by Skippy 2026-12-01 | M2c (recipe-list + drain fixes), M4 (in-machine UI) | (a) The auto-recipe choices equal the recipes the machine's own screen shows (memorized, same names). (b) Output reaches the assigned chest. (c) The selection UI lives inside the machine's crafting screen: a bottom-bar button beside Space CRAFT (e.g. â€œ[key] AUTOâ€) marks the highlighted recipe as the auto recipe and an icon shows on that recipe row. | (a)+(b) PASS (owner, live, DLL 030F51BB, 2026-12-01: "ok autocraft now lists just whats available and outputs into the chest"; AutoCraft.log drain lines 10:47-10:48 CT: chest +1 WebWoven / +5 FiberRaw per take). Display names still row names (fold into M4 build). (c) in M4: docs/plans/auto-craft-m4-ui.md |
| 9 | “ive closed, it did not show the real name but im not concerned about that with the ui changes we wont need f8 and that code will need to be removed” — owner live test relayed by Skippy 2026-12-01 | M4 S2/S3 | When the in-machine AUTO button lands, the F8 recipe-select/cycle code and its messages are REMOVED (not hidden); the F8 display-name chase is dropped (moot; names were still row names on 621D3765, the game UI shows the real names). Kept: the chest flow only. Chosen key: F10 = CHEST (arm from the machine screen, then F10 while looking at the chest assigns); F8 is gone entirely (no F8 AUTO hotkey backup; AUTO is the mouse-clicked game button); station-clear is not kept (AUTO off preserves the chest; assigning another chest replaces it) unless the owner asks. | PASS = grep shows no F8 key poll, no recipe cycle code, no cycle messages in the DLL; AUTO + CHEST work in-screen; owner confirms. | open |
| 10 | “Auto should work without a chest, bo chest means no output i can manually pick it up” — owner live test relayed by Skippy 2026-12-01 | M4 (loop rule) | A station with AUTO on and no chest keeps crafting; output stays in the machine's own production queue for the player to take; it stops (no ingredient use) when the machine's queue is full and resumes when the player takes items. With a chest linked behaviour is unchanged (drain to the chest). The “no output chest yet” hint is removed or softened to a one-time “output stays in the machine” note. | PASS = owner sets AUTO on a machine with no chest: it crafts until its queue is full, items are takeable, crafting resumes after take; log shows the queue-full stop with zero ingredient use. | open |
| 11 | “if a machine is auto the recipe should already be selected instead of the default 1st option” — owner live test on 24D83110, relayed by Skippy 2026-12-01 | M4 (screen adapter) | Opening the screen of a machine that has AUTO on pre-selects/highlights its auto recipe (not the default first). Related owner bugs same test: “opening an existing auto machined has the auto button greyed out so i cant stop it” and “the auto buttons disapeaed again” (AUTO must always be clickable and stay visible on Refinery/Wheel). | PASS = owner opens an AUTO machine: its recipe is highlighted, AUTO is clickable and turns it off; buttons stay across reopen/alt-tab. | owner PASS 2026-12-01 on fix7 EB1D8534 (commit 347470b): "so far auto looks great" (AUTO never grey, recipe highlighted, no shift, buttons never lost over a full session); watch the sweep line `found a screen no event reported` |
| 12 | “is there no way to get the buttons added before opening the screen? seeing them come in moves the buttons around and is distracting” — owner live test (fix4) relayed by Skippy 2026-12-01 | M4 (screen adapter) | AUTO and CHEST buttons are present the instant a Refinery/Wheel screen is first drawn; no visible shift or late appearance. | PASS = owner opens several machines repeatedly: buttons appear with the screen, nothing moves; log shows apply within the same frame as `tracking`. fix5 (C7981999) is the attempt. | owner PASS 2026-12-01 (fix5: buttons no longer shift or flash in) |

## Goal

Implement host-authoritative auto-crafting for `BP_Refinery` and `BP_SpinningWheel`: one configured recipe per station, station-centred ingredient collection, and output delivered exclusively to that stationâ€™s assigned chest. Preserve links across save/load and stop before consuming ingredients whenever the complete output batch cannot fit.

Diagnosis: none (new feature; the supplied probe informs design, rather than diagnosing a reported regression).

## Placement

Paths below are relative to `mods/RecycleToInventory/`, except explicitly identified root documentation. Keep the existing DLL/proxy deployment; do not create a second loader.

| File | Responsibility and placement |
|---|---|
| `src/runtime/HookInstaller.{hpp,cpp}` | Compose feature installation and own hook activation. Extract installation orchestration from `Hooks.cpp`; enable explicit feature-owned targets, replacing blanket `MH_ALL_HOOKS`. |
| `src/runtime/Signature.hpp` | Shared signature descriptor extracted from `Signatures.hpp`, now genuinely shared by recycle, auto-craft and offline checking. |
| `src/recycle/RecycleHooks.{hpp,cpp}`, `src/recycle/RecycleSignatures.hpp` | Move existing recycle detours and their signatures out of root-level `Hooks.*`/`Signatures.hpp`. Preserve recycle behaviour and its independent signature gate. |
| `src/game/ObjectAccess.{hpp,cpp}` | Validated names, reflected properties and object-lifetime checks. Extract the reusable inspection subset from probe `UeObjects.*`; leave formatting and diagnostic dumps in the probe. |
| `src/game/WorldAccess.{hpp,cpp}` | Loaded-world identity, authority, actor enumeration and actual world transforms. Own station/storage classification and station-centred storage discovery. |
| `src/game/InventoryAccess.{hpp,cpp}` | Typed native inventory bindings: counts, full-batch capacity, item creation/retention, removal and transfer. No player pickup or ground-drop fallback. |
| `src/game/RecipeAccess.{hpp,cpp}` | Resolve loaded composite recipe rows and interpret ingredients, outputs, quantities and station compatibility. Runtime values remain authoritative, including installed overrides. |
| `src/autocraft/AutoCraftSignatures.hpp` | Auto-craft binding signatures and documented ABI evidence, separate from recycleâ€™s required signatures. |
| `src/autocraft/StationLinks.{hpp,cpp}` | Versioned host-side JSON configuration, per-world station/chest identity resolution, and one recipe selection per station. |
| `src/autocraft/CraftTransaction.{hpp,cpp}` | Plan and execute one recipe batch; enforce conservation, capacity and the single output destination. |
| `src/autocraft/AutoCraftLoop.{hpp,cpp}` | Game-thread scheduling, lifecycle invalidation and station states: disabled, missing ingredients, chest full, unresolved link, pending output or faulted. |
| `src/probe/AutoCraftExperiment.{hpp,cpp}` | Explicitly enabled, one-shot S1 experiments using the production adapters. Keep experiment controls and verbose audit logging outside the recurring loop. |
| `src/DllMain.cpp` | Change its workerâ€™s caller to `HookInstaller`; the worker installs hooks only. |
| `src/Log.hpp` | Reuse the probe branchâ€™s named-log support for bounded auto-craft diagnostics. |
| `CMakeLists.txt`, `tools/aobcheck.cpp` | Register modules and offline tests; check recycle and auto-craft signature groups. Adapt the probe branchâ€™s existing target/checker pattern. |
| `tests/autocraft/StationLinksTests.cpp`, `RecipeTests.cpp`, `CraftTransactionTests.cpp`, `AutoCraftLoopTests.cpp` | Separate configuration, recipe, conservation and scheduling tests. Register with CTest; no test framework currently exists here. |
| `README.md`, `docs/AUTOCRAFT-TESTING.md` | User configuration/build instructions and the reproducible live acceptance procedure. |
| Optional `src/autocraft/LinkTool.{hpp,cpp}` | Look-and-press configuration convenience, only in S6. Uses `StationLinks`; does not own persistence or crafting. |

Runtime configuration lives beside the installed DLL as `AutoCraft.links.json`, with a separate generated discovery inventory. Neither runtime file nor extracted game data belongs in Git.

No current source file approaches 800 lines. Keep each new file below approximately 800 lines; split an adapter by its actual responsibility if discovery expands it. Do not accumulate the feature in existing recycle hooks or turn the probe into a production subsystem.

## Sequence

### S1 â€” essential â€” Prove identity and one controller-free batch first  
**Estimate: 1.5â€“2 days.**

The largest risk is **safe controller-free recipe execution with correct item lifetime and whole-batch capacity**. The probe observes calls, but does not establish `AddItem` success semantics, item creation, rollback or transfer ownership. Its removal code explicitly warns that removal may release an item.

Compare the execution options:

| Option | Failure modes | Decision |
|---|---|---|
| Call `ServerCraftRecipeDataAtBuilding` implementation with a controller | Requires a player/controller and consumes through player-relative containers; using a null controller has no established contract. | Reject. |
| Temporarily redirect a playerâ€™s proximity containers | Re-entrancy, multiplayer contamination and continued player dependency. | Reject. |
| Interpret the loaded recipe and mutate station-relative storage directly | Requires proven recipe layout, item creation, capacity, conservation and replication. | Choose; these become S1 gates. |
| Add outputs directly to the linked chest | Avoids station transfer, but offers less natural retention if insertion partially fails and skips the requested station-output path. | Defer; prototype stages output in the originating station. |

Extract the installation boundary and reusable probe inspection code. Establish a game-thread callback that continues while players are away, explicit standalone/listen-server authority, loaded actor enumeration and a save/world discriminator. Do not use `DllMain::Worker` for UObject traversal or mutations.

**The first live session must prove location+class persistence for both station and assigned chest.** Record actual world coordinates, class paths and world identity; save, fully exit, restart and resolve exactly the same objects. The probeâ€™s `ActorLocation()` reads `RootComponent.RelativeLocation` and rounds its display; it is insufficient evidence. Decode actual persistence-ID values if accessible, but do not depend on them.

Then run the cheapest mutation experiment:

- Execute one `WovenFiberWheel` batch from real nearby chest ingredients without a controller.
- Execute one `FiberRawGrassPlank` refinery batch from native resource storage.
- With the linked chest able to accept four of the five refinery outputs, verify no ingredient removal. With room for five, verify exactly one ingredient consumed and five outputs delivered.
- Establish the `CanAddItem`, `AddItem` and `RemoveItem` contracts through before/after inventories, including partial stacks and stack exhaustion. Do not interpret the probeâ€™s guessed `uintptr_t` AddItem return as acceptance.
- Prove safe item retention/splitting and source restoration. Never remove an item and then reuse a potentially released pointer.
- Confirm immediate station-to-chest transfer, replication and persistence of the resulting inventories.

**Acceptance:** identity survives restart; one complete batch conserves quantities; full/insufficient capacity causes no mutation; no player inventory or ground item changes.

**Fast offline gate:** build, unique signature checks, recipe-field checks against the real extracted tables, and initial transaction tests.

**Live check:** the experiments above on a copied owner world. If ownership, rollback or capacity cannot be established, stop advancement and report the missing contract; do not substitute player crafting or label conservation work P2.

### S2 â€” essential â€” Persist one recipe and one chest per station  
**Estimate: 0.5â€“1 day.**

Choose **sidecar configuration** for the prototype. The existing code has neither an aiming API nor input handling; a keybind tool would add unrelated discovery before the feature works.

Discovery emits real station/storage descriptors and compatible recipe names. With the game closed, the host selects a station entry, sets one recipe table path/row, one chest descriptor and `auto: true`; the next load reports the resolved configuration. Duplicate station entries are invalid.

Use:

- World/save namespace.
- Station full class path and verified world position.
- Chest full class path and verified world position.
- Optional proven persistent IDs as additional identity checks.
- Recipe table path and row name, never runtime pointers or FName indices.
- Explicit station-centred input radius; prototype default **2,000 Unreal units**, verified against world-distance measurements in S1.

Match only a unique same-class candidate within a small tolerance justified by the restart measurements. Never select the nearest chest as a fallback. Unresolved, moved or ambiguous endpoints pause that station. Relocation requires relinking. A mismatched known persistent ID rejects the match.

**Tradeoff:** editing JSON and restarting is less convenient than a link tool, but satisfies per-instance marking and persistence without new UI. Location+class cannot perfectly distinguish a replacement built at exactly the same location when no stable ID exists; document that limitation.

**Acceptance:** two same-class stations retain distinct recipes/chests after restart; invalid or cross-world configuration produces no crafting.

**Fast offline gate:** configuration round-trip, duplicate entries, ambiguous positions, world mismatch and optional-ID mismatch tests.

**Live check:** configure two real stations, restart, inspect resolved endpoints, then move one endpoint and verify its station pauses.

### S3 â€” essential â€” Implement the bounded craft transaction  
**Estimate: 1.5â€“2 days.**

`RecipeAccess` reads the loaded `Table_CraftingRecipes` composite and resolves its applicable rows. Interpret `Requirements[].Item`, `ItemCount`, `CraftedItem`, `CraftedItemCount` and `CraftingBuildingTag`; inspect other recipe fields for applicable eligibility, tools, replacement or modification semantics. Do not hardcode the two observed recipes as the catalogue. Unresolved semantics block the affected recipe with an explicit reason.

For each batch:

1. Resolve the authoritative loaded station and its single linked chest. Reject production buildings as external output destinations.
2. Drain existing eligible station output to that chest before starting another craft; never retrieve to a player. Pause on unclassified contents.
3. Enumerate eligible storage around the **station**, excluding players, machines and ground actors. Include native plank/log storage for hauling ingredients; ordinary ingredients must work from ordinary chests.
4. Plan exact ingredient quantities across available stacks, in deterministic storage order.
5. Require space for the **entire output batch** in both the staging station and linked chest. Repeated single-item `CanAddItem` checks against unchanged inventory do not prove batch capacity; account for aggregate stack limits and slots.
6. Revalidate, prepare the output objects, and execute the batch synchronously on the game thread under a re-entrancy guard.
7. Check actual removed quantities. A short removal restores everything already removed before producing anything. Use only the retention/restoration contract proven in S1.
8. Add the completed outputs to the station and transfer them through the proven ownership-safe operation to the assigned chest. Verify quantity deltas. If the chest unexpectedly rejects a transfer, retain the remaining output in the station and block new crafting until it drains.

No path calls `DropItem`, `TryPickupItem`, proximity output routing or `ServerTryGetProductionItem`. No transaction may finish with items held only by an untracked raw pointer. Partial failure must leave either restored ingredients or a complete, accounted-for output batch in persistent inventories; if that guarantee is unavailable, the transaction is not ready.

**Acceptance:** exact recipe conservation, whole-batch full-chest stop, station-centred pulling and exclusively linked-chest output.

**Fast offline gate:** transaction tests covering partial removal, partial stacks, multi-output capacity, insertion refusal and shared source/destination chests.

**Live check:** repeat the wheel/refinery experiments, split ingredients across chests, place competing machines/storage nearby, and verify quantities through game inventories and save/reload.

### S4 â€” essential â€” Run the host loop and chest-to-chest chain  
**Estimate: 1 day.**

Connect `AutoCraftLoop` to the S1 game-thread callback. Evaluate enabled stations once per second, with at most one batch per station per evaluation and no catch-up burst. Process stations serially, so each transaction sees the previous transactionâ€™s committed inventory changes.

Use this explicit prototype cadence; the briefâ€™s instant-production ruling supersedes the feasibility documentâ€™s timed-queue assumption. This is not a claim of vanilla production-speed parity.

Validate world, authority and object lifetime on each evaluation. Clear runtime references on world teardown and resolve again after load. Missing/unloaded actors pause; no work continues against cached stale pointers. Log state transitions and completed batch counts rather than every inventory call.

**Acceptance:** the refineryâ€™s linked chest supplies the wheelâ€™s station-centred input search; the wheel delivers only to its own chest, with no player nearby.

**Fast offline gate:** authority, one-batch scheduling, no catch-up, teardown, pending-output and competing-station tests.

**Live check:** run the two-station chain, exhaust ingredients, fill the final chest, free capacity, and observe pause/resume without duplication.

### S5 â€” essential â€” Multiplayer, persistence and independent acceptance  
**Estimate: 1â€“1.5 days.**

Complete documentation and the verification matrix. Preserve recycle behaviour after the installation extraction. Have the independent validator measure the defined outcome; implementer logs alone do not establish acceptance.

**Acceptance:** S1â€“S4 pass in a host session with a plain client; the client sees replicated inventory changes. A modded client on an unmodded host performs no auto-craft mutations. Links and inventories survive restart.

**Fast offline gate:** full build, signature checker and CTest suite.

**Live check:** validation below, endpoint destruction/unloading, client authority checks and a small recycle regression check.

**Total essential ETA: approximately 5.5â€“7.5 working days**, conditional on S1 establishing the native contracts. Re-estimate at S1 if it fails; do not spend the remaining budget building UX around an unsafe transaction.

### S6 â€” optional â€” Look-and-press link tool  
**Estimate: 0.5â€“1 day.**

Add a configurable keybind to select a looked-at station, then a looked-at valid chest, with a brief notice. Persist through `StationLinks`; retain sidecar recipe selection.

**Acceptance:** the selected real chest matches the persisted endpoint, and selecting a machine is rejected.

**Fast offline gate:** selection-state and cancellation tests.

**Live check:** link, cancel, reject an invalid target and restart. This convenience does not gate the prototype.

## Tests

Introduce CTest coverage alongside each essential slice:

- `StationLinksTests.cpp`: one recipe/chest per station, world isolation, restart serialization, unique location matching, moved/missing endpoints and ID mismatch.
- `RecipeTests.cpp`: real extracted recipe evidence, including `WovenFiberWheel` â†’ one output and `FiberRawGrassPlank` â†’ five; station-tag compatibility, runtime quantities and unresolved fields. Keep proprietary extracted assets untracked.
- `CraftTransactionTests.cpp`: five-output batch with capacity four/five; stack merging; ingredients split across sources; actual removal shorter than requested; exact restoration; destination refusal; pending output; no alternative destination or player/drop fallback.
- `AutoCraftLoopTests.cpp`: host authority, unloaded world, stale object invalidation, re-entrancy, shared chests and bounded cadence.

Offline inventory doubles test orchestration and failure handling only. They do not prove native ABI, ownership, replication or save behaviour; those require real-game checks.

## Verification

The planner has not built, tested or modified the repository.

From the implementation worktreeâ€™s mod root, the implementer must run:

- Existing documented build: `powershell -File scripts\build.ps1`
- Explicit offline executable check: `out\aobcheck.exe C:\Tools\ghidra-proj\Maine-Win64-Shipping.exe`
- Newly introduced test gate: `ctest --test-dir build -C Release --output-on-failure`

Use the existing deployment scriptâ€™s `-GameDir` parameter for a staged host7 test installation. Preview with `powershell -File scripts\deploy.ps1 -GameDir <staged-game>`; the orchestrator prepares deployment with the game closed. Preserve the proxy ownership checks and parked UE4SS DLL.

Confirm visibly:

- Correct ingredients and outputs, including full-batch refusal.
- No ground drops, player inventory changes or alternate output destinations.
- Plain-client replication and client-side inactivity.
- Save/reload link and inventory persistence.
- Existing ordinary recycle refunds, hauling refunds and hands-full fallback.

Before implementation item writes, run `docket guide`; locate the actual item through filtered `dk list --json` and `dk show --json`, claim it in the current worktree, release it when finished, and run `dk check` before pushing. This planning sessionâ€™s read-only Docket query returned `DOCKET_NOT_A_REPO`; resolve that environment issue rather than inventing an item ID.

## Validation

- **Claim:** Loaded refinery and wheel stations craft through assigned chests without a nearby player, conserve recipe quantities, and stop without consuming ingredients when the assigned chest lacks full-batch capacity.
- **Metric:** Final-chest `FiberWoven` increase in items per 120 seconds; ingredient/output count deltas; unintended transfers/drops in items; successful endpoint resolutions after restart.
- **Method:** Independent `validator`, following `~\.claude\agents\validator.md`, measures staged builds on host7 using a disposable copy of the ownerâ€™s real world and the same game build/pak set for both SHAs. The orchestrator stages binaries; the validator does not install them.
  1. Before implementation, freeze a real save containing a refinery, wheel, native plank storage with six GrassPlanks, empty intermediate chest A and empty final chest B. Arrange A within both stationsâ€™ input radius. Both station inventories start empty; eliminate other eligible recipe ingredients within those radii. Record actual actor coordinates and inventory counts.
  2. Configure the after build for refinery `FiberRawGrassPlank` â†’ A and wheel `WovenFiberWheel` â†’ B. On the before build leave the same physical setup untouched. Do not manually craft during either timed run.
  3. Keep all players outside the measured player ingredient-pull range while confirming the stations remain loaded. Observe for exactly 120 seconds. Return and count inventories through the game UI; record video/screenshots and logs. Expected after result: six planks consumed, 30 FiberWoven in B, no residual chain material. Player inventories, unrelated machines/chests and ground output remain unchanged.
  4. Separately disable the wheel and give the refinery one plank. Fill A with real items so exactly four additional FiberRaw fit. Wait 10 seconds: ingredient and output counts must remain unchanged. Free capacity for exactly five and wait 10 seconds: one plank becomes exactly five FiberRaw in A.
  5. Fill B completely, supply one FiberRaw in A and enable only the wheel. Wait 10 seconds: no consumption. Free one compatible space and wait 10 seconds: exactly one FiberWoven arrives.
  6. Save, fully exit and restart. Resolve both station/chest links without editing configuration; inspect persisted inventories. Repeat one wheel batch.
  7. Perform the after checks with a plain client connected and verify its inventory view. If the required loaded-but-distant position or equivalent staged multiplayer environment cannot be established, report INCONCLUSIVE rather than changing the method.
- **Runs:** Three timed runs per SHA, restoring the frozen save each time and interleaving before/after runs during comparison. One run per SHA for deterministic capacity and persistence checks; record before-build feature absence explicitly.
- **Target:** After median **30 FiberWoven per 120 seconds**, with all after runs conserving quantities; zero unintended transfers/drops; zero ingredient consumption during insufficient-capacity checks; both links resolve after restart. Timed improvement must exceed run spread.
- **Baseline:** pending. The orchestrator records the validatorâ€™s pre-change SHA/report before developer dispatch. Expected existing behaviour is manual crafting only; do not substitute that expectation for measurement.

## Docs

- Root `docs/research/auto-craft-feasibility.md`: replace superseded queue/player-controller assumptions with live findings and clearly separate proven contracts from remaining unknowns.
- Root `docs/ARCHITECTURE.md`: correct the stale â€œour own mods are pak-onlyâ€ statement; describe native host-side auto-craft and its game-thread boundary.
- Root `docs/DECISIONS.md`: station-centred execution, location+class keys, sidecar UX, one output chest and prototype cadence.
- Root `docs/GOTCHAS.md`: relative versus world coordinates, item lifetime after removal, whole-batch capacity, unloaded stations and identical-location replacement limitation.
- Root `docs/FEATURES.md`: scope and evidence status; mark validated only after the independent report.
- Root `STRUCTURE.md`: add the native mod and auto-craft research/plan locations to enforced layout bullets.
- Mod `README.md`: configuration/discovery workflow, marking/unmarking one recipe, radius, stop reasons and build/test commands.
- Mod `docs/AUTOCRAFT-TESTING.md`: exact S1 experiments and frozen validation setup, including evidence paths and inventory counts.

## Open questions / assumptions

- No owner ask is narrowed or dropped. Sidecar configuration is selected from the explicitly permitted UX options.
- The briefâ€™s instant-production ruling governs the prototype. S1 still verifies that newly created station items can immediately transfer.
- â€œNearby chestsâ€ includes ordinary storage; native plank/log storage is additionally supported for hauling ingredients needed by the demonstrated refinery chain.
- A stable world/save discriminator and safe inventory mutation contracts remain unproven. They are S1 gates, not assumed existing APIs.
- Without proven persistent IDs, location+class identity retains the exact-location replacement limitation. Do not silently switch to ID-first persistence or nearest-chest matching.
- Other stations, richer UI, zero-loaded-player/unloaded-chunk operation and rollout to host6 or other PCs remain out of scope. General hardening is P2; reachable loss, duplication, wrong-chest routing and client-side mutation are prototype blockers.

## Validation amendment (lead, 2026-12-01; tell Skippy)
- **Non-authoritative / plain-client leg (step 7):** pending owner decision (Skippy asking the owner).
- **Evidence method:** the validator cannot click the game; steps 3-6 run as ONE scripted owner walk (docs/plans/auto-craft-validation-walk.md) on 205712B5 with the lead capturing AutoCraft.log and checker dumps, then the validator issues PASS/FAIL against these checkpoints.
- **Proposed reduction (needs the sign-off bar re-check, not applied silently):** one timed 120 s run instead of three interleaved runs per SHA; the before run is "feature absent" since the before build only crafts by hand, so the "exceeds run spread" clause cannot apply.
- **Baseline:** before = main 5246df0 (plain mod, no auto-craft) / 030F51BB; pending the validator's compare report.
