# Grounded pak-only QoL mod: feasibility check

_2026-11-29, about 02:25 CT. Read-only to the game. Follows `research/grounded-pak-qol-mod.md`. Steam build 18247588, UE 4.27, IoStore._

## Verdict

**All four values are pak-overridable, and the toolchain is proven offline. No blockers.**

- **No .usmap is needed.** Grounded's cooked assets use **tagged (versioned) property serialization**:
  - The package flags are `0x80000000` (FilterEditorOnly only), with no `PKG_UnversionedProperties` (0x2000).
  - Name maps carry `IntProperty`, `FloatProperty` and the property names.
  - UAssetGUI reads every target asset with no mappings file.
  - The usmap question is moot, and **the game was not launched**. No community Grounded 1 usmap exists; the only one on Nexus is for Grounded 2 (UE5.4).
- **Every value is a plain serialized default** in a cooked Blueprint CDO, a component template or a Global data asset. None is runtime-only.
- **None of the native properties is Transient or Config.** Flags were read from the exe's UE4CodeGen property params. All are `Edit`, so a pak load applies them.

## Per-value table

| # | Value | Asset (`/Game/...`) | Export / property | Current | Override type | Pak-feasible |
|---|---|---|---|---|---|---|
| 1 | Hauling 5 → 20 | `Blueprints/Player/BP_SurvivalPlayerCharacter` | export `HaulingComponent` (class HaulingComponent, outer `Default__BP_SurvivalPlayerCharacter_C`) `.Capacity` (Int) | 5 | BP component-template default, edit an existing value | **Yes** |
| 1b | (mirror) | `LiteData/Blueprints/Player/LD_SurvivalPlayerCharacter` plus `_Female`, `_Female02`, `_Gellarde`, `_Male02`, `_MrBones` | export `HaulingComponent` (HaulingComponentLiteData) `.Capacity` (Int) | 5 in all 6 | LiteData asset default, edit an existing value | **Yes**. Edit all 6, since which copy wins at runtime is untested. |
| 2a | Grass Plank storage 24 → 40 | `Blueprints/Items/Buildings/Storage/BP_PlankStorage` | `Default__BP_PlankStorage_C.Capacity` (Int) | 24 | BP CDO, edit an existing value | **Yes** |
| 2b | Weed Stem storage 21 → 40 | `.../Storage/BP_LogStorage` | `Default__BP_LogStorage_C.Capacity` | 21 | BP CDO | **Yes** |
| 2c | Large Plank Pallet 60 → 200 | `.../Storage/BP_PlankStorage_Tier3` | `Default__BP_PlankStorage_Tier3_C.Capacity` | 60 | BP CDO | **Yes** |
| 2d | Large Stem Pallet 60 → 200 | `.../Storage/BP_LogStorage_Tier3` | `Default__BP_LogStorage_Tier3_C.Capacity` | 60 | BP CDO | **Yes** |
| 3 | StorageRadius 2000 → 20000 | `Blueprints/Player/BP_SurvivalPlayerCharacter` | export `ProximityInventoryComponent` `.StorageRadius` (Float) | 2000 | BP component-template default, edit an existing value | **Yes** |
| 3b | (leave) TypeRestrictedStorageRadius | same export | `.TypeRestrictedStorageRadius` (Float) | 4000 | separate field, leave at 4000 to match the owner's orax config | n/a |
| 4 | CozinessRange 2000 → 4000 | `Blueprints/Global/GlobalBuildingData` | export `GlobalBuildingData` (native class) `.CozinessCheckRadius` (Float) | **not serialized** (native default 2000) | Data-asset default. **Add** a new FloatProperty tag plus the name-map entry. | **Yes** (round-trip proven offline; in-game untested) |

### Notes behind the table

- **The storage LiteData (`LD_PlankStorage` etc.) has no Capacity field.** For storage, only the 4 BPs are needed.
- **The 5 player variant BPs** (`_Female`, `_Female02`, `_Gellarde`, `_Male02`, `_MrBones`) are subclasses of `BP_SurvivalPlayerCharacter_C`. Their `HaulingComponent` and `ProximityInventoryComponent` exports serialize **no** properties, so they inherit the parent template's values. They don't need editing; only their 6 LD files do.
- **The ProximityInventoryComponent has no LiteData**, so the radius lives only in the BP.
- **Native property flags** came from `Maine-Win64-Shipping.exe`, via the FGenericPropertyParams next to each ASCII name:

  | Property | Type | Flags |
  |---|---|---|
  | `CozinessCheckRadius` | float, offset 364 | Edit, BlueprintVisible, BlueprintReadOnly |
  | `StorageRadius` / `TypeRestrictedStorageRadius` | float, offsets 208/212 | Edit |
  | `Capacity` (4 classes) | int | Edit/BlueprintVisible; the LiteData variant is EditConst |

  None of them is Transient, Config or SkipSerialization.
