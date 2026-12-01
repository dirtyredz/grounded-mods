## Chosen scope (lead, 2026-12-01; weighs the plan-trimmer's cut list)

Mode: prototype. Owner row 1 kept whole (Settings > Controls rows, rebind, persist, operations fire). Build order S2 (Confirm Chest end to end) then S3, against these decisions:

- **S1 separate checker (`KeybindChecks.cpp`): CUT.** Replaced by a one-shot in-DLL reflected dump (Added/RemovedActionKeyBinds layout, ActionMappings incl. UIAssign/UITakeAll/UIAltSelect/UISelect/UICancel, F6 conflicts) logged on the first S2 live launch. Go/no-go is kept: a missing contract stops work and reports. Rationale: reflection_check cannot mutate or prove persistence anyway; saves a game session.
- **S2 KEPT as written** (live gate: row visible from title and in-world Settings, rebind works, clear stays unbound, reset restores default, restart persists; stock-baseline assert and read-back in the pak patcher). Gate fail = stop, no expansion.
- **S3 KEPT** (four more rows, `ScreenCommands` extraction shared by mouse and keyboard, both keyboard slots honoured). Five rows: Toggle AUTO, Assign Chest, Confirm Chest (F6 default), Show Attached Chest, Unassign Chest; Esc stays cancel; no gamepad.
- **Modifier chords, unsupported-binding diagnostic, held-key/focus unit tests, idempotence matrix: DEFERRED** to Docket (add on an observed failure). Kept: never resurrect an intentionally cleared binding; no operation fires while a Controls capture is active; existing fresh-press-after-Picking behaviour.
- **`zen-container.js` extraction: CUT** unless the pak build proves it is needed.
- **Companion deploy helper with hash ownership: CUT.** Small extension of `deploy.ps1 -AutoCraft` copies the trio and removes it when switching away.
- **Fallback F (config keys): DEFERRED, not prebuilt.** Needs owner OK if a gate fails (it would narrow owner row 1).
- **Three-file input split (`KeyBindings`, `GameBindings`, `ControlsMenu`): KEPT.**
- **Bottom-button key glyphs: DEFERRED** (dk-6de1843b stays).
- **Validation:** one scripted owner walk on the after build (rows visible, rebind each, use each on a Refinery and a Wheel, restart, clear Confirm, reset) captured with logs; dual-SHA baseline CUT (baseline is trivially "rows absent"). Whether a lean after-only validator pass is required before the push is Skippy's call; no push is planned now (dk-8fd94c66 on hold).
- **Docs:** DECISIONS, GOTCHAS, FEATURES + one README paragraph; stale-guidance notes become one Docket item.
- Open owner product questions: default keys for the four unbound actions (plan: unbound), and whether modifier chords (Ctrl+key) are expected.

## Owner asks (verbatim)

**Needs owner OK only if the menu approach fails:** shipping config-file keys instead would narrow the ask. That fallback must not be recorded as completion without approval.

| # | Owner's words (verbatim, with source) | Slice | Real-data acceptance check | Status |
|---|---|---|---|---|
| 1 | “can we work on adding keys to the keyboard menu for the various operations of the autocraft?” — BRIEF, Owner asks | S1–S4 | In the actual game’s Settings > Controls keyboard menu, rebind the five proposed operations, use them on a real Refinery and Spinning Wheel in a copy of the owner’s world, and retain bindings after restart. | kept |

## Goal

Add five identifiable, rebindable auto-craft actions to Grounded’s keyboard Controls menu, using the existing operations and persistence behavior in game. Keep Esc as the existing cancellation control.

Diagnosis: none (new feature; the supplied offline spike identifies feasibility questions, not a reported regression).

Proposed product scope:

| Menu label / action name | Active context | Provisional default |
|---|---|---|
| Auto-craft: Toggle AUTO / `RN_AutoToggle` | Open, active supported machine; same highlighted-recipe behavior as clicking AUTO | Unbound |
| Auto-craft: Assign Chest / `RN_AssignChest` | Open supported machine without an assigned chest | Unbound |
| Auto-craft: Confirm Chest / `RN_AssignConfirm` | Picking a chest after the machine screen closes | F6, subject to S1 |
| Auto-craft: Show Attached Chest / `RN_ShowChest` | Open supported machine with an assigned chest | Unbound |
| Auto-craft: Unassign Chest / `RN_Unassign` | Open supported machine with an assigned chest | Unbound |

