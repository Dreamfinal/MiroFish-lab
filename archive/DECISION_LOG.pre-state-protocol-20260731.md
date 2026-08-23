# MiroFish-lab — DECISION LOG

> Source of Truth ของการตัดสินใจ · คู่กับ `STATUS.md` (STATUS = อยู่ไหน · ที่นี่ = ตัดสินอะไร + ทำไม)

## ⚖️ Active decisions — โหลดทุก session (hard-limit ~30 บรรทัด)

- [D-01] License AGPL-3.0 — ทดลอง local ได้ · **ห้ามเอาโค้ดไปรวมโปรเจกต์อื่น** (copyleft ลาม)
- [D-02] federated 2 เครื่อง (laptop หลัก + PC 4060 `192.168.1.141` worker `LLM_BOOST_*`) — ไม่ใช่ pool memory
- [D-03] PoC ใช้โมเดล 7b
- [D-04] ทุกจุดที่ให้ 7b คาย JSON ตามสคีมา → บังคับ **structured output** (json_schema strict, ฟีเจอร์ Ollama) อย่าพึ่งพรอมป์ขอเฉย ๆ — 7b/8b/12b คายคีย์ผิดหมดเมื่ออินพุตซับซ้อน

## 📜 Session log — append-only · ห้ามโหลด (grep รหัส D-xx / ค้น Mona ตอนสงสัย)

### 2026-07-16 — bootstrap decision log
- ตั้ง DECISION_LOG ตามระบบใหม่ (Team_rule §5); ชั้น Active backfill จาก STATUS/memory ที่มีอยู่
- ดีเทลเต็ม Feature A/B ค้างที่ `STATUS.md` + `rex-library/multi-agent/mirofish-swarm-prediction-engine.md`

### 2026-07-21 — Riverton run: worker IP fix + ontology 500 root-caused
- **[D-02 fix]** worker เก่าจด `.19`, `.env` ฝัง `.7` (`LLM_BOOST_BASE_URL`) — probe จริงทั้ง 3 เบอร์: **`.141` เท่านั้นที่ต่อติด** (11 โมเดล) → แก้ `.env` เป็น `.141`. บทเรียน: อย่า grep IP อย่างเดียว มี env นอก pattern
- **[D-04 ใหม่] Ontology Generation พัง HTTP 500** ตอนโหลด seed Riverton (ยาว ~7.6k, กฎซ้อน) — traceback = `KeyError: 'name'` ที่ `ontology_generator.py:313`. root cause: `qwen2.5:7b` คาย `"type_name"` แทน `"name"` + ไม่มี `edge_types` เลย
  - ลองแล้วทิ้ง: ขยาย ctx 8k→16k (ยังพัง = ไม่ใช่ context) · `qwen3:8b` (คาย entity เป็นสตริงเปล่า) · `gemma4:12b` บน .141 (คายค่าว่าง) → ไล่โมเดลใหญ่ขึ้นแก้ไม่ได้
  - แก้: `chat_json()` รับ `json_schema` + ประกาศ `ONTOLOGY_JSON_SCHEMA` (strict) ส่งเข้า Ollama structured output → 200, entity 10 คน/องค์กรล้วน, edge 8 เส้น, 29 วิ (เดิม 89)
  - พ่วง: เติมกฎข้อ 6 ใน `ONTOLOGY_SYSTEM_PROMPT` ("ถือแอคเคาต์โพสต์ได้ไหม ถ้าไม่ = ไม่ใช่ entity") กัน entity ขยะแบบ Ashenvault; `OLLAMA_NUM_CTX=16384` ใน `.env`
  - ⏳ ค้าง: ยังไม่ได้รันจบทั้ง pipeline (step 2 GraphRAG Build อาจเจออาการเดียวกัน) · ยังไม่ commit รอเห็นผลจบ · project `riverton-probe` ค้างจากการเทส (ลบทิ้งได้)
