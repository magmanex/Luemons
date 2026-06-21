extends Node2D
## กระสุน buster — เคลื่อนตรง, โดน Hurtbox แล้วหาย. reuse Hitbox component.

@onready var hitbox: Hitbox = %Hitbox
@onready var visual: Polygon2D = %Visual

var _vel: Vector2 = Vector2.RIGHT
var _life: float = 1.4


func _ready() -> void:
	hitbox.one_shot = true
	hitbox.hit.connect(_on_hit)


## เรียกหลัง instantiate + add_child. angle_deg = เบี่ยงสำหรับ spread
func setup(dir: int, speed: float, damage: int, charged: bool, angle_deg: float = 0.0) -> void:
	_vel = Vector2(dir, 0.0).rotated(deg_to_rad(angle_deg)) * speed
	rotation = _vel.angle()
	hitbox.damage = damage
	if charged:
		scale = Vector2(1.8, 1.8)
		visual.color = Color(1.0, 0.55, 0.2)


func _physics_process(delta: float) -> void:
	position += _vel * delta
	_life -= delta
	if _life <= 0.0:
		queue_free()


func _on_hit(_hurtbox: Hurtbox) -> void:
	GameFeel.hit_stop(0.04)
	GameFeel.spark(global_position, Color(1.0, 0.9, 0.5), 8)
	queue_free()
