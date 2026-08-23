# งาน: ตั้งเครื่อง PC นี้ให้เป็น "Ollama worker" ของโปรเจกต์ MiroFish

> เอาข้อความนี้ทั้งก้อนวางให้ Claude บนเครื่อง PC อ่าน แล้วทำตาม

## บริบท (อ่านก่อน)

เจ้าของมีคอม 2 เครื่อง อยากเอามารันงาน AI ร่วมกัน:
- **Laptop** (เครื่องหลัก, RTX 5060) — รันตัวโปรแกรม MiroFish + Ollama ของมันเอง
- **PC เครื่องนี้** (RTX 4060, Windows) — หน้าที่เดียว: เป็น **Ollama server** ให้ laptop เรียกข้าม Wi-Fi มาช่วยประมวลผล

MiroFish เป็น engine จำลองสังคมด้วย AI หลายร้อยตัว มันแบ่งงานเป็น 2 แพลตฟอร์ม (Twitter/Reddit) รันขนานกัน —
Twitter จะใช้ Ollama บน laptop, Reddit จะใช้ Ollama บน PC เครื่องนี้ → ได้ throughput ~2 เท่า
(ไม่ต้องแตะโค้ด MiroFish เลย เพราะมันรองรับ "boost LLM" อยู่แล้ว งานของ PC คือแค่เปิด Ollama ให้เครื่องอื่นเรียกได้)

**Wi-Fi ไม่เป็นคอขวด** เพราะแต่ละ agent ส่ง "คำถามเข้า–คำตอบออก" ครั้งเดียว ไม่ได้คุยกันทุก token

## สิ่งที่ต้องทำ

ในโฟลเดอร์ zip นี้มีไฟล์ **`setup-worker.ps1`** อยู่แล้ว — มันทำให้ครบทุกอย่าง:
1. ติดตั้ง Ollama (ถ้ายังไม่มี ผ่าน winget)
2. ตั้ง `OLLAMA_HOST=0.0.0.0` ให้ Ollama รับ request จากเครื่องอื่นใน LAN
3. รีสตาร์ท Ollama
4. เปิด Windows Firewall ขาเข้า TCP พอร์ต 11434
5. โหลดโมเดล `qwen2.5:7b` (~4.7GB ครั้งแรกนานหน่อย)
6. พ่น **IP ของ PC** ออกมาท้ายจอ

### วิธีรัน
แตก zip นี้ออกมา แล้วเปิด **PowerShell ในโฟลเดอร์ที่แตก** รัน:
```powershell
powershell -ExecutionPolicy Bypass -File setup-worker.ps1
```
> ถ้าตอนติดตั้ง Ollama ติด UAC/สิทธิ์ ให้เปิด PowerShell แบบ **Run as Administrator** แล้วรันใหม่

## ผลลัพธ์ที่ต้องส่งกลับให้เจ้าของ

ตอนจบสคริปต์จะพ่น 3 บรรทัดแบบนี้ (เลข IP จะเป็นของจริง):
```
LLM_BOOST_API_KEY=ollama
LLM_BOOST_BASE_URL=http://192.168.x.x:11434/v1
LLM_BOOST_MODEL_NAME=qwen2.5:7b
```
**ก๊อป 3 บรรทัดนี้ส่งกลับไปให้เจ้าของ** เอาไปใส่ฝั่ง laptop ต่อ — จบงาน

## เช็คให้แน่ใจ (ถ้าอยากยืนยัน)
- `ollama list` ต้องเห็น `qwen2.5:7b`
- เปิดเบราว์เซอร์ไป `http://localhost:11434` ต้องเห็นข้อความ "Ollama is running"
- โน้ต: laptop กับ PC ต้องอยู่ Wi-Fi วงเดียวกัน (router ตัวเดียวกัน) ถึงจะเรียกถึงกัน
