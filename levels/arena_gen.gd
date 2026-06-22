extends Node2D
class_name ArenaGen
## ด่าน arena แบบ procedural จาก seed — "เขาวงกตที่มีทางออกเสมอ".
## ผังมาจาก LevelGen (pure, การันตีเดิน/กระโดดถึงทุกขั้น). วางศัตรู + ประตูทางออก
## ตามผังนั้น. ถึงประตู / กด R / ตาย → โหลดด่านใหม่ (seed สุ่มใหม่ถ้า level_seed=0).
## ไม่ hardcode ค่า balance — อยู่ใน params (.tres) ทั้งหมด (CLAUDE.md §1).

@export var params: MazeParams
## 0 = สุ่ม seed ใหม่ทุกครั้งที่โหลด (ผังไม่ซ้ำ); ค่าอื่น = ตรึง seed เดิม (debug)
@export var level_seed: int = 0

const PLAYER := preload("res://actors/player/player.tscn")
const GRUNT := preload("res://actors/enemies/grunt.tscn")
const HUD := preload("res://ui/hud.tscn")
const KILL_ZONE := preload("res://components/kill_zone.gd")

var _seed_used: int = 0
var _cleared: bool = false
var _overlay: CanvasLayer


func _ready() -> void:
	if params == null:
		params = load("res://data/levels/arena_default.tres")
	_seed_used = level_seed if level_seed != 0 else randi()
	var layout := LevelGen.generate(_seed_used, params)
	_build(layout)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("restart"):
		get_tree().reload_current_scene()


# ---------- build ----------
func _build(layout: Dictionary) -> void:
	var bounds: Rect2 = layout["bounds"]

	var bg := ColorRect.new()
	bg.color = Color(0.08, 0.09, 0.14)
	bg.position = bounds.position
	bg.size = bounds.size
	bg.z_index = -10
	add_child(bg)

	var world := Node2D.new()
	world.name = "World"
	add_child(world)
	var actors := Node2D.new()
	actors.name = "Actors"
	add_child(actors)

	# แท่น: ทางหลัก (เขียวอมเทา) vs decoy (ม่วง)
	var path_set := {}
	for idx in (layout["path"] as PackedInt32Array):
		path_set[idx] = true
	var plats: Array = layout["platforms"]
	for i in plats.size():
		var col := Color(0.30, 0.40, 0.45) if path_set.has(i) else Color(0.34, 0.30, 0.42)
		_make_block(world, plats[i].position + plats[i].size * 0.5, plats[i].size, col)

	# กำแพงซ้าย/ขวา กันออกนอกแมพ
	var mid_y := bounds.position.y + bounds.size.y * 0.5
	_make_block(world, Vector2(bounds.position.x + 8.0, mid_y), Vector2(16, bounds.size.y), Color(0.2, 0.2, 0.26))
	_make_block(world, Vector2(bounds.end.x - 8.0, mid_y), Vector2(16, bounds.size.y), Color(0.2, 0.2, 0.26))

	# kill zone ใต้ด่าน (ตกหลุม = ตาย → ด่านใหม่)
	var kz := Area2D.new()
	kz.collision_layer = 0
	kz.collision_mask = 2
	kz.set_script(KILL_ZONE)
	kz.position = Vector2(bounds.position.x + bounds.size.x * 0.5, bounds.end.y + 24.0)
	var kcol := CollisionShape2D.new()
	var krect := RectangleShape2D.new()
	krect.size = Vector2(bounds.size.x + 200.0, 48.0)
	kcol.shape = krect
	kz.add_child(kcol)
	add_child(kz)

	# ผู้เล่น
	var player := PLAYER.instantiate()
	player.position = layout["spawn"]
	actors.add_child(player)
	var cam := player.get_node_or_null("Camera2D") as Camera2D
	if cam != null:
		cam.limit_left = int(bounds.position.x)
		cam.limit_right = int(bounds.end.x)
		cam.limit_top = int(bounds.position.y) - 40
		cam.limit_bottom = int(bounds.end.y) + 40

	# ศัตรู (ตำแหน่งสุ่มจากผัง)
	for pos in (layout["enemies"] as Array):
		var e := GRUNT.instantiate()
		e.position = pos
		actors.add_child(e)

	_make_goal(layout["goal"])

	# HUD หลัง player เข้า group "player" แล้ว
	add_child(HUD.instantiate())
	_make_overlay()


func _make_block(parent: Node, center: Vector2, size: Vector2, color: Color) -> void:
	var body := StaticBody2D.new()
	body.collision_layer = 1
	body.collision_mask = 0
	body.position = center
	var cs := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = size
	cs.shape = shape
	body.add_child(cs)
	var hx := size.x * 0.5
	var hy := size.y * 0.5
	var vis := Polygon2D.new()
	vis.polygon = PackedVector2Array([
		Vector2(-hx, -hy), Vector2(hx, -hy), Vector2(hx, hy), Vector2(-hx, hy)
	])
	vis.color = color
	body.add_child(vis)
	parent.add_child(body)


func _make_goal(pos: Vector2) -> void:
	var goal := Area2D.new()
	goal.name = "Goal"
	goal.collision_layer = 0
	goal.collision_mask = 2  # ตรวจ body ผู้เล่น (layer 2)
	goal.position = pos + Vector2(0, -10)
	var cs := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(22, 40)
	cs.shape = shape
	goal.add_child(cs)
	var vis := Polygon2D.new()
	vis.polygon = PackedVector2Array([
		Vector2(-11, -20), Vector2(11, -20), Vector2(11, 20), Vector2(-11, 20)
	])
	vis.color = Color(0.3, 1.0, 0.5, 0.9)
	goal.add_child(vis)
	var tw := create_tween().set_loops()
	tw.tween_property(vis, "modulate:a", 0.35, 0.6)
	tw.tween_property(vis, "modulate:a", 1.0, 0.6)
	goal.body_entered.connect(_on_goal_body)
	add_child(goal)


func _on_goal_body(body: Node2D) -> void:
	if _cleared or not body.is_in_group("player"):
		return
	_cleared = true
	GameFeel.shake(5.0, 0.3)
	_show_banner("STAGE CLEAR — generating new maze...")
	# โหลดด่านใหม่หลังดีเลย์ (จาก timer callback ปลอดภัย ไม่อยู่ใน physics)
	get_tree().create_timer(1.2).timeout.connect(get_tree().reload_current_scene)


func _make_overlay() -> void:
	_overlay = CanvasLayer.new()
	var info := Label.new()
	info.add_theme_font_size_override("font_size", 7)
	info.position = Vector2(8, 232)
	info.text = "seed %d    R = new maze    reach the green door →" % _seed_used
	_overlay.add_child(info)
	add_child(_overlay)


func _show_banner(text: String) -> void:
	if _overlay == null:
		return
	var banner := Label.new()
	banner.add_theme_font_size_override("font_size", 14)
	banner.text = text
	banner.position = Vector2(60, 120)
	banner.modulate = Color(0.4, 1.0, 0.6)
	_overlay.add_child(banner)
