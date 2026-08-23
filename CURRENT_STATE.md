# MiroFish-lab — CURRENT STATE

Updated: 2026-08-23
State: ACTIVE (owner classification)

> Canon: `README.md` · `SPEC_feature_B_topic_chart.md`
> Decisions: `DECISION_LOG.md`
> Upstream provenance: `nikmcfly/MiroFish-Offline`, preserved history through `951d3551ef2aa8b3107914b759df6e4e9426d6d3`

## Current state

MiroFish Offline รัน local แบบ self-contained และใช้ AGPL-3.0; ห้ามนำโค้ดไปรวมโปรเจกต์อื่น

Riverton เป็น simulation จริงรอบแรกที่ค้างอยู่ หลังแก้ worker IP เป็น `.141` และแก้ Ontology Generation ด้วย Ollama structured output แล้ว ขั้น GraphRAG Build และ pipeline ที่เหลือยังไม่ผ่าน end-to-end

Working tree ที่ย้ายมาจาก legacy ถูก preserve ตรงตาม checkpoint: 5 modified files + `archive/` + seed ใหม่ 2 ไฟล์; ห้ามทิ้งหรือ reset งานเหล่านี้ระหว่าง migration

## Active work

- [ ] เปิดระบบด้วย `start.ps1` แล้ว refresh `localhost:3000`
- [ ] owner กด Start Engine และเฝ้า GraphRAG Build
- [ ] ถ้า step 2 ผ่าน ให้รัน simulation จบและตรวจ topics endpoint/กราฟ

## Completed

- [x] Ontology Generation strict JSON schema แก้อาการ HTTP 500 ในขั้นแรก
- [x] worker endpoint `.141` ผ่าน probe ตาม legacy evidence
- [x] standalone migration target ถูกสร้างโดย preserve upstream Git history + dirty working state

## Blockers

- ต้องมี owner GUI action เพื่อเริ่ม engine
- GraphRAG Build ยังไม่ถูกพิสูจน์กับ seed Riverton

## Resume here

- Read first: `AGENTS.md` · `DECISION_LOG.md#active-decisions` · `.env` · `README.md`
- Continue from: `start.ps1` → refresh UI → Start Engine → เฝ้า step 2
- Verify with: `GET /api/simulation/<id>/topics` และ log ใต้ `.runtime/logs/`
- Watch out for: AGPL copyleft, RAM/VRAM ต่ำกว่าสเปก fork และห้ามทำลาย dirty working state ก่อนเห็นผล end-to-end

## Active decisions

- D-20260731-01–D-20260731-04
