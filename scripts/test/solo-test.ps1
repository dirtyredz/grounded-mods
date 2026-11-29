<#
.SYNOPSIS
  Solo smoke test of zzGroundedQoL_P on this PC with UE4SS off: install, launch, watch the log, close, restore.

.DESCRIPTION
  Refuses if Grounded is running or a zzGroundedQoL_P triplet is already installed. Renames
  Maine\Binaries\Win64\dwmapi.dll to dwmapi.dll.off, copies dist\zzGroundedQoL_P.{pak,ucas,utoc} into
  Maine\Content\Paks, launches steam://rungameid/962130, waits for the game process, then watches
  %LOCALAPPDATA%\Maine\Saved\Logs\Maine.log for the pak mount line and fatal errors until
  -MaxMinutes elapse. Closes the game (CloseMainWindow; kill only if it ignores that for 90 s). A finally
  block always restores dwmapi.dll and removes the pak triplet.
  PASS = process stayed up, pak mount line seen, no fatal-error lines. This does not check the values
  in game: those are the owner's steps in docs/TESTING.md.
  Runs from any directory; ends "OK (exit 0)" / "FAILED (exit N)". Exit: 0 pass, 1 prerequisite, 2 test failed.

.PARAMETER DryRun
  Check prerequisites and print the plan; touch nothing.
.PARAMETER MaxMinutes
  How long to keep the game running before closing it (default 4).
.PARAMETER GameDir
  Grounded install folder.
#>
[CmdletBinding()]
param(
  [switch]$DryRun,
  [int]$MaxMinutes = 4,
  [string]$GameDir = 'C:\Program Files (x86)\Steam\steamapps\common\Grounded'
)
Set-StrictMode -Version 2.0
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot '..\lib\owner-run.ps1')
Initialize-OwnerRun 'solo-test'
Write-Log "Solo test zzGroundedQoL_P ($(if ($DryRun) { 'dry run' } else { 'execute' })). Repo: $script:RepoRoot"

$PakName = 'zzGroundedQoL_P'
$exts = 'pak', 'ucas', 'utoc'
$bin = Join-Path $GameDir 'Maine\Binaries\Win64'
$paks = Join-Path $GameDir 'Maine\Content\Paks'
$dll = Join-Path $bin 'dwmapi.dll'
$dllOff = Join-Path $bin 'dwmapi.dll.off'
$dist = Join-Path $script:RepoRoot 'dist'
$logDir = Join-Path $env:LOCALAPPDATA 'Maine\Saved\Logs'
$procName = 'Maine-Win64-Shipping'

if (Get-Process -Name $procName -ErrorAction SilentlyContinue) { Complete-OwnerRun 1 'Grounded is already running; close it first.' }
foreach ($e in $exts) {
  if (-not (Test-Path -LiteralPath (Join-Path $dist "$PakName.$e"))) { Complete-OwnerRun 1 "Missing dist\$PakName.$e (run scripts\pak\build-groundedqol.ps1)." }
  if (Test-Path -LiteralPath (Join-Path $paks "$PakName.$e")) { Complete-OwnerRun 1 "$PakName.$e is already installed in Paks; refusing to overwrite or remove it." }
}
if (Test-Path -LiteralPath $dllOff) { Complete-OwnerRun 1 "$dllOff already exists; resolve that first." }
if (-not (Test-Path -LiteralPath $dll)) { Write-Log 'dwmapi.dll not present (UE4SS already off); nothing to rename.' }

if ($DryRun) {
  Write-Log "DRY RUN: would rename $dll -> $dllOff, copy $PakName.{pak,ucas,utoc} to $paks, launch steam://rungameid/962130,"
  Write-Log "DRY RUN: watch $logDir\Maine.log for '$PakName' and fatal errors for up to $MaxMinutes min, close the game, then restore."
  Complete-OwnerRun 0
}

