extends GutTest
## Smoke test (S1.2) — พิสูจน์ลูป test ทำงาน + pure logic ที่มีตอน P0.
## pure-logic จริง (matchup/gen_stats/breed) จะมา P1/P4/P5 ตาม CLAUDE.md §5.


func test_stats_total() -> void:
	var s := CharacterStats.new()
	s.atk = 8
	s.def = 7
	s.spd = 8
	s.skill = 6
	assert_eq(s.total(), 29, "total() ต้องรวม 4 stat")


func test_stats_weighted_full_dominant() -> void:
	var a := CharacterStats.new()
	a.atk = 10
	var b := CharacterStats.new()
	b.atk = 2
	var w := CharacterStats.weighted(a, b, 1.0)
	assert_eq(w.atk, 10, "น้ำหนัก 1.0 ต้องได้ค่าฝั่ง a เต็ม")


func test_stats_weighted_midpoint() -> void:
	var a := CharacterStats.new()
	a.atk = 10
	var b := CharacterStats.new()
	b.atk = 4
	var w := CharacterStats.weighted(a, b, 0.5)
	assert_eq(w.atk, 7, "กึ่งกลาง (10,4) ต้อง = 7")


func test_player_config_loads() -> void:
	var cfg := load("res://data/characters/player_base.tres")
	assert_not_null(cfg, "player_base.tres ต้องโหลดได้")
	assert_true(cfg.run_max_speed > 0.0, "run_max_speed ต้องเป็นบวก")
	assert_eq(cfg.air_dash_max, 1, "air-dash จำกัด 1 ครั้งต่อการลอย (docs/01)")


func test_chips_load() -> void:
	for path in [
		"res://data/chips/overdrive_dash.tres",
		"res://data/chips/reflect_barrier.tres",
		"res://data/chips/triple_shot.tres",
	]:
		var c := load(path)
		assert_not_null(c, "ชิปต้องโหลดได้: %s" % path)
		assert_true(c.cooldown > 0.0, "ชิป active ต้องมี cooldown > 0")
