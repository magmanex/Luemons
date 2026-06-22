# Tasks — แผนงานทั้งเกม (Phase 0 → Phase 5)

> task list ละเอียดสำหรับทำเกม Project ÆON ตั้งแต่ศูนย์.
> อ้างอิง `10-roadmap.md` (ลำดับเฟส) + Definition of Done ของแต่ละ doc เป็น acceptance.
>
> **กติกาใช้ไฟล์นี้**
> - ติ๊ก `[x]` เมื่อ task เสร็จ + ผ่าน acceptance ของมัน (ไม่ใช่แค่ compile ผ่าน)
> - **ห้ามข้ามเฟส** — แต่ละเฟสต้อง "เล่นได้จริงและสนุก" ก่อนเริ่มเฟสถัดไป (ดู North Star ใน CLAUDE.md)
> - task ที่ขึ้นต้น 🔒 = **ฝังเผื่ออนาคต** ห้ามลืม แม้ผลยังไม่เห็นในเฟสนั้น (ลบทีหลังเจ็บมาก)
> - task ที่ขึ้นต้น ✂️ = de-scope ได้ถ้าเวลาไม่พอ
> - รหัส task = `P{phase}-{epic}.{n}` ใช้อ้างใน commit/branch ได้

---

## PHASE -1 — Project Setup (รากฐาน ทำครั้งเดียว)

> ตอนนี้ repo มีแค่ `docs/` — ยังไม่มีโปรเจค Godot. ต้อง bootstrap ก่อนทำ P0.

### S0 · Bootstrap โปรเจค
- [x] **S0.1** สร้าง Godot 4.x project (`project.godot`) ที่ราก repo — Godot 4.6.1
- [x] **S0.2** สร้างโครงโฟลเดอร์ตาม CLAUDE.md: `actors/ components/ systems/ data/{elements,chips,characters,universes,gen_curves} levels/ ui/ hub/ tests/`
- [x] **S0.3** ตั้ง `.gitignore` สำหรับ Godot (`.godot/`, `*.import`, export presets)
- [ ] **S0.4** `git init` + commit แรก — ⏳ ยังไม่ทำ (repo ยังไม่ใช่ git; รอผู้ใช้สั่ง)
- [x] **S0.5** ตั้งค่า input map กลาง: move/jump/dash/shoot/chip_1..3/restart (WASD+arrows, J/Space/Shift)

### S1 · Test & tooling harness
- [x] **S1.1** ติดตั้ง GUT 9.6.0 + smoke test ผ่าน (`tests/test_smoke.gd`)
- [x] **S1.2** วาง pattern: pure logic แยก, test ใน `tests/` (smoke + integration ผ่าน 9/9)
- [x] **S1.3** 🔒 `CharacterStats` resource กลาง (ATK/DEF/SPD/Skill + `weighted()` เผื่อ breed)
- [x] **S1.4** `scripts/run_tests.ps1` รัน GUT headless (`$env:GODOT_BIN` override ได้)

**Acceptance:** ✅ เปิด/import ไม่มี error · `gut` ผ่าน 9/9 · โครงโฟลเดอร์ครบ

---

## PHASE 0 — Vertical Slice (พิสูจน์ "feel")  ·  doc 01, 02

> เป้า: เล่นแล้วอยากเล่นซ้ำ โดยยังไม่มี meta ใดๆ. **Gate: คนนอกลองแล้วบอก "คุมสนุก"**

### P0-A · Player core & State Machine (doc 01)
- [x] **P0-A.1** `components/state_machine/` (StateMachine + State) reuse ได้ — 7 states ครบ
- [x] **P0-A.2** Player = `CharacterBody2D` + StateMachine + components
- [x] **P0-A.3** `data/characters/player_base.tres` (PlayerConfig) — ค่าทุกตัว `@export`, ไม่ hardcode

