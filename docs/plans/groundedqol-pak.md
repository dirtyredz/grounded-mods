# Plan: zzGroundedQoL_P (dk-98575649)

Mode: prototype. Smallest thing that meets the acceptance.
Game build: Steam 18247588 (Grounded 1.4.7.x), UE 4.27, IoStore. Evidence: [grounded-pak-check.md](../research/grounded-pak-check.md).

## Chosen scope

After the plan-trimmer pass (2026-11-29). No owner ask is cut or narrowed.

- KEEP: build script, 8-value patch table (BP + all 6 LD for hauling), in-script read-back check, solo launch/restore script (small: install, launch, restore; data-safety), I1, `docs/TESTING.md`.
- CUT: automated in-game value checks (owner checks values in the morning; solo test shows pak loads and log is clean).
- DEFER: stale-build warning; the script only records the Steam build id in its log/output name.
- TESTING.md must list that orax's other features stay off (ask 1) and that pak replaces orax's QoL values.

## Owner asks (verbatim)

| # | Ask | Plan row | Pass when |
|---|---|---|---|
| 1 | "I would like to add the mods that allow acheivments and carrying extra and auto pick up mods for both my host7 and host3. maky sure the qol mod that allows carrying extra has everything else turned off" | Achievements and AutoPickUp paks are installed already (07-our-setup.md). Our pak replaces orax QoL values, so orax can be switched off. Install on both PCs is the owner's morning step. | Pak loads on both PCs with orax values off |
| 2 | "i also want storage for the stems and planks to hold more" | Slice 1: 4 storage BPs (40/40/200/200) | Pallet accepts items past 24/21/60 |
| 3 | "Crafting pulls from chests about 10 times farther away" / "Coziness counts from twice as far away" | Slice 2 (coziness 4000), slice 4 (StorageRadius 20000) | Craft from a chest beyond 2000 units; cozy from about 4000 |
| 4 | "but i want the qol mods, is there a fix?" (UE4SS crashes the host) | Whole mod is pak-only, no UE4SS | Host+client test with UE4SS off, no crash (owner, morning) |
| 5 | "what about instead of showing the number the number of planks/stems match the number it can actually hold, right now it only visually shows the pallet holding the default amount?" | Investigation I1 after the core four; report feasibility yes/no with estimate; does not block the pak | Written finding in docs/research/ |
| 6 | (deferred) "is there a mod that shows how many planks and stems are on a stoage pallet when looking at it?" | dk-86572c88, P3, not built | Stays filed |
| 7 | "can we also increase the distance I can build with planks and stems on the pallets?" | `TypeRestrictedStorageRadius` 4000 to 20000 in the BP transplant (`zzGroundedQoL_BP_P`) | Build with planks/stems from pallets far away; status: built, in-game test pending |
| 8 | "lets update our mod to add 4x stack size on items" | `GlobalItemData.StackSizes` x4 in `zzGroundedQoL_P` via to-zen (Default 10 to 40, Ammo 30 to 120, Food 5 to 20, Resource 10 to 40, LargeResource 5 to 20, UpgradeStones 99 to 396; Single stays 1, unstackable gear, same as Nexus mod 72). Multiplier in `tools/pak/qol-values.json`. | Items stack 4x in game (owner test pending); offline read-back + import check pass |

## Goal and acceptance

One pak `zzGroundedQoL_P` (`.pak` stub + `.ucas` + `.utoc`), built by a re-runnable script from the installed game, giving:
hauling 5 to 20, plank/stem storage 24/21 to 40/40, large pallets 60/60 to 200/200, StorageRadius 2000 to 20000, coziness radius 2000 to 4000.
Asset table: [GOTCHAS.md](../GOTCHAS.md).

## Build order (slices, all in one pak)

0. Toolchain: `C:\Tools\grounded\{retoc,UAssetGUI}.exe` (done; scripts take paths as parameters).
1. `scripts/pak/build-groundedqol.ps1` (-DryRun, ends OK/FAILED): retoc `to-legacy` for the 12 assets, UAssetGUI `tojson`, Node patch step (`tools/pak/patch-qol.js`, declarative table of asset, export, property, value), `fromjson`, retoc `to-zen`, output to `dist/` (ignored), records the Steam build id.
2. Storage (4 BPs), coziness (add FloatProperty and name-map entry), hauling (BP plus 6 LD), StorageRadius (BP). All are rows in the patch table, so the slices are one script, built together and tested one by one.
3. Read-back check inside the script (`to-legacy` on the output, then compare patched values). This is the fast gate.
4. Solo test on host7 with UE4SS off (`scripts/test/solo-test.ps1`), then restore.
5. Owner host+client test (steps in `docs/TESTING.md`).
6. I1: pallet-visual investigation (read-only, after the core four).

## Validation

- Metric: each of the 8 values reads back from the built pak, and in game behaves as stated.
- Method: (a) script read-back (offline, deterministic); (b) solo launch on host7 with UE4SS disabled, using a save/visual check (placing and filling a pallet, carrying count); (c) owner host+client test.
- Target: all 8 values read back; solo evidence for storage and hauling if automatable, otherwise exact owner steps.
- Baseline: values on the stock assets (5, 24, 21, 60, 60, 2000, not serialized), measured by the same script's read-back on unpatched legacy output.
- Limit: in-game verification overnight is unattended, so (b) may reduce to "game launches with the pak and no crash, log is clean", with value checks left to the owner. The report will say which.

## Out of scope

Pallet count display (dk-86572c88), TypeRestrictedStorageRadius, the host3 pak install and orax removal (owner), host+client test (owner), orax config changes.

## Investigation I1 (ask 5)

Read-only. Find how a storage building shows stacked items: display slots or transforms in the storage BP (a serialized array of mesh components or slot transforms, which a pak can edit) or runtime code driven by native `Capacity` (which it cannot). Output: yes/no, estimate, in `docs/research/pallet-visual-capacity.md`. Timeboxed to 1 h.

## Risks

- Hauling copy that wins at runtime is unknown (BP vs LD): both are edited.
- Coziness is an added property: file-level proven, in-game untested.
- A game patch makes the override stale: the script records the build id and warns on mismatch.
