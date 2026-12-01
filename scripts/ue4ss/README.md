# UE4SS v4 host-safety experiment scripts

Prepare-only tooling for the plan "host3 hosts with UE4SS v4.0.0 + the Grounded config, no mods". Nothing here
runs by itself; the owner/lead runs it on the host when the experiment starts.

- `install-test.ps1` - verifies both zips (SHA256) and the Steam build id, extracts UE4SS v4.0.0 into `Win64`,
  overlays the Grounded config, forces `HookInitGameState = 0` and every mod to `0`, writes
  `<GameDir>\_ue4ss-test\manifest.json` (pre-install listing + every added file with sha256). Never touches Paks.
- `uninstall-test.ps1` - removes exactly what the manifest lists (plus runtime output under `Win64\ue4ss`), verifies
  `Win64` equals its pre-install listing, archives manifest + logs to `_ue4ss-test\done-<timestamp>`.

Both take `-DryRun`, `-GameDir`, `-WorkDir` (dry-run log). `-TestMode` skips the game-running check and is ignored
when `GameDir` is under `Program Files`. `-ZipDir` defaults to `.tmp\ue4ss-v4-dl` (not committed).
Exit: 0 ok, 1 prerequisite refused, 2 failure. Back up the Saved games first (separate owner step).

## Other items in this folder

- `install-cpp-toolchain.ps1` - winget install of the C++ mod toolchain (VS 2022 Build Tools, CMake, Rust); `-DryRun`.
- `deploy-probe-mod.ps1` - copies the log-only `GroundedProbe` Lua mod into an installed UE4SS; `-Remove` deletes it. Completed-experiment tooling.
- `probe-mod/` - the log-only probe mod deployed by `deploy-probe-mod.ps1`. Completed-experiment tooling.
- `dump-mod/` - a Lua object-dump mod used to inspect game classes. Completed-experiment tooling.

The Lua recycle mods (`recycle-mod`, `recycle-probe`) were removed; see `docs/GOTCHAS.md` ("Lua recycle attempt").
