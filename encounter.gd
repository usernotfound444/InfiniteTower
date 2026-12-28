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
var announced: bool = false
var biome: int = 0
var defeated: bool = false
var hit_radius: float = 10
var projectile_active: bool = false
var projectile_pos: Vector2
func _ready() -> void:
	origin = position
func _physics_process(dt: float) -> void:
	age += dt
	if defeated: return
	var t := age + phase
	var cycle := fposmod(t,3.2)
	active = true
	warning = false
	projectile_active = false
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
			0: position.x = origin.x + sin(t*2)*12
			1: position = origin + Vector2(sin(t*1.6)*23,cos(t*2.4)*9)
			2: position.y = origin.y - absf(sin(t*2.5))*18
			3:
				warning = cycle > 1.6 and cycle < 2.2
				projectile_active = cycle >= 2.2
				var direction := -1.0 if origin.x > 320 else 1.0
				projectile_pos = origin + Vector2(direction*(12+(cycle-2.2)*110),0)
			4: position.y = origin.y + sin(t*2)*18
			5:
				warning = cycle > 1.2 and cycle < 1.9
				position.x = origin.x + sin(t*4)*16 if cycle > 1.9 else origin.x
			6: position.x = origin.x + sin(t*1.5)*16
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
			2: position = origin + Vector2(cos(t*2)*28,sin(t*2)*15)
		hit_radius = 15
	queue_redraw()
func polygon(points: Array, c: Color) -> void:
	draw_colored_polygon(PackedVector2Array(points),c)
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
					polygon([Vector2(x,6),Vector2(x+3,-7),Vector2(x+6,6)],hot)
			2,8,9:
				draw_rect(Rect2(-12,4,24,4),dark)
				for x in range(-9,10,6):
					var h := 12 if active else 3
					draw_rect(Rect2(x,4-h,3,h),hot)
			3:
				draw_rect(Rect2(-10,-2,20,4),metal)
				polygon([Vector2(10,-5),Vector2(16,0),Vector2(10,5)],hot)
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
			11:
				for y in [-6,0,6]:
					draw_line(Vector2(-12,y),Vector2(9,y),hot,2)
					draw_line(Vector2(4,y-3),Vector2(9,y),hot,2)
	else:
		if category == "guardian":
			draw_rect(Rect2(-13,-15,26,30),dark)
			draw_rect(Rect2(-11,-13,22,25),metal)
			draw_rect(Rect2(-15,-8,4,18),metal.darkened(0.25))
			draw_rect(Rect2(11,-8,4,18),metal.darkened(0.25))
			if archetype == 0:
				draw_rect(Rect2(-9,-18,18,4),hot)
				draw_rect(Rect2(-17,-4,5,12),hot)
				draw_rect(Rect2(12,-4,5,12),hot)
			elif archetype == 1:
				polygon([Vector2(-8,-14),Vector2(0,-23),Vector2(8,-14)],hot)
			else:
				polygon([Vector2(-6,-15),Vector2(0,-22),Vector2(6,-15),Vector2(0,-10)],hot)
			draw_rect(Rect2(-9,-5,18,5),dark)
			draw_rect(Rect2(-6,-4,4,2),hot)
			draw_rect(Rect2(2,-4,4,2),hot)
			draw_rect(Rect2(-4,4,8,4),hot)
		else:
			match archetype:
				0:
					draw_rect(Rect2(-8,-4,16,9),dark)
					draw_rect(Rect2(-6,-5,12,7),metal)
					for x in [-6,-1,4]: draw_rect(Rect2(x,4,3,4),dark)
				1:
					polygon([Vector2(-4,0),Vector2(-14,-8),Vector2(-11,4),Vector2(-4,5)],metal)
					polygon([Vector2(4,0),Vector2(14,-8),Vector2(11,4),Vector2(4,5)],metal)
					draw_rect(Rect2(-4,-5,8,11),dark)
				2:
					polygon([Vector2(-7,-4),Vector2(0,-10),Vector2(7,-4),Vector2(5,4),Vector2(-5,4)],metal)
					draw_line(Vector2(-4,4),Vector2(-7,8),dark,2)
					draw_line(Vector2(4,4),Vector2(7,8),dark,2)
				3:
					draw_rect(Rect2(-7,-7,14,14),dark)
					draw_rect(Rect2(-5,-5,10,10),metal)
					draw_rect(Rect2(5,-2,7,4),dark)
				4:
					draw_rect(Rect2(-4,-9,8,18),metal)
					draw_rect(Rect2(-10,-4,6,3),dark)
					draw_rect(Rect2(4,2,6,3),dark)
				5:
					polygon([Vector2(-9,4),Vector2(-7,-5),Vector2(5,-7),Vector2(10,0),Vector2(7,5)],metal)
					draw_rect(Rect2(-7,4,4,4),dark)
					draw_rect(Rect2(4,4,4,4),dark)
				6:
					draw_rect(Rect2(-8,-8,16,16),dark)
					draw_rect(Rect2(-6,-6,12,12),metal)
					draw_rect(Rect2(-10,-4,4,10),hot)
				7:
					draw_rect(Rect2(-9,-9,18,18),dark)
					draw_rect(Rect2(-7,-7,14,14),metal)
					polygon([Vector2(-6,-8),Vector2(0,-14),Vector2(6,-8)],hot)
			draw_rect(Rect2(-3,-3,6,3),dark)
			draw_rect(Rect2(-2,-3,2,2),hot)
			draw_rect(Rect2(1,-3,2,2),hot)
	if projectile_active:
		var p := projectile_pos-position
		draw_rect(Rect2(p.x-4,p.y-2,8,4),hot)
	if warning:
		draw_string(ThemeDB.fallback_font,Vector2(-3,-17),"!",HORIZONTAL_ALIGNMENT_LEFT,-1,12,Color("#ffe18b"))
