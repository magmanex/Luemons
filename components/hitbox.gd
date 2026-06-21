extends Area2D
class_name Hitbox
## ก่อการโจมตี — ตรวจชน Hurtbox แล้วยื่น HitInfo ให้.
## ใช้กับ buster/charge shot/ศัตรู/บอส (reuse).

signal hit(hurtbox: Hurtbox)

@export var damage: int = 1
@export var knockback_force: float = 0.0
## projectile ติ๊กไว้ → โดนครั้งเดียวแล้วเลิกทำงาน
@export var one_shot: bool = false
@export var element: String = ""

## ผู้ก่อ (เช่น ตัว player) — เซ็ตจากภายนอก ไม่งั้น fallback เป็น owner
var source: Node = null
var _spent: bool = false


func _ready() -> void:
	area_entered.connect(_on_area_entered)


func _on_area_entered(area: Area2D) -> void:
	if _spent or not (area is Hurtbox):
		return
	var info := HitInfo.new()
	info.damage = damage
	info.element = element
	info.source = source if source != null else owner
	var dir := signf((area.global_position - global_position).x)
	if dir == 0.0:
		dir = 1.0
	info.knockback = Vector2(dir * knockback_force, -knockback_force * 0.35)
	(area as Hurtbox).receive(info)
	hit.emit(area)
	if one_shot:
		_spent = true
		set_deferred("monitoring", false)


## เปิดใช้ใหม่ (เช่น buster shot ถูก pool กลับมาใช้)
func reset() -> void:
	_spent = false
	set_deferred("monitoring", true)
