# MiroFish-lab cleaner : wipe Neo4j graph + uploads → factory-fresh
# Usage:  powershell -ExecutionPolicy Bypass -File clean.ps1
# Needs Neo4j running (start.ps1 first). Leaves Ollama + models untouched.
$ErrorActionPreference = 'Continue'
$lab = $PSScriptRoot

# 1) wipe every node/relationship in Neo4j via the HTTP API (port 7474)
# ponytail: HTTP not cypher-shell — the bundled JDK isn't on PATH, so cypher-shell.bat silently
#   failed with 'java not recognized' yet still printed "emptied" (graph never wiped -> stale-graph
#   hallucination on the next run). HTTP needs no java. DETACH DELETE all-at-once is fine for PoC size.
if((Test-NetConnection 127.0.0.1 -Port 7474 -WarningAction SilentlyContinue).TcpTestSucceeded){
  Write-Host "[..] wiping Neo4j graph"
  $auth = [Convert]::ToBase64String([Text.Encoding]::ASCII.GetBytes("neo4j:mirofish"))
  $headers = @{ Authorization = "Basic $auth"; "Content-Type" = "application/json" }
  $body = @{ statements = @(@{ statement = "MATCH (n) DETACH DELETE n" }) } | ConvertTo-Json -Depth 5
  try {
    $r = Invoke-RestMethod "http://localhost:7474/db/neo4j/tx/commit" -Method Post -Headers $headers -Body $body -TimeoutSec 60
    if($r.errors.Count -eq 0){ Write-Host "[ok] Neo4j emptied" }
    else { Write-Host "[!!] Neo4j wipe FAILED:" ($r.errors | ConvertTo-Json -Compress) }
  } catch { Write-Host "[!!] Neo4j wipe FAILED: $($_.Exception.Message)" }
} else { Write-Host "[!!] Neo4j not running (port 7474) - run start.ps1 first to wipe graph" }

# 2) clear uploaded projects / simulations / reports
foreach($d in 'projects','simulations','reports'){
  $p = Join-Path $lab "backend\uploads\$d"
  if(Test-Path $p){ Get-ChildItem $p -Force | Remove-Item -Recurse -Force -ErrorAction SilentlyContinue; Write-Host "[ok] cleared uploads\$d" }
}
Write-Host "`n==> clean. next run starts from zero."
