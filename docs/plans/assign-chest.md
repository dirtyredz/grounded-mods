# docs/plans/assign-chest.md

## Chosen scope (lead, 2026-12-01; trimmer report in lead session, no owner row cut)
Mode: prototype. Build order: fix6 swap first (one game launch at a time), Assign Chest live checks queue behind it.
**Lead-chosen defaults (owner may change after trying it):** Esc or opening any screen cancels assign mode (no timeout); the line is visible THROUGH walls (a locator; overrides the draft depth-tested default); confirm key = a key with no stock bind (F6 candidate, verify against stock mapping and the live game).
- **S1 spike (kept):** prove CloseUI, the world prompt beside E Open (row 5; if impossible, stop and ask Skippy), a visible line (DrawDebugLine, no depth test; alternatives only if it is a no-op), a top-level screen-open signal, the free key. Findings go into this plan as a short section, no separate research doc.
- **S2 one flow (kept, minimal files):** one new ChestAssign.{hpp,cpp} (session Idle/Closing/Picking/Flashing/Showing + line + prompt + flash), pure transitions in a small header for autocraft_check; extend ChestButton (ASSIGN CHEST / UNASSIGN CHEST + SHOW ATTACHED CHEST, SHOW Hidden not Collapsed when unassigned so nothing shifts, per owner row 12 of auto-craft); add clear-chest to StationApi/StationLinks; reuse HudMessage, StationApi::Commit, ButtonGuard; use the stock InteractableInRange target for aiming; one fresh press required after entering Picking; remove F10 route and last-AUTO fallback; one line slot only; SHOW resolves the endpoint with the existing PickUnique matching (no loop refactor).
- **S3 acceptance (kept, trimmed):** fast gate = build + aobcheck + autocraft_check; one independent validator pass over rows 2-8 on the final build (no before-SHA baseline: the new controls do not exist before; Validation: rows 2-8 PASS, one line max), plus one persistence reload check.
- **Cut / deferred:** ScreenLifecycle/ChestPrompt/ChestLinkVisual/ChestAssignmentState as separate files (<=2 new files; keep each <800 lines); WidgetCalls relocation; EndpointResolver extraction; LookAt cone-fallback rework and obstructed-chest test; clearKeyVk compatibility tests; first-paint frame-capture gate; stale-key/focus-loss/world-change hardening (unless seen); sidecar-unwritable and F10-old-field tests; reflection_check extensions beyond CMake lines; doc fan-out (only a DECISIONS entry, a GOTCHAS entry, Docket update of dk-8084744f); stale README/ARCHITECTURE fixes go to Docket.
- **Validation bar:** outcome claim; validator pass on final build, no baseline (reason above).

## Owner asks (verbatim)

Source **O**: `~/projects/Grounded/.tmp/owner-ask-assign-chest.md`, “Owner asks (verbatim)”. No asks are narrowed or dropped. S1 must resolve the remaining engine contracts before implementation proceeds.

