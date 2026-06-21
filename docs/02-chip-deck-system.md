# 02 · Chip / Deck System  ·  Phase 0–2

เก็บความสนุกของชิป Mega Man Battle Network แต่ตัดความสะดุดแบบ turn-based ออก.

## หลักการ
**จัด deck นอกการต่อสู้ · ใช้งาน real-time ในการต่อสู้**

- **Folder (deck):** ผู้เล่นเลือกชิปลง deck ที่ Hub ก่อนเข้าด่าน (เช่น 8 ช่อง)
- **ในด่าน:** ชิปเป็นสกิลที่ยิงได้ตาม cooldown / ทรัพยากร — ไม่จั่วเป็นเทิร์น
- **Custom Gauge:** เกจที่ค่อยๆ เต็มจากการสู้ เมื่อเต็ม กดเพื่อเข้า **slow-mo สั้นๆ** แล้วเลือกชิปจาก
  radial menu — ได้ความ tactical แบบ EXE โดย action ไม่หยุดเป็น turn

## ประเภทชิป
| Type | ทรัพยากร | ตัวอย่าง |
|---|---|---|
| Active | cooldown | Overdrive Dash, Reflect Barrier |
| Gauge | เสีย gauge บางส่วน | Element Swap |
| Summon | cooldown ยาว | Decoy Drone |
| Ultimate | full gauge | Slow-Field |
| Passive | ติด deck = มีผลเลย | +charge speed, +i-frame |

ค่าจริงดู `reference-data.md`. ทุกชิปอยู่ใน `data/chips/*.tres`.

## แยก economy ให้ชัด (สำคัญ)
"ชิป" = ของในการต่อสู้/deck. **อย่าใช้คำว่าชิปเป็น unlock currency** (จะสับสนกับ roster).
unlock currency ใช้ชื่อตามจักรวาล: Core, เศษอัญเชิญ ฯลฯ — ดู `05-roster-and-unlock.md`.

## Phasing
- **P0:** ชิป active 2–3 ตัวบน cooldown (พิสูจน์ว่า feel ลื่น)
- **P1:** custom gauge + slow-mo radial
- **P2:** deck builder UI ที่ Hub + passive chips

## Dependencies
- 01 core-action (ต้องมี combat ก่อน)
- 03 element-system (สำหรับ Element Swap chip)

## Definition of Done
- ใช้ชิปกลางการสู้ได้โดยจังหวะ action ไม่สะดุด
- slow-mo radial เลือกได้ภายใน ~1.5s แล้วกลับเข้าเกมต่อเนื่อง
- จัด deck คนละแบบ → playstyle เปลี่ยนจริง