Assign and Unassign remain separate actions, matching the existing primary button’s availability. No new cancel row or gamepad bindings.

## Placement

Paths below use:

- `G`: `~\projects\Grounded`
- `R`: `~\projects\.worktrees\RecycleToInventory\autocraft-m2`
- `Q`: `G\mods\GroundedQoL`

| File | Responsibility and placement |
|---|---|
| `G/docs/plans/auto-craft-keybinds.md` | This specification; plans belong in the workspace repo. |
| `R/tools/reflection_check/KeybindChecks.cpp` — new | Read-only settings, mapping-layout and controls-metadata inspection. Register through existing `Checks.hpp`, `main.cpp` and `CMakeLists.txt`. |
| `R/src/autocraft/rules/KeyBindings.{hpp,cpp}` — new | Action identities, keyboard-chord normalization and fresh-press rules, independent of game objects. Conditional config fallback parsing also belongs here. |
| `R/src/autocraft/ui/input/GameBindings.{hpp,cpp}` — new | Game-thread mapping registration, saved-delta handling and effective-binding snapshots. Keep engine input details out of screen rendering and the worker poller. |
| `R/src/autocraft/ui/input/ControlsMenu.{hpp,cpp}` — new | Recognize and relabel only the five custom Controls rows; observe menu binding changes and request refresh. |
| `R/src/autocraft/ui/Input.{hpp,cpp}` — changed | Existing polling thread consumes coherent binding snapshots and publishes fresh action edges. No UObject access from this thread. |
| `R/src/autocraft/ui/screen/ScreenCommands.{hpp,cpp}` — new extraction | Extract command eligibility and operation dispatch from `CraftingScreen::Intercept` and `OnChestClick`, shared by mouse and keyboard. Continue using `StationApi` and `OnChestAction`. |
| `R/src/autocraft/ui/screen/CraftingScreen.cpp` — changed | Supply the current screen context, drain keyboard commands on a safe game-thread tick, and refresh presentation after shared dispatch. Retain screen discovery/rendering here. |
| `R/src/autocraft/ui/assign/ChestAssign.{hpp,cpp}`, `ChestPrompt.cpp` — changed | Consume mapped confirmation presses; replace fixed F6 messages/prompt text with the effective binding. Preserve existing session behavior. |
| `R/src/autocraft/AutoCraft.cpp`, `CMakeLists.txt` — changed | Wire initialization and compilation. Startup registers listeners; engine calls occur later on the game thread. |
| `R/tools/autocraft_check.cpp` — changed | Add pure binding and dispatch-rule checks to the existing fast gate. |
| `Q/tools/pak/autocraft-controls.js` — new | Assert stock `GlobalControlsData`, append action metadata, verify read-back. Separate from the unrelated QoL value patcher. |
| `Q/scripts/pak/build-autocraft-controls.ps1` — new | Build the optional `zzAutoCraftControls_P` trio using the existing pak pipeline conventions. |
| `Q/tools/pak/zen-container.js` — extraction if required | Extract reusable Zen arc repair/verification from `tools/pak/doorpost/doorpost.js`; update that caller rather than copy its implementation or import DoorPost-specific behavior. |
| `R/scripts/autocraft-controls.ps1` — new; `scripts/deploy.ps1` — changed | Companion-pak install/removal and hash ownership in a dedicated helper; existing deployment delegates to it for the auto-craft package. Preserve unrelated paks and saved settings. |
| `R/src/autocraft/rules/AutoCraftRules.{hpp,cpp}` — conditional | Only if the fallback is selected: delegate parsing of a new `keybinds` object to `KeyBindings`; keep retired fields ignored. |

No touched native file currently requires a size-driven split; `CraftingScreen.cpp` is approximately 472 lines. Extract commands because it already mixes presentation and command handling. Keep every resulting code file below approximately 800 lines.

Tradeoff: the prototype uses a whole-asset metadata override and runtime English row labels. This avoids a custom settings screen and additional localization assets, but requires regeneration after game updates and checking for competing overrides.

## Sequence

