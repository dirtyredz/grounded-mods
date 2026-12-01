# STRUCTURE - Grounded workspace

<!-- Last layout refresh: 2026-11-29 -->

The root repo holds guides, living docs, research, plans and the install record scripts. The mod itself lives
in `mods/GroundedQoL`, its own public repo (https://github.com/dirtyredz/Grounded-QoL), gitignored here. Tool
binaries and extracted game assets are never tracked.

## Layout

- `./` - numbered guide `07-our-setup.md`, README mod index, STRUCTURE, agent instructions, editor/git configuration and `docket.json`.
- `docs/` - living architecture (the game), decisions, features, gotchas and roadmap. Pak method, testing and toolchain docs are in the mod repo.
- `docs/items/` - Docket work items; change through `dk` only.
- `docs/research/` - the pak-only QoL research, the asset feasibility check and follow-up findings (2026-11-29).
- `docs/plans/` - the GroundedQoL plan.
- `scripts/install/` - copies of the install record scripts kept in the game folder (`Grounded\_mods-2026-11-29\`): uninstall, UE4SS late injection (`inject-ue4ss`), the auto-inject watcher and its installer, and the install manifest. `switch-to-pak.ps1` switches a PC from the Nexus mods to the GroundedQoL paks (default pak folder `mods/GroundedQoL/dist`). They resolve paths relative to their own folder. `switch-to-pak.ps1` `stage-host3.ps1` stages the final pak set for host3 (`-Push` installs it over ssh when it is online); `sync-kids-paks.ps1` mirrors host3 to the kids' PCs. `switch-to-pak.ps1` deliberately copies the paks itself (owner PC switch) and overlaps `mods/GroundedQoL/scripts/install/install-paks.ps1`, the generic installer.
- `scripts/ue4ss/` - `install-test.ps1` / `uninstall-test.ps1`: the UE4SS v4.0.0 host-safety experiment (install with no mods, manifest-driven exact removal). See its README.
- `tools/research/` - Node one-offs used by the feasibility research: `names.js` (package summary + name map), `find.js` (search UAssetGUI JSON), `propflags.js` / `exegrep.js` (read property flags / strings from the game exe).
- `mods/GroundedQoL/` - ignored here; own repo: build, install and test scripts, patch tooling, mod docs.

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
  items/
    dk-98575649.md
    dk-b99b67ab.md
  plans/
    groundedqol-pak.md
  research/
    grounded-pak-check.md
    grounded-pak-qol-mod.md
    pallet-visual-capacity.md
    recycle-to-inventory.md
scripts/
  install/
    auto-inject-ue4ss-hidden.vbs
    auto-inject-ue4ss.ps1
    inject-ue4ss.cmd
    inject-ue4ss.ps1
    install-auto-inject.ps1
    manifest.txt
    switch-to-pak.ps1
    uninstall-grounded-mods.ps1
tools/
  research/
    exegrep.js
    find.js
    names.js
    propflags.js
```
<!-- layout-tree end -->
