# STRUCTURE - Grounded workspace

<!-- Last layout refresh: 2026-11-30 -->

The root repo holds guides, living docs, research, plans and the install record scripts. The mod itself lives
in `mods/GroundedQoL`, its own public repo (https://github.com/dirtyredz/Grounded-QoL), gitignored here. Tool
binaries and extracted game assets are never tracked.

## Layout

- `./` - numbered guide `07-our-setup.md`, README mod index, STRUCTURE, agent instructions, editor/git configuration and `docket.json`.
- `docs/` - living architecture (the game), decisions, features, gotchas and roadmap. Pak method, testing and toolchain docs are in the mod repo.
- `docs/items/` - Docket work items; change through `dk` only.
- `docs/research/` - feasibility studies: pak-only QoL (`grounded-pak-qol-mod`, `grounded-pak-check`), `mod-loader-feasibility`, `pallet-visual-capacity`, `mirrored-spiral-stair`, `recycle-to-inventory`.
- `docs/plans/` - one plan per piece of work:
  - `groundedqol-pak.md` - the GroundedQoL pak (hauling, storage, radius, coziness).
  - `backpack-50.md` - backpack 40 to 50 slots, pak-only.
  - `backpack-50-ue4ss.md` - SUPERSEDED (owner 2026-11-30); kept for the MaxSize finding.
  - `ue4ss-v4-host-test.md` - the UE4SS v4 host-safety experiment (passed 2026-11-30).
  - `recycle-to-inventory-ue4ss.md` - SUPERSEDED by the C++ plan (owner 2026-11-30).
  - `recycle-to-inventory-cpp.md` - recycle-to-inventory as a standalone C++ MinHook DLL.
- `scripts/install/` - copies of the install record scripts kept in the game folder (`Grounded_mods-2026-11-29`): `uninstall-grounded-mods.ps1`, UE4SS late injection (`inject-ue4ss.ps1`/`.cmd`), the auto-inject watcher (`auto-inject-ue4ss.ps1`, `auto-inject-ue4ss-hidden.vbs`) and its installer (`install-auto-inject.ps1`), and `manifest.txt`. `disable-crosshair-when-closed.ps1` (moves the host3-only crosshair pak off host7 once the game exits), `switch-to-pak.ps1` switches a PC from the Nexus mods to the GroundedQoL paks (default pak folder `mods/GroundedQoL/dist`) and deliberately copies the paks itself, overlapping the mod repo's generic `install-paks.ps1`. `stage-host3.ps1` stages the final pak set for host3 (`-Push` installs over ssh when online); `sync-kids-paks.ps1` mirrors host3 to the kids' PCs. They resolve paths relative to their own folder.
- `scripts/backup/` - game backups on the Synology NAS (`\\host2\home\Backups\Steam Game Backups\Grounded`): `backup-to-nas.ps1`, `restore-from-nas.ps1`, `move-backups-to-nas.ps1` (copy, verify size+SHA256, then delete local); `lib/` holds the NAS helpers and the owner-run plumbing. See GOTCHAS.
- `scripts/ue4ss/` - UE4SS experiment tooling, see its README: `install-test.ps1` / `uninstall-test.ps1` (v4.0.0 host-safety test, manifest-driven removal), `install-cpp-toolchain.ps1` (winget C++ toolchain), and the completed-experiment tooling `deploy-probe-mod.ps1`, `probe-mod/`, `dump-mod/` (log-only Lua probes). The Lua recycle mods were removed (see GOTCHAS).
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
    dk-8355303a.md
    dk-98575649.md
    dk-b99b67ab.md
  plans/
    backpack-50-ue4ss.md
    backpack-50.md
    groundedqol-pak.md
    recycle-to-inventory-cpp.md
    recycle-to-inventory-ue4ss.md
    ue4ss-v4-host-test.md
  research/
    grounded-pak-check.md
    grounded-pak-qol-mod.md
    mirrored-spiral-stair.md
    mod-loader-feasibility.md
    pallet-visual-capacity.md
    recycle-to-inventory.md
scripts/
  backup/
    backup-to-nas.ps1
    lib/
      nas.ps1
      owner-run.ps1
    move-backups-to-nas.ps1
    restore-from-nas.ps1
  install/
    auto-inject-ue4ss-hidden.vbs
    auto-inject-ue4ss.ps1
    inject-ue4ss.cmd
    inject-ue4ss.ps1
    install-auto-inject.ps1
    manifest.txt
    disable-crosshair-when-closed.ps1
    stage-host3.ps1
    switch-to-pak.ps1
    sync-kids-paks.ps1
    uninstall-grounded-mods.ps1
  ue4ss/
    README.md
    deploy-probe-mod.ps1
    dump-mod/
      Scripts/
        main.lua
      enabled.txt
    install-cpp-toolchain.ps1
    install-test.ps1
    probe-mod/
      Scripts/
        main.lua
      enabled.txt
    uninstall-test.ps1
tools/
  research/
    exegrep.js
    find.js
    names.js
    propflags.js
```
<!-- layout-tree end -->
