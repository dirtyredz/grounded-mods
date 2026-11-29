<#
.SYNOPSIS
  Loads UE4SS (and so orax QoL) into a Grounded that is already running a world.
.DESCRIPTION
  Hosting a multiplayer world with UE4SS auto-loaded (dwmapi.dll) crashes Grounded; this is a known
  UE4SS-for-Grounded bug (orax QoL known issues; Nexus grounded/articles/10). The author's workaround is
  to start the game WITHOUT dwmapi.dll, load the world, wait until everyone has joined, then inject
  UE4SS.dll. This script does that injection with nefarius Injector v1.5.0.
  Run it after the world has loaded and all players are in. Logs to inject-ue4ss.log next to this file.
.PARAMETER DryRun
  Only report what would happen.
#>
param([switch]$DryRun)

$ErrorActionPreference = 'Stop'
$here    = Split-Path -Parent $MyInvocation.MyCommand.Path
$win64   = Join-Path (Split-Path -Parent $here) 'Maine\Binaries\Win64'
$ue4ss   = Join-Path $win64 'ue4ss'
$dll     = Join-Path $ue4ss 'UE4SS.dll'
$inj     = Join-Path $ue4ss 'Injector.exe'
$log     = Join-Path $here 'inject-ue4ss.log'
$ue4Log  = Join-Path $ue4ss 'UE4SS.log'

function Write-Log([string]$msg) {
    $line = '{0} {1}' -f (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'), $msg
    Write-Host $line
    Add-Content -Path $log -Value $line
}

try {
    foreach ($p in @($dll, $inj)) { if (-not (Test-Path $p)) { throw "missing $p" } }
    if (Test-Path (Join-Path $win64 'dwmapi.dll')) {
        Write-Log 'WARNING: dwmapi.dll is active, so UE4SS already auto-loads. Nothing to inject.'
    }
    $proc = Get-Process -Name 'Maine-Win64-Shipping' -ErrorAction SilentlyContinue | Select-Object -First 1
    if (-not $proc) { throw 'Grounded is not running. Start it, load the world, wait for everyone to join, then run this again.' }
    $loaded = $proc.Modules | Where-Object { $_.ModuleName -ieq 'UE4SS.dll' }
    if ($loaded) { Write-Log "UE4SS is already loaded in PID $($proc.Id)."; Write-Host 'OK'; exit 0 }

    if ($DryRun) { Write-Log "DRY RUN: would run `"$inj`" -p $($proc.Id) -i `"$dll`""; Write-Host 'OK'; exit 0 }

    if (Test-Path $ue4Log) { Move-Item -Force $ue4Log "$ue4Log.prev" }
    Write-Log "Injecting UE4SS into Grounded PID $($proc.Id)"
    & $inj -p $proc.Id -i $dll 2>&1 | ForEach-Object { Write-Log "  $_" }
    if ($LASTEXITCODE -ne 0) { throw "Injector exit code $LASTEXITCODE" }

    # Wait for the QoL mod to report in UE4SS.log (the log is rewritten on injection).
    $deadline = (Get-Date).AddSeconds(20)
    $ok = $false
    while ((Get-Date) -lt $deadline) {
        Start-Sleep -Seconds 2
        if ((Test-Path $ue4Log) -and (Select-String -Path $ue4Log -Pattern 'oraxQoLMod init' -Quiet)) { $ok = $true; break }
    }
    if (-not $ok) { throw 'UE4SS injected but oraxQoLMod did not report init within 20 s; check ue4ss\UE4SS.log' }
    Select-String -Path $ue4Log -Pattern 'oraxQoLMod|Error' | Select-Object -Last 8 | ForEach-Object { Write-Log "  $($_.Line)" }
    Write-Log 'orax QoL loaded.'
    Write-Host 'OK'
    exit 0
}
catch {
    Write-Log "ERROR: $($_.Exception.Message)"
    Write-Host 'FAILED'
    exit 1
}
