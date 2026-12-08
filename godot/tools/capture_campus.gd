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
