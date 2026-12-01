<#
.SYNOPSIS  Copy the log-only GroundedProbe Lua mod into an installed UE4SS (Win64\ue4ss\Mods\GroundedProbe), enabled via enabled.txt.
.DESCRIPTION  Needs install-test.ps1 run first. -Remove deletes the mod folder. uninstall-test.ps1 also removes it (runtime output). Ends OK/FAILED.
#>
[CmdletBinding()]
param([string]$ModSrc = (Join-Path $PSScriptRoot 'probe-mod'), [switch]$DryRun, [switch]$Remove,
  [string]$GameDir = 'C:\Program Files (x86)\Steam\steamapps\common\Grounded')
$ErrorActionPreference = 'Stop'
try {
  $mods = Join-Path $GameDir 'Maine\Binaries\Win64\ue4ss\Mods'
  $dst = Join-Path $mods 'GroundedProbe'
  if (-not (Test-Path -LiteralPath $mods)) { Write-Host 'FAILED (exit 1) UE4SS not installed'; exit 1 }
  if ($Remove) { Write-Host "PLAN remove $dst"; if (-not $DryRun -and (Test-Path $dst)) { Remove-Item $dst -Recurse -Force }; Write-Host 'OK (exit 0) removed'; exit 0 }
  Write-Host "PLAN copy $ModSrc -> $dst"
  if (-not $DryRun) { Copy-Item -LiteralPath $ModSrc -Destination $dst -Recurse -Force }
  Write-Host 'OK (exit 0) probe mod deployed'
} catch { Write-Host "FAILED (exit 2) $($_.Exception.Message)"; exit 2 }
