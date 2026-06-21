extends CharacterBody2D
class_name Player
## ตัวผู้เล่น. logic การเคลื่อนที่/ยิง รวมศูนย์ที่นี่เป็น helper,
## ส่วน "สลับพฤติกรรม" อยู่ใน State ลูกของ StateMachine (docs/01).
## ค่าทุกตัวมาจาก PlayerConfig (.tres) — ไม่ hardcode.

@export var config: PlayerConfig

@onready var sprite: AnimatedSprite2D = %Sprite
@onready var state_machine: StateMachine = %StateMachine
@onready var health: Health = %Health
@onready var hurtbox: Hurtbox = %Hurtbox
@onready var muzzle: Marker2D = %Muzzle
@onready var wall_check_left: RayCast2D = %WallCheckLeft
@onready var wall_check_right: RayCast2D = %WallCheckRight
@onready var camera: Camera2D = %Camera2D

const BUSTER_SHOT := preload("res://actors/projectiles/buster_shot.tscn")

## หันหน้า: 1 = ขวา, -1 = ซ้าย
var facing: int = 1
var air_dashes_left: int = 0

# timers (วินาที)
var _coyote: float = 0.0
var _jump_buffer: float = 0.0
var _dash_cd: float = 0.0
var _fire_cd: float = 0.0
var _charge: float = 0.0
var _iframe: float = 0.0
var _wall_lock: float = 0.0


func _ready() -> void:
	if config == null:
		config = load("res://data/characters/player_base.tres")
	health.max_hp = config.max_hp
	health.hp = config.max_hp
	health.died.connect(_on_died)
	hurtbox.hit_received.connect(_on_hit_received)
	GameFeel.register_camera(camera)
	# ขับ animation จากชื่อ state: Idle→idle, WallSlide→wall_slide ฯลฯ
	state_machine.state_changed.connect(_on_state_changed)
	if state_machine.current:
		_on_state_changed(state_machine.current.name)


func _on_state_changed(state_name: String) -> void:
	sprite.play(state_name.to_snake_case())


func _physics_process(delta: float) -> void:
	# --- bookkeeping ก่อน state (tree order: parent ก่อน child StateMachine) ---
	if is_on_floor():
		_coyote = config.coyote_time
		air_dashes_left = config.air_dash_max
	else:
		_coyote = maxf(_coyote - delta, 0.0)

	if Input.is_action_just_pressed("jump"):
		_jump_buffer = config.jump_buffer_time
	else:
		_jump_buffer = maxf(_jump_buffer - delta, 0.0)

	_dash_cd = maxf(_dash_cd - delta, 0.0)
	_fire_cd = maxf(_fire_cd - delta, 0.0)
	_wall_lock = maxf(_wall_lock - delta, 0.0)
	_update_iframes(delta)
	_update_shooting(delta)


# ---------- helper: input ----------
func get_input_x() -> float:
	return Input.get_axis("move_left", "move_right")


func update_facing_from_input() -> void:
	var x := get_input_x()
	if x != 0.0 and _wall_lock <= 0.0:
		facing = signi(int(signf(x)))
		_apply_facing()


func face(dir: int) -> void:
	if dir != 0:
		facing = dir
		_apply_facing()


func _apply_facing() -> void:
	if sprite:
		sprite.scale.x = absf(sprite.scale.x) * facing
	if muzzle:
		muzzle.position.x = absf(muzzle.position.x) * facing


# ---------- helper: movement ----------
func apply_horizontal(delta: float, grounded: bool) -> void:
	if _wall_lock > 0.0:
		return
	var target := get_input_x() * config.run_max_speed
	var accel: float
	if absf(target) > 0.01:
		accel = config.run_accel if grounded else config.air_accel
	else:
		accel = config.run_decel if grounded else config.air_decel
	velocity.x = move_toward(velocity.x, target, accel * delta)


func apply_gravity(delta: float) -> void:
	var g := config.gravity
	if velocity.y > 0.0:
		g *= config.fall_gravity_mult
	velocity.y = minf(velocity.y + g * delta, config.max_fall_speed)


# ---------- helper: jump ----------
func has_jump_buffer() -> bool:
	return _jump_buffer > 0.0


func can_coyote_jump() -> bool:
	return _coyote > 0.0


func perform_jump() -> void:
	velocity.y = config.jump_velocity
	_jump_buffer = 0.0
	_coyote = 0.0
	GameFeel.shake(1.5, 0.08)


func cut_jump() -> void:
	if velocity.y < 0.0:
		velocity.y *= config.jump_cut_mult


