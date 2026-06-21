extends CanvasLayer
class_name HUD
## HUD ขั้นต่ำ (P0-E.3): HP bar + ช่องชิปพร้อม cooldown.
## หา player จาก group "player" เพื่อไม่ผูกแน่นกับ scene tree.

var _hp_fill: ColorRect
var _hp_label: Label
var _chip_rows: Array = []  # { bg, fill, label, chip }

var _health: Health
var _chip_user: ChipUser


func _ready() -> void:
	var player := get_tree().get_first_node_in_group("player")
	if player == null:
		return
	_health = player.get("health")
	_chip_user = player.find_child("ChipUser", false, false)
	_build_ui()

	if _health:
		_health.health_changed.connect(_on_health_changed)
		_on_health_changed(_health.hp, _health.max_hp)


func _build_ui() -> void:
	# --- HP ---
	_hp_label = Label.new()
	_hp_label.position = Vector2(8, 6)
	_hp_label.add_theme_font_size_override("font_size", 8)
	add_child_to_root(_hp_label)

	var hp_bg := ColorRect.new()
	hp_bg.color = Color(0, 0, 0, 0.6)
	hp_bg.position = Vector2(8, 18)
	hp_bg.size = Vector2(102, 8)
	add_child_to_root(hp_bg)

	_hp_fill = ColorRect.new()
	_hp_fill.color = Color(0.3, 1.0, 0.5)
	_hp_fill.position = Vector2(9, 19)
	_hp_fill.size = Vector2(100, 6)
	add_child_to_root(_hp_fill)

	# --- chips ---
	if _chip_user == null:
		return
	var keys := ["U", "I", "O"]
	for i in mini(_chip_user.chips.size(), 3):
		var c: Chip = _chip_user.chips[i]
		var y := 34 + i * 14
		var bg := ColorRect.new()
		bg.color = Color(0, 0, 0, 0.6)
		bg.position = Vector2(8, y)
		bg.size = Vector2(110, 12)
		add_child_to_root(bg)

		var fill := ColorRect.new()
		fill.color = c.color
		fill.position = Vector2(8, y)
		fill.size = Vector2(110, 12)
		add_child_to_root(fill)

		var label := Label.new()
		label.text = "[%s] %s" % [keys[i], c.display_name]
		label.position = Vector2(11, y + 1)
		label.add_theme_font_size_override("font_size", 8)
		add_child_to_root(label)

		_chip_rows.append({"fill": fill, "label": label, "chip": c})

	_chip_user.cooldown_changed.connect(_on_cooldown_changed)


func add_child_to_root(n: Node) -> void:
	add_child(n)


func _on_health_changed(current: int, maximum: int) -> void:
	if _hp_label:
		_hp_label.text = "HP %d/%d" % [current, maximum]
	if _hp_fill:
		var ratio := float(current) / maxf(float(maximum), 1.0)
		_hp_fill.size.x = 100.0 * ratio
		_hp_fill.color = Color(0.3, 1.0, 0.5).lerp(Color(1.0, 0.3, 0.3), 1.0 - ratio)


func _on_cooldown_changed(slot: int, remaining: float, total: float) -> void:
	if slot < 0 or slot >= _chip_rows.size():
		return
	var row = _chip_rows[slot]
	var ready_ratio := 1.0 - clampf(remaining / maxf(total, 0.01), 0.0, 1.0)
	# fill หดตาม cooldown แล้วเต็มเมื่อพร้อม
	row.fill.size.x = 110.0 * ready_ratio
	row.fill.modulate.a = 1.0 if remaining <= 0.0 else 0.5
