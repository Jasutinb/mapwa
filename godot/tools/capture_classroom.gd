extends "res://tools/capture_day.gd"
## Actual classroom composition with a rendering backend, rather than --headless.

func capture() -> void:
	root.size = Vector2i(1280, 720)
	root.content_scale_size = root.size
	var game: Node3D = load("res://scenes/day_game.tscn").instantiate()
	root.add_child(game)
	current_scene = game
	game.session.location = "campus"
	game.session.inventory.add("student_id")
	game.session.enter_classroom()
	game._enter_location()
	game.level.player.spring.rotation.x = -.2
	await settled_frame("classroom-third-person.png")
	game.level.controls.touch_visible = true
	game.level.player.position = Vector3(0, .1, -3.5)
	game._on_action_requested("attend_class")
	await settled_frame("classroom-touch.png")
	quit()
