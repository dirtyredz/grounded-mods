# Grounded Modding Notes

Working notes, tooling and the mod index for the owner's own Grounded mods (Steam app 962130,
UE 4.27, IoStore paks). Goal: replace the orax QoL UE4SS mod, which crashes the multiplayer host,
with a pak-only mod that sets the same values.

**Snapshot date:** 2026-11-29. GroundedQoL built and verified in multiplayer; its source lives in `mods/GroundedQoL` (own public repo).

## Contents

| File | What's in it |
|---|---|
| [07-our-setup.md](07-our-setup.md) | **Start here** - what is installed on host7 and host3, the host workaround |
| [docs/research/grounded-pak-qol-mod.md](docs/research/grounded-pak-qol-mod.md) | Research: can a pak replace orax QoL? |
| [docs/research/grounded-pak-check.md](docs/research/grounded-pak-check.md) | Feasibility check: exact assets, properties, toolchain proof |

Orientation: [STRUCTURE.md](STRUCTURE.md), [docs/](docs/), `dk list`.

## Mod index

| Mod | Version | What it does | Repo |
|---|---|---|---|
| GroundedQoL | unreleased | Hauling 20, storage 40/200, radii 20000, coziness 4000, 4x stacks, as two paks (`zzGroundedQoL_P`, `zzGroundedQoL_BP_P`) | https://github.com/dirtyredz/Grounded-QoL (`mods/GroundedQoL`, not pushed yet) |

## Tools

- `tools/research/` - small Node helpers for reading UAssetGUI JSON and the game exe (see STRUCTURE.md).
- `scripts/install/` - copies of the 2026-11-29 install record scripts (uninstall, UE4SS late injection, auto-inject watcher).
