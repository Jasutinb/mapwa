extends "res://tools/capture_campus.gd"
## Render the shipped entry scene and its day HUD; this does not emulate a phone.

func capture() -> void:
	root.size = Vector2i(1280, 720)
	root.content_scale_size = root.size
	var game: Node3D = load("res://scenes/day_game.tscn").instantiate()
	root.add_child(game)
	current_scene = game
	await settled_frame("day-home.png")
	game.level.hud.visible = false
	game.level.player.set_physics_process(false)
	var bus_marker: Node3D = game.level.world.get_node_or_null("Bus") as Node3D
	if bus_marker != null:
		bus_marker.visible = false
	var exterior_camera := Camera3D.new()
	game.level.add_child(exterior_camera)
	exterior_camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	exterior_camera.size = 28
	exterior_camera.position = Vector3(0, 20, 34)
	exterior_camera.look_at(Vector3(0, 0, 14))
	exterior_camera.current = true
	root.size = Vector2i(1280, 720)
	root.content_scale_size = root.size
	await settled_frame("day-home-exterior.png")
	exterior_camera.current = false
	exterior_camera.queue_free()
	game.level.player.camera.current = true
	game.level.hud.visible = true
	game.level.player.set_physics_process(true)
	game.level.player.position = Vector3(-3.8, 0.1, 1.2)
	game.level.show_message(game.session.collect_allowance())
	await settled_frame("day-mom-dialogue.png")
	game.level._close_dialogue()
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