| # | Owner's words (verbatim, with source) | Slice | Real-data acceptance check | Status |
|---|---|---|---|---|
| 1 | “also i want to describe what i want the chest button so you can start planning it.” — O | S1–S3 | The completed flow is checked against every following row in a copy of the owner’s world. | kept |
| 2 | “when you hit the chest button, it should actually read "assign chest".” — O | S2 | An unassigned real Refinery and Wheel display ASSIGN CHEST. | owner PASS 2026-12-01 on fix5 205712B5 (assign-chest @ 19741d2): button/prompt/helper text work live ("that works", "label is fixed") |
| 3 | “when you click it you immediatly leave the screen and there is a helper text shown saying point to a chest.” — O | S1–S2 | Clicking closes the machine window, restores mouse-look, and visibly shows “Point to a chest”. | owner PASS 2026-12-01 on fix5 205712B5 (assign-chest @ 19741d2): button/prompt/helper text work live ("that works", "label is fixed") |
| 4 | “when looking at a chest a visual line is drawn between the machine and the chest.” — O | S1–S2 | Aiming at each of two real chests moves the preview endpoint to the chest under the stock interaction prompt. | owner PASS 2026-12-01 on fix5 205712B5 (assign-chest @ 19741d2): "that looks good" (stock relocate tracer line); UNASSIGN/Esc/Refinery/F10 not yet exercised |
| 5 | “if you click a button that is on the bottom along the "e open" button.” — O | S1–S2 | The bottom interaction bar shows the assignment key beside E Open; pressing it assigns that chest without opening it or triggering another action. | owner PASS 2026-12-01 on fix5 205712B5 (assign-chest @ 19741d2): button/prompt/helper text work live ("that works", "label is fixed") |
| 6 | “after hitting the button the visual line flashes then disapears with a new help text saying chest assigned.” — O | S2 | Successful assignment produces one visible flash, removes the line, and shows “Chest assigned”; reopening confirms the saved destination. | owner PASS 2026-12-01 on fix5 205712B5 (assign-chest @ 19741d2): "that looks good" (stock relocate tracer line); UNASSIGN/Esc/Refinery/F10 not yet exercised |
| 7 | “going back to the machine there should now be two buttons one that says unassign chest, and a new one saying "show attached chest"” — O | S2 | Reopening either assigned machine shows both controls; UNASSIGN CHEST removes only its output link. | SHOW seen live; UNASSIGN CHEST click not yet exercised by the owner |
| 8 | “clicking this drops you out of the machines screen and shows the visual line again, the line remains until any other screen is opened so there isnt more then one line visual” — O | S1–S3 | SHOW ATTACHED CHEST closes the window and displays its connection until another screen opens; switching machines never leaves two lines. | owner PASS 2026-12-01 on fix5 205712B5 (assign-chest @ 19741d2): "that looks good" (stock relocate tracer line); UNASSIGN/Esc/Refinery/F10 not yet exercised |

## Goal

Replace temporary F10 binding with the complete mouse-initiated Assign/Unassign/Show flow on host Refinery and Spinning Wheel screens, retaining atomic sidecar persistence and stable button layout. Implement the smallest DLL-only prototype that satisfies every owner row.

**Diagnosis:** none (new owner-designed interaction replacing the temporary workflow; fix5 supplies constraints, not an established diagnosis for this feature).

**Destination:** `~/projects/Grounded/docs/plans/assign-chest.md`. This read-only planning session returns the specification without writing that file or running builds/tests.

## Placement

`R` = the supplied `autocraft-m2` worktree; inspected HEAD is `56c8310740a44c55ad7c01b20ba25df50d94b390`. `G` = `~/projects/Grounded`. Source paths below are relative to R.

