# Grounded: an own pak-only QoL mod (no UE4SS)?

_Research director report, 2026-11-29. Two rounds: optimist + pessimist (round 1), targeted pessimist (round 2), plus the director's own read of the locally installed orax source._

## Question & decision at stake

Can the owner replace the orax QoL UE4SS mod with their own **pak-only** mod for Grounded (Steam build 18247588, 1.4.7.x, UE 4.27, IoStore)? UE4SS crashes the host when hosting multiplayer. The mod must give:

1. Hauling capacity 20.
2. Storage 40/40/200/200.
3. StorageRadius 20000.
4. CozinessRange 4000.
5. A pallet item-count display.

**Decision:** build our own pak for features 1-4 (or adopt existing paks), and decide what to do about feature 5.

## Bottom line

**Features 1-4 can be done as one pak-only mod. Confidence: Medium-High overall (High for features 1-2, Medium for features 3-4).**

- **Feature 5 (pallet count):** not realistically doable as a pak. It needs new Blueprint logic or UI in a whole-asset override, with no Grounded precedent. Defer it.
- **Effort:** about 8-20 h for features 1-4, including first-time toolchain setup.
- **Multiplayer:** plan on every player installing the same pak. The owner's two existing paks already load fine as host, which is the best evidence that pak loading is not what crashes hosting.

## Primary evidence: what orax actually writes

From the installed orax 1.8.1 source, `C:\Program Files (x86)\Steam\steamapps\common\Grounded\Maine\Binaries\Win64\ue4ss\Mods\oraxQoLMod\Scripts\mod.lua`.

Caveat: this file carries a local patch dated 2026-11-29 around lines 1135-1156 (a late-injection change). The property names match stock 1.8.1.

| Feature | Object / property orax writes | Where the default lives | Pak-able? |
|---|---|---|---|
| 1 Hauling | `player.HaulingComponent.Capacity` (mod.lua:417). It also hooks native `HaulingComponent:GetAdjustedCapacity` and returns cap + ProcessItem stat (mod.lua:1364-1385). | Component template on `BP_SurvivalPlayerCharacter` (cooked BP) | Yes, with precedent |
| 2 Storage | `TypeRestrictedStorageBuilding.Capacity`, set per BP class (mod.lua:1140-1155) | `BP_PlankStorage`, `BP_LogStorage`, the large pallet BPs (cooked BPs) | Yes, with precedent |
| 3 StorageRadius | `player.ProximityInventoryComponent.StorageRadius`. Pallets use a separate `TypeRestrictedStorageRadius` (default 4000) (mod.lua:374-377, 1446-1451). | Component template on the player BP, possibly native-only | Probably; unproven |
| 4 Coziness | `GetGlobalBuildingData().CozinessCheckRadius` (mod.lua:632, 887) | `GlobalBuildingData`, a cooked asset in `pakchunk0-WindowsNoEditor.utoc`, a sibling of `GlobalItemData` | Very likely |

All orax writes go to live objects at runtime. The **objects themselves come from cooked assets**, though: Blueprints, their component templates and a Global data asset. That is the property that makes a pak override possible. None of the four properties is a native-only singleton, as far as the evidence shows.

## Per-feature verdict

### 1. Hauling 20: pak-only feasible, YES (High)

