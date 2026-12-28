extends Node2D
class_name TowerEncounter
var category: String = "hazard"
var archetype: int = 0
var phase: float = 0
var age: float = 0
var origin: Vector2
var active: bool = false
var warning: bool = false
var warned: bool = false
var biome: int = 0
var defeated: bool = false
var hit_radius: float = 10
func _ready() -> void:
	origin = position
func _physics_process(dt: float) -> void:
	age += dt
	if defeated: return
	var t := age + phase
	var cycle := fposmod(t,3.2)
	active = true
	warning = false
	if category == "hazard":
		match archetype:
			0: hit_radius = 10
			1,2,3,7,8,10:
				warning = cycle > 1.7 and cycle < 2.3
				active = cycle >= 2.3 and cycle < 3.0
				if archetype == 1 or archetype == 7:
					position.y = origin.y - 55 + (cycle-2.3)*100 if active else origin.y
				if archetype == 3: position.x = origin.x + (cycle-2.3)*80 if active else origin.x
				if archetype == 10: position.y = origin.y - 22*sin(cycle*PI) if active else origin.y
			4,5:
				position.x = origin.x + sin(t*2.1)*19
				position.y = origin.y + (cos(t*2.1)*10 if archetype == 5 else 0)
			6:
				warning = cycle > 1.8 and cycle < 2.4
				active = cycle < 2.4
			9: active = cycle < 2.5; hit_radius = 14
			11: active = cycle < 1.6; warning = cycle > 2.8
	elif category == "enemy":
		match archetype:
			0: position.x = origin.x + sin(t*2)*22
			1: position = origin + Vector2(sin(t*1.6)*23,cos(t*2.4)*9)
			2: position.y = origin.y - absf(sin(t*2.5))*18
			3:
				warning = cycle > 1.6 and cycle < 2.2
				active = cycle < 0.9 or cycle > 2.2
				position.x = origin.x + (cycle-2.2)*34 if cycle > 2.2 else origin.x
			4: position.y = origin.y + sin(t*2)*18
			5:
				warning = cycle > 1.2 and cycle < 1.9
				position.x = origin.x + sin(t*4)*24 if cycle > 1.9 else origin.x
			6: position.x = origin.x + sin(t*1.5)*28
			7: active = cycle < 1.7 or cycle > 2.3; warning = cycle >= 1.7 and cycle <= 2.3
		hit_radius = 10 if archetype != 7 else 14
	else:
		warning = cycle > 1.4 and cycle < 2.2
		active = cycle >= 2.2 and cycle < 2.9
		match archetype:
			0:
				position.x = origin.x + sin(t*2.4)*35
				position.y = origin.y
			1:
				position.x = origin.x + cos(t*1.8)*18
				position.y = origin.y - (cycle-2.2)*42 if active else origin.y
			2:
				position = origin + Vector2(cos(t*2)*28,sin(t*2)*15)
		hit_radius = 15
	queue_redraw()
func _draw() -> void:
	if defeated: return
	var dark := Color("#292338")
	var metal := Color("#bd8066") if biome == 1 else Color("#a08ec0") if biome == 5 else Color("#88b9b7")
	var hot := Color("#ffb66d") if active else Color("#8d7188")
	if warning: hot = Color("#ffe18b")
	if category == "hazard":
		match archetype:
			0,1,7:
				for x in [-8,-2,4]:
					draw_colored_polygon(PackedVector2Array([Vector2(x,6),Vector2(x+3,-7),Vector2(x+6,6)]),hot)
			2,8,9,11:
				draw_rect(Rect2(-12,4,24,4),dark)
				for x in range(-9,10,6):
					var h := 12 if active else 3
					draw_rect(Rect2(x,4-h,3,h),hot)
			3:
				draw_rect(Rect2(-10,-2,20,4),metal)
				draw_colored_polygon(PackedVector2Array([Vector2(10,-5),Vector2(16,0),Vector2(10,5)]),hot)
			4,5,10:
				draw_circle(Vector2.ZERO,10,dark)
				for j in range(6):
					var a := age*3+j*TAU/6
					draw_line(Vector2.from_angle(a)*4,Vector2.from_angle(a)*13,hot,3)
				draw_circle(Vector2.ZERO,3,metal)
			6:
				draw_rect(Rect2(-12,-5,24,10),metal)
				draw_line(Vector2(-8,-4),Vector2(0,3),dark,2)
				draw_line(Vector2(0,3),Vector2(8,-4),dark,2)
	else:
		var w := 13 if category == "guardian" else 8
		var h := 15 if category == "guardian" else 7
		draw_rect(Rect2(-w,-h,w*2,h*2),dark)
		draw_rect(Rect2(-w+2,-h+2,w*2-4,h*2-4),metal)
		draw_rect(Rect2(-w+1,-3,w*2-2,4),dark)
		draw_rect(Rect2(-w+3,-2,3,2),hot)
		draw_rect(Rect2(w-6,-2,3,2),hot)
		if archetype%3 == 1:
			draw_rect(Rect2(-w-5,-h+2,5,3),metal)
			draw_rect(Rect2(w,-h+2,5,3),metal)
		elif archetype%3 == 2:
			draw_colored_polygon(PackedVector2Array([Vector2(-5,-h),Vector2(0,-h-7),Vector2(5,-h)]),hot)
		if category == "guardian":
			draw_rect(Rect2(-4,3,8,4),hot)
			draw_rect(Rect2(-w-4,-8,4,16),metal)
			draw_rect(Rect2(w,-8,4,16),metal)
	if warning:
		draw_string(ThemeDB.fallback_font,Vector2(-3,-17),"!",HORIZONTAL_ALIGNMENT_LEFT,-1,12,Color("#ffe18b"))
