extends CharacterBody2D
class_name Grunt
## ศัตรูพื้นฐานมี AI จริง (P1): เดินลาดตระเวน, เห็นผู้เล่นแล้วสู้.
##   • ระยะไกล → ยิงกระสุนเล็งหาผู้เล่น (enemy_shot)
##   • ระยะใกล้ → ท่าฟันประชิด (windup → strike → recover) เปิด MeleeHitbox ชั่วขณะ
## reuse Health/Hurtbox/Hitbox components. ค่าจูนเป็น @export (designer ปรับใน inspector).

@export_group("Stats")
@export var max_hp: int = 4
@export var move_speed: float = 42.0
@export var gravity: float = 1400.0

@export_group("Senses")
## ระยะเห็นผู้เล่นแล้วเข้าโหมดสู้
@export var sight_range: float = 170.0
## ระยะที่เปลี่ยนไปใช้ท่าประชิด
@export var melee_range: float = 28.0

@export_group("Ranged")
@export var fire_interval: float = 1.4
@export var shot_speed: float = 180.0
@export var shot_damage: int = 2

@export_group("Melee")
@export var melee_damage: int = 3
@export var melee_cooldown: float = 1.2
@export var melee_lunge: float = 120.0

const ENEMY_SHOT := preload("res://actors/projectiles/enemy_shot.tscn")

@onready var visual: Polygon2D = %Visual
@onready var health: Health = %Health
@onready var hurtbox: Hurtbox = %Hurtbox
@onready var melee_hitbox: Hitbox = %MeleeHitbox
@onready var muzzle: Marker2D = %Muzzle
@onready var ground_ray: RayCast2D = %GroundRay
@onready var wall_ray: RayCast2D = %WallRay

enum St { PATROL, AIM, MELEE, DEAD }

var _base_color := Color(0.9, 0.55, 0.25)
var facing: int = 1
var _state: int = St.PATROL
var _player: Node2D = null

var _fire_cd: float = 0.0
var _melee_cd: float = 0.0
var _melee_phase: int = -1  # -1 ไม่ตี, 0 windup, 1 strike, 2 recover
var _phase_t: float = 0.0
var _hurt_t: float = 0.0


func _ready() -> void:
	health.max_hp = max_hp
	health.hp = max_hp
	visual.color = _base_color
	health.damaged.connect(_on_damaged)
	health.died.connect(_on_died)
	melee_hitbox.damage = melee_damage
	melee_hitbox.one_shot = true       # โดนครั้งเดียวต่อการฟัน
	melee_hitbox.source = self
	melee_hitbox.set_deferred("monitoring", false)
	_fire_cd = randf_range(0.2, fire_interval)  # desync ฝูงไม่ให้ยิงพร้อมกัน
	_apply_facing()


func _physics_process(delta: float) -> void:
	if _state == St.DEAD:
		return
	_fire_cd = maxf(_fire_cd - delta, 0.0)
	_melee_cd = maxf(_melee_cd - delta, 0.0)

	# แรงโน้มถ่วง (player gravity อยู่ใน config; ศัตรูถือ gravity ของตัวเอง)
	if not is_on_floor():
		velocity.y = minf(velocity.y + gravity * delta, 600.0)
	else:
		velocity.y = 0.0

	_acquire_player()

	# โดนตี → สตันสั้นๆ + เด้ง, ขัดจังหวะทุก action
	if _hurt_t > 0.0:
		_hurt_t -= delta
		velocity.x = move_toward(velocity.x, 0.0, 600.0 * delta)
		move_and_slide()
		return

	match _state:
		St.PATROL:
			_do_patrol(delta)
		St.AIM:
			_do_aim(delta)
		St.MELEE:
			_do_melee(delta)

	move_and_slide()


# ---------- states ----------
func _do_patrol(delta: float) -> void:
	if _player != null and global_position.distance_to(_player.global_position) <= sight_range:
		_face_toward(_player.global_position.x)
		_state = St.AIM
		return
	velocity.x = float(facing) * move_speed
	# กลับตัวเมื่อชนกำแพง หรือถึงขอบแท่น (กันเดินตกเอง)
	if is_on_floor() and (wall_ray.is_colliding() or not ground_ray.is_colliding()):
		facing = -facing
		_apply_facing()
		velocity.x = float(facing) * move_speed


