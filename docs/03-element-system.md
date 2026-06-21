# 03 · Element & Reaction System  ·  Phase 1 (พื้นฐาน), Phase 4 (reaction)

ระบบธาตุแบบโปเกม่อนที่ "รู้สึกได้แบบ real-time" — ไม่ใช่แค่ตารางตัวเลข.

## 6 ธาตุ
วงล้อ 4 ธาตุวนแพ้กัน + คู่ตรงข้าม Lumen⇄Umbra

```
        PYRE (ไฟ)
        ↑        ↓ แรงใส่
   TIDE (น้ำ)   TERRA (ดิน)
        ↑        ↓
        VOLT (ไฟฟ้า)

วงจร (A แรงใส่ B):  Pyre → Terra → Volt → Tide → Pyre
คู่พิเศษ:  Lumen ⇄ Umbra  (super-effective ใส่กันทั้งคู่ = high risk/reward)
```

ตัวคูณดาเมจ: แรงใส่ = ×1.5, ปกติ = ×1.0, ถูกต้าน (โดนธาตุที่ตัวเองแรงใส่) = ×0.75
(ค่าใน `data/elements/matchup.json`, balance ได้)

## กฎ telegraph (บังคับ)
ทุก matchup ต้องอ่านออกแบบ real-time:
- ศัตรู/บอสมีสีธาตุชัด + ไอคอนธาตุบน health bar
- ตอนโดนธาตุที่แพ้: ตัวเลขดาเมจสีพิเศษ + เสียง "แตก" + particle เด่น
- มือใหม่ต้องเดาถูกว่า "ทำไมตัวนี้เจ็บกว่า" โดยไม่ต้องเปิดเมนู

## Element Reactions (Phase 4)
ต่อยอด depth โดยไม่เพิ่มจำนวนธาตุ:
| ส่วนผสม | ผล |
|---|---|
| Volt + Tide(เปียก) | นำกระแสทั้งพื้น — chain shock |
| Pyre + คราบน้ำมัน | ลุกท่วม — burn DoT วงกว้าง |
| Tide→Freeze + ทุบ | Shatter — โบนัสกับศัตรูแช่แข็ง |
| Pyre + Tide | ไอน้ำ — บังวิสัยทัศน์ คุมพื้นที่ |
| Lumen + Umbra | Annihilation — ระเบิดดาเมจ (ออกแบบเพื่อ co-op combo) |

reaction ผูกกับ "สถานะบนพื้น/บนตัวศัตรู" (wet, oiled, frozen, burning) เป็น component `ElementStatus`.

## Architecture
- `ElementSystem` (autoload) — `func matchup(attacker, defender) -> float` (pure, unit-testable)
- `ElementTag` component บน actor/projectile
- `ElementStatus` component — เก็บสถานะ + จัดการ reaction

## Dependencies
- 01 core-action (มี combat/projectile)

## Definition of Done
- ผู้เล่นเลือกธาตุถูกแล้ว "รู้สึก" ว่าต่างจริง (ดาเมจ + feedback)
- `matchup()` มี unit test ครบทุกคู่
- (P4) reaction อย่างน้อย 3 แบบทำงานในด่าน + ใช้ใน co-op combo ได้
