# Auto-craft: own AUTO-CRAFT section in Settings > Controls

## Chosen scope (lead, 2026-12-01; route approved by Skippy)

PREFIX DROP PASS (owner screenshot 2026-12-01, DLL C965EAC9 + pak e3ababd). Keep: S1 items 1-5 (route A1, header text via string id 90106 which is already in the installed text pak, runtime populator, row filters, logged go/no-go with auto-removal on empty populator), checker rule. Keep item 6 (drop the "Auto-craft: " prefix) CUT: needs a pak rebuild; deferred until the owner PASSes the section live. Cut: A2/A3 (only if go/no-go says OFF, then re-plan). No pak build in this slice. Code + fast gate only; no deploy and no game launch until the owner's re-gate result arrives.

## Owner asks (verbatim)

| # | Owner's words (verbatim) | Slice | Real-data acceptance check | Status |
|---|---|---|---|---|
| 1 | "I want a real AUTO-CRAFT section." | S1 | In the real game, Settings > Controls > Keyboard shows an AUTO-CRAFT header with our five rows beneath it (and not in the UI section). Rebinding a row there persists across a restart and the key works on a real machine. | PASS (owner "all good", 2026-12-01, DLL 2F931B64 A2 move-rows) |

Mode: prototype. Light slice (one new DLL file plus a hook call; optional text entry rides the label fix).
Evidence and alternatives: `.tmp/auto-craft-section-dig.md` (route A1; A2 fallback).
Depends on: keybinds S3 branch (`autocraft-keybinds`, `ControlsMenu.cpp` row->action map from `Init`).

## Goal

The DLL adds a real section at the end of the Keyboard list when Controls opens. It makes no asset edit.

## S1 - DLL section (route A1)

Area: RecycleToInventory, new `src/autocraft/ui/input/ControlsSection.{hpp,cpp}`. `ControlsMenu.cpp` only forwards the row/Init events to it.

1. From the first live keybinding row: `row.Slot.Parent` (ControlListBox) -> outer x2 (populator) -> `Slot.Parent` = `KeyboardList`. Keep one LiveRef pair per `KeyboardList`.
2. Header: `WidgetBlueprintLibrary::Create(UI_HeaderText_C)`. Set `LocalizedString = {1, 90106}` before `AddChild` if the label-fix text pak carries 90106 "AUTO-CRAFT MAPPINGS"; otherwise call `SetText("AUTO-CRAFT MAPPINGS")` after `AddChild` and re-apply it on rebuild. Then `AddChild(KeyboardList)` and `CopySlotLayout` from the PhotoMode header's slot.
3. Populator: set the CDO `Default__UI_KeybindPopulator_C.Category` to UI (3), Create, restore the CDO (0), set the instance's Category to 3, `AddChild(KeyboardList)`, then `CopySlotLayout` from the PhotoMode populator slot.
4. Filter on every row `Init` (and on first creation, over `PanelChildren`): in the stock UI populator, collapse our 5 actions; in our populator, collapse every non-RN_ action.
5. Live go/no-go (logged): our populator's `ControlListBox` child count after the first frame. If it is 0, remove our header and populator, so the stock layout stays, log "section OFF: runtime populator did not fill", and stop. Then take A2 only after the lead/Skippy agrees.
6. Optional, rides the label fix: drop the "Auto-craft: " prefix from the 5 row labels.

Acceptance: the owner sees the AUTO-CRAFT header directly below PHOTO MODE MAPPINGS with exactly our five rows, and the UI section no longer lists them. Rebinding a row in the new section updates the ini `AddedActionKeyBinds`, survives a restart, and the key fires on a Refinery or Spinning Wheel. "Reset to defaults" keeps the layout.

Out of scope: the Controller tab (our actions are keyboard-only), any `UI_Options` blueprint/pak edit, new enum or category values (A3), a separate options tab, gamepad glyphs.

Verification (fast gate): the DLL builds (`scripts/build.ps1`); `tools/autocraft_check` passes. Add a pure rule to the checker: given (populator is ours / stock UI, action name), it returns whether the row is visible. One deploy plus the owner's live walk, with the DLL log showing `section: header + populator added, N rows filled, 5 shown`.

Validation: none (owner live gate: the result is visual and per-rebind, and is checked by the owner walk above. It makes no measurable outcome claim.)

## Risks

- If a runtime populator stays empty, use the A2 fallback (move rows under a header inside the stock UI list). This needs Reset/rebuild re-application.
- Duplicate hidden rows of the same action in the stock list are harmless by design. Check once that a rebind in the new section does not show a conflict with its hidden twin.
