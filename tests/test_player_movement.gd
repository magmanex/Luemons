extends GutTest
## Integration test — instance ด่านจริง แล้ว step physics ตรวจพฤติกรรม controller.
## ครอบ: gravity/landing, jump, dash, ยิงกระสุน. (แทนการเทสมือที่ทำ headless ไม่ได้)

var LEVEL := preload("res://levels/test_level.tscn")


func _spawn_level() -> Node2D:
	var lvl := LEVEL.instantiate()
	add_child_autofree(lvl)
	return lvl


func _get_player(lvl: Node2D) -> Player:
	return lvl.get_node("Player") as Player


func after_each() -> void:
	# กัน input ค้างข้ามเทส
	for a in ["jump", "dash", "shoot", "move_left", "move_right"]:
		if Input.is_action_pressed(a):
			Input.action_release(a)


func test_player_falls_and_lands() -> void:
	var lvl := _spawn_level()
	var p := _get_player(lvl)
	await wait_physics_frames(2)
	var y0: float = p.global_position.y
	await wait_physics_frames(30)
	assert_gt(p.global_position.y, y0, "ต้องตกลงด้วยแรงโน้มถ่วง (y เพิ่มลงล่าง)")
	# ปล่อยให้ลงพื้น
	await wait_physics_frames(40)
	assert_true(p.is_on_floor(), "สุดท้ายต้องยืนบนพื้น")
	assert_true(p.state_machine.is_state("Idle"), "บนพื้นไม่กดอะไร = Idle")


func test_player_jumps_up() -> void:
	var lvl := _spawn_level()
	var p := _get_player(lvl)
	await wait_physics_frames(60)  # ลงพื้นก่อน
	assert_true(p.is_on_floor(), "ตั้งต้นต้องอยู่บนพื้น")
	var y_ground: float = p.global_position.y

	Input.action_press("jump")
	await wait_physics_frames(2)
	Input.action_release("jump")
	await wait_physics_frames(8)
	assert_lt(p.global_position.y, y_ground, "หลังกระโดดต้องสูงขึ้น (y ลดลง)")


func test_player_dash_moves_horizontally() -> void:
	var lvl := _spawn_level()
	var p := _get_player(lvl)
	await wait_physics_frames(60)
	p.face(1)
	var x0: float = p.global_position.x
	Input.action_press("dash")
	await wait_physics_frames(1)
	Input.action_release("dash")
	await wait_physics_frames(8)
	assert_gt(p.global_position.x, x0 + 10.0, "dash ต้องพาตัวไปข้างหน้าชัดเจน")


func test_buster_spawns_shot() -> void:
	var lvl := _spawn_level()
	var p := _get_player(lvl)
	await wait_physics_frames(60)
	var before := lvl.get_child_count()
	Input.action_press("shoot")
	await wait_physics_frames(2)
	Input.action_release("shoot")
	await wait_physics_frames(1)
	assert_gt(lvl.get_child_count(), before, "ยิง buster ต้องเกิดกระสุนใน scene")
