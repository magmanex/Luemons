extends Node
class_name StateMachine
## StateMachine component — ถือ State ลูกเป็น node, สลับด้วยชื่อ.
## ใส่ใต้ actor ใดก็ได้ (player/enemy/boss) เพื่อ reuse (docs/01).

signal state_changed(state_name: String)

## state เริ่มต้น (ลากใน inspector). ถ้าไม่ตั้ง จะใช้ State ลูกตัวแรก.
@export var initial_state: State

var current: State = null
var _states: Dictionary = {}


func _ready() -> void:
	var host := owner if owner != null else get_parent()
	for child in get_children():
		if child is State:
			_states[child.name.to_lower()] = child
			child.host = host
			child.fsm = self
	if initial_state == null and not _states.is_empty():
		initial_state = _states.values()[0]
	if initial_state != null:
		current = initial_state
		current.enter()
		state_changed.emit(current.name)


func _unhandled_input(event: InputEvent) -> void:
	if current != null:
		current.handle_input(event)


func _process(delta: float) -> void:
	if current != null:
		current.update(delta)


func _physics_process(delta: float) -> void:
	if current != null:
		current.physics_update(delta)


## สลับ state ด้วยชื่อ (case-insensitive). msg ส่งต่อให้ enter().
func transition_to(state_name: String, msg: Dictionary = {}) -> void:
	var key := state_name.to_lower()
	if not _states.has(key):
		push_warning("StateMachine: ไม่พบ state '%s'" % state_name)
		return
	if current == _states[key]:
		return
	if current != null:
		current.exit()
	current = _states[key]
	current.enter(msg)
	state_changed.emit(current.name)


func is_state(state_name: String) -> bool:
	return current != null and current.name.to_lower() == state_name.to_lower()
