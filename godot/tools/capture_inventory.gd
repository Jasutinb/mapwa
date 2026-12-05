extends "res://tools/capture_campus.gd"

func capture() -> void:
	root.size = Vector2i(1280, 720)
	root.content_scale_size = root.size
	var game: Node3D = load("res://scenes/day_game.tscn").instantiate()
	root.add_child(game)
	current_scene = game
	game.session.collect_student_id()
	game.session.collect_notebook()
	game._refresh_hud()
	game._toggle_inventory()
	await save_frame("inventory-desktop.png")
	game.level.controls.touch_visible = true
	await save_frame("inventory-touch.png")
	quit()
