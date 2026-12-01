# fix-recipes-drain (developer-large, Opus 5.5) - 2026-12-01

Worktree ~\projects\.worktrees\RecycleToInventory\autocraft-m2, branch autocraft-m2, commit **95c023e**.

## BLOCKER: the game was not running
By 10:32 AM CT (when I started), Maine-Win64-Shipping.exe had exited: no process, and AutoCraft.log's last write was 10:28:09 AM CT.
I did not launch it (the brief said not to touch the game). So **none of the live acceptance ran**. `out\reflection_check.exe` prints
`SKIPPED: Maine-Win64-Shipping.exe is not running` and exits 0. The causes below come from static evidence: the exe disassembly and
the station widget's blueprint bytecode (.tmp\backpack-slots\uij\UI_ProductionRecipeInterface.json).
**Next step:** with the owner's world loaded, run `out\reflection_check.exe` (read-only). Then deploy and test one wheel batch.

## Bug 2 (output never reached the chest): cause
- Finished batches do not go into the station's InventoryComponent (+0x858), which DrainStep read. They wait in
  `AProductionBuilding::ProductionItems` (TArray<FRecipeProductionItem>, data +0x848, Num **+0x850**, 0x40-byte elements, `Item` UItem* at +0).
  That is the UI's QUEUE. The widget's RetrieveFromQueue / RetrieveAllItems / RefreshProductionQueue bytecode reads `ProductionItems[i].Item`,
  checks `ProductionBuilding.IsItemFinished(Item)`, then calls `ServerTryGetProductionItem(Building, Item)`.
- The +0x850 value the loop treated as "queued batches" is `ProductionItems.Num`, and it counts finished entries too. The old loop found the
  inventory empty, fired again once the timer ran out, and the queue filled with 5 Silk Rope. Then the craft refused ("no ingredients (or queue full)").
- `ServerTryGetProductionItem_Implementation` (exe+0x1864210) is a thin wrapper. It calls **exe+0x179DBA0 (Building, Item, Taker = pawn)**.
  That function does the following:
  1. Finds the entry.
  2. Checks that it has finished (entry+0x30 time against the world time).
  3. Looks up `Taker->vfunc[0x640](inventory class)`. This is most likely AActor::FindComponentByClass.
  4. Checks CanAddItem and the addable count.
  5. Calls `AddItem(item, bIsNew)` on that component through ProcessEvent.
  6. Memmoves the entry out, decrements Num and notifies (0x17929d0).

  Only the taker ties it to the player.
- **Fix:** `src/autocraft/ProductionQueue.cpp` reads ProductionItems through reflection, asks `IsItemFinished` through ProcessEvent, and calls
  0x179DBA0 with **the chest actor as the taker**. New signature `AProductionBuilding::TryGetProductionItem`
  (`4D 85 C0 0F 84 ?? ?? ?? ?? 55 56 41 57 48 83 EC 20 48 63 81 50 08 00 00`; aobcheck: unique at 0x179DBA0).
  - In the loop, `DrainQueue` handles every finished entry: CanAddItem on the chest, the take, re-reading queue and chest, and one log line per
    take (`drain NxROW (item, finished): chest can take, take called/FAULTED/skipped, queue a->b, chest +n`). The queue make-up is logged whenever it changes.
  - It pauses if the taken item is missing from the chest, or if the game declined a finished entry. It sets chest-full if the chest cannot take it.
  - The vanilla fire now waits until the queue is empty: one batch at a time.
  - The old InventoryComponent drain is unchanged and runs after the queue drain.
- **Unproven until live:** that vfunc 0x640 on a StorageBuilding returns its InventoryComponent. If it does not, the log shows
  `queue n->n, chest +0` and the station pauses with "the game declined the take". It cannot lose items.

## Bug 1 (F8 offered unlearned recipes): cause
- The widget's `BuildRecipeList` works like this. It takes the `GetDataTableRowNames(Table_CraftingRecipes)` rows (a CompositeDataTable) whose
  `CraftingBuildingTag == widget.CraftingBuildingType`. It keeps a row only if **`GetPartyComponent().KnowsRecipe(FDataTableRowHandle{Table_CraftingRecipes, RowName})`**
  is true. Recipe knowledge is party-wide, in PartyComponent. The exe also holds `KnownCraftingRecipes` and `KnowsCraftingRecipe`.
  Our RecipesForStation applied only the tag filter, so it offered WovenLint and every unlearned Refinery row.
- **Fix:** `src/autocraft/RecipeKnowledge.cpp`. `KnownRecipesForStation` = RecipesForStation filtered by `PartyComponent::KnowsRecipe`, called through
  ProcessEvent (the same call the UI makes, so creative / all-unlocked modes match too). It logs `known/unknown` per row.
  If knowledge cannot be read, it offers **none**. StationApi::CycleRecipe uses it.
