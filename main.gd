extends Node2D
const HEROES := ["Wanderer","Swiftblade","Stoneguard","Windcaller"]
const BIOMES := ["Forgotten Foundation","Ironworks","Overgrown Sanctum","Frostspire","Ember Citadel","Celestial Ruins"]
const DESCRIPTIONS := ["Balanced explorer","Fast and fragile","Steady, four hearts","A second aerial jump"]
var world: Node2D
var player: TowerPlayer
var camera: Camera2D
var sky: Control
var ui: CanvasLayer
var hud: Label
var panel: PanelContainer
var chunks: Array = []
var base_index: int = 0
var next_index: int = 0
var run_seed: int = 1
var hero: int = 0
var mode: int = 0
var state: String = "menu"
var mist: float = 160
var peak: float = 0
var coins: int = 0
var relics: int = 0
var hp: int = 3
var elapsed: float = 0
var guardians: int = 0
var save_data: Dictionary = {}
var settings: Dictionary = {"shake":true,"particles":true,"effects":true,"music":0.5,"sfx":0.7,"master":0.8,"ambience":0.35,"flash":false,"fullscreen":false,"ui_scale":1.0,"deadzone":0.22,"sensitivity":1.0,"quality":2}
var audio: AudioStreamPlayer
var message: Label
var message_time: float = 0
var tutorial: bool = true
var practice_level: int = 0
var ability: String = "Shield"
var shield: float = 0
var pickup_count: int = 0
var menu_page: String = ""
var sound_bank: Dictionary = {}
var remap_action: String = ""
var last_input_pad: bool = false
var music_player: AudioStreamPlayer
var ambience_player: AudioStreamPlayer
var music_key: String = ""
var ambience_key: int = -1
var skin: int = 0
var bursts: Array = []
var last_unlocked: Array = []
var tutorial_step: int = 0
var last_prompt: String = ""
var profile_path: String = "user://profile.json"
var hud_art: Control
var ui_theme: Theme
var sound_tick: int = 0
var run_walls: int = 0
var run_dashes: int = 0
var run_flawless: int = 0
var biome_damage: bool = false
var current_biome: int = 0
var qa_mode: bool = false
var quitting: bool = false
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	get_tree().auto_accept_quit = false
	if OS.get_environment("INFINITE_TOWER_TEST") == "1": profile_path = "user://tower_test_profile.json"
	qa_mode = OS.get_cmdline_user_args().has("--qa-capture")
	if not qa_mode: load_profile()
	setup_input()
	var back := CanvasLayer.new()
	back.layer = -10
	add_child(back)
	sky = preload("res://backdrop.gd").new()
	back.add_child(sky)
	sky.size = Vector2(640,360)
	sky.mouse_filter = Control.MOUSE_FILTER_IGNORE
	camera = Camera2D.new()
	add_child(camera)
	camera.position = Vector2(320,-100)
	ui_theme = make_theme()
	ui = CanvasLayer.new()
	add_child(ui)
	hud_art = preload("res://hud_art.gd").new()
	ui.add_child(hud_art)
	hud_art.size = Vector2(640,360)
	hud_art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud = Label.new()
	ui.add_child(hud)
	hud.position = Vector2(12,8)
	hud.add_theme_font_override("font",preload("res://assets/everreach.ttf"))
	hud.add_theme_font_size_override("font_size",15)
	hud.add_theme_constant_override("line_spacing",1)
	hud.add_theme_color_override("font_color", Color("#ffe2a2"))
	hud.add_theme_color_override("font_outline_color", Color("#17182c"))
	hud.add_theme_constant_override("outline_size", 4)
	message = Label.new()
	ui.add_child(message)
	message.position = Vector2(12,328)
	message.add_theme_font_size_override("font_size", 13)
	message.add_theme_constant_override("outline_size", 4)
	audio = AudioStreamPlayer.new()
	add_child(audio)
	audio.process_mode = Node.PROCESS_MODE_ALWAYS
	music_player = AudioStreamPlayer.new()
	add_child(music_player)
	music_player.process_mode = Node.PROCESS_MODE_ALWAYS
	music_player.finished.connect(music_player.play)
	ambience_player = AudioStreamPlayer.new()
	add_child(ambience_player)
	ambience_player.process_mode = Node.PROCESS_MODE_ALWAYS
	ambience_player.finished.connect(ambience_player.play)
	for n in ["jump","dash","land","coin","hit","menu","wall","relic","heal","warning","guardian","death","platform"]:
		var asset: String = str(n)+"_sfx" if n in ["menu","guardian"] else str(n)
		var path: String = "res://audio/" + asset + ".wav"
		if ResourceLoader.exists(path): sound_bank[n] = load(path)
	apply_settings()
	show_menu("main")
	if qa_mode:
		save_data.custom_seed = 123
		var driver := preload("res://qa_driver.gd").new()
		driver.game = self
		add_child(driver)