### P0-B · Movement (หัวใจ MMX) (doc 01)
- [x] **P0-B.1** วิ่ง: accel/decel/air แยกกัน + max speed (export)
- [x] **P0-B.2** Variable jump height (cut_jump ตอนปล่อยปุ่ม)
- [x] **P0-B.3** Dash (พื้น)
- [x] **P0-B.4** Air-dash (จำกัด `air_dash_max=1` ต่อการลอย, รีเซ็ตตอนแตะพื้น/กำแพง)
- [x] **P0-B.5** Wall-slide + Wall-jump (raycast 2 ข้าง + lockout)
- [x] **P0-B.6** Coyote time + Jump buffer (0.1s ≈ 6f)

### P0-C · Combat พื้นฐาน (doc 01)
- [x] **P0-C.1** 🔒 `components/hitbox.gd` + `hurtbox.gd` แยก + collision layers (player/enemy)
- [x] **P0-C.2** 🔒 `components/health.gd` (signal `died`/`health_changed`) — reuse ทุก actor
- [x] **P0-C.3** Buster + fire-rate cap (`fire_interval`)
- [x] **P0-C.4** Charge shot (ค้าง→ปล่อย, กระสุนใหญ่ขึ้น) — `element` field ใส่ไว้รอ P1
- [x] **P0-C.5** Knockback อ่านทางได้ (ตามทิศ hitbox) + i-frames + กระพริบ

### P0-D · Game feel (doc 01 checklist)
- [x] **P0-D.1** Hit-stop ตอนกระสุนโดน (`GameFeel.hit_stop`)
- [x] **P0-D.2** Screen-shake (charge/โดนตี) — `shake_intensity_scale` + `shake_enabled` ปิดได้
- [~] **P0-D.3** particle feedback (`GameFeel.spark` ตอนโดน) ✅ · **เสียง ✗** — ยังไม่มี audio asset (เพิ่มทีหลัง)

### P0-E · ด่านทดสอบ + ชิปชุดแรก (doc 01, 02)
- [x] **P0-E.1** `levels/test_level.tscn`: gap + กำแพง + แท่น + **ปล่อง wall-jump** + 3 dummies
- [x] **P0-E.2** ชิป active 3 ตัวบน cooldown (Overdrive Dash / Reflect Barrier / Triple Shot) — `.tres` + `ChipUser`
- [x] **P0-E.3** HUD: HP bar + ช่องชิปพร้อม cooldown fill

**Acceptance (DoD doc 01+02):**
✅ โค้ด+integration test ผ่าน (ตก/ลงพื้น/กระโดด/dash/ยิง) · ค่า movement อยู่ใน `.tres` ล้วน ·
⏳ **"คุมสนุก" ต้องให้คนจริงเล่นยืนยัน** (เทสมือใน headless ไม่ได้) — ดู Gate ด้านล่าง

---

## SANDBOX — Procedural Arena (นอกลำดับ roadmap)  ·  doc 11

> ⚠️ proof-of-concept ทำตามคำขอ ไม่แทนที่ด่านมือ-ออกแบบ. เป็นฐานของ Daily Seed (P5-B.3) + ดึงงาน enemy AI (P1-A) มาเริ่มก่อน.

- [x] **SBX.1** `systems/level_gen.gd` (`LevelGen`) **pure** — สุ่มผังจาก seed, การันตี solvable by construction
- [x] **SBX.2** `data/levels/maze_params.gd` + `arena_default.tres` — reach/ขนาด/อัตราศัตรู เป็น data ล้วน
- [x] **SBX.3** `levels/arena_gen.gd` — แปลงผัง → แท่น/กำแพง/kill zone/ผู้เล่น/ศัตรู/ประตูทางออก + ลูป R/clear/ตาย
- [x] **SBX.4** `actors/enemies/grunt.gd` — ศัตรู AI (PATROL/AIM/MELEE): ยิงระยะไกล + ท่าประชิด (เริ่ม P1-A.1)
- [x] **SBX.5** `actors/projectiles/enemy_shot.gd` — กระสุนศัตรู (layer 16/mask 4) reuse Hitbox
- [x] **SBX.6** ✅ `tests/test_level_gen.gd` — determinism · solvable 60 seeds · ศัตรูบนแท่น · ฉากสร้างได้

