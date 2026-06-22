# 11 · Procedural Arena (random-seed maze ที่ "มีทางออกเสมอ")

> สถานะ: **sandbox / proof-of-concept** (นอกลำดับ roadmap หลัก). ใช้ทดสอบ enemy AI + การสร้างด่านจาก seed.
> ไม่แทนที่ด่านมือ-ออกแบบของ universe (doc 08) — เป็นเครื่องมือเสริม + ฐานของ Daily Seed (P5-B.3) ในอนาคต.

เกมเป้าหมายมีทั้งด่านออกแบบมือ (เน้น feel/gimmick) และ endgame ที่ "ไม่รู้จบ".
ระบบนี้คือก้าวแรกของฝั่งหลัง: **ด่านสุ่มจาก seed ที่การันตีว่าเล่นจบได้เสมอ** พร้อมศัตรูที่สู้กลับจริง.

---

## เป้าหมาย

1. **ผังไม่ซ้ำ** — แต่ละ seed ได้ layout ต่างกัน (เหมือนเขาวงกตคนละด่าน).
2. **มีทางออกเสมอ (solvable by construction)** — ไม่มีทางสุ่มได้ด่านที่ผ่านไม่ได้ (รักษา North Star §1.3 soloable).
3. **ตำแหน่งศัตรูสุ่ม** — วางบนแท่นจริง ไม่ลอยกลางอากาศ.
4. **ศัตรูโจมตีได้** — ทั้งยิงระยะไกล และท่าประชิด.
5. **Deterministic** — seed เดียวกัน → ผังเดิมเป๊ะ (จำเป็นสำหรับ Daily Seed / debug).

---

## สถาปัตยกรรม

| ส่วน | ไฟล์ | บทบาท |
|---|---|---|
| ตัวสร้างผัง (pure) | `systems/level_gen.gd` (`LevelGen`) | สุ่มผังจาก seed — ไม่แตะ scene tree, unit-test ได้ |
| ค่าจูน (data) | `data/levels/maze_params.gd` + `arena_default.tres` (`MazeParams`) | step_count, reach, ขนาดแท่น, อัตราศัตรู, decoy |
| ฉากด่าน | `levels/arena_gen.gd` + `arena_gen.tscn` (`ArenaGen`) | แปลงผัง → แท่น/กำแพง/kill zone/ผู้เล่น/ศัตรู/ประตู |
| ศัตรู AI | `actors/enemies/grunt.gd` + `grunt.tscn` (`Grunt`) | ลาดตระเวน + ยิงไกล + ฟันประชิด |
| กระสุนศัตรู | `actors/projectiles/enemy_shot.gd` + `.tscn` | reuse `Hitbox` (layer 16 / mask 4) |
| เทส | `tests/test_level_gen.gd` | determinism · solvable · ศัตรูบนแท่น · ฉากสร้างได้ |

แยก **pure logic** (`LevelGen`) ออกจาก scene ตาม CLAUDE.md §3/§5 → ทดสอบความถูกต้องของผังได้โดยไม่ต้องรันเกม.

---

## การันตี "มีทางออกเสมอ" ทำงานยังไง

ด่านเป็น platformer (มี gravity) — การันตีด้วย **การสร้างเส้นทางหลักที่กระโดดถึงกันทุกขั้น (by construction)**:

- แท่นบนเส้นทางหลักเรียงจากซ้าย (จุดเกิด) → ขวา (ประตู), x เพิ่มขึ้นเสมอ.
- ระยะ gap แนวนอนระหว่างขอบแท่น ≤ `max_step_dx`
- ยกสูงต่อขั้น ≤ `max_step_rise`  (ลงต่ำกว่าได้ไม่จำกัด — แค่ตก ถึงเสมอ)

ค่า reach สองตัวมาจาก **ฟิสิกส์กระโดดจริงใน `PlayerConfig`**:

```
max jump height = jump_velocity² / (2·gravity) = 372² / (2·1400) ≈ 49 px
→ max_step_rise = 34 px (เผื่อ margin)
→ max_step_dx   = 48 px (ระยะแนวนอนตอนกระโดด, run 132 px/s; ยังไม่นับ dash/air-dash ที่ทำให้ไกลกว่านี้)
```

