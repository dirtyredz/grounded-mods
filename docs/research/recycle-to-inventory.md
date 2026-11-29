# Recycle/deconstruct parts straight to inventory (research, build 18247588)
Verdict: NO for a pak-only same-size edit; MAYBE only via UE4SS Lua (not pak).

Evidence
- exe strings: Building has native props bDropIngredientsWhenDestroyed, DropIngredientsPercentage, DestroyedByCreatureDropIngredientsPercentage; items have bAllowRecycling / GetRecycleReward / RecycleReward. No flag naming inventory/haul/pickup destination for building refunds.
- Stock building BPs (e.g. BP_Furniture_Chair_Parent, LD_Furniture_Table_B, LD_Recycle_Building) do NOT serialize these props (native default). Only 16 of 1308 building BPs serialize bDropIngredientsWhenDestroyed (BP_Bed_Lab = false etc., lab/trap items). Adding them = new property (size change), and they only control whether/how much drops, not where.
- Recycle building (LD_Recycle_Building) has no BP twin; ingredients come from native code + item data, not LootComponent. Only 3 building BPs have LootComponent (BP_Trampoline, BP_Wasp_Nest, LD_Wasp_Nest).
- orax 1.8.1 (mod.lua l.1340): DeconstructPercentage = NotifyOnNewObject(/Script/Maine.Building) -> building.DropIngredientsPercentage (amount only). Its AOE pickup (l.636-700) is a hotkey: SphereOverlapActors for /Script/Maine.SpawnedItem then LocalPlayerCharacter:TryPickupItem(item.Item,false) = Lua logic, not a flag.
- AutoPickUp_P (370 assets, foliage/BigFoods/buried/World BPs): flips LootComponent Items[].LocationType WorldDrop->Inventory and SpawnType SpawnOnTrigger->SpawnOnDeath (enum edit, same size). Verified by diff of BP_Weed_Dandelion_B stock vs AutoPickUp. Covers harvestable nodes only; no building/recycle assets. Trick does not extend: buildings have no LootComponent.
- Web: no Grounded 1 mod found for recycle-to-inventory; Grounded 2 Nexus mod 101 does "direct to backpack" for node drops (not deconstruct). Search was shallow (one query).

Options
1. UE4SS Lua (orax style): hook Building deconstruct / NotifyOnNewObject SpawnedItem spawned near player, call TryPickupItem; needs UE4SS (host-crash caveat in GOTCHAS). Feasible, untested; function names for deconstruct (MulticastHandleDeconstruction exists) unverified.
2. Pak: no known flag. Not recommended.
Risk: Lua = hosting crashes, latency; pak = none feasible.
Not done: live testing, full-pak scan for a deconstruct BP with logic (no BP found named recycle/deconstruct besides UI_RecycleInterface).
Files: .tmp/research-recycle/{list.txt,js/,leg*/}
