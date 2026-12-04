# Shared NAS helpers for the Grounded backup scripts (dot-source after owner-run.ps1; functions only).
# Destination root: \\host2\home\Backups\Steam Game Backups\Grounded (falls back to the Tailscale IP off-LAN).
# Copies are additive (robocopy /E, never /MIR or /PURGE); nothing on the NAS is ever deleted by these scripts.

function Get-NasRoot {
  $nas = 'host2'
  try { [void][System.Net.Dns]::GetHostAddresses($nas) } catch { $nas = 'localhost' }
  $home_ = "\\$nas\home"
  if (-not (Test-Path -LiteralPath $home_)) { return $null }
  return "$home_\Backups\Steam Game Backups\Grounded"
}

function Split-PathList([string[]]$Items) {
  @($Items | ForEach-Object { $_ -split ',' } | ForEach-Object { $_.Trim() } | Where-Object { $_ })
}

# robocopy $From into $To (a directory tree, or one file when $From is a file). Returns $true on exit < 8.
function Copy-ToDir([string]$From, [string]$To) {
  if (Test-Path -LiteralPath $From -PathType Leaf) {
    $rc = Invoke-Native 'robocopy' @((Split-Path -Parent $From), $To, (Split-Path -Leaf $From), '/R:2', '/W:5', '/NP', '/NFL', '/NDL')
  } else {
    $rc = Invoke-Native 'robocopy' @($From, $To, '/E', '/R:2', '/W:5', '/NP', '/NFL', '/NDL')
  }
  return ($rc -lt 8)
}

# Every file under $Src must exist under $Dst with the same size and SHA256. Returns mismatch strings (empty = verified).
function Compare-Trees([string]$Src, [string]$Dst) {
  $bad = @()
  if (Test-Path -LiteralPath $Src -PathType Leaf) {
    $pairs = @(, @($Src, (Join-Path $Dst (Split-Path -Leaf $Src))))
  } else {
    $base = (Get-Item -LiteralPath $Src).FullName.TrimEnd('\')
    $pairs = @(Get-ChildItem -LiteralPath $Src -Recurse -File -Force | ForEach-Object {
      , @($_.FullName, (Join-Path $Dst $_.FullName.Substring($base.Length + 1)))
    })
  }
  foreach ($p in $pairs) {
    $s = $p[0]; $d = $p[1]
    if (-not (Test-Path -LiteralPath $d)) { $bad += "missing: $d"; continue }
    if ((Get-Item -LiteralPath $s).Length -ne (Get-Item -LiteralPath $d).Length) { $bad += "size differs: $d"; continue }
    if ((Get-FileHash -LiteralPath $s -Algorithm SHA256).Hash -ne (Get-FileHash -LiteralPath $d -Algorithm SHA256).Hash) { $bad += "hash differs: $d" }
  }
  Write-Log "verified $($pairs.Count) file(s) $Src -> $Dst, $($bad.Count) mismatch(es)"
  return $bad
}

function Get-TreeSize([string]$P) {
  if (Test-Path -LiteralPath $P -PathType Leaf) { return (Get-Item -LiteralPath $P).Length }
  [long](((Get-ChildItem -LiteralPath $P -Recurse -File -Force -ErrorAction SilentlyContinue) | Measure-Object Length -Sum).Sum)
}
