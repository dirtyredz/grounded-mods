<#
.SYNOPSIS  Mirror host3's Grounded pak mods onto the kids' PCs (host6, host5), close and relaunch the game.
.DESCRIPTION
  Source of truth = host3's current Maine\Content\Paks *_P.{pak,ucas,utoc} (read-only over ssh).
  Pak-only: never installs UE4SS or any loader. Removes other *_P files on the target so the set matches exactly.
  Runs from anywhere on host7. Logs to .tmp/sync-kids-paks.log. Ends OK or FAILED.
.PARAMETER Pc       host6 and/or host5 (default both).
.PARAMETER DryRun   Report only: no close, no copy, no launch.
.PARAMETER NoLaunch Install but do not relaunch.
#>
param([string[]]$Pc = @('host6', 'host5'), [switch]$DryRun, [switch]$NoLaunch)
$ErrorActionPreference = 'Stop'
$env:PATH = 'C:\Windows\System32\OpenSSH;' + $env:PATH
$root = Split-Path (Split-Path $PSScriptRoot)
$log = Join-Path $root '.tmp\sync-kids-paks.log'
function Log($m) { $l = "$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss') $m"; Write-Host $l; Add-Content $log $l }
$ips = @{ host6 = 'localhost'; host5 = 'localhost' }
$key = "$HOME\.local-state\kids-laptop\kids-laptop-admin"
$kh = "$HOME\.local-state\kids-pcs\known_hosts"
$sshOpt = @('-i', $key, '-o', 'BatchMode=yes', '-o', "UserKnownHostsFile=$kh")
$paks = 'C:\Program Files (x86)\Steam\steamapps\common\Grounded\Maine\Content\Paks'
function Invoke-Remote($target, [string]$script) {
    $enc = [Convert]::ToBase64String([Text.Encoding]::Unicode.GetBytes($script))
    $opt = if ($target -eq 'host3') { @() } else { $sshOpt }   # host3 uses its own ~/.ssh/config
    $out = & ssh @opt $target "powershell -NoProfile -EncodedCommand $enc" 2>&1 | Where-Object { $_ -notmatch 'quantum|vulnerable|upgraded|CLIXML|<Objs' }
    $out
}
try {
    # 1. stage from host3
    $stage = Join-Path $root '.tmp\kids-paks-stage'
    Remove-Item $stage -Recurse -Force -EA SilentlyContinue; New-Item $stage -ItemType Directory | Out-Null
    $dnames = Invoke-Remote 'host3' "Get-ChildItem '$paks' -Filter '*_P.*' | % Name"
    # host3's scp subsystem is unusable; pull each file as base64 over ssh.
    foreach ($n in $dnames) {
        $b64 = Invoke-Remote 'host3' "[Convert]::ToBase64String([IO.File]::ReadAllBytes('$paks\$n'))"
        [IO.File]::WriteAllBytes((Join-Path $stage $n), [Convert]::FromBase64String(($b64 -join '')))
    }
    $files = Get-ChildItem $stage
    if (-not $files) { throw 'nothing staged from host3' }
    $want = @{}; $files | ForEach-Object { $want[$_.Name] = (Get-FileHash $_.FullName).Hash }
    # host3 hashes must match what we staged
    $dh = Invoke-Remote 'host3' "Get-ChildItem '$paks' -Filter '*_P.*' | Get-FileHash | % { `$_.Path.Split('\')[-1] + '|' + `$_.Hash }"
    foreach ($l in $dh) { $n, $h = "$l".Split('|'); if ($want[$n] -ne $h) { throw "staged $n differs from host3" } }
    Log "staged $($files.Count) files from host3: $((($want.Keys | Sort-Object) -join ', '))"

    foreach ($name in $Pc) {
        $ip = $ips[$name.ToUpper()]; if (-not $ip) { throw "unknown PC $name" }
        $t = "kids-pc-user@$ip"
        Log "== $name ($ip)"
        $before = Invoke-Remote $t "Get-ChildItem '$paks' -Filter '*_P.*' -EA SilentlyContinue | % Name; 'proc:'; Get-Process Maine-Win64-Shipping -EA SilentlyContinue | % { 'pid ' + `$_.Id + ' session ' + `$_.SessionId }; (quser) -join ';'"
        Log "before: $($before -join ' | ')"
        if ($DryRun) { Log "DRYRUN: would close game, replace *_P.* with $($want.Count) staged files, relaunch"; continue }

        # close: graceful then force
        Invoke-Remote $t "`$p = Get-Process Maine-Win64-Shipping -EA SilentlyContinue; if (`$p) { `$p | % { [void]`$_.CloseMainWindow() }; for (`$i=0;`$i -lt 20 -and (Get-Process Maine-Win64-Shipping -EA SilentlyContinue);`$i++) { Start-Sleep 1 }; Get-Process Maine-Win64-Shipping -EA SilentlyContinue | Stop-Process -Force; Start-Sleep 2 }; if (Get-Process Maine-Win64-Shipping -EA SilentlyContinue) { 'STILL RUNNING' } else { 'closed' }" | ForEach-Object { Log "close: $_" }

        # copy
        Invoke-Remote $t "Get-ChildItem '$paks' -Filter '*_P.*' | Remove-Item -Force" | Out-Null
        foreach ($f in $files) { & scp -q @sshOpt $f.FullName "${t}:`"$($paks -replace '\\','/')/$($f.Name)`"" 2>&1 | Where-Object { $_ -notmatch 'quantum|vulnerable|upgraded' } }
        $got = Invoke-Remote $t "Get-ChildItem '$paks' -Filter '*_P.*' | Get-FileHash | % { `$_.Path.Split('\')[-1] + '|' + `$_.Hash }"
        $gotMap = @{}; foreach ($l in $got) { $n, $h = "$l".Split('|'); $gotMap[$n] = $h }
        foreach ($k in $want.Keys) { if ($gotMap[$k] -ne $want[$k]) { throw "$name hash mismatch $k" } }
        if ($gotMap.Count -ne $want.Count) { throw "$name file count mismatch" }
        Log "installed + verified $($want.Count) files on $name"

        if ($NoLaunch) { continue }
        # relaunch in the kid's interactive session via a one-shot task
        $r = Invoke-Remote $t @'
$s = (quser | ? { $_ -match '\bkids\b' } | Select -First 1)
if (-not $s) { 'NO KIDS SESSION'; return }
$a = New-ScheduledTaskAction -Execute 'C:\Program Files (x86)\Steam\steam.exe' -Argument 'steam://rungameid/962130'
$pr = New-ScheduledTaskPrincipal -UserId "$env:COMPUTERNAME\kids" -LogonType Interactive
Register-ScheduledTask -TaskName 'GroundedRelaunchOnce' -Action $a -Principal $pr -Force | Out-Null
Start-ScheduledTask -TaskName 'GroundedRelaunchOnce'
for ($i=0;$i -lt 90 -and -not (Get-Process Maine-Win64-Shipping -EA SilentlyContinue);$i++) { Start-Sleep 1 }
Unregister-ScheduledTask -TaskName 'GroundedRelaunchOnce' -Confirm:$false
Get-Process Maine-Win64-Shipping -EA SilentlyContinue | % { 'running pid ' + $_.Id + ' session ' + $_.SessionId }
'done'
'@
        Log "launch: $($r -join ' | ')"
        if (-not ($r -match 'running pid')) { throw "$name game did not start" }
    }
    Log 'OK'; 'OK'
} catch { Log "FAILED: $_"; 'FAILED'; exit 1 }
