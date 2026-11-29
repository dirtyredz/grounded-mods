# DECISIONS

Choices worth not re-litigating, newest first.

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
