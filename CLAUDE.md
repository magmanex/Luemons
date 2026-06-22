# CLAUDE.md — Project ÆON

> Working title. แก้ชื่อได้ — แค่ค้นแทนคำว่า "ÆON" / "AEON" ทั้ง repo

เกม 2D action-platformer สาย Mega Man X ที่แก้จุดอ่อนต้นฉบับ: co-op 2 โหมด, endgame ไม่รู้จบ,
หลายจักรวาล, ระบบธาตุ, ระบบ generation (เกิด→โต→แก่) และ breeding (ผสมพันธุ์).

เอกสารนี้คือ context หลักสำหรับ Claude Code อ่านทุกครั้งก่อนเริ่มงาน. รายละเอียดแต่ละระบบอยู่ใน `/docs`.

---

## 1. North Star — กฎสูงสุด 3 ข้อ

1. **Feel ก่อน meta เสมอ.** ถ้า movement + การยิงยังไม่ "ลื่นเทียบ Mega Man X" ห้ามไปต่อระบบอื่น.
   ทุก PR ที่แตะ core action ต้องเล่นแล้วรู้สึกดีขึ้นหรือเท่าเดิม ไม่ใช่แค่ compile ผ่าน.
2. **Data-driven.** ค่าทุกอย่าง (stats, ธาตุ, cooldown, gen curve, drop rate) อยู่ในไฟล์ data (`.tres`/`.json`)
   ไม่ hardcode ในโค้ด logic. Designer ต้องปรับ balance ได้โดยไม่แตะ script.
3. **Soloable + scalable.** ทุกด่านต้องผ่านคนเดียวได้, บอสทุกตัวต้อง scale ตามจำนวนผู้เล่นในอารีน่า.
   ออกแบบเผื่อ co-op ตั้งแต่ระบบบอสตัวแรก — แก้ทีหลังเจ็บมาก.

---

## 2. Tech Stack

| ด้าน | เลือกใช้ | เหตุผล |
|---|---|---|
| Engine | **Godot 4.x** | 2D แข็งแรง, open-source, scene system เหมาะ component-based |
| Language | **GDScript** (C# เฉพาะ hot path ถ้าจำเป็น) | iteration เร็ว, ทีมเล็ก |
| Co-op (เฟสแรก) | **local จอเดียว** ก่อน | ตัด netcode ซึ่งยากสุดออกไปก่อน |
| Co-op (ทีหลัง) | Godot high-level multiplayer / Steam P2P | ค่อยทำใน Phase 3+ |
| Data | `Resource (.tres)` + `.json` สำหรับตารางใหญ่ | balance แยกจาก logic |
| CI | ของเดิมบน snowonyx (Jenkins) ได้ ถ้าต้องการ build อัตโนมัติ | infra มีอยู่แล้ว |

---

## 3. โครงสร้างโปรเจค (เป้าหมาย)

```
res://
  actors/        # player, enemies, bosses (scene + script คู่กัน)
  components/    # node ย่อยแบบ reuse: Health, Hitbox, Hurtbox, StateMachine, ElementTag
  systems/       # singletons/autoload: ElementSystem, ChipSystem, GenerationSystem, BreedingSystem
  data/          # .tres / .json — ทุกค่า balance
    elements/    chips/    characters/    universes/    gen_curves/
  levels/        # ด่าน แยกตาม universe
  ui/            # HUD, deck builder, hub, character select
  hub/           # ฉาก Hub
  tests/         # GUT unit tests สำหรับ logic ล้วน (ธาตุ, gen, breeding)
```

**หลักการ:** actor = `CharacterBody2D` + StateMachine + components. Logic ที่ทดสอบได้
(คำนวณธาตุ, gen curve, inheritance) แยกเป็น pure functions ใน `systems/` เพื่อ unit test ได้โดยไม่ต้องรันเกม.

---

## 4. ดัชนีระบบ → docs

| # | ระบบ | ไฟล์ | เฟส |
|---|---|---|---|
| 00 | Vision / pillars / scope | `docs/00-overview.md` | — |
| 01 | Core action & game feel | `docs/01-core-action.md` | P0 |
| 02 | Chip / deck (real-time) | `docs/02-chip-deck-system.md` | P0–P2 |
| 03 | Element & reaction | `docs/03-element-system.md` | P1, P4 |
| 04 | Co-op (Original/Freedom) | `docs/04-coop.md` | P3 |
| 05 | Roster & unlock | `docs/05-roster-and-unlock.md` | P2 |
| 06 | Generation (เกิด→แก่) | `docs/06-generation-system.md` | P4 |
| 07 | Breeding (มีลูก) | `docs/07-breeding-system.md` | P5 |
| 08 | Universes | `docs/08-universes.md` | P2+ |
| 09 | Endgame & Hub | `docs/09-endgame-and-hub.md` | P5 |
| 10 | Roadmap | `docs/10-roadmap.md` | — |
| 11 | Procedural arena (random-seed maze, solvable + enemy AI) | `docs/11-procedural-arena.md` | sandbox |
| — | ตารางข้อมูลในเกมทั้งหมด | `docs/reference-data.md` | — |

> ทุก doc มีหัวข้อ **Definition of Done** — ใช้เป็น acceptance criteria ของเฟสนั้น.

---

## 5. Coding conventions

- GDScript: `snake_case` สำหรับ var/func, `PascalCase` สำหรับ class/scene, `SCREAMING_SNAKE` สำหรับ const.
- ตั้งชื่อ signal เป็นเหตุการณ์ที่เกิดแล้ว: `died`, `element_applied`, `gen_advanced`.
- หลีกเลี่ยง logic ใน `_process` ถ้าไม่จำเป็น — ใช้ signal/state machine.
- ค่าที่ designer แตะ = `@export` หรืออยู่ใน `.tres` เท่านั้น.
- เขียน unit test (GUT) ให้ทุก pure-logic system: `element_matchup()`, `gen_stat()`, `breed()`.

## 6. Git / workflow

- 1 PR = 1 ระบบย่อย หรือ 1 acceptance item. เล็กไว้ก่อน.
- branch: `feat/<system>-<สั้นๆ>` เช่น `feat/chip-radial-slowmo`.
- commit message สั้น เป็นภาษาอังกฤษ + อ้าง doc ที่เกี่ยว เช่น `feat(element): add weakness wheel (docs 03)`.
- ห้าม merge งานที่ทำให้ core movement รู้สึกแย่ลง แม้ test ผ่าน.

## 7. คำเตือน scope (อ่านก่อนรับงานใหญ่)

ระบบ gen + breeding + element reaction ลึกและผูกกันเยอะ. **อย่าเริ่มจากตรงนั้น.**
ถ้าได้รับคำสั่งให้ "ทำระบบมีลูก" ทั้งที่ยังไม่มี vertical slice — ทักกลับก่อนว่าควรทำ P0 ให้เสร็จก่อน.
ลำดับที่ถูกคือ P0 → P5 ใน `docs/10-roadmap.md`.
