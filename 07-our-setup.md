# 07 - Our setup (verified 2026-11-30, ~10:30 PM CT)

What is installed right now. Update this file whenever an install changes.
Standing rule: **all PCs run the same mod set** (owner). Tonight's install covers host7 and host3; the kids' PCs are pending.

## Machines

| PC | Role | Reach | State |
|---|---|---|---|
| host3 (wife's laptop) | multiplayer **host** | `ssh host3` | current set (below), installed 2026-11-30 9:20 PM CT |
| host7 (this PC) | multiplayer client / dev | local | current set (below), installed 2026-11-30 9:18 PM CT |
| host6 (kids) | client | `<kids-pc-user>@localhost`, key in kids-pcs | OLD set (5 pak mods incl. Crosshair, old backpack): **pending** |
| host5 (kids) | client | `<kids-pc-user>@localhost`, key in kids-pcs | OLD set: **pending** |

All: Steam, Grounded (Steam app 962130), game at `C:\Program Files (x86)\Steam\steamapps\common\Grounded`.
Never install UE4SS on the kids' PCs.

## Current set (host7 + host3, identical)

Paks in `Maine\Content\Paks\` (each `.pak` + `.ucas` + `.utoc`):

| Pak | What | `.ucas` hash (first 12 hex) |
|---|---|---|
| `AutoPickUp_P` | Nexus 216, 1.0.3 | 98F0CEEABF1C |
| `zAchievementEnabler_P` | Nexus 171 | 7D2ADB2E7764 |
| `zzGroundedQoL_P` | our GroundedQoL (final 50-slot backpack, mod commit a05ae21) | C6030A1420FA |
| `zzGroundedQoL_BP_P` | our GroundedQoL blueprint half | 74B2801D9640 |

**No crosshair pak on any PC** (owner: removed everywhere). host7's copy is in `.tmp\paks-disabled`; host3's trio was moved (not deleted) to `~\Grounded-mods-backup\paks-disabled\`.

`Maine\Binaries\Win64` on both PCs also holds the **Recycle DLL**:
- `dwmapi.dll` = recycle proxy (SHA-256 D02E1C57481520CB92DBC16400F92585B20359FBB0B0B421DDEA2DA43DE60528, built from `mods/RecycleToInventory` 5246df0, MinHook detours on DropItem / Deconstruct / CancelBuild), plus `RecycleNative.installed` marker, `RecycleNative.pdb`, and the log `RecycleNative.log`.
- host7 also has `dwmapi.dll.off` (old UE4SS loader, stays off; no UE4SS runs). host3 has no UE4SS.
- Remove: `mods\RecycleToInventory\scripts\deploy.ps1 -Remove -Apply` (game closed; archives the log first).
- Status: solo live test passed on host7; the two-player test (host3 host, host7 client, real world) is **in progress**. Outcome item: Docket `dk-9b2799c6`.

## Backups (tonight's rollout)

- host3: `~\Grounded-mods-backup\20261130-211035-rollout\` (SavedGames = full copy incl. the real world, 74 files hash-verified; Paks = old QoL/QoL_BP/Crosshair trios). Restore with the game closed.
- host7: `mods\GroundedQoL\.tmp\backpack-backups\20261130-211025-rollout\` (Paks + SavedGames 82 files). Older: `backpack-backups\{20261130-194735 originals, -195727, -200204}`.

## Installing on host3

`scripts/install/stage-host3.ps1` (stage, then `-Push`). The ssh stdin push hangs intermittently; tonight's working method was an HTTP pull from host7 with command-only ssh calls (`ssh host3 "powershell -NoProfile -NonInteractive -EncodedCommand <b64>" < /dev/null`). The owner launches Grounded on host3; there is no proven safe remote launch.

## Updating the kids' PCs

`scripts/install/sync-kids-paks.ps1` (`-DryRun`, `-Pc host6|host5`, `-NoLaunch`; log `.tmp/sync-kids-paks.log`): stages host3's `*_P.*` over ssh, closes Grounded on the target, replaces its `*_P.*` files, verifies hashes, relaunches. Pak-only: it does NOT install the recycle `dwmapi.dll` (copy path tracked in `dk-018fdad4`) and would copy no crosshair now. Not run for tonight's set.

## Not installed yet

- Door post trio (`zzDoorPost_P`, branch `door-post` @ ddb74fc in `.worktrees/GroundedQoL/door-post`): built and verified offline, awaiting a live test on host7; uninstall afterwards. See `docs/plans/door-post.md`.
- Old UE4SS + orax QoL install record: `Grounded\_mods-2026-11-29\` on host7/host3 (superseded).
- UE4SS v4 host test (prepared, not run): `docs/plans/ue4ss-v4-host-test.md`.