func setup_input() -> void:
	var keys := {"left":[KEY_A,KEY_LEFT],"right":[KEY_D,KEY_RIGHT],"up":[KEY_W,KEY_UP],"down":[KEY_S,KEY_DOWN],"jump":[KEY_SPACE],"dash":[KEY_SHIFT],"interact":[KEY_E],"ability":[KEY_Q],"pause":[KEY_ESCAPE],"restart":[KEY_R]}
	for a: String in keys:
		if not InputMap.has_action(a): InputMap.add_action(a)
		for k: int in keys[a]:
			var e := InputEventKey.new()
			e.keycode = k
			InputMap.action_add_event(a,e)
	var buttons := {"jump":[JOY_BUTTON_A],"dash":[JOY_BUTTON_B,JOY_BUTTON_RIGHT_SHOULDER],"interact":[JOY_BUTTON_X],"ability":[JOY_BUTTON_Y],"pause":[JOY_BUTTON_START],"left":[JOY_BUTTON_DPAD_LEFT],"right":[JOY_BUTTON_DPAD_RIGHT],"up":[JOY_BUTTON_DPAD_UP],"down":[JOY_BUTTON_DPAD_DOWN]}
	for a: String in buttons:
		for b: int in buttons[a]:
			var e := InputEventJoypadButton.new()
			e.button_index = b
			InputMap.action_add_event(a,e)
	for pair in [["left",-1.0],["right",1.0]]:
		var e := InputEventJoypadMotion.new()
		e.axis = JOY_AXIS_LEFT_X
		e.axis_value = pair[1]
		InputMap.action_add_event(pair[0],e)
	for a in keys: InputMap.action_set_deadzone(a,float(settings.get("deadzone",0.22)))
	if save_data.has("bindings"):
		for a: String in save_data.bindings:
			if InputMap.has_action(a):
				for ev: InputEvent in InputMap.action_get_events(a):
					if ev is InputEventKey: InputMap.action_erase_event(a,ev)
				var e := InputEventKey.new()
				e.keycode = int(save_data.bindings[a])
				InputMap.action_add_event(a,e)
	if save_data.has("pad_bindings"):
		for a: String in save_data.pad_bindings:
			if InputMap.has_action(a):
				for old: InputEvent in InputMap.action_get_events(a):
					if old is InputEventJoypadButton: InputMap.action_erase_event(a,old)
				var binding := InputEventJoypadButton.new()
				binding.button_index = int(save_data.pad_bindings[a])
				InputMap.action_add_event(a,binding)
func _input(e: InputEvent) -> void:
	var old_pad := last_input_pad
	if e is InputEventJoypadButton or e is InputEventJoypadMotion: last_input_pad = true
	if e is InputEventKey or e is InputEventMouseButton: last_input_pad = false
	if old_pad != last_input_pad and state == "playing":
		notify("Y ability · B dash · A jump" if last_input_pad else "Q ability · Shift dash · Space jump")
	if remap_action != "" and ((e is InputEventKey and e.pressed and not e.echo) or (e is InputEventJoypadButton and e.pressed)):
		if e is InputEventKey and e.keycode == KEY_ESCAPE:
			pass
		elif e is InputEventKey:
			for old: InputEvent in InputMap.action_get_events(remap_action):
				if old is InputEventKey: InputMap.action_erase_event(remap_action,old)
			InputMap.action_add_event(remap_action,e)
			if not save_data.has("bindings"): save_data.bindings = {}
			save_data.bindings[remap_action] = int(e.keycode)
			save_profile()
		elif e is InputEventJoypadButton:
			for old: InputEvent in InputMap.action_get_events(remap_action):
				if old is InputEventJoypadButton: InputMap.action_erase_event(remap_action,old)
			var binding := InputEventJoypadButton.new()
			binding.button_index = e.button_index
			InputMap.action_add_event(remap_action,binding)
			if not save_data.has("pad_bindings"): save_data.pad_bindings = {}
			save_data.pad_bindings[remap_action] = int(e.button_index)
			save_profile()
		remap_action = ""
		show_menu("controls")
		get_viewport().set_input_as_handled()
		return
	if e.is_action_pressed("pause"):
		if state == "playing": pause_game()
		elif state == "paused": resume_game()
		elif state == "menu" and menu_page != "main": show_menu("main")
	if state == "dead" and e.is_action_pressed("restart"): start_run()
	if state == "playing" and e.is_action_pressed("ability") and ability != "":
		match ability.to_lower():
			"shield": shield = 5.0
			"dash": player.dash_ready = true
			"speed": player.boost_speed = 5.0
			"jump": player.boost_jump = 5.0
			"rare": shield = 3.0; player.boost_speed = 3.0
		notify(ability + " activated")
		ability = ""
		play_sound("relic")
	if state != "playing" and e.is_action_pressed("interact"):
		pass
func play_sound(n: String) -> void:
	if DisplayServer.get_name() == "headless": return
	var now := Time.get_ticks_msec()
	if now-sound_tick < 45: return
	sound_tick = now
	if sound_bank.has(n):
		audio.stream = sound_bank[n]
		audio.play()
func notify(t: String) -> void:
	message.text = t
	message_time = 3.0
func start_run() -> void:
	if is_instance_valid(world): world.queue_free()
	world = Node2D.new()
	world.process_mode = Node.PROCESS_MODE_PAUSABLE
	add_child(world)
	base_index = 0
	next_index = 0
	chunks.clear()
	bursts.clear()
	camera.offset = Vector2.ZERO
	run_seed = randi_range(1,2147483646)
	if save_data.has("custom_seed") and int(save_data.custom_seed) != 0: run_seed = int(save_data.custom_seed)
	mist = 160
	peak = 0
	coins = 0
	relics = 0
	guardians = 0
	run_walls = 0
	run_dashes = 0
	run_flawless = 0
	biome_damage = false
	current_biome = 0
	elapsed = 0
	hp = 4 if hero == 2 else (2 if hero == 1 else 3)
	if mode == 1: hp = 1
	shield = 0
	ability = ["Shield","Dash","Shield","Jump"][hero]
	tutorial_step = 0
	tutorial = not bool(save_data.get("skip_tutorial",false))
	var floor_p := TowerPlatform.new()
	world.add_child(floor_p)
	floor_p.position = Vector2(320,0)
	floor_p.setup(160,0,0)
	player = TowerPlayer.new()
	player.hero = hero
	player.skin = skin
	player.reduced_flash = bool(settings.flash)
	player.controller_sensitivity = float(settings.sensitivity)
	world.add_child(player)
	player.position = Vector2(320,-12)
	player.action.connect(on_action)
	camera.position = Vector2(320,-105)
	state = "playing"
	get_tree().paused = false
	clear_panel()
	ensure_chunks(0)
	notify(("Move with the stick. Hold A to jump." if last_input_pad else "Move with A / D. Hold Space to jump higher.") if tutorial else "Ascend the tower")
