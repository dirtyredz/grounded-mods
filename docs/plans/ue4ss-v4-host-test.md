# Plan: UE4SS v4 host-safety experiment

Status: PREPARED, NOT RUN. Owner (2026-11-29): "Plan it now and prepare but were still playing so wait for my say so before running any installs". Nothing below touches either game folder or process until the owner says go.
Mode: prototype. Parent study: [docs/research/mod-loader-feasibility.md](../research/mod-loader-feasibility.md).

## Owner asks (verbatim)

| # | Ask | How this plan accounts for it |
|---|---|---|
| 1 | "can we explore building soemthing better then the loader that doesnt have issues with multiplayer so we can make better mods?" | This experiment decides whether a fixed UE4SS is that loader (study, section 4). |
| 2 | "remember i dont want to deal with running a loader and worrying about whos online and fixing if someone drops or joins mid game" | Criterion Z below: UE4SS loads automatically at launch (no late injection, no shortcut, no timing), and join/leave/rejoin need no action. |
| 3 | "Run the UE4SS v4 host-safety experiment: on a throwaway world, host3 hosts with UE4SS v4.0.0 + Grounded config auto-loaded (no mods), host7 joins/leaves/rejoins. My real world must not be touched; remove UE4SS afterwards. Tell me when you need us at the PCs." | Steps 1-9; the throwaway world is a NEW world; both Saved Games folders are backed up first; uninstall is step 9. |
| 4 | "Plan it now and prepare but were still playing so wait for my say so before running any installs" | Prepare-only now. No install, no launch, no game-folder change until the owner says go. |

## Goal and scope

Question: does UE4SS v4.0.0 with its shipped Grounded config, loaded automatically at launch with no mods, keep the multiplayer host alive through world load, a client join, leave and rejoin?
Why: the 2026-11-29 01:22 host crash was UE4SS v3.0.1's default `InitGameState` hook calling the wrong function (see study section 1). v4.0.0 ships a Grounded config that fixes the engine layout; nobody has tested hosting on it.
Out of scope: any mod (all UE4SS mods off), orax, Lua, C++ mods, host7 running UE4SS (host7 is the plain client), changing our pak set.

## Inputs prepared (already done, nothing installed)

