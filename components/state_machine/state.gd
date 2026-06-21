extends Node
class_name State
## Base ของทุก state. reuse กับ player/enemy/boss ได้ (docs/01 architecture).
## state ลูกต่อยอด แล้ว override virtual ตามต้องการ.

## actor เจ้าของ (เซ็ตโดย StateMachine ตอน _ready)
var host: Node = null
## ตัว state machine ที่ถือ state นี้
var fsm: StateMachine = null


## เรียกตอนเข้า state — msg ส่งข้อมูลข้าม state ได้ (เช่น ทิศ knockback)
func enter(_msg: Dictionary = {}) -> void:
	pass


func exit() -> void:
	pass


func handle_input(_event: InputEvent) -> void:
	pass


func update(_delta: float) -> void:
	pass


func physics_update(_delta: float) -> void:
	pass
