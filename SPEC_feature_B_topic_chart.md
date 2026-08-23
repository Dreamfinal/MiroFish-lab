# SPEC — Feature B: กราฟกระจายหัวข้อ (topic distribution chart)

> ร่างโดย Rex (board) 2026-06-18 → ส่งต่อ Rey (manager) → Dex (code)
> สถานะต้นทาง: probe ยืนยันท่าแล้ว (coverage 100%, ดู `CURRENT_STATE.md` และ Git history ของฟีเจอร์ B)

## เป้าหมาย 1 ประโยค
คาย "หัวข้อ (Neo4j entity) + จำนวนโพสต์ที่พูดถึง" ออกมาเป็น endpoint แล้ววาดเป็น **กราฟแท่งแนวนอน เรียงมาก→น้อย, %= ของจำนวนโพสต์ทั้งหมด** ในหน้าเว็บ

## หลักการ (อย่าหลุดกรอบ)
- **หัวข้อ = entity ที่มีอยู่แล้วใน Neo4j** ไม่ใช่ cluster จาก text (7b ทำแค่ string-match yes/no — ไม่ตั้งชื่อ cluster, เลี่ยง KMeans เละ)
- **read-only**: อ่าน `actions.jsonl` + อ่าน Neo4j อย่างเดียว ไม่แตะ LLM, ไม่เขียน DB → context ไม่มีวันเต็ม
- logic การ match **มีครบแล้ว** ใน `backend/scripts/probe_topic_coverage.py` — งานนี้คือ "ยกมาใช้ซ้ำ" ไม่ใช่เขียนใหม่

---

## งาน 1 — Backend: ย้าย logic เป็น service ที่ใช้ซ้ำได้

**ทำไม:** ตอนนี้ logic อยู่ใน script (`probe_topic_coverage.py`) ที่เป็น `__main__` CLI — endpoint จะ import ตรงไม่สวย. ย้ายฟังก์ชัน pure ออกมาเป็น service แล้วให้ทั้ง script เดิม + endpoint ใหม่ เรียกใช้ตัวเดียวกัน (กัน logic แตกสองทาง)

สร้าง `backend/app/services/topic_coverage.py` — ย้ายฟังก์ชันพวกนี้มาจาก probe (เนื้อเดิม เกือบ copy-paste):
- `fetch_topics()` — อ่าน Entity name+aliases จาก Neo4j (read-only)
- `build_topic_terms(topics)` — drop term < 3 ตัวอักษร (กัน "AI" จับทุกอย่าง)
- `iter_post_contents(sim_id)` — stream content จาก 2 platform (+ legacy fallback)
- `match_content(content, topic_terms)` — substring match
- เพิ่มฟังก์ชันใหม่ `topic_distribution(simulation_id) -> dict`:
  ```
  {
    "simulation_id": ...,
    "posts_total": <โพสต์ที่มี content>,
    "posts_matched": <โพสต์ที่ match >=1 หัวข้อ>,
    "posts_other": <posts_total - posts_matched>,
    "topics": [                          # เรียง count มาก→น้อย แล้วค่อย "Other" ปิดท้าย
      {"topic": "Ashenvault", "count": 30, "pct": 83.3},
      ...
      {"topic": "Other", "count": 6, "pct": 16.7}   # = posts_other, ใส่เป็นแท่งสุดท้ายเสมอ
    ]
  }
  ```
  - `pct = round(count / posts_total * 100, 1)`; ถ้า `posts_total == 0` → คืน topics:[] (อย่าหาร 0)
  - **หมายเหตุ:** 1 โพสต์ match ได้หลายหัวข้อ → ผลรวม pct ของ topics อาจเกิน 100% (ถูกต้องแล้ว เพราะนับ "โพสต์ที่พูดถึงหัวข้อนี้" ไม่ใช่สัดส่วน exclusive). "Other" = โพสต์ที่ match 0 หัวข้อ → ไม่ทับซ้อน. กำกับใน tooltip/หมายเหตุกราฟว่า "% = สัดส่วนโพสต์ที่พูดถึงหัวข้อนี้ (โพสต์เดียวพูดได้หลายหัวข้อ)"

แล้วแก้ `probe_topic_coverage.py` ให้ import จาก service นี้แทน (เหลือแค่ CLI wrapper + `_selftest`) — ของเดิมต้องยังรันได้เหมือนเดิม

## งาน 2 — Backend: endpoint

เพิ่มใน `backend/app/api/simulation.py` (ทำตาม pattern endpoint `/export` บรรทัด ~1367):
```
GET /api/simulation/<simulation_id>/topics
→ jsonify({"success": True, "data": topic_distribution(simulation_id)})
```
- error → `{"success": False, "error": ...}, 500` (เหมือน endpoint อื่น)
- ไม่ต้องมี query param

## งาน 3 — Frontend: กราฟแท่ง (ไม่เพิ่ม dependency)

- เรียก `GET /api/simulation/<id>/topics` หลัง sim จบ (จุดเดียวกับที่โชว์ report/result)
- วาด **กราฟแท่งแนวนอนด้วย CSS ล้วน** — `<div>` ความกว้าง = `pct%`, ไม่ต้องลง Chart.js/d3 (YAGNI: แท่ง ~10-20 อันใช้ div พอ)
  - แต่ละแถว: `ชื่อหัวข้อ | ▇▇▇▇ bar | count (pct%)`
  - เรียงตาม data ที่ backend ส่งมาแล้ว (มาก→น้อย, Other ล่างสุด) — frontend ไม่ต้อง sort ซ้ำ
  - แท่ง "Other" ใช้สีเทาจาง แยกจากหัวข้อจริง
- วางที่ไหน: คอมโพเนนต์หน้า result/report (เช่นใกล้ ๆ ที่ปุ่ม/ผล sim โชว์) — Dex เลือกจุดที่เนียนกับ flow เดิม
- หัวกราฟแสดง `posts_matched / posts_total (coverage%)` ให้เห็นภาพรวม

---

## Definition of Done
- [ ] `GET /api/simulation/<id>/topics` คืน JSON ตาม shape ข้างบน (เทสกับ sim เดิมที่ probe เคยรัน — ต้องได้ตัวเลขตรงกับ probe_summary)
- [ ] `probe_topic_coverage.py --selftest` ยังผ่าน (หลัง refactor)
- [ ] กราฟแท่งโผล่ในหน้าเว็บ เรียงถูก % ถูก Other อยู่ล่างสุด
- [ ] เพิ่ม self-check ใน `topic_coverage.py` (`__main__` assert: match_content + pct math) ตามสไตล์ service เดิม

## ⚠️ กับดักที่รู้แล้ว (อย่าพลาดซ้ำ)
- coverage 100% ใน sim เดิมเพราะหัวข้อเดียว (ทุกโพสต์พูด Ashenvault) — กราฟจะเห็นการกระจายจริงตอน sim หลายหัวข้อ. **อย่า hardcode สมมติว่าต้องมีหลายแท่ง** ต้องรอดถ้ามีแท่งเดียว + Other
- field โพสต์ใน jsonl ใช้ key `round` (ไม่ใช่ `round_num`) และต้องกรองเฉพาะบรรทัดที่มี content — `iter_post_contents` เดิม handle แล้ว อย่าไปแก้
- backend debug off → endpoint สดมีผลหลัง restart/commit (Newwie commit รอบนี้อยู่แล้ว)
