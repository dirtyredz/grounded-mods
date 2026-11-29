<#
.SYNOPSIS
  Switch this PC from the Nexus mods (UE4SS + orax + Nexus paks) to our zzGroundedQoL pak set (zzGroundedQoL_P + zzGroundedQoL_BP_P). Reversible.

.DESCRIPTION
  Self-contained (copy it to a PC with the two pak trios and run it there). Refuses if Grounded or the injector is
  running, if the Steam build id differs from -ExpectedBuild, or if a pak trio is missing / its hashes differ
  from -PakDir\SHA256SUMS-style check (compared to a hash list built from -PakDir at copy time).
  MOVES (never deletes) into Grounded\_mods-2026-11-29\nexus-disabled\ : Win64\dwmapi.dll(.off/.disabled),
  Win64\ue4ss\, and (the pak-only mods AutoPickUp_P and zAchievementEnabler_P stay in place). Then copies both pak trios
  into Paks and verifies hashes. Removes the host desktop shortcuts for late injection / auto-inject, moving them
  into nexus-disabled\shortcuts. Writes nexus-disabled\restore.ps1 which reverses all of it.
  Ends "OK (exit 0)" or "FAILED (exit N)". Exit: 0 ok, 1 prerequisite refused, 2 failure.

.PARAMETER PakDir
  Folder holding zzGroundedQoL_P.* and zzGroundedQoL_BP_P.* ({pak,ucas,utoc} each) (default: ..\..\mods\GroundedQoL\dist relative to this script, else the script's folder).
.PARAMETER DryRun
  Print the plan; touch nothing.
.PARAMETER Undo
  Run the restore instead (puts the Nexus files back, removes both our paks).
#>
[CmdletBinding()]
param(
  [string]$PakDir,
  [switch]$DryRun,
  [switch]$Undo,
  [string]$GameDir = 'C:\Program Files (x86)\Steam\steamapps\common\Grounded',
  [string]$ExpectedBuild = '18247588'
)
Set-StrictMode -Version 2.0
$ErrorActionPreference = 'Stop'
$script:code = 0
function Say([string]$m) { Write-Host $m }
function Finish([int]$c, [string]$why) {
  if ($c -eq 0) { Say "OK (exit 0) $why" } else { Say "FAILED (exit $c) $why" }
  exit $c
}

try {
  if (-not $PakDir) {
    $modDist = Join-Path $PSScriptRoot '..\..\mods\GroundedQoL\dist'
    $PakDir = if (Test-Path $modDist) { $modDist } else { $PSScriptRoot }
  }
  $win64 = Join-Path $GameDir 'Maine\Binaries\Win64'
  $paks = Join-Path $GameDir 'Maine\Content\Paks'
  $rec = Join-Path $GameDir '_mods-2026-11-29'
  $off = Join-Path $rec 'nexus-disabled'
  $pakNames = 'zzGroundedQoL_P', 'zzGroundedQoL_BP_P'
  $exts = 'pak', 'ucas', 'utoc'
  if (-not (Test-Path -LiteralPath $win64)) { Finish 1 "game folder not found: $GameDir" }

  if (Get-Process | Where-Object { $_.Name -match '^(Maine-Win64-Shipping|Injector)$' }) { Finish 1 'Grounded or Injector is running; close it first' }

  # --- Undo ---
  if ($Undo) {
    $r = Join-Path $off 'restore.ps1'
    if (-not (Test-Path -LiteralPath $r)) { Finish 1 "no restore script at $r" }
    if ($DryRun) { Say "DRY RUN: would run $r"; Finish 0 'dry run' }
    & $r
    Finish 0 'restored Nexus setup'
  }

  # --- Prerequisites ---
  $acf = Join-Path (Split-Path -Parent (Split-Path -Parent $GameDir)) 'appmanifest_962130.acf'
  $build = (Select-String -LiteralPath $acf -Pattern '"buildid"\s+"(\d+)"' | Select-Object -First 1).Matches[0].Groups[1].Value
  Say "Steam build id: $build (expected $ExpectedBuild)"
  if ($build -ne $ExpectedBuild) { Finish 1 "build mismatch: $build vs $ExpectedBuild; rebuild the pak" }
  foreach ($n in $pakNames) { foreach ($e in $exts) { if (-not (Test-Path -LiteralPath (Join-Path $PakDir "$n.$e"))) { Finish 1 "missing $n.$e in $PakDir" } } }
  if (Test-Path -LiteralPath (Join-Path $off 'restore.ps1')) { Finish 1 "already switched ($off exists); use -Undo first" }

  # --- Plan ---
  $moves = New-Object System.Collections.Generic.List[object]   # @{From; To}
  foreach ($n in 'dwmapi.dll', 'dwmapi.dll.off', 'dwmapi.dll.disabled', 'ue4ss') {
    $p = Join-Path $win64 $n
    if (Test-Path -LiteralPath $p) { $moves.Add(@{ From = $p; To = (Join-Path $off "Win64\$n") }) }
  }
  # Pak-only mods (AutoPickUp_P, zAchievementEnabler_P) stay in place: they need no UE4SS.
  $desk = @([Environment]::GetFolderPath('Desktop'), [Environment]::GetFolderPath('CommonDesktopDirectory'), [Environment]::GetFolderPath('Startup'), [Environment]::GetFolderPath('CommonStartup')) | Where-Object { $_ -and (Test-Path -LiteralPath $_) }
  foreach ($d in $desk) {
    Get-ChildItem -LiteralPath $d -Filter *.lnk -ErrorAction SilentlyContinue | Where-Object { $_.Name -match 'QoL|Grounded - load|Play Grounded' } | ForEach-Object {
      $moves.Add(@{ From = $_.FullName; To = (Join-Path $off ("shortcuts\" + ($d -replace '[:\\ ]', '_') + "\" + $_.Name)) })
    }
  }
  foreach ($m in $moves) { Say "MOVE $($m.From)`n  -> $($m.To)" }
  foreach ($n in $pakNames) { foreach ($e in $exts) { Say "COPY $PakDir\$n.$e -> $paks" } }
  if ($DryRun) { Finish 0 'dry run, nothing touched' }

  # --- Execute ---
  New-Item -ItemType Directory -Path $off -Force | Out-Null
  $done = New-Object System.Collections.Generic.List[object]
  foreach ($m in $moves) {
    New-Item -ItemType Directory -Path (Split-Path -Parent $m.To) -Force | Out-Null
    Move-Item -LiteralPath $m.From -Destination $m.To
    $done.Add($m)
  }
  foreach ($n in $pakNames) { foreach ($e in $exts) { Copy-Item -LiteralPath (Join-Path $PakDir "$n.$e") -Destination (Join-Path $paks "$n.$e") -Force } }

  # --- Restore script ---
  $lines = @('# Restore the Nexus setup: removes zzGroundedQoL_P and zzGroundedQoL_BP_P and moves everything back. Generated by switch-to-pak.ps1.', '$ErrorActionPreference = ''Stop''',
    'if (Get-Process | Where-Object { $_.Name -eq ''Maine-Win64-Shipping'' }) { Write-Host ''FAILED (exit 1) Grounded is running''; exit 1 }')
  foreach ($n in $pakNames) { foreach ($e in $exts) { $lines += "Remove-Item -LiteralPath '$(Join-Path $paks "$n.$e")' -Force -ErrorAction SilentlyContinue" } }
  foreach ($m in $done) {
    $lines += "New-Item -ItemType Directory -Path '$(Split-Path -Parent $m.From)' -Force | Out-Null"
    $lines += "Move-Item -LiteralPath '$($m.To)' -Destination '$($m.From)'"
  }
  $lines += 'Write-Host ''OK (exit 0) Nexus setup restored'''
  Set-Content -LiteralPath (Join-Path $off 'restore.ps1') -Value $lines -Encoding UTF8

  # --- Verify ---
  foreach ($n in $pakNames) { foreach ($e in $exts) {
    $a = (Get-FileHash -LiteralPath (Join-Path $PakDir "$n.$e") -Algorithm SHA256).Hash
    $b = (Get-FileHash -LiteralPath (Join-Path $paks "$n.$e") -Algorithm SHA256).Hash
    if ($a -ne $b) { Finish 2 "hash mismatch on $n.$e" }
    Say "HASH ok $n.$e $a"
  } }
  if (Test-Path -LiteralPath (Join-Path $win64 'dwmapi.dll')) { Finish 2 'dwmapi.dll still present' }
  if (Test-Path -LiteralPath (Join-Path $win64 'ue4ss')) { Finish 2 'ue4ss folder still present' }
  Say 'Win64:'; Get-ChildItem -LiteralPath $win64 | ForEach-Object { Say "  $($_.Name)" }
  Say 'Paks:'; Get-ChildItem -LiteralPath $paks | ForEach-Object { Say "  $($_.Name)" }
  Finish 0 "switched to $($pakNames -join ' + '); restore: $off\restore.ps1"
} catch {
  Finish 2 $_.Exception.Message
}