- **orax's `GetAdjustedCapacity` hook** returns `HaulingCapacity + ProcessItem stat`. That is consistent with the native function returning `Capacity + stat`, so a base-value change should keep the mutation bonus. This is still untested in-game.
- **The old paks (Nexus 72, 77 and 168, and Hauling Master) were not inspected.** Nexus returns 403 to automated fetches, and no copies are on disk. They are no longer needed as a template: the asset data above is the primary evidence. Mod 72's "two files" for hauling is most likely the BP plus the LD file.

## Toolchain proof (scratch only, nothing installed)

All of this lives under `~\projects\skippy\research\grounded-tools\`:

- `retoc/` holds retoc v0.1.5 (sha256 verified), and `uassetgui/` holds UAssetGUI v1.1.0, which runs on the installed .NET 8.
- `scripts/` holds three node helpers:
  - `names.js` reads the package summary and name map.
  - `find.js` searches the UAssetGUI JSON.
  - `propflags.js` reads property flags from the exe.
- `legacy/` holds the extracted assets, and `json/` holds their dumps.

Steps that worked:

1. **Extract:** `retoc to-legacy --version UE4_27 -f <name> "<Paks dir>" legacy`.
   - The directory must be the input: global.utoc is needed, and the single-utoc form fails every asset.
2. **Dump:** `UAssetGUI tojson <uasset> <json> VER_UE4_27`, with no mappings.
3. **Edit:** `scripts/edit-trial.js` added `CozinessCheckRadius=4000` to GlobalBuildingData (a cloned FloatProperty plus a NameMap entry) and set `BP_PlankStorage` Capacity to 40.
4. **Rebuild:** `UAssetGUI fromjson`, then `retoc to-zen --version UE4_27 trial/legacy trial/zzTrial_P.utoc`.
   - This produced a `.pak` (347 B stub), `.ucas` and `.utoc`, the same shape as the owner's working `zAchievementEnabler_P`.
5. **Read back:** `to-legacy` on the trial container, then `tojson`.
   - `CozinessCheckRadius = 4000` and `Capacity = 40` were present.
6. **Fidelity check:** an unmodified `tojson` → `fromjson` round-trip of 4 assets (including the 4 MB player BP):
   - The **.uexp property data is byte-identical**.
   - The .uasset differs only in name-map hash fields. retoc writes zeros there and UAssetGUI fills in CityHash values; to-zen recomputes them anyway.

The trial pak is in `grounded-tools/trial/` and has **not** been copied to the game.

## What I did about the overnight UE4SS-dump permission

I did not launch Grounded. The mappings dump was only needed if the assets used unversioned properties, and they don't. No process was started and no game files were touched. I didn't touch host3.

Side finding: the Keybinds mod (the default dump hotkey, Ctrl+Numpad6) is disabled in `ue4ss/Mods/mods.txt` (`Keybinds : 0`). A dump would have needed that line changed.

## Blockers and risks

- **No blockers.**
- **In-game behaviour is the only open question.** It needs a single-player test with UE4SS/orax **disabled**; otherwise orax writes the same values and masks the result.
  - The mod bundle has an uninstaller: `Downloads\grounded-mods-2026-11-29\uninstall-grounded-mods.ps1`.
  - Or just remove `dwmapi.dll` for the test.
- **Hauling has two copies of the value** (BP template and LiteData). Edit both; it's cheap.
- **Coziness is the one "add a property" edit.** It is proven at file level; the in-game effect still needs a test.
- **Whole-asset overrides of the player BP and GlobalBuildingData** must be regenerated from the current assets after any game patch. This is low risk, since 1.4.7 looks final. Make the build a script so a rebuild is one command.
- **Multiplayer:** every player installs the same pak (unchanged from the research).

## Refined estimate

**About 3-5 h total, down from 8-20 h.** The toolchain risk and the usmap step are gone.

| Step | Time |
|---|---|
| Checked-in build script (extract → JSON patch → fromjson → to-zen → `zzGroundedQoL_P` triplet), 12 assets | 1.5-2 h |
| Single-player test of all four values, UE4SS disabled | 1 h |
| Host plus one client test | 0.5-1 h |
| Docs and install/uninstall script | 0.5 h |

## Recommended build order

All slices go into one pak, `zzGroundedQoL_P`.

1. **Storage:** the 4 BP CDO int edits. These are the simplest, with existing precedent. Test by placing a pallet and filling it past 24/21/60.
2. **Coziness:** the GlobalBuildingData added float. Test that a rest gives cozy from about 4000 units out.
3. **Hauling:** BP `HaulingComponent.Capacity` plus 6 LD files. Test by carrying 20 (plus the mutation bonus, if equipped).
4. **StorageRadius:** the same BP as hauling. Test by crafting from a chest well beyond 2000 units.
5. Then the host plus client test.
6. Defer feature 5 (pallet count display), as the research recommended.
