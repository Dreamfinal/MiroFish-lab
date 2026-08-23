# setup-worker.ps1 — ตั้งเครื่อง PC (desktop, RTX 4060) ให้เป็น Ollama worker ของ MiroFish
# รันบน "เครื่อง PC" ตัวเดียว (ไม่ใช่ laptop): powershell -ExecutionPolicy Bypass -File setup-worker.ps1
# ผลลัพธ์: Ollama เปิดรับ LAN ที่พอร์ต 11434 + โหลด qwen2.5:7b + พ่น IP ของ PC ให้เอาไปกรอกใน .env ของ laptop
# ponytail: ใช้กลไก boost-LLM ที่ MiroFish มีอยู่แล้ว — ไม่มีโค้ดใหม่ สคริปต์นี้แค่ตั้ง Ollama ให้เครื่องอื่นเรียกได้

$ErrorActionPreference = 'Stop'
$MODEL = 'qwen2.5:7b'

# 1) มี Ollama ไหม — ไม่มีก็ลงผ่าน winget
if (-not (Get-Command ollama -ErrorAction SilentlyContinue)) {
    Write-Host "[1/5] ไม่พบ Ollama — กำลังติดตั้งผ่าน winget ..." -ForegroundColor Yellow
    winget install --id Ollama.Ollama -e --accept-source-agreements --accept-package-agreements
    $env:Path += ';' + "$env:LOCALAPPDATA\Programs\Ollama"
} else {
    Write-Host "[1/5] พบ Ollama แล้ว ข้าม" -ForegroundColor Green
}

# 2) ตั้งให้ Ollama bind 0.0.0.0 (รับ request จากเครื่องอื่นใน LAN) — ค่าเริ่มต้นรับแค่ localhost
#    ตั้งเป็น User env var เพื่อให้ Ollama tray app หยิบไปใช้ทุกครั้งที่เปิด (persist ข้าม reboot)
[Environment]::SetEnvironmentVariable('OLLAMA_HOST', '0.0.0.0', 'User')
$env:OLLAMA_HOST = '0.0.0.0'
Write-Host "[2/5] ตั้ง OLLAMA_HOST=0.0.0.0 แล้ว" -ForegroundColor Green

# 3) รีสตาร์ท Ollama ให้ค่าใหม่มีผล
Get-Process ollama, 'ollama app' -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue
Start-Sleep -Seconds 2
Start-Process ollama -ArgumentList 'serve' -WindowStyle Hidden
Start-Sleep -Seconds 3
Write-Host "[3/5] รีสตาร์ท Ollama (serve บน 0.0.0.0:11434)" -ForegroundColor Green

# 4) เปิด firewall ขาเข้า TCP 11434 (idempotent — มีแล้วข้าม)
if (-not (Get-NetFirewallRule -DisplayName 'Ollama LAN 11434' -ErrorAction SilentlyContinue)) {
    New-NetFirewallRule -DisplayName 'Ollama LAN 11434' -Direction Inbound `
        -Action Allow -Protocol TCP -LocalPort 11434 | Out-Null
    Write-Host "[4/5] เปิด firewall พอร์ต 11434 แล้ว" -ForegroundColor Green
} else {
    Write-Host "[4/5] firewall rule มีอยู่แล้ว ข้าม" -ForegroundColor Green
}

# 5) โหลดโมเดล (ต้องตรงกับ laptop) + เช็คว่า serve ตอบจริง
Write-Host "[5/5] กำลังโหลดโมเดล $MODEL (ครั้งแรกนานหน่อย ~4.7GB) ..." -ForegroundColor Yellow
ollama pull $MODEL

$tags = Invoke-RestMethod -Uri 'http://localhost:11434/api/tags' -TimeoutSec 10
if (-not ($tags.models.name -contains $MODEL)) { throw "โหลด $MODEL ไม่สำเร็จ" }

# พ่น IP ของ PC บน Wi-Fi ให้เอาไปกรอกใน .env ของ laptop
$ip = (Get-NetIPAddress -AddressFamily IPv4 -PrefixOrigin Dhcp,Manual `
        -ErrorAction SilentlyContinue |
        Where-Object { $_.IPAddress -notlike '169.254.*' -and $_.IPAddress -ne '127.0.0.1' } |
        Select-Object -First 1).IPAddress

Write-Host ""
Write-Host "============================================================" -ForegroundColor Cyan
Write-Host " เสร็จ! PC พร้อมเป็น worker แล้ว" -ForegroundColor Cyan
Write-Host " IP ของ PC เครื่องนี้: $ip" -ForegroundColor White
Write-Host ""
Write-Host " เอาบรรทัดนี้ไปเติมใน .env ของ laptop (บอก Rex ก็ได้):" -ForegroundColor White
Write-Host "   LLM_BOOST_API_KEY=ollama" -ForegroundColor Yellow
Write-Host "   LLM_BOOST_BASE_URL=http://${ip}:11434/v1" -ForegroundColor Yellow
Write-Host "   LLM_BOOST_MODEL_NAME=$MODEL" -ForegroundColor Yellow
Write-Host "============================================================" -ForegroundColor Cyan
