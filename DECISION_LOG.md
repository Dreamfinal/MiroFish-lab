# MiroFish-lab — Decision Log

> เก็บเฉพาะการตัดสินใจและเหตุผล ใช้คู่กับ `CURRENT_STATE.md`
> Legacy source: `archive/DECISION_LOG.pre-state-protocol-20260731.md`

## Active decisions

### D-20260731-01 — ใช้ MiroFish ภายใต้ AGPL แยกจากโปรเจกต์อื่น

- Date: 2026-07-31
- Decided by: Legacy project record; normalized by Sara
- Status: active
- Decision: ทดลองและแก้ fork ในโปรเจกต์นี้ได้ แต่ห้ามนำโค้ดไปรวมโปรเจกต์อื่น
- Reason: AGPL-3.0 copyleft
- Affects: code reuse, distribution และ integrations
- Supersedes: legacy D-01

### D-20260731-02 — ใช้ worker สองเครื่องแบบ federated

- Date: 2026-07-21
- Decided by: Legacy project record; normalized by Sara
- Status: active
- Decision: laptop เป็นหลักและ PC RTX 4060 ที่ `192.168.1.141` เป็น worker ผ่าน `LLM_BOOST_*`; ไม่ใช่ pooled memory
- Reason: กระจาย inference ตามบทบาทเครื่อง
- Affects: `.env`, network และ runtime
- Supersedes: legacy D-02

### D-20260731-03 — PoC ใช้โมเดล 7B

- Date: 2026-07-31
- Decided by: Legacy project record; normalized by Sara
- Status: active
- Decision: จำกัด PoC ที่โมเดล 7B จนกว่าจะมีหลักฐานว่าต้องเพิ่มขนาด
- Reason: RAM/VRAM ต่ำกว่าสเปกเต็มของ fork
- Affects: Ollama models, agent count และ performance expectations
- Supersedes: legacy D-03

### D-20260731-04 — JSON schema ต้องบังคับด้วย structured output

- Date: 2026-07-21
- Decided by: Legacy project record; normalized by Sara
- Status: active
- Decision: ทุกจุดที่โมเดลต้องคืน JSON ตาม schema ต้องใช้ strict structured output ไม่พึ่ง prompt อย่างเดียว
- Reason: หลายโมเดลคืน key ผิดหรือข้อมูลว่างเมื่อ input ซับซ้อน
- Affects: ontology, GraphRAG และ JSON-producing LLM calls
- Supersedes: legacy D-04

## Decision history

- Full legacy decision record อยู่ที่ `archive/DECISION_LOG.pre-state-protocol-20260731.md`
