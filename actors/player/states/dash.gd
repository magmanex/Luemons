extends State
## พุ่ง (พื้น + อากาศ). air-dash จำกัดต่อการลอย 1 ครั้ง

var _t: float = 0.0
var _dir: int = 1


func enter(_msg: Dictionary = {}) -> void:
	var p: Player = host
	_t = p.config.dash_time
	_dir = p.facing
	if not p.is_on_floor():
		p.consume_air_dash()
	p.start_dash_cooldown()
	p.velocity.x = _dir * p.config.dash_speed
	p.velocity.y = 0.0
	GameFeel.shake(1.5, 0.1)


func physics_update(delta: float) -> void:
	var p: Player = host
	_t -= delta
	p.velocity.x = _dir * p.config.dash_speed
	p.velocity.y = 0.0  # dash แนวนอนล้วน (กันร่วงระหว่างพุ่ง)
	p.move_and_slide()

	# dash-jump — คงโมเมนตัมพุ่งแล้วกระโดด
	if p.has_jump_buffer() and (p.can_coyote_jump() or not p.is_on_floor()):
		if p.can_coyote_jump():
			p.perform_jump()
			fsm.transition_to("Jump")
			return

	# ชนกำแพง → จบ dash
	if p.wall_direction() == _dir:
		_end(p)
		return
	if _t <= 0.0:
		_end(p)


func _end(p: Player) -> void:
	if p.is_on_floor():
		if absf(p.get_input_x()) > 0.01:
			fsm.transition_to("Run")
		else:
			fsm.transition_to("Idle")
	else:
		fsm.transition_to("Fall")