### S1 — essential — One live read before product implementation

Extend the read-only checker, then run it **once** against a loaded copy of the owner’s world, with Controls instantiated. Capture:

- The live `MaineGameUserSettings` instance and `AddedActionKeyBinds` / `RemovedActionKeyBinds`: reflected array element types, offsets, sizes and values.
- `Default__InputSettings.ActionMappings`, including every key and modifier; specifically identify `UIAssign`, `UIUnassign`, `UITakeAll`, `UIAltSelect`, `UIAltSelect2`, `UISelect` and `UICancel`.
- Reflected contracts for adding/rebuilding/querying mappings, reset notifications, and converting action/key names where needed.
- Relevant `GlobalControlsData` metadata, custom-row presentation fields and active-window information needed to distinguish an active machine from a covered one.
- F6’s actual conflicts in the applicable contexts.

**Go:** required layouts and callable contracts are readable and consistent; a safe registration/read path can be specified from that evidence.

**No-go:** required contracts are missing or ambiguous. Stop the menu implementation and report the precise blocker; consider the conditional fallback below. `SKIPPED` is not success.

The spike’s proposed “one live read” conflates inspection with mutation. `reflection_check` opens the process read-only and cannot call game functions, insert a row, or prove persistence. S1 authorizes proceeding to S2; it does not establish menu feasibility.

### S2 — essential — Prove one complete menu action

Implement only Confirm Chest first, including its metadata row, runtime registration, menu label, effective-key polling and prompt.

- Build a standalone companion pak from stock assets. Preserve every existing action, `AxisData`, `ConflictContextData` and `IgnoredConflicts`. Use UI category, keyboard rebinding enabled, gamepad rebinding disabled/hidden.
- Register the action through reflected APIs on the game thread. Establish initialization ordering against saved deltas; never overwrite an existing binding or resurrect an intentional unbind.
- Prefer bounded reads of the reflected `ActionMappings` array for snapshots. `WidgetCalls::CallWithArgs` does not return or release output arrays; do not treat it as a ready-made `GetActionMappingByName` wrapper.
- Refresh after accepted changes, clears and resets, and before entering an actionable context. Do not depend solely on `OnKeyBindsReset` or on nested ProcessEvent callbacks reaching listeners.
- Publish both keyboard slots and their modifiers coherently to the poller. Reset edge state on binding/context/focus transitions so a held key cannot become a new command.
- Replace all fixed F6 prompt text and logs, including cached prompt presentation.

**Live gate:** the row appears from title-screen and paused-world Settings; binding F6 to a verified-free alternative works immediately; clear remains unbound; reset restores the chosen default; a complete quit/relaunch retains the edited binding and honors removal of F6. Confirm that an intentionally unbound custom row remains visible, since S3 proposes unbound defaults.

Also exercise the stock conflict popup in the actual confirmation context. Check `InGameGeneral` together with interaction conflicts; do not assume the spike’s suggested category covers E Open.

If visibility, delta replay, reset or conflict behavior fails, do not expand to the remaining actions or invent a new input-hook system. Record the failed gate and return the scope decision.

### S3 — essential — Add the other four operations through shared commands

Expand the metadata to five rows and extract `ScreenCommands`.

- Mouse AUTO and chest clicks, plus new keyboard commands, use the same eligibility checks and existing operation APIs. Preserve highlighted-recipe semantics, sidecar commit behavior, feedback and visual refresh.
- Only the active, uncovered supported host machine accepts machine commands. Ignore commands during Controls rebinding, text entry, unrelated menus, unsupported screens and absent machine contexts.
- Drain keyboard commands from an actor/game-thread tick. Keep screen closure and widget creation outside Slate paint and click interception.
- Assign is available without a link; Show and Unassign require one. Unassign preserves AUTO and recipe. Confirmation still requires a fresh press after entering Picking.
- Preserve Esc cancellation and its existing grace period. Discard stale edges when screens change or focus is lost.
- Honor both keyboard slots and modifier chords. Unknown key representations must produce an explicit unsupported-binding diagnostic, never silently select F6 or another default.
- Package the tested DLL with its companion trio. Deployment validates hashes, refuses while the game runs, and removes only its own companion files when uninstalling or switching away from auto-craft.

