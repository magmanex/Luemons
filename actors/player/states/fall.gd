extends State
## กำลังตก (velocity.y >= 0 และไม่อยู่บนพื้น)


func physics_update(delta: float) -> void:
	var p: Player = host
	p.apply_horizontal(delta, false)
	p.apply_gravity(delta)
	p.update_facing_from_input()
	p.move_and_slide()

	# coyote jump — กดกระโดดหลังเพิ่งตกขอบนิดหน่อยยังได้
	if p.has_jump_buffer() and p.can_coyote_jump():
		p.perform_jump()
		fsm.transition_to("Jump")
		return
	if Input.is_action_just_pressed("dash") and p.can_air_dash():
		fsm.transition_to("Dash")
		return
	var wd := p.wall_direction()
	if wd != 0 and signf(p.get_input_x()) == float(wd):
		fsm.transition_to("WallSlide", {"wall": wd})
		return
	if p.is_on_floor():
		if absf(p.get_input_x()) > 0.01:
			fsm.transition_to("Run")
		else:
			fsm.transition_to("Idle")