| File | Responsibility and reason |
|---|---|
| `src/autocraft/ui/screen/ChestButton.{hpp,cpp}` | Extend existing chest-control presentation to primary Assign/Unassign and secondary Show controls, including action-specific click identification and stable geometry. |
| `src/autocraft/ui/screen/CraftingScreen.{hpp,cpp}` | Continue eligibility, first-open application and AUTO handling; forward chest actions to the flow controller. Do not accumulate world interaction logic here. |
| New `src/autocraft/ui/ChestAssignment.{hpp,cpp}` | Own the single active session, source/target lifetimes, close/start sequencing, confirmation, cancellation and presentation coordination. Extract session ownership from `StationApi`. |
| Replace `src/autocraft/rules/ChestArming.{hpp,cpp}` with `ChestAssignmentState.{hpp,cpp}` | Pure Idle/Closing/Picking/Flashing/Showing transitions. Remove toggle-arm and last-AUTO fallback semantics. |
| New `src/autocraft/ui/screen/ScreenLifecycle.{hpp,cpp}` | Stock close adapter and verified top-level screen-open observation, including pooled windows. Separate from recipe-screen discovery. |
| New `src/autocraft/ui/ChestPrompt.{hpp,cpp}` | Add/remove the contextual action in the actual world interaction bar. Own only that widget and its displayed key. |
| New `src/autocraft/ui/ChestLinkVisual.{hpp,cpp}` | Own one transient connection line and its flash; no persistent line collection or crafting logic. |
| `src/autocraft/ui/Input.{hpp,cpp}` | Retain focused edge-triggered input delivery, replace F10 routing with contextual confirmation/cancellation, and discard stale presses between sessions. |
| `src/autocraft/ui/LookAt.{hpp,cpp}` | Expose the stock interaction target without invoking the camera-cone fallback for assignment. Preserve any diagnostic fallback explicitly for its existing checker caller. |
| `src/autocraft/ui/StationApi.{hpp,cpp}` and `rules/StationLinks.{hpp,cpp}` | Keep transactional assignment; add clear-output-chest only. Remove session/fallback ownership from the API. |
| New `src/autocraft/EndpointResolver.{hpp,cpp}`; change `AutoCraftLoop.cpp` | Extract `PickUnique`’s location/tolerance matching for reuse by SHOW. Preserve the loop’s batched enumeration, inventory checks and error policy. |
| Move `ui/screen/WidgetCalls.{hpp,cpp}` to `ui/WidgetCalls.{hpp,cpp}` | Its reflected widget operations become shared by machine controls and the world prompt. Update includes in CraftingScreen, ChestButton, ScreenDiscovery and ButtonGuard. |
| `src/autocraft/AutoCraft.cpp`, `rules/AutoCraftRules.{hpp,cpp}` | Install the flow and retire legacy F10 configuration/logging. |
| `tools/autocraft_check.cpp` | State transitions, unassign preservation and configuration compatibility checks. |
| `tools/reflection_check/{main,UiChecks,ButtonStateChecks}.cpp` | Check discovered contracts and distinguish both chest controls. The current checker assumes one non-stock bottom button. |
| `CMakeLists.txt` | Register replacements/extractions in the DLL and relevant checkers. |
| `G/docs/research/assign-chest.md` | Record S1’s verified engine contracts and independent acceptance evidence. |

Reuse `HudMessage` and `ButtonGuard`; no new notification framework or hook framework. Keep every code file below approximately 800 lines. The existing `AutoCraftWorld` already spans several responsibilities; add no UI or rendering responsibilities there.

## Sequence

### S1 — essential — Prove the four missing presentation contracts

Use a disposable copy of the owner’s world with both machines and two nearby chests. Keep experiments confined to the new responsibility modules and read-only checker additions.

**Machine controls and layout.** Existing `ChestButton.cpp::Create` constructs `UI_BottomButton_C`, attaches it to `AutocraftRecipe->Slot->Parent`, and copies slot layout. `CraftingScreen.cpp::Apply` already applies CHEST alongside AUTO; its unsettled-screen path retries before the ordinary throttle.

Create both chest controls in that same first eligible **non-Tick** application. Never create them from the widget’s paint-time `Tick`. Give the primary control enough fixed width for UNASSIGN CHEST and reserve the secondary control’s width on eligible screens. When unassigned, make SHOW **Hidden**, not Collapsed, so unassignment does not reflow the bar. Unsupported screens reserve no space.

`CopySlotLayout` copies padding, Slate sizing and alignment; it does **not** establish a fixed text width. Prove the width/wrapper setter and bar fit with the actual long labels. Tradeoff: eligible unassigned machines retain an empty secondary slot.

Fix5 explicitly leaves first-paint timing unproven. Frame capture must establish that all controls and final geometry exist on the first visible frame; tracking timestamps alone cannot pass this gate. If the event path is late, identify a verified earlier opening boundary. Do not accept delayed appearance as the prototype.

