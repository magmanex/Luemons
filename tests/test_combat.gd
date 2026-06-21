extends GutTest
## Diagnose: ยิงโดน dummy → HP ลด? ผู้เล่นโดน contact → HP ลด?

var LEVEL := preload("res://levels/test_level.tscn")
var SHOT := preload("res://actors/projectiles/buster_shot.tscn")


func test_hurtbox_health_resolves() -> void:
	var lvl := LEVEL.instantiate()
	add_child_autofree(lvl)
	await wait_physics_frames(2)
	var dummy := lvl.get_node("Dummy1")
	var hb: Hurtbox = dummy.get_node("Hurtbox")
	assert_not_null(hb.health, "Hurtbox.health ต้อง resolve (ไม่งั้นดาเมจหาย)")


func test_buster_damages_dummy() -> void:
	var lvl := LEVEL.instantiate()
	add_child_autofree(lvl)
	await wait_physics_frames(2)
	var dummy := lvl.get_node("Dummy1")
	var hp: Health = dummy.get_node("Health")
	var before: int = hp.hp
	# ยิงกระสุนทับ dummy ตรงๆ
	var shot := SHOT.instantiate()
	lvl.add_child(shot)
	shot.global_position = dummy.global_position
	shot.setup(1, 100.0, 1, false)
	await wait_physics_frames(3)
	assert_lt(hp.hp, before, "ยิงโดน dummy แล้ว HP ต้องลด")


func test_player_takes_contact_damage() -> void:
	var lvl := LEVEL.instantiate()
	add_child_autofree(lvl)
	var p := lvl.get_node("Player") as Player
	await wait_physics_frames(2)
	var before: int = p.health.hp
	# วาร์ปผู้เล่นไปทับ dummy (มี ContactHitbox)
	var dummy := lvl.get_node("Dummy1")
	p.global_position = dummy.global_position
	await wait_physics_frames(4)
	assert_lt(p.health.hp, before, "ผู้เล่นชน contact hitbox แล้ว HP ต้องลด")


func test_fall_off_map_kills_player() -> void:
	var lvl := LEVEL.instantiate()
	add_child_autofree(lvl)
	var p := lvl.get_node("Player") as Player
	await wait_physics_frames(2)
	# กัน reload_current_scene ระหว่างเทส
	if p.health.died.is_connected(p._on_died):
		p.health.died.disconnect(p._on_died)
	# วาร์ปลงไปใน KillZone (y=440)
	p.global_position = Vector2(320, 450)
	await wait_physics_frames(3)
	assert_eq(p.health.hp, 0, "ตกแมพต้องตายทันที (HP=0)")
