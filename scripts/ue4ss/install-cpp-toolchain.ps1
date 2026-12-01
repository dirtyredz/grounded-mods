<#
.SYNOPSIS
  Installs the UE4SS v4 C++ mod toolchain on host7 via winget: VS 2022 Build Tools (C++ workload), CMake, Rust.
.DESCRIPTION
  Skips anything already present. -DryRun prints the plan. Log: %TEMP%\grounded-cpp-toolchain.log.
  Ends "OK (exit 0)" or "FAILED (exit N)". May raise a UAC prompt (VS Build Tools installer).
#>
param([switch]$DryRun)
$ErrorActionPreference = 'Continue'
$log = Join-Path $env:TEMP 'grounded-cpp-toolchain.log'
function Say($m) { $l = "$(Get-Date -Format HH:mm:ss) $m"; Write-Host $l; Add-Content -LiteralPath $log -Value $l }
Set-Content -LiteralPath $log -Value ''
try {
  $vsOk = Test-Path "${env:ProgramFiles(x86)}\Microsoft Visual Studio\Installer\vswhere.exe"
  $items = @()
  if (-not $vsOk) { $items += @{ n = 'VS Build Tools 2022'; a = @('install','--id','Microsoft.VisualStudio.2022.BuildTools','-e','--silent','--accept-package-agreements','--accept-source-agreements','--override','--wait --quiet --norestart --add Microsoft.VisualStudio.Workload.VCTools --includeRecommended') } }
  if (-not (Get-Command cmake -ErrorAction SilentlyContinue)) { $items += @{ n = 'CMake'; a = @('install','--id','Kitware.CMake','-e','--silent','--accept-package-agreements','--accept-source-agreements') } }
  if (-not (Get-Command rustc -ErrorAction SilentlyContinue)) { $items += @{ n = 'Rust (rustup)'; a = @('install','--id','Rustlang.Rustup','-e','--silent','--accept-package-agreements','--accept-source-agreements') } }
  if (-not $items) { Say 'Nothing to install.' }
  foreach ($i in $items) {
    Say "PLAN install $($i.n): winget $($i.a -join ' ')"
    if (-not $DryRun) { & winget @($i.a) 2>&1 | ForEach-Object { Add-Content -LiteralPath $log -Value $_ }; Say "$($i.n) winget exit $LASTEXITCODE" }
  }
  Say 'OK (exit 0)'; exit 0
} catch { Say "FAILED (exit 2) $_"; exit 2 }