func on_action(n: String) -> void:
	if n == "wall": run_walls += 1
	if n == "dash": run_dashes += 1
	play_sound(n)
	if bool(settings.particles) and is_instance_valid(player) and n in ["jump","wall","dash","land"]:
		bursts.append({"pos":player.position,"life":0.35,"seed":randi_range(1,10000)})
	if n == "wall": notify("Wall kick!")
	if n == "dash" and tutorial_step == 2:
		tutorial_step = 3
		notify("Collect coins and keep ahead of the mist.")
func ensure_chunks(current: int) -> void:
	while next_index <= current + 3:
		var index := next_index
		var node := Node2D.new()
		world.add_child(node)
		node.position.y = -(index - base_index) * 240
		var biome := TowerGenerator.biome(index)
		var level := mini(5,TowerGenerator.tier(index)+practice_level) if mode == 2 else TowerGenerator.tier(index)
		var ledge_width: float = [96,88,80,72,64,60][level]
		var route := TowerGenerator.generate(run_seed,index,hero,12,level)
		var wall_x := 0.0
		for p: Vector2 in route: wall_x = maxf(wall_x,p.x)
		wall_x += ledge_width/2+22
		if wall_x > 590:
			wall_x = 640
			for p: Vector2 in route: wall_x = minf(wall_x,p.x)
			wall_x -= ledge_width/2+22
		var wall := preload("res://wall.gd").new()
		node.add_child(wall)
		wall.position = Vector2(wall_x,-112)
		wall.setup(biome)
		var items: Array = []
		for j in range(route.size()):
			var p: Vector2 = route[j]
			var plat := TowerPlatform.new()
			node.add_child(plat)
			plat.position = p
			plat.primary = true
			plat.setup(ledge_width,11,biome)
			if j % 2 == 0:
				items.append({"pos":p + Vector2(0,-17),"type":"coin","used":false})
		var rng := RandomNumberGenerator.new()
		rng.seed = hash(str(run_seed)+"/"+str(index))
		for j in range(2):
			var anchor: Vector2 = route[1 if j == 0 else 3]
			var target := anchor + Vector2(-76 if j == 0 else 76,-12)
			target.x = clampf(target.x,55,585)
			var kind := 1+(index*2+j)%11 if index>=4 else 11
			if index%7 == 0 and j == 0: kind = 0
			if not TowerGenerator.optional_safe(anchor,target,kind,hero,ledge_width):
				kind = 11
			var opt := TowerPlatform.new()
			node.add_child(opt)
			opt.position = target
			opt.setup(56,kind,biome)
			items.append({"pos":target+Vector2(0,-17),"type":"relic" if j == 1 and index%3 == 0 else "coin","used":false})

		if index > 4:
			items.append({"pos":Vector2(320,-65),"type":["shield","dash","speed","jump","rare"][index%5],"used":false})
			var h := TowerEncounter.new()
			h.category = "hazard"
			h.archetype = [[0,6],[4,5,11],[3,6,9],[1,7,11],[2,8,10],[4,8,11]][biome][index%3 if biome!=0 else index%2]
			h.biome = biome
			h.phase = rng.randf_range(0,3)
			h.position = Vector2(route[2]) + Vector2(ledge_width/2-10,0)
			node.add_child(h)
			items.append({"pos":h.position,"type":"hazard","used":false,"node":h})
		if index > 12:
			var e := TowerEncounter.new()
			e.category = "enemy"
			e.archetype = int(index/2)%8
			e.biome = biome
			e.phase = rng.randf_range(0,3)
			e.position = Vector2(route[3]) + Vector2(0,-8)
			node.add_child(e)
			items.append({"pos":e.position,"type":"enemy","used":false,"node":e})
		if index > 0 and index%8 == 0:
			var g := TowerEncounter.new()
			g.category = "guardian"
			g.archetype = int(index/8-1)%3
			g.biome = biome
			g.phase = rng.randf_range(0,3)
			g.position = Vector2(route[1]) + Vector2(28,-14)
			node.add_child(g)
			items.append({"pos":g.position,"type":"guardian","used":false,"node":g})
		if index%3 == 1:
			items.append({"pos":Vector2(route[0])+Vector2(-25,-10),"type":"inscription","used":false})
		if index%5 == 2:
			items.append({"pos":Vector2(route[1])+Vector2(0,-17),"type":"heal","used":false})
		chunks.append({"node":node,"index":index,"items":items,"biome":biome})
		next_index += 1
	for i in range(chunks.size()-1,-1,-1):
		if int(chunks[i].index) < current-3:
			chunks[i].node.queue_free()
			chunks.remove_at(i)
