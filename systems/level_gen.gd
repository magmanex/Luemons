extends RefCounted
class_name LevelGen
## 🔒 Pure logic — สร้างผัง arena จาก seed. ไม่แตะ scene tree → unit-test ได้
## (CLAUDE.md §3: pure functions ใน systems/, §5: เขียน GUT test ให้ทุก pure-logic system).
##
## การันตี "มีทางออกเสมอ" by construction: แท่นบนเส้นทางหลักถูกวางให้ขอบห่างกัน
## ≤ max_step_dx และยกสูง ≤ max_step_rise (จากฟิสิกส์กระโดดจริง) — ทุกขั้นจึงกระโดดถึง.
## ลงเตี้ยกว่าถึงได้เสมอ (แค่ตก). seed เดียวกัน → ผังเดิมเป๊ะ (deterministic).
##
## ผลลัพธ์ (Dictionary):
##   platforms : Array[Rect2]      — แท่นทั้งหมด (position = มุมบนซ้าย, .position.y = ผิวบน)
##   path      : PackedInt32Array  — index ของแท่นบนเส้นทางหลักที่การันตีเดินถึง
##   spawn     : Vector2           — จุดเกิดผู้เล่น (เหนือแท่นแรก)
##   goal      : Vector2           — ตำแหน่งประตูทางออก (เหนือแท่นสุดท้าย)
##   enemies   : Array[Vector2]    — จุดวางศัตรู (ยืนบนแท่น)
##   bounds    : Rect2             — ขอบเขตโลกทั้งด่าน (สำหรับกำแพง/kill zone/กล้อง)


## สร้างผังจาก seed. params: MazeParams (.tres). ดูสัญญา reach ในนั้น.
static func generate(seed_value: int, params: MazeParams) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value

	var platforms: Array[Rect2] = []
	var path := PackedInt32Array()

	# --- แท่นเกิด (กว้างหน่อย ยืนสบาย) ---
	var w0 := rng.randf_range(params.plat_w_max * 0.7, params.plat_w_max)
	platforms.append(Rect2(params.start_x, params.start_y, w0, params.plat_thickness))
	path.append(0)

	var cursor_x := params.start_x + w0
	var prev_y := params.start_y

	# --- เส้นทางหลัก: ทุกขั้นกระโดดถึง (สัญญา) ---
	for i in range(1, params.step_count):
		var gap := rng.randf_range(params.gap_min, params.max_step_dx)
		var w := rng.randf_range(params.plat_w_min, params.plat_w_max)
		# dy: ขึ้นได้ไม่เกิน max_step_rise, ลงได้ไม่เกิน max_step_drop
		var dy := rng.randf_range(-params.max_step_rise, params.max_step_drop)
		var ny := clampf(prev_y + dy, params.top_y, params.bottom_y)
		var nx := cursor_x + gap
		platforms.append(Rect2(nx, ny, w, params.plat_thickness))
		path.append(i)
		cursor_x = nx + w
		prev_y = ny

	# --- spawn / goal บนผิวบนของแท่นหัว-ท้าย ---
	var first := platforms[path[0]]
	var last := platforms[path[path.size() - 1]]
	var spawn := Vector2(first.position.x + first.size.x * 0.5, first.position.y - 16.0)
	var goal := Vector2(last.position.x + last.size.x * 0.5, last.position.y - 14.0)

	# --- ศัตรู: สุ่มวางบนแท่นทางหลัก (เว้นแท่นเกิดและแท่นทางออก) ---
	var enemies: Array[Vector2] = []
	for k in range(1, path.size() - 1):
		if enemies.size() >= params.max_enemies:
			break
		if rng.randf() < params.enemy_chance:
			var r := platforms[path[k]]
			enemies.append(Vector2(r.position.x + r.size.x * 0.5, r.position.y - 11.0))

	# --- decoy: แท่นแยกที่กระโดดถึงได้จากแท่นหลัก (ให้รู้สึกเป็นเขาวงกต) ---
	for _d in params.decoy_count:
		var base_idx := path[rng.randi_range(0, path.size() - 1)]
		var base := platforms[base_idx]
		var w := rng.randf_range(params.plat_w_min, params.plat_w_max)
		var side := -1.0 if rng.randf() < 0.5 else 1.0
		var gap := rng.randf_range(params.gap_min, params.max_step_dx)
		var dy := rng.randf_range(-params.max_step_rise, params.max_step_drop)
		var ny := clampf(base.position.y + dy, params.top_y, params.bottom_y)
		var nx: float
		if side < 0.0:
			nx = base.position.x - gap - w
		else:
			nx = base.position.x + base.size.x + gap
		platforms.append(Rect2(nx, ny, w, params.plat_thickness))

	# --- bounds รวมทุกแท่น + เผื่อขอบ ---
	var min_x := INF
	var max_x := -INF
	var min_y := INF
	var max_y := -INF
	for r in platforms:
		min_x = minf(min_x, r.position.x)
		max_x = maxf(max_x, r.position.x + r.size.x)
		min_y = minf(min_y, r.position.y)
		max_y = maxf(max_y, r.position.y + r.size.y)
	var bounds := Rect2(min_x - 40.0, min_y - 80.0,
		(max_x - min_x) + 80.0, (max_y - min_y) + 160.0)

	return {
		"platforms": platforms,
		"path": path,
		"spawn": spawn,
		"goal": goal,
		"enemies": enemies,
		"bounds": bounds,
	}


## ตรวจว่าเส้นทางหลัก "ผ่านได้จริง" (ใช้ใน test/validation).
## ทุกคู่ที่ติดกันต้อง: ก้าวไปข้างหน้า (x เพิ่ม), gap ≤ reach, และยกสูง ≤ reach.
static func is_path_solvable(layout: Dictionary, params: MazeParams) -> bool:
	var platforms: Array = layout["platforms"]
	var path: PackedInt32Array = layout["path"]
	var eps := 0.01
	for i in range(1, path.size()):
		var a: Rect2 = platforms[path[i - 1]]
		var b: Rect2 = platforms[path[i]]
		var gap := b.position.x - (a.position.x + a.size.x)
		var rise := a.position.y - b.position.y  # บวก = b สูงกว่า a
		if gap < -eps:
			return false  # ถอยหลัง/ทับกัน — ไม่ใช่เส้นเดินหน้า
		if gap > params.max_step_dx + eps:
			return false  # gap ไกลเกินกระโดด
		if rise > params.max_step_rise + eps:
			return false  # สูงเกินกระโดด (ลงไม่เช็ค — ตกได้เสมอ)
	return true
