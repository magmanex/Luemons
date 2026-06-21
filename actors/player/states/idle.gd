extends State
## ยืนนิ่งบนพื้น


func physics_update(delta: float) -> void:
	var p: Player = host
	p.apply_horizontal(delta, true)
	p.apply_gravity(delta)
	p.update_facing_from_input()
	p.move_and_slide()

	if not p.is_on_floor():
		fsm.transition_to("Fall")
		return
	if p.has_jump_buffer() and p.can_coyote_jump():
		p.perform_jump()
		fsm.transition_to("Jump")
		return
	if Input.is_action_just_pressed("dash") and p.can_dash():
		fsm.transition_to("Dash")
		return
	if absf(p.get_input_x()) > 0.01:
		fsm.transition_to("Run")