func _physics_process(dt: float) -> void:
	if state != "playing": return
	elapsed += dt
	shield = maxf(0,shield-dt)
	var height := base_index*240.0 - player.position.y
	peak = maxf(peak,height)
	if player.position.y < -2400:
		var shift := 2400.0
		for child in world.get_children(): child.position.y += shift
		mist += shift
		camera.position.y += shift
		base_index += 10
		height = base_index*240.0 - player.position.y
	var current := maxi(0,int(floor(height/240.0)))
	var biome := TowerGenerator.biome(current)
	if biome != current_biome:
		if not biome_damage: run_flawless += 1
		biome_damage = false
		current_biome = biome
		notify(BIOMES[biome])
	ensure_chunks(current)
	if mode != 2:
		var speed := mist_rate(peak,mode)
		mist -= speed*dt
		if player.position.y+10 >= mist: die("The Hollow Mist claimed you")
	elif player.position.y > mist+400: die("Fell below the tower")
	for c: Dictionary in chunks:
		for item: Dictionary in c.items:
			if item.used: continue
			var pos: Vector2 = c.node.position + Vector2(item.pos)
			if item.type in ["enemy","guardian","hazard"]:
				var entity: TowerEncounter = item.node
				pos = c.node.position + entity.position
				if item.type == "guardian" and not entity.announced and player.position.distance_to(pos)<120:
					entity.announced = true
					notify(["Iron Sentinel","Frost Watcher","Celestial Warden"][entity.archetype])
					play_sound("guardian")
				if entity.warning and not entity.warned and player.position.distance_to(pos)<80:
					entity.warned = true
					play_sound("warning")
				if not entity.warning: entity.warned = false
				if entity.projectile_active:
					var projectile: Vector2 = c.node.position + entity.projectile_pos
					if player.position.distance_to(projectile)<10: hurt(projectile)
				if item.type == "hazard" and entity.archetype == 11:
					if entity.active and player.position.distance_to(pos)<24:
						player.velocity.x += 110*dt
					continue
				if item.type == "guardian" and player.position.y < pos.y-32:
					item.used = true
					entity.defeated = true
					entity.queue_redraw()
					guardians += 1
					coins += 5
					notify("Guardian seal crossed +5 coins")
					play_sound("relic")
				elif entity.active and player.position.distance_to(pos) < entity.hit_radius + 4:
					if item.type == "enemy" and (player.dash_time > 0 or player.velocity.y > 130 and player.position.y < pos.y):
						item.used = true
						entity.defeated = true
						entity.queue_redraw()
						coins += 2
						player.velocity.y = -180
						play_sound("hit")
					else: hurt(pos)
			elif item.type == "inscription":
				if player.position.distance_to(pos)<32 and (Input.is_action_just_pressed("interact") or Input.is_action_just_pressed("up")):
					item.used = true
					notify(["The builders carved their names into the wind.","The seal reads: the mist remembers.","An inscription marks a road above the clouds."][int(c.index)%3])
					play_sound("relic")
			elif player.position.distance_to(pos) < 18:
				item.used = true
				match String(item.type):
					"coin": coins += 1; play_sound("coin")
					"relic": relics += 1; play_sound("relic"); notify("Ancient relic recovered")
					"heal": hp = mini(4 if hero == 2 else 3,hp+1); play_sound("heal")
					"shield","dash","speed","jump","rare":
						ability = String(item.type).capitalize()
						notify("Q: activate " + ability)
						play_sound("relic")
	var lower_limit: float = base_index*240.0 - (floorf(peak/240.0)-4)*240.0
	if player.position.y > lower_limit: die("Fell below the tower")
	for i in range(bursts.size()-1,-1,-1):
		bursts[i].life -= dt
		if bursts[i].life <= 0: bursts.remove_at(i)
func hurt(pos: Vector2) -> void:
	if player.invulnerable > 0: return
	if shield > 0:
		shield = 0
		player.invulnerable = 1
		return
	biome_damage = true
	hp -= 1
	player.invulnerable = 1.2
	player.velocity = Vector2(signf(player.position.x-pos.x)*130,-170)
	play_sound("hit")
	if bool(settings.particles): bursts.append({"pos":pos,"life":0.5,"seed":randi_range(1,10000)})
	if hp <= 0: die("The tower took its toll")
func score() -> int:
	var total := int(maxf(0,peak)/10)*10 + coins*25 + relics*150 + guardians*250
	return int(total*1.25) if mode == 1 else total
func die(reason: String) -> void:
	if state != "playing": return
	state = "dead"
	play_sound("death")
	player.locked = true
	player.dying = true
	var records: Array = save_data.get("records",[])
	records.append({"mode":mode,"score":score(),"height":int(peak/10),"seed":run_seed,"next_chunk":next_index,"base_chunk":base_index,"hero":hero,"practice_level":practice_level})
	records.sort_custom(func(a,b): return int(a.score)>int(b.score))
	var kept: Array = []
	var counts := [0,0,0]
	for record: Dictionary in records:
		var m := int(record.mode)
		if m>=0 and m<3 and counts[m]<20:
			kept.append(record)
			counts[m] += 1
	save_data.records = kept
	if mode != 2:
		save_data.runs = int(save_data.get("runs",0))+1
		save_data.coins = int(save_data.get("coins",0))+coins
		save_data.total_relics = int(save_data.get("total_relics",0))+relics
		save_data.wall_kicks = int(save_data.get("wall_kicks",0))+run_walls
		save_data.dashes = int(save_data.get("dashes",0))+run_dashes
		save_data.flawless = int(save_data.get("flawless",0))+run_flawless
		if mode == 1: save_data.hardcore_height = maxi(int(save_data.get("hardcore_height",0)),int(peak/10))
	if not save_data.has("best_modes"): save_data.best_modes = {}
	var key := str(mode)
	save_data.best_modes[key] = maxi(int(save_data.best_modes.get(key,0)),int(peak/10))
	if mode == 0: save_data.best_height = maxi(int(save_data.get("best_height",0)),int(peak/10))
	if mode != 2: save_data.unlock_height = maxi(int(save_data.get("unlock_height",0)),int(peak/10))
	if mode != 2: save_data.guardians = int(save_data.get("guardians",0))+guardians
	last_unlocked = save_data.get("achievements",[]).duplicate()
	update_achievements()
	last_unlocked = save_data.get("achievements",[]).filter(func(a): return not last_unlocked.has(a))
	save_profile()
	await get_tree().create_timer(0.45).timeout
	if state == "dead": show_death(reason)
