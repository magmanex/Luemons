extends Node2D
## เป้าฝึกซ้อม P0: ยิงโดน→แฟลช+สั่น, ตาย→หายแล้วเกิดใหม่.
## มี ContactHitbox ทำดาเมจผู้เล่นด้วย → ใช้ทดสอบ Hurt/i-frame ไปในตัว.
## (ศัตรู AI จริงเริ่ม P1)

@onready var health: Health = %Health
@onready var visual: Polygon2D = %Visual
@onready var hurtbox: Hurtbox = %Hurtbox
@onready var contact_hitbox: Hitbox = $ContactHitbox

var _base_color := Color(0.85, 0.3, 0.4)
var _respawn := 2.0


func _ready() -> void:
	visual.color = _base_color
	health.damaged.connect(_on_damaged)
	health.died.connect(_on_died)


func _on_damaged(_amount: int, _info: HitInfo) -> void:
	visual.color = Color.WHITE
	GameFeel.shake(2.0, 0.1)
	var tw := create_tween()
	tw.tween_property(visual, "color", _base_color, 0.12)


func _on_died() -> void:
	visual.visible = false
	hurtbox.set_deferred("monitorable", false)
	contact_hitbox.set_deferred("monitoring", false)  # ตายแล้วเลิกทำดาเมจผู้เล่น
	await get_tree().create_timer(_respawn).timeout
	health.hp = health.max_hp
	health.health_changed.emit(health.hp, health.max_hp)
	visual.visible = true
	visual.color = _base_color
	hurtbox.set_deferred("monitorable", true)
	contact_hitbox.set_deferred("monitoring", true)
