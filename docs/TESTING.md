# TESTING - zzGroundedQoL_P + zzGroundedQoL_BP_P

Owner steps for the host (host3) + client (host7) test. The build script already proved all 13
patch rows read back from the built pak (`scripts/pak/build-groundedqol.ps1`); this checks they work in game.

## Prerequisites (both PCs)

1. Build: `powershell -File scripts\pak\build-groundedqol.ps1` (ends OK). Paks: `dist\zzGroundedQoL_P.*` and `dist\zzGroundedQoL_BP_P.*` (both sets, every player)
   (built from Steam build 18247588; rebuild after any game patch).
2. **UE4SS off on both**, or orax masks the result: rename `Maine\Binaries\Win64\dwmapi.dll` to `dwmapi.dll.off`
   (host3 already runs `dwmapi.dll.disabled`; do not inject late and do not run the auto-inject watcher).
3. **orax off**: with UE4SS off none of its features run. Do not turn on any other orax feature; this pak replaces
   only orax's QoL values. Achievement Enabler and AutoPickUp stay installed (paks, no UE4SS needed).
4. Copy the three `zzGroundedQoL_P.*` files into `Maine\Content\Paks\` on **both** PCs (every player needs the same pak).
   host3: `scp` them over or copy by hand. Both PCs must be on the same game build.

## Run

host7 hosts nothing; host3 hosts a new test world, host7 joins. Fully quit and relaunch between attempts.

| Value | Check | Pass |
|---|---|---|
| Hauling 5 to 20 | Pick up stacked items (e.g. grass planks/stems) and carry | Carry 20 at once (more with the mutation bonus) |
| Plank storage 24 to 40 | Build a Grass Plank storage and fill it | Accepts 40 |
| Stem storage 21 to 40 | Build a Weed Stem storage and fill it | Accepts 40 |
| Large plank pallet 60 to 200 | Fill a Large Plank Pallet | Accepts 200 |
| Large stem pallet 60 to 200 | Fill a Large Stem Pallet | Accepts 200 |
| StorageRadius 2000 to 20000 | Put materials in a chest far away, craft nearby | Craft from a chest well beyond 2000 units |
| Coziness 2000 to 4000 | Stand about 3000 units from a cozy build | Cozy applies from about 4000 |
| No UE4SS crash (ask 4) | Host, let host7 join, play 10 min | No crash on either PC |

The pallet may still look like it holds the default amount (display only; investigation I1 covers that).
Check hauling on both players: it is edited in two places (BP and LiteData) and which one wins is untested.

## Restore

Delete the three `zzGroundedQoL_P.*` files from `Maine\Content\Paks\`; put `dwmapi.dll` back
(rename `.off`/`.disabled`) to return to the orax setup. Full uninstall of the old mods: `uninstall-grounded-mods.ps1`
(see `07-our-setup.md`).

## Solo smoke (host7, automated)

`powershell -File scripts\test\solo-test.ps1 [-DryRun] [-MaxMinutes 4]` installs the pak with UE4SS off, launches Grounded,
checks the game holds the pak open (shipping Grounded writes no Maine.log, so a locked `.ucas` is the mount signal) and that nothing crashes, closes the game and restores. It does not check values.

## Multiplayer test sequence used 2026-11-29 (host host3, client host7)

Both PCs on the same build with both paks installed (`scripts/install/switch-to-pak.ps1`), UE4SS off. Launch Grounded
through the interactive scheduled task, not over ssh (session 0 GPU-crashes). Host a new world, join from host7, then on the client:

1. Open the inventory (it must open and show items).
2. Open the crafting window (must list recipes).
3. Click a build that needs items from nearby chests (no crash).
4. Hauling: carry 20 at once.
5. Pallets hold 200, small storage 40.
6. Storage radius: craft from a chest far beyond 2000 units.
7. Coziness applies from about 4000 units.