func _process(dt: float) -> void:
	if message_time > 0:
		message_time -= dt
		if message_time <= 0: message.text = ""
	if state == "playing" and is_instance_valid(player):
		var target := Vector2(320,player.position.y-83)
		camera.position = camera.position.lerp(target,1-exp(-7*dt))
		var biome := TowerGenerator.biome(int(maxf(0,peak)/240))
		sky.title_screen = false
		sky.biome = biome
		sky.scroll = peak
		sky.queue_redraw()
		hud_art.progress = fposmod(peak,240)/240
		hud_art.has_mist = mode != 2
		hud_art.mist_near = mode != 2 and mist-player.position.y < 120
		hud_art.show_message = message_time > 0
		hud_art.queue_redraw()
		hud.text = "ALT %dm   BEST %dm    SCORE %d\nHP %s   COINS %d   DASH %s   %s %s\n%s%s" % [int(peak/10),int(save_data.get("best_modes",{}).get(str(mode),0)),score(),"♥".repeat(hp),coins,"READY" if player.dash_ready else "—","Y" if last_input_pad else "Q",ability if ability!="" else "—",BIOMES[biome],"   MIST NEAR" if mode != 2 and mist-player.position.y < 90 else ""]
		if tutorial and tutorial_step == 0 and absf(player.velocity.x)>20:
			tutorial_step = 1
			notify("Hold Space for a higher jump.")
		if tutorial and tutorial_step == 1 and peak > 70:
			tutorial_step = 2
			notify("Shift dashes. Jump against a wall to kick away.")
		if tutorial_step >= 3: tutorial = false
		camera.offset = Vector2(sin(elapsed*73),cos(elapsed*91))*minf(2.5,maxf(0,player.invulnerable-0.8)*5) if bool(settings.shake) else Vector2.ZERO
		update_audio(biome)
		queue_redraw()
	elif state == "menu":
		sky.title_screen = true
		sky.biome = 0
		sky.queue_redraw()
		update_audio(-1)
func _draw() -> void:
	for b: Dictionary in bursts:
		for i in range(7):
			var angle := i*TAU/7+float(b.seed%8)
			var p: Vector2 = b.pos+Vector2.from_angle(angle)*(0.5-float(b.life))*36
			draw_rect(Rect2(roundf(p.x),roundf(p.y),2,2),Color("#f9cd89"))
	for c: Dictionary in chunks:
		for item: Dictionary in c.items:
			if item.used or item.type in ["enemy","guardian","hazard"]: continue
			var p: Vector2 = c.node.position + Vector2(item.pos)
			match String(item.type):
				"coin":
					draw_circle(p,5,Color("#9c613a"))
					draw_circle(p-Vector2(1,1),4,Color("#ffd36b"))
					draw_rect(Rect2(p.x-1,p.y-3,2,4),Color("#fff0b2"))
				"relic": draw_colored_polygon(PackedVector2Array([p+Vector2(0,-8),p+Vector2(6,0),p+Vector2(0,8),p+Vector2(-6,0)]),Color("#c19bff"))
				"inscription": draw_string(ThemeDB.fallback_font,p+Vector2(-5,4),"?",HORIZONTAL_ALIGNMENT_LEFT,-1,13,Color("#e9ce9d"))
				"heal": draw_string(ThemeDB.fallback_font,p+Vector2(-5,5),"+",HORIZONTAL_ALIGNMENT_LEFT,-1,16,Color("#ff9b8a"))
				_:
					draw_circle(p,7,Color("#4b3d66"))
					draw_string(ThemeDB.fallback_font,p+Vector2(-4,4),String(item.type).substr(0,1).to_upper(),HORIZONTAL_ALIGNMENT_LEFT,-1,11,Color("#a9f4df"))

	if state != "menu" and mode != 2:
		draw_rect(Rect2(-1000,mist,2640,800),Color("#765888"))
		draw_rect(Rect2(-1000,mist,2640,5),Color("#d6a4d3"))
		for i in range(70):
			var x := -200+i*16
			draw_rect(Rect2(x,mist-3-int(3*sin(elapsed*2+i)),8,3),Color("#b48ebc"))

