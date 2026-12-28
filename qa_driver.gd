extends Node
var game
var folder: String = ""
var phase: int = 0
var timer: float = 0
var held_jump: bool = false
var last_jump: float = 0
var captured: Dictionary = {}
func _ready() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--capture-dir="): folder = arg.trim_prefix("--capture-dir=")
	if folder == "": game.quit_game(2)
func capture(name: String) -> void:
	await RenderingServer.frame_post_draw
	var image := get_viewport().get_texture().get_image()
	if image != null:
		var err := image.save_png(folder.path_join(name+".png"))
		print("Capture ",name,": ",err)
func _physics_process(dt: float) -> void:
	timer += dt
	if phase == 0 and timer > 0.7:
		phase = 1
		await capture("menu")
		game.mode = 0
		game.hero = 0
		game.run_seed = 123
		game.start_run()
		timer = 0
	elif phase == 1:
		if game.state == "dead":
			phase = 2
			await get_tree().create_timer(0.6).timeout
			await capture("qa-death")
			print("QA died at ",int(game.peak/10)," m")
			game.quit_game(1)
			return
		var p: TowerPlayer = game.player
		var target: Vector2 = Vector2(320,p.position.y-48)
		var best := -INF
		for chunk: Dictionary in game.chunks:
			for child: Node in chunk.node.get_children():
				if child is TowerPlatform and child.primary:
					var pos: Vector2 = chunk.node.position + child.position
					if pos.y < p.position.y-10 and pos.y > best:
						best = pos.y
						target = pos
		var dx := target.x-p.position.x
		set_action("left",dx < -5)
		set_action("right",dx > 5)
		if p.is_on_floor() and not held_jump:
			held_jump = true
			last_jump = timer
			Input.action_press("jump")
		if held_jump and timer-last_jump > 0.28:
			held_jump = false
			Input.action_release("jump")
		for marker in [[850,"gameplay"],[1200,"ironworks"],[1950,"guardian"],[3350,"overgrown"]]:
			if game.peak > marker[0] and not captured.has(marker[1]):
				captured[marker[1]] = true
				await capture(marker[1])
		if timer > 90 and game.peak <= 3350:
			print("QA timed out at ",int(game.peak/10)," m")
			game.quit_game(1)
			return
		if game.peak > 3350:
			phase = 2
			set_action("left",false)
			set_action("right",false)
			Input.action_release("jump")
			print("QA height: ",int(game.peak/10)," m; FPS: ",Engine.get_frames_per_second())
			game.pause_game()
			await capture("pause")
			game.quit_game()
func set_action(a: String, on: bool) -> void:
	if on and not Input.is_action_pressed(a): Input.action_press(a)
	elif not on and Input.is_action_pressed(a): Input.action_release(a)
