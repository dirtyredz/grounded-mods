# FEATURES

Capability inventory, 2026-11-29.

| Capability | Status / evidence | Where |
|---|---|---|
| Pak toolchain research (extract, JSON dump, patch, repack) | Proven offline 2026-11-29 on scratch copies | `docs/research/grounded-pak-check.md` |
| Install record + uninstall for the current mod set | Installed on both PCs 2026-11-29 | `07-our-setup.md`, `scripts/install/` |
| UE4SS late injection for the host | Manual inject used on the host PC; auto-inject watcher written, not installed there | `scripts/install/` |
| Switch a PC from the Nexus mods to the GroundedQoL paks (reversible) | `scripts/install/switch-to-pak.ps1`, default pak folder `mods/GroundedQoL/dist` | `scripts/install/` |
| 50-slot backpack (5 rows) in the GroundedQoL paks | Installed on host7, owner-verified solo 2026-11-30; host3/host6/host5 pending; staging script ready | `scripts/install/stage-host3.ps1`, `07-our-setup.md` |
| GroundedQoL paks (hauling 20, storage 40/200, radii 20000, coziness 4000, 4x stacks) | Own public repo, see `mods/GroundedQoL/docs/FEATURES.md` | `mods/GroundedQoL/` |
| Auto-craft B1: stations source from one chest near the machine (`route: stationRadius`) | Code on branch autocraft-radius-b1 3de8b19, fast gate pass 2026-12-02 (229 checks); live 2026-12-02: owner PASS (5 batches from a chest 181 cm away, all ropes finished after a ~20 min walk away), validator compare pending. S1 native call + 54 m far production proven live 2026-12-01 | `docs/plans/auto-craft-machine-radius.md`, `mods/RecycleToInventory/README.md` |
