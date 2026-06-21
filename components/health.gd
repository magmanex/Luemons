extends Node
class_name Health
## 🔒 Health component (P0-C.2) — reuse ทุก actor.
## signal ตั้งชื่อเป็นเหตุการณ์ที่เกิดแล้ว ตาม convention (docs CLAUDE.md §5).

signal damaged(amount: int, info: HitInfo)
signal healed(amount: int)
signal health_changed(current: int, max: int)
signal died

@export var max_hp: int = 16

var hp: int
## ตอน i-frames หลังโดน — เซ็ตจากภายนอก (player) ผ่าน set_invincible()
var invincible: bool = false


func _ready() -> void:
	hp = max_hp


func take_damage(amount: int, info: HitInfo = null) -> bool:
	if invincible or hp <= 0 or amount <= 0:
		return false
	hp = maxi(hp - amount, 0)
	damaged.emit(amount, info)
	health_changed.emit(hp, max_hp)
	if hp == 0:
		died.emit()
	return true


func heal(amount: int) -> void:
	if hp <= 0:
		return
	hp = mini(hp + amount, max_hp)
	healed.emit(amount)
	health_changed.emit(hp, max_hp)


func is_alive() -> bool:
	return hp > 0