**Acceptance (DoD doc 11):** ✅ logic test ผ่าน · solvable เสมอ · ค่าอยู่ใน `.tres` · ⏳ "สนุก/ท้าทายพอดี" รอคนเล่นจริงยืนยัน

---

## PHASE 1 — Combat Loop  ·  doc 03, 02, 04(ฝัง)

> เพิ่มศัตรู/บอส + ธาตุ + custom gauge. **บอสต้องฝัง scaling ตั้งแต่ตอนนี้** (เผื่อ co-op)

### P1-A · ศัตรู + บอสตัวแรก
- [ ] **P1-A.1** ศัตรูพื้นฐาน 2–3 ชนิด (ใช้ StateMachine + Hitbox/Hurtbox/Health ซ้ำ)
- [ ] **P1-A.2** บอส 1 ตัว: telegraph ลายโจมตีชัด อ่านทางได้
- [ ] **P1-A.3** 🔒 **Dynamic scaling** บอส: ปรับ HP/ลายตามจำนวนผู้เล่นในอารีน่า (real-time hook ไว้แม้ยังมี 1 คน) — doc 04 กฎเหล็กข้อ 2
- [ ] **P1-A.4** Boss health bar + ไอคอนธาตุบน bar

### P1-B · Element system พื้นฐาน (doc 03)
- [ ] **P1-B.1** `systems/ElementSystem` (autoload) — `func matchup(attacker, defender) -> float` **pure**
- [ ] **P1-B.2** `data/elements/matchup.json` — วงล้อ 4 ธาตุ + Lumen⇄Umbra (×1.5 / ×1.0 / ×0.75)
- [ ] **P1-B.3** `components/ElementTag` บน actor/projectile
- [ ] **P1-B.4** **Telegraph (บังคับ):** สีธาตุชัด + ตัวเลขดาเมจสีพิเศษ + เสียง "แตก" + particle เด่นตอนโดนธาตุที่แพ้
- [ ] **P1-B.5** ✅ **Unit test `matchup()` ครบทุกคู่** (DoD doc 03)

### P1-C · Custom gauge + slow-mo radial (doc 02 P1)
- [ ] **P1-C.1** Custom gauge: เต็มจากการสู้
- [ ] **P1-C.2** กดเต็ม → slow-mo สั้น → radial menu เลือกชิป → กลับเข้าเกมต่อเนื่อง
- [ ] **P1-C.3** ชิปประเภท Gauge/Ultimate (เช่น Slow-Field) ทำงานบน gauge

**Acceptance (DoD doc 03+02):**
เลือกธาตุถูกแล้ว "รู้สึก" ต่างจริง (ดาเมจ+feedback) · `matchup()` test ครบทุกคู่ ·
slow-mo radial เลือกได้ ~1.5s แล้วต่อเกมเนียน · บอส scale hook พร้อมใช้

---

## PHASE 2 — Universe 1 + Hub + Keystone  ·  doc 05, 08, 09(Hub)

> ทำ Neo-Cyberion ให้จบเป็น **template จักรวาล** + Hub + recruit-loop (The Keystone)

### P2-A · Neo-Cyberion (template จักรวาล) (doc 08)
- [ ] **P2-A.1** `data/universes/neo_cyberion.tres` — ธาตุ(Volt/Terra), เผ่า(Mech), currency(Core), ลิสต์ด่าน/บอส
- [ ] **P2-A.2** ด่านปกติ N ด่าน ใน `levels/neo_cyberion/` + hazard (กระแสไฟ, สายพาน) สอน gimmick 1 อย่าง
- [ ] **P2-A.3** บอสประจำด่าน (recruit ได้) + บอสใหญ่ประจำโลก
- [ ] **P2-A.4** 🔒 ทำเป็น **template** ให้สร้างจักรวาลใหม่ซ้ำได้โดยไม่แก้ระบบกลาง

