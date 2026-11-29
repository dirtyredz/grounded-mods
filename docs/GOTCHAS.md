# GOTCHAS

Traps. Each: **trap -> why -> do instead.** Source: [research/grounded-pak-check.md](research/grounded-pak-check.md) (build 18247588).

## Assets and properties (the QoL values)

| Value | Asset (`/Game/...`) | Export / property | Base |
|---|---|---|---|
| Hauling 20 | `Blueprints/Player/BP_SurvivalPlayerCharacter` | `HaulingComponent.Capacity` (Int) | 5 |
| Hauling 20 (mirror) | `LiteData/Blueprints/Player/LD_SurvivalPlayerCharacter` + `_Female`, `_Female02`, `_Gellarde`, `_Male02`, `_MrBones` | `HaulingComponent.Capacity` (Int) | 5 |
| Grass Plank storage 40 | `Blueprints/Items/Buildings/Storage/BP_PlankStorage` | `Default__BP_PlankStorage_C.Capacity` | 24 |
| Weed Stem storage 40 | `.../Storage/BP_LogStorage` | `.Capacity` | 21 |
| Large Plank Pallet 200 | `.../Storage/BP_PlankStorage_Tier3` | `.Capacity` | 60 |
| Large Stem Pallet 200 | `.../Storage/BP_LogStorage_Tier3` | `.Capacity` | 60 |
| StorageRadius 20000 | `Blueprints/Player/BP_SurvivalPlayerCharacter` | `ProximityInventoryComponent.StorageRadius` (Float) | 2000 |
| CozinessRange 4000 | `Blueprints/Global/GlobalBuildingData` | `GlobalBuildingData.CozinessCheckRadius` (Float) | not serialized (native 2000) |

- **Hauling lives in 7 places.** -> The BP template and all **6 LiteData** files carry `Capacity = 5`;
  which copy wins at runtime is untested. -> Edit the BP **and all 6 LD files**. The 5 variant
  player BPs inherit from the parent and need no edit.
- **Coziness is an ADDED property, not an edited one.** -> `GlobalBuildingData` does not serialize
  `CozinessCheckRadius` (it uses the native default). -> Add a new FloatProperty tag **and** the
  name-map entry (clone an existing FloatProperty). Proven at file level; in-game untested.
- **Pallets have a separate radius.** -> `TypeRestrictedStorageRadius` (4000) is a different field
  from `StorageRadius`. -> Leave it at 4000 (matches the orax config).
- **Storage LiteData has no Capacity.** -> Only the 4 storage BPs need editing.
- **No .usmap needed.** -> Assets use tagged properties (no `PKG_UnversionedProperties`). -> Run
  UAssetGUI with `VER_UE4_27` and no mappings. The only Nexus usmap is for Grounded 2 (UE5).
- **retoc input is the Paks directory.** -> `global.utoc` is required; pointing at one utoc fails
  every asset. -> `retoc to-legacy --version UE4_27 -f <name> "<Paks dir>" <out>`.

## Testing

- **Test with UE4SS disabled.** -> orax QoL writes the same values at runtime and masks whether the
  pak worked. -> Rename `Maine\Binaries\Win64\dwmapi.dll` to `dwmapi.dll.disabled` (or run the
  uninstall script) for the test; single-player first.
- **Hauling bonus.** -> orax hooks `GetAdjustedCapacity` to return cap + ProcessItem stat; the native
  function is expected to do the same with the base value. -> Check the mutation bonus still adds.

## Game patches

- **Rebuild after every game patch.** -> Our pak is a whole-asset override of the player BP and
  GlobalBuildingData; a stale override reverts or breaks newer asset changes (mod 72/77 bug
  reports). -> Re-run the build script against the new game assets; never ship a pak built from an
  older build. Record the Steam build id the pak was built from.

## Multiplayer

- **UE4SS on the host crashes hosting.** -> Known UE4SS-for-Grounded bug. -> Host starts without
  `dwmapi.dll` and injects late (07-our-setup.md). After injection, never quit to menu and re-host
  in the same game process: fully quit and relaunch. A player joining after injection may crash it.
- **Every player installs the same pak.**

## Build

- **to-zen refuses BP_SurvivalPlayerCharacter + LD_SurvivalPlayerCharacter together.** -> The BP imports the LD's non-public `TeamComponent` export and retoc cannot resolve it. -> `patch-qol.js` marks that export `RF_Public` (`PUBLIC_EXPORTS`); in-game effect untested.
- **Read-back needs the game's `global.utoc/.ucas` next to the built pak.** -> retoc cannot open a container alone. -> The build script copies them into a temp dir.
- **Baseline check fails if `zzGroundedQoL_P` is already in Paks.** -> The extraction then reads the patched values. -> Remove the installed pak before rebuilding.