**Close and helper text.** The extracted stock asset `G/.tmp/backpack-slots/uij/UI_ProductionRecipeInterface.json` supplies the close contract:

- The stock Close event calls `CloseUI`.
- `CloseUI` invokes `ParentWindow.CloseWindow()` when valid, otherwise its own `CloseWindow()`.
- Both calls take no arguments.

Use reflected `CloseUI` through the existing checked call helper. Verify parent-window disappearance and restored world input; do not substitute `RemoveFromParent`.

Reuse `HudMessage.cpp::ShowMessage`, which calls `pc.MyHUD -> GameUI.PostGenericMessage`. Prove the exact requested strings are visible after closure. Its current log-only fallback is not owner acceptance.

**World prompt and screen lifecycle.** Discover the actual parent and widget contract of the stock E Open prompt, then append a stock-style `[F6] ASSIGN CHEST` action beside it. Record widget classes, property names, parameter layouts and refresh/removal behavior in the research document. A floating message elsewhere does not satisfy this ask.

Also identify the HUD/window stack’s actual screen-open transition, including reused windows. Current `ScreenDiscovery::OnScreen` covers only a supplied widget; recipe tracking and `bShowMouseCursor` do not cover “any screen”. Toasts, crosshair and prompt widgets must not count as screens.

**Line.** First try a reflected, transient `KismetSystemLibrary.DrawDebugLine` on the shipping executable. This is a proposed route, not an existing verified mod API. Establish parameters, visible rendering, depth behavior and one-frame lifetime experimentally; finding a reflected function alone is insufficient.

Draw from actual machine/chest world locations, with a small verified vertical offset for readability. Use one local-player game-thread tick per frame, not every ProcessEvent or every actor tick. `GameThread.cpp` invokes listeners after every event and supplies no frame deduplication.

Choose a depth-tested line for the prototype: walls occlude it. Tradeoff: it is cheaper and preserves spatial depth, but SHOW cannot reveal a chest behind a wall. Do not use persistent debug lines or global “flush all debug lines”. A shipping no-op blocks this route; a beam/spline or HUD projection alternative requires a revised concrete contract before S2.

**Key evidence.** The extracted stock mappings in `G/.tmp/freebuild/ladder/pak_5f4a849.txt` include:

| Keys to preserve | Stock actions |
|---|---|
| E, F, G, X | Interact/Open; relocate; customize/drop; interact-cancel/spyglass |
| R, Q, V, N | Throw/ammo; swap hand; hotbar; deposit nearby |
| WASD, Space, Shift, Ctrl | Movement; jump/UI select; sprint/glide; crouch/placement |
| Tab, Esc, Enter | Menu; pause/UI cancel; chat |
| B, C, I, M, H, T | Building, crafting, inventory, map, social, combat menus |
| J, U, Y, Z, P | Autorun, camera, HUD markers, shortcut/UI actions, photo mode |
| 1–8, mouse buttons, LeftAlt | Hot slots, attack/block/build actions, voice |
| F1, F11, Alt+Enter, Tilde | Login, fullscreen, fullscreen, console |

Machine-screen controls also retain Space CRAFT, W TAKE ALL and Esc CLOSE.

**Proposed key: F6**, absent from that extracted mapping. The owner’s local `Input.ini` is empty; this does not prove effective runtime bindings. Verify the extraction matches the running build and inspect the owner’s effective Controls/runtime mappings before locking F6. Record the final key and test for secondary actions. Do not repurpose an existing interaction action.

**Fast gate:** native build/checkers plus one short live session proving layout, close/toast, prompt, line and any-screen cleanup.

**Acceptance:** all contracts recorded with real screenshots/video and exact build identity. Missing contracts leave the slice incomplete; they do not authorize dropping an owner ask.

### S2 — essential — Connect one complete assignment session

Implement the following behavior through the existing single ProcessEvent hook and click interceptor.