**Fast gate:** `aobcheck` and `autocraft_check`; pak build/read-back verification.

**Acceptance:** all five rows control the corresponding existing behavior on both real supported machines, with no duplicate activation or changes while editing bindings.

### S4 — essential — Independent validation and documentation

Freeze native and pak source SHAs plus DLL/trio hashes. Have the independent validator execute the method below. Record actual results, including limitations; no push.

### F — optional — Config-file fallback after a no-go

Use new named fields under `AutoCraft.json.keybinds`, with explicit unbound values and validated keyboard codes. Reuse the same poller, command routing and dynamic prompt; retain ignored legacy `keyVk` and `clearKeyVk`.

The fallback may be prepared after a failed gate, but substituting it for Settings-menu integration **needs owner OK**. Config keys cannot satisfy owner row 1. Never activate fallback merely because a menu binding was intentionally cleared.

Bottom-button key glyphs are deferred: both current button implementations explicitly hide them, so setting `InputName` alone is insufficient. Correct confirmation text is essential; additional button glyphs are optional follow-up work.

## Tests

Extend `R/tools/autocraft_check.cpp` with meaningful behavioral checks:

- Both binding slots, modifier matching and explicit unbound actions.
- A held key, focus regain, binding replacement or screen transition cannot synthesize a fresh press.
- Entering Picking while confirmation is held cannot assign until release and another press.
- Commands are rejected in inactive/covered contexts; Assign, Show and Unassign respect link state.
- Saved additions/removals prevent default resurrection; repeated initialization is idempotent.
- If fallback is built: valid defaults, explicit unbind, invalid values and continued ignoring of retired fields.

In the pak patcher, assert unique names, expected stock baseline, exactly the intended additions and unchanged stock metadata. Verify imports/external arcs against stock as well as JSON read-back; existing tooling documents `to-zen` arc corruption.

Live checks cover settings persistence, reset, conflicts and actual operation execution. Pure tests and producer logs cannot replace those observations.

## Verification

The implementer runs, from `R`:

- `powershell -File scripts\build.ps1` — documented build; runs both fast checks.
- `out\aobcheck.exe C:\Tools\ghidra-proj\Maine-Win64-Shipping.exe` and `out\autocraft_check.exe` when checking existing artifacts directly.
- `out\reflection_check.exe` for S1; inspect the required rows, not just its exit status.

The new builder must document and support, from `Q`:

- `powershell -File scripts\pak\build-autocraft-controls.ps1 -DryRun`
- `powershell -File scripts\pak\build-autocraft-controls.ps1 -GameDir <stock-only-game> -SteamBuildId 18247588`

Follow the existing extraction, conversion, Zen verification and read-back pipeline. Publish artifacts only after those checks; ship the exact live-tested trio because repacking is not deterministic.

The orchestrator stages the package with Grounded closed, using the existing `deploy.ps1 -AutoCraft -GameDir <staged-game>` workflow extended for the companion. Keep UE4SS disabled and run only one game process at a time.

## Validation

- **Claim:** Five auto-craft operations are rebindable through Grounded’s keyboard Controls menu, execute correctly in their intended contexts, and retain bindings after restart.
- **Metric:** Visible custom-row count; deterministic PASS/FAIL for rebinding, operation execution, persistence, clearing, reset and context isolation.
- **Method:** Independent `validator`, following `~/.claude/agents/validator.md`. The orchestrator prepares packaged before/after builds on host7 with isolated configuration and a disposable copy of the owner’s real world; the validator does not install them. Record native/pak SHAs, artifact hashes, game build, effective keys and video/screenshots. Use the same real Refinery, Spinning Wheel, two chests and ingredients for both SHAs.
  1. Open keyboard Controls from the title screen and from the loaded world. Record custom-row count and labels. On the baseline, absent rows are recorded as absent; dependent new-action checkpoints are unavailable, not passed.
  2. Bind all five actions to distinct available keyboard inputs chosen from the real mapping inventory. Exercise a second slot and a modifier chord. Confirm a deliberate conflict produces the stock warning, then restore non-conflicting inputs.
  3. On each supported machine, toggle AUTO, start Assign, confirm the aimed chest, Show it, cancel with Esc and Unassign. Verify actual gears, link/line presentation and preserved AUTO/recipe state. Confirm one completed batch reaches the assigned chest.
  4. Change Confirm again. Require the prompt and behavior to follow the new key; the previous key must not confirm. Hold the key across session entry and require a fresh press.
  5. While capturing a binding, typing in a text field, covering the machine with Settings, using an unrelated screen and switching focus away/back, require no unintended auto-craft operation.
  6. Fully quit and relaunch; verify all edited bindings still work. Clear Confirm, quit/relaunch again, and verify it stays unbound with no F6 fallback.
  7. Reset bindings through the game; verify declared defaults and unbound defaults. Confirm existing mouse controls, stock Craft, Take All, Open and Close still work.
  
  Use sequential restarts within the same deterministic run, never concurrent game launches. Retain independent observations and settings deltas; producer logs are supplemental. Missing staging isolation or required observations yields INCONCLUSIVE.
