extends Node2D
var biome: int = 0
var height: float = 110
func setup(b: int) -> void:
	biome = b
	var body := StaticBody2D.new()
	add_child(body)
	var col := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(12,height)
	col.shape = rect
	body.add_child(col)
func _draw() -> void:
	var c: Color = TowerPlatform.PALETTES[biome]
	draw_rect(Rect2(-6,-height/2,12,height),Color("#25243b"))
	draw_rect(Rect2(-4,-height/2+2,8,height-4),c.darkened(0.38))
	for y in range(int(-height/2)+3,int(height/2)-4,9):
		draw_rect(Rect2(-4,y,8,2),c)
		draw_rect(Rect2(-1,y+2,2,6),c.darkened(0.6))
	draw_rect(Rect2(-8,-height/2,16,4),c.lightened(0.2))
