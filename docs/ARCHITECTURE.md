# ARCHITECTURE - how a Grounded pak mod works

For where files live see [../STRUCTURE.md](../STRUCTURE.md). Evidence: [research/grounded-pak-check.md](research/grounded-pak-check.md).

## The game

Grounded (Steam 962130, build 18247588, 1.4.7.x) is Unreal Engine 4.27 with **IoStore** containers:
each container is a `.pak` stub plus `.ucas` (data) and `.utoc` (index), with a shared
`global.utoc/.ucas`. Base content is `pakchunk0-WindowsNoEditor`. There is no official mod support.

## Two kinds of mod

- **Pak mods** (no loader): a container whose assets replace base assets of the same path. Loads
  later than base by name order, so ours are named `zz*_P`. Works for host and client.
- **UE4SS Lua mods** (orax QoL): need UE4SS loaded via `dwmapi.dll` proxy or injection. UE4SS
  auto-loaded on a multiplayer **host** crashes the game; see 07-our-setup.md for the workaround.

Our own mods are pak-only, to drop the UE4SS dependency.

## Build pipeline (proven offline 2026-11-29)

```
game Paks dir --retoc to-legacy--> legacy .uasset/.uexp --UAssetGUI tojson--> JSON
   JSON --patch script (edit values / add property)--> JSON --UAssetGUI fromjson--> legacy assets
   legacy assets --retoc to-zen--> zzGroundedQoL_P.pak/.ucas/.utoc --> Maine\Content\Paks\

   stock BP chunk --transplant-bp.js (in-place value edits)--> zzGroundedQoL_BP_P.pak/.ucas/.utoc (BP_SurvivalPlayerCharacter is never to-zen'd)
```

- Extract: `retoc to-legacy --version UE4_27 -f <name> "<Paks dir>" <out>` (the Paks **directory**
  is the input; global.utoc is required).
- Dump/load: `UAssetGUI tojson|fromjson <in> <out> VER_UE4_27`. No `.usmap` needed: assets use
  tagged (versioned) properties.
- Pack: `retoc to-zen --version UE4_27 <legacy dir> <name>_P.utoc`.
- A whole-asset override must be regenerated from the current game assets after every game patch,
  so the build is a script (planned, see ROADMAP), never a hand edit.
