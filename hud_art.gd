extends Control
var progress: float = 0
var mist_near: bool = false
var has_mist: bool = true
var show_message: bool = false
func _draw() -> void:
	draw_rect(Rect2(5,4,455,60),Color("#181a2ee8"))
	draw_rect(Rect2(5,4,455,2),Color("#a48a69"))
	draw_rect(Rect2(5,62,455,2),Color("#65536b"))
	draw_rect(Rect2(5,4,3,60),Color("#a48a69"))
	draw_rect(Rect2(619,72,15,216),Color("#1b1c30dc"))
	draw_rect(Rect2(620,74,2,212),Color("#a48a69"))
	for i in range(20):
		var c := Color("#d1a46b") if float(i)/20 <= progress else Color("#51435c")
		draw_rect(Rect2(625,279-i*10,6,6),c)
	if has_mist:
		draw_rect(Rect2(619,294,15,4),Color("#ed91bc") if mist_near else Color("#89658c"))
	if show_message:
		draw_rect(Rect2(5,324,620,30),Color("#1b1c30e8"))
		draw_rect(Rect2(5,324,3,30),Color("#c8a06f"))
