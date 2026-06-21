# 06 · Generation System (เกิด → โต → แก่)  ·  Phase 4

ของเด็ดที่ทำให้ "race ที่ดีที่สุดเปลี่ยนตามความยาวของโหมด" — ไม่มีใครครองตลอด.

## แนวคิด
ตัวละครเล่นได้ 3 gen: **เด็ก → โต → แก่**. แต่ละเผ่ามี **power-curve archetype** ต่างกัน.
เส้นที่ "ตัดกัน" คือหัวใจ — มันบังคับให้เลือกเผ่าตามโหมด ไม่ใช่เลือกตัวที่แข็งสุดเสมอ.

## Power-curve ต่อเผ่า (power index 0–10)
| เผ่า | เด็ก | โต | แก่ | archetype | เหมาะโหมด |
|---|---|---|---|---|---|
| Mech (หุ่นยนต์) | 8 | 8 | 7 | front-load + ตัน | Boss Rush (สั้น) |
| Human (มนุษย์) | 4 | 9 | 4 | bell curve | Campaign (กลาง) |
| Arcane (เวท) | 3 | 6 | 10 | scaling ปลายสูง | Endless Tower (ยาว) |

(stat แยกราย ATK/DEF/SPD/Skill อยู่ใน `reference-data.md` → `data/gen_curves/*.tres`)

## กฎสำคัญ
1. **Aging = run-scoped.** แก่ขึ้นตาม progress ภายใน run (เคลียร์ N ด่าน → เลื่อน gen)
   หรือผู้เล่น **เลือกเลื่อนเองที่ Hub** เพื่อวางแผนรอบ peak ของเผ่าตัวเอง.
2. **Reset ทุก run.** เริ่ม run ใหม่ = กลับเป็นเด็ก เพื่อให้ทุก run ได้สัมผัส arc.
   (ถ้าแก่ถาวร → ระบบพัง, ฆ่า replay)
3. **gen เปลี่ยน stats + สกิลหลัก 1–2 ตัว** เท่านั้น — **ห้ามสร้าง moveset ใหม่ทั้งชุดต่อ gen**
   (ไม่งั้น content บานเป็น 3 เท่าต่อตัวละคร ทำไม่ไหว)
4. **Mech ต้องมีเหตุผลให้ใช้ปลายเกม** — แม้พลังตัน ให้ได้ "ความเสถียร/utility" แทน raw power
   (เช่น เป็นตัว co-op support ที่เชื่อถือได้) ไม่ใช่แค่ "อ่อนกว่า".

## UX
- หน้าเลือกตัวต้องโชว์ **กราฟ power-curve** ของเผ่านั้น
  (มือใหม่จะได้ไม่เลือกเวทแล้วโดนถล่มช่วงเด็กโดยไม่รู้ทำไม)

## Architecture
- `GenerationSystem` — `func gen_stats(race, gen, base) -> Stats` (pure, unit-testable)
- gen เก็บใน run state ของตัวละคร (ไม่ใช่ permanent)

## Dependencies
- 05 roster (มีตัวละคร + race ก่อน), Hub จาก P2

## Definition of Done
- เผ่าต่างกัน "รู้สึก" ว่า peak คนละช่วงจริง
- เลือกเผ่าตามความยาวโหมดได้เปรียบจริง (ทดสอบ Boss Rush vs Endless)
- กราฟ curve แสดงที่หน้าเลือกตัว
