# 10 · Development Roadmap

ลำดับสำคัญที่สุด: **พิสูจน์ feel ก่อน → universe เดียวจบ → co-op → ระบบลึก → endgame.**
ห้ามเริ่มจาก gen/breeding/reaction. ถ้าได้รับคำสั่งให้ข้ามไปทำระบบลึกทั้งที่ยังไม่มี slice — ทักกลับ.

---

### PHASE 0 — Vertical Slice (พิสูจน์ "feel")
**เป้า:** เล่นแล้วอยากเล่นซ้ำ โดยยังไม่มี meta ใดๆ
- 1 ด่านทดสอบ + 1 ตัวละคร
- movement: run / dash / air-dash / wall-jump + coyote + buffer
- buster + charge shot
- ชิป active 2–3 ตัวบน cooldown
- game feel: hit-stop, screen-shake, i-frames
- **Gate:** คนนอกลองแล้วบอก "คุมสนุก" → ผ่านถึงไปต่อ

### PHASE 1 — Combat Loop
- บอส 1 ตัว + **dynamic scaling ฝังตั้งแต่ตอนนี้** (เผื่อ co-op)
- element weakness wheel (6 ธาตุ) + telegraph
- custom gauge + slow-mo radial สำหรับชิป

### PHASE 2 — Universe 1 + Hub + Keystone
- Neo-Cyberion ครบด่าน (เป็น template จักรวาล)
- Hub: สลับตัว + deck builder
- **recruit-loop:** ฆ่าบอส → ปลดล็อกเป็นตัวเล่นได้ (ตัวแรก)
- unlock currency (Core) + skill-gated drops

### PHASE 3 — Co-op
- 3a: Original จอเดียว local 2P
- 3b: Freedom + split camera + back-up beacon
- 3c: netcode (เมื่อ local สนุกแล้วเท่านั้น)
- assist / asymmetric difficulty

### PHASE 4 — Depth
- **Generation system** (power-curve, aging run-scoped, UX กราฟ)
- **Element reactions** เต็มรูปแบบ (≥3 reaction)
- universe ที่ 2–3 (Inferna, Aethel...)

### PHASE 5 — Endgame Engine
- **Breeding** (มีลูก) — capstone
- Endless Tower, Daily/Weekly Seed, NG+ mutators
- meta-progression permanent
- universe ที่เหลือ + ??? (ซิกม่า-tier)

---

## สิ่งที่ตัดได้ถ้าเวลาไม่พอ (de-scope ก่อนตรงนี้)
1. netcode (เล่น local จอเดียวก่อน) — ตัดงานยากสุดทิ้งได้เยอะ
2. ธาตุผสมตอน breeding (เริ่มจากสืบธาตุ dominant ก่อน)
3. จำนวนจักรวาล (1–2 ก็พิสูจน์ concept ได้)
4. element reaction (เกมเล่นได้โดยมีแค่ weakness wheel)

## เตือนความจำ
แต่ละเฟสต้อง "เล่นได้จริงและสนุก" ก่อนทับเฟสถัดไป.
อย่าสร้างหลายระบบครึ่งๆ พร้อมกัน — จะจมไม่จบ.
