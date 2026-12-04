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

- **Auto-craft B1 (2026-12-02).** (1) The existing drain treats EVERYTHING in the station inventory as finished
  output, so B1 must never stage ingredients there (VerifyBatch requires the station inventory unchanged). (2) New
  or moved-in chests take ~30 s to count (shared sliced sweep, 30 s refresh; nothing crafts before the first complete
  sweep). (3) An integrity fault survives rescans/edits and clears only when that station's AUTO goes off and on
  (wait >1 s between, the loop ticks once a second) or the game restarts. (4) `ProductionTime` is calendar units,
  ~120 real seconds each (Crude Rope 1.2 -> ~144 s); the `120` is the default-day-length value from the S1 probe.
  (5) Far-away production proven only at 54 m; 269 m was inconclusive (4 s window). (6) A downgrade to an older DLL
  is safe for B1 (config-only), unlike a sidecar version bump. (7) Sweep cost 10.4 ms / 348k slots was measured
  live; per-station `Near()` cost is not yet measured.

- **Limiter UI v2 (UI_BottomButton):** hiding only the key glyph leaves `Overlay_0 -> SizeBox_1` (58x44) in front of the text, so it looks right-justified and the button is wide; collapse the whole `Overlay_0`. Label buttons sized by their text break row alignment: give both the same minimum width.
- **Output cap count:** `GetItemCount` (the game's pool count) includes the player's backpack, so cap/HAVE on the vanilla route include it; the cap used to ignore nearby storage entirely.

- **Game backups live on the NAS (2026-12-04, owner ask "for game backups make sure were using NAS").** C: was
  filling up. All backups (pre-swapNN paks, save backups, backpack-solo backups) go to
  `\host2\home\Backups\Steam Game Backups\Grounded\<name>\` (falls back to `\localhost\home` off-LAN,
  same as the transcript backup). Real copies, no hardlinks, so back up only the changed paks and saves, never the
  stock game. Scripts in `scripts/backup/` (`-DryRun`, size+SHA256 verified, end OK/FAILED):
  `backup-to-nas.ps1 -Name pre-swapNN -Path <files/dirs>`, `restore-from-nas.ps1 -Name pre-swapNN -Destination <dir>`
  (refuses while Grounded runs and the destination is the Steam install), `move-backups-to-nas.ps1 -Source <dir>`
  (copy, verify every file, then delete the local copy). `backpack-solo.ps1` writes its backups to the NAS too
  (`...\Grounded\backpack-backups`; local `.tmp` only with a warning if the NAS is unreachable). To restore swap34:
  close the game, `restore-from-nas.ps1 -Name pre-swap36-backup -Destination <Paks dir>` (add `-DryRun` first).
  Kept local on purpose: `.tmp\stockgame` (hardlinked to Steam) and `.tmp\evidence-postfail`.
