extends Node
class_name ChipUser
## ถือ deck ของผู้เล่น (P0 = 3 ช่อง active บน cooldown) + ยิงตามปุ่ม chip_1..3.
## effect จริงเรียกผ่าน player. radial/slow-mo radial เพิ่มใน P1 (docs/02).

signal cooldown_changed(slot: int, remaining: float, total: float)
signal chip_activated(slot: int, chip: Chip)

@export var chips: Array[Chip] = []

var _cd: Array[float] = []
@onready var player: Player = get_parent() as Player


func _ready() -> void:
	_cd.resize(chips.size())
	_cd.fill(0.0)


func _process(delta: float) -> void:
	for i in _cd.size():
		if _cd[i] > 0.0:
			_cd[i] = maxf(_cd[i] - delta, 0.0)
			cooldown_changed.emit(i, _cd[i], chips[i].cooldown)

	for i in mini(chips.size(), 3):
		if Input.is_action_just_pressed("chip_%d" % (i + 1)):
			try_use(i)


func try_use(slot: int) -> bool:
	if slot < 0 or slot >= chips.size():
		return false
	if _cd[slot] > 0.0:
		return false
	var c := chips[slot]
	if not _activate(c):
		return false
	_cd[slot] = c.cooldown
	chip_activated.emit(slot, c)
	cooldown_changed.emit(slot, _cd[slot], c.cooldown)
	return true


func _activate(c: Chip) -> bool:
	if player == null:
		return false
	match c.id:
		&"overdrive_dash":
			player.overdrive_dash()
		&"reflect_barrier":
			player.activate_shield(1.5)
		&"triple_shot":
			player.fire_spread()
		_:
			push_warning("ChipUser: ไม่รู้จัก chip id '%s'" % c.id)
			return false
	return true
