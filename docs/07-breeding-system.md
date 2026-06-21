# 07 · Breeding System (ระบบมีลูก)  ·  Phase 5

ผสมตัวละคร 2 ตัวข้ามเผ่า → ลูกผสมที่รวมทั้งข้อดีและข้อเสีย. capstone ของ meta-progression.

## กฎเหล็ก (ห้ามฝ่าฝืน)
1. **ลูก = sidegrade ไม่ใช่ upgrade.** ถ้าลูกแข็งกว่าพ่อแม่เสมอ → เมตากลายเป็น "ผสมไปเรื่อยๆ
   ทิ้งตัว base" และ roster ทั้งหมดตาย. ทุกข้อดีที่สืบมา **ต้องแลกด้วยข้อเสีย** หรือเสีย signature ult ข้างหนึ่ง.
2. **deterministic เป็นหลัก + สุ่มเล็กน้อย.** ไม่ใช่ gacha. สาย Rockman/competitive เกลียด RNG ล้วน
   ต้องวางแผน build ได้.

## Inheritance model
- **Dominant race** (เลือก/สุ่มถ่วงน้ำหนัก) → กำหนด **power-curve archetype** ของลูก
  (ลูกผสมยังมี peak gen ชัดเสมอ → ไม่ทำให้ระบบ generation พัง)
- สืบ **signature move จากพ่อแม่อย่างละ 1** แต่ลูกถือ ult ได้ไม่ครบทั้งคู่
- ธาตุ: สืบจากฝั่ง dominant หรือเกิด **ธาตุผสม** (เช่น Pyre+Tide → Steam) — ผูกกับ element reaction
  (ทำทีหลัง, balance หนัก)
- stats: ผสมแบบถ่วงน้ำหนัก dominant + variance เล็กน้อย (±)

## คุม combinatorial explosion (จำเป็น)
หุ่นยนต์×มนุษย์×เวท × 3 gen × ลูกผสมที่ผสมต่อได้ = ระเบิด exponential. ต้องมีตัวจำกัด:
- จำกัดผสมเป็น **F1** หรือ
- cost/cooldown ต่อการผสม **สูงขึ้นเรื่อยๆ** ตามรุ่น
- เพดานจำนวนลูกที่ถือพร้อมกัน

## Loop ที่บรรจบ (สำคัญที่สุด)
**ผสม → ลูกเกิดเป็น gen เด็ก → เล่นเพื่อเลี้ยงให้โต (aging ผ่านการเล่น = grind แบบ skill-based)
→ peak ตาม archetype ที่สืบมา → เอาไปผสมต่อ.**
breeding + generation + grind จึงเป็นเครื่องยนต์ endgame ตัวเดียวกัน
(grind ที่ผู้เล่นอยากได้ = การเล่นเก่งขึ้น ไม่ใช่ฆ่าศัตรูซ้ำ).

## Architecture
- `BreedingSystem` — `func breed(parentA, parentB, dominant) -> CharacterData` (pure, unit-testable)
- ลูกที่ผสมแล้ว = permanent save, เริ่ม gen เด็ก, ต้องเล่นถึงจะโต
- ผสมที่ Hub เท่านั้น

## Dependencies
- 06 generation (ต้องมีก่อน — ลูกพึ่ง gen system), 05 roster, Hub

## Definition of Done
- ผสม 2 ตัว → ลูกมีทั้งจุดแข็งและจุดอ่อนที่สืบมาชัดเจน, ไม่ใช่ upgrade ล้วน
- ลูกเริ่ม gen เด็กและต้องเล่นเลี้ยงให้โต
- `breed()` มี unit test, ระบบจำกัด explosion ทำงาน (cost เพิ่มตามรุ่น)