> ⚠️ **ห้ามตั้ง reach ใน `.tres` เกินค่าจริงของผู้เล่น** — ไม่งั้นด่านจะสุ่มได้ขั้นที่กระโดดไม่ถึง = ผ่านไม่ได้.
> ถ้าจูน movement ของผู้เล่นใหม่ ต้องทบทวนค่านี้ด้วย.

แท่น **decoy** (ม่วง) ถูกแปะข้างแท่นหลักแบบกระโดดถึงได้ เพื่อให้รู้สึกเป็นเขาวงกต/มีทางเลือก
แต่ไม่อยู่บนเส้นทางหลัก จึงไม่กระทบการการันตี. `LevelGen.is_path_solvable()` ใช้ตรวจซ้ำใน test.

---

## ศัตรู: Grunt (มี AI จริง)

state machine ในสคริปต์ (`PATROL → AIM → MELEE`), reuse `Health`/`Hurtbox`/`Hitbox`:

- **PATROL** — เดินลาดตระเวน, กลับตัวเองเมื่อชนกำแพง/ถึงขอบแท่น (raycast พื้น+กำแพง กันเดินตก).
- **AIM (ระยะไกล)** — เห็นผู้เล่นใน `sight_range` → หยุด, หันเข้าหา, **ยิง `enemy_shot` เล็งตามตัวผู้เล่น** ทุก `fire_interval` (สุ่ม offset เริ่ม กันยิงพร้อมกันทั้งฝูง).
- **MELEE (ระยะใกล้)** — เข้าใกล้ `melee_range` → **ท่าฟัน**: windup (telegraph เหลือง) → strike (ลันจ์ + เปิด `MeleeHitbox` ชั่วขณะ, ขาว) → recover → cooldown.
- โดน buster → flash + สตันสั้น + เด้ง (ขัดจังหวะท่าฟัน); HP หมด → spark + ลบตัว.

ค่าทั้งหมดเป็น `@export` (designer ปรับใน inspector): hp, ความเร็ว, ระยะเห็น/ประชิด, ดาเมจ/คูลดาวน์ยิง+ฟัน.

### Collision layers (ต่อจาก doc 01)
| layer | ใคร |
|---|---|
| 16 | **enemy attack** (enemy_shot + MeleeHitbox) → mask 4 = โดนเฉพาะ Hurtbox ผู้เล่น |
| 8 | enemy Hurtbox (buster mask 8 ยิงโดน) |

---

## การเล่น / ลูป

- main scene = `res://levels/arena_gen.tscn`.
- ถึง **ประตูเขียว** (ขวาสุด) → STAGE CLEAR → โหลดด่านใหม่ (seed สุ่มใหม่).
- กด **R** หรือ **ตาย/ตกหลุม** → ด่านใหม่.
- `ArenaGen.level_seed = 0` = สุ่มทุกครั้ง; ตั้งค่าอื่น = ตรึงผังเดิม (debug/แชร์ seed).

---

## Definition of Done

- [x] seed เดียวกัน → ผังเดิมเป๊ะ (deterministic) — มี test
- [x] สุ่มหลาย seed แล้ว **solvable ทุกอัน** (เส้นทางหลักกระโดดถึงทุกขั้น) — มี test
- [x] ศัตรูสุ่มตำแหน่ง **ยืนบนแท่นจริง** ไม่เกิน `max_enemies` — มี test
- [x] ศัตรูยิงระยะไกล + ท่าประชิด ทำงานจริง, buster ฆ่าได้
- [x] ค่า balance อยู่ใน `.tres` ล้วน (reach/ขนาด/อัตราศัตรู) — ไม่ hardcode
- [ ] **"เล่นแล้วสนุก/ท้าทายพอดี" ต้องคนเล่นจริงยืนยัน** (เทส headless ไม่ได้)

## ต่อยอด (ภายหลัง)
- ทางแยกที่เดินทะลุได้จริงหลายเส้น (ตอนนี้ decoy เป็นทางตัน)
- ของเก็บ / ประตูล็อกที่ต้องเคลียร์ศัตรูครบก่อนเปิด
- ผูกเป็นฐานของ **Daily/Weekly Seed** (P5-B.3) และ **Endless Tower** (P5-B.4)
- ศัตรูหลายชนิด + ปรับความยากตาม progress (เชื่อม dynamic scaling P1-A.3)