func _do_aim(delta: float) -> void:
	if _player == null:
		_state = St.PATROL
		return
	var dist := global_position.distance_to(_player.global_position)
	if dist > sight_range * 1.15:
		_state = St.PATROL
		return
	_face_toward(_player.global_position.x)
	velocity.x = move_toward(velocity.x, 0.0, 800.0 * delta)
	if dist <= melee_range and _melee_cd <= 0.0:
		_start_melee()
		return
	if _fire_cd <= 0.0:
		_fire()


func _do_melee(delta: float) -> void:
	velocity.x = move_toward(velocity.x, 0.0, 1000.0 * delta)
	_phase_t -= delta
	match _melee_phase:
		0:  # windup (telegraph เหลือง)
			if _phase_t <= 0.0:
				_melee_phase = 1
				_phase_t = 0.12
				melee_hitbox.position.x = float(facing) * 16.0
				melee_hitbox.reset()             # ปลด _spent + เปิด monitoring
				velocity.x = float(facing) * melee_lunge
				visual.color = Color.WHITE
				GameFeel.shake(1.5, 0.08)
		1:  # strike (hitbox เปิด)
			if _phase_t <= 0.0:
				_melee_phase = 2
				_phase_t = 0.25
				melee_hitbox.set_deferred("monitoring", false)
				visual.color = _base_color
		2:  # recover
			if _phase_t <= 0.0:
				_melee_phase = -1
				_melee_cd = melee_cooldown
				_state = St.AIM


# ---------- actions ----------
func _fire() -> void:
	if _player == null:
		return
	var shot := ENEMY_SHOT.instantiate()
	get_parent().add_child(shot)
	shot.global_position = muzzle.global_position
	var dir: Vector2 = _player.global_position - muzzle.global_position
	shot.setup(dir, shot_speed, shot_damage)
	_fire_cd = fire_interval
	GameFeel.spark(muzzle.global_position, Color(1.0, 0.6, 0.3), 4)


func _start_melee() -> void:
	_state = St.MELEE
	_melee_phase = 0
	_phase_t = 0.16
	if _player != null:
		_face_toward(_player.global_position.x)
	visual.color = Color(1.0, 0.9, 0.4)  # telegraph


# ---------- facing ----------
func _face_toward(x: float) -> void:
	var d := signf(x - global_position.x)
	if d != 0.0:
		facing = int(d)
		_apply_facing()


func _apply_facing() -> void:
	visual.scale.x = absf(visual.scale.x) * facing
	muzzle.position.x = absf(muzzle.position.x) * facing
	wall_ray.target_position.x = absf(wall_ray.target_position.x) * facing
	ground_ray.position.x = absf(ground_ray.position.x) * facing


# ---------- misc ----------
func _acquire_player() -> void:
	if _player == null or not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group("player") as Node2D


func _on_damaged(_amount: int, info: HitInfo) -> void:
	visual.color = Color.WHITE
	GameFeel.shake(2.0, 0.1)
	_hurt_t = 0.12
	# ยกเลิกท่าฟันถ้ากำลังตี
	if _state == St.MELEE:
		melee_hitbox.set_deferred("monitoring", false)
		_melee_phase = -1
		_melee_cd = melee_cooldown
		_state = St.AIM
	if info != null and info.knockback != Vector2.ZERO:
		velocity = info.knockback * 0.5
	else:
		velocity.x = float(-facing) * 60.0
	var tw := create_tween()
	tw.tween_property(visual, "color", _base_color, 0.14)


func _on_died() -> void:
	_state = St.DEAD
	melee_hitbox.set_deferred("monitoring", false)
	hurtbox.set_deferred("monitorable", false)
	GameFeel.shake(4.0, 0.2)
	GameFeel.spark(global_position, Color(1.0, 0.6, 0.3), 16)
	queue_free()
