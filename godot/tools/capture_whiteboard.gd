extends "res://tools/capture_day.gd"
## Capture rendered frames of the new 3D whiteboards, Chemistry/Physics Labs, and modal UI.

func capture() -> void:
	root.size = Vector2i(1280, 720)
	root.content_scale_size = root.size
	var game: Node3D = load("res://scenes/day_game.tscn").instantiate()
	root.add_child(game)
	current_scene = game
	game.session.inventory.add("student_id")

	# 1. Classroom 101 3D Whiteboard + open Lecture modal with feedback
	game.session.location = "campus"
	game.session.enter_room("classroom")
	game._enter_location()
	game.level.player.position = Vector3(2.2, 0.1, -3.5)
	game.level.player.spring.rotation.x = -0.15
	await settled_frame("whiteboard-classroom-3d.png")

	game.level.player.position = Vector3(3.4, 0.1, -7.0)
	game._on_action_requested("whiteboard")
	game.whiteboard_panel.select_choice(0)
	game.whiteboard_panel.submit_selected()
	await settled_frame("whiteboard-modal-lecture.png")
	game._close_whiteboard()

	# 2. Chemistry Lab (N401)
	game.session.location = "campus"
	game.session.enter_room("chemistry_lab")
	game._enter_location()
	game.level.player.position = Vector3(0.0, 0.1, 2.5)
	game.level.player.spring.rotation.x = -0.18
	await settled_frame("whiteboard-chemistry-lab.png")

	# 3. Physics Lab (W312)
	game.session.location = "campus"
	game.session.enter_room("physics_lab")
	game._enter_location()
	game.level.player.position = Vector3(0.0, 0.1, 2.5)
	game.level.player.spring.rotation.x = -0.18
	await settled_frame("whiteboard-physics-lab.png")

	quit()
