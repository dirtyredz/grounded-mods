# Mod loader feasibility: something better than the UE4SS install that crashed the host

Study date 2026-11-29. Exploration only: nothing was installed, built or launched; the host3 work was read-only.
Target: Grounded 1.4.7.4815 (Steam build 18247588), UE 4.27 with host5 engine modifications, IoStore, `Maine-Win64-Shipping.exe`.
Sources: [.tmp/ue4ss-crash-evidence.md](../../.tmp/ue4ss-crash-evidence.md) (local crash forensics, Opus diagnosis) and [.tmp/loader-research.md](../../.tmp/loader-research.md) (adversarial web research, with URLs and confidence ratings). Both are gitignored scratch; the facts that matter are restated here.

## Owner ask (verbatim)

"can we explore building soemthing better then the loader that doesnt have issues with multiplayer so we can make better mods?"

## Criterion 1 (hard requirement, owner, verbatim): zero-touch

"remember i dont want to deal with running a loader and worrying about whos online and fixing if someone drops or joins mid game"

Every option is judged first on this. To pass it, an option must:
- load automatically at game launch on every PC (no late injection, no shortcut, no timing);
- survive players joining or dropping mid-game with no action;
- need no host/client ordering (no "host must start first", no "reinject after a join").

An option that fails criterion 1 is out regardless of what it enables. Late-injection UE4SS (our current workaround for the crash) fails it, and so does the GroundedMinimal pattern "inject after the world loads".

## 1. Root cause of the host crash (evidence)

**It was UE4SS itself, with a wrong default hook address. It was not the orax Lua mod and not multiplayer networking.**

- Version: UE4SS v3.0.1 Beta (git f08dfdf) from the Nexus "UE4SS for Grounded" pack (mod 198, v1.0.0). Log: "No specific game configuration found, using default configuration file", so stock settings for all games, with all 14 engine hooks on, including `HookInitGameState = 1`. Mods running: CheatManagerEnablerMod, ConsoleCommandsMod, LoadingBugWorkaroundMod, oraxQoLMod.
- Crash: host3 `Saved\Logs\unreal-v196638-2026.11.29-01.22.25.dmp`, 51 s after launch with UE4SS loading at startup. Access violation reading `0x7000000242` at `Maine-Win64-Shipping.exe+0x376c571`; the return address is in `UE4SS.dll+0x34c08b`, i.e. UE4SS's own hook called the faulting code.
- Mechanism: UE4SS logged `GameModeBase::InitGameState address 0x7ff70650c560`. The fault is at that address +0x11. The code there is a 33-byte function taking a second argument (most likely `MustSpectate_Implementation`, likely not proven). UE4SS's hook calls it with a pointer to its own stack as that argument; the function reads garbage from it and dereferences it. GameMode exists only on the host, which is why only the host crashes. The BeginPlay/EndPlay/Tick addresses also look wrong (unconfirmed, nothing crashed from them).
- Independent confirmation from the web side: Grounded's engine is modified (AActor +5 virtuals, AGameModeBase shifted, UObjectBase +8 bytes). Stock UE4SS hooked the wrong slots; `InitGameState` landed on `MustSpectate_Implementation`. UE4SS PRs #1410 and #1418 (merged 2026-09-11) added a Grounded custom config; it ships in **UE4SS v4.0.0 (2026-11-12)**. The owner's crashing install almost certainly predates it.
- Ruled out: orax (the crash is inside UE4SS code), the startup scan (it succeeded), multiplayer networking (native bad-argument crash). Injection timing is a consequence, not a cause: late injection skips the startup hook, but re-hosting or a join calls the function again.
- Caveat on "only on join": the mis-hooked function also runs for the host's own player, so the exact join-only trigger is not fully explained. Upstream issue #681 (host crash on join, no mods, v3.0.1) is still open with no root cause.
- Separate and not UE4SS: host3 has 13 Windows crash reports with one signature (`ntdll.dll`, 0xc0000005, offset 0xfa7d), four of them before any mod was installed and seven after UE4SS was parked. File its own Docket item.

**Not yet shown:** that a correctly configured UE4SS is safe on a host. v4's Grounded config was tested in single player and with a client joining, never with the tester hosting.

## 2. Options against criterion 1 and the rest