func load_profile() -> void:
	var path: String = profile_path
	for candidate in [path,path+".bak"]:
		if FileAccess.file_exists(candidate):
			var parser := JSON.new()
			if parser.parse(FileAccess.get_file_as_string(candidate)) != OK: continue
			var parsed: Variant = parser.data
			if parsed is Dictionary and int(parsed.get("version",0)) == 1:
				save_data = parsed
				break
	var stored_settings: Variant = save_data.get("settings",{})
	if stored_settings is Dictionary:
		for key: String in settings:
			if not stored_settings.has(key): continue
			var value: Variant = stored_settings[key]
			if typeof(settings[key]) == TYPE_BOOL and value is bool: settings[key] = value
			elif typeof(settings[key]) != TYPE_BOOL and (value is float or value is int):
				settings[key] = clampf(float(value),0,2)
	settings.quality = clampi(int(settings.quality),0,2)
	settings.ui_scale = clampf(float(settings.ui_scale),0.9,1.1)
	settings.deadzone = clampf(float(settings.deadzone),0.05,0.6)
	settings.sensitivity = clampf(float(settings.sensitivity),0.5,1.5)
	for key in ["master","music","sfx","ambience"]: settings[key] = clampf(float(settings[key]),0,1)
	var valid_records: Array = []
	var stored_records: Variant = save_data.get("records",[])
	if stored_records is Array:
		for record: Variant in stored_records:
			if record is Dictionary and record.has("mode") and record.has("score") and record.has("height"):
				valid_records.append(record)
	save_data.records = valid_records
	if not save_data.get("achievements",[]) is Array: save_data.achievements = []
	for key in ["bindings","pad_bindings"]:
		if not save_data.get(key,{}) is Dictionary: save_data[key] = {}
	hero = clampi(int(save_data.get("hero",0)),0,3)
	skin = clampi(int(save_data.get("skin",0)),0,2)
	mode = clampi(int(save_data.get("mode",0)),0,2)
	practice_level = clampi(int(save_data.get("practice_level",0)),0,2)
func save_profile() -> void:
	if qa_mode: return
	save_data.version = 1
	save_data.settings = settings
	save_data.hero = hero
	save_data.skin = skin
	save_data.mode = mode
	save_data.practice_level = practice_level
	var path: String = profile_path
	var f := FileAccess.open(path+".tmp",FileAccess.WRITE)
	if f == null: return
	f.store_string(JSON.stringify(save_data))
	f.close()
	if FileAccess.file_exists(path):
		DirAccess.copy_absolute(ProjectSettings.globalize_path(path),ProjectSettings.globalize_path(path+".bak"))
	DirAccess.rename_absolute(ProjectSettings.globalize_path(path+".tmp"),ProjectSettings.globalize_path(path))
func apply_settings() -> void:
	AudioServer.set_bus_volume_db(0,linear_to_db(maxf(0.001,float(settings.master))))
	if is_instance_valid(music_player): music_player.volume_db = linear_to_db(maxf(0.001,float(settings.music)))
	if is_instance_valid(ambience_player): ambience_player.volume_db = linear_to_db(maxf(0.001,float(settings.ambience)))
	if is_instance_valid(audio): audio.volume_db = linear_to_db(maxf(0.001,float(settings.sfx)))
	if is_instance_valid(ui): ui.transform = Transform2D.IDENTITY.scaled(Vector2.ONE*float(settings.ui_scale))
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if bool(settings.fullscreen) else DisplayServer.WINDOW_MODE_WINDOWED)
	if is_instance_valid(player): player.controller_sensitivity = float(settings.sensitivity)
	if is_instance_valid(sky):
		sky.effects = bool(settings.effects)
		sky.queue_redraw()
func achievement_list() -> Array:
	var list: Array = []
	for n in [10,25,50,100,200,300,500,750,1000,1500,2000,3000,5000]:
		list.append({"name":"Reach %d meters"%n,"value":int(save_data.get("best_height",0)),"target":n})
	for n in [10,50,100,250,500,1000]:
		list.append({"name":"Collect %d coins"%n,"value":int(save_data.get("coins",0)),"target":n})
	for n in [1,5,10,25,50]:
		list.append({"name":"Complete %d ascents"%n,"value":int(save_data.get("runs",0)),"target":n})
	for n in [1,3,10]:
		list.append({"name":"Cross %d guardian seals"%n,"value":int(save_data.get("guardians",0)),"target":n})
	for pair in [["total_relics","Recover a relic",1],["total_relics","Recover 25 relics",25],["wall_kicks","Perform 25 wall kicks",25],["dashes","Perform 50 dashes",50],["flawless","Cross a realm unharmed",1],["hardcore_height","Reach 100m in Hardcore",100],["unlock_height","Unlock every character",500]]:
		list.append({"name":pair[1],"value":int(save_data.get(pair[0],0)),"target":pair[2]})
	return list
func update_achievements() -> void:
	var unlocked: Array = save_data.get("achievements",[])
	for a: Dictionary in achievement_list():
		if int(a.value)>=int(a.target) and not unlocked.has(a.name):
			unlocked.append(a.name)
	save_data.achievements = unlocked
func clear_panel() -> void:
	if is_instance_valid(panel):
		panel.queue_free()
		panel = null
	hud.visible = state == "playing"
	if is_instance_valid(hud_art): hud_art.visible = state == "playing"
func add_button(box: VBoxContainer, title: String, callback: Callable) -> void:
	var b := Button.new()
	b.text = title
	b.custom_minimum_size = Vector2(225,24)
	b.add_theme_font_size_override("font_size",13)
	b.pressed.connect(func(): play_sound("menu"); callback.call())
	box.add_child(b)
func add_text(box: VBoxContainer, title: String, sz: int = 13) -> void:
	var l := Label.new()
	l.text = title
	if sz >= 17: l.add_theme_font_override("font",preload("res://assets/everreach.ttf"))
	l.add_theme_font_size_override("font_size",sz)
	l.add_theme_color_override("font_color",Color("#ffe2a2"))
	box.add_child(l)
