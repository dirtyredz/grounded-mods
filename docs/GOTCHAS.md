# GOTCHAS

Traps. Each: **trap -> why -> do instead.** The pak asset, build and test traps (to-zen corruption, stock-only
Paks folder, rebuild after patches, test with UE4SS off) live in the mod repo: `mods/GroundedQoL/docs/GOTCHAS.md`.

## Multiplayer host

- **UE4SS on the host crashes hosting.** -> Known UE4SS-for-Grounded bug. -> Host starts without
  `dwmapi.dll` and injects late (07-our-setup.md). After injection, never quit to menu and re-host
  in the same game process: fully quit and relaunch. A player joining after injection may crash it.
- **Every player installs the same pak.**
- **ssh-launched Grounded runs in session 0 and GPU-crashes.** -> Launch through the interactive scheduled task.
- **Hauling_P (Nexus 72, 2022 BP) crashed the host on world load** with the current game build, cause unknown.
  It also conflicts with our player-blueprint override. Do not install it with GroundedQoL.
