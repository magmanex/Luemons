# 01 · Core Action & Game Feel  ·  Phase 0

ระบบที่สำคัญที่สุดในเกม. ถ้าอันนี้ไม่ดี ที่เหลือไม่มีความหมาย.

## Scope (P0)
ตัวละคร 1 ตัว เคลื่อนที่ + ยิง ใน 1 ด่านทดสอบ ให้ "รู้สึกดี"

## Movement spec
- วิ่ง: accel/decel แยกกัน, มี max speed (export ได้)
- **Dash** (พื้น) + **Air-dash** (มีจำนวนจำกัดต่อการลอย 1 ครั้ง)
- **Wall-slide** + **Wall-jump** — หัวใจของแนวตั้งแบบ Mega Man X
- **Coyote time** (~6 frames) + **jump buffer** (~6 frames) — ให้อภัย input ที่พลาดนิดหน่อย
- Variable jump height (ปล่อยปุ่มเร็ว = กระโดดเตี้ย)

## Combat (พื้นฐาน)
- Buster ยิงพื้นฐาน (มี fire-rate cap)
- **Charge shot** — ค้างปุ่ม → ปล่อยกระสุนใหญ่ ที่จะเปลี่ยนตามธาตุ/gen ภายหลัง
- Hurtbox/Hitbox เป็น component แยก (เพื่อ reuse กับศัตรู/บอส)

## Game feel checklist
- [ ] hit-stop ตอนกระสุนโดน (2–4 frames)
- [ ] screen-shake เบาๆ ตอน charge shot / โดนตี (ปรับ intensity ได้, ปิดได้)
- [ ] i-frames + กระพริบ หลังผู้เล่นโดนโจมตี
- [ ] knockback ที่อ่านทางได้ ไม่สุ่ม
- [ ] เสียง/particle feedback ทุก action สำคัญ

## Architecture
- Player = `CharacterBody2D` + `StateMachine` (states: Idle, Run, Jump, Fall, Dash, WallSlide, Hurt)
- ค่าทั้งหมดใน `data/characters/player_base.tres` (`@export`) — designer จูนได้สด
- StateMachine แยกเป็น component reuse ได้กับศัตรู

## Dependencies
ไม่มี (เป็นรากของทุกอย่าง)

## Definition of Done
- เล่นด่านทดสอบที่มี gap, กำแพง, แท่นกระโดด แล้ว **wall-jump chain ได้ลื่นไม่สะดุด**
- ผู้เล่นภายนอก 1 คนลองแล้วบอกว่า "คุมสนุก" โดยไม่ต้องอธิบาย
- ค่า movement ทุกตัวปรับได้จาก `.tres` โดยไม่แตะ script
