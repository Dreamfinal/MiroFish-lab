# STATUS — MiroFish-lab

> ห้องแล็บ **MiroFish** (swarm-agent engine จำลองปฏิกิริยาสังคม/ตลาด → รายงาน) ติดตั้ง local เต็มโดย Rex — fork ออฟไลน์ [`nikmcfly/MiroFish-Offline`](https://github.com/nikmcfly/MiroFish-Offline) ของ [`666ghj/MiroFish`]
> canonical แนวคิด → `rex-library/multi-agent/mirofish-swarm-prediction-engine.md` · การตัดสินใจ → `DECISION_LOG.md` · เปิดใช้งาน `http://localhost:3000`
> git: ✅ โค้ดล่าสุด commit ใน submodule `99b57a7` (export + topic chart + prefill); pointer ใน AI_Project ล่าสุด `be23663` (aurora backup) · ⚠️ **working tree ค้าง uncommitted** (Riverton run 2026-07-21): `.env` (IP→.141 + NUM_CTX), `llm_client.py`+`ontology_generator.py` (structured-output fix), prefill 2 ไฟล์ (Riverton) — รอรัน pipeline จบก่อน commit
> **License AGPL-3.0** — ทดลอง local โอเค; ❌ ห้ามเอาโค้ดไปรวมโปรเจกต์อื่น (copyleft ลาม)

**สถานะล่าสุด (2026-07-21):** กำลังรัน seed **Riverton** (Kongkadoo Title System, ~20 ตัวละคร × 8 สัปดาห์ × 2 platform) เป็น sim จริงรอบแรก. 🔧 **แก้บั๊ก Ontology Generation 500** ระหว่างทาง: 7b คาย JSON ผิดสคีมา (`type_name` แทน `name`, ไม่มี edge) → บังคับ Ollama **structured output** (json_schema strict) = ผ่าน 200, entity 10 คน/องค์กรล้วน edge 8 เส้น 29 วิ (ราย ละเอียด+ทางที่ลองทิ้ง → D-04). ✅ worker IP แก้เป็น `.141` (probe จริง). 🟡 **next = refresh เว็บ → Start Engine รันต่อ**; step 2 GraphRAG Build อาจเจออาการสคีมาเดียวกัน (ยังไม่พิสูจน์). Feature B (กราฟหัวข้อ) จะปิดในตัวเพราะ seed นี้หลายหัวข้อ.

## ▶️ ถัดไป (จุด RESUME)

1. คุณT: refresh `localhost:3000` → **Start Engine** (backend restart แล้ว โค้ดใหม่ขึ้น) · ลบ project `riverton-probe` (ของเทส)
2. เฝ้า step 2 GraphRAG Build — พังแบบ 500/สคีมา = แก้ท่า D-04 (ห่อ json_schema จุดนั้นด้วย)
3. รันจบ → ยิง `GET /api/simulation/<id>/topics` เทียบเลขปิด Feature B + ดูกราฟ → **commit** (submodule + pointer)
4. (พักไว้ รอสั่ง) scenario เต็ม end-to-end บนโหมด 2 เครื่อง

## 🧱 กฎเหล็ก / RUNBOOK (เมื่อคุณT เรียก "เปิด/เรียกสภาเอไอ")

- **วิธีจริง = auto-prefill** (Rex ฝังไฟล์ให้ คุณT ไม่ต้องก๊อบ/อัปเอง) — STATUS นี้ canonical; ห้องสมุด `เรียกสภาเอไอ-mirofish-setup.md` เป็น flow แมนนวลเก่า **ล้าสมัย อย่าทำตาม**
- **flow:** `start.ps1` → ถามคุณT (หัวข้อ + มุม/เป้า) ก่อนเขียน → เขียนทับ 2 ไฟล์ (อังกฤษ): `frontend/public/prefill-seed.md` (ฉาก+ตัวละครหลายฝ่าย) + `prefill-prompt.txt` (simulation_requirement) → คุณT refresh แล้วกด **Start Engine** (Rex กดในเว็บแทนไม่ได้ ฝังไฟล์อย่างเดียว)
- **กฎ seed (กัน entity ขยะ):** entity = คน/องค์กรที่ "โพสต์บน social ได้" เท่านั้น; ❌ ห้ามตั้ง claim/ข้อลอย ๆ เป็น entity เดี่ยว (NER จับเป็น agent โพสต์เอง = เพี้ยน — บทเรียน Ashenvault, ย้ายเข้า CLAUDE.md แล้ว); ฝัง claim ใน "ปากคน"; ไฟล์ UTF-8
- **กับดักตอนรัน:** บรรทัดแรก prompt ระบุ "global / 24h ไม่ใช่เวลาทำงานจีน" (default engine เอียงจีน)
- **PC `.19` ต้องเป็น GPU** ตอน sim 2-platform ไม่งั้นช้า 4–10 เท่า (vram 4.42GB FULL GPU; ggml-cuda/cudart เป็นไฟล์ Ollama — reinstall + Defender exclusion ถ้าหลุดเป็น CPU)
- **ข้อจำกัดเครื่อง:** RAM 15GB / VRAM 8GB = ต่ำกว่าสเปกขั้นต่ำ fork (16/10) → ใช้โมเดล **7b** + agent น้อย = **PoC พิสูจน์คอนเซ็ปต์** ไม่ใช่เต็มสปีด; รัน sim ควรปิดโปรแกรมกิน RAM

## 🧰 สแตก + พอร์ต (ตั้งค่าใน `.env` root; runtime self-contained ใน `.runtime/`, ไม่ใช้ Docker)

| ส่วน | ตัวจริง | พอร์ต |
|---|---|---|
| LLM + embeddings | Ollama `qwen2.5:7b` + `nomic-embed-text` | 11434 |
| แปลไทย↔eng | Ollama `scb10x/typhoon-translate-4b` (ปุ่มแปล report, LRU swap) | 11434 |
| Graph DB | Neo4j 5.18 + APOC (user `neo4j` / pass `mirofish`) | 7687 bolt / 7474 browser |
| Backend | Flask (uv venv, debug off) | 5001 |
| Frontend | Vite | 3000 |

- เปิด/ปิดชุด: `start.ps1` / `stop.ps1` (idempotent, PID ที่ `.runtime/pids.json`, log `.runtime/logs/`)
- ฟีเจอร์ไทยที่ทำแล้ว: chat หลัง sim ตอบไทย (`report_agent.py`) + ปุ่มสลับ TH/EN ที่ report (แปล Typhoon + cache; โพสต์ agent ใน sim ยังอังกฤษตามเจ้าของเคาะ)

## 🚀 แผนอัพเกรด backlog (เคาะ 2026-06-18 — คุณT สนใจ 4 ทิศ ยังไม่เริ่ม สเกลยังไม่เคาะ)

1. **คุณภาพผลทำนาย** — model router (เล็กทำ NER / ใหญ่เขียน report), โยนงานหนักไป PC 4060, embedding หลายภาษา (bge-m3/mxbai). เพดาน = RAM/VRAM laptop
2. **observability (effort ต่ำ คุ้ม)** — `/api/status` (Neo4j+Ollama+disk), dashboard เรียลไทม์ WebSocket, structured logging
3. **ไทยลึกขึ้น** — agent โพสต์ไทยได้ (ต้อง re-confirm), UI+report ไทย default
4. **รัน scenario เต็มก่อน** — end-to-end 2 เครื่อง เพื่อเห็นคอขวดจริง

> **คำแนะนำ board:** ทำ (4) รัน scenario จริง → (2) observability ก่อน (effort ต่ำ เห็นคอขวด) → ค่อยลงทุน (1) คุณภาพให้ตรงจุด; (3) ทำคู่ขนานได้ทุกเมื่อ

## 📝 nit / ค้าง

- backend ที่รันอยู่ตอนแก้ไม่ reload (debug off) → endpoint สด/ถูกหลัง restart; watcher (`watch-export.ps1`) ใช้ module ตรงเลยได้โค้ดล่าสุดเสมอ
- coverage 100% เดิมสูงเพราะ sim หัวข้อเดียว — กราฟ Feature B รอดถ้ามีแท่งเดียว+Other

## 🗺️ ประวัติย่อ (รายละเอียด → `git log` + git diff)

ฟีเจอร์ไทย (chat+ปุ่มแปล) 2026-06-15 → federated 2 เครื่อง + Step4 connectivity ผ่าน `2fb7fb2` (pointer `2a0102f`) → e2e จริงผ่าน (seed อังกฤษ → 15 entity → sim 40/40 twitter+reddit → report) + Feature A export + Feature B topic chart + auto-prefill UI commit **`99b57a7`** (pointer `dc2f941`) → aurora prefill rework/backup `bfc3c8d`,`be23663`. clean.ps1 แก้บั๊ก wipe Neo4j เงียบ (java ไม่อยู่ PATH → HTTP API + fail-loud). Rin tag `mirofish-lab` ลงทะเบียนแล้ว.
