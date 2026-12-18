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
	var lounge_marker: Node3D = game.level.world.find_child("PaperAirplane", true, false)
	var lounge_airplane: Node3D = game.level.world.find_child("FlightModel", true, false)
	game.level.player.position = Vector3(-3.0, .1, -11.0)
	game.level.player.visible = false
	game.level.hud.visible = false
	game.level.controls.touch_visible = false
	var marker_icon := lounge_marker.get_node_or_null("Marker") as VisualInstance3D
	var marker_label := lounge_marker.get_node_or_null("Label") as VisualInstance3D
	if marker_icon != null:
		marker_icon.visible = false
	if marker_label != null:
		marker_label.visible = false
	game.level.player.camera.current = false
	var airplane_camera := Camera3D.new()
	game.level.add_child(airplane_camera)
	airplane_camera.position = Vector3(-3.2, 2.3, -5.6)
	airplane_camera.look_at(Vector3(0.7, 2.1, -9.0))
	airplane_camera.fov = 50
	airplane_camera.current = true
	lounge_marker.call("interact")
	for _i in range(40):
		await physics_frame
	await save_frame("campus-lounge-airplane.png")
	airplane_camera.current = false
	airplane_camera.queue_free()
	game.level.player.visible = true
	game.level.hud.visible = true
	game.level.player.camera.current = true
	var courtyard_bench: Node3D = game.level.world.find_child("BenchInteraction", true, false)
	game.level.player.position = Vector3(11, .1, 8.1)
	game.level.player.sit_at(courtyard_bench.call("seat_world_position"), courtyard_bench.call("seat_world_yaw"))
	game.level.player.camera.current = false
	var bench_camera := Camera3D.new()
	game.level.add_child(bench_camera)
	bench_camera.position = Vector3(10.4, 2.8, 5)
	bench_camera.look_at(Vector3(11, 0.9, 9))
	bench_camera.current = true
	await settled_frame("campus-bench-sit.png")
	bench_camera.current = false
	bench_camera.queue_free()
	game.level.player.stand_up()
	game.level.player.camera.current = true
	if lounge_airplane != null:
		lounge_airplane.set_physics_process(false)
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
