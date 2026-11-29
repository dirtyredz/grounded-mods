# FEATURES

Capability inventory, 2026-11-29.

| Capability | Status / evidence | Where |
|---|---|---|
| Pak toolchain (extract, JSON dump, patch, repack) | Proven offline 2026-11-29 on scratch copies; read-back confirmed edits | `docs/ARCHITECTURE.md`, `docs/research/grounded-pak-check.md` |
| Asset/property map for the four QoL values | Done (paths, exports, properties, flags) | `docs/GOTCHAS.md`, research check |
| Install record + uninstall for the current mod set | Installed on both PCs 2026-11-29 | `07-our-setup.md`, `scripts/install/` |
| UE4SS late injection for the host | Manual inject used on host3; auto-inject watcher written, not installed there | `scripts/install/` |
| GroundedQoL paks (`zzGroundedQoL_P` + `zzGroundedQoL_BP_P`) | `_P`: 4 storage BPs (40/40/200/200) + coziness 4000 via to-zen; `_BP_P`: hauling 20, StorageRadius 20000 and pallet build radius (TypeRestrictedStorageRadius) 20000 by stock-chunk transplant; pallet radius in-game test pending (no LD). Owner-verified in multiplayer 2026-11-29. Built by `scripts/pak/build-groundedqol.ps1`; steps in `docs/TESTING.md` | `scripts/pak/`, `tools/pak/patch-qol.js`, `tools/pak/transplant-bp.js` |
| 4x item stack size | `zzGroundedQoL_P` also patches `Blueprints/Global/GlobalItemData` `StackSizes` x4 (Single=1 left alone); built via to-zen, import map clean (no bogus hashes); offline read-back passes, in-game test pending. Multiplier: `stackMultiplier` in `tools/pak/qol-values.json` | `tools/pak/patch-qol.js` |
