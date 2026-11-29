# ARCHITECTURE - the game and how its mods load

For where files live see [../STRUCTURE.md](../STRUCTURE.md). Evidence: [research/grounded-pak-check.md](research/grounded-pak-check.md).
The pak build pipeline (extract, patch, repack, transplant) is documented in the mod repo:
`mods/GroundedQoL/docs/ARCHITECTURE.md`.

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
