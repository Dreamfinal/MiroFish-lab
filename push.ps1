# push.ps1 - push seed + prompt into MiroFish end-to-end, leaving only "Start" for the human.
#   upload+prompt -> ontology -> build graph(Neo4j) -> create sim -> prepare(agent profiles)
#   stops at "ready": open http://localhost:3000 -> project -> set rounds -> Start.
#
# ASCII-ONLY on purpose: Windows PowerShell 5.1 reads .ps1 as ANSI without a BOM, so Thai text
#   in the script breaks the parser. Keep all comments/strings English here.
#
# Needs start.ps1 up first (backend 5001 + Neo4j). Uses curl.exe for multipart (PS5.1 has no -Form).
# Usage:
#   .\push.ps1 -Seed seed\ashenvault-public-launch-en.md -PromptFile seed\ashenvault.prompt.txt -Name ashenvault-launch
#   .\push.ps1 -Seed seed\foo-en.md -Prompt "Simulate ..." -Name foo
param(
  [Parameter(Mandatory)][string]$Seed,
  [string]$Prompt,
  [string]$PromptFile,
  [string]$Name = 'mirofish-run',
  [string]$BaseUrl = 'http://localhost:5001',
  [int]$TimeoutMin = 20
)
$ErrorActionPreference = 'Stop'

if (-not (Test-Path $Seed)) { throw "seed not found: $Seed" }
$seedFull = (Resolve-Path $Seed).Path
if (-not $Prompt -and -not $PromptFile) { throw "need -Prompt or -PromptFile" }

function Post-Json($path, $obj) {
  $r = Invoke-RestMethod "$BaseUrl$path" -Method Post -Body ($obj | ConvertTo-Json -Depth 6) -ContentType 'application/json' -TimeoutSec 90
  if (-not $r.success) { throw "$path -> $($r.error)" }
  return $r.data
}

# 1) upload seed + prompt -> ontology.  curl -F "name=<file" reads the field value FROM a file,
#    which avoids all quoting/newline pain for a long prompt.
Write-Host "[1/4] upload seed + prompt -> ontology"
$reqArg = if ($PromptFile) { "simulation_requirement=<$((Resolve-Path $PromptFile).Path)" } else { "simulation_requirement=$Prompt" }
$raw = & curl.exe -s -X POST "$BaseUrl/api/graph/ontology/generate" -F "files=@$seedFull" -F $reqArg -F "project_name=$Name"
$r1 = $raw | ConvertFrom-Json
if (-not $r1.success) { throw "ontology/generate -> $($r1.error)" }
$projectId = $r1.data.project_id
Write-Host "      project_id=$projectId  entity_types=$($r1.data.ontology.entity_types.Count)"

# 2) build graph (async). poll project until graph_id appears (robust vs guessing a status string)
# ponytail: poll graph_id presence, not an exact status string; the field only fills once Neo4j build finishes
Write-Host "[2/4] build graph -> Neo4j"
Post-Json '/api/graph/build' @{ project_id = $projectId } | Out-Null
$deadline = (Get-Date).AddMinutes($TimeoutMin)
do {
  Start-Sleep 5
  $p = Invoke-RestMethod "$BaseUrl/api/graph/project/$projectId" -TimeoutSec 30
  if ("$($p.data.status)" -match 'fail|error') { throw "graph build failed: $($p.data.error)" }
  if ((Get-Date) -gt $deadline) { throw "graph build timeout ($TimeoutMin min)" }
  $gid = $p.data.graph_id
} until ($gid)
Write-Host "      graph_id=$gid"

# 3) create simulation
Write-Host "[3/4] create simulation"
$simId = (Post-Json '/api/simulation/create' @{ project_id = $projectId }).simulation_id
Write-Host "      simulation_id=$simId"

# 4) prepare (async: gen agent profiles + LLM config). poll prepare/status until ready
Write-Host "[4/4] prepare env (agent profiles + config) - takes a while"
Post-Json '/api/simulation/prepare' @{ simulation_id = $simId } | Out-Null
$deadline = (Get-Date).AddMinutes($TimeoutMin)
do {
  Start-Sleep 5
  $s = Post-Json '/api/simulation/prepare/status' @{ simulation_id = $simId }
  Write-Host "      $($s.status) $($s.progress)%"
  if ("$($s.status)" -match 'fail|error') { throw "prepare failed: $($s.message)" }
  if ((Get-Date) -gt $deadline) { throw "prepare timeout ($TimeoutMin min)" }
} until ($s.status -eq 'ready' -or $s.already_prepared -eq $true -or [int]$s.progress -ge 100)

Write-Host ""
Write-Host "==> READY. open http://localhost:3000 -> project '$Name' -> set rounds -> Start"
Write-Host "    simulation_id=$simId"