- **Order:** we keep table order. The widget then groups rows under category subheaders (Recipe.Crafting.*), so a station with several categories
  can show them in a different order. On the Spinning Wheel both rows are one category (Materials), so it matches.
- **Display names: NOT fixed (remaining).** The log shows `names: ... (no display name; using the row name)`: the item row's name is not a
  TextProperty. My working guess is a FLocString struct turned into text by `OEITextLibrary::GetLocStringText` (used across the UI blueprints).
  That needs one live read of the item row struct's name property type before coding it. reflection_check does not print it yet.

## reflection_check step-2 FAIL: fixed
`LooksLikeObjectArray` required objects 1-3 to be non-null. In a loaded world, freed slots are null (`object 2 at 0 has Index -1`). It now
skips null slots among the first 64. Every occupied slot must carry its own InternalIndex, and at least 8 must be occupied.

New checker steps:
- `7 station[i] production queue`: layout must be ProductionItems @+0x848, and entries <= the +0x850 count. It also lists the entries and whether the take native is bound.
- `7 station[i] fn IsItemFinished`.
- `7 station[i] memorized recipes`: PartyComponent, KnowsRecipe found, KnownCraftingRecipes type/rows, tagged AND known rows.
- `10 widget ...`: INFO.

## Build / tests (fast gate)
- `scripts\build.ps1` (BelowNormal, 2 jobs): exit 0, 0 compiler warnings. aobcheck: `OK: all 20 signatures unique at expected RVAs`.
  `autocraft_check: 53 passed, 0 failed`.
- `out\reflection_check.exe`: `SKIPPED: Maine-Win64-Shipping.exe is not running` (exit 0). **Not verified live.**
- New DLL: `~\projects\.worktrees\RecycleToInventory\autocraft-m2\out\m2\RecycleNativeAutoCraft.dll`
  SHA256 `030F51BB2D5CDC224AF6F988B7CB55911BC97AAC50B13C4B0CB7085ED3667B81` (not deployed).
- No unit test for the drain or the filter. Both are game calls, covered only by the live checker and log lines.

## Widget evidence (M4), static, from the widget blueprint export; live listing pending
- **Station crafting widget:** `UI_ProductionRecipeInterface_C` (/Game/UI/UI_ProductionRecipeInterface, WidgetBlueprintGeneratedClass; native
  parent from imports: GameUserWidget / WindowWidget / NarratableUserWidget). The ingredient-deposit variant is `UI_ProductionInterface_C`.
  Its `ProductionBuilding` var is the station; `CraftingBuildingType` is the tag filter.
- **Bottom bar:** `UI_BottomButton_C` instances bound by name: `Mix` (craft; OnNormalButtonClicked -> CraftItem), `TakeAll` (RetrieveAllItems),
  `Retrieve` (RetrieveFromQueue), `Close`, `Cancel` (ServerCancelProductionItem), `SetTriggerRecipeButton` (SetTriggerProductionRecipe).
  They sit in `BottomButtonsHorizontalBox`.
- **Recipe rows:** `UI_RecipeListItem_Craftable_C` (base `UI_RecipeListItem_Base_C`), created in BuildRecipeList and added to `RecipeList`
  (wrap box) under `UI_CraftingCategoryListHeader_C` headers. To enumerate them: the children of `RecipeList`, or live objects of that class
  whose outer is the widget. Each row has a `Recipe` var (the row handle) and `SetCraftingRecipe`.
- **Selection:** `SelectedRecipe` / `SelectedRecipeRowHandle` / `SelectedListItem`. The game's own auto-craft trigger is `SelectedAutoCraftListItem`
  + `SetSelectedForAutoCraft` -> `AProductionBuilding::SetTriggerProductionRecipe` (the game has a native "trigger recipe" on stations; worth a look for M4).
- **Memorized-recipe source:** `PartyComponent::KnowsRecipe(FDataTableRowHandle)` (party-wide). The data property is probably `KnownCraftingRecipes`.
- Checker step 10 lists the live classes, parent chains, instance counts and the selection/recipe properties once a station screen is open.

## Remaining / assumptions
1. Run the live checker with a world loaded (and a station screen open for step 10), then deploy and confirm one Silk Rope batch reaches the chest.
2. Display names (FLocString) are not done; this needs one live read first.
3. Assumption: TryGetProductionItem's taker lookup accepts a storage actor. The live log line proves or disproves it, and it fails safe (pause).
4. The structure hook warns that `src/` has 13 entries. That was already true. The new files are under `src/autocraft/`.
