extends Resource
class_name MazeParams
## ค่าจูนของ procedural arena (random-seed maze ที่ "มีทางออกเสมอ").
## ทุกค่าอยู่ใน data/levels/*.tres — designer ปรับ balance ได้โดยไม่แตะ logic
## (CLAUDE.md §1 data-driven, §5 ค่าที่ designer แตะ = @export/.tres).
##
## ⚠️ reach (max_step_dx / max_step_rise) คือ "สัญญา" ที่การันตีว่าเดิน/กระโดดถึงกันได้.
## ได้มาจากฟิสิกส์กระโดดใน PlayerConfig (jump_velocity=-372, gravity=1400):
##   max jump height = v^2 / (2g) ≈ 49px  →  ตั้ง rise ปลอดภัย 34px
##   ระยะแนวนอนระหว่างขอบแท่นตอนกระโดด (run 132px/s) ปลอดภัย ~48px
## อย่าตั้งเกินค่าจริงไม่งั้นด่านจะ "ผ่านไม่ได้" — ทำลายหลัก soloable (CLAUDE.md §1.3).

@export_group("Path / reach (สัญญาความเป็นไปได้)")
## จำนวนแท่นบนเส้นทางหลัก (จุดเกิด → ทางออก)
@export var step_count: int = 10
## ระยะ gap แนวนอนสูงสุดระหว่างขอบแท่น (ห้ามเกินระยะกระโดดจริง)
@export var max_step_dx: float = 48.0
@export var gap_min: float = 10.0
## ความสูง "ขึ้น" สูงสุดต่อขั้น (ห้ามเกิน max jump height)
@export var max_step_rise: float = 34.0
## "ลง" ถึงได้เสมอ (แค่ตก) — ใหญ่ได้เพื่อความหลากหลาย
@export var max_step_drop: float = 72.0

@export_group("Platforms")
@export var plat_w_min: float = 46.0
@export var plat_w_max: float = 96.0
@export var plat_thickness: float = 14.0

@export_group("Bounds (world px)")
@export var start_x: float = 40.0
@export var start_y: float = 200.0
## y band ที่แท่นวิ่งได้ (เล็ก = สูง, ใหญ่ = ต่ำ)
@export var top_y: float = 60.0
@export var bottom_y: float = 300.0

@export_group("Enemies")
## โอกาสวางศัตรูต่อแท่น (ไม่นับแท่นเกิด/แท่นทางออก)
@export_range(0.0, 1.0) var enemy_chance: float = 0.55
@export var max_enemies: int = 6

@export_group("Decoys (ให้รู้สึกเป็นเขาวงกต)")
## แท่นแยกที่กระโดดถึงได้แต่ไม่ใช่ทางหลัก — เพิ่มทางเลือก/ของเก็บภายหลัง
@export var decoy_count: int = 4
