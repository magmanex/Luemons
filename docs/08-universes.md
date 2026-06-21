# 08 · Universes  ·  Phase 2 ขึ้นไป (ทีละจักรวาล)

5 จักรวาล แต่ละโลกมีธาตุเด่น เผ่าตัวละคร currency และ hazard ของตัวเอง.
เป็น content pipeline ที่ขยายเกมได้เรื่อยๆ — ทำให้จบ 1 จักรวาลก่อนค่อยเพิ่มถัดไป.

| จักรวาล | ธีม | ธาตุ | เผ่า | currency | hazard เด่น |
|---|---|---|---|---|---|
| **Neo-Cyberion** | หุ่นยนต์ | Volt / Terra | Mech | Core | กระแสไฟ, สายพาน |
| **Inferna** | นรก | Pyre / Umbra | Demon | เศษวิญญาณ | ลาวา, ความร้อนสะสม |
| **Aethel** | สวรรค์ | Lumen | Celestial | ขนนกศักดิ์สิทธิ์ | แพลตฟอร์มลอย, แรงโน้มถ่วงต่ำ |
| **Mystral** | เวทมนตร์ | Tide / Arcane | Arcane | เศษอัญเชิญ | rune puzzle, portal |
| **Drakhaara** | มังกร | Pyre / Terra | Dragon | เกล็ดมังกร | ด่านบิน, บอสตัวใหญ่ |
| **???** | ซิกม่า-tier (ลับ) | mixed | — | — | ผูกเรื่องข้ามโลก, เปิดตอน NG+ |

## หลักการออกแบบจักรวาล
- แต่ละจักรวาลควรสอน **gimmick การเล่นใหม่ 1 อย่าง** ผ่าน hazard (เช่น Aethel สอนการคุมการลอย)
- ธาตุเด่นของโลก = บอส/ศัตรูส่วนใหญ่ใช้ธาตุนั้น → ผู้เล่นเรียนรู้ว่าควรพา recruit ธาตุอะไรไป
- universe แรก (Neo-Cyberion) = tutorial โดยธรรมชาติ, สอนระบบพื้นฐานทั้งหมด

## Content pipeline (ต่อจักรวาล)
ด่านปกติ N ด่าน + บอสประจำด่าน (recruit ได้) + บอสใหญ่ประจำโลก + currency + เผ่าตัวละคร.
ทำเป็น template ให้สร้างจักรวาลใหม่ซ้ำได้เร็ว.

## Architecture
- `data/universes/<name>.tres` — ธาตุ, เผ่า, currency, ลิสต์ด่าน/บอส
- ด่านใน `levels/<universe>/`

## Dependencies
- 03 element, 05 roster

## Definition of Done
- Neo-Cyberion เล่นจบได้ครบ (P2) เป็น template
- เพิ่มจักรวาลใหม่ได้โดยทำตาม template โดยไม่ต้องแก้ระบบกลาง
