extends RefCounted
class_name TowerGenerator
const STEP: float = 48.0
const CHUNK: float = 240.0
const PLAYER_HALF: float = 6.0
static func tier(index: int) -> int:
	var meters := index * 24
	if meters < 100: return 0
	if meters < 300: return 1
	if meters < 750: return 2
	if meters < 1500: return 3
	if meters < 3000: return 4
	return 5
static func biome(index: int) -> int:
	var t := tier(index)
	return t if t < 5 else (5 + int((index-125)/8))%6
static func width(index: int) -> float:
	return [96.0,88.0,80.0,72.0,64.0,60.0][tier(index)]
# Integrate the same 60 Hz acceleration and gravity used by TowerPlayer.
# The route uses a standing takeoff, a 120 ms reaction margin and 18% reserve.
static func reachable(a: Vector2, b: Vector2, hero: int, source_width: float = 0, target_width: float = 0) -> bool:
	var m := TowerMotion.for_character(hero)
	var dt := 1.0/60.0
	var y := 0.0
	var vy := -m.jump
	var elapsed := 0.0
	var distance := 0.0
	var vx := 0.0
	var rise := a.y - b.y
	var apex := false
	var reached_height := false
	for tick in range(100):
		if tick > 0: vy += m.gravity*dt
		y += vy*dt
		elapsed += dt
		if elapsed > 0.12:
			vx = move_toward(vx,m.speed,m.air_acceleration*dt)
			distance += vx*dt
		if -y >= rise: reached_height = true
		if vy >= 0: apex = true
		if apex and -y <= rise:
			if not reached_height: return false
			var support := maxf(0,source_width/2-PLAYER_HALF-4) + maxf(0,target_width/2-PLAYER_HALF-4)
			return absf(b.x-a.x) <= distance*0.82 + support
	return false
static func graph(route: Array, hero: int) -> Array:
	var points: Array = [Vector2(320,0)]
	points.append_array(route)
	var edges: Array = []
	for i in range(points.size()):
		var next: Array = []
		for j in range(i+1,points.size()):
			if reachable(points[i],points[j],hero): next.append(j)
		edges.append(next)
	return edges
static func valid(route: Array, hero: int) -> bool:
	if route.size()!=5 or route.back()!=Vector2(320,-240): return false
	var edges := graph(route,hero)
	var seen: Dictionary = {0:true}
	for i in range(edges.size()):
		if seen.has(i):
			for j: int in edges[i]: seen[j] = true
	return seen.has(5)
static func generate(run_seed: int,index: int,hero: int,attempt_limit: int = 12,difficulty: int = -1) -> Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(str(run_seed)+":"+str(index))
	var t := clampi(difficulty,0,5) if difficulty>=0 else tier(index)
	for attempt in range(attempt_limit):
		var route: Array = []
		var prev := Vector2(320,0)
		for j in range(1,6):
			var remaining := 5-j
			var spread: float = [28,34,39,43,45,46][t]
			var x := 320.0 if j == 5 else clampf(prev.x+rng.randf_range(-spread,spread),maxf(100,320-remaining*36),minf(540,320+remaining*36))
			var jitter := rng.randf_range(-1.0,1.0)*minf(4,t*0.8) if j != 5 else 0.0
			var p := Vector2(roundf(x),roundf(-j*STEP+jitter))
			route.append(p)
			prev = p
		if valid(route,hero): return route
	# A static center route remains available if all candidates fail.
	var fallback: Array = []
	for j in range(1,6):
		fallback.append(Vector2(320+(24 if j%2 and j<5 else 0),-j*STEP))
	return fallback
static func optional_safe(anchor: Vector2, target: Vector2, kind: int, hero: int, main_width: float) -> bool:
	var amplitude := Vector2(22,0) if kind == 1 else Vector2(0,12) if kind == 2 else Vector2.ZERO
	for i in range(16):
		var p := target + amplitude*sin(TAU*i/16.0)
		if not reachable(anchor,p,hero,main_width,56): return false
		if not reachable(p,anchor,hero,56,main_width): return false
	return true