- **Runs:** One complete deterministic sequence per SHA.
- **Target:** Five correctly labeled rows; all applicable after checkpoints PASS; no default resurrection, duplicate action or out-of-context operation.
- **Baseline:** pending. The orchestrator obtains the independent pre-change report before developer dispatch.

## Docs

- `G/docs/DECISIONS.md`: five contextual actions, provisional defaults, persistence ownership and conditional fallback.
- `G/docs/FEATURES.md`: keyboard-menu integration and verified delivery status.
- `G/docs/GOTCHAS.md`: saved-delta ordering, intentional unbinds, read-only checker limits and whole-asset conflicts.
- `G/STRUCTURE.md`: add this plan under the existing plans layout.
- `Q/STRUCTURE.md`, `docs/GOTCHAS.md`, `docs/FEATURES.md`: companion builder/tool placement, regeneration requirements and tested package status.
- `R/README.md`: menu labels, contexts, defaults, installation/removal and validation instructions.

Flag stale guidance rather than adopting it: the root architecture’s “own mods are pak-only” predates the native DLL; assignment code now lives under `ui/assign/`; current chest tracing uses the native relocate tracer, not the older HUD-canvas description.

## Open questions / assumptions

- **Which operations get keys?** Planned: five separate actions above; cancellation stays Esc. The brief delegates this selection to the planner.
- **Default keys?** Planned: F6 for confirmation if S1 supports it, other actions initially unbound. The owner can choose additional defaults after reviewing actual conflicts.
- **Gamepad out of scope?** Assumed yes. Keyboard rows remain hidden from controller binding lists; no new controller behavior.
- **Assign when already linked?** Planned to mirror the existing UI: Unassign first, then Assign.
- **Fallback acceptable?** Unresolved only if a gate fails. Config-only delivery requires recorded owner approval.
- **Scope:** preserve current host-only eligibility and existing station persistence; no multiplayer-authority redesign, custom binding screen or native input hook.
- **Delivery:** this is the plan Markdown for the orchestrator to save at `G/docs/plans/auto-craft-keybinds.md`. The planning session was read-only; no files were written and no builds, tests or game launches were performed.
## Validation amendment (lead, 2026-12-01; supersedes the `## Validation` method/runs/baseline above where they differ; matches Chosen scope)

- **Claim:** five auto-craft operations are rebindable in Grounded's keyboard Controls menu, fire their existing behaviour, and bindings persist across restart.
- **Legs kept:** (1) rows visible (count and labels) in Settings > Controls; (2) rebind each of the five to a free key and use it on a real Refinery and a real Spinning Wheel; (3) Confirm Chest follows its rebound key (old key inert, prompt text matches); (4) clear Confirm stays unbound after restart (no F6 resurrection); (5) reset restores declared defaults; (6) full quit/relaunch keeps edited bindings; (7) existing mouse AUTO/chest buttons and stock Craft/Take All/Open/Close unchanged; (8) no operation fires while a Controls capture is active.
- **Legs cut (Chosen scope):** modifier chord, deliberate-conflict popup matrix, text-field/focus-switch isolation matrix, dual-SHA baseline run.
- **Method:** scripted owner walk sheet on the after build (the DLL + `zzAutoCraftControls_P` trio, exact SHAs recorded), the lead copying AutoCraft.log and the in-DLL one-shot dump and `GameUserSettings.ini` bindings section after each leg into `.tmp\keys-walk-<step>.txt`. Baseline = the pre-change main/autocraft-m2 19741d2 build shows no custom rows (stated, not re-measured). The independent validator, if required before any push, runs after-only from those captures.
- **Target:** five labelled rows; legs 1-8 PASS on both a Refinery and a Spinning Wheel.

