extends "res://tools/capture_campus.gd"
## Render the shipped entry scene and its day HUD; this does not emulate a phone.

func capture() -> void:
	root.size = Vector2i(1280, 720)
	root.content_scale_size = root.size
	var game: Node3D = load("res://scenes/day_game.tscn").instantiate()
	root.add_child(game)
	current_scene = game
	await settled_frame("day-home.png")
	game.level.controls.touch_visible = true
	game.level.player.position = Vector3(-1.8, .1, -8.5)
	game.level.player.camera_pivot.rotation.y = PI / 2
	game.level.show_message("Sleep until tomorrow? Your energy will recover and a new day will begin.", true)
	await settled_frame("day-sleep-touch.png")
	game.session.collect_allowance()
	game.session.collect_notebook()
	game.session.collect_student_id()
	game.session.travel("intramuros")
	game.session.walk_to("campus")
	game._enter_location()
	game.level.player.position = Vector3(-6, .1, -10.1)
	game._on_action_requested("study")
	await settled_frame("day-study-touch.png")
	quit()

func settled_frame(filename: String) -> void:
	for _i in range(30):
		await physics_frame
	await save_frame(filename)
