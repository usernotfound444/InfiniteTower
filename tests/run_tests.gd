extends SceneTree
var failures: Array[String] = []
var checks: int = 0
func check(condition: bool, label: String) -> void:
	checks += 1
	if not condition: failures.append(label)
func _initialize() -> void:
	call_deferred("run")
func frames(n: int) -> void:
	for i in range(n): await physics_frame
func run() -> void:
	OS.set_environment("INFINITE_TOWER_TEST","1")
	var started := Time.get_ticks_msec()
	for i in range(10000):
		var hero := i % 4
		var route := TowerGenerator.generate(92831,i,hero)
		check(TowerGenerator.valid(route,hero),"reachable "+str(i))
		check(route == TowerGenerator.generate(92831,i,hero),"determinism "+str(i))
		check(route.back() == Vector2(320,-240),"connection "+str(i))
	check(not TowerGenerator.reachable(Vector2.ZERO,Vector2(200,-48),0),"reject impossible")
	check(not TowerGenerator.reachable(Vector2.ZERO,Vector2(0,-100),2),"reject high jump")
	for hero in range(4):
		check(TowerGenerator.valid(TowerGenerator.generate(42,99,hero,0),hero),"safe fallback "+str(hero))
		check(TowerGenerator.optional_safe(Vector2(320,0),Vector2(355,-12),1,hero,90),"moving envelope "+str(hero))
	var game: Node = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.mode = 2
	game.start_run()
	game.set_physics_process(false)
	var fixture := Node2D.new()
	root.add_child(fixture)
	fixture.position = Vector2(2000,0)
	var floor_body := StaticBody2D.new()
	fixture.add_child(floor_body)
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(100,8)
	shape.shape = rect
	shape.position.y = 4
	floor_body.add_child(shape)
	var p := TowerPlayer.new()
	fixture.add_child(p)
	p.position = Vector2(0,-12)
	await frames(8)
	check(p.is_on_floor(),"floor collision")
	Input.action_press("jump")
	await frames(3)
	Input.action_release("jump")
	var tap_min := p.position.y
	for i in range(45):
		await physics_frame
		tap_min = minf(tap_min,p.position.y)
	p.position = Vector2(0,-12)
	p.velocity = Vector2.ZERO
	await frames(5)
	Input.action_press("jump")
	var hold_min := p.position.y
	for i in range(30):
		await physics_frame
		hold_min = minf(hold_min,p.position.y)
	Input.action_release("jump")
	check(hold_min < tap_min-10,"variable jump height")
	p.position = Vector2(0,-12)
	p.velocity = Vector2.ZERO
	await frames(5)
	Input.action_press("dash")
	await frames(2)
	Input.action_release("dash")
	check(p.dash_time > 0 and not p.dash_ready,"dash starts")
	p.position = Vector2(0,-12)
	p.velocity = Vector2.ZERO
	p.dash_time = 0
	await frames(5)
	Input.action_press("right")
	for i in range(40):
		await physics_frame
		if not p.is_on_floor() and p.grace > 0: break
	Input.action_press("jump")
	await frames(2)
	Input.action_release("jump")
	Input.action_release("right")
	check(p.velocity.y < 0,"coyote jump")
	var wall := StaticBody2D.new()
	fixture.add_child(wall)
	var wc := CollisionShape2D.new()
	var wr := RectangleShape2D.new()
	wr.size = Vector2(8,120)
	wc.shape = wr
	wc.position = Vector2(42,-60)
	wall.add_child(wc)
	p.position = Vector2(25,-45)
	p.velocity = Vector2(100,0)
	Input.action_press("right")
	await frames(4)
	check(p.is_on_wall(),"wall contact")
	Input.action_press("jump")
	await frames(2)
	Input.action_release("jump")
	Input.action_release("right")
	check(p.velocity.x < 0 and p.velocity.y < 0,"wall jump")
	var one := TowerPlatform.new()
	fixture.add_child(one)
	one.position = Vector2(-25,-48)
	one.setup(50,11,0)
	p.position = Vector2(-25,-12)
	p.velocity = Vector2.ZERO
	await frames(5)
	Input.action_press("jump")
	await frames(30)
	Input.action_release("jump")
	await frames(18)
	check(p.is_on_floor() and absf(p.position.y+58)<3,"one-way landing")
	Input.action_press("down")
	await frames(3)
	Input.action_release("down")
	await frames(20)
	check(p.position.y > -40,"one-way drop")
	for hero in range(4):
		p.hero = hero
		p.motion = TowerMotion.for_character(hero)
		p.position = Vector2(0,-12)
		p.velocity = Vector2.ZERO
		await frames(5)
		Input.action_press("jump")
		await frames(3)
		Input.action_release("jump")
		check(p.velocity.y < 0,"character jump "+str(hero))
	var encounter := TowerEncounter.new()
	encounter.category = "enemy"
	encounter.archetype = 3
	encounter.position = Vector2(120,-30)
	fixture.add_child(encounter)
	check(encounter.origin == Vector2(120,-30),"encounter origin")
	encounter.age = 2.3
	encounter._physics_process(0.01)
	check(encounter.projectile_active,"enemy projectile")
	var moving := TowerPlatform.new()
	moving.position = Vector2(150,-40)
	fixture.add_child(moving)
	moving.setup(56,1,0)
	await frames(12)
	check(absf(moving.position.x-150)>1,"moving platform")
	var collapsing := TowerPlatform.new()
	collapsing.position = Vector2(200,-40)
	fixture.add_child(collapsing)
	collapsing.setup(56,3,0)
	collapsing.touched = 0
	await frames(45)
	check(not collapsing.visible and collapsing.body.collision_layer == 0,"collapse warning")
	check(game.score() == 0,"initial score")
	game.coins = 2
	game.relics = 1
	game.guardians = 1
	game.peak = 100
	check(game.score()==550,"score formula")
	check(game.achievement_list().size()>=25,"achievement count")
	check(game.mist_rate(100,2)==0,"practice mist")
	check(game.mist_rate(100,1)>game.mist_rate(100,0),"hardcore mist")
	check(game.mist_rate(10000000,0)<=48,"mist bound")
	game.settings.music = 0.3
	game.save_data.coins = 50
	game.update_achievements()
	game.save_profile()
	game.settings.music = 0.4
	game.save_profile()
	game.settings.music = 0.9
	game.load_profile()
	check(absf(float(game.settings.music)-0.4)<0.001,"settings round trip")
	check(game.save_data.achievements.has("Collect 50 coins"),"achievement unlock")
	var corrupt := FileAccess.open(game.profile_path,FileAccess.WRITE)
	corrupt.store_string("{broken")
	corrupt.close()
	game.load_profile()
	check(absf(float(game.settings.music)-0.3)<0.001,"backup recovery")
	for i in range(30):
		game.player.position.y = -2450
		game._physics_process(1.0/60.0)
		await process_frame
	check(game.base_index>=300,"coordinate rebasing")
	check(game.chunks.size()<=8,"bounded chunks")
	check(absf(game.player.position.y)<2400,"bounded coordinates")
	game.base_index = 100000000
	game.next_index = 100000000
	game.player.position.y = -20
	game._physics_process(1.0/60.0)
	check(game.peak >= 24000000000.0,"very high altitude")
	check(game.chunks.size() <= 8,"high altitude chunk bound")
	check(absf(game.player.position.y)<2400,"high altitude precision")
	for suffix in ["",".bak",".tmp"]:
		var path := ProjectSettings.globalize_path("user://tower_test_profile.json"+suffix)
		if FileAccess.file_exists(path): DirAccess.remove_absolute(path)
	fixture.queue_free()
	game.queue_free()
	await process_frame
	print("Tower tests: ",checks," checks, ",failures.size()," failures, ",Time.get_ticks_msec()-started," ms; 10000 chunks")
	for failure in failures.slice(0,20): print("FAIL: ",failure)
	quit(0 if failures.is_empty() else 1)
