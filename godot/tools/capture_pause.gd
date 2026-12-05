extends "res://tools/capture_day.gd"
## Render the live pause UI; this does not certify a browser or physical phone.

func capture() -> void:
	root.size = Vector2i(1280, 720)
	root.content_scale_size = root.size
	var game: Node3D = load("res://scenes/day_game.tscn").instantiate()
	root.add_child(game)
	current_scene = game
	for _i in range(20):
		await physics_frame
	game._toggle_pause()
	await save_frame("pause-desktop.png")
	game.pause_menu.show_controls()
	await save_frame("pause-controls-desktop.png")
	game._close_pause()
	game.level.controls.touch_visible = true
	game._toggle_pause()
	game.pause_menu.show_controls()
	await save_frame("pause-controls-touch.png")
	game._close_pause()
	quit()
