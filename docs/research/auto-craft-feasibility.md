Agent: feasibility/diagnosis lane, Claude Sonnet 5.5 (offline static analysis only; 2026-11-30; stopped at the context cap, not the time budget, so some items are INCONCLUSIVE and listed as such).

# Auto-craft stations: feasibility

Idea: mark one recipe on a station as "auto"; the host fires that craft while ingredients remain; output goes to one assigned chest, never into another machine; chains run chest to chest.

Method: static only. Exe copy `C:\Tools\ghidra-proj\Maine-Win64-Shipping.exe` (build 18247588) with the recycle RE scripts in `.tmp/cpp-re`, plus assets pulled with retoc and UAssetGUI. Scratch is in `.tmp/autocraft` (`rtti.js`, `bc.js` bytecode lister, `dispref.js`, extracted JSON). No game launch and nothing written to the game folder. There is no RTTI for UObject classes in this exe, and no UE4SS object dump exists in the repo.

## Verdict: GO-with-probe. ETA about 5-7 working days (probe 0.5-1 day, RE 1-2, build 2-3, MP test 1).

## What the stations really are (changes the premise)

- The owner's "grinder" is `BP_Refinery` (building row `Refinery`, tag `ItemProcessing.Refining`). It has a recipe row `FiberRawGrassPlank`: 1 GrassPlank gives 5 FiberRaw. `FiberRawWeedStem` is 1 Log for 8 FiberRaw. Recipes are in `Blueprints/Items/CraftingTables/Table_Crafting_Grinder` (17 rows).
- The spinning wheel is `BP_SpinningWheel` (tag `ItemProcessing.Spinning`). Row `WovenFiberWheel` in `Table_Crafting_IntermediateMaterials`: 1 FiberRaw gives 1 FiberWoven (rope).
- Both inherit `BP_ProductionBuildingBase_C`, whose native parent is `ProductionBuilding`. They are timed producers, not instant crafters. Refinery: ProductionTime 0.5 s. Wheel: 1.2 s. Both: MaxProductionItems 5, MaxIngredients 5, and each has its own `InventoryComponent`. The wheel's `UseInteractionType` is `AddIngredient`.
- Finished items sit in the machine's production queue until a player retrieves them. The UI has Retrieve and TakeAll buttons, and the native functions `GetProductionItems`, `IsItemFinished` and `HasAnyFinishedItem` exist. Whether instant producers behave differently (`IsInstantProducer`) is unverified.
- A chest sink exists: `BP_PlankStorage`, `BP_LogStorage` and other storage buildings.

## 1. Craft path (partly proven)

Proven from the UI bytecode of `UI_ProductionRecipeInterface` (`CraftItem`, `CanCraft`):
- The craft button calls `ServerCraftRecipeDataAtBuilding` on the local `SurvivalPlayerController`. The arguments are the ProductionBuilding and a recipe `DataTableRowHandle` carrying a NetCrc field, plus a mod-item handle.
- Before the call, `CanCraft` checks `ProductionCapacityIsFull` and `CanCraftRecipe`. It feeds `CanCraftRecipe` the items from the player's widget proxy, via `GetAllItemsAndNearbyItems`. So "nearby storage" is computed around the requesting player, not around the station. This is the biggest unknown for AFK use.
- `ServerCraftRecipeAtBuilding` is the CraftingBuilding variant. It is not the one these two machines use.

Native locations (RVA, build 18247588):
- Exec thunks: `ServerCraftRecipeDataAtBuilding` 0x1caecb0 and `ServerCraftRecipeAtBuilding` 0x1caeb70. The thunk shape is validate, then implement, with `call [vtable+0x1100]` as `_Validate` and `+0x1108` as `_Implementation` for the AtBuilding variant. The DataAtBuilding slots are unverified.
- The `_Implementation` body is NOT located. I could not find the controller vtable because there is no RTTI. The brute-force vtable scan was too loose to identify it.
- ProductionBuilding natives: `TickProduction` 0x17a5f90, `CanCraft` 0x1783440, `FindBestRecipe` 0x178a640, `AreIngredientsFull` 0x17809d0, `CanAddItem` 0x17833d0, `ProductionCapacityIsFull` 0x179acc0. Their exec thunks sit in the 0x1c47xxx-0x1c49xxx range. Each of the first five has no native caller except its own thunk, so the craft RPC body does not use them directly. Where it removes ingredients (`RemoveItemsForCraftingRecipe`, `RemoveProxyItemsForRecipe`) is INCONCLUSIVE.
- Generic container calls, from the recycle RE: `IItemContainerInterface::Execute_CanAddItem` 0x1BF04E0 and `Execute_AddItem` 0x1BF0450.

## 2. Where output goes (INCONCLUSIVE)

