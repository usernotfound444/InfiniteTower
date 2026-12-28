extends CharacterBody2D
class_name TowerPlayer
signal action(name: String)
var motion: TowerMotion
var hero: int = 0
var skin: int = 0
var reduced_flash: bool = false
var grace: float = 0.0
var buffer: float = 0.0
var dash_time: float = 0.0
var dash_ready: bool = true
var facing: float = 1.0
var clock: float = 0.0
var air_jump: bool = true
var invulnerable: float = 0.0
var locked: bool = false
var boost_speed: float = 0
var boost_jump: float = 0
var wall_lock: float = 0
var climb_stamina: float = 0.9
var controller_sensitivity: float = 1.0
var surface_kind: int = -1
var conveyor_speed: float = 0
var dying: bool = false
var death_clock: float = 0
func _ready() -> void:
	var shape := CollisionShape2D.new()
	var box := RectangleShape2D.new()
	box.size = Vector2(12, 20)
	shape.shape = box
	add_child(shape)
	collision_layer = 2
	collision_mask = 1
	motion = TowerMotion.for_character(hero)
	z_index = 5
func _physics_process(dt: float) -> void:
	if locked: return
	clock += dt
	boost_speed = maxf(0,boost_speed-dt)
	boost_jump = maxf(0,boost_jump-dt)
	wall_lock = maxf(0,wall_lock-dt)
	invulnerable = maxf(0, invulnerable - dt)
	var axis := Input.get_axis("left", "right")
	if absf(axis)<0.99: axis = clampf(axis*controller_sensitivity,-1,1)
	if absf(axis) > 0.1: facing = signf(axis)
	if is_on_floor():
		grace = motion.coyote
		dash_ready = true
		air_jump = true
		climb_stamina = 0.9
	else: grace = maxf(0, grace - dt)
	if Input.is_action_just_pressed("jump"): buffer = motion.buffer
	else: buffer = maxf(0, buffer - dt)
	var wall := is_on_wall() and not is_on_floor()
	if Input.is_action_just_pressed("dash") and dash_ready:
		var direction := Vector2(axis, Input.get_axis("up", "down"))
		if direction.length() < 0.2: direction = Vector2(facing, 0)
		velocity = direction.normalized() * motion.dash_speed
		dash_time = 0.14
		dash_ready = false
		action.emit("dash")
	if dash_time > 0:
		dash_time -= dt
	else:
		if wall_lock <= 0: velocity.x = move_toward(velocity.x, axis * motion.speed * (1.3 if boost_speed > 0 else 1.0) + conveyor_speed, (70.0 if surface_kind == 7 else motion.acceleration if is_on_floor() else motion.air_acceleration) * dt)
		velocity.y = minf(velocity.y + motion.gravity * dt, 440)
		if wall and velocity.y > 65: velocity.y = 65
		if wall and Input.is_action_pressed("up") and climb_stamina>0:
			velocity.y = -85
			climb_stamina = maxf(0,climb_stamina-dt)
		if buffer > 0 and (grace > 0 or wall or (hero == 3 and air_jump)):
			if wall:
				velocity.x = get_wall_normal().x * motion.speed
				wall_lock = 0.14
				action.emit("wall")
			else: action.emit("jump")
			if not wall and grace <= 0: air_jump = false
			velocity.y = -motion.jump * (1.15 if boost_jump > 0 else 1.0)
			grace = 0
			buffer = 0
		if Input.is_action_just_released("jump") and velocity.y < -135:
			velocity.y = -135
		if Input.is_action_just_pressed("down"):
			set_collision_mask_value(1, false)
			get_tree().create_timer(0.18).timeout.connect(func(): set_collision_mask_value(1, true))
	var was_floor := is_on_floor()
	move_and_slide()
	surface_kind = -1
	conveyor_speed = 0
	for i in range(get_slide_collision_count()):
		var collider: Object = get_slide_collision(i).get_collider()
		if collider is StaticBody2D and collider.get_parent() is TowerPlatform and is_on_floor():
			var platform: TowerPlatform = collider.get_parent()
			surface_kind = platform.kind
			if platform.kind == 8: conveyor_speed = 90
			if platform.touched < 0: platform.touched = 0
			if platform.kind == 6: velocity.y = -motion.jump*1.25
	if not was_floor and is_on_floor():
		action.emit("platform" if surface_kind in [1,2,3,4,5,9,10] else "land")
	queue_redraw()
