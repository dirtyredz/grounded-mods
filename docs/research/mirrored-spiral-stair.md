# Mirrored spiral staircase - feasibility study

Status: research only (read-only diagnosis, 2026-11-29, Steam build 18247588, UE 4.27 IoStore).
Nothing was built, installed or launched. Scratch extraction: `.tmp/stair-study/` (gitignored), helper
scripts in `.tmp/stair-study-tools/`.

## Headline

**The game already has a mirrored spiral staircase.** It is not a separate build-menu entry: it is the
*flipped* variant of the vanilla Spiral Staircase, reached by the build-mode **flip** action while placing
the piece. host5 added it in update 0.10 (Shroom and Doom): "A few buildings can now be flipped
horizontally or vertically while placing them. This includes Spiral Stairs, Acorn Stair Railings, and
Triangular Walls." The cooked assets confirm a fully authored mirror (own mirrored mesh, blocker, grid
cells and snaps), wired into the building row's `ActorFlipped` slot.

So the owner ask is very likely met with **zero mod work**: place the Spiral Staircase and press the flip
action shown in the placement HUD. A pak is only needed if the owner wants the mirror as a **separate
build-menu entry** (see "Fallback" below), and even then no new BP or mesh is needed.

## 1. How the spiral stair is defined (evidence)

Listing: `retoc list --path --size pakchunk0-WindowsNoEditor.utoc` (60,127 chunks), grep `spiral`.

| Role | Original | Mirrored (already shipped) |
|---|---|---|
| Building BP | `/Game/Blueprints/Items/Buildings/BaseBuilding/BP_Stairs_Spiral_A` (14,738 B) | `.../BP_Stairs_Spiral_A_flip` (7,042 B), **child class of `BP_Stairs_Spiral_A_C`** |
| Mesh | `/Game/Art/Items/Buildings/TS_EXT/EXT_Stairs/SM_Stairs_Spiral_A` (1,680,224 B) | `SM_Stairs_Spiral_A_Inverted` (1,654,891 B) - a real authored mirror, not negative scale |
| Combined/LOD mesh | `SM_Stairs_Spiral_A_Combined` | `SM_Stairs_Spiral_A_Combined_Inverted` |
| Placement blocker | `SM_Stairs_Spiral_A_Blocker` | `SM_Stairs_Spiral_A_Blocker_Inverted` |
| Grid shape (cells, snaps) | `.../BaseBuilding/SHAPE_Stairs_Spiral` | `SHAPE_Stairs_Spiral_Flip` |
| Support | `SUPPORTFROM_Stairs_Spiral` | `SUPPORTFROM_Stairs_Spiral_Flip` |
| LiteData | `/Game/LiteData/.../LD_Stairs_Spiral_A` | `LD_Stairs_Spiral_A_flip` (`Stats.Buildings.Stairs`, `MaxHealth`) |
| Icon | `ICO_TS_EXT_Stairs_Spiral_A` | (shares the same icon) |

`BP_Stairs_Spiral_A_flip` exports (UAssetGUI tojson): `Default__...` sets `Shape = SHAPE_Stairs_Spiral_Flip`,
`LiteData = LD_Stairs_Spiral_A_flip`; component overrides `Building_GEN_VARIABLE.StaticMesh =
SM_Stairs_Spiral_A_Inverted` and `PlacementBlocker_GEN_VARIABLE.StaticMesh = SM_Stairs_Spiral_A_Blocker_Inverted`.
Everything else is inherited from the original.

`SHAPE_Stairs_Spiral` vs `_Flip`: identical structure (1,412 leaf fields each; `OverrideSupportedBy`,
`SoftCells` 4, `OverrideSnaps` 4, `OverrideCells` 9, `OverrideCellsAdvanced` 10, `BlockCellsAdvanced` 6);
the 34 differing values are all cell `Y` coordinates mirrored (`y -> -1 - y`, e.g. `0 -> -1`, `1 -> -2`,
`-2 -> 1`). Snap and support data are therefore already mirrored correctly by the developers.

Building row - `/Game/Blueprints/Items/Table_AllBuildings` (CompositeDataTable over `Table_Buildings_Misc`,
`_FortBuilding`, `_Decor`, `_Trophies`, `_UGC`, `_HolidayMisc`, `_IBM`, `Table_BlackShamrock_Buildings_Misc`;
537 rows, row struct `BaseBuildingData`), row **`StairsSpiralAcorn`**:
- `PlacementData.Actor = BP_Stairs_Spiral_A_C`
- **`PlacementData.ActorFlipped = BP_Stairs_Spiral_A_flip_C`**
- `SlotType = Cell`, `bPermitZoopZ = true`, `TerrainConform = AlwaysLevel`, `MaxSlope 20`, `Heat 2`,
  `CozinessContribution 5`, name/description from string table 22 (IDs 211 / 451).
- 36 building rows set `ActorFlipped` (triangle walls, corner stairs, roof corners, chimneys, the spiral...).

