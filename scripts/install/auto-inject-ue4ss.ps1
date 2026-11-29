<#
.SYNOPSIS
  Hands-free late injection of UE4SS (orax QoL) for the Grounded HOST.
.DESCRIPTION
  Grounded crashes when it hosts a world with UE4SS auto-loaded, so on the host UE4SS is injected late
  (see inject-ue4ss.ps1). This watcher does it without alt-tabbing:
    1. waits for Maine-Win64-Shipping.exe;
    2. waits until a world is loaded: working set >= WorldMemMB for WorldMemHoldSec;
    3. waits until ExpectedPlayers-1 others have joined, counting NEW UDP sockets the game opens after
       the world started loading (one sample, 2026-11-29: host opened a UDP socket at 01:40:45, the
       client spawned at 01:40:51); after JoinTimeoutSec it injects anyway and logs a warning;
       a player who joins AFTER injection may crash the host (orax QoL posts), so set ExpectedPlayers;
    4. waits SafetyDelaySec, then runs inject-ue4ss.ps1 once (which logs OK/FAILED);
    5. waits for the game to exit and starts over (unless -Once).
  After injection, do NOT quit to the menu and reload or re-host in the same game: hosting with UE4SS
  loaded is exactly what crashes. Fully quit Grounded and relaunch; the watcher re-arms on the new launch.
  Grounded writes no Maine.log in this build, so the signals are memory and sockets. Every sample that
  matters is written to auto-inject-ue4ss.log so the thresholds can be tuned.
  Started hidden at logon by the Startup-folder shortcut (no elevation), or by "Play Grounded (QoL)".
