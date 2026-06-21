extends Resource
class_name Chip
## ชิป 1 ใบ — ของในการต่อสู้/deck (docs/02). ไม่ใช่ unlock currency.
## P0 ใช้แค่ type ACTIVE (cooldown). type อื่นรอ P1+.

enum Type { ACTIVE, GAUGE, SUMMON, ULTIMATE, PASSIVE }

## คีย์ effect ที่ ChipUser ใช้ match
@export var id: StringName = &""
@export var display_name: String = "Chip"
@export var type: Type = Type.ACTIVE
@export var cooldown: float = 6.0
## สีบน HUD radial/slot
@export var color: Color = Color(0.6, 0.8, 1.0)
