extends Node2D
## กระสุนศัตรู (ระยะไกล) — เล็งทิศใดก็ได้, โดน Hurtbox ผู้เล่นแล้วหาย. reuse Hitbox.
## ต่างจาก buster: เล็งเป็น Vector2 (ไปหาผู้เล่น) และ hitbox อยู่ layer ศัตรู (16) mask=4.

@onready var hitbox: Hitbox = %Hitbox
@onready var visual: Polygon2D = %Visual

var _vel: Vector2 = Vector2.RIGHT
var _life: float = 2.6


func _ready() -> void:
	hitbox.one_shot = true
	hitbox.hit.connect(_on_hit)


## เรียกหลัง instantiate + add_child. dir = ทิศ (จะ normalize ให้)
func setup(dir: Vector2, speed: float, damage: int) -> void:
	_vel = dir.normalized() * speed
	rotation = _vel.angle()
	hitbox.damage = damage


func _physics_process(delta: float) -> void:
	position += _vel * delta
	_life -= delta
	if _life <= 0.0:
		queue_free()


func _on_hit(_hurtbox: Hurtbox) -> void:
	GameFeel.hit_stop(0.03)
	GameFeel.spark(global_position, Color(1.0, 0.5, 0.3), 6)
	queue_free()