### P2-B · Hub (เริ่มที่นี่) (doc 09)
- [ ] **P2-B.1** ฉาก `hub/Hub.tscn`
- [ ] **P2-B.2** สลับตัวละคร / character select
- [ ] **P2-B.3** Deck builder UI (folder, 8 ช่อง) + passive chips (doc 02 P2)
- [ ] **P2-B.4** เป็นจุดเริ่มเข้าด่าน/โหมด

### P2-C · The Keystone: recruit-loop (doc 05)
- [ ] **P2-C.1** `data/characters/*.tres` schema: race, element, base stats, signature, unlock_condition
- [ ] **P2-C.2** `systems/RosterSystem` — track ปลดล็อก (**permanent save**)
- [ ] **P2-C.3** ฆ่าบอส → recruit เป็นตัวเล่นได้ พร้อม **ธาตุ + signature move** ของบอส
- [ ] **P2-C.4** Unlock currency (Core) — drop **skill-gated** (ศัตรูยาก/no-hit), ไม่ใช่ time-gated
- [ ] **P2-C.5** Unlock 2 แบบ: เงื่อนไขฝีมือ + currency (recruit ตัวแรกให้ครบลูป)
- [ ] **P2-C.6** กฎ balance: ไม่มีตัว "grind นานสุด = แข็งสุด"; power เป็น sidegrade variety

**Acceptance (DoD doc 05+08):**
ฆ่าบอส→recruit→เล่นเป็นตัวนั้นได้พร้อมธาตุ+signature · ปลดล็อกมีทั้งเงื่อนไขฝีมือ+currency ·
Neo-Cyberion เล่นจบครบ เป็น template · เพิ่มจักรวาลใหม่ตาม template ได้โดยไม่แก้ระบบกลาง

---

## PHASE 3 — Co-op  ·  doc 04

> co-op คือเหตุผลทางอารมณ์ของเกม. กฎเหล็ก: ทุกด่าน soloable + บอส scale ตามผู้เล่น

### P3-A · Original mode (local 2P จอเดียว)
- [ ] **P3-A.1** Local 2P input (จอเดียว, กล้องล็อกร่วมเฟรมเดียว)
- [ ] **P3-A.2** กล้องไม่ทิ้งคนช้า + revive ไว (assist สำหรับเล่นกับน้อง)
- [ ] **P3-A.3** บอส scale ตามจำนวนคนในจอ (ต่อจาก hook P1-A.3)

### P3-B · Freedom mode
- [ ] **P3-B.1** Split camera (แยกอิสระ, แยกตัวกันได้)
- [ ] **P3-B.2** Request Back-up: วาง beacon → เพื่อน fast-travel มา (มี cooldown)
- [ ] **P3-B.3** beacon = revive ในตัว (ไม่ทำระบบ revive แยก)
- [ ] **P3-B.4** เข้าห้องบอสคนเดียวได้ + บอส scale 1↔2 คนเนียน

### P3-C · Assist / asymmetric difficulty
- [ ] **P3-C.1** Rubber-band ให้คนอ่อนกว่ายังมีบทบาท
- [ ] **P3-C.2** Assist toggle (ลดดาเมจรับ, ช่วยเล็ง) เปิดเฉพาะคนที่ต้องการ
- [ ] **P3-C.3** Original puzzle ที่ "บังคับช่วยกัน" เป็น layer เสริม — **ไม่ทำให้ด่านเล่นเดี่ยวไม่ผ่าน**

### P3-D · ✂️ Netcode (ทำเมื่อ local สนุกแล้วเท่านั้น)
- [ ] **P3-D.1** ✂️ Godot high-level multiplayer / Steam P2P
- [ ] **P3-D.2** ✂️ sync บอส scaling + beacon ข้ามเครื่อง

