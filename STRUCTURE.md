# STRUCTURE - Grounded workspace

<!-- Last layout refresh: 2026-11-29 -->

The root repo holds guides, living docs, pak tooling and install scripts. Mod sources live in
separate, gitignored repositories under `mods/` (none yet). Tool binaries and extracted game
assets are never tracked.

## Layout

- `./` - numbered guide `07-our-setup.md`, README mod index, STRUCTURE, agent instructions, editor/git configuration and `docket.json`.
- `docs/` - living architecture, decisions, features, gotchas, roadmap and `TOOLS.md` (toolchain fetch/verify).
- `docs/items/` - Docket work items; change through `dk` only.
- `docs/research/` - the pak-only QoL research report and the asset feasibility check (2026-11-29).
- `scripts/install/` - copies of the install record scripts kept in the game folder (`Grounded\_mods-2026-11-29\`): uninstall, UE4SS late injection (`inject-ue4ss`), the auto-inject watcher and its installer, and the install manifest. They resolve paths relative to their own folder, so they run from the game's record folder, not from here.
- `scripts/pak/` - `build-groundedqol.ps1`: re-runnable build of `zzGroundedQoL_P` (extract, patch, repack, read-back) and `zzGroundedQoL_BP_P` (BP transplant) into ignored `dist/`.
- `scripts/test/` - `solo-test.ps1`: solo launch test of the pak with UE4SS off, restores afterwards. Steps for the host+client test: `docs/TESTING.md`.
- `scripts/lib/` - `owner-run.ps1`: shared logging/OK-FAILED plumbing (template copy).
- `tools/pak/` - `patch-qol.js` (the declarative patch table, patcher and verifier used by the build script), `transplant-bp.js` + `qol-values.json` (BP chunk patched in place; the hauling/radius numbers) and Node one-off helpers used by the feasibility check: `names.js` (package summary + name map), `find.js` (search UAssetGUI JSON), `propflags.js` / `exegrep.js` (read property flags / strings from the game exe), `edit-trial.js` (the trial JSON edit).

Ignored local data: `mods/`, `dist/`, `tools/bin/`, `.tmp/`, `.docket/`, extracted assets.

<!-- layout-tree begin -->
```text
.editorconfig
.gitignore
07-our-setup.md
AGENTS.md
CLAUDE.md
README.md
STRUCTURE.md
docket.json
docs/
  ARCHITECTURE.md
  DECISIONS.md
  FEATURES.md
  GOTCHAS.md
  ROADMAP.md
  TESTING.md
  TOOLS.md
  items/
    dk-86572c88.md
    dk-98575649.md
  research/
    grounded-pak-check.md
    grounded-pak-qol-mod.md
scripts/
  lib/
    owner-run.ps1
  pak/
    build-groundedqol.ps1
  test/
    solo-test.ps1
  install/
    auto-inject-ue4ss-hidden.vbs
    auto-inject-ue4ss.ps1
    inject-ue4ss.cmd
    inject-ue4ss.ps1
    install-auto-inject.ps1
    manifest.txt
    uninstall-grounded-mods.ps1
tools/
  pak/
    patch-qol.js
    qol-values.json
    transplant-bp.js
    edit-trial.js
    exegrep.js
    find.js
    names.js
    propflags.js
```
<!-- layout-tree end -->
