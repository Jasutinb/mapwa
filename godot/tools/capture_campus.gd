extends SceneTree
## Run with a rendering backend, never --headless. Writes actual Godot frames.

func _initialize() -> void:
	call_deferred("capture")

func capture() -> void:
	root.size = Vector2i(1000, 1200)
	root.content_scale_size = root.size
	var campus: Node3D = load("res://scenes/campus_level.tscn").instantiate()
	root.add_child(campus)
	current_scene = campus
	campus.hud.visible = false
	campus.player.set_physics_process(false)
	var camera := Camera3D.new()
	campus.add_child(camera)
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 101
	camera.position = Vector3(0, 105, 0)
	camera.rotation_degrees = Vector3(-90, 0, 0)
	camera.current = true
	var labels: Array[Label3D] = []
	for entry in [
		["SOUTH WEST", -21, -39], ["WEST BUILDING", 0, -40],
		["NORTH WEST", 21, -39], ["SOUTH", -24, -9], ["NORTH", 24, -9],
		["GYMNASIUM", 0, -27], ["MAIN BUILDING", 0, -12],
		["RESEARCH BUILDING", 0, 20], ["CHAPEL", 23, 29],
		["SOLANA ST.", 0, -48], ["SAN FRANCISCO ST.", 34, -2],
		["MURALLA ST.", 0, 40]]:
		var label := Label3D.new()
		label.text = entry[0]
		label.font_size = 40
		label.pixel_size = 0.05
		label.no_depth_test = true
		label.position = Vector3(entry[1], 15, entry[2])
		label.rotation_degrees.x = -90
		if entry[0] == "SAN FRANCISCO ST.":
			label.rotate_object_local(Vector3.BACK, PI / 2)
		campus.add_child(label)
		labels.append(label)
	await save_frame("campus-overhead.png")
	for label in labels:
		label.queue_free()
	root.size = Vector2i(1280, 900)
	root.content_scale_size = root.size
	camera.size = 100
	camera.position = Vector3(62, 74, 87)
	camera.look_at(Vector3(0, 0, -3))
	await save_frame("campus-overview.png")
	camera.current = false
	campus.player.camera.current = true
	campus.hud.visible = true
	root.size = Vector2i(1280, 720)
	root.content_scale_size = root.size
	await save_frame("campus-third-person.png")
	var airplane_marker: Node3D = campus.world.find_child("PaperAirplane", true, false)
	var lounge_airplane: Node3D = campus.world.find_child("FlightModel", true, false)
	campus.player.position = Vector3(-3.0, 0.1, -11.0)
	campus.player.visible = false
	campus.hud.visible = false
	var marker_icon := airplane_marker.get_node_or_null("Marker") as VisualInstance3D
	var marker_label := airplane_marker.get_node_or_null("Label") as VisualInstance3D
	if marker_icon != null:
		marker_icon.visible = false
	if marker_label != null:
		marker_label.visible = false
	campus.player.camera.current = false
	var airplane_camera := Camera3D.new()
	campus.add_child(airplane_camera)
	airplane_camera.position = Vector3(-3.2, 2.3, -5.6)
	airplane_camera.look_at(Vector3(0.7, 2.1, -9.0))
	airplane_camera.fov = 50
	airplane_camera.current = true
	airplane_marker.call("interact")
	for _i in range(40):
		await physics_frame
	await save_frame("campus-lounge-airplane.png")
	airplane_camera.current = false
	airplane_camera.queue_free()
	campus.player.visible = true
	campus.hud.visible = true
	campus.player.camera.current = true
	var bench_marker: Node3D = campus.world.find_child("BenchInteraction", true, false)
	campus.player.position = Vector3(11, 0.1, 8.1)
	campus.player.sit_at(bench_marker.call("seat_world_position"), bench_marker.call("seat_world_yaw"))
	campus.player.camera.current = false
	var bench_camera := Camera3D.new()
	campus.add_child(bench_camera)
	bench_camera.position = Vector3(11, 2.7, 6)
	bench_camera.look_at(Vector3(11, 0.9, 9))
	bench_camera.current = true
	await save_frame("campus-bench-sit.png")
	bench_camera.current = false
	bench_camera.queue_free()
	campus.player.stand_up()
	campus.player.camera.current = true
	if lounge_airplane != null:
		lounge_airplane.set_physics_process(false)
	quit()

func save_frame(filename: String) -> void:
	for _i in range(8):
		await process_frame
	await RenderingServer.frame_post_draw
	var frame := root.get_texture().get_image()
	if frame == null or frame.is_empty():
		push_error("Rendered capture unavailable; run without --headless.")
		quit(1)
		return
	var result := frame.save_png("res://build/" + filename)
	if result != OK:
		push_error("Could not save " + filename)
		quit(1)
	print("CAPTURED: ", filename)