Recipe - `/Game/Blueprints/Items/Table_BuildingRecipes` (CompositeDataTable; the spiral row lives in parent
`BuildingRecipesTables/Table_BuildingRecipes_FortBuilding`, 183 rows), row `StairsSpiralAcorn`:
`Building -> Table_AllBuildings.StairsSpiralAcorn`, `CategoryTag = Recipe.Building.StructureComplex.Stairs`,
`Visibility = RecipeRequired` (unlocked like any building recipe), cost `FiberWoven x 6`,
`MetaBuilding = None` (not in `Table_MetaBuildings` / `_Variants`). There is **one** spiral recipe; the
flip has no recipe of its own (it uses the original's).

Flip mechanism in code and UI:
- `Maine-Win64-Shipping.exe` strings: `FlipPlacementModifier`, `GetCurrentPlacementHasFlipMode`,
  `GetFlipPlacementMode`, `ServerSetFlipPlacementMode` (a server RPC), `OnFlipPlacementModeChangedDelegate`,
  `BuildingActorFlipped`, `EBuildingPlacementFlags::StartFlipped/StartUnflipped`, `IsFlippedVariant`.
- `/Game/UI/HUD/UI_BuildingPlacement`: a `UI_BuildingControl_C` widget named `BuildingFlip` with
  `ActionName = FlipPlacementModifier`, shown when `GetCurrentPlacementHasFlipMode` is true. So the HUD
  displays the flip key prompt while placing a flippable piece.
- Default key not established offline (the input ini sits in the compressed legacy `.pak`; the user
  `Input.ini` is empty, i.e. defaults). Grounded 2 binds "Flip building" to G / LB; Grounded 1 is unknown -
  read it off the HUD prompt or Settings > Controls.

## 2. Can a pak add a new building?

Not needed for the ask, but answered for the fallback:
- The build menu is data-driven: a recipe row (`Table_BuildingRecipes_*`) pointing at a building row
  (`Table_Buildings_*` via `Table_AllBuildings`). Adding an entry means a **whole-asset override** of a
  parent table (e.g. `Table_Buildings_FortBuilding` 575 KB and `Table_BuildingRecipes_FortBuilding` 218 KB),
  possibly also the cooked composites (`Table_AllBuildings` 1.67 MB, `Table_BuildingRecipes` 586 KB) - the
  cooked composites carry flattened rows (457 / 537), and whether UE 4.27 rebuilds them from the parents
  at load is **unverified**.
- **No conflict with `zzGroundedQoL_P`**: that pak overrides `Blueprints/Global/GlobalBuildingData` and
  `GlobalItemData` (single-object globals, coziness radius / stack sizes), which are different assets from
  these tables. It would add a second whole-asset-override set that must be rebuilt after each game patch.
- Unverified: whether these DataTables survive `retoc to-zen` (GOTCHAS: only GlobalBuildingData,
  GlobalItemData and the storage BPs are known good; BPs are known bad - which is a strong reason not to
  duplicate a BP).
- Other Grounded content mods: not researched further (web search found nothing specific); the existing
  research notes data-table and BP overrides by pak, and script mods through UE4SS (excluded).

## 3. Mirroring approach

Moot: host5 already authored a true mirrored mesh (`SM_Stairs_Spiral_A_Inverted`), mirrored blocker
and mirrored grid shape. Negative-scale tricks (winding/backface, collision, cell/snap validation all
suspect in UE4) are unnecessary. Snap sockets: mirrored in `SHAPE_Stairs_Spiral_Flip` (see above); the
inverted mesh carries its own `StaticMeshSocket_0`.

## 4. Multiplayer

Vanilla flip: the placed actor is the vanilla class `BP_Stairs_Spiral_A_flip_C`, which every client has,
and the flip state goes through the native `ServerSetFlipPlacementMode` RPC. No mod, so no mismatch.
Fallback pak (new menu row only, same vanilla actor class): host-placed pieces replicate fine to a client
without the pak (class exists everywhere); a client without the pak just lacks the menu entry. A client
*with* the pak building on a host *without* it would send a recipe/building row the host does not have -
expected outcome: placement refused (unverified). All players should install the same paks anyway
(existing GOTCHA).

## 5. Save safety

Vanilla flip: nothing to remove; flipped stairs are ordinary vanilla pieces. Fallback pak: placed pieces
are still the vanilla `BP_Stairs_Spiral_A_flip_C` class, so removing the pak should leave them in place;
only the unlocked-recipe entry for the added row would be orphaned (likely ignored; unverified). A mod that
introduced a *new* BP class would be the risky case (pieces dropped or load errors on removal) - avoided here.

## 6. Verdict

**Yes - already in the game, no mod required** (high confidence: official 0.10 patch note + cooked
`ActorFlipped` wiring + authored mirrored assets). Size: none (an owner check). If the owner wants a separate
menu entry: **partial / light-to-large** - two to four whole-table overrides adding one building row
(`Actor = BP_Stairs_Spiral_A_flip_C`, `ActorFlipped = BP_Stairs_Spiral_A_C`) and one recipe row; no new BP
or mesh; main risks are composite-table rebuild behaviour, to-zen safety of large tables, per-patch rebuilds
and recipe-unlock persistence. Unless proven otherwise, it buys only a menu shortcut over a key press.

### Owner test (solo, host7, 2 minutes, no mod change)

1. Load a world where the Spiral Staircase recipe is known.
2. Open the build menu, pick Spiral Staircase, and look at the placement HUD for a "Flip" prompt.
3. Press it: the ghost should turn the other way (mirrored steps). Place it; confirm you can walk up it
   and that it snaps to a floor/foundation grid like the original.
4. If there is no prompt, check Settings > Controls (building section) for a Flip binding and report back.
   An already-placed stair cannot be flipped in place; demolish and re-place (or use the replace action).

## Sources
- Shroom and Doom (0.10) notes, "Building Flipping": https://devtrackers.gg/grounded/p/fa1c33df-shroom-and-doom-update-out-now
- Developer letter, May 2021 (spiral stairs flip preview): https://grounded.host5.net/news/grounded/letter-from-the-developers
- Grounded 2 keybinds (Flip building = G / LB; Grounded 2, not verified for Grounded 1): https://www.shacknews.com/article/145401/fortnite-john-wick-sprite
