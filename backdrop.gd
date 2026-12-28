extends Control
var biome: int = 0
var scroll: float = 0
var effects: bool = true
var title_screen: bool = true
const SKY := [Color("#30354d"),Color("#433744"),Color("#244740"),Color("#304d68"),Color("#593340"),Color("#39315c")]
const LIGHT := [Color("#e8ba77"),Color("#e2996a"),Color("#b8d37c"),Color("#a7e4e2"),Color("#ff9c63"),Color("#d1b2fa")]
func pixel_rect(x: float,y: float,w: float,h: float,c: Color) -> void:
	draw_rect(Rect2(roundf(x),roundf(y),w,h),c)
func _draw() -> void:
	var c: Color = SKY[biome]
	var light: Color = LIGHT[biome]
	for y in range(0,360,4):
		pixel_rect(0,y,640,4,c.lerp(Color("#141729"),float(y)/470))
	# A stepped moon and sparse stars.
	var mx := 500.0 if title_screen else 510.0
	var my := 72.0
	for radius in [36,42]:
		for angle in range(0,360,4):
			var v := Vector2.from_angle(deg_to_rad(angle))*float(radius)
			pixel_rect(mx+v.x,my+v.y,2,2,light.darkened(0.46))
	for yy in range(-29,30,3):
		var half := sqrt(maxf(0,30*30-yy*yy))
		pixel_rect(mx-half,my+yy,half*2,3,light.darkened(0.13))
	for i in range(70):
		var x := fposmod(i*113.0 + (scroll*0.035 if effects else 0), 680)-20
		var y := fposmod(i*73.0 + (scroll*0.055 if effects else 0), 350)
		pixel_rect(x,y,2 if i%3 else 3,2,Color("#d2bdb0").darkened(0.25))
	# Distant stepped peaks and drifting cloud banks.
	for i in range(15):
		var x := fposmod(i*63.0+(scroll*0.08 if effects else 0),900)-100
		var h := 35+(i*37)%105
		for j in range(0,h,5):
			var w := 8+int(j*0.55)
			pixel_rect(x-w/2,360-h+j,w,5,c.darkened(0.22))
	for i in range(10):
		var x := fposmod(i*97.0+(scroll*0.13 if effects else 0),800)-70
		var y := 75+(i*43)%245
		pixel_rect(x,y,45,3,c.lightened(0.10))
		pixel_rect(x+8,y-3,26,3,c.lightened(0.10))
	if not title_screen: draw_recesses(c,light)
	if title_screen:
		draw_tower()
	else:
		# Receding masonry frames the playable shaft.
		for side in [0,1]:
			var x := 0 if side == 0 else 608
			pixel_rect(x,0,32,360,c.darkened(0.30))
			var offset := int(fposmod(scroll*0.25,16)) if effects else 0
			for y in range(-16,360,16):
				pixel_rect(x,y+offset,32,2,c.darkened(0.40))
				pixel_rect(x+((y/16)%2)*12+12,y+offset,2,14,c.darkened(0.38))
			pixel_rect(30 if side == 0 else 608,0,2,360,light.darkened(0.55))
func draw_recesses(c: Color, light: Color) -> void:
	for x in [74,542]:
		var offset := int(fposmod(scroll*0.18,160)) if effects else 0
		for y in range(-160,360,160):
			var yy := y+offset
			var stone := c.darkened(0.19)
			var rim := c.lightened(0.05)
			pixel_rect(x,yy,24,160,stone)
			pixel_rect(x+2,yy,3,160,rim)
			pixel_rect(x-4,yy+10,32,5,rim)
			pixel_rect(x+6,yy+25,12,38,c.darkened(0.34))
			pixel_rect(x+8,yy+20,8,6,c.darkened(0.34))
			for row in range(72,155,12):
				pixel_rect(x+5,yy+row,17,2,c.darkened(0.27))
			match biome:
				1: pixel_rect(x+7,yy+80,10,4,light.darkened(0.45))
				2:
					for j in range(5): pixel_rect(x+4+j*3,yy+15+j*3,3,5,Color("#648263"))
				3:
					for j in range(3): pixel_rect(x+5+j*5,yy+15,2,8+j*3,light.darkened(0.36))
				4: pixel_rect(x+8,yy+95,8,3,light.darkened(0.35))
				5: pixel_rect(x+10,yy+77,4,7,light.darkened(0.25))
func draw_tower() -> void:
	var dark := Color("#24243c")
	var stone := Color("#77738a")
	var edge := Color("#c3a279")
	var shade := Color("#45445e")
	# Original title illustration, drawn on the same pixel grid as the game.
	for j in range(7):
		var y := 52+j*44
		var w := 32+j*9
		pixel_rect(487-w/2,y,w,46,dark)
		pixel_rect(489-w/2,y+4,w-4,40,stone)
		pixel_rect(489-w/2,y+4,5,40,edge)
		pixel_rect(483+w/2,y+4,5,40,shade)
		for row in range(0,40,8):
			pixel_rect(489-w/2,y+row+5,w-4,2,shade)
			for bx in range(0,w-6,12):
				pixel_rect(490-w/2+bx+(4 if row%16 else 0),y+row+6,2,6,shade)
		pixel_rect(477,y+13,20,24,dark)
		pixel_rect(480,y+16,14,19,Color("#eab975"))
		pixel_rect(483,y+16,3,19,shade)
		pixel_rect(483-w/2,y,w+8,5,edge)
		pixel_rect(483-w/2,y+5,w+8,3,shade)
	pixel_rect(465,43,44,8,edge)
	pixel_rect(470,34,34,9,stone)
	for x in range(469,507,8):
		pixel_rect(x,27,5,9,edge)
	pixel_rect(484,15,6,13,edge)
	pixel_rect(486,9,2,7,Color("#ffe4a5"))
	# A tiny explorer on a projecting ledge.
	pixel_rect(419,225,41,5,edge)
	pixel_rect(422,230,34,4,shade)
	pixel_rect(428,208,9,10,Color("#f0bb70"))
	pixel_rect(427,217,12,7,Color("#b97d61"))
	pixel_rect(428,224,4,3,dark)
	pixel_rect(435,224,4,3,dark)
	pixel_rect(435,210,2,3,dark)
	for i in range(6):
		var x := 345+i*50
		var y := 260+(i*23)%56
		pixel_rect(x,y,36,3,Color("#887d94"))
		pixel_rect(x+7,y-3,23,3,Color("#887d94"))
