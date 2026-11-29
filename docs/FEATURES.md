# FEATURES

Capability inventory, 2026-11-29.

| Capability | Status / evidence | Where |
|---|---|---|
| Pak toolchain research (extract, JSON dump, patch, repack) | Proven offline 2026-11-29 on scratch copies | `docs/research/grounded-pak-check.md` |
| Install record + uninstall for the current mod set | Installed on both PCs 2026-11-29 | `07-our-setup.md`, `scripts/install/` |
| UE4SS late injection for the host | Manual inject used on the host PC; auto-inject watcher written, not installed there | `scripts/install/` |
| Switch a PC from the Nexus mods to the GroundedQoL paks (reversible) | `scripts/install/switch-to-pak.ps1`, default pak folder `mods/GroundedQoL/dist` | `scripts/install/` |
| GroundedQoL paks (hauling 20, storage 40/200, radii 20000, coziness 4000, 4x stacks) | Own public repo, see `mods/GroundedQoL/docs/FEATURES.md` | `mods/GroundedQoL/` |
