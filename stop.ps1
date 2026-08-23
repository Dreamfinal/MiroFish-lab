# MiroFish-lab stopper : kills Neo4j + Backend + Frontend (leaves Ollama running)
# Usage:  powershell -ExecutionPolicy Bypass -File stop.ps1
$ErrorActionPreference = 'Continue'
$rt = Join-Path $PSScriptRoot '.runtime'
$pidFile = Join-Path $rt 'pids.json'

function Stop-Tree($procId){
  $kids = Get-CimInstance Win32_Process -Filter "ParentProcessId=$procId" -ErrorAction SilentlyContinue
  foreach($k in $kids){ Stop-Tree $k.ProcessId }
  try{ Stop-Process -Id $procId -Force -ErrorAction Stop; Write-Host "    killed PID $procId" }catch{}
}

# 1) kill recorded process trees
if(Test-Path $pidFile){
  $pids = Get-Content $pidFile -Raw | ConvertFrom-Json
  foreach($k in $pids.PSObject.Properties.Name){ Write-Host "[stop] $k (root PID $($pids.$k))"; Stop-Tree $pids.$k }
  Remove-Item $pidFile -Force
} else { Write-Host "[info] no pids.json - using port fallback" }

# 2) fallback: kill whatever still listens on our ports (NOT Ollama 11434)
foreach($port in 7687,7474,5001,3000){
  $conns = Get-NetTCPConnection -LocalPort $port -State Listen -ErrorAction SilentlyContinue
  foreach($c in $conns){ Write-Host "[port $port] owner PID $($c.OwningProcess)"; Stop-Tree $c.OwningProcess }
}
Write-Host "`n==> stopped (Ollama on 11434 left running)"
