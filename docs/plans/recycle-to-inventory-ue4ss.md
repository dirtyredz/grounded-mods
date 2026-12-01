SUPERSEDED by recycle-to-inventory-cpp.md (owner, 2026-11-30)

# Plan: "Recycle to inventory" - first real UE4SS mod

Status: PLAN ONLY (2026-11-30). Building waits for Skippy's go. Mode: prototype.
Parents: [ue4ss-v4-host-test.md](ue4ss-v4-host-test.md) (host-safe, auto-load, Lua mod ran: PASS), [research/recycle-to-inventory.md](../research/recycle-to-inventory.md) (pak-only impossible), [research/mod-loader-feasibility.md](../research/mod-loader-feasibility.md). Backpack stays pak-only ([backpack-50.md](backpack-50.md)); [backpack-50-ue4ss.md](backpack-50-ue4ss.md) is superseded.
Size: **light-with-escalation.** Expected shape: one Lua file (~80-120 lines), reuse of the tested install/deploy scripts, two probes and one owner test round. If probe 2 shows Lua cannot reach the refund spawn (native-only path), the fallback is a C++ UE4SS mod: that is large, so stop and re-plan (Astra draft, trimmer, Chosen scope) before building it.

## Owner asks (verbatim)

| # | Ask | How this plan accounts for it |
|---|---|---|
| 1 | "a mod that when recycling furntiture/building parts, the parts would go into my inventory or held in my hand when it has stems/planks." | The mod: refunds from recycling/deconstructing go to the recycling player's inventory; heavy items (stems, planks, other hauled resources) go to their hands. Acceptance A1-A4. |
| 2 | "the backpack mod doesnt need UE4SS leave it that way, I wanted UE4SS for a nother mod" | This is that mod; backpack plan superseded. |
| 3 | (standing, 2026-11-29) no loader babysitting: "dont want to deal with running a loader and worrying about whos online and fixing if someone drops or joins mid game" | Zero-touch install and join/drop-safety criteria Z, J below. |
| 4 | "lets test it with our current mods and ue4ss / and if possible a small mod that uses ue4ss next" | Tests A+B passed; this is the next small mod, tested in a round like tonight's. |

## Feasibility (investigated 2026-11-30)

**Evidence.** host7 solo, UE4SS v4.0.0 with the Grounded config, read-only dump mod (`scripts/ue4ss/dump-mod`), log `.tmp/ue4ss-dump-host7.log`. 102 relevant `/Script/Maine` functions listed with flags; game closed and UE4SS uninstalled afterwards (`Win64` back to 7 entries).

What the dump shows (flags decoded: Net, NetMulticast, NetServer, Native, Event):
- **Deconstruction is server-authoritative.** `Building:MulticastHandleDeconstruction` is a NetMulticast event (the server announces it to everyone); `Building:DropItem` (native, final, BlueprintCallable) and `Building:BlueprintDropItems` (a BlueprintEvent, hookable by Lua) do the refund drop; `Building.bDropIngredientsWhenDestroyed` / `DropIngredientsPercentage` already exist (research doc). `Item:GetRecycleReward` supplies the refund list.
- **Delivering items is also server-side.** `InventoryComponent:ServerAddItem / ServerCreateAndAddItem / ServerCreateAndDropItem`, `HaulingComponent:ServerAddItem / AddItem / ServerDropItem` (NetServer RPCs) and `SurvivalPlayerCharacter:TryPickupItem / TryPickupItemRow / ServerAddItems` exist. A function with the NetServer flag runs on the server when the server calls it on its own copy of a player's component, so the host can in principle add to **any** player's inventory or hands, joined clients included. `SurvivalPlayerCharacter:ClientNotifyHaulingFull` shows the game has its own "hands full" signal, and `HaulingComponent:CanAddItem / CanAddItems` and `InventoryComponent:CanAddItem(s)` give the full/occupied checks.
- **Heavy items** are identified by `Item:IsAHaulingItem` and `Item:GetMaxHaulingAmount`; `HaulingComponent:IsHaulingItem(s)` and `GetHaulingItemCount` report the hands state.

**Answers to the owner's questions**
1. *Where are refunds spawned?* On the server/host, in `Building:DropItem` / `BlueprintDropItems` (spawns `SpawnedItem` actors). Host-side.
2. *Can a host-only mod serve a joined client with host7 plain?* **Likely yes, unproven.** The calls that grant items are server-executed, and no client code is needed to add to a replicated inventory or hands. The open risks are (a) whether adding on the server side to a client's component replicates back correctly (probe 3 settles it), and (b) who triggered the recycle: the drop does not name a player, so the mod picks the **nearest player to the building at drop time** (with the recycling player's own hands/inventory check). host7 stays plain in the test.
3. *Inventory full / hands occupied:* check `CanAddItem(s)` first; if it fails, leave the vanilla drop untouched (items fall on the ground as today). Never delete an item.
4. *Multiple stems at once:* each refund entry is a stack or a hauling item. Hands hold one heavy type up to `GetMaxHaulingAmount`; fill the hands first, put any excess in the inventory (if it accepts the item), drop the remainder vanilla. Order and counts logged for the test.
5. *Is Lua enough?* Unknown: UE4SS Lua `RegisterHook` cannot see native functions the game calls directly from C++ (upstream limit, per the loader study). `BlueprintDropItems` is a BlueprintEvent and hookable; `Building:DropItem` may be C++-called. Probe 2 decides.

