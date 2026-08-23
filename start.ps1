# MiroFish-lab launcher : Neo4j + Backend + Frontend (Ollama checked)
# Usage:  powershell -ExecutionPolicy Bypass -File start.ps1
$ErrorActionPreference = 'Continue'
$lab  = $PSScriptRoot
$rt   = Join-Path $lab '.runtime'
$jdk  = Join-Path $rt  'jdk\jdk-21.0.11+10'
$neo  = Join-Path $rt  'neo4j\neo4j-community-5.18.0'
$logs = Join-Path $rt  'logs'
$pidFile = Join-Path $rt 'pids.json'
New-Item -ItemType Directory -Force $logs | Out-Null
$env:JAVA_HOME = $jdk

function Test-Port($p){ (Test-NetConnection 127.0.0.1 -Port $p -WarningAction SilentlyContinue).TcpTestSucceeded }
function Launch($name,$cmd){
  $out = Join-Path $logs "$name.out.log"
  $err = Join-Path $logs "$name.err.log"
  $p = Start-Process powershell -ArgumentList @('-NoProfile','-Command',$cmd) `
        -WindowStyle Hidden -PassThru -RedirectStandardOutput $out -RedirectStandardError $err
  return $p.Id
}

$pids = @{}

# --- Ollama (managed by desktop app normally; start only if down) ---
if(Test-Port 11434){ Write-Host "[ok] Ollama running (11434)" }
else { Write-Host "[..] starting Ollama"; Start-Process ollama -ArgumentList 'serve' -WindowStyle Hidden | Out-Null }

# --- Neo4j ---
if(Test-Port 7687){ Write-Host "[ok] Neo4j running (7687)" }
else { Write-Host "[..] starting Neo4j"; $pids.neo4j = Launch 'neo4j' "`$env:JAVA_HOME='$jdk'; & '$neo\bin\neo4j.bat' console" }

# --- Backend (Flask, debug off = single process) ---
if(Test-Port 5001){ Write-Host "[ok] Backend running (5001)" }
else { Write-Host "[..] starting backend"; $pids.backend = Launch 'backend' "`$env:FLASK_DEBUG='false'; & uv run --directory '$lab\backend' python run.py" }

# --- Frontend (Vite) ---
if(Test-Port 3000){ Write-Host "[ok] Frontend running (3000)" }
else { Write-Host "[..] starting frontend"; $pids.frontend = Launch 'frontend' "& npm run dev --prefix '$lab\frontend'" }

# merge with existing pids and save
if(Test-Path $pidFile){ $old = Get-Content $pidFile -Raw | ConvertFrom-Json; foreach($k in $old.PSObject.Properties.Name){ if(-not $pids.ContainsKey($k)){ $pids[$k] = $old.$k } } }
if($pids.Count -gt 0){ $pids | ConvertTo-Json | Set-Content $pidFile -Encoding ASCII }

# wait for readiness
Write-Host "`n[..] waiting for services (up to ~2 min)..."
foreach($svc in @(@{n='Neo4j';p=7687},@{n='Backend';p=5001},@{n='Frontend';p=3000})){
  $up=$false; for($i=0;$i -lt 40;$i++){ if(Test-Port $svc.p){$up=$true;break}; Start-Sleep 3 }
  $tag = if($up){'ok'}else{'!!'}; Write-Host ("[{0}] {1} ({2})" -f $tag,$svc.n,$svc.p)
}
Write-Host "`n==> Open: http://localhost:3000"
Write-Host "    Neo4j browser: http://localhost:7474  (neo4j / mirofish)"
Write-Host "    Logs: $logs"