**Evidence:**
- "A New Hauling Master" (menv) ships pak/ucas/utoc editing `BP_SurvivalPlayerCharacter` for 50/999 carry ([gamepressure mirror](https://www.gamepressure.com/download/grounded-a-new-hauling-master-v104-mod/z0142ed), 2022-10-28).
- Nexus mod 72's hauling module gives exactly 20 ([mod 72](https://www.nexusmods.com/grounded/mods/72); it "changes two game files", so it may also touch a second asset).

**Effort:** 2-4 h.

**Risk: medium.**
- It is a whole-asset override of the most complex Blueprint in the game.
- It **must** be rebuilt from the current build's asset. Mod 72's stale overrides drew bug reports, including a save-affecting one (mod 72 posts, 2024-04 to 2026-06).
- It is unverified whether the base default alone is enough. orax also hooks `GetAdjustedCapacity`, but that is probably only to keep mutation bonuses on top of a runtime write; the paks that change the base value work.

### 2. Storage 40/40/200/200: YES (High)

**Evidence:**
- Mod 77 (TheLich) is a pak setting Log and Plank storage to 40 via `BP_LogStorage` and `BP_PlankStorage` ([mod 77](https://www.nexusmods.com/grounded/mods/77), 2022-10-07). Its stale build has reports of "can't put planks onto pallet" (2025-06-30), so avoid using it as-is.
- Mod 168 (Koriyuka) is a pak covering the large pallets as well (600/60). Users report it working on 1.4.7.4815 (2026-02) ([mod 168](https://www.nexusmods.com/grounded/mods/168), 2024-12-07).
- In-game naming: "Weed Stem" storage is internally Log.

**Effort:** 1-3 h.

**Risk:** low-medium. The visual stack caps at the vanilla 21/24, but items above that are kept (mod 77 note).

### 3. StorageRadius 20000: probably yes, unproven (Medium)

**For:** the value is a float on `ProximityInventoryComponent`, a component owned by the player character. A cooked BP's inherited-component template can carry property overrides.

**Against:**
- No Grounded pak mod changes this radius.
- If `BP_SurvivalPlayerCharacter` doesn't already serialize the property, it must be *added* to the component template export in UAssetGUI. That works in general but has no Grounded example.
- Chests and pallets use **two fields**. The owner's orax config sets only `StorageRadius`, so pallets stay at 4000, and the pak should match that.
- orax had to re-apply the value on every character spawn "for multiplayer". That implies each machine's copy matters, so all players need the pak.

**Effort:** 2-6 h. Most of it is checking the export in FModel. It lives in the same asset as feature 1, so ship them in one pak.

**Risk:** medium. If the component's default is native-only and the BP override isn't honoured, this feature fails; fall back to dropping it.

### 4. CozinessRange 4000: very likely YES (Medium-High)

**Evidence:**
- `GlobalBuildingData` exists as a cooked asset in the base IoStore index, next to `GlobalItemData`. Mod 72's stack-size module already overrides `GlobalItemData` by pak, so the pattern is proven for this asset family.
- orax applies the change from the main menu via `GetGlobalBuildingData()`, which is consistent with an asset, not C++.

**Effort:** 1-3 h.

**Risk:** medium-low. It is a whole-asset override of all building settings, so rebuild it after any patch.

### 5. Pallet count display: pak-only NO in practice (Medium confidence in the "no")

**Why not:**
- A pak can only replace cooked assets. It cannot inject a new widget or hook.
- Showing a number means rewriting the logic of a pallet BP or the interaction-prompt widget. That takes either hand-edited Kismet bytecode or a UE 4.27 project with stub `/Script/Maine` classes, recooked.
- It also depends on `StorageBuilding`'s inventory getters being BlueprintCallable, which is unverified.
- Every logic mod found for Grounded uses UE4SS's BPModLoader (LogicMods; e.g. mod 126). That is the UE4SS route the owner can't use.
- It would also collide with the feature-2 pallet BPs, because it edits the same assets.

**Vanilla alternative:** none confirmed. Pallets show stacked meshes, capped at 21/24 visually. A player forum request for a "27/60" counter suggests no number exists. Fandom and Nexus fetches were blocked, so this is unverified.

**Effort:** 30-80 h with uncertain success.

**Risk:** high.

**Verdict:** defer. Revisit only if a native-DLL route without UE4SS, or a stable UE4SS injection, becomes available.

## Cross-cutting

**Toolchain:** FModel to inspect, UAssetGUI to edit, then retoc (UE 4.27 override) or UEcastoc / the Grounded Mod Manager (Nexus 85) to repack the IoStore pak/ucas/utoc.
- Inference: cooked 4.27 assets with unversioned properties need a `.usmap` mappings file. The cheapest source is a one-time UE4SS/Dumper usmap dump in **single-player**, which the existing UE4SS install can do.
- No official mod kit exists; Playgrounds is in-game only.
- Name the output files `zz..._P` so they load last.

**Fragility:** low. 1.4.7 (2025-04-17) plus hotfix 1.4.7.4815 (2025-05-12) look final, since development moved to Grounded 2 ([patch notes](https://grounded.host5.net/news/grounded/grounded-patch-147)). Rebuild from current assets after any future patch.

**Clashes:**
- Paks don't merge; the last loaded wins. Ship **one** combined pak and don't stack mod 72/77/168 on top of it.
- The owner's `AutoPickUp_P` touches only world-pickup BPs, and `zAchievementEnabler_P` touches only `Table_Achievements`, so neither clashes (round-2 check of the local utoc strings).
- Install by copying the files; symlinked paks crash the game ([Nexus site mod 880](https://www.nexusmods.com/site/mods/880)).

**Multiplayer:** no primary source on host vs client authority. orax's per-spawn multiplayer fix points to each machine's values mattering. **Require the same pak on host and all clients.**

**Achievements:** low risk. Content paks are not known to flag achievements. Achievement Enabler (mod 171, targets 1.4.7.4807) already works alongside paks on this install.

## Genuine conflicts & how I weighed them

- **Features 3 and 4.** The optimist said "leaning yes" and the pessimist "unknown, leaning no". The orax source (primary) broke the tie toward yes: the targets are a player component and a cooked Global asset, not hard-coded C++. Feature 3 stays Medium because no one has done it as a pak.
- **Hauling with a pak.** The pessimist argued the runtime `GetAdjustedCapacity` hook means a pak may not be enough. Two independent pak mods do it, so the precedent wins; the hook is better explained as orax working around its own runtime write.
- **Feature 5 effort.** The optimist gave 10-30 h, the pessimist 30-80 h. I side with the pessimist: there is no Grounded precedent for pak-only logic, and the BlueprintCallable question is open.

## Where each side overreached

- **Optimist:**
  - Leaned on a Grounded 2 radius mod (a different game, on UE5) as precedent for feature 3. Discounted.
  - Cited a secondary blog ("host-side values apply session-wide") as authority. Unsupported.
- **Pessimist:**
  - "Save-corruption class" risk for feature 1 comes from **stale** 2022-era overrides. A fresh rebuild from the current asset removes most of it.
  - Round-1 doubts about single-file paks don't apply, since we would ship an IoStore triplet.

## Fallback not to forget

orax article 10 describes injecting UE4SS manually after all players have joined, which avoids the host crash ([Nexus articles/10](https://www.nexusmods.com/grounded/articles/10), edited 2026-05-07). It needs zero build work, but a user reported (2026-07-07) that it "doesn't work properly". It is also the only near-term route to feature 5 via a UE4SS Lua or LogicMod. The locally patched mod.lua suggests someone is already trying this path.

## Recommended path

1. **Cheap decisive check (1-2 h):**
   - Install FModel and generate a usmap (single-player UE4SS dump).
   - Open `BP_SurvivalPlayerCharacter`. Confirm the `HaulingComponent.Capacity` and `ProximityInventoryComponent.StorageRadius` template overrides are present or addable.
   - Locate `GlobalBuildingData` and confirm `CozinessCheckRadius`.
   - Confirm the four storage BP paths.
2. **Build one pak (6-15 h)** with features 2 and 4 first (the easiest, with strong precedent), then 1, then 3. Use mod 168's approach as the template for storage, rebuilt from the current assets. Test in single-player, then host with one client who has the pak installed.
3. **Drop feature 3 if step 1 shows its default is native-only.** Keep the rest.
4. **Defer feature 5.** File it as a separate item, open only for a UE4SS late-injection or native-DLL route.

## Open questions & what would resolve them

- Does BP_SurvivalPlayerCharacter serialize `ProximityInventoryComponent` overrides, and does an added override take effect? **Resolve:** FModel inspection plus a single-player test.
- Does mod 72's hauling module need a second asset (possibly `GlobalPlayerData`)? **Resolve:** look at the mod 72 file list, or test the BP-only change.
- Host vs client authority for each value. **Resolve:** a two-player test where only one side has the pak.
- Exact path of `GlobalBuildingData`. **Resolve:** FModel.
- Does any vanilla UI show a pallet's count? **Resolve:** a 2-minute in-game check.

## Sources

**Local files (primary):**
- `C:\Program Files (x86)\Steam\steamapps\common\Grounded\Maine\Binaries\Win64\ue4ss\Mods\oraxQoLMod\Scripts\mod.lua`:
  - 374-377, 417: radius and hauling writes
  - 607-632, 887: coziness via GlobalBuildingData
  - 1135-1156: storage capacity (locally patched 2026-11-29)
  - 1364-1385: GetAdjustedCapacity hook
  - 1442-1453: multiplayer radius fix
- `...\oraxQoLMod\options.lua`: the owner's values. `...\options.lua.orax-default-1.8.1.txt`:79-80: StorageRadius 2000 / TypeRestrictedStorageRadius 4000.
- `C:\Program Files (x86)\Steam\steamapps\common\Grounded\Maine\Content\Paks\pakchunk0-WindowsNoEditor.utoc`: GlobalBuildingData entry. `AutoPickUp_P.utoc` and `zAchievementEnabler_P.utoc`: no clash.

**Web:**
- https://www.nexusmods.com/grounded/mods/107 (orax QoL; changelog 1.5.2/1.5.3; log edited 2026-05-07)
- https://www.nexusmods.com/grounded/articles/10 (late injection, edited 2026-05-07)
- https://www.nexusmods.com/grounded/mods/77 (2022-10-07; posts 2022-12 to 2025-06)
- https://www.nexusmods.com/grounded/mods/168 (2024-12-07; "working" on 1.4.7.4815, 2026-02)
- https://www.nexusmods.com/grounded/mods/72 (hauling 20 and GlobalItemData; posts 2024-04 to 2026-06)
- https://www.nexusmods.com/grounded/mods/82 (TheLich configurable QoL, UE4SS, 2022-11-18)
- https://www.nexusmods.com/grounded/mods/126 (needs BPModLoader, updated 2026-09-06)
- https://www.nexusmods.com/grounded/mods/171 (Achievement Enabler, 1.4.7.4807)
- https://www.gamepressure.com/download/grounded-a-new-hauling-master-v104-mod/z0142ed (2022-10-28)
- https://github.com/gitMenv/UEcastoc; https://github.com/trumank/retoc/issues/50
- https://grounded.host5.net/news/grounded/grounded-patch-147 (2025-04-17); https://patched.gg/games/grounded/hotfix-1474815-is-now-available (2025-05)
- https://www.nexusmods.com/site/mods/880 (symlink crash)
- https://forums.host5.net/topic/132468-interface-crafting-interaction-suggestions/ (pallet counter request; fetch blocked)
- https://www.switchbladegaming.com/survival-games/grounded-best-mods/ (secondary, 2026)

Nexus pages for mods 83 and 250 could not be fetched (403), so they are not used as evidence.
