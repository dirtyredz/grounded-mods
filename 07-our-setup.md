# 07 - Our setup (verified 2026-11-29, 9:40 PM CT)

What is installed right now on all four PCs. Update this file whenever an install changes.
The reference set is **host3's** `Maine\Content\Paks` (owner: "should match whats on host3 now").

## Machines

| PC | Role | Reach | Mod set |
|---|---|---|---|
| host3 (wife's laptop) | multiplayer **host**, reference | `ssh host3` | all 5 pak mods |
| host7 (this PC) | multiplayer client | local | 4 of 5 (no Crosshair) |
| host6 (kids) | client | `<kids-pc-user>@localhost`, key in kids-pcs | all 5 pak mods |
| host5 (kids) | client | `<kids-pc-user>@localhost`, key in kids-pcs | all 5 pak mods |

All: Steam, Grounded, game at `C:\Program Files (x86)\Steam\steamapps\common\Grounded`.
**No UE4SS or any loader on any PC**: `Maine\Binaries\Win64` holds only stock files. Never install UE4SS
on the kids' PCs. The old UE4SS + orax QoL install (record folder `Grounded\_mods-2026-11-29\` on
host7/host3, with its uninstall script and manifest) is superseded by the pak mods below.

## Mods installed (pak-only, `Maine\Content\Paks\`, each `.pak` + `.ucas` + `.utoc`)

| Pak | What | host3 | host7 | host6 | host5 |
|---|---|---|---|---|---|
| `AutoPickUp_P` | Nexus 216, 1.0.3 | yes | yes | yes | yes |
| `zAchievementEnabler_P` | Nexus 171 | yes | yes | yes | yes |
| `zzGroundedQoL_P` | our GroundedQoL mod | yes | yes | yes | yes |
| `zzGroundedQoL_BP_P` | our GroundedQoL blueprint half | yes | yes | yes | yes |
| `zzGroundedQoL_Crosshair_P` | our crosshair (cosmetic, per-client) | yes | **no** | yes | yes |

Hash check (first 12 hex of SHA-256 of the `.ucas`): AutoPickUp 98F0CEEABF1C, AchievementEnabler
7D2ADB2E7764, QoL A97F34F016E5, QoL_BP 3A1C94CC3640, Crosshair 803B693320DA. host6 and host5 were
verified byte-identical to host3 after install.

## Updating the kids' PCs

`scripts/install/sync-kids-paks.ps1` (`-DryRun`, `-Pc host6|host5`, `-NoLaunch`; log
`.tmp/sync-kids-paks.log`): stages host3's `*_P.*` over ssh, closes Grounded on the target
(graceful, then force), replaces its `*_P.*` files, verifies hashes, and relaunches Grounded in the kid's
session through a one-shot task. Pak-only; it never touches loader files.

## Notes

- host7 could get the Crosshair pak the same way if the owner wants it; not done.
- Save safety and the UE4SS v4 host test (prepared, not run): `docs/plans/ue4ss-v4-host-test.md`.
