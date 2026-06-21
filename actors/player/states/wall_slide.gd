extends State
## เกาะกำแพงไถลลง + wall-jump (หัวใจแนวตั้ง MMX)

var _wall: int = 1


func enter(msg: Dictionary = {}) -> void:
	var p: Player = host
	_wall = msg.get("wall", p.wall_direction())
	if _wall == 0:
		_wall = 1
	p.air_dashes_left = p.config.air_dash_max  # แตะกำแพง = รีเซ็ต air-dash
	p.face(-_wall)  # หันออกจากกำแพง


func physics_update(delta: float) -> void:
	var p: Player = host
	var wd := p.wall_direction()

	# หลุดกำแพง / ถึงพื้น
	if wd == 0 or p.is_on_floor():
		_exit_to_ground_or_air(p)
		return

	# wall-jump
	if p.has_jump_buffer():
		p.perform_wall_jump(wd)
		fsm.transition_to("Jump")
		return

	# air-dash ออกจากกำแพง
	if Input.is_action_just_pressed("dash") and p.can_dash():
		fsm.transition_to("Dash")
		return

	# กดออกจากกำแพง = ปล่อย
	if signf(p.get_input_x()) == float(-wd):
		fsm.transition_to("Fall")
		return

	# ไถลลงด้วยความเร็วจำกัด + ดันเข้ากำแพงเบาๆ เพื่อคงสัมผัส
	p.velocity.x = wd * 16.0
	p.velocity.y = minf(p.velocity.y + p.config.gravity * delta, p.config.wall_slide_speed)
	p.face(-wd)
	p.move_and_slide()


func _exit_to_ground_or_air(p: Player) -> void:
	if p.is_on_floor():
		fsm.transition_to("Idle")
	else:
		fsm.transition_to("Fall")