func show_menu(page: String) -> void:
	menu_page = page
	clear_panel()
	panel = PanelContainer.new()
	ui.add_child(panel)
	panel.position = Vector2(20,18)
	panel.custom_minimum_size = Vector2(255,0)
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#202239f2")
	style.border_color = Color("#ad8c68")
	style.set_border_width_all(2)
	style.set_content_margin_all(10)
	panel.add_theme_stylebox_override("panel",style)
	panel.theme = ui_theme
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation",3)
	if page in ["settings","controls"]:
		var scroll := ScrollContainer.new()
		scroll.custom_minimum_size = Vector2(235,280)
		scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		scroll.follow_focus = true
		panel.add_child(scroll)
		scroll.add_child(box)
		box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	else: panel.add_child(box)
	match page:
		"main":
			state = "menu"
			get_tree().paused = false
			add_text(box,"THE INFINITE TOWER",19)
			add_text(box,"EVERREACH  /  1.0.0",11)
			add_button(box,"Play",start_run)
			add_button(box,"Character · "+HEROES[hero],func(): show_menu("heroes"))
			add_button(box,"Mode · "+["Standard","Hardcore","Practice"][mode],func(): show_menu("modes"))
			add_button(box,"Seed / practice",func(): show_menu("seed"))
			add_button(box,"High scores",func(): show_menu("scores"))
			add_button(box,"Achievements",func(): show_menu("achievements"))
			add_button(box,"Settings",func(): show_menu("settings"))
			add_button(box,"Credits",func(): show_menu("credits"))
			add_button(box,"Quit",func(): quit_game())
		"heroes":
			add_text(box,"Choose a wanderer",17)
			for i in range(4):
				var idx := i
				var req: int = [0,100,250,500][i]
				var unlocked := int(save_data.get("unlock_height",0)) >= req
				add_button(box,HEROES[i]+(" · selected" if hero == i else "") if unlocked else "Locked · %dm"%req,func():
					if unlocked:
						hero = idx
						save_profile()
						show_menu("heroes"))
				if unlocked: add_text(box,DESCRIPTIONS[i],10)
			add_button(box,"Skin ? %d"%[skin+1],func():
				var count := 3 if int(save_data.get("coins",0))>=500 else 2 if int(save_data.get("coins",0))>=100 else 1
				skin = (skin+1)%count
				if count == 1: notify("Collect 100 coins to unlock a new skin")
				save_profile(); show_menu("heroes"))
			add_button(box,"Back",func(): show_menu("main"))
		"seed":
			add_text(box,"Tower seed",17)
			var entry := LineEdit.new()
			entry.placeholder_text = "0 = random"
			entry.text = str(save_data.get("custom_seed",0))
			entry.custom_minimum_size.x = 220
			box.add_child(entry)
			add_button(box,"Save seed",func():
				save_data.custom_seed = entry.text.to_int()
				save_profile(); show_menu("main"))
			add_button(box,"Practice difficulty ? %d"%practice_level,func():
				practice_level = (practice_level+1)%3
				save_profile(); show_menu("seed"))
			add_button(box,"Back",func(): show_menu("main"))
		"modes":
			add_text(box,"Game mode",17)
			for i in range(3):
				var idx := i
				add_button(box,["Standard","Hardcore · one hit","Practice · no mist"][i],func(): mode = idx; save_profile(); show_menu("main"))
			add_button(box,"Back",func(): show_menu("main"))
		"settings":
			add_text(box,"Settings",17)
			for key in ["shake","particles","effects","flash","fullscreen"]:
				var k: String = key
				add_button(box,k.capitalize()+" · "+("On" if settings[k] else "Off"),func():
					settings[k] = not bool(settings[k])
					apply_settings()
					save_profile()
					show_menu("settings"))
			for key in ["master","music","sfx","ambience"]:
				var k: String = key
				add_button(box,k.capitalize()+" %d%%"%int(float(settings[k])*100),func():
					settings[k] = fmod(float(settings[k])+0.2,1.21)
					apply_settings()
					save_profile()
					show_menu("settings"))
			add_button(box,"Graphics ? "+["Low","Medium","High"][int(settings.quality)],func():
				settings.quality = (int(settings.quality)+1)%3
				settings.particles = int(settings.quality)>0
				settings.effects = int(settings.quality)>1
				apply_settings(); save_profile(); show_menu("settings"))
			add_button(box,"Controller sensitivity ? %d%%"%int(float(settings.sensitivity)*100),func():
				settings.sensitivity = 0.75 if float(settings.sensitivity)>=1.25 else float(settings.sensitivity)+0.25
				apply_settings(); save_profile(); show_menu("settings"))
			add_button(box,"UI scale ? %d%%"%int(float(settings.ui_scale)*100),func():
				settings.ui_scale = 0.9 if float(settings.ui_scale)>1.0 else 1.0 if float(settings.ui_scale)<1.0 else 1.1
				apply_settings(); save_profile(); show_menu("settings"))
			add_button(box,"Controller dead zone ? %d%%"%int(float(settings.deadzone)*100),func():
				settings.deadzone = 0.15 if float(settings.deadzone)>0.3 else float(settings.deadzone)+0.1
				for a in ["left","right"]: InputMap.action_set_deadzone(a,float(settings.deadzone))
				save_profile(); show_menu("settings"))
			add_button(box,"Tutorial ? "+("Off" if bool(save_data.get("skip_tutorial",false)) else "On"),func():
				save_data.skip_tutorial = not bool(save_data.get("skip_tutorial",false))
				save_profile(); show_menu("settings"))
			add_button(box,"Controls",func(): show_menu("controls"))
			add_button(box,"Back",func(): show_menu("pause" if state == "paused" else "main"))
		"controls":
			add_text(box,"Controls",17)
			add_text(box,"A/D move · Space jump\nShift dash · S drop · Q ability",12)
			for a in ["left","right","up","down","jump","dash","interact","ability","pause","restart"]:
				var act: String = a
				add_button(box,act.capitalize()+" · remap",func(): remap_action = act; notify("Press a key or controller button. Esc cancels."))
			add_button(box,"Back",func(): show_menu("pause" if state == "paused" else "settings"))
		"scores","achievements":
			add_text(box,"High scores" if page == "scores" else "Achievements",17)
			var scroll := ScrollContainer.new()
			scroll.custom_minimum_size = Vector2(230,220)
			box.add_child(scroll)
			var rows := VBoxContainer.new()
			scroll.add_child(rows)
			if page == "scores":
				for m in range(3):
					add_text(rows,["Standard","Hardcore","Practice"][m])
					var count := 0
					for r: Dictionary in save_data.get("records",[]):
						if int(r.mode)==m and count<5:
							add_text(rows,"%d pts · %dm"%[r.score,r.height],11)
							count += 1
			else:
				for a: Dictionary in achievement_list():
					add_text(rows,("%s  %d/%d"%[a.name,mini(int(a.value),int(a.target)),a.target]),11)
			add_button(box,"Back",func(): show_menu("main"))
		"credits":
			add_text(box,"The Infinite Tower",17)
			add_text(box,"Developer\nB D Chandan Behera")
			add_text(box,"Original procedural art and audio",11)
			add_button(box,"Back",func(): show_menu("main"))
		"pause":
			add_text(box,"Paused",17)
			add_button(box,"Resume",resume_game)
			add_button(box,"Restart",func(): start_run())
			add_button(box,"Controls",func(): show_menu("controls"))
			add_button(box,"Settings",func(): show_menu("settings"))
			add_button(box,"Main menu",return_menu)
	var first := box.find_children("*","Button",true,false)
	if not first.is_empty(): first[0].grab_focus()