For timed producers, finished items stay in the machine's production queue (see above). The player-side retrieval RPC is `ServerTryGetProductionItem`, and it moves items to the player. Nothing in the dump shows an automatic route to a chest. The mod would therefore need its own retrieval step: take the finished item from the queue, then `CanAddItem` and `AddItem` into the assigned chest. The native function that removes an item from the queue is not yet found.

## 3. Marking a recipe "auto", cheapest first

1. **Free field already in the game.** The production UI has a hidden "Autocraft" button (`AutocraftRecipe`, Visibility Collapsed, input `UIAltSelect4`). `AutoCraftSelectedRecipe` calls `ProductionBuilding.SetTriggerProductionRecipe` and `SetTriggerProductionModRecipe`. The first copies a 16-byte row handle into building+0x888 (proven from thunk 0x1c499f0). The second writes building+0x8B0 (0x8B0 seen in the thunk 0x1c49950; the exact destination was not traced). No reader of +0x888 was found in the production code, so it is probably consumed by the UGC trigger system (`Table_TriggerBehaviors_Producers`, `ServerSendTriggerEvent`). That is unverified. It gives a per-building slot to store the marked recipe, and perhaps a way to show a button, but nothing runs it.
2. A host-side config file keyed by station row and recipe row. No UI work. Weakness: it applies to every station of that type, which is too coarse when you have several.
3. A keybind while looking at a station, writing a sidecar file. Probably the best fit: mark once, persist, no asset work.
4. A new UI toggle. Needs asset work and is the most expensive.

## 4. Host-only behaviour and MP

- The craft and production code is authoritative on the server, as with recycle. A host-only DLL should serve plain clients. A modded client on an unmodded host stays inert.
- Persistence: buildings carry an `ObsidianIDComponent` and a `PersistenceComponent`. Whether the ID is stable across save and load is unverified. The safe option is a sidecar JSON keyed by that ID, with a coordinate fallback.
- Whether the +0x888 field is saved is unverified (it is reset in the constructor).

## Owner constraint: output only to one assigned chest, never into a machine

(a) Linking station to chest, cheapest first:
- A keybind link tool (look at the station, press, look at the chest, press). It writes a sidecar entry (station ID to chest ID). Host-side and persistent if the IDs are stable.
- Config of station ID and chest ID by hand. Works, but is awkward.
- "Nearest chest of a chosen type within radius R". It needs no linking, but is ambiguous when chests are close together.

(b) Chest full: before each fire, test `CanAddItem` on the chest for the expected output count, and also require that the machine holds no unretrieved finished items. If either fails, do not fire. Never call a drop path and never pass an InstigatedBy for a drop, so nothing can land on the ground.

(c) Never into a machine: the mod never calls retrieval-to-player and never uses the game's proximity search for output. It calls `AddItem` only on the one assigned chest. Machines do not push items to other machines natively, as far as the dump shows, so the only way an output lands in a machine is a mod bug. The pull side is native: a machine's ingredient pull finds containers near the requesting player, which can include other machines' InventoryComponents. That is a conflict to test; see (d).

(d) Station reading its own output chest: the Grinder produces FiberRaw and consumes GrassPlank or Log, and the Wheel consumes FiberRaw. A self-feeding loop does not exist for these recipes. Chaining Grinder output chest to Wheel input is exactly the owner's design and works if both stations are near that chest. Risk: the native pull is relative to the player, so an AFK chain needs a nearby player or the mod must do its own station-centred search and removal. This is the largest design question.

## Biggest unknowns and cheapest experiment

1. The `_Implementation` of `ServerCraftRecipeDataAtBuilding`, its argument layout (confirm Building*, handle, mod handle), and where it removes ingredients.
2. How nearby storage is resolved and whether it needs a player (proxy at manager+GameState 0x2C0, containers array at proxy+0xC8 per the recycle notes, unverified).
3. How a finished item is removed from the production queue and what `IsInstantProducer` means for these two machines.

Probe (about 1 day, owner presses craft once at a Refinery, then once at a Wheel): a logging-only DLL (dwmapi proxy plus MinHook, like RecycleNative). Hook `ServerCraftRecipeDataAtBuilding_Implementation` (find it from the thunk's vtable slot at runtime by reading the controller's vtable, or by AOB), log `this`, Building*, the handle and the return. Also hook `IItemContainerInterface::Execute_AddItem/RemoveItem` and the retrieval path to log which containers get touched. That answers 1-3 in one session.

## Size

| Slice | Content | Estimate |
|---|---|---|
| S0 | logging probe, one live session | 0.5-1 day |
| S1 | locate the Impl and the queue-retrieval function, build signatures | 1-2 days |
| S2 | host-side loop: mark (keybind plus sidecar), timer, fire craft with host as instigator, move output to the assigned chest with full-chest stop | 2-3 days |
| S3 | MP and save/load test | 1 day |

Not included: UI work (only if a visible toggle is wanted) and an AFK mode with no player nearby.
