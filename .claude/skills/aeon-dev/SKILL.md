---
name: aeon-dev
description: Build, run, and test the Project ÆON Godot game. Use when asked to run/launch the game, run GUT unit tests, validate changes headless, or check that the project imports without errors in this repo.
---

# Project ÆON — dev workflow (Godot 4.6)

เกม 2D action-platformer สาย Mega Man X. รายละเอียดออกแบบอยู่ใน `docs/`, แผนงานใน `docs/tasks.md`,
กฎหลักใน `CLAUDE.md` (Feel ก่อน meta · data-driven · soloable+scalable).

## Godot binary (ไม่อยู่ใน PATH)

```
C:\Users\timec\Downloads\Godot_v4.6.1-stable_win64.exe\Godot_v4.6.1-stable_win64_console.exe
```

ใช้ `_console.exe` เสมอเพื่อให้ log ออกที่ terminal. ตั้ง `$env:GODOT_BIN` override ได้.

## คำสั่งหลัก (จาก root repo)

```powershell
$g = $env:GODOT_BIN; if (-not $g) { $g = "C:\Users\timec\Downloads\Godot_v4.6.1-stable_win64.exe\Godot_v4.6.1-stable_win64_console.exe" }
$p = "C:\Users\timec\Documents\sdev\Luemons"

# 1) import (หลังเพิ่ม/แก้ scene/resource/script ใหม่ — ทำก่อน run/test เสมอ)
& $g --headless --path $p --import

# 2) รันเกม headless จับ runtime error (ไม่ต้องมีจอ)
& $g --headless --path $p --quit-after 200

# 3) รัน GUT unit tests
& $g --headless --path $p -s res://addons/gut/gut_cmdln.gd -gconfig=res://.gutconfig.json
#    หรือเทสไฟล์เดียว:  ... -gtest=res://tests/test_combat.gd
#    หรือสคริปต์ช่วย:    pwsh scripts/run_tests.ps1
```

หมายเหตุ:
- การ "เล่นจริง" ให้เปิด editor แล้วกด F5 (main scene = `res://levels/test_level.tscn`).
- **"feel" เทส headless ไม่ได้** — เรื่องรสมือ (wall-jump chain, dash, coyote) ต้องให้คนเล่นจริงยืนยัน (Gate P0).
- warning `ObjectDB instances leaked at exit` ตอน `--import` = ปกติของ editor-import ไม่ใช่ error ในโค้ดเรา.

## หลัง validate ควรได้

- import: ไม่มี error, class ทั้งหมดลงทะเบียน
- run: มีแค่ banner (ไม่มี SCRIPT ERROR / push_error)
- tests: `---- All tests passed! ----`

## กติกาเขียนโค้ดที่ต้องรักษา (จาก CLAUDE.md)

- ค่าจูน balance ทุกตัวอยู่ใน `data/**/*.tres` / `*.json` — **ห้าม hardcode ใน logic**
- pure logic (เช่น `matchup`/`gen_stats`/`breed` ที่จะมา P1/P4/P5) แยกไว้ `systems/` + มี GUT test
- actor = `CharacterBody2D` + StateMachine + components ที่ reuse ได้ (`components/`)
- signal ตั้งชื่อเป็นเหตุการณ์ที่เกิดแล้ว: `died`, `element_applied`, `gen_advanced`
- ⚠️ typed-Node `@export` (เช่น `health: Health`) ที่ wire ใน `.tscn` มือ **อาจไม่ resolve** —
  ใส่ fallback auto-find ใน `_ready()` (ดู `components/hurtbox.gd` เป็นตัวอย่าง)

## เพิ่ม unit test ใหม่

วางไฟล์ `tests/test_*.gd` extends `GutTest`. integration test แบบ instance scene จริง:
ดู `tests/test_player_movement.gd` / `tests/test_combat.gd` (ใช้ `wait_physics_frames`, `add_child_autofree`).
```
