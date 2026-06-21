extends Node
## GameFeel — autoload กลางสำหรับ juice: hit-stop + screen-shake.
## ตั้งใจให้ "ปรับ intensity ได้ + ปิดได้" ตาม game-feel checklist (docs/01).
##
## ใช้งาน:
##   GameFeel.hit_stop(0.05)            # หยุดเวลาสั้นๆ ตอนกระสุนโดน
##   GameFeel.shake(4.0, 0.18)          # สั่นจอ
##   GameFeel.register_camera(cam)      # กล้องลงทะเบียนตัวเองตอน _ready

## ปิด/เปิดได้ทั้งหมด (ผู้เล่นที่เมาภาพปิดได้)
var shake_enabled: bool = true
## สเกลความแรงรวม (0..1+) — accessibility / จูนรสมือ
var shake_intensity_scale: float = 1.0
var hit_stop_enabled: bool = true

var _camera: Camera2D = null
var _shake_amount: float = 0.0
var _shake_decay: float = 0.0
var _hit_stop_active: bool = false


func register_camera(cam: Camera2D) -> void:
	_camera = cam


func _process(delta: float) -> void:
	if _camera == null or _shake_amount <= 0.0:
		return
	# ใช้เวลาจริง (unscaled) เพื่อให้ shake ยังขยับตอน hit-stop
	var real_delta := delta
	if Engine.time_scale > 0.0:
		real_delta = delta / Engine.time_scale
	_shake_amount = maxf(_shake_amount - _shake_decay * real_delta, 0.0)
	var offset := Vector2(
		randf_range(-_shake_amount, _shake_amount),
		randf_range(-_shake_amount, _shake_amount)
	)
	_camera.offset = offset


## หยุดเวลาสั้นๆ (วินาที, เวลาจริง) — เด้งกลับเองอัตโนมัติ
func hit_stop(duration: float, scale: float = 0.0) -> void:
	if not hit_stop_enabled or _hit_stop_active:
		return
	_hit_stop_active = true
	Engine.time_scale = scale
	# timer ที่ไม่สน time_scale ไม่งั้นจะไม่มีวันหมดเวลา (เพราะเวลาถูกหยุด)
	var t := get_tree().create_timer(duration, true, false, true)
	await t.timeout
	Engine.time_scale = 1.0
	_hit_stop_active = false


## สั่นจอ: amount = pixel สูงสุด, duration = วินาที
func shake(amount: float, duration: float) -> void:
	if not shake_enabled or _camera == null:
		return
	_shake_amount = maxf(_shake_amount, amount * shake_intensity_scale)
	if duration > 0.0:
		_shake_decay = (amount * shake_intensity_scale) / duration


## particle burst สั้นๆ (ไม่ต้องมี texture) — feedback ตอนกระสุนโดน/ผู้เล่นเจ็บ
func spark(global_pos: Vector2, color: Color = Color.WHITE, amount: int = 8) -> void:
	var scene := get_tree().current_scene
	if scene == null:
		return
	var p := CPUParticles2D.new()
	p.global_position = global_pos
	p.emitting = true
	p.one_shot = true
	p.amount = amount
	p.lifetime = 0.3
	p.explosiveness = 1.0
	p.spread = 180.0
	p.initial_velocity_min = 40.0
	p.initial_velocity_max = 110.0
	p.gravity = Vector2(0, 240)
	p.scale_amount_min = 1.0
	p.scale_amount_max = 2.0
	p.color = color
	scene.add_child(p)
	get_tree().create_timer(0.6).timeout.connect(p.queue_free)
