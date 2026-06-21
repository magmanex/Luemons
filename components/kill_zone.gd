extends Area2D
class_name KillZone
## โซนตกแมพ/ตายทันที. detect body แล้วฆ่า. reuse ได้ทุกด่าน.
## player → die(); ศัตรู/อื่นๆ → ลบทิ้ง.


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		if body.has_method("die"):
			body.die()
		else:
			get_tree().reload_current_scene()
	else:
		body.queue_free()