1. **ASSIGN CHEST:** capture the eligible host station and its world identity; enter Closing; call stock `CloseUI`. Enter Picking only after successful closure, then show “Point to a chest”. On failure, leave links unchanged and report failure.
2. **Picking:** use the pawn’s `InteractableInRange`/`InteractableInRangeOnClient`, already read by `LookAt.cpp`, and require a live storage actor matching the stock Open target. Show the prompt and preview only for that valid chest. Looking away removes both while retaining Picking.
3. **Confirm:** re-read the target, source identity, authority and screen state at the press. Assign only the presently advertised chest. Save through `StationApi::Commit` before displaying success.
4. **Success:** disable confirmation, flash the same line once by changing its color/thickness for approximately 300 ms of active game time, then clear it and show “Chest assigned”. A failed save retains Picking and produces no success flash/message.
5. **UNASSIGN CHEST:** clear only `StationLink.chest` through the same atomic commit. Preserve recipe, AUTO and `sourceChest`; remain in the machine screen and refresh from committed state.
6. **SHOW ATTACHED CHEST:** uniquely resolve the saved endpoint using class and world-position tolerance. If missing or ambiguous, report that without drawing a misleading connection. Otherwise close the screen and enter Showing with the single connection.
7. **Screen opening:** any subsequent top-level screen opening cancels Picking, Flashing or Showing and removes the prompt/line before that screen is presented. Closing that new screen does not resurrect the session.

The original machine’s closing transition must not cancel the session being started. Calls made inside the interceptor can suppress nested listeners (`GameThread.cpp::t_inListener`); explicitly verify closure and finalize associations instead of relying on a nested Destruct callback. Do not retain references into tracking vectors across UI calls.

Proposed cancellation: Esc, opening any screen, loss of game focus, world/controller change, or destruction of the source/target needed by the active state. Preserve stock Esc behavior. **No timeout:** the owner must be able to walk to a chest; Showing specifically persists until another screen opens, subject to lifecycle invalidation.

Own exactly one session and one visual slot. Preview, flash and show replace that slot. Validate cached objects before access; perform endpoint discovery at session start or bounded recovery, never a whole-object scan per frame.

Remove the old F10 route completely:

- Remove `ToggleChestArm`, `ChestTarget`, `ChestArmed`, last-AUTO fallback and `ToggleRecipe`’s `NoteAutoOn`.
- Retire `Config::chestKeyVk` and legacy JSON `clearKeyVk`; ignore obsolete fields so old valid configuration files still load but cannot restore F10.
- Update Input, AutoCraft installation/logging, CraftingScreen callers and config tests.
- Require a fresh confirmation press after entering Picking; an earlier queued or held key must not assign.

Use the existing sidecar schema. Vanilla production already supports no output chest; `containerCraft` already requires one and remains paused after unassignment.

**Fast gate:** build, signature checks, transition/persistence checks, live reflection check.

**Acceptance:** complete rows 2–8 on both actual machines, including unassign/reassign, failure without mutation and F10 doing nothing.

### S3 — essential — Independently validate and document

Freeze the candidate SHA and DLL hash. Have the independent validator execute the method below, then update documentation with its actual verdict.

**Fast gate:** all required checks completed; no `SKIPPED` result counted as PASS; no obsolete F10 action path remains.

**Acceptance:** every owner row has independent real-world PASS evidence. Any failed presentation contract remains unfinished rather than becoming a deferred owner ask.

## Tests

Extend `tools/autocraft_check.cpp` within the existing harness:

- Explicit start and successful/failed close transitions.
- One session across machine changes; no last-AUTO fallback.
- Invalid/lost target, stale press, repeated key and cancellation behavior.
- Commit failure retains Picking; success enters Flashing once.
- Screen opening clears every visual state; closing it does not restore one.
- World change and destroyed endpoints invalidate the session.
- Unassign preserves recipe, AUTO and source chest; serialization round-trip preserves that result.
- Old `clearKeyVk` cannot re-enable F10.

