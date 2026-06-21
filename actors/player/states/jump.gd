extends State
## กำลังลอยขึ้น (velocity.y < 0). perform_jump() ถูกเรียกก่อน transition เข้ามาแล้ว


func physics_update(delta: float) -> void:
	var p: Player = host
	p.apply_horizontal(delta, false)
	p.apply_gravity(delta)
	p.update_facing_from_input()

	# variable jump height — ปล่อยปุ่มเร็ว = เตี้ย
	if Input.is_action_just_released("jump"):
		p.cut_jump()

	p.move_and_slide()

	if Input.is_action_just_pressed("dash") and p.can_air_dash():
		fsm.transition_to("Dash")
		return
	if p.is_on_floor():
		fsm.transition_to("Idle")
		return
	if p.velocity.y >= 0.0:
		fsm.transition_to("Fall")
