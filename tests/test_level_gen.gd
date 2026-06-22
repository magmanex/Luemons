extends GutTest
## ทดสอบ procedural maze: deterministic, "มีทางออกเสมอ" (solvable), ศัตรูอยู่บนแท่น.
## เป็น pure-logic test ตามกฎ repo (CLAUDE.md §5: เขียน test ให้ทุก pure-logic system).

var PARAMS := preload("res://data/levels/arena_default.tres")
var ARENA := preload("res://levels/arena_gen.tscn")


func test_deterministic_same_seed() -> void:
	var a := LevelGen.generate(424242, PARAMS)
	var b := LevelGen.generate(424242, PARAMS)
	assert_eq((a["platforms"] as Array).size(), (b["platforms"] as Array).size(),
		"seed เดียวกันต้องได้จำนวนแท่นเท่ากัน")
	assert_eq(a["spawn"], b["spawn"], "seed เดียวกัน spawn ต้องตรงกัน")
	assert_eq(a["goal"], b["goal"], "seed เดียวกัน goal ต้องตรงกัน")
	assert_eq((a["enemies"] as Array).size(), (b["enemies"] as Array).size(),
		"seed เดียวกันจำนวนศัตรูต้องเท่ากัน")


func test_different_seed_differs() -> void:
	var a := LevelGen.generate(1, PARAMS)
	var b := LevelGen.generate(2, PARAMS)
	assert_ne(a["goal"], b["goal"], "seed ต่างกันผังควรต่างกัน (goal คนละที่)")


func test_always_solvable_many_seeds() -> void:
	# การันตี "มีทางออกเสมอ" — สุ่มหลาย seed ต้องผ่านได้ทุกอัน
	for s in range(0, 60):
		var layout := LevelGen.generate(s * 7919 + 13, PARAMS)
		assert_true(LevelGen.is_path_solvable(layout, PARAMS),
			"seed index %d: เส้นทางหลักต้องเดิน/กระโดดถึงได้ทุกขั้น" % s)


func test_path_has_start_and_goal() -> void:
	var layout := LevelGen.generate(99, PARAMS)
	var path: PackedInt32Array = layout["path"]
	assert_eq(path.size(), PARAMS.step_count, "เส้นทางหลักต้องมีครบ step_count แท่น")
	var plats: Array = layout["platforms"]
	var first: Rect2 = plats[path[0]]
	var last: Rect2 = plats[path[path.size() - 1]]
	# spawn เหนือแท่นแรก, goal เหนือแท่นสุดท้าย
	assert_almost_eq(layout["spawn"].x, first.position.x + first.size.x * 0.5, 0.01,
		"spawn ต้องอยู่กลางแท่นแรก")
	assert_almost_eq(layout["goal"].x, last.position.x + last.size.x * 0.5, 0.01,
		"goal ต้องอยู่กลางแท่นสุดท้าย")


func test_enemies_stand_on_platforms() -> void:
	var layout := LevelGen.generate(7, PARAMS)
	var plats: Array = layout["platforms"]
	var enemies: Array = layout["enemies"]
	assert_lte(enemies.size(), PARAMS.max_enemies, "จำนวนศัตรูต้องไม่เกิน max_enemies")
	for pos in enemies:
		var on_some := false
		for r in plats:
			var rect: Rect2 = r
			# ศัตรูถูกวาง 11px เหนือผิวบน และ x อยู่ในช่วงแท่น
			if pos.x >= rect.position.x and pos.x <= rect.position.x + rect.size.x \
					and absf(pos.y - (rect.position.y - 11.0)) < 0.5:
				on_some = true
				break
		assert_true(on_some, "ศัตรูทุกตัวต้องยืนบนแท่นจริง ไม่ลอยกลางอากาศ")


func test_arena_scene_builds() -> void:
	# integration: instance ด่านจริง → ต้องมีผู้เล่นใน group และมีแท่นถูกสร้าง
	var arena := ARENA.instantiate()
	add_child_autofree(arena)
	await wait_physics_frames(3)
	var player := arena.get_tree().get_first_node_in_group("player")
	assert_not_null(player, "ด่านต้องสร้างผู้เล่น")
	var world := arena.get_node_or_null("World")
	assert_not_null(world, "ด่านต้องมี container World")
	assert_gt(world.get_child_count(), 5, "ต้องมีแท่น/กำแพงถูกสร้างหลายชิ้น")
