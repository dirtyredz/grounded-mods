<#
.SYNOPSIS
  Installs (or with -Remove, removes) the hands-free UE4SS injection on the Grounded HOST.
.DESCRIPTION
  Adds two per-user shortcuts, no elevation, no scheduled task:
    Startup folder: "Grounded QoL auto-inject"  -> watcher runs hidden at logon and handles every session.
    Desktop:        "Play Grounded (QoL)"        -> starts Grounded via Steam and watches that one session.
  The manual "Grounded - load QoL mod (after world loads)" desktop shortcut is left as the fallback.
  Refuses to run while Grounded is running. Starts the watcher once right away (unless -NoStart).
#>
param([switch]$DryRun, [switch]$Remove, [switch]$NoStart)

$ErrorActionPreference = 'Stop'
$here    = Split-Path -Parent $MyInvocation.MyCommand.Path
$vbs     = Join-Path $here 'auto-inject-ue4ss-hidden.vbs'
$startup = Join-Path ([Environment]::GetFolderPath('Startup')) 'Grounded QoL auto-inject.lnk'
$play    = Join-Path ([Environment]::GetFolderPath('Desktop')) 'Play Grounded (QoL).lnk'
$log     = Join-Path $here 'auto-inject-ue4ss.log'

function Write-Log([string]$msg) {
    $line = '{0} [install] {1}' -f (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'), $msg
    Write-Host $line; Add-Content -Path $log -Value $line
}
function New-Shortcut([string]$path, [string]$arguments, [string]$desc) {
    $w = New-Object -ComObject WScript.Shell
    $l = $w.CreateShortcut($path)
    $l.TargetPath = "$env:WINDIR\System32\wscript.exe"
    $l.Arguments = "`"$vbs`" $arguments".Trim()
    $l.WorkingDirectory = $here
    $l.Description = $desc
    $game = Join-Path (Split-Path -Parent $here) 'Maine\Binaries\Win64\Maine-Win64-Shipping.exe'
    if (Test-Path $game) { $l.IconLocation = "$game,0" }
    $l.Save()
}

try {
    if (Get-Process -Name 'Maine-Win64-Shipping' -ErrorAction SilentlyContinue) { throw 'Grounded is running; close it first.' }
    if ($Remove) {
        foreach ($p in @($startup, $play)) {
            if (Test-Path $p) { if ($DryRun) { Write-Log "DRY RUN: would remove $p" } else { Remove-Item $p -Force; Write-Log "Removed $p" } }
        }
        Get-CimInstance Win32_Process -Filter "Name='powershell.exe'" | Where-Object { $_.CommandLine -like '*auto-inject-ue4ss.ps1*' } |
            ForEach-Object { if ($DryRun) { Write-Log "DRY RUN: would stop watcher PID $($_.ProcessId)" } else { Stop-Process -Id $_.ProcessId -Force; Write-Log "Stopped watcher PID $($_.ProcessId)" } }
        Write-Host 'OK'; exit 0
    }
    foreach ($f in @($vbs, (Join-Path $here 'auto-inject-ue4ss.ps1'), (Join-Path $here 'inject-ue4ss.ps1'))) { if (-not (Test-Path $f)) { throw "missing $f" } }
    if ($DryRun) {
        Write-Log "DRY RUN: would create $startup and $play"
        Write-Host 'OK'; exit 0
    }
    New-Shortcut $startup '' 'Watches for Grounded and loads UE4SS/orax QoL after the world loads'
    New-Shortcut $play '-Once -LaunchGame' 'Start Grounded and load orax QoL automatically after the world loads'
    Write-Log "Created $startup"
    Write-Log "Created $play"
    if (-not $NoStart) { Start-Process "$env:WINDIR\System32\wscript.exe" -ArgumentList "`"$vbs`""; Write-Log 'Started the watcher.' }
    Write-Host 'OK'; exit 0
}
catch {
    Write-Log "ERROR: $($_.Exception.Message)"
    Write-Host 'FAILED'; exit 1
}