**Fallback if the drop is unhookable:** `NotifyOnNewObject("/Script/Maine.SpawnedItem")` and, for each item spawned within a short window next to a building being deconstructed, pick it up for the nearest player (the orax AOE-pickup technique, mod.lua l.636-700 in the research doc) and destroy the spawned actor only after the add succeeded. Slightly hackier but Lua-only.

## Goal and acceptance

When a player recycles (deconstructs) furniture or a building part, the refunded materials land in that player's backpack, or in their hands if heavy, instead of dropping on the ground; when full, the vanilla drop happens; nothing is lost or duplicated.

- **A1:** a recycled item with only ordinary materials: all of them in the backpack, none on the ground, counts equal the vanilla refund.
- **A2:** a recycled item with stems/planks: the heavy items in the hands; with hands full, they drop vanilla (not lost, not duplicated).
- **A3:** backpack full: remaining ordinary items drop vanilla.
- **A4:** several heavy refunds at once: hands fill to max, overflow handled as above.
- **A5 (client):** the same on host7 as a plain client joining host3's world (the host runs the mod).
- **Z (zero-touch):** UE4SS + mod load automatically at launch on the host (log `RecycleToInventory loaded`); no injector, shortcut or ordering; nothing for the owner to do.
- **J (join/drop-safe):** a client leaving or rejoining mid-session (and a recycle at the moment someone is mid-join) causes no crash, no stuck item and no error lines in the host log.
- **S (safety):** no new dumps on either PC; real-world save hashes unchanged; throwaway world only; uninstall restores `Win64` and the pak-only set.

## Chosen scope

**Keep:** probe-first; server-authoritative mod on the host only; nearest-player attribution; vanilla fallback on every failure; one Lua file; reuse of `install-test.ps1`, `uninstall-test.ps1`, `deploy-probe-mod.ps1` (generalised to `deploy-mod.ps1 -Mod <name>`); log-only first version of each step before enabling any grant.
**Cut:** per-item configuration, a UI toggle, a hotkey, sounds/effects, percentage tweaks, support for enemies' or traps' drops, any change to the refund amounts.
**Defer (Docket, not filed yet):** UE4SS on the family PCs' rollout (host6/host5 only matter if they ever host); refund-percentage tuning; the pre-existing host7 `ntdll 0x1a12d` event-log entries (owner ruled them separate on 2026-11-30).
**Requires owner OK first:** none of the above changes an Owner-ask row.

## Steps

1. **Probe 1 (already done):** function inventory and flags (above).
2. **Probe 2 (host7 solo, needs the owner in game for ~5 minutes):** log-only mod `RecycleProbe` hooks `Building:BlueprintDropItems`, `Building:MulticastHandleDeconstruction`, `Building:DropItem` (may fail to hook; that is a result) and `NotifyOnNewObject(SpawnedItem)`; the owner recycles one chair, one plank item and one stems item; log which fire, with args (refund list, actor, nearest player). Pass: at least one hook fires with the refund list readable. Fail: none fire, then the SpawnedItem fallback or stop and re-plan (C++).
3. **Build v1 (light developer, one file):** on the chosen hook, for each refund entry: heavy -> `HaulingComponent:AddItem` on the nearest player's hauling component after `CanAddItem`; else `InventoryComponent:ServerAddItem` / `ServerCreateAndAddItem` after `CanAddItem`; on success suppress that entry's vanilla drop; on any failure leave it. All behind pcall and a single enable constant; every action logged.
4. **Solo check on host7** (copied world, backup first): A1-A4.
5. **Owner test round on the throwaway world (like tonight's):** host3 hosts with UE4SS + mod + the 5 paks; host7 (plain) joins; owner steps (short): recycle a stool, a plank item and a stem item as host (A1, A2), recycle one as the client (A5), fill the backpack and recycle once (A3), client leaves and rejoins, recycle once more (J), quit. Lead reads host `UE4SS.log`, crash folders and event logs on both PCs, runs uninstall, hash checks the real worlds.
6. **Verdict and cleanup:** per criterion pass/fail; a crash is a result (collect dump, uninstall, one fix and one re-run, then escalate).

## Install path (zero-touch)

Same as the passed test: `dwmapi.dll` proxy + `ue4ss\` + `ue4ss\Mods\RecycleToInventory\{Scripts\main.lua, enabled.txt}` on the host PC only (no client needs it if probe 3 / A5 holds; host7 stays plain). The game loads UE4SS itself at launch; nothing depends on who joins; the mod re-resolves players at each drop, so join/drop needs no action. Game update: `install-test.ps1` already refuses on a build-id change, so a stale install fails closed. Remove with `uninstall-test.ps1`.

## Risks

- Server-side grant to a client may not replicate (A5 fails): then clients' recycles keep dropping vanilla and only host recycles benefit; mod still never loses an item. Documented, decided by the owner.
- Attribution to the nearest player can pick the wrong person when two are close; log-only first.
- `BlueprintDropItems` or `DropItem` may not be hookable (probe 2); fallback described above.
- Items could double (granted and also dropped) if suppression misses: A1-A4 count check catches it.
- UE4SS crash potential on the host is the already-tested no-mod and log-only case; a mod that calls into inventory is a new risk, hence log-only steps first.

## Verification (fast gate before any game launch)

Lua syntax load (`luac -p` or an equivalent parse), `deploy-mod.ps1 -DryRun` and an install-then-uninstall round trip against a fake `Win64` tree in TEMP asserting the listing restores. Game-launching steps are owner-gated rounds.
