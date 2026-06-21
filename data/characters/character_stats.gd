extends Resource
class_name CharacterStats
## 🔒 Stats กลาง (P-1 S1.3) — ใช้ซ้ำทั้ง gen-curve, breeding, roster.
## ตอนนี้ P0 ใช้แค่เป็นฐาน; ฟิลด์ ATK/DEF/SPD/Skill รองรับ docs/06 (reference-data 0–10).

@export_range(0, 10, 1) var atk: int = 5
@export_range(0, 10, 1) var def: int = 5
@export_range(0, 10, 1) var spd: int = 5
@export_range(0, 10, 1) var skill: int = 5


func total() -> int:
	return atk + def + spd + skill


## ผสมแบบถ่วงน้ำหนัก — เผื่อ breeding (docs/07) เรียกใช้ภายหลัง
static func weighted(a: CharacterStats, b: CharacterStats, a_weight: float) -> CharacterStats:
	var out := CharacterStats.new()
	var w: float = clampf(a_weight, 0.0, 1.0)
	out.atk = int(round(a.atk * w + b.atk * (1.0 - w)))
	out.def = int(round(a.def * w + b.def * (1.0 - w)))
	out.spd = int(round(a.spd * w + b.spd * (1.0 - w)))
	out.skill = int(round(a.skill * w + b.skill * (1.0 - w)))
	return out
