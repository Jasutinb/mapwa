extends "res://tools/capture_day.gd"
## Render integrated play scenes and menus; these frames do not emulate a phone.

func capture() -> void:
	root.size = Vector2i(1280, 720)
	root.content_scale_size = root.size
	var game: Node3D = load("res://scenes/day_game.tscn").instantiate()
	root.add_child(game)
	current_scene = game
	game.level.player.position = Vector3(4.5, .1, -5.5)
	game.level.player.spring.rotation.x = -.3
	await settled_frame("equipment-home.png")
	game.session.collect_equipment("laptop")
	game.session.collect_equipment("calculator")
	game.session.collect_equipment("charger")
	game.session.collect_equipment("wallet")
	game.level.controls.touch_visible = true
	game._toggle_inventory()
	game._use_inventory_item("laptop")
	await settled_frame("equipment-touch.png")
	game._close_inventory()
	game.session.collect_student_id()
	game.session.location = "campus"
	game._enter_location()
	game.level.player.position = Vector3(7, .1, -9.5)
	game.level.player.camera_pivot.rotation.y = -PI / 2
	await settled_frame("classroom-entrance.png")
	game.session.enter_classroom()
	game._enter_location()
	game.level.controls.touch_visible = false
	await settled_frame("classroom-third-person.png")
	game.level.controls.touch_visible = true
	game.level.player.position = Vector3(0, .1, -3.5)
	game._on_action_requested("attend_class")
	await settled_frame("classroom-lesson-touch.png")
	game.level._close_dialogue()
	game._toggle_pause()
	await frames_while_paused()
	await save_frame("pause-touch.png")
	game.pause_menu.show_controls()
	await frames_while_paused()
	await save_frame("pause-controls-touch.png")
	game._close_pause()
	quit()

func frames_while_paused() -> void:
	for _i in range(8):
		await process_frame