Update live reflection checks to report primary and secondary buttons separately and inspect `CloseUI`, parent-window and discovered prompt/render contracts. Keep them read-only; metadata presence cannot prove visual success.

Live tests cover first-paint geometry, real prompt placement, shipping line rendering, helper visibility, pooled screens, target changes, held keys, stock controls and save failure. Synthetic rule tests support these checks but never substitute for owner-row evidence.

## Verification

The implementer runs the repository’s documented commands:

- `powershell -File scripts\build.ps1` — builds at BelowNormal priority and runs aobcheck plus autocraft_check.
- `out\reflection_check.exe` — with the copied world loaded; inspect both machine screens and world interaction state. `SKIPPED` is not PASS.

For staged deployment, preview `powershell -File scripts\deploy.ps1 -AutoCraft -GameDir <staged-game>`, then have the orchestrator apply the staged build with the game closed. Preserve the native proxy and keep UE4SS disabled.

Confirm normal AUTO selection/gears, Space CRAFT, W TAKE ALL, E Open and Esc CLOSE still work. Verify that assigning without enabling AUTO is supported, unassigning preserves AUTO, and one completed batch reaches the chosen chest after assignment.

## Validation

- **Claim:** On both supported host machines, the requested assignment, unassignment and connection-display flow works visibly, persists correctly and never leaves multiple connection lines or shifts the machine controls after first paint.
- **Metric:** Deterministic PASS/FAIL for every owner row and the checkpoints below; visible line count never exceeds one.
- **Method:** Independent `validator`, following `~/.claude/agents/validator.md`. The orchestrator stages each packaged DLL on host7; the validator never installs it. Use the same disposable copy of the owner’s real world, effective bindings, game build, QoL configuration, display resolution and UI scale for both SHAs. Record full SHAs, DLL hashes, fixtures, video and reports.
  1. Use a real Refinery, Wheel, two storage chests, a competing machine and an unsupported machine screen. Record their locations and current links through the game and read-only inspection.
  2. Capture ten alternating opens of the supported machines, including first construction and pooled reopen. Require correct labels and settled geometry on the first visible frame; no later displacement, clipping or disappearance. Check the unsupported screen remains stock.
  3. Start assignment on each machine. Require immediate stock closure, restored mouse-look and “Point to a chest”.
  4. Aim at chest A, chest B, a machine and empty space. Require the preview and adjacent assignment prompt only for the current valid stock chest target. Test an obstructed chest: it must not become an assignment target through the old cone fallback.
  5. Press the recorded assignment key, then repeat with it held. Require one saved assignment, one flash, line disappearance and “Chest assigned”; no stock secondary action.
  6. Reopen, verify both assigned controls, then unassign. Confirm AUTO/recipe remain unchanged and primary geometry does not move. Assign again without editing configuration files.
  7. SHOW the attachment; look away and walk around. Require the same connection until opening another screen. Repeat with inventory, map, pause, storage, another machine, a radial/menu screen, chat and a pooled reopen. No line may return after closing that screen.
  8. Exercise Esc, focus loss and world reload during Picking; open a screen during Flashing. Require complete transient cleanup and no unintended assignment. Switch between machines and confirm at most one line.
  9. Make the staged sidecar unwritable, attempt assignment and unassignment, then restore permissions. Require no changed live link or false success presentation.
  10. Fully restart. Require saved assignments and matching SHOW endpoints. With real ingredients, complete one batch on each machine and verify output reaches only its assigned chest. After unassignment on the vanilla route, output remains available in the machine.
  11. Press F10 in world and machine contexts, including with an old `clearKeyVk` field in the staged configuration. Require no binding action. Check the stock controls listed above and host-only eligibility.
  
  On the before SHA, record unavailable new controls/checkpoints as absent; use its existing F10 workflow only to establish comparable saved-link fixtures. If a required fixture or observation cannot be obtained, report INCONCLUSIVE rather than substituting producer logs.
