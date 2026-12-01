<#
.SYNOPSIS
  Waits for Grounded to exit, then moves the Crosshair pak trio out of Paks into a backup folder (never deletes).
.DESCRIPTION
  Crosshair is a host3-only cosmetic (per-client) exception to the "same mods everywhere" rule.
  -DryRun prints the plan. Log: %TEMP%\grounded-crosshair-disable.log. Ends OK (exit 0) / FAILED (exit N).
#>
param([switch]$DryRun,
  [string]$Paks = 'C:\Program Files (x86)\Steam\steamapps\common\Grounded\Maine\Content\Paks',
  [string]$Backup = (Join-Path (Split-Path (Split-Path $PSScriptRoot -Parent) -Parent) '.tmp\paks-disabled'))
$log = Join-Path $env:TEMP 'grounded-crosshair-disable.log'
function Say($m) { Add-Content -LiteralPath $log -Value "$(Get-Date -Format s) $m"; Write-Host $m }
try {
  Say "plan: wait for Maine-Win64-Shipping to exit, move zzGroundedQoL_Crosshair_P.* from $Paks to $Backup"
  if ($DryRun) { Say 'OK (exit 0) dry run'; exit 0 }
  Wait-Process -Name Maine-Win64-Shipping -ErrorAction SilentlyContinue
  New-Item -ItemType Directory -Force -Path $Backup | Out-Null
  foreach ($e in 'pak', 'ucas', 'utoc') {
    $f = Join-Path $Paks "zzGroundedQoL_Crosshair_P.$e"
    if (Test-Path -LiteralPath $f) { Move-Item -LiteralPath $f -Destination $Backup -Force; Say "moved $e" }
  }
  Say 'OK (exit 0)'; exit 0
} catch { Say "FAILED (exit 2) $_"; exit 2 }