func perform_wall_jump(wall_dir: int) -> void:
	# wall_dir = ทิศของกำแพง (-1 ซ้าย, 1 ขวา) → เด้งออกตรงข้าม
	velocity.y = config.wall_jump_velocity_y
	velocity.x = -wall_dir * config.wall_jump_push
	_wall_lock = config.wall_jump_lockout
	_jump_buffer = 0.0
	face(-wall_dir)
	air_dashes_left = config.air_dash_max
	GameFeel.shake(2.0, 0.1)


# ---------- helper: dash ----------
func can_dash() -> bool:
	return _dash_cd <= 0.0


func can_air_dash() -> bool:
	return _dash_cd <= 0.0 and air_dashes_left > 0


func start_dash_cooldown() -> void:
	_dash_cd = config.dash_time + config.dash_cooldown


func consume_air_dash() -> void:
	air_dashes_left = maxi(air_dashes_left - 1, 0)


# ---------- helper: wall ----------
## คืนทิศกำแพงที่ติดอยู่ (-1 ซ้าย, 1 ขวา, 0 ไม่ติด)
func wall_direction() -> int:
	if wall_check_right.is_colliding():
		return 1
	if wall_check_left.is_colliding():
		return -1
	return 0


# ---------- combat ----------
func _update_shooting(delta: float) -> void:
	if state_machine and state_machine.is_state("Hurt"):
		return
	if Input.is_action_just_pressed("shoot"):
		_charge = 0.0
		if _fire_cd <= 0.0:
			_fire(false)
	if Input.is_action_pressed("shoot"):
		_charge += delta
	if Input.is_action_just_released("shoot"):
		if _charge >= config.charge_time:
			_fire(true)
		_charge = 0.0


func _fire(charged: bool) -> void:
	var shot := BUSTER_SHOT.instantiate()
	get_parent().add_child(shot)
	shot.global_position = muzzle.global_position
	var speed := config.charge_shot_speed if charged else config.shot_speed
	var dmg := config.charge_damage if charged else config.shot_damage
	shot.setup(facing, speed, dmg, charged)
	_fire_cd = config.fire_interval
	if charged:
		GameFeel.shake(3.0, 0.12)


# ---------- damage / iframe ----------
func _on_hit_received(info: HitInfo) -> void:
	if _iframe > 0.0:
		return
	velocity = info.knockback
	_iframe = config.iframe_time
	health.invincible = true
	GameFeel.hit_stop(0.06)
	GameFeel.shake(4.0, 0.2)
	GameFeel.spark(global_position, Color(1.0, 0.4, 0.4), 12)
	state_machine.transition_to("Hurt", {"knockback": info.knockback})


func _update_iframes(delta: float) -> void:
	if _iframe > 0.0:
		_iframe = maxf(_iframe - delta, 0.0)
		# กระพริบ
		sprite.visible = int(_iframe * 20.0) % 2 == 0
		if _iframe <= 0.0:
			sprite.visible = true
			health.invincible = false


func hurt_lockout_time() -> float:
	return config.hurt_lockout


## ตายทันที (เช่น ตกแมพ) — ข้าม i-frame
func die() -> void:
	if health.hp <= 0:
		return
	health.hp = 0
	health.died.emit()


func _on_died() -> void:
	# P0: รีสตาร์ทด่าน (ยังไม่มี death anim)
	# call_deferred: กันลบ CollisionObject ระหว่าง physics callback (เช่น ตกหลุมตาย)
	get_tree().call_deferred("reload_current_scene")


# ---------- chip effects (เรียกจาก ChipUser) ----------
## Overdrive Dash — พุ่งแรง + อยู่ยงชั่วขณะ
func overdrive_dash() -> void:
	velocity.x = facing * config.dash_speed * 1.7
	velocity.y = 0.0
	_grant_iframes(0.4)
	GameFeel.shake(3.0, 0.15)


## Reflect Barrier — โล่กันทุกอย่างชั่วคราว (P0 = อยู่ยง + วงแหวน)
func activate_shield(duration: float) -> void:
	_grant_iframes(duration)
	var ring := Polygon2D.new()
	var pts := PackedVector2Array()
	for i in 16:
		var a := TAU * i / 16.0
		pts.append(Vector2(cos(a), sin(a)) * 18.0)
	ring.polygon = pts
	ring.color = Color(0.4, 0.8, 1.0, 0.35)
	add_child(ring)
	get_tree().create_timer(duration).timeout.connect(ring.queue_free)


## Triple Shot — ยิง 3 นัดกระจาย
func fire_spread() -> void:
	for angle_deg in [-12.0, 0.0, 12.0]:
		var shot := BUSTER_SHOT.instantiate()
		get_parent().add_child(shot)
		shot.global_position = muzzle.global_position
		shot.setup(facing, config.shot_speed, config.shot_damage, false, angle_deg)
	GameFeel.shake(2.5, 0.1)


func _grant_iframes(t: float) -> void:
	_iframe = maxf(_iframe, t)
	health.invincible = true
