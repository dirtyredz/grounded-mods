# TOOLS - the pak toolchain

Binaries are **never committed** (`.gitignore` blocks `*.exe`, `*.dll`, `*.zip`, `tools/bin/`).
Put them in `C:\Tools\grounded\` (shared, per the machines rule) or `tools/bin/` in this checkout
(ignored). Scripts take the tool paths as parameters; default to `C:\Tools\grounded\`.

| Tool | Version used | Source | Verify |
|---|---|---|---|
| retoc | v0.1.5 | https://github.com/trumank/retoc/releases (asset `retoc_cli-x86_64-pc-windows-msvc.zip`) | zip sha256 `cc036b06ad3bdcf7003690b00d82719980c374e48a95bf0654f9959148d263aa` |
| UAssetGUI | v1.1.0 | https://github.com/atenfyr/UAssetGUI/releases (`UAssetGUI.exe`) | needs .NET 8 runtime (installed on host7) |
| Node | 22.x | already on host7 | runs `tools/pak/*.js` |

Fetch (PowerShell, from anywhere):

```powershell
$d = 'C:\Tools\grounded'; New-Item -ItemType Directory -Force $d | Out-Null
gh release download v0.1.5 -R trumank/retoc -p 'retoc_cli-x86_64-pc-windows-msvc.zip' -D $d
(Get-FileHash "$d\retoc_cli-x86_64-pc-windows-msvc.zip" -Algorithm SHA256).Hash   # compare with the table
Expand-Archive "$d\retoc_cli-x86_64-pc-windows-msvc.zip" $d -Force
gh release download v1.1.0 -R atenfyr/UAssetGUI -p 'UAssetGUI.exe' -D $d
```

The 2026-11-29 feasibility copies still sit in the Skippy scratch folder
`~\projects\skippy\research\grounded-tools\` (`retoc/`, `uassetgui/`, plus extracted
`legacy/` and `json/` assets). Treat that as scratch, not a home; the build script should not
point there.

`scripts/pak/build-groundedqol.ps1` takes `-ToolsDir` (default `C:Toolsgrounded`) and `-GameDir`; it never points at the scratch folder.

Not used (yet): FModel (browse assets), UEcastoc / Grounded Mod Manager (Nexus 85) as repack
alternatives; no `.usmap` is needed (see GOTCHAS).