- UE4SS v4.0.0 official GitHub release, downloaded to `.tmp/ue4ss-v4-dl/` (gitignored): `UE4SS_v4.0.0.zip` sha256 `251ad0d1...c81e45` and `zCustomGameConfigs.zip` sha256 `1fd90a87...ab9c2d`. Both match the digests GitHub publishes for the release assets. No separate signature is published and the DLLs are unsigned, so the hash is the only provenance check.
- Config inspected, not run: `Grounded/UE4SS-settings.ini` (EngineVersionOverride 4.27, `bUseUObjectArrayCache=false`, console, GUI console and hot reload off, crash dumping off, all engine hooks on), plus `VTableLayout.ini` (615 lines) and `MemberVariableLayout.ini` (127 lines). The install script additionally sets `HookInitGameState = 0` (belt and braces) and writes a `mods.txt` with every mod off.
- Scripts (written by a dispatched developer, dry-run tested only against a fake game tree under TEMP): `scripts/ue4ss/install-test.ps1`, `scripts/ue4ss/uninstall-test.ps1`.
- host7's `Win64` is clean (no `dwmapi.dll`, no `ue4ss`). host3's `Win64` holds only the stock files. So install adds `dwmapi.dll` plus a `ue4ss\` folder and nothing else; uninstall removes exactly those.
- Save locations: `%USERPROFILE%\Saved Games\Grounded` on both PCs (host7 has one world, ID-EC4A...; host3 has ID-5BC5... with AUTOSAVE 0-2 and LOGOUT-SAVE). The folder also holds `steam_autocloud.vdf`, so Steam Cloud may sync saves: back up before, and do not delete or edit cloud state.

## Pass / fail criteria

Pass requires ALL of:
- **Z (zero-touch):** UE4SS loads on its own when the game is launched normally from Steam on host3 (`ue4ss\UE4SS.log` is created at launch and reports the Grounded config). No injector, shortcut, delay or ordering is used anywhere.
- **H1:** the host loads the new world and runs at least 5 minutes with no crash.
- **H2:** host7 joins; the host stays up for 5 minutes with the client present.
- **H3:** the client leaves (back to menu); the host stays up and keeps running 2 minutes.
- **H4:** the client rejoins and plays 2 minutes; the host stays up.
- **H5:** the host quits to menu, then hosts the same throwaway world again and the client joins again (the re-host path is the one that re-runs the hooked function).
- **D:** no new `.dmp` in host3 `Saved\Logs` or `Saved\Crashes`, and no new Windows crash report for Maine; UE4SS.log has no error lines about hooks or the vtable.
- **S:** the owner's real world folder is byte-identical to its pre-test backup.

Fail: any crash or hang at any step, or Z not met. A crash is a result, not a retry: collect the dump and log (they are the "after" evidence against the 01:22 dump), run uninstall, and report. Do not iterate on the rig more than once (one fix and one re-run, then escalate with "check by hand").
If it fails, the first bisect is the per-hook switches in `UE4SS-settings.ini` (study section 4, step 4).

## Owner steps (what we need from the owner at test time)

Everything else is run by the lead through the scripts. Times assume both PCs are free and the owner says go.

1. Close Grounded on both PCs (nothing else; the scripts refuse while `Maine-Win64-Shipping` runs). Tell the lead when both are closed.
2. Wait. The lead runs the backup (step A below), the install on host3 only, and checks with dry runs.
3. On host3, launch Grounded from Steam normally (no shortcut). Create a NEW world (name it THROWAWAY-UE4SS; never select the real world), start hosting.
4. On host7, launch Grounded normally (plain, no UE4SS), join the THROWAWAY world by friend/invite, play 5 minutes, then follow the leave / rejoin / re-host sequence in H3-H5. Tell the lead what you saw at each step.
5. When done, quit both games and tell the lead. The lead runs the uninstall and verification, deletes nothing of the throwaway world without asking.

## Lead steps (scripted, run only after the owner's go)

A. Backup (read/copy only): copy `%USERPROFILE%\Saved Games\Grounded` to `Saved Games\Grounded-backup-<timestamp>` on both PCs (host7 locally, host3 over ssh) and record a file-hash listing of each real world for criterion S.
B. Confirm `Maine-Win64-Shipping` is not running on either PC; confirm Steam build id 18247588 (the script does it too).
C. Dry run: `scripts/ue4ss/install-test.ps1 -DryRun` on host3 (script copied to a temp folder there; nothing else changes).
D. Install: the same without `-DryRun`; it writes `_ue4ss-test\manifest.json`. Read back the manifest.
E. Owner steps 3-4 (observe: ssh to read `ue4ss\UE4SS.log` and watch for dumps; no game launches over ssh, that causes the known GPU crash).
F. Uninstall: `scripts/ue4ss/uninstall-test.ps1` on host3; verify `Win64` matches the pre-install listing; hash-compare the real-world folders against step A.

## Rollback

- Uninstall script removes exactly what the manifest lists (`dwmapi.dll`, `ue4ss\`), then verifies `Win64` against the pre-install file list. Our pak set (zzGroundedQoL_P, zzGroundedQoL_BP_P, AutoPickUp_P, zAchievementEnabler_P) is never touched.
- If the game cannot start at all with UE4SS (not a crash during play): run uninstall; same procedure.
- If the real world is somehow affected: restore from the step A backup (copy back, game closed). The real world is never loaded while UE4SS is installed, so this should not arise.
- Manual fallback if the script itself fails: delete `Win64\dwmapi.dll` and `Win64\ue4ss\` (the only two additions).

## Save safety

- Back up both Saved Games folders first (step A). The throwaway world is a NEW world created while UE4SS is installed; the owner's real world is never selected or loaded with UE4SS present.
- Steam Cloud autosync may upload the throwaway world; harmless, but note it. Do not touch `steam_autocloud.vdf`.
- UE4SS's own `LoadingBugWorkaroundMod`, orax etc. are off (all mods 0), so nothing in the test alters save content.

## Risks and notes

- A host crash with UE4SS v4.0.0 is a valid, useful result and would redirect to bisecting hooks or option (b) in the study.
- The test covers a no-mod UE4SS. Passing it proves the core is host-safe; each future Lua or C++ mod is a separate, smaller risk.
- The client host7 is plain; it is not tested running UE4SS. If a later mod needs client-side logic, that is a follow-up test.

## Verification (fast gate, for the prepared scripts only)

Syntax parse and a dry plus real run of install and uninstall against a fake game tree in TEMP, asserting `Win64` is restored exactly. No game folder is touched.
