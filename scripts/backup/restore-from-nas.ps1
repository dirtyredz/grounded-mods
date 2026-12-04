<#
.SYNOPSIS
  Copy a Grounded backup set back from the Synology NAS and verify it by size and SHA256.

.DESCRIPTION
  Usage: restore-from-nas.ps1 -Name pre-swap07 -Destination <dir> [-DryRun]
  Copies \\host2\home\Backups\Steam Game Backups\Grounded\<Name>\ into <Destination> (additive, overwrites same-named files),
  then verifies every file. Refuses while Maine-Win64-Shipping.exe runs if <Destination> is under the Steam Grounded install.
  Runs from any directory; ends OK / FAILED. Exit: 0 done (or dry run), 1 refused, 2 copy or verify failure.
#>
[CmdletBinding()]
param(
  [Parameter(Mandatory)][string]$Name,
  [Parameter(Mandatory)][string]$Destination,
  [switch]$DryRun
)
Set-StrictMode -Version 2.0
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'lib\owner-run.ps1')
. (Join-Path $PSScriptRoot 'lib\nas.ps1')
Initialize-OwnerRun 'restore-from-nas'

if ($Name -notmatch '^[\w][\w.\- ]*$') { Complete-OwnerRun 1 "Bad -Name '$Name'." }
$root = Get-NasRoot
if (-not $root) { Complete-OwnerRun 1 'NAS unreachable (\\host2\home and \\localhost\home).' }
$src = Join-Path $root $Name
if (-not (Test-Path -LiteralPath $src)) { Complete-OwnerRun 1 "No backup $src" }
$full = [System.IO.Path]::GetFullPath($Destination)
if ((Get-Process -Name 'Maine-Win64-Shipping' -ErrorAction SilentlyContinue) -and $full -match '(?i)\\steamapps\\common\\Grounded(\\|$)') {
  Complete-OwnerRun 1 'Grounded is running and Destination is inside the Steam install; close the game first.'
}
Write-Log "Restore '$Name': $src -> $full ($(if ($DryRun) { 'dry run' } else { 'execute' }))"
if ($DryRun) { Write-Log "DRY RUN: would copy $(Get-TreeSize $src) bytes and verify size+SHA256."; Complete-OwnerRun 0 }
New-Item -ItemType Directory -Path $full -Force | Out-Null
if (-not (Copy-ToDir $src $full)) { Complete-OwnerRun 2 'robocopy failed.' }
$bad = @(Compare-Trees $src $full)
if ($bad.Count) { $bad | ForEach-Object { Write-Log $_ }; Complete-OwnerRun 2 "$($bad.Count) mismatch(es)." }
Complete-OwnerRun 0