func pause_game() -> void:
	state = "paused"
	get_tree().paused = true
	show_menu("pause")
func resume_game() -> void:
	state = "playing"
	get_tree().paused = false
	clear_panel()
func return_menu() -> void:
	state = "menu"
	get_tree().paused = false
	if is_instance_valid(world): world.queue_free()
	chunks.clear()
	message.text = ""
	message_time = 0
	queue_redraw()
	show_menu("main")
func show_death(reason: String) -> void:
	clear_panel()
	panel = PanelContainer.new()
	ui.add_child(panel)
	panel.position = Vector2(20,18)
	var box := VBoxContainer.new()
	panel.add_child(box)
	add_text(box,"ASCENT ENDED",19)
	add_text(box,reason,12)
	add_text(box,"Personal best ? %dm"%int(save_data.get("best_modes",{}).get(str(mode),0)),11)
	add_text(box,"Height  %dm\nScore  %d\nCoins  %d   Relics  %d\nTime  %ds   Guardians  %d"%[int(peak/10),score(),coins,relics,int(elapsed),guardians])
	add_button(box,"Restart · R",start_run)
	add_button(box,"Main menu",return_menu)
	if not last_unlocked.is_empty(): add_text(box,"Achievement unlocked ? "+str(last_unlocked[0]),11)
	box.get_child(box.get_child_count()-2).grab_focus()

func update_audio(biome: int) -> void:
	if DisplayServer.get_name() == "headless": return
	if not is_instance_valid(music_player): return
	var key := "menu" if state != "playing" else "explore"
	if state == "playing" and int(maxf(0,peak)/240)%8 == 0 and peak>=1920: key = "guardian"
	elif state == "playing" and mode != 2 and mist-player.position.y < 150: key = "pressure"
	if key != music_key:
		music_key = key
		var path := "res://audio/"+key+".wav"
		if ResourceLoader.exists(path):
			music_player.stream = load(path)
			music_player.play()
	if biome != ambience_key:
		ambience_key = biome
		if biome < 0: ambience_player.stop()
		else:
			var path := "res://audio/ambience_"+str(biome)+".wav"
			if ResourceLoader.exists(path):
				ambience_player.stream = load(path)
				ambience_player.play()

func mist_rate(height: float, game_mode: int) -> float:
	if game_mode == 2: return 0
	var speed := minf(48,26+sqrt(maxf(0,height)/240.0)*2)
	if int(maxf(0,height)/240)%8 == 7: speed *= 0.70
	return speed * (1.22 if game_mode == 1 else 1.0)

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST and is_inside_tree(): quit_game()

func quit_game(code: int = 0) -> void:
	if quitting: return
	quitting = true
	state = "quitting"
	for stream_player: AudioStreamPlayer in [audio,music_player,ambience_player]:
		if is_instance_valid(stream_player):
			stream_player.stop()
			stream_player.stream = null
	await get_tree().create_timer(0.35,true,false,true).timeout
	get_tree().quit(code)

func make_theme() -> Theme:
	var theme := Theme.new()
	for state_name in ["normal","hover","pressed","focus"]:
		var style := StyleBoxFlat.new()
		style.bg_color = Color("#31334d") if state_name == "normal" else Color("#49435b") if state_name == "hover" else Color("#5d4960")
		style.border_color = Color("#b59670") if state_name == "focus" else Color("#65566c")
		style.set_border_width_all(1 if state_name != "focus" else 2)
		style.set_content_margin(SIDE_LEFT,8)
		style.set_content_margin(SIDE_RIGHT,8)
		style.set_content_margin(SIDE_TOP,3)
		style.set_content_margin(SIDE_BOTTOM,3)
		if state_name == "focus": style.draw_center = false
		theme.set_stylebox(state_name,"Button",style)
	theme.set_color("font_color","Button",Color("#f2d5a2"))
	theme.set_color("font_hover_color","Button",Color("#fff1ca"))
	return theme
