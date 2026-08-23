# watch-export.ps1 - wait until a simulation finishes (both platforms reach final round),
#   then export its posts to exports/<sim>_posts.{html,xlsx} and pop the HTML open to read.
# ASCII-ONLY (PS5.1 parses .ps1 as ANSI without a BOM). Run after start.ps1 + a sim is going.
# Usage:
#   .\watch-export.ps1            # auto-picks the newest simulation
#   .\watch-export.ps1 -Sim sim_xxxx
param([string]$Sim, [int]$TimeoutMin = 90)
$ErrorActionPreference = 'Stop'
$lab = $PSScriptRoot
$simRoot = Join-Path $lab 'backend\uploads\simulations'

if (-not $Sim) {
  $latest = Get-ChildItem $simRoot -Directory -ErrorAction SilentlyContinue | Sort-Object LastWriteTime -Desc | Select-Object -First 1
  if (-not $latest) { throw "no simulations found in $simRoot" }
  $Sim = $latest.Name
}
$stateFile = Join-Path $simRoot "$Sim\run_state.json"
Write-Host "watching $Sim (timeout ${TimeoutMin}m)..."

$deadline = (Get-Date).AddMinutes($TimeoutMin)
while ($true) {
  if (Test-Path $stateFile) {
    try { $st = Get-Content -Raw $stateFile | ConvertFrom-Json } catch { $st = $null }
    if ($st) {
      Write-Host ("  status={0} tw={1}/{3} rd={2}/{3}" -f $st.runner_status, $st.twitter_current_round, $st.reddit_current_round, $st.total_rounds)
      if (($st.runner_status -eq 'completed') -or ($st.twitter_completed -and $st.reddit_completed)) { break }
    }
  }
  if ((Get-Date) -gt $deadline) { throw "timeout (${TimeoutMin}m) waiting for $Sim" }
  Start-Sleep 15
}

Write-Host "simulation done -> exporting posts"
Push-Location (Join-Path $lab 'backend')
try { & ".\.venv\Scripts\python.exe" scripts\export_posts.py $Sim "..\exports" }
finally { Pop-Location }

$html = Join-Path $lab "exports\${Sim}_posts.html"
Start-Process $html
Write-Host "opened $html"
