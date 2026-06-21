extends Node2D
## ด่านทดสอบ P0 — gap, กำแพง, แท่นกระโดด, ปล่อง wall-jump.
## ปุ่ม R = รีสตาร์ท (สำหรับลองรสมือซ้ำๆ).


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("restart"):
		get_tree().reload_current_scene()
