<#
.SYNOPSIS
  Install UE4SS v4.0.0 + the Grounded game config into Win64 with NO mods enabled (host-safety experiment). Reversible with uninstall-test.ps1.

.DESCRIPTION
  Refuses (exit 1) if Maine-Win64-Shipping is running, the Steam build id differs from -ExpectedBuild,
  Win64 already has dwmapi.dll or a ue4ss folder, or either zip in -ZipDir fails its SHA256 check.
  Extracts UE4SS_v4.0.0.zip into Maine\Binaries\Win64 (dwmapi.dll + ue4ss\), overlays Grounded\{UE4SS-settings.ini,
  VTableLayout.ini,MemberVariableLayout.ini} from zCustomGameConfigs.zip into Win64\ue4ss\, forces HookInitGameState = 0,
  and sets every mod in ue4ss\Mods\mods.txt to 0 (the built-in "Keybinds : 1" line is kept).
  Never touches Paks. Writes <GameDir>\_ue4ss-test\manifest.json (pre-install Win64 listing + every added file with sha256)
  so uninstall-test.ps1 is exact. Logs to <GameDir>\_ue4ss-test\install.log (or -WorkDir in a dry run).
  Ends "OK (exit 0)" or "FAILED (exit N)". Exit: 0 ok, 1 prerequisite refused, 2 failure.
  Reminder: back up the Saved games BEFORE running this (separate owner step).

.PARAMETER ZipDir
  Folder holding UE4SS_v4.0.0.zip and zCustomGameConfigs.zip (default: ..\..\.tmp\ue4ss-v4-dl relative to this script).
.PARAMETER DryRun
  Print the plan; touch nothing in GameDir.
.PARAMETER WorkDir
  Where the log goes in a dry run (default: $env:TEMP\ue4ss-test-dryrun).
.PARAMETER TestMode
  Skip the "game running" check. Honored only when GameDir is not under 'Program Files'.