- **Runs:** One complete deterministic acceptance sequence per SHA.
- **Target:** All after checkpoints and owner rows PASS; no extra line, incorrect assignment, false success, unintended transfer or late layout movement.
- **Baseline:** pending. The orchestrator obtains the independent pre-change report before developer dispatch.

## Docs

- `G/docs/plans/assign-chest.md`: this specification and the recorded baseline.
- `G/docs/research/assign-chest.md`: verified engine contracts, final key, screenshots and validation report.
- `R/README.md`: new workflow, cancellation, wall behavior, legacy-key retirement and actual validation status.
- `G/docs/GOTCHAS.md`: paint-time creation restriction, suppressed nested close callbacks, shipping debug-line uncertainty and stock-target requirement.
- `G/docs/DECISIONS.md`: one transient session, reserved eligible-screen control space, contextual confirmation and chosen rendering route.
- `G/docs/FEATURES.md`: mark the flow delivered only after independent PASS.
- `G/STRUCTURE.md`: add the plan/research entries under its existing layout responsibilities.
- `G/docs/plans/auto-craft.md` and `auto-craft-m4-ui.md`: link the replacement workflow; retain historical findings.
- Through Docket, update `dk-8084744f` with this replacement and leave `dk-5e791ca9`’s full in-screen picker deferred.

The native worktree has no CLAUDE/STRUCTURE/architecture doc set; its README supplies layout/build guidance. Grounded’s “own mods are pak-only” architecture statement is stale, as are README’s blanket offline-only M4 status and the header/checker’s 250 ms reassert comments. Correct those statements without claiming unperformed validation.

## Open questions / assumptions

- **Lead decision — key:** plan under F6, pending verification against the owner’s effective runtime bindings. The extracted stock list is evidence for a candidate, not proof of the current profile.
- **Lead decision — walls:** propose depth-tested, occluded lines. If through-wall visibility is desired, choose and prove that renderer before S2.
- **Lead decision — cancellation:** propose Esc, any screen, focus loss and lifecycle invalidation; no timeout. Looking away only hides the preview.
- **Lead decision — layout:** reserve SHOW’s space on eligible unassigned screens. This differs from fix5’s rejected placeholders on all users of the shared screen class.
- **Feasibility:** shipping line rendering, world-prompt insertion, global screen-open observation and first-paint geometry remain S1 gates. No API names or timing beyond the cited evidence are treated as proven.
- **Scope assumption:** host keyboard/mouse prototype, existing class-plus-position identity and sidecar schema. No controller UI, spline/beam asset pipeline, chest list picker or world-identity redesign is included.
- **Delivery:** this specification is returned inline for the orchestrator to save at the requested path; no code, repository files, builds or live tests were changed or run.
## Validation amendment (lead, 2026-12-01; aligns to Chosen scope; tell Skippy)
- **Dropped (cut in Chosen scope):** obstructed-chest/cone-fallback check (leg 4 tail), focus-loss/world-reload during Picking (leg 8 tail), unwritable sidecar (leg 9), F10-with-old-clearKeyVk-field test (leg 11 tail), pooled/first-frame frame capture (leg 2), before-SHA baseline beyond "controls absent". Line wording: the line is the stock relocate tracer (visible through walls), no colour flash; row 6 "flash" = the line stays about 1 s after F6.
- **Pending owner decision:** the non-authoritative-client leg (see auto-craft-m4-ui.md).
- **Evidence method:** the scripted owner walk docs/plans/auto-craft-validation-walk.md (Assign Chest part, steps 9-18) on 205712B5, with AutoCraft.log and checker dumps captured by the lead; the validator reads them and issues PASS/FAIL.
- **Baseline:** before = autocraft-m2 @ 347470b / DLL EB1D8534 (fix7: no Assign Chest controls); pending the validator's report.
