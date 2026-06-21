# Reference Data — ตารางข้อมูลในเกมทั้งหมด

ค่าตั้งต้นสำหรับ prototype ทุกค่าปรับ balance ได้ ปลายทางย้ายเข้าไฟล์ `data/*.tres` / `*.json`.

---

## Elements

```
วงจร (A แรงใส่ B): Pyre → Terra → Volt → Tide → Pyre
คู่พิเศษ: Lumen ⇄ Umbra (super-effective ใส่กันทั้งคู่)
```

| Element | ไทย | แรงใส่ | แพ้ | สี (hex) |
|---|---|---|---|---|
| PYRE | ไฟ | Terra | Tide | #FF5A36 |
| TERRA | ดิน/โลหะ | Volt | Pyre | #C98A3C |
| VOLT | ไฟฟ้า | Tide | Terra | #FFD23F |
| TIDE | น้ำ/น้ำแข็ง | Pyre | Volt | #36C5FF |
| LUMEN | แสง | Umbra | Umbra | #F4C95D |
| UMBRA | เงา/อสูร | Lumen | Lumen | #A06CFF |

ตัวคูณดาเมจ: แรงใส่ ×1.5 · ปกติ ×1.0 · ถูกต้าน ×0.75

### Reactions
| ส่วนผสม | ผล |
|---|---|
| Volt + Tide(wet) | chain shock ทั้งพื้น |
| Pyre + oil | burn DoT วงกว้าง |
| Tide→Freeze + ทุบ | shatter โบนัส |
| Pyre + Tide | steam บังวิสัยทัศน์ |
| Lumen + Umbra | annihilation burst (co-op combo) |

---

## Races × Generation (stat 0–10)

| เผ่า | gen | ATK | DEF | SPD | Skill | รวม | หมายเหตุ |
|---|---|---|---|---|---|---|---|
| **Mech** | เด็ก | 8 | 7 | 8 | 6 | **8** | peak — front-load |
| Mech | โต | 8 | 8 | 7 | 6 | 8 | ตัน |
| Mech | แก่ | 7 | 8 | 6 | 5 | 7 | ลดเล็กน้อย (ให้ utility ชดเชย) |
| **Human** | เด็ก | 4 | 3 | 6 | 3 | 4 | อ่อน |
| Human | โต | 9 | 7 | 8 | 8 | **9** | peak — bell |
| Human | แก่ | 4 | 5 | 4 | 6 | 4 | ร่วง |
| **Arcane** | เด็ก | 3 | 3 | 4 | 4 | 3 | อ่อนสุด |
| Arcane | โต | 6 | 5 | 5 | 7 | 6 | ไต่ |
| Arcane | แก่ | 10 | 6 | 5 | 10 | **10** | peak — glass cannon |

แมป archetype → โหมด: Mech→Boss Rush(สั้น) · Human→Campaign(กลาง) · Arcane→Endless(ยาว)

---

## Chips (deck)

| Chip | Type | Effect | Cost |
|---|---|---|---|
| Overdrive Dash | Active | พุ่งทะลุ + i-frame สั้น | CD 6s |
| Reflect Barrier | Active | กำแพงสะท้อนกระสุน | CD 10s |
| Element Swap | Gauge | เปลี่ยนธาตุ buster ชั่วคราว | ½ gauge |
| Decoy Drone | Summon | หุ่นล่อดึง aggro | CD 14s |
| Slow-Field | Ultimate | ลดเวลาทั้งจอ 3s | full gauge |
| (passive) Charge+ | Passive | charge เร็วขึ้น | ติด deck |

deck size ตั้งต้น: 8 ช่อง

---

## Universes

| จักรวาล | ธาตุ | เผ่า | currency |
|---|---|---|---|
| Neo-Cyberion (หุ่นยนต์) | Volt/Terra | Mech | Core |
| Inferna (นรก) | Pyre/Umbra | Demon | เศษวิญญาณ |
| Aethel (สวรรค์) | Lumen | Celestial | ขนนกศักดิ์สิทธิ์ |
| Mystral (เวทมนตร์) | Tide/Arcane | Arcane | เศษอัญเชิญ |
| Drakhaara (มังกร) | Pyre/Terra | Dragon | เกล็ดมังกร |

---

## Sample Roster

| Hunter | จักรวาล | เผ่า | ธาตุ | Signature | Unlock |
|---|---|---|---|---|---|
| Voltaire | Neo-Cyberion | Mech | Volt | Rail Burst | เคลียร์ด้วย Tide combo |
| Cinderwing | Drakhaara | Dragon | Pyre | Ember Dive | เกล็ดมังกร ×5 |
| Seraphel | Aethel | Celestial | Lumen | Judgment Beam | no-hit clear ด่านบอส |
| Morwen | Mystral | Arcane | Umbra | Hex Bloom | เศษอัญเชิญ ×8 |
| Brann | Campaign | Human | Terra | Quake Fist | ปลดล็อกใน gen โต |

---

## Co-op modes

| | Original | Freedom |
|---|---|---|
| camera | ล็อกร่วม | แยกอิสระ |
| แยกกัน | ไม่ได้ | ได้ |
| back-up | — | beacon + revive |
| boss | scale ตามคนในจอ | scale ตามคนในอารีน่า |

---

## Breeding (ตัวอย่าง cross)

`breed(Voltaire[Mech/Volt], Morwen[Arcane/Umbra], dominant=Mech)`
→ ลูก: archetype = Mech (peak เด็ก) · ธาตุ = Volt · สืบ Hex Bloom จาก Morwen
แต่ **เสีย** Rail Burst's charge variant · stats เอียงไป Mech + variance ±
→ เกิด gen เด็ก ต้องเล่นเลี้ยงให้โต

cost ผสม: เพิ่มขึ้นตามรุ่น (F1 ถูก, F2+ แพง/cooldown ยาว) เพื่อคุม explosion
