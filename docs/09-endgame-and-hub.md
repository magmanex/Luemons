# 09 · Endgame & Hub  ·  Phase 5 (Hub เริ่ม P2)

replay ของเกมนี้มาจาก **build diversity** (ตัวละคร×ธาตุ×deck×gen×ลูกผสม) ไม่ใช่จำนวนด่าน.
Endgame คือเครื่องยนต์ที่หมุน build diversity นั้น.

## Hub (เริ่มสร้าง P2)
บ้านที่ผูกทุกจักรวาลเข้าด้วยกัน — Mega Man ไม่เคยมี. หน้าที่:
- สลับตัวละคร / เลือก gen ที่จะเริ่ม
- จัด deck (folder builder)
- ผสมพันธุ์ (breeding)
- อัปเกรด **permanent** (meta-progression)
- จุดเริ่มของทุกโหมด endgame
- เล่าเรื่องข้ามจักรวาล

## โหมด Endgame
| โหมด | ลักษณะ | เอื้อเผ่า | ผูกระบบ |
|---|---|---|---|
| **Boss Rush** | สู้บอสต่อเนื่อง จับเวลา + leaderboard | Mech (สั้น) | gen curve |
| **Daily / Weekly Seed** | seed เดียวทั้งโลก แข่งกับเพื่อน/น้อง | — | competitive |
| **Endless Tower** | ไต่ชั้นไม่รู้จบ ยากขึ้นเรื่อยๆ | Arcane (ยาว) | gen curve |
| **NG+ Mutators** | ติ๊กเงื่อนไขยากขึ้น แลก reward ดีขึ้น | — | แบบ Pact of Punishment |

**Daily Seed** ตรงกับสาย competitive — ต้นทุน dev ต่ำ แต่ยืดอายุเกมได้มหาศาล (priority สูงใน endgame).

## หลักการ
- โหมดยาว/สั้นต่างกัน → ทำให้ gen power-curve มีความหมาย (เลือกเผ่าตามโหมด)
- mutator เปิดให้คนเก่งปรับความท้าทายเอง โดยมือใหม่ไม่ต้องแตะ
- ทุกโหมด feed currency/unlock กลับเข้า roster → loop ปิด

## Architecture
- ฉาก `hub/Hub.tscn`
- `MetaProgressionSystem` (permanent save), `EndgameModeManager`

## Dependencies
- เกือบทุกระบบ (เป็น layer บนสุด) — โดยเฉพาะ 05, 06, 07

## Definition of Done
- จาก Hub เข้าได้ทุกโหมด, สลับตัว/จัด deck/ผสมได้
- Boss Rush + Daily Seed + Endless Tower เล่นได้และมี leaderboard local
- เลือกเผ่าตามโหมดแล้วได้เปรียบจริง (เชื่อมกับ gen system)
