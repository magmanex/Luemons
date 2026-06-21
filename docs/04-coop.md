# 04 · Co-op — Original / Freedom  ·  Phase 3

co-op คือเหตุผลทางอารมณ์ของเกม ไม่ใช่ feature เสริม. ออกแบบเผื่อตั้งแต่ระบบบอส (P1).

## กฎเหล็ก 2 ข้อ (มีผลกับทุกด่าน/บอส)
1. **ทุกด่าน soloable** — เพราะ Freedom mode คนหนึ่งวิ่งนำได้เสมอ
   → puzzle ที่ "บังคับช่วยกัน" เป็น layer เสริมเฉพาะ Original เท่านั้น ไม่ใช่แกนด่าน
2. **บอส dynamic scaling** — ปรับ HP/ลายตามจำนวนผู้เล่นในอารีน่าแบบ real-time
   (Freedom เปิดให้สู้บอสคนเดียวได้)

## สองโหมด (เลือกก่อนสร้างห้อง)
| | ORIGINAL | FREEDOM |
|---|---|---|
| อ้างอิง | Metal Slug / Contra | Mercenary Kings |
| Camera | ล็อกร่วม เฟรมเดียว | แยกอิสระ |
| แยกกัน | ไม่ได้ | ได้ |
| เข้าห้องบอสก่อน | รอกัน | ลุยคนเดียวได้ |
| back-up skill | — | มี (ดูล่าง) |
| เหมาะกับ | นั่งจอเดียว เล่นกับน้อง | สำรวจ/แบ่งงาน |

## Request Back-up (Freedom)
- ผู้เล่นวาง **beacon** → เพื่อน fast-travel มาที่จุดนั้น (มี cooldown)
- ใช้เป็น **revive** ในตัว: เพื่อนมาถึง = ฟื้นได้ → ไม่ต้องทำระบบ revive แยก
- ป้องกัน "พลัดกันแล้วติดบอสคนเดียว"

## Assist / asymmetric difficulty (สำคัญ เพราะเล่นกับน้อง)
ฝีมือผู้เล่นมักต่างกัน — ต้องมี:
- revive ไว / กล้องไม่ทิ้งคนช้า (Original)
- rubber-band ให้คนอ่อนกว่ายังมีบทบาท
- assist toggle (ลดดาเมจที่รับ, ช่วยเล็ง) เปิดเฉพาะคนที่ต้องการได้

## Phasing
- **P3a:** Original จอเดียว local 2P (ไม่มี netcode)
- **P3b:** Freedom + split camera + back-up
- **P3c:** netcode (Godot multiplayer / Steam P2P) — ค่อยทำเมื่อ local สนุกแล้ว

## Dependencies
- 01 core-action, บอสจาก P1 (ต้องมี scaling ฝังไว้แล้ว)

## Definition of Done
- 2 คนเล่นจบด่าน + บอสได้ทั้งสองโหมด
- บอส scale ระหว่าง 1↔2 คนได้เนียน
- น้อง (คนฝีมืออ่อนกว่า) เล่นจบโดยไม่หงุดหงิด