**Acceptance (DoD doc 04):**
2 คนเล่นจบด่าน+บอสได้ทั้งสองโหมด · บอส scale 1↔2 คนเนียน · น้อง(ฝีมืออ่อนกว่า)เล่นจบไม่หงุดหงิด

---

## PHASE 4 — Depth  ·  doc 06, 03(reaction), 08

> เพิ่ม layer ลึก. ทำได้ก็ต่อเมื่อ P0–P3 เล่นได้จริงแล้วเท่านั้น

### P4-A · Generation system (doc 06)
- [ ] **P4-A.1** `systems/GenerationSystem` — `func gen_stats(race, gen, base) -> Stats` **pure**
- [ ] **P4-A.2** `data/gen_curves/*.tres` — curve ต่อเผ่า (Mech front-load / Human bell / Arcane late) จาก reference-data
- [ ] **P4-A.3** Aging = **run-scoped**: เลื่อน gen ตาม progress ใน run + เลือกเลื่อนเองที่ Hub
- [ ] **P4-A.4** **Reset ทุก run** = กลับเป็นเด็ก (gen เก็บใน run state ไม่ใช่ permanent)
- [ ] **P4-A.5** gen เปลี่ยน stats + สกิลหลัก 1–2 ตัวเท่านั้น (**ห้ามสร้าง moveset ใหม่ทั้งชุด/gen**)
- [ ] **P4-A.6** Mech ปลายเกมมี utility/ความเสถียรชดเชย (ไม่ใช่แค่ "อ่อนกว่า")
- [ ] **P4-A.7** UX: หน้าเลือกตัวโชว์ **กราฟ power-curve** ของเผ่า
- [ ] **P4-A.8** ✅ Unit test `gen_stats()`

### P4-B · Element reactions เต็มรูปแบบ (doc 03 P4)
- [ ] **P4-B.1** `components/ElementStatus` — เก็บสถานะพื้น/ตัวศัตรู (wet, oiled, frozen, burning)
- [ ] **P4-B.2** Reaction ≥3 แบบ (เช่น Volt+wet chain shock, Pyre+oil burn, Tide freeze+ทุบ shatter)
- [ ] **P4-B.3** ✂️ reaction เพิ่มเติม (steam, Lumen+Umbra annihilation สำหรับ co-op combo)
- [ ] **P4-B.4** reaction ใช้ใน co-op combo ได้

### P4-C · Universe 2–3 (doc 08)
- [ ] **P4-C.1** Inferna (Pyre/Umbra, Demon, เศษวิญญาณ, ลาวา/ความร้อนสะสม) ตาม template
- [ ] **P4-C.2** ✂️ Aethel หรือ universe ถัดไป (low-gravity gimmick) ตาม template

**Acceptance (DoD doc 06+03):**
เผ่าต่างกัน peak คนละช่วงจริง · เลือกเผ่าตามความยาวโหมดได้เปรียบ (Boss Rush vs Endless) ·
กราฟ curve โชว์ที่หน้าเลือกตัว · reaction ≥3 ทำงานในด่าน + ใช้ใน co-op combo ได้

---

## PHASE 5 — Endgame Engine  ·  doc 07, 09, 08

> capstone. breeding + generation + grind = เครื่องยนต์เดียว + โหมด endgame หมุน build diversity

