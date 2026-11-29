# DECISIONS

Choices worth not re-litigating, newest first.

## 2026-11-29 - Final pak set: storage via to-zen, BP via transplant

**Decision:** Ship two paks. `zzGroundedQoL_P` = the 4 storage BPs + GlobalBuildingData built with retoc to-zen
(no LD, no RF_Public, no arc rewrite). `zzGroundedQoL_BP_P` = the stock BP_SurvivalPlayerCharacter zen chunk with hauling 20,
StorageRadius 20000 and TypeRestrictedStorageRadius 20000 patched in place (`tools/pak/transplant-bp.js`, numbers in `tools/pak/qol-values.json`).
**Why:** to-zen corrupts that BP's import map (152 bogus imports); arc fixing only cured the load hang. The stock chunk with
same-size edits keeps its bundles, imports and arcs byte for byte. Owner verified the set in multiplayer (inventory, crafting,
build click, hauling 20, radius, pallets 200, small 40, coziness). **Rejected:** fixing arcs after to-zen (still broken
imports); keeping the LD files (damaged, unused at runtime).

## 2026-11-29 - Own pak-only QoL mod instead of orax QoL (UE4SS)

**Decision:** Build one pak, `zzGroundedQoL_P`, setting hauling 20, storage 40/40/200/200,
StorageRadius 20000 and CozinessRange 4000 as cooked-asset defaults. Defer the pallet item-count
display (needs new Blueprint/UI logic).
**Why:** UE4SS auto-loaded on the multiplayer host crashes Grounded; late injection works but is
fragile. The feasibility check found every value is a plain serialized default, editable without a
usmap. **Rejected:** stale community paks (Nexus 72/77/168, Hauling Master) - built for older
assets, with bug reports; keeping UE4SS on the host.

## 2026-11-29 - Workspace layout mirrors Farm Together 2

**Decision:** Root repo = docs, tooling, install scripts; each mod its own repo under `mods/`
(gitignored); `dist/` ignored. Tool binaries and extracted assets are never committed; they are
fetched per `docs/TOOLS.md`.
**Why:** same shape as the other game-mod workspaces; game data and third-party binaries do not
belong in git.