func _process(dt: float) -> void:
	if dying:
		death_clock += dt
		queue_redraw()
func _draw() -> void:
	if invulnerable > 0 and not reduced_flash and int(clock*14)%2 == 0: return
	if dying:
		for i in range(12):
			var p := Vector2.from_angle(i*TAU/12)*death_clock*35
			p.y += death_clock*death_clock*30
			draw_rect(Rect2(roundf(p.x),roundf(p.y),3,3),Color("#e8b579"))
		return
	var colors := [Color("#eebc68"),Color("#79d9e0"),Color("#bc91e9"),Color("#8ed49e")]
	var coat: Color = colors[hero] if skin == 0 else (Color("#d997b2") if skin == 1 else Color("#93b7e8"))
	var running := is_on_floor() and absf(velocity.x)>10
	var stride := int(round(sin(clock*18))) if running else 0
	var bob := -absi(stride) if running else 0
	var dark := Color("#24223b")
	var shade := coat.darkened(0.38)
	var light := coat.lightened(0.27)
	draw_set_transform(Vector2.ZERO,0,Vector2(facing,1))
	# Scarf, hood, face, coat, belt and animated boots.
	draw_rect(Rect2(-10,-3+bob,6,3),Color("#d78565"))
	draw_rect(Rect2(-12,-2+bob,4,2),Color("#f2b478"))
	draw_rect(Rect2(-6,-10+bob,11,10),dark)
	draw_rect(Rect2(-5,-10+bob,9,3),light)
	draw_rect(Rect2(-5,-7+bob,10,5),coat)
	draw_rect(Rect2(-2,-6+bob,8,5),Color("#f5d19a"))
	draw_rect(Rect2(3,-6+bob,2,3),dark)
	draw_rect(Rect2(4,-6+bob,1,1),Color("#fff1c5"))
	if hero == 1: draw_rect(Rect2(-8,-10+bob,4,3),light)
	if hero == 2: draw_rect(Rect2(-7,-6+bob,3,8),shade)
	if hero == 3: draw_rect(Rect2(-7,-12+bob,3,4),light)
	draw_rect(Rect2(-6,-1+bob,11,8),dark)
	draw_rect(Rect2(-5,-1+bob,9,6),coat)
	draw_rect(Rect2(-4,0+bob,3,3),light)
	draw_rect(Rect2(-5,4+bob,9,2),shade)
	draw_rect(Rect2(1,4+bob,2,2),Color("#f6d18a"))
	var arm_y := -2+stride if running else 0
	draw_rect(Rect2(-6,arm_y,3,5),shade)
	draw_rect(Rect2(-6,arm_y+4,3,2),Color("#f5d19a"))
	if dash_time>0:
		for j in range(3): draw_rect(Rect2(-14-j*5,-5+j*4,5,2),light)
	if not is_on_floor() and is_on_wall():
		draw_rect(Rect2(5,-1,3,4),Color("#f5d19a"))
		draw_rect(Rect2(-4,8,3,3),shade)
		draw_rect(Rect2(1,7,4,3),shade)
	else:
		draw_rect(Rect2(-5,6,4,3+stride),shade)
		draw_rect(Rect2(1,6,4,3-stride),shade)
		draw_rect(Rect2(-5,9+stride,5,2),dark)
		draw_rect(Rect2(1,9-stride,5,2),dark)
	draw_set_transform(Vector2.ZERO,0,Vector2.ONE)