### P5-A · Breeding (doc 07)
- [ ] **P5-A.1** `systems/BreedingSystem` — `func breed(parentA, parentB, dominant) -> CharacterData` **pure**
- [ ] **P5-A.2** Inheritance: dominant race → archetype ลูก; สืบ signature พ่อแม่อย่างละ 1 (ถือ ult ไม่ครบทั้งคู่)
- [ ] **P5-A.3** กฎเหล็ก: ลูก = **sidegrade ไม่ใช่ upgrade** (ทุกข้อดีแลกข้อเสีย/เสีย ult ข้างหนึ่ง)
- [ ] **P5-A.4** Deterministic เป็นหลัก + สุ่มเล็กน้อย (ไม่ใช่ gacha) — stats ถ่วง dominant + variance ±
- [ ] **P5-A.5** ลูก = permanent save, เกิด gen เด็ก, ต้องเล่นเลี้ยงให้โต (เชื่อม P4-A)
- [ ] **P5-A.6** คุม combinatorial explosion: cost/cooldown เพิ่มตามรุ่น (F1 ถูก, F2+ แพง) + เพดานจำนวนลูก
- [ ] **P5-A.7** ผสมที่ Hub เท่านั้น (UI)
- [ ] **P5-A.8** ✂️ ธาตุผสม (Pyre+Tide→Steam) — เริ่มจากสืบธาตุ dominant ก่อน
- [ ] **P5-A.9** ✅ Unit test `breed()` + ทดสอบระบบจำกัด explosion (cost เพิ่มตามรุ่น)

### P5-B · โหมด Endgame (doc 09)
- [ ] **P5-B.1** `systems/EndgameModeManager` + `systems/MetaProgressionSystem` (permanent save)
- [ ] **P5-B.2** Boss Rush: สู้บอสต่อเนื่อง + จับเวลา + leaderboard local (เอื้อ Mech, ผูก gen curve)
- [ ] **P5-B.3** **Daily/Weekly Seed** (priority สูง: ต้นทุนต่ำ ยืดอายุเกมสูง) — seed เดียวทั้งโลก แข่งกัน
- [ ] **P5-B.4** Endless Tower: ไต่ชั้นไม่รู้จบ ยากขึ้นเรื่อยๆ (เอื้อ Arcane, ผูก gen curve)
- [ ] **P5-B.5** NG+ Mutators (Pact of Punishment style) — ติ๊กเงื่อนไขยาก แลก reward ดี
- [ ] **P5-B.6** ทุกโหมด feed currency/unlock กลับเข้า roster (loop ปิด)

### P5-C · meta-progression + เนื้อหาที่เหลือ
- [ ] **P5-C.1** อัปเกรด permanent ที่ Hub
- [ ] **P5-C.2** ✂️ universe ที่เหลือ (Mystral, Drakhaara) ตาม template
- [ ] **P5-C.3** ✂️ ??? ซิกม่า-tier (ลับ, เปิดตอน NG+, เนื้อเรื่องข้ามโลก)

**Acceptance (DoD doc 07+09):**
ผสม 2 ตัว→ลูกมีจุดแข็ง+จุดอ่อนที่สืบมาชัด (ไม่ใช่ upgrade ล้วน), เริ่ม gen เด็กต้องเลี้ยง ·
`breed()` test + ระบบจำกัด explosion ทำงาน · จาก Hub เข้าทุกโหมดได้ ·
Boss Rush + Daily Seed + Endless Tower เล่นได้ + leaderboard local · เลือกเผ่าตามโหมดได้เปรียบจริง

---

## หมายเหตุข้าม-เฟส (cross-cutting — เช็คทุก PR)

- [ ] **X.1** ทุกค่า balance อยู่ใน `.tres`/`.json` — designer แตะได้โดยไม่แก้ script (North Star #2)
- [ ] **X.2** pure logic (`matchup` / `gen_stats` / `breed`) มี GUT test เสมอ
- [ ] **X.3** ไม่มี PR ไหนทำให้ core movement รู้สึกแย่ลง แม้ test ผ่าน (North Star #1)
- [ ] **X.4** signal ตั้งชื่อเป็นเหตุการณ์ที่เกิดแล้ว (`died`, `element_applied`, `gen_advanced`)
- [ ] **X.5** 1 PR = 1 ระบบย่อย/1 acceptance item; branch `feat/<system>-<สั้น>`

---

### ลำดับแนะนำเริ่มงานตอนนี้
**S0 → S1 → P0-A → P0-B → P0-C → P0-D → P0-E → [Gate: คนนอกบอก "คุมสนุก"] → P1...**