$result = $null
$dllMoved = $false
$copied = @()
try {
  if (Test-Path -LiteralPath $dll) { Rename-Item -LiteralPath $dll -NewName 'dwmapi.dll.off'; $dllMoved = $true; Write-Log 'UE4SS off: dwmapi.dll renamed.' }
  foreach ($e in $exts) { Copy-Item -LiteralPath (Join-Path $dist "$PakName.$e") $paks; $copied += (Join-Path $paks "$PakName.$e") }
  Write-Log "Pak installed to $paks"

  $launchedAt = Get-Date
  Start-Process 'steam://rungameid/962130'
  Write-Log 'Launched via Steam; waiting for the game process (up to 3 min).'
  $proc = $null
  for ($i = 0; $i -lt 36 -and -not $proc; $i++) {
    Start-Sleep -Seconds 5
    $proc = Get-Process -Name $procName -ErrorAction SilentlyContinue | Select-Object -First 1
  }
  if (-not $proc) { throw 'Game process never started.' }
  Write-Log "Game process up (PID $($proc.Id))."

  $deadline = $launchedAt.AddMinutes($MaxMinutes)
  $mounted = $false; $fatal = $null; $crashed = $false; $log = $null
  while ((Get-Date) -lt $deadline) {
    Start-Sleep -Seconds 5
    if (-not (Get-Process -Id $proc.Id -ErrorAction SilentlyContinue)) { $crashed = $true; break }
    $log = Get-ChildItem -LiteralPath $logDir -Filter 'Maine*.log' -ErrorAction SilentlyContinue |
      Where-Object { $_.LastWriteTime -gt $launchedAt } | Sort-Object LastWriteTime -Descending | Select-Object -First 1
    if (-not $log) { continue }
    $text = (Get-Content -LiteralPath $log.FullName -ErrorAction SilentlyContinue) -join "`n"
    if (-not $mounted -and $text -match $PakName) { $mounted = $true; Write-Log "Pak mount line seen in $($log.Name)." }
    if ($text -match '(?m)^.*(Fatal error|Assertion failed|Unhandled Exception|Failed to mount).*$') { $fatal = $Matches[0]; break }
  }
  Write-Log ("Watch ended: crashed={0} mounted={1} fatal={2} uptime={3:N0}s" -f $crashed, $mounted, $fatal, ((Get-Date) - $launchedAt).TotalSeconds)
  if ($log) { Write-Log "Log tail ($($log.FullName)):"; Get-Content -LiteralPath $log.FullName -Tail 15 | ForEach-Object { Write-Log "  $_" } }

  if (-not $crashed) {
    $p = Get-Process -Id $proc.Id -ErrorAction SilentlyContinue
    if ($p) {
      Write-Log 'Closing the game (CloseMainWindow).'
      [void]$p.CloseMainWindow()
      if (-not $p.WaitForExit(90000)) { Write-Log 'Game ignored CloseMainWindow for 90 s; killing it.'; $p.Kill(); [void]$p.WaitForExit(15000) }
    }
  }
  if ($crashed) { $result = 'game exited early (crash?)' }
  elseif ($fatal) { $result = "fatal log line: $fatal" }
  elseif (-not $mounted) { $result = "no '$PakName' line found in the game log" }
} catch {
  $result = "error: $($_.Exception.Message)"
} finally {
  foreach ($f in $copied) { Remove-Item -LiteralPath $f -Force -ErrorAction SilentlyContinue }
  if ($dllMoved -and (Test-Path -LiteralPath $dllOff)) { Rename-Item -LiteralPath $dllOff -NewName 'dwmapi.dll' -ErrorAction SilentlyContinue }
  $stillThere = @($copied | Where-Object { Test-Path -LiteralPath $_ })
  Write-Log ("Restore: dwmapi.dll present={0}; leftover pak files={1}" -f (Test-Path -LiteralPath $dll), $stillThere.Count)
}
if ($result) { Complete-OwnerRun 2 $result }
Write-Log 'PASS: pak mounted, no fatal lines, game closed.'
Complete-OwnerRun 0
