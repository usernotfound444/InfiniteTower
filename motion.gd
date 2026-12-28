extends Resource
class_name TowerMotion
@export var speed: float = 170.0
@export var acceleration: float = 1100.0
@export var air_acceleration: float = 850.0
@export var gravity: float = 900.0
@export var jump: float = 360.0
@export var dash_speed: float = 350.0
@export var coyote: float = 0.10
@export var buffer: float = 0.12

static func for_character(index: int) -> TowerMotion:
	var m := TowerMotion.new()
	match index:
		1: m.speed = 195.0; m.jump = 350.0
		2: m.speed = 155.0; m.jump = 355.0
		3: m.speed = 175.0
	return m
