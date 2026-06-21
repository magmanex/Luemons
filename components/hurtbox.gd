extends Area2D
class_name Hurtbox
## รับการโจมตี แล้วส่งต่อให้ Health. แยกจาก Hitbox เพื่อ reuse (docs/01 P0-C.1).

signal hit_received(info: HitInfo)

@export var health: Health


func _ready() -> void:
	# fallback: ถ้าไม่ได้ wire ใน inspector ให้หา Health ที่เป็น sibling เอง
	# (typed-Node export ที่เขียนมือใน .tscn ไม่ resolve — กันดาเมจหายเงียบ)
	if health == null:
		var parent := get_parent()
		if parent != null:
			for child in parent.get_children():
				if child is Health:
					health = child
					break


func receive(info: HitInfo) -> void:
	if health != null:
		health.take_damage(info.damage, info)
	hit_received.emit(info)
