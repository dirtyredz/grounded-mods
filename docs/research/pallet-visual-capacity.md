# Pallet visual capacity (Investigation I1, owner ask 5)

Question: can a pak make the pallets' visible stack match a raised `Capacity`, instead of showing only the stock amount?
Source: extraction of Steam build 18247588 into `.tmp/i1/` (retoc `to-legacy`, UAssetGUI `tojson VER_UE4_27`). Read-only, nothing installed.

## Verdict: PARTIAL (pak-feasible, medium effort, in-game behaviour unproven)

The visible stack is driven by **serialized data a pak can edit**: named sockets on the pallet's static mesh. The native class decides which socket each item uses, and that part cannot be changed. If raising `Capacity` alone leaves the visual capped, extending the socket list fixes it. The unknown is what native code does for an index with no socket, which only an in-game test shows.

## Mechanism and evidence

1. The four BPs (`/Game/Blueprints/Items/Buildings/Storage/BP_PlankStorage`, `BP_LogStorage`, and the `_Tier3` pair) are children of the native `/Script/Maine.TypeRestrictedStorageBuilding`. Export 2 (`Default__BP_*_C`) holds only `AllowedItem`, `StoredMesh`, `Capacity`, `InventoryComponent`, the usual building properties and `LiteData`. There is **no array of display slots, mesh components or transforms** in the BP.
2. `StoredMesh` is a single StaticMesh reference, the per-item prop: `SM_Grass_Blade_Plank_A` (plank pallets), `SM_Weed_Log_B` (log pallets). The pallet frame is `Building_GEN_VARIABLE` (`MaineStaticMeshComponent`) with `StaticMesh` set to the pallet mesh.
3. The pallet meshes carry the slots as **sockets**:

   | Pallet | Pallet mesh (`/Game/Art/Items/Buildings/Storage_Haulable/`) | Sockets | Capacity |
   |---|---|---|---|
   | BP_PlankStorage | `SM_Storage_Haulable_Grass` | 24 (`Storage0000`..`Storage0023`) | 24 |
   | BP_LogStorage | `SM_Storage_Haulable_Logs` | 21 | 21 |
   | BP_PlankStorage_Tier3 | `SM_Storage_Haulable_Grass_B` | 60 | 60 |
   | BP_LogStorage_Tier3 | `SM_Storage_Haulable_Log_B` | 60 | 60 |

   Socket count equals stock `Capacity` in all four, and every socket is named `StorageNNNN`. This is the display-slot list: item N is shown at socket `Storage<N>`.
4. The game exe contains the UTF-16 format string `Storage%04d` (`tools/research/exegrep.js` on `Maine-Win64-Shipping.exe`: 1 hit). Native code builds the socket name from an index, so the lookup is by name and index, not by a stored transform array.
5. Each socket (`StaticMeshSocket_N` export, `Sockets` array on the mesh export) is just a `SocketName` plus a `RelativeLocation`, so sockets are cheap data. The plank pallet is a regular lattice: 3 items per layer at Y or X of +70/0/-70, layer height 8 units from Z=45, orientation alternating each layer (Storage0000-2 at Z 45, 0003-5 at Z 53, and so on).
6. Each pallet mesh also has a `*_Combined` sibling referenced from `CombinedMeshAssetUserData` (`SM_Storage_Haulable_Grass_Combined` etc., 0.4 to 1.1 MB). Unknown role (likely a merged render/LOD mesh); it may need to match the socket count.

## What raising Capacity alone does

Likely leaves the visual capped at the stock count. Inventory slots come from `Capacity`, but the display needs a socket per item. For item 25 on a 40-capacity plank pallet there is no `Storage0024`. Native behaviour is not visible from assets. It could skip the item (stack stops growing), put it at the origin, or fail the lookup. This is what the solo test must show.

## Edit needed to make the visual match

For each of the 4 pallet meshes (and, if the test shows it matters, the `_Combined` assets):

1. Add `StaticMeshSocket` exports `Storage<count>`..`Storage<newCapacity-1>` to the mesh export, each with a `RelativeLocation`, continuing the lattice (same X/Y pattern, Z += 8 per 3 items for planks; logs follow their own pattern, which must be read from `SM_Storage_Haulable_Logs`).
2. Append the new object references to the `Sockets` array, add the new export names to the name map, and bump the export count and serial sizes (UAssetGUI `fromjson` handles sizes; the new names and exports are what `patch-qol.js` must create). `patch-qol.js` already adds a property and name-map entry for coziness, so the technique exists.
3. Add the 4 mesh assets (plus Combined if needed) to the pak asset list. Sizes are 0.4 to 1.8 MB each, so the pak grows by a few MB.

Targets: planks 24 to 40 (+16 sockets), stems 21 to 40 (+19), Tier3 60 to 200 (+140 each). A 200-high stack at 8 units per 3 items is Z about 45 + 8*66 = 573, far taller than the pallet frame and probably clipping through ceilings and the camera. Tier3 would look silly unless the lattice is widened (more items per layer) rather than only heightened. That is a design choice, not a technical limit.

## Risks

- Native code may cap at the pallet mesh socket count or a stack-height constant. Unprovable offline.
- Whole-asset override of a mesh: stale after a game patch (rebuild per GOTCHAS).
- Larger visible stacks may affect collision or the placement blocker; untested.
- Combined meshes may be baked to the stock count.

## Effort

About 0.5 to 1 day for a developer, mostly extending `patch-qol.js` to add socket exports and writing the lattice generator, plus one solo in-game pass (fill a pallet past stock, look). First step, cheap and decisive: with only the Capacity pak installed, fill a plank pallet past 24 and see whether items 25+ appear, stack at the origin or vanish. That tells us whether the socket edit is needed and whether native code tolerates extra sockets. Recommend filing as a follow-up item behind that test.

## Not found

No pak-editable per-item display data exists on the BPs or LiteData. The per-item placement is native, keyed to the socket list, not to `Capacity` directly.