## Validation-bar check result (Sol/high, 2026-12-01; .tmp/keys-bar-check.md) — BAR GAPS, folded in here

Sign-off requires (supersedes the amendment where it differs):
- **Baseline leg is NOT cut:** the independent validator must itself observe zero custom rows on native baseline `19741d2b479dfe09cebd721e1a59b6f13f4585d7` (installed build 205712B5 equals it; do this observation BEFORE deploying the keybinds DLL; a lead statement is not evidence). Minimal: Controls menu zero custom rows + capture.
- **Legs 1-11:** baseline zero rows; five labelled rows from title and in-world Controls; rebind all five and execute each exactly once on a real Refinery AND Spinning Wheel; second keyboard slot exercised (chords stay cut); Confirm uses rebound key, prompt shows it, old key ignored; holding Confirm while entering Picking does not fire until release + fresh press; clear Confirm, restart, still unbound (no F6 resurrection); reset restores F6 for Confirm and unbound for the rest; full quit/relaunch preserves edits and all five still work; existing mouse ops and stock Craft/Take All/Open/Close unchanged; no operation fires during Controls capture.
- **Independent validator `VERDICT: PASS` is mandatory** as a compare report naming both SHAs; after-only PASS, owner quotes, or lead logs are insufficient.
- Validator inputs: this plan; before native SHA 19741d2; after = reviewed autocraft-keybinds HEAD; pak source before/after (start 689a62f); DLL + trio hashes + game build; literal capture paths (walk sheet, every .tmp\keys-walk-<step>.txt, original AutoCraft.log, one-shot dump, bindings snapshots, video/screenshots for live legs).
- Cuts approved: chords; conflict popup matrix; text-field/covered-screen/focus-switch matrix; full dual-SHA execution.

## Baseline (independent validator, Opus, 2026-12-01 ~3:40 PM CT)
Baseline: 19741d2b479dfe09cebd721e1a59b6f13f4585d7 (dwmapi 205712B5), custom auto-craft rows 0 (installed GlobalControlsData ActionData 93, RN_ 0; live Keyboard controls list scrolled end to end, 85 frames, 0 auto-craft rows), VERDICT PASS (baseline), report .tmp\keys-baseline\baseline-report.md. Caveat: observed from the title-screen Options > Keyboard list, not in-world; reflection_check exposes no controls data. Skippy accepted this as the baseline for the menu-visual leg.

## Owner asks added 2026-12-01 (S2/S3 live gate feedback; verbatim)
| # | Owner's words | Slice | Real-data acceptance check | Status |
|---|---|---|---|---|
| 2 | "still not seeing the controlls" (rows listed under the wrong label "Assign HotPouch Slot") | fix round | In Settings > Controls the five rows read "Auto-craft: ..." | PASS (owner "all good", 2026-12-01 ~5:30 PM CT, DLL 2F931B64 + pak F58D8C70) |
| 3 | "these are not in their own section" (a) the auto-craft keys get their OWN section/header in Controls (e.g. "AUTO-CRAFT"), not inside UI | fix round | A distinct AUTO-CRAFT header with the five rows under it | PASS (owner "all good", 2026-12-01 ~5:30 PM CT, DLL 2F931B64 + pak F58D8C70) |
| 4 | "i assigned 1 and 2 to new keybinds but they are not showing in the machine" (b) the machine-screen buttons show the bound key glyph like the stock buttons, for every bound action, and update after a rebind | fix round | Bind a key, open a Refinery and a Wheel: the button shows the glyph; rebind: it updates | PASS (owner "all good", 2026-12-01 ~5:30 PM CT, DLL 2F931B64 + pak F58D8C70) |
| 5 | (implied) a rebound key performs its action on the machine screen | fix round | Bound 3 / G fire Toggle AUTO / Assign Chest on a real machine | PASS (owner "all good", 2026-12-01 ~5:30 PM CT, DLL 2F931B64 + pak F58D8C70) |
