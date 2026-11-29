# 07 - Our setup (installed 2026-11-29)

What is installed right now, on both PCs. Update this file whenever an install changes.

## Machines

| PC | Role | Reach | UE4SS loader |
|---|---|---|---|
| host7 (this PC) | multiplayer **client** | local | `dwmapi.dll` active: UE4SS auto-loads (works as client) |
| host3 (wife's laptop) | multiplayer **host** | `ssh host3` | `dwmapi.dll.disabled`: UE4SS is injected late after the world loads |

Both: Steam, Grounded **build 18247588** (1.4.7.x), game at
`C:\Program Files (x86)\Steam\steamapps\common\Grounded`.

## Mods installed (both PCs)

| Mod | Nexus id / version | Kind | Files |
|---|---|---|---|
| UE4SS for Grounded | 198, 1.0.0 | loader | `Maine\Binaries\Win64\dwmapi.dll` + `ue4ss\` |
| orax QoL | 107, v1.8.1 | UE4SS Lua | `ue4ss\Mods\oraxQoLMod\` |
| Achievement Enabler | 171 | pak | `Maine\Content\Paks\zAchievementEnabler_P.{pak,ucas,utoc}` |
| AutoPickUp | 216, 1.0.3 | pak | `Maine\Content\Paks\AutoPickUp_P.{pak,ucas,utoc}` |

orax QoL options (`oraxQoLMod\options.lua`; stock defaults kept beside it as
`options.lua.orax-default-1.8.1.txt`):

| Option | Value | Game default |
|---|---|---|
| HaulingCapacity | 20 | 5 |
| PlankStorageCapacity / LogStorageCapacity | 40 / 40 | 24 / 21 |
| LargePlankStorageCapacity / LargeLogStorageCapacity | 200 / 200 | 60 / 60 |
| StorageRadius | 20000 | 2000 (pallet radius left at 4000) |
| CozinessRange | 4000 | 2000 |

UE4SS `mods.txt`: Keybinds is off (`Keybinds : 0`); ConsoleEnabler and BPModLoader off (crash on start).

## Record folder: `Grounded\_mods-2026-11-29\`

Kept in the game folder on each PC; copies of its scripts are in [scripts/install/](scripts/install/)
(they resolve paths from their own folder, so run them from the record folder).

- Original downloads: `UE4SS-198-1.0.0.zip`, `oraxQoL-107-1.8.1.zip`, `AchievementEnabler-171.zip`,
  `AutoPickUp-216-1.0.3.bin`, `Injector-nefarius-1.5.0.zip`.
- `manifest.txt` - every installed file, plus the host-workaround notes.
- `uninstall-grounded-mods.ps1` - removes all of it (`-DryRun` to preview); ends OK/FAILED.
- `inject-ue4ss.ps1` / `.cmd` - late-injects `ue4ss\UE4SS.dll` into the running game with nefarius
  Injector v1.5.0 (`ue4ss\Injector.exe`); logs `inject-ue4ss.log`. Desktop shortcut
  "Grounded - load QoL mod (after world loads)" on the host.
- `auto-inject-ue4ss.ps1` + `auto-inject-ue4ss-hidden.vbs` - hands-free watcher: waits for the game,
  a loaded world (memory >= 3000 MB held 10 s) and the expected players (new UDP sockets), then
  injects once. `install-auto-inject.ps1` adds a Startup shortcut and a "Play Grounded (QoL)"
  desktop shortcut (`-Remove`, `-DryRun`). **Written, not yet installed on host3.**
- `backup\mod.lua.orax-1.8.1-original` - the unpatched orax script.

## Host late-injection workaround

UE4SS auto-loaded while **hosting** a multiplayer world crashes Grounded (known UE4SS-for-Grounded
issue, orax known issues; Nexus grounded/articles/10). The client is fine. So on host3:

1. `dwmapi.dll` is renamed `dwmapi.dll.disabled`, so the game starts without UE4SS.
2. Host loads the world and waits until everyone has joined.
3. Run `inject-ue4ss.cmd` (or the desktop shortcut) to load UE4SS + orax.
4. Never quit to menu and re-host in the same game process; fully quit and relaunch. A player who
   joins after injection may crash the host.

orax `mod.lua` carries a local patch (2026-11-29, around lines 1135-1156) so pallet capacity also
applies to pallets that already exist when UE4SS is injected late.

The planned own pak mod (ROADMAP) removes the need for UE4SS on the host entirely.