| Option | Crit. 1 zero-touch | Host-safe | Who needs it | Shipping risks | Effort |
|---|---|---|---|---|---|
| **(a) UE4SS v4.0.0 + Grounded config, minimal mods** (auto-loaded proxy DLL) | **Passes if the host test passes.** It loads at launch, with no injection step. Late injection is no longer needed once the root cause is fixed. | Unknown, plausibly yes. The root defect is fixed upstream (#1410/#1418) but untested on a host. Open bugs remain after save reloads (#1430) and others (#1182, #1021, #1419); avoid reloading saves in-session. | Host for authoritative hooks. Each PC for local toggles/UI. | Low. No anti-cheat (no EAC/BattlEye/EOS; PlayFab Party). Build is frozen since about May 2025, so offsets hold. v4 moves files under `ue4ss/`. | Small: config + install + one host test |
| **(b) Minimal custom native DLL** (proxy DLL, ProcessEvent vtable hook, UFunction exec swaps, Dumper-7 SDK) | **Passes only if auto-loaded from startup and safe through world transitions.** The only precedent (GroundedMinimal) must be injected after the world loads and crashes on save reload and return to menu, so it fails today. | Plausible; precedent works with 2 players but is thin (5 stars, no releases). It solves the same "find functions in a modified engine" problem UE4SS already solved. | Host (inferred); maybe clients for the ghost | Low-medium. Unsigned DLL; offsets valid on a frozen build. | Large; reimplements what UE4SS v4's config gives for free |
| **(c) C++ mod under UE4SS** | Same as (a) | Same as (a) | Same as (a) | Same as (a), plus C++ ABI drift across UE4SS versions | Medium, on top of (a) |
| **(d) Other loaders** (UML forks, Nexus 149; Frida) | Unknown, no Grounded evidence | None | n/a | UML stale; Frida a heavy surface | No added value |
| **(e) Blueprint logic as paks, no DLL** | Passes (just paks) | Yes (our pak BP edits load safely on the host) | Every player | Lowest | **Cannot do logic.** No official mod kit; exe has no GameFeatures/ModularGameplay; BPModLoader/ConsoleEnabler crash on our setup; `retoc to-zen` corrupts re-cooked BP imports. Only same-size byte flips work. |

Verdict on criterion 1: **(a)/(c) are the only runtime-logic routes that can pass, and only if the host test shows the fixed UE4SS loads at startup and survives hosting plus joins/drops.** (b) is the fallback and needs real work to pass. (e) passes but cannot do logic. Late-injection UE4SS, the current workaround, fails.

## 3. What each option unlocks

| Feature | Pak data (now) | (a) UE4SS v4 Lua | (c) UE4SS C++ | (b) native DLL |
|---|---|---|---|---|
| In-game toggles | no | yes (hotkeys; the LogicMods UI route is blocked on our setup) | yes | hotkeys/chat; UI hard |
| Free placement: Obstructed / invalid surface | partial via data (FreeSlope proven; v2 untested) | partial: orax's `UpdateCollisionStateChange` hook fires from Lua, so that function goes through ProcessEvent; orax's own result is "partial" | likely (`GetPlacementValid` / `GetCurrentPlacementError` exec swap, the Grounded 2 pattern) | likely (same) |
| Free placement: Unsupported / integrity | no | unknown | plausible | plausible |
| Recycle-to-inventory | refund % only | plausible: hook the server deconstruct RPC and grant items | likely | likely (`GrantItemsToPlayer`, shown by GroundedMinimal) |
| Pallet visuals | yes, socket edit (see pallet-visual-capacity.md) | no evidence it needs logic | no evidence | no evidence |
| New items | DataTable rows reusing existing meshes | grant only | grant only | grant only |

Caveats: Lua `RegisterHook` cannot catch native functions the game calls directly from C++ (upstream #626, wontfix); this applies per function, hence the dump below. Placement and recycle look host-authoritative from the RPC names in the exe (`ServerHandleAcceptPlacement`, `MulticastHandleDeconstruction`, ...), but whether the client also gates accept locally is unverified. A host-only mod might serve every player or might not. Free building has a known save-integrity risk (moving a chest with build-anywhere active has been reported to delete its contents).

## 4. Recommendation

Do not build a new loader first. The evidence says the loader's flaw was one wrong default hook in a pack that predates the upstream Grounded config; a home-made loader would have to rediscover the same engine layout.

1. **Host-safety experiment (the first cheap one).** On a throwaway world (not the real save), host3 hosts with UE4SS v4.0.0 + the Grounded config, **loaded automatically at launch** (this is the criterion-1 condition), no mods, `HookInitGameState=0` as belt and braces. One client joins, leaves and rejoins; then quit to menu and re-host. Pass = no crash and no action needed. Then add the orax mod and repeat. "Before" is the 2026-11-29 01:22 dump. This needs the owner's OK because it launches the game on host3; I ask Skippy first.
2. **Single-player header dump on host7** (UE4SS v4 CXXHeaderDump) to read the flags and authority of `GetCurrentPlacementError`, `GetPlacementValid`, `GetRecycleReward` and `ServerHandleAcceptPlacement`. This decides Lua vs C++ and host-only vs both sides. host7 only, no host involved.
3. **If the host test passes:** Phase 1 prototype: Lua toggles plus the free-placement hook; Phase 2: recycle-to-inventory; Phase 3: a small UE4SS C++ mod only for functions Lua can't reach; then hardening (save-reload and rejoin soak, client-gating check with a joiner).
4. **If it crashes:** bisect with the per-hook ini switches first. Only if that fails, plan option (b) as a host-only native DLL, and treat "auto-loads at startup and survives world transitions" as its main engineering risk, since the precedent fails that.
5. Keep data features (new items, pallet visuals, FreeSlope) on the pak track; they already satisfy zero-touch.

## 5. Open questions

- Is the hooked function exactly `MustSpectate`? (Needs a function-table walk; not required to proceed.)
- Why does solo play appear not to crash? No evidence gathered.
- What version is Nexus 198? (403 to the fetcher; would confirm "predates the fix".)
- Does a client's red ghost still place when only the host has the mod?
- The host3 `ntdll` 0xfa7d crash is unexplained and separate.
