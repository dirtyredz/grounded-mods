# DECISIONS

Choices worth not re-litigating, newest first. Pak-method decisions (to-zen versus transplant, stack sizes) live
in the mod repo: `mods/GroundedQoL/docs/DECISIONS.md`.

## 2026-11-29 - The mod is its own public repo; this repo keeps research and plans

**Decision:** `mods/GroundedQoL` is a separate public repo (dirtyredz/Grounded-QoL), gitignored here. The root
keeps the install record and UE4SS scripts, `07-our-setup.md`, research and plans.
**Why:** the mod source, build and mod docs are shareable; the install record and host workaround are specific
to our PCs. Same two-layer shape as Farm Together 2.

## 2026-11-29 - Own pak-only QoL mod instead of orax QoL (UE4SS)

**Decision:** Build pak-only mods; defer the pallet item-count display (needs new Blueprint/UI logic).
**Why:** UE4SS auto-loaded on the multiplayer host crashes Grounded; late injection works but is
fragile. The feasibility check found every value is a plain serialized default, editable without a
usmap. **Rejected:** stale community paks (Nexus 72/77/168, Hauling Master) - built for older
assets, with bug reports; keeping UE4SS on the host.

## 2026-11-29 - Workspace layout mirrors Farm Together 2

**Decision:** Root repo = docs, research, install scripts; each mod its own repo under `mods/`
(gitignored); `dist/` ignored. Tool binaries and extracted assets are never committed.
**Why:** same shape as the other game-mod workspaces; game data and third-party binaries do not
belong in git.

## 2026-11-29 - Codex sign-off waived for the first push review

**Decision:** The owner waived the Codex (Sol) sign-off for this one review (first push of the root repo and
the new public mod repo). The lenses and the review-signoff run on Claude instead. Applies to this review only.
**Why:** Codex launches were refused with `WORK_EXECUTION_CAPACITY` on every attempt; the owner chose to run
the review on Claude rather than wait.

## 2026-11-30 - Recycle-to-inventory goes C++

**Decision:** Recycle-to-inventory is built in C++ (owner, 2026-11-30, after Lua v1/v1.2 failed). The UE4SS C++
template is unbuildable (its private UEPseudo dependency needs an Epic-linked GitHub account), so the direction
is a standalone MinHook DLL with no UE4SS SDK.
**Why:** see GOTCHAS "Lua recycle attempt" and `docs/plans/recycle-to-inventory-cpp.md`.
