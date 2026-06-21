extends RefCounted
class_name HitInfo
## ข้อมูลการโจมตี 1 ครั้ง ส่งจาก Hitbox → Hurtbox → Health.
## element ใส่ไว้รอ P1 (docs/03) ตอนนี้ยังไม่ใช้คำนวณ.

var damage: int = 1
var knockback: Vector2 = Vector2.ZERO
var source: Node = null
var element: String = ""
