# GOTCHAS

Traps. Each: **trap -> why -> do instead.** The pak asset, build and test traps (to-zen corruption, stock-only
Paks folder, rebuild after patches, test with UE4SS off) live in the mod repo: `mods/GroundedQoL/docs/GOTCHAS.md`.

## Multiplayer host

- **UE4SS on the host crashes hosting.** -> Known UE4SS-for-Grounded bug. -> Host starts without
  `dwmapi.dll` and injects late (07-our-setup.md). After injection, never quit to menu and re-host
  in the same game process: fully quit and relaunch. A player joining after injection may crash it.
- **Every player installs the same pak.**
- **ssh-launched Grounded runs in session 0 and GPU-crashes.** -> Launch through the interactive scheduled task.
- **Hauling_P (Nexus 72, 2022 BP) crashed the host on world load** with the current game build, cause unknown.
  It also conflicts with our player-blueprint override. Do not install it with GroundedQoL.
- **Lua recycle attempt (2026-11-30).** -> A Lua `RegisterHook` on `Building:DropItem` never fires (native call).
  `SurvivalPlayerCharacter:TryPickupItem(item,false)` does add to hands/inventory but leaves the `SpawnedItem`
  ground actor behind (duplicates; the vanilla interact destroys it). `InventoryComponent:AddItem` takes 2
  params (`CanAddItem` called with 1 returned false, `AddItem` threw). A `NotifyOnNewObject(/Script/Maine.SpawnedItem)`
  callback plus `FindAllOf('Building')` polling coexisted with two host access violations inside UE4SS.dll
  (v1 19:05, v1.2 19:46, 2026-11-30; evidence under `.tmp/crash-v1` and `.tmp/crash-v12`, not committed).
  -> Recycling needs the native DropItem path: see `docs/plans/recycle-to-inventory-cpp.md`. The Lua mods were
  removed from the repo (history keeps them); the installed copy in the game folder is disabled.

- **Assign Chest (2026-12-01).** `KismetSystemLibrary::DrawDebugLine` is a no-op in the Shipping exe
  (`ENABLE_DRAW_DEBUG` is off): draw on the HUD canvas, only right after the HUD's `ReceiveDrawHUD` (the Canvas is
  null outside DrawHUD). Widget changes (CloseUI, creating the prompt control) run from an actor `ReceiveTick`, never
  from the click interceptor or a widget `Tick` (Slate paint). Our own ProcessEvent calls from a listener do not reach
  other listeners, so the crafting screen never sees the Destruct of a screen we closed: check closure with
  `OnScreen` instead. Aim only with the stock `InteractableInRange` target (the camera-ray fallback is diagnostic).
