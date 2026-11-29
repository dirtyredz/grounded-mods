<#
.SYNOPSIS
  Remove exactly what install-test.ps1 added (UE4SS v4.0.0 test install) and verify Win64 is back to its pre-install state.

.DESCRIPTION
  Refuses (exit 1) if Maine-Win64-Shipping is running, there is no manifest, or any manifest file was changed since
  install (hash mismatch; override with -Force). Files under Win64\ue4ss that are not in the manifest (UE4SS.log, caches,
  dumps) are runtime output and are removed with the folder; nothing outside Win64\ue4ss and dwmapi.dll is touched.
  Then verifies the Win64 listing equals the pre-install listing in the manifest, and moves manifest + logs to
  <GameDir>\_ue4ss-test\done-<timestamp>. Never touches Paks.
  Ends "OK (exit 0)" or "FAILED (exit N)". Exit: 0 ok, 1 prerequisite refused, 2 failure.

.PARAMETER DryRun
  Print the plan; touch nothing in GameDir.
.PARAMETER WorkDir
  Where the log goes in a dry run (default: $env:TEMP\ue4ss-test-dryrun).
.PARAMETER Force
  Remove files whose hash no longer matches the manifest.
.PARAMETER TestMode
  Skip the "game running" check. Honored only when GameDir is not under 'Program Files'.
#>
[CmdletBinding()]
param(
  [switch]$DryRun,
  [string]$WorkDir,
  [switch]$Force,
  [switch]$TestMode,
  [string]$GameDir = 'C:\Program Files (x86)\Steam\steamapps\common\Grounded'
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
  if (-not $WorkDir) { $WorkDir = Join-Path $env:TEMP 'ue4ss-test-dryrun' }
  $win64 = Join-Path $GameDir 'Maine\Binaries\Win64'
  $rec = Join-Path $GameDir '_ue4ss-test'
  $mf = Join-Path $rec 'manifest.json'
  if (-not (Test-Path -LiteralPath $win64)) { Finish 1 "game folder not found: $GameDir" }
  $dir = if ($DryRun) { $WorkDir } else { $rec }
  if (-not $DryRun -and -not (Test-Path -LiteralPath $mf)) { Write-Host "FAILED (exit 1) no manifest at $mf"; exit 1 }
  New-Item -ItemType Directory -Path $dir -Force | Out-Null
  $script:log = Join-Path $dir 'uninstall.log'
  Say "uninstall-test $(Get-Date -Format s) GameDir=$GameDir DryRun=$([bool]$DryRun)"

  $testOk = $TestMode -and ($GameDir -notmatch 'Program Files')
  if ($TestMode -and -not $testOk) { Say 'NOTE: -TestMode ignored (GameDir is under Program Files)' }
  if (-not $testOk -and (Get-Process | Where-Object { $_.Name -eq 'Maine-Win64-Shipping' })) { Finish 1 'Grounded is running; close it first' }
  if (-not (Test-Path -LiteralPath $mf)) { Finish 1 "no manifest at $mf" }
  $m = Get-Content -LiteralPath $mf -Raw | ConvertFrom-Json

  # --- Plan / hash check ---
  $bad = @()
  foreach ($a in $m.added) {
    $p = Join-Path $win64 $a.path
    if (-not (Test-Path -LiteralPath $p)) { Say "MISSING (already gone) $($a.path)"; continue }
    if ((Get-FileHash -LiteralPath $p -Algorithm SHA256).Hash.ToLower() -ne $a.sha256) { $bad += $a.path; Say "CHANGED since install: $($a.path)" }
  }
  if ($bad.Count -gt 0 -and -not $Force) { Finish 1 "$($bad.Count) file(s) changed since install; re-run with -Force to remove anyway" }
  $known = @{}; foreach ($a in $m.added) { $known[$a.path.ToLower()] = 1 }
  $ue = Join-Path $win64 'ue4ss'
  if (Test-Path -LiteralPath $ue) {
    Get-ChildItem -LiteralPath $ue -Recurse -File -Force | ForEach-Object {
      $rel = $_.FullName.Substring($win64.TrimEnd('\').Length + 1)
      if (-not $known.ContainsKey($rel.ToLower())) { Say "RUNTIME output (will be removed): $rel" }
    }
  }
  Say "PLAN remove $win64\dwmapi.dll and $ue ($($m.added.Count) manifest files + runtime output)"
  Say "PLAN verify Win64 listing equals pre-install listing; move manifest + logs to $rec\done-<timestamp>; Paks untouched"
  if ($DryRun) { Finish 0 'dry run, nothing touched in GameDir' }

  # --- Execute ---
  $dll = Join-Path $win64 'dwmapi.dll'
  if (Test-Path -LiteralPath $dll) { Remove-Item -LiteralPath $dll -Force }
  if (Test-Path -LiteralPath $ue) { Remove-Item -LiteralPath $ue -Recurse -Force }

  # --- Verify ---
  $now = @(Get-Listing $win64)
  $diff = @(Compare-Object @($m.preInstallWin64) $now)
  if ($diff.Count -gt 0) {
    $diff | ForEach-Object { Say "DIFF $($_.SideIndicator) $($_.InputObject)" }
    Finish 2 'Win64 does not match its pre-install listing (see DIFF lines)'
  }
  Say "Win64 matches pre-install listing ($($now.Count) entries)"
  $done = Join-Path $rec ('done-' + (Get-Date -Format 'yyyyMMdd-HHmmss'))
  New-Item -ItemType Directory -Path $done | Out-Null
  Move-Item -LiteralPath $mf -Destination $done
  Get-ChildItem -LiteralPath $rec -File | Move-Item -Destination $done
  Finish 0 "UE4SS test install removed; record in $done"
} catch {
  Finish 2 $_.Exception.Message
}
