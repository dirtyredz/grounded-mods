<#
.SYNOPSIS  Stage the final GroundedQoL pak set (50-slot backpack) for host3, and install it when host3 is online.
.DESCRIPTION
  Default (offline, local only): copies zzGroundedQoL_P.* and zzGroundedQoL_BP_P.* from -PakDir plus install-paks.ps1
  into <root>\.tmp\host3-stage\, writes SHA256SUMS.txt, and prints the exact commands to run when host3 is up.
  It never contacts host3 without -Push.

  -Push (host3 online, the game CLOSED there): over `ssh host3` checks the game is not running and reports the
  loader state (no dwmapi.dll expected, see 07-our-setup.md), sends the staged files through ssh stdin as base64 to
  %TEMP%\qol-stage on host3, checks their hashes, then runs the staged install-paks.ps1 there (its own checks:
  game not running, build id, hash-verified copy). It touches only the six zzGroundedQoL_P / _BP_P files in Paks;
  never saves, never UE4SS, never the other paks.
  After it succeeds run scripts\install\sync-kids-paks.ps1 to mirror host3 to host6 and host5.

  Runs from anywhere (root derived from $PSScriptRoot). Log: <root>\.tmp\stage-host3.log. Ends OK or FAILED.
.PARAMETER PakDir  Folder with the final paks (default mods\GroundedQoL\dist).
.PARAMETER Push    Install on host3 now (it must be online and the game closed).
.PARAMETER DryRun  Report only: copy nothing, contact nothing.
#>
param([string]$PakDir, [switch]$Push, [switch]$DryRun)
$ErrorActionPreference = 'Stop'
$env:PATH = 'C:\Windows\System32\OpenSSH;' + $env:PATH
$root = Split-Path (Split-Path $PSScriptRoot)
$log = Join-Path $root '.tmp\stage-host3.log'
New-Item (Split-Path $log) -ItemType Directory -Force | Out-Null
function Log($m) { $l = "$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss') $m"; Write-Host $l; Add-Content $log $l }
if (-not $PakDir) { $PakDir = Join-Path $root 'mods\GroundedQoL\dist' }
$installer = Join-Path $root 'mods\GroundedQoL\scripts\install\install-paks.ps1'
$stage = Join-Path $root '.tmp\host3-stage'
$names = foreach ($b in 'zzGroundedQoL_P', 'zzGroundedQoL_BP_P') { foreach ($e in 'pak', 'ucas', 'utoc') { "$b.$e" } }
$remote = '$env:TEMP\qol-stage'

function Invoke-host3([string]$script, [string]$stdin) {
    $enc = [Convert]::ToBase64String([Text.Encoding]::Unicode.GetBytes($script))
    $cmd = "powershell -NoProfile -EncodedCommand $enc"
    $out = if ($stdin) { $stdin | & ssh host3 $cmd 2>&1 } else { & ssh host3 $cmd 2>&1 }
    $out | Where-Object { $_ -notmatch 'quantum|vulnerable|upgraded|CLIXML|<Objs' }
}

try {
    foreach ($n in $names) { if (-not (Test-Path (Join-Path $PakDir $n))) { throw "missing $n in $PakDir" } }
    if (-not (Test-Path $installer)) { throw "missing $installer" }
    $hashes = [ordered]@{}
    foreach ($n in $names) { $hashes[$n] = (Get-FileHash (Join-Path $PakDir $n) -Algorithm SHA256).Hash }
    Log "source $PakDir"; $hashes.GetEnumerator() | ForEach-Object { Log "  $($_.Key) $($_.Value)" }

    if ($DryRun) { Log "DRYRUN: would stage $($names.Count) files + install-paks.ps1 into $stage$(if ($Push) { ' and push them to host3' })"; Log 'OK'; 'OK'; return }

    Remove-Item $stage -Recurse -Force -EA SilentlyContinue; New-Item $stage -ItemType Directory | Out-Null
    foreach ($n in $names) { Copy-Item (Join-Path $PakDir $n) $stage }
    Copy-Item $installer $stage
    ($hashes.GetEnumerator() | ForEach-Object { "$($_.Value)  $($_.Key)" }) | Set-Content (Join-Path $stage 'SHA256SUMS.txt') -Encoding ascii
    Log "staged to $stage"

    if (-not $Push) {
        Log 'host3 not contacted. When it is online and Grounded is CLOSED on it, run (from this PC):'
        Log "  1. powershell -File $PSCommandPath -Push        # installs the 6 pak files on host3, hash-verified"
        Log "  2. powershell -File $(Join-Path $PSScriptRoot 'sync-kids-paks.ps1')        # mirrors host3 to host6 and host5"
        Log 'Then update 07-our-setup.md. UE4SS: host3 should have no dwmapi.dll (-Push reports it); never on the kids PCs.'
        Log 'OK'; 'OK'; return
    }

    $pre = Invoke-host3 @'
$p = Get-Process Maine-Win64-Shipping -EA SilentlyContinue
if ($p) { 'RUNNING' } else { 'closed' }
$w = 'C:\Program Files (x86)\Steam\steamapps\common\Grounded\Maine\Binaries\Win64'
'loader files: ' + ((Get-ChildItem $w -Filter 'dwmapi*' -EA SilentlyContinue | % Name) -join ',')
'paks before: ' + ((Get-ChildItem 'C:\Program Files (x86)\Steam\steamapps\common\Grounded\Maine\Content\Paks' -Filter 'zzGroundedQoL*_P.ucas' | % { $_.Name + ' ' + (Get-FileHash $_.FullName).Hash.Substring(0,12) }) -join '; ')
'@
    $pre | ForEach-Object { Log "host3: $_" }
    if ($pre -contains 'RUNNING') { throw 'Grounded is running on host3; close it first' }

    Invoke-host3 "New-Item -ItemType Directory -Force `"$remote`" | Out-Null; 'ok'" | Out-Null
    foreach ($f in Get-ChildItem $stage -File) {
        $b64 = [Convert]::ToBase64String([IO.File]::ReadAllBytes($f.FullName))
        Invoke-host3 "[IO.File]::WriteAllBytes(`"$remote\$($f.Name)`", [Convert]::FromBase64String(([Console]::In.ReadToEnd() -replace '[^A-Za-z0-9+/=]', '')))" $b64 | Out-Null
    }
    $got = Invoke-host3 "Get-ChildItem `"$remote`" -Filter 'zz*' | Get-FileHash | % { `$_.Path.Split('\')[-1] + '|' + `$_.Hash }"
    $gotMap = @{}; foreach ($l in $got) { $n, $h = "$l".Split('|'); $gotMap[$n] = $h }
    foreach ($n in $names) { if ($gotMap[$n] -ne $hashes[$n]) { throw "transfer hash mismatch $n" } }
    Log 'transfer verified'

    $res = Invoke-host3 "& powershell -NoProfile -File `"$remote\install-paks.ps1`" -PakDir `"$remote`"; 'exit ' + `$LASTEXITCODE"
    $res | ForEach-Object { Log "install: $_" }
    if (-not ($res -match 'OK \(exit 0\)')) { throw 'install-paks.ps1 on host3 did not end OK' }
    Log 'installed. Next: sync-kids-paks.ps1, then update 07-our-setup.md'
    Log 'OK'; 'OK'
} catch { Log "FAILED: $_"; 'FAILED'; exit 1 }
