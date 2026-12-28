extends Node2D
class_name TowerPlatform
var width: float = 90
var kind: int = 0
var primary: bool = false
var fall_speed: float = 0
var biome: int = 0
var origin: Vector2
var age: float = 0
var body: StaticBody2D
var touched: float = -1
const PALETTES := [Color("#728098"),Color("#b48661"),Color("#659c70"),Color("#85bfd1"),Color("#c96d50"),Color("#a58bce")]
func setup(w: float, k: int, b: int) -> void:
	width = w
	kind = k
	biome = b
	origin = position
	body = AnimatableBody2D.new() if kind in [1,2,9] else StaticBody2D.new()
	add_child(body)
	var col := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(width,8)
	col.shape = rect
	col.position.y = 4
	col.one_way_collision = kind != 0
	body.add_child(col)
func _physics_process(dt: float) -> void:
	age += dt
	if kind == 1: position.x = origin.x+sin(age*1.7)*22
	if kind == 2: position.y = origin.y+sin(age*1.5)*12
	if kind == 3 and touched >= 0:
		touched += dt
		if touched > 0.65:
			body.collision_layer = 0
			visible = false
		if touched > 4:
			touched = -1
			body.collision_layer = 1
			visible = true
	if kind == 5 and touched >= 0:
		touched += dt
		fall_speed += 900*dt
		position.y += fall_speed*dt
		if touched > 1.5:
			body.collision_layer = 0
			visible = false
	if kind == 9: rotation = sin(age*1.5)*0.17
	if kind == 4 or kind == 10:
		var period := 3.0 if kind == 4 else 2.5
		var on_time := 2.0 if kind == 4 else 1.5
		body.collision_layer = 1 if fmod(age,period)<on_time else 0
		visible = body.collision_layer != 0
	if kind in [1,2,3,4,5,9,10]: queue_redraw()
func _draw() -> void:
	var c: Color = PALETTES[biome]
	draw_rect(Rect2(-width/2,0,width,10),Color("#25283e"))
	draw_rect(Rect2(-width/2+1,2,width-2,6),c.darkened(0.38))
	draw_rect(Rect2(-width/2,0,width,3),c.lightened(0.24))
	for x in range(int(-width/2)+4,int(width/2)-3,12):
		draw_rect(Rect2(x,4,7,2),c)
		match biome:
			0: draw_rect(Rect2(x+3,7,2,2),c.darkened(0.5))
			1: draw_rect(Rect2(x+2,4,2,2),Color("#f2c98e"))
			2:
				draw_rect(Rect2(x,0,5,2),Color("#a0be70"))
				draw_rect(Rect2(x+2,8,2,3),Color("#54734b"))
			3: draw_colored_polygon(PackedVector2Array([Vector2(x,8),Vector2(x+3,12),Vector2(x+5,8)]),c.lightened(0.22))
			4: draw_line(Vector2(x,5),Vector2(x+3,8),Color("#f5aa65"),2)
			5: draw_colored_polygon(PackedVector2Array([Vector2(x,6),Vector2(x+3,3),Vector2(x+6,6),Vector2(x+3,9)]),c.lightened(0.25))
	if kind == 11:
		draw_rect(Rect2(-width/2+4,8,width-8,2),c.lightened(0.28))
	elif kind > 0:
		var mark := Color("#ffe0a0")
		match kind:
			1,8:
				for x in range(int(-width/2)+5,int(width/2)-5,12):
					draw_line(Vector2(x,5),Vector2(x+3,7),mark,2)
					draw_line(Vector2(x+3,7),Vector2(x,9),mark,2)
			2: draw_rect(Rect2(-3,-3,6,2),mark)
			3,5:
				draw_line(Vector2(-8,1),Vector2(-2,8),mark,2)
				draw_line(Vector2(0,2),Vector2(6,8),mark,2)
			4,10:
				if fmod(age,2.5)>1.3: draw_rect(Rect2(-width/2,-2,width,2),mark)
				else: draw_rect(Rect2(-width/2+5,5,width-10,2),mark)
			6: draw_rect(Rect2(-5,3,10,2),mark)
			7: draw_rect(Rect2(-width/2+2,0,width-4,1),Color("#c9f7fa"))
			9: draw_circle(Vector2.ZERO,3,mark)
