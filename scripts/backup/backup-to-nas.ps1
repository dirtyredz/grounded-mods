<#
.SYNOPSIS
  Copy changed Grounded files (paks, saves) to the Synology NAS and verify them by size and SHA256.

.DESCRIPTION
  Usage: backup-to-nas.ps1 -Name pre-swap07 -Path 'C:\...\Paks\zzGroundedQoL_P.pak','C:\...\Saved Games\Grounded' [-DryRun]
  Copies each -Path (file or folder) into \\host2\home\Backups\Steam Game Backups\Grounded\<Name>\ as a real copy
  (no hardlinks), then compares every file against its source. Additive; never deletes anything on the NAS.
  Back up changed paks and saves only, not the whole stock game. Runs from any directory; ends OK / FAILED.
  Exit: 0 done (or dry run), 1 refused (bad input / NAS unreachable), 2 copy or verify failure.
#>
[CmdletBinding()]
param(
  [Parameter(Mandatory)][string]$Name,
  [Parameter(Mandatory)][string[]]$Path,
  [switch]$DryRun
)
Set-StrictMode -Version 2.0
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'lib\owner-run.ps1')
. (Join-Path $PSScriptRoot 'lib\nas.ps1')
Initialize-OwnerRun 'backup-to-nas'

if ($Name -notmatch '^[\w][\w.\- ]*$') { Complete-OwnerRun 1 "Bad -Name '$Name' (letters, digits, . _ - space only)." }
$paths = @(Split-PathList $Path)
foreach ($p in $paths) { if (-not (Test-Path -LiteralPath $p)) { Complete-OwnerRun 1 "Path not found: $p" } }
$root = Get-NasRoot
if (-not $root) { Complete-OwnerRun 1 'NAS unreachable (\\host2\home and \\localhost\home).' }
$dest = Join-Path $root $Name
Write-Log "Backup '$Name' -> $dest ($(if ($DryRun) { 'dry run' } else { 'execute' }))"

if ($DryRun) {
  foreach ($p in $paths) { Write-Log "DRY RUN: would copy $p ($(Get-TreeSize $p) bytes) and verify size+SHA256." }
  Complete-OwnerRun 0
}
New-Item -ItemType Directory -Path $dest -Force | Out-Null
$failed = 0
foreach ($p in $paths) {
  $to = if (Test-Path -LiteralPath $p -PathType Leaf) { $dest } else { Join-Path $dest (Split-Path -Leaf $p) }
  if (-not (Copy-ToDir $p $to)) { Write-Log "copy FAILED: $p"; $failed++; continue }
  $bad = @(Compare-Trees $p $to)
  if ($bad.Count) { $bad | ForEach-Object { Write-Log $_ }; $failed++ } else { Write-Log "OK: $p" }
}
if ($failed) { Complete-OwnerRun 2 "$failed item(s) failed." }
Complete-OwnerRun 0