#>
[CmdletBinding()]
param(
  [string]$ZipDir,
  [switch]$DryRun,
  [string]$WorkDir,
  [switch]$TestMode,
  [string]$GameDir = 'C:\Program Files (x86)\Steam\steamapps\common\Grounded',
  [string]$ExpectedBuild = '18247588'
)
Set-StrictMode -Version 2.0
$ErrorActionPreference = 'Stop'
$script:log = $null
function Say([string]$m) { Write-Host $m; if ($script:log) { Add-Content -LiteralPath $script:log -Value $m } }
function Finish([int]$c, [string]$why) {
  if ($c -eq 0) { Say "OK (exit 0) $why" } else { Say "FAILED (exit $c) $why" }
  exit $c
}
function Get-Listing([string]$root) {
  Get-ChildItem -LiteralPath $root -Recurse -Force | ForEach-Object {
    $rel = $_.FullName.Substring($root.TrimEnd('\').Length + 1)
    if ($_.PSIsContainer) { "$rel\|0|0" } else { "$rel|$($_.Length)|$($_.LastWriteTimeUtc.Ticks)" }
  }
}

try {
  Add-Type -AssemblyName System.IO.Compression.FileSystem
  if (-not $ZipDir) { $ZipDir = Join-Path $PSScriptRoot '..\..\.tmp\ue4ss-v4-dl' }
  if (-not $WorkDir) { $WorkDir = Join-Path $env:TEMP 'ue4ss-test-dryrun' }
  $win64 = Join-Path $GameDir 'Maine\Binaries\Win64'
  $rec = Join-Path $GameDir '_ue4ss-test'
  $zipMain = Join-Path $ZipDir 'UE4SS_v4.0.0.zip'
  $zipCfg = Join-Path $ZipDir 'zCustomGameConfigs.zip'
  $want = @{ $zipMain = '251ad0d1381a241750e036f5918cbf2b5d7ec58ebc608cb2dd09d459d0c81e45'; $zipCfg = '1fd90a875138534cc11a7aee802bfb4b4f08e8614ff1709796fb363e2dab9c2d' }
  $cfgFiles = 'UE4SS-settings.ini', 'VTableLayout.ini', 'MemberVariableLayout.ini'

  if (-not (Test-Path -LiteralPath $win64)) { Finish 1 "game folder not found: $GameDir" }
  $dir = if ($DryRun) { $WorkDir } else { $rec }
  New-Item -ItemType Directory -Path $dir -Force | Out-Null
  $script:log = Join-Path $dir 'install.log'
  Say "install-test $(Get-Date -Format s) GameDir=$GameDir DryRun=$([bool]$DryRun)"

  # --- Prerequisites ---
  $testOk = $TestMode -and ($GameDir -notmatch 'Program Files')
  if ($TestMode -and -not $testOk) { Say 'NOTE: -TestMode ignored (GameDir is under Program Files)' }
  if (-not $testOk -and (Get-Process | Where-Object { $_.Name -eq 'Maine-Win64-Shipping' })) { Finish 1 'Grounded is running; close it first' }
  $acf = Join-Path (Split-Path -Parent (Split-Path -Parent $GameDir)) 'appmanifest_962130.acf'
  if (-not (Test-Path -LiteralPath $acf)) { Finish 1 "Steam manifest not found: $acf" }
  $build = (Select-String -LiteralPath $acf -Pattern '"buildid"\s+"(\d+)"' | Select-Object -First 1).Matches[0].Groups[1].Value
  Say "Steam build id: $build (expected $ExpectedBuild)"
  if ($build -ne $ExpectedBuild) { Finish 1 "build mismatch: $build vs $ExpectedBuild" }
  if (Test-Path -LiteralPath (Join-Path $win64 'dwmapi.dll')) { Finish 1 'Win64\dwmapi.dll already exists' }
  if (Test-Path -LiteralPath (Join-Path $win64 'ue4ss')) { Finish 1 'Win64\ue4ss already exists' }
  if (Test-Path -LiteralPath (Join-Path $rec 'manifest.json')) { Finish 1 "$rec\manifest.json exists; run uninstall-test.ps1 first" }
  foreach ($z in $want.Keys) {
    if (-not (Test-Path -LiteralPath $z)) { Finish 1 "missing $z" }
    $h = (Get-FileHash -LiteralPath $z -Algorithm SHA256).Hash.ToLower()
    if ($h -ne $want[$z]) { Finish 1 "sha256 mismatch for $z ($h)" }
    Say "HASH ok $z $h"
  }

  # --- Plan ---
  Say "PLAN extract $zipMain -> $win64 (dwmapi.dll + ue4ss\)"
  foreach ($f in $cfgFiles) { Say "PLAN overlay Grounded/$f from $zipCfg -> $win64\ue4ss\$f" }
  Say 'PLAN set HookInitGameState = 0 in ue4ss\UE4SS-settings.ini; set every mod to 0 in ue4ss\Mods\mods.txt (Keybinds kept)'
  Say "PLAN write $rec\manifest.json; Paks untouched"
  if ($DryRun) { Finish 0 'dry run, nothing touched in GameDir' }

  # --- Execute ---
  $pre = @(Get-Listing $win64)
  [IO.Compression.ZipFile]::ExtractToDirectory($zipMain, $win64)
  $ue = Join-Path $win64 'ue4ss'
  $za = [IO.Compression.ZipFile]::OpenRead($zipCfg)
  try {
    foreach ($f in $cfgFiles) {
      $e = $za.GetEntry("Grounded/$f")
      if (-not $e) { throw "Grounded/$f not in $zipCfg" }
      [IO.Compression.ZipFileExtensions]::ExtractToFile($e, (Join-Path $ue $f), $true)
    }
  } finally { $za.Dispose() }

  $ini = Join-Path $ue 'UE4SS-settings.ini'
  $txt = [IO.File]::ReadAllText($ini)
  if ($txt -notmatch '(?m)^\s*HookInitGameState\s*=') { throw 'HookInitGameState not found in settings' }
  $txt = [regex]::Replace($txt, '(?m)^(\s*HookInitGameState\s*=\s*)\d+', '${1}0')
  [IO.File]::WriteAllText($ini, $txt, (New-Object Text.UTF8Encoding($false)))

  $mods = Join-Path $ue 'Mods\mods.txt'
  $lines = [IO.File]::ReadAllLines($mods) | ForEach-Object {
    if ($_ -match '^\s*(?!Keybinds\b)([^;\s][^:\s]*)\s*:\s*1\b') { "$($Matches[1]) : 0" } else { $_ }
  }
  [IO.File]::WriteAllLines($mods, $lines, (New-Object Text.UTF8Encoding($false)))
  if ((Get-Content -LiteralPath $mods) -match '^\s*(?!Keybinds\b)[^;\s][^:\s]*\s*:\s*1\b') { throw 'a mod is still enabled in mods.txt' }

  # --- Manifest ---
  $added = @()
  $newFiles = @(Get-Item -LiteralPath (Join-Path $win64 'dwmapi.dll')) + @(Get-ChildItem -LiteralPath $ue -Recurse -File -Force)
  foreach ($f in $newFiles) {
    $added += [pscustomobject]@{ path = $f.FullName.Substring($win64.TrimEnd('\').Length + 1); sha256 = (Get-FileHash -LiteralPath $f.FullName -Algorithm SHA256).Hash.ToLower() }
  }
  $manifest = [pscustomobject]@{
    installedAt = (Get-Date -Format s); gameDir = $GameDir; win64 = $win64
    zipSha256 = [pscustomobject]@{ 'UE4SS_v4.0.0.zip' = $want[$zipMain]; 'zCustomGameConfigs.zip' = $want[$zipCfg] }
    modifiedPreExisting = @(); preInstallWin64 = $pre; added = $added
  }
  $manifest | ConvertTo-Json -Depth 5 | Set-Content -LiteralPath (Join-Path $rec 'manifest.json') -Encoding UTF8
  Say "Added $($added.Count) files; manifest: $rec\manifest.json"
  Say 'REMINDER: back up the Saved games (owner step) before hosting.'
  Finish 0 'UE4SS v4.0.0 installed, no mods enabled; remove with uninstall-test.ps1'
} catch {
  Finish 2 $_.Exception.Message
}
