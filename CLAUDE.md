# CLAUDE.md - working in the Grounded workspace

How to work in this repo. Orientation lives in the doc set; read those, don't duplicate them here.

- **[README.md](README.md)** - quick-start and mod index.
- **[STRUCTURE.md](STRUCTURE.md)** - where things live.
- **[07-our-setup.md](07-our-setup.md)** - what is installed on host7 and host3 right now.
- **[mods/GroundedQoL/](mods/GroundedQoL/)** - the mod itself: its own public repo (https://github.com/dirtyredz/Grounded-QoL), gitignored here. Build, install, patch tooling and the mod docs (architecture, gotchas, testing, toolchain) live there.
- **[docs/ARCHITECTURE.md](docs/ARCHITECTURE.md)** - the game and how its mods load.
- **[docs/DECISIONS.md](docs/DECISIONS.md) / [FEATURES.md](docs/FEATURES.md) /
  [ROADMAP.md](docs/ROADMAP.md) / work items (`dk list`) / [GOTCHAS.md](docs/GOTCHAS.md)**
- **[docs/research/](docs/research/)** - the pak-only QoL research and the asset feasibility check.

Grounded (1): Steam app 962130, Unreal Engine 4.27, IoStore paks (`.pak` stub + `.ucas` + `.utoc`).
Root remote: `origin` https://github.com/dirtyredz/grounded-mods (private).
Game exe `Maine\Binaries\Win64\Maine-Win64-Shipping.exe`; paks in `Maine\Content\Paks\`.

## Conventions

- **Commit identity:** `dirtyredz <7119499+dirtyredz@users.noreply.github.com>`. Never the work email.
- **Two layers of git, like Farm Together 2:** this root repo holds docs, shared tooling and install
  scripts; each mod under `mods/<Name>/` is its own repo (gitignored here).
- **Never commit** tool binaries (retoc, UAssetGUI), extracted or dumped game assets, built paks,
  `dist/` or save backups. `.gitignore` enforces it; keep it that way.
- **Pak names:** our overrides load last, so prefix `zz` (e.g. `zzGroundedQoL_P`). The `_P` suffix
  marks a patch container.
- **Test pak changes with UE4SS disabled** (see GOTCHAS) or orax masks the result.
- **host3** (the owner's wife's laptop, the multiplayer host) is reached with `ssh host3`.
  Change it only for an install the owner asked for, and leave it the way 07-our-setup.md says.

## Structure-review gate

The root repo is gated (pre-push hook). Edit freely; the review fires once at push on the
accumulated change.
