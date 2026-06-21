extends Resource
class_name PlayerConfig
## ค่าจูน movement + combat ทั้งหมดของผู้เล่น (docs/01 P0-A.3).
## designer ปรับใน data/characters/player_base.tres ได้สดโดยไม่แตะ script.
## หน่วย: ความเร็ว px/s, ความเร่ง px/s^2, เวลา วินาที.

@export_group("Run")
@export var run_max_speed: float = 132.0
@export var run_accel: float = 1500.0
@export var run_decel: float = 1800.0
@export var air_accel: float = 1000.0
@export var air_decel: float = 700.0

@export_group("Jump / Gravity")
@export var gravity: float = 1400.0
## ตกเร็วกว่าตอนขึ้น = น้ำหนักแบบ MMX
@export var fall_gravity_mult: float = 1.35
@export var max_fall_speed: float = 420.0
@export var jump_velocity: float = -372.0
## ปล่อยปุ่มเร็ว = ตัดความเร็วขึ้น (variable jump height)
@export_range(0.0, 1.0) var jump_cut_mult: float = 0.45
## ให้อภัย input (docs ~6 frames @60fps)
@export var coyote_time: float = 0.1
@export var jump_buffer_time: float = 0.1

@export_group("Dash")
@export var dash_speed: float = 270.0
@export var dash_time: float = 0.18
@export var dash_cooldown: float = 0.05
## air-dash ต่อการลอย 1 ครั้ง (docs/01)
@export var air_dash_max: int = 1

@export_group("Wall")
@export var wall_slide_speed: float = 72.0
@export var wall_jump_push: float = 150.0
@export var wall_jump_velocity_y: float = -350.0
## ล็อกคุมแนวนอนสั้นๆ หลัง wall-jump เพื่อให้เด้งออกจริง (สั้น = ไต่ต่อเนื่องง่ายขึ้น)
@export var wall_jump_lockout: float = 0.09

@export_group("Combat — Buster")
@export var fire_interval: float = 0.18
@export var shot_speed: float = 330.0
@export var shot_damage: int = 1
@export var charge_time: float = 0.9
@export var charge_shot_speed: float = 380.0
@export var charge_damage: int = 3

@export_group("Defense")
@export var max_hp: int = 16
@export var iframe_time: float = 1.0
@export var hurt_lockout: float = 0.22
