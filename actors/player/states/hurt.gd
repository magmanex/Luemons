extends State
## โดนตี: knockback + ล็อกคุมสั้นๆ (i-frames จัดการใน player)

var _t: float = 0.0


func enter(_msg: Dictionary = {}) -> void:
	_t = (host as Player).hurt_lockout_time()


func physics_update(delta: float) -> void:
	var p: Player = host
	_t -= delta
	p.apply_gravity(delta)
	# knockback ค่อยๆ หาย ไม่รับ input ระหว่างล็อก
	p.velocity.x = move_toward(p.velocity.x, 0.0, p.config.run_decel * delta)
	p.move_and_slide()

	if _t <= 0.0:
		if p.is_on_floor():
			fsm.transition_to("Idle")
		else:
			fsm.transition_to("Fall")
