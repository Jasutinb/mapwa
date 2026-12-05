extends "res://tools/capture_day.gd"
## Actual rendered views; run without --headless.

func capture() -> void:
	root.size = Vector2i(1280, 720)
	root.content_scale_size = root.size
	var game: Node3D = load("res://scenes/day_game.tscn").instantiate()
	root.add_child(game)
	current_scene = game
	game.session.money = 40
	game.session.travel("intramuros")
	game.session.walk_to("campus")
	game._enter_location()
	game._on_action_requested("guard")
	await settled_frame("admission-guard.png")
	game.level._close_dialogue()
	game.level.player.position = Vector3(-7.6, .1, 38.3)
	game.level.player.camera_pivot.rotation.y = -0.18
	game.level.player.velocity = Vector3.ZERO
	game.level.controls.touch_visible = true
	game._on_action_requested("admin")
	await settled_frame("admission-admin-touch.png")
	game.level._close_dialogue()
	game.level.player.position = Vector3(-18.2, .1, 31.8)
	game.level.player.camera_pivot.rotation.y = 0
	game.level.player.velocity = Vector3.ZERO
	game._on_action_requested("guard")
	await settled_frame("admission-pass.png")
	quit()
