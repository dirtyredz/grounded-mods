# Grounded Modding Notes

Working notes, tooling and the mod index for the owner's own Grounded mods (Steam app 962130,
UE 4.27, IoStore paks). Goal: replace the orax QoL UE4SS mod, which crashes the multiplayer host,
with a pak-only mod that sets the same values.

**Snapshot date:** 2026-11-29. No own mod built yet; feasibility proven offline.

## Contents

| File | What's in it |
|---|---|
| [07-our-setup.md](07-our-setup.md) | **Start here** - what is installed on host7 and host3, the host workaround |
| [docs/TOOLS.md](docs/TOOLS.md) | retoc + UAssetGUI: where they live, how to fetch and verify them |
| [docs/research/grounded-pak-qol-mod.md](docs/research/grounded-pak-qol-mod.md) | Research: can a pak replace orax QoL? |
| [docs/research/grounded-pak-check.md](docs/research/grounded-pak-check.md) | Feasibility check: exact assets, properties, toolchain proof |

Orientation: [STRUCTURE.md](STRUCTURE.md), [docs/](docs/), `dk list`.

## Mod index

| Mod | Version | What it does | Repo |
|---|---|---|---|
| GroundedQoL (planned) | - | Hauling 20, storage 40/40/200/200, StorageRadius 20000, CozinessRange 4000, as one `zzGroundedQoL_P` pak | not created yet (`mods/GroundedQoL`) |

## Tools

- `tools/pak/` - small Node helpers for reading/patching UAssetGUI JSON and the game exe (see STRUCTURE.md).
- `scripts/install/` - copies of the 2026-11-29 install record scripts (uninstall, UE4SS late injection, auto-inject watcher).
