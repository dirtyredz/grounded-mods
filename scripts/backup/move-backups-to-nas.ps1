<#
.SYNOPSIS
  Move local Grounded backup folders to the Synology NAS: copy, verify every file, then delete the local folder.

.DESCRIPTION
  Usage: move-backups-to-nas.ps1 -Source 'D:\a\backup1','D:\a\backup2' [-DryRun]
  Each local folder is copied to \\host2\home\Backups\Steam Game Backups\Grounded\<folder name>\ and every file is
  compared by size and SHA256. Only on a fully clean verdict is the local folder removed; any mismatch keeps it.
  Never deletes anything on the NAS. Runs from any directory; ends OK / FAILED.
  Exit: 0 all moved (or dry run), 1 refused, 2 at least one folder failed (it is kept locally).
#>
[CmdletBinding()]
param(
  [Parameter(Mandatory)][string[]]$Source,
  [switch]$DryRun
)
Set-StrictMode -Version 2.0
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'lib\owner-run.ps1')
. (Join-Path $PSScriptRoot 'lib\nas.ps1')
Initialize-OwnerRun 'move-backups-to-nas'

$dirs = @(Split-PathList $Source)
foreach ($d in $dirs) { if (-not (Test-Path -LiteralPath $d -PathType Container)) { Complete-OwnerRun 1 "Not a folder: $d" } }
$root = Get-NasRoot
if (-not $root) { Complete-OwnerRun 1 'NAS unreachable (\\host2\home and \\localhost\home).' }
Write-Log "Move $($dirs.Count) folder(s) to $root ($(if ($DryRun) { 'dry run' } else { 'execute' }))"

$failed = 0
foreach ($d in $dirs) {
  $leaf = Split-Path -Leaf ([System.IO.Path]::GetFullPath($d).TrimEnd('\'))
  $to = Join-Path $root $leaf
  if ($DryRun) { Write-Log "DRY RUN: $d ($(Get-TreeSize $d) bytes) -> $to, verify, then delete local."; continue }
  New-Item -ItemType Directory -Path $to -Force | Out-Null
  if (-not (Copy-ToDir $d $to)) { Write-Log "VERDICT $d : copy FAILED, kept local"; $failed++; continue }
  $bad = @(Compare-Trees $d $to)
  if ($bad.Count) { $bad | ForEach-Object { Write-Log $_ }; Write-Log "VERDICT $d : $($bad.Count) mismatch(es), kept local"; $failed++; continue }
  Remove-Item -LiteralPath $d -Recurse -Force
  Write-Log "VERDICT $d : verified, local folder deleted"
}
if ($failed) { Complete-OwnerRun 2 "$failed folder(s) kept locally." }
Complete-OwnerRun 0