.PARAMETER Once        Handle one game session, then exit (used by the Play shortcut).
.PARAMETER LaunchGame  Start Grounded through Steam first (steam://rungameid/962130).
.PARAMETER DryRun      Watch and log, but do not inject.
#>
param(
    [switch]$Once,
    [switch]$LaunchGame,
    [switch]$DryRun,
    [int]$WorldMemMB = 3000,
    [int]$WorldMemHoldSec = 10,
    [int]$ExpectedPlayers = 2,   # host included; 1 = solo (inject right after the world loads)
    [int]$JoinTimeoutSec = 180,
    [int]$SafetyDelaySec = 15,
    [int]$PollSec = 3,
    [string]$ProcessName = 'Maine-Win64-Shipping'
)

$ErrorActionPreference = 'Stop'
$here   = Split-Path -Parent $MyInvocation.MyCommand.Path
$inject = Join-Path $here 'inject-ue4ss.ps1'
$log    = Join-Path $here 'auto-inject-ue4ss.log'
$lock   = Join-Path $env:TEMP 'grounded-auto-inject.lock'
$name   = $ProcessName

function Write-Log([string]$msg) {
    $line = '{0} {1}' -f (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'), $msg
    Write-Host $line
    Add-Content -Path $log -Value $line
}

function Get-Game { Get-Process -Name $name -ErrorAction SilentlyContinue | Select-Object -First 1 }

function Get-UdpSince([int]$procId, [datetime]$since) {
    @(Get-NetUDPEndpoint -OwningProcess $procId -ErrorAction SilentlyContinue |
        Where-Object { $_.CreationTime -gt $since })
}

function Wait-Session {
    # Returns $true when injection should happen, $false if the game exited first.
    $proc = $null
    while (-not $proc) { $proc = Get-Game; if (-not $proc) { Start-Sleep -Seconds $PollSec } }
    Write-Log "Grounded started (PID $($proc.Id) at $($proc.StartTime))"

    if ($proc.Modules | Where-Object { $_.ModuleName -ieq 'UE4SS.dll' }) {
        Write-Log 'UE4SS already loaded in this session; nothing to do.'; return $false
    }

    # 2. world loaded
    $heldSince = $null; $lastSample = [datetime]::MinValue
    while ($true) {
        $proc.Refresh()
        if ($proc.HasExited) { Write-Log 'Game exited before a world loaded.'; return $false }
        $mb = [int]($proc.WorkingSet64 / 1MB)
        if ($mb -ge $WorldMemMB) {
            if (-not $heldSince) { $heldSince = Get-Date; Write-Log "Memory $mb MB >= $WorldMemMB MB" }
            if (((Get-Date) - $heldSince).TotalSeconds -ge $WorldMemHoldSec) { break }
        } else { $heldSince = $null }
        if (((Get-Date) - $lastSample).TotalSeconds -ge 30) {
            $udp = @(Get-NetUDPEndpoint -OwningProcess $proc.Id -ErrorAction SilentlyContinue).Count
            Write-Log "  sample: memory $mb MB, UDP sockets $udp"; $lastSample = Get-Date
        }
        Start-Sleep -Seconds $PollSec
    }
    $worldAt = $heldSince   # count join sockets from when the game first used world-sized memory
    $need = [Math]::Max(0, $ExpectedPlayers - 1)
    Write-Log "World loaded (memory $([int]($proc.WorkingSet64 / 1MB)) MB). Waiting up to $JoinTimeoutSec s for $need other player(s)."

    # 3. expected players joined (one new UDP socket per joining player), or timeout
    $seen = 0
    while ($need -gt 0) {
        $proc.Refresh()
        if ($proc.HasExited) { Write-Log 'Game exited before injection.'; return $false }
        $new = Get-UdpSince $proc.Id $worldAt
        if ($new.Count -ne $seen) {
            $seen = $new.Count
            Write-Log ("Join signal {0}/{1}: new UDP socket(s) {2}" -f $seen, $need, (($new | ForEach-Object { "$($_.LocalPort)@$($_.CreationTime.ToString('HH:mm:ss'))" }) -join ', '))
        }
        if ($seen -ge $need) { break }
        if (((Get-Date) - $worldAt).TotalSeconds -ge $JoinTimeoutSec) {
            Write-Log "Timeout: saw $seen of $need join(s) in $JoinTimeoutSec s; injecting anyway. A player joining AFTER injection may crash the host."
            break
        }
        Start-Sleep -Seconds $PollSec
    }

    # 4. safety delay
    Start-Sleep -Seconds $SafetyDelaySec
    $proc.Refresh()
    if ($proc.HasExited) { Write-Log 'Game exited during the safety delay.'; return $false }
    return $true
}

try {
    # Launch first, so the Play shortcut still starts the game when the logon watcher already runs.
    if ($LaunchGame -and -not (Get-Game)) {
        if ($DryRun) { Write-Log 'DRY RUN: would start steam://rungameid/962130' }
        else { Start-Process 'steam://rungameid/962130'; Write-Log 'Asked Steam to start Grounded.' }
    }

    # Single instance: a second copy (logon watcher + Play shortcut) just exits.
    $fs = $null
    try { $fs = [IO.File]::Open($lock, 'OpenOrCreate', 'ReadWrite', 'None') }
    catch { Write-Log 'Another watcher is already running; exiting.'; Write-Host 'OK'; exit 0 }

    if (-not (Test-Path $inject)) { throw "missing $inject" }
    Write-Log ("Watcher started (Once={0} LaunchGame={1} DryRun={2} WorldMemMB={3} ExpectedPlayers={4} JoinTimeoutSec={5} SafetyDelaySec={6})" -f $Once, $LaunchGame, $DryRun, $WorldMemMB, $ExpectedPlayers, $JoinTimeoutSec, $SafetyDelaySec)

    $failed = $false
    do {
        if (Wait-Session) {
            if ($DryRun) { Write-Log 'DRY RUN: would inject UE4SS now.' }
            else {
                & powershell -NoProfile -ExecutionPolicy Bypass -File $inject | Out-Null
                if ($LASTEXITCODE -eq 0) { Write-Log 'Injection OK (details in inject-ue4ss.log).' }
                else { Write-Log 'Injection FAILED (details in inject-ue4ss.log).'; $failed = $true }
            }
        }
        $p = Get-Game
        if ($p) { Write-Log 'Waiting for Grounded to close.'; $p.WaitForExit() ; Write-Log 'Grounded closed.' }
    } while (-not $Once)

    if ($failed) { Write-Host 'FAILED'; exit 1 }
    Write-Host 'OK'; exit 0
}
catch {
    Write-Log "ERROR: $($_.Exception.Message)"
    Write-Host 'FAILED'
    exit 1
}
finally { if ($fs) { $fs.Dispose() } }
