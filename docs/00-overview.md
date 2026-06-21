# 00 · Overview — Vision, Pillars, Scope

## Pitch
2D action-platformer สาย Mega Man X ที่แก้จุดอ่อนต้นฉบับ 5 ข้อ และเปลี่ยนเกมที่ "จบแล้วจบเลย"
ให้เป็นเกมที่มี endgame ลึกผ่าน build diversity.

## 5 จุดอ่อนที่เราแก้
1. เล่นคนเดียว → **Co-op 2 โหมด** (Original ดึงฉาก / Freedom อิสระ + back-up)
2. ไม่มี end-game → **recruit-loop + Boss Rush + Daily + Endless Tower + NG+**
3. ติดโลกหุ่นยนต์ → **5 universes** (หุ่นยนต์/นรก/สวรรค์/เวทมนตร์/มังกร)
4. ตัวละคร 3 ตัว → **ระบบธาตุ + recruit บอสมาเล่น** (roster โตได้ไม่จำกัด)
5. ชิป EXE สะดุดเป็น turn → **deck นอกด่าน + ใช้ real-time ในด่าน (custom-gauge slow-mo)**

## Design Pillars (เรียงตามความสำคัญ)
1. **Tight action** — movement/ยิงต้องลื่นแม่นระดับ Mega Man X. นี่คือฐานที่ทุกอย่างวางอยู่บน.
2. **Build diversity = replay** — ความอยากเล่นซ้ำมาจาก ตัวละคร × ธาตุ × deck × gen × ลูกผสม
   ไม่ใช่จากจำนวนด่าน.
3. **Meaningful choice** — ทุกตัวเลือก (เผ่า, ธาตุ, โหมด co-op, การผสม) มี trade-off ไม่มีคำตอบที่ดีที่สุดเสมอ.
4. **Play with others** — co-op คือเหตุผลทางอารมณ์ของเกมนี้ ไม่ใช่ feature เสริม.

## The Keystone (สำคัญที่สุด)
**ฆ่าบอส → ปลดล็อกบอสเป็นตัวละครเล่นได้ (ติดธาตุ + ท่าไม้ตาย)**
กลไกเดียวนี้แก้ pillar 2, 3, 4 พร้อมกัน และทำให้ระบบ universe/element/roster เป็น loop เดียว
แทนที่จะเป็น feature แยกกอง.

## Convergence (ระบบที่บรรจบกัน)
breeding + generation + grind = เครื่องยนต์เดียว:
ผสม → ลูกเกิดเป็น gen เด็ก → เล่นเลี้ยงให้โต (grind แบบ skill-based) → peak ตาม archetype → ผสมต่อ.

## Scope philosophy
ระบบลึกมาเป็น layer สุดท้าย. ห้ามเริ่มจาก gen/breeding. ดู `10-roadmap.md`.
แต่ละระบบที่สร้าง ต้องเล่นได้จริงและสนุกก่อนจะเพิ่มระบบถัดไปทับ.

## Definition of Done (ของทั้งโปรเจค ระดับ vision)
- เล่น vertical slice แล้วอยากเล่นซ้ำโดยยังไม่มี meta ใดๆ
- ทุก pillar มีระบบรองรับชัดเจน และ trade-off ใช้งานได้จริง (ไม่มี dominant strategy เดียว)
