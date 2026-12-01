# 07 - Our setup (verified 2026-12-01, ~12:25 AM CT)

What is installed right now. Update this file whenever an install changes.
Standing rule: **all PCs run the same mod set** (owner). host7, host3 and host5 carry the current set; host6 (not named by the owner) is still on the old one.

## Machines

| PC | Role | Reach | State |
|---|---|---|---|
| host3 (wife's laptop) | multiplayer **host** | `ssh host3` | current set + door post (hash-verified 2026-12-01 12:12 AM CT) |
| host7 (this PC) | multiplayer client / dev | local | current set + door post (door post kept installed) |
| host6 (kids) | client | `<kids-pc-user>@localhost`, key in kids-pcs | OLD set (5 pak mods incl. Crosshair, old backpack): **pending** |
| host5 (kids) | client | `<kids-pc-user>@localhost`, key in kids-pcs | current set + door post, hash-verified 2026-12-01 ~12:21 AM CT (owner decision; game closed, not relaunched) |

All: Steam, Grounded (Steam app 962130), game at `C:\Program Files (x86)\Steam\steamapps\common\Grounded`.
Never install UE4SS on the kids' PCs.

## Current set (host7 + host3 + host5, identical; host6 not yet)

Paks in `Maine\Content\Paks\` (each `.pak` + `.ucas` + `.utoc`):

| Pak | What | `.ucas` hash (first 12 hex) |
|---|---|---|
| `AutoPickUp_P` | Nexus 216, 1.0.3 | 98F0CEEABF1C |
| `zAchievementEnabler_P` | Nexus 171 | 7D2ADB2E7764 |
| `zzGroundedQoL_P` | our GroundedQoL (final 50-slot backpack, mod commit a05ae21) | C6030A1420FA |
| `zzGroundedQoL_BP_P` | our GroundedQoL blueprint half | 74B2801D9640 |
| `zzDoorPost_P` | our Wooden Post door-frame post (pak 75E714457725, ucas 24293A278454, utoc 8068163CB9EA; tested trio kept in .tmp/doorpost-tested-51790a1) | 24293A278454 |

**No crosshair pak on any PC** (owner: removed everywhere). host7's copy is in `.tmp\paks-disabled`; host3's trio was moved (not deleted) to `~\Grounded-mods-backup\paks-disabled\`.

`Maine\Binaries\Win64` on host7, host3 and host5 also holds the **Recycle DLL**:
- `dwmapi.dll` = recycle proxy (SHA-256 D02E1C57481520CB92DBC16400F92585B20359FBB0B0B421DDEA2DA43DE60528, built from `mods/RecycleToInventory` 5246df0, MinHook detours on DropItem / Deconstruct / CancelBuild), plus `RecycleNative.installed` marker, `RecycleNative.pdb`, and the log `RecycleNative.log`.
- host7 also has `dwmapi.dll.off` (old UE4SS loader, stays off; no UE4SS runs). host3 has no UE4SS.
- Remove: `mods\RecycleToInventory\scripts\deploy.ps1 -Remove -Apply` (game closed; archives the log first).
- Status: solo live test passed on host7; two-player play (host3 hosting the real world, host7 joining, with backpack + recycle) ran for hours on 2026-11-30 with no problems (owner: "is good weve been playing for hours withboth mods"; host log: 0 errors). Outcome item: Docket `dk-9b2799c6`.

## Backups (tonight's rollout)

- host3: `~\Grounded-mods-backup\20261130-211035-rollout\` (SavedGames = full copy incl. the real world, 74 files hash-verified; Paks = old QoL/QoL_BP/Crosshair trios). Restore with the game closed.
- host7: `mods\GroundedQoL\.tmp\backpack-backups\20261130-211025-rollout\` (Paks + SavedGames 82 files). Older: `backpack-backups\{20261130-194735 originals, -195727, -200204}`.

## Installing on host3

`scripts/install/stage-host3.ps1` (stage, then `-Push`). The ssh stdin push hangs intermittently; tonight's working method was an HTTP pull from host7 with command-only ssh calls (`ssh host3 "powershell -NoProfile -NonInteractive -EncodedCommand <b64>" < /dev/null`). The owner launches Grounded on host3; there is no proven safe remote launch.

## Updating the kids' PCs

`scripts/install/sync-kids-paks.ps1` (`-DryRun`, `-Pc host6|host5`, `-NoLaunch`; log `.tmp/sync-kids-paks.log`): stages host3's `*_P.*` over ssh, closes Grounded on the target, replaces its `*_P.*` files, verifies hashes, relaunches. Pak-only: it does NOT install the recycle `dwmapi.dll` (copy path tracked in `dk-018fdad4`) and would copy no crosshair now. Tonight host5 was updated from a staged copy of host7's files (hash-verified), including the recycle DLL; host6 was not touched.

## Not installed yet

- host6 (kids): still on the OLD set (old backpack + crosshair, no recycle DLL, no door post); the owner did not name it. Backups on host5: `~\Grounded-mods-backup\20261201-002100\` (old crosshair + old QoL/QoL_BP).
- Door post: live-tested solo on host7 (copy world) and rolled out to host3 and host5 by owner decision 2026-12-01 (the owner waived the validator and the uninstall/reload test for this rollout; the uninstall test stays open as dk-c6e1ef69). Mod repo main 8f40f03. See `docs/plans/door-post.md`.
- Old UE4SS + orax QoL install record: `Grounded\_mods-2026-11-29\` on host7/host3 (superseded).
- UE4SS v4 host test (prepared, not run): `docs/plans/ue4ss-v4-host-test.md`.
