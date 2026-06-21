# 05 · Roster & Unlock  ·  Phase 2

The Keystone ของเกม: **ฆ่าบอส → ปลดล็อกบอสเป็นตัวละครเล่นได้**.

## กลไก
- บอสที่ฆ่าได้ → recruit เป็นตัวเล่นได้ ติด **ธาตุ + signature move** ของบอสนั้นมา
- ปลดล็อกด้วย **เงื่อนไข** (skill challenge) หรือ **currency** ตามธีมจักรวาล
- กลไกนี้ทำให้ roster โตได้ไม่จำกัด และเป็นแกนของ replay

## Unlock currency (แยกตามจักรวาล — ห้ามใช้คำว่า "ชิป" ซ้ำ deck)
| จักรวาล | currency |
|---|---|
| Neo-Cyberion | Core |
| Inferna | เศษวิญญาณ |
| Aethel | ขนนกศักดิ์สิทธิ์ |
| Mystral | เศษอัญเชิญ |
| Drakhaara | เกล็ดมังกร |

## กฎเรื่อง grind (สำคัญมาก)
grind คือคันโยกที่อันตรายสุดในเกม. สาย Rockman รักฝีมือ ไม่ใช่การลงเวลา.
- ทำให้ **skill-gated ไม่ใช่ time-gated**: currency ดรอปมากขึ้นจากศัตรูยาก / no-hit clear / ความยากสูง
- **ห้ามล็อกตัวที่แข็งสุดไว้หลัง grind ยาวสุด** (จะรู้สึก pay-to-win)
- power เป็น **sidegrade variety** ไม่ใช่บันไดขึ้นตรงๆ

## ตัวอย่าง roster
ดูตารางเต็มใน `reference-data.md`. ตัวอย่าง:
- Voltaire (Mech/Volt) — Rail Burst — unlock: เคลียร์ด้วย Tide combo
- Seraphel (Celestial/Lumen) — Judgment Beam — unlock: no-hit clear ด่านบอส

## Architecture
- `data/characters/*.tres` — แต่ละตัวมี: race, element, base stats, signature, unlock_condition
- `RosterSystem` — track ปลดล็อก (permanent save)

## Dependencies
- 03 element-system, บอสจาก P1, Hub จาก P2

## Definition of Done
- ฆ่าบอส → recruit → เล่นเป็นตัวนั้นได้พร้อมธาตุ + signature
- ปลดล็อกมีทั้งแบบเงื่อนไขฝีมือ และแบบ currency
- ไม่มีตัวที่ "ต้อง grind นานสุด = แข็งสุด"
