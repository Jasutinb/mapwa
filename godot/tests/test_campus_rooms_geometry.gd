extends "res://tests/support/exploration_test_base.gd"
## Verify interior room geometry, aisles, interactable sightlines, collision, and fall recovery.

func run() -> void:
	root.size = Vector2i(1280, 720)
	await test_programming_lab()
	await test_electronics_lab()
	await test_chemistry_lab()
	await test_physics_lab()
	await test_library()
	finish()

func load_room(scene_path: String, at := Vector3.INF) -> void:
	Input.flush_buffered_events()
	if is_instance_valid(controls):
		controls.clear_controls()
	if is_instance_valid(campus):
		campus.free()
	campus = load(scene_path).instantiate()
	root.add_child(campus)
	current_scene = campus
	player = campus.player
	controls = campus.controls
	controls.touch_visible = false
	if at != Vector3.INF:
		player.position = at
	await ticks(20)
	await frames(2)

func walk_key(code: Key, count: int) -> void:
	key(code, true)
	await ticks(count)
	key(code, false)
	await ticks(12)
	await frames(2)

func verify_spawn_and_shell(scene_path: String, room_label: String, max_furniture_x: float) -> void:
	await load_room(scene_path)
	check(player.is_on_floor() and player.global_position.distance_to(Vector3(0, 0, 6)) < 0.3,
		"%s spawns student settled on floor at room Spawn: %s" % [room_label, player.global_position])
	check(campus.nearby != null and campus.nearby.action_id == "leave_room",
		"%s spawn has unobstructed sightline to LeaveRoom" % room_label)

	# Furniture collision blocks walking straight east into the first bench/table row.
	await load_room(scene_path, Vector3(0, 0.1, -1.0))
	await walk_key(KEY_D, 100)
	check(player.position.x > 2.4 and player.position.x < max_furniture_x,
		"%s furniture blocks walking through it: %s" % [room_label, player.position])

	# Perimeter wall collision keeps the student inside the room.
	await load_room(scene_path, Vector3(7.2, 0.1, -4.5))
	await walk_key(KEY_D, 90)
	check(player.position.x > 8.3 and player.position.x < 8.75,
		"%s perimeter wall keeps student inside: %s" % [room_label, player.position])

	# Falling out of bounds resets the student to the room's Spawn.
	await load_room(scene_path, Vector3(0, -10, 0))
	check(player.is_on_floor() and player.global_position.distance_to(campus.world.spawn.global_position) < 0.4,
		"%s fall recovery resets student to room Spawn: %s" % [room_label, player.global_position])

func test_programming_lab() -> void:
	const SCENE := "res://scenes/programming_lab_level.tscn"
	await verify_spawn_and_shell(SCENE, "Programming Lab", 3.05)

	await load_room(SCENE)
	await walk_key(KEY_W, 102)
	await walk_key(KEY_A, 24)
	check(campus.nearby != null and campus.nearby.action_id == "lab_programming",
		"Programming Lab central aisle reaches Workstation with clear sightline: %s" % player.position)

	await walk_key(KEY_D, 48)
	check(campus.nearby != null and campus.nearby.action_id == "room_exam",
		"Programming Lab reaches ExamTerminal with clear sightline: %s" % player.position)

	await walk_key(KEY_A, 24)
	await walk_key(KEY_W, 45)
	check(campus.nearby != null and campus.nearby.action_id == "room_class" and campus.nearby.name == "LabInstructor",
		"Programming Lab central aisle reaches LabInstructor with clear sightline: %s" % player.position)

	await walk_key(KEY_D, 50)
	await walk_key(KEY_W, 52)
	check(campus.nearby != null and campus.nearby.action_id == "whiteboard",
		"Programming Lab reaches Whiteboard with clear sightline: %s" % player.position)

	await walk_key(KEY_S, 52)
	await walk_key(KEY_A, 50)
	await walk_key(KEY_S, 145)
	check(campus.nearby != null and campus.nearby.action_id == "leave_room",
		"Programming Lab central aisle returns to LeaveRoom: %s" % player.position)

func test_electronics_lab() -> void:
	const SCENE := "res://scenes/electronics_lab_level.tscn"
	await verify_spawn_and_shell(SCENE, "Electronics Lab", 3.05)

	await load_room(SCENE)
	await walk_key(KEY_W, 102)
	await walk_key(KEY_A, 24)
	check(campus.nearby != null and campus.nearby.action_id == "lab_electronics",
		"Electronics Lab central aisle reaches Workbench with clear sightline: %s" % player.position)

	await walk_key(KEY_D, 24)
	await walk_key(KEY_W, 45)
	check(campus.nearby != null and campus.nearby.action_id == "room_class" and campus.nearby.name == "LabInstructor",
		"Electronics Lab central aisle reaches LabInstructor with clear sightline: %s" % player.position)

	await walk_key(KEY_D, 50)
	await walk_key(KEY_W, 52)
	check(campus.nearby != null and campus.nearby.action_id == "whiteboard",
		"Electronics Lab reaches Whiteboard with clear sightline: %s" % player.position)

	await walk_key(KEY_S, 52)
	await walk_key(KEY_A, 50)
	await walk_key(KEY_S, 145)
	check(campus.nearby != null and campus.nearby.action_id == "leave_room",
		"Electronics Lab central aisle returns to LeaveRoom: %s" % player.position)

func test_chemistry_lab() -> void:
	const SCENE := "res://scenes/chemistry_lab_level.tscn"
	await verify_spawn_and_shell(SCENE, "Chemistry Lab", 3.05)

	await load_room(SCENE)
	await walk_key(KEY_W, 102)
	await walk_key(KEY_A, 24)
	check(campus.nearby != null and campus.nearby.action_id == "lab_chemistry",
		"Chemistry Lab central aisle reaches ChemBench with clear sightline: %s" % player.position)

	await walk_key(KEY_D, 24)
	await walk_key(KEY_W, 45)
	check(campus.nearby != null and campus.nearby.action_id == "room_class" and campus.nearby.name == "LabInstructor",
		"Chemistry Lab central aisle reaches LabInstructor with clear sightline: %s" % player.position)

	await walk_key(KEY_D, 50)
	await walk_key(KEY_W, 52)
	check(campus.nearby != null and campus.nearby.action_id == "whiteboard",
		"Chemistry Lab reaches Whiteboard with clear sightline: %s" % player.position)

	await walk_key(KEY_S, 52)
	await walk_key(KEY_A, 50)
	await walk_key(KEY_S, 145)
	check(campus.nearby != null and campus.nearby.action_id == "leave_room",
		"Chemistry Lab central aisle returns to LeaveRoom: %s" % player.position)

func test_physics_lab() -> void:
	const SCENE := "res://scenes/physics_lab_level.tscn"
	await verify_spawn_and_shell(SCENE, "Physics Lab", 3.05)

	await load_room(SCENE)
	await walk_key(KEY_W, 102)
	await walk_key(KEY_A, 24)
	check(campus.nearby != null and campus.nearby.action_id == "lab_physics",
		"Physics Lab central aisle reaches PhysicsBench with clear sightline: %s" % player.position)

	await walk_key(KEY_D, 24)
	await walk_key(KEY_W, 45)
	check(campus.nearby != null and campus.nearby.action_id == "room_class" and campus.nearby.name == "LabInstructor",
		"Physics Lab central aisle reaches LabInstructor with clear sightline: %s" % player.position)

	await walk_key(KEY_D, 50)
	await walk_key(KEY_W, 52)
	check(campus.nearby != null and campus.nearby.action_id == "whiteboard",
		"Physics Lab reaches Whiteboard with clear sightline: %s" % player.position)

	await walk_key(KEY_S, 52)
	await walk_key(KEY_A, 50)
	await walk_key(KEY_S, 145)
	check(campus.nearby != null and campus.nearby.action_id == "leave_room",
		"Physics Lab central aisle returns to LeaveRoom: %s" % player.position)

func test_library() -> void:
	const SCENE := "res://scenes/library_level.tscn"
	await verify_spawn_and_shell(SCENE, "Library", 3.45)

	await load_room(SCENE)
	var calc: Node3D = campus.world.get_node_or_null("AlexCalculator") as Node3D
	check(calc != null and calc.visible and calc.has_node("CalculatorBody"),
		"Library includes visible AlexCalculator with calculator visual child")

	# Walk north to the middle reading table row, then west to Alex's calculator.
	await walk_key(KEY_W, 56)
	await walk_key(KEY_A, 60)
	check(campus.nearby != null and campus.nearby.action_id == "pickup_alex_calculator",
		"Library reaches AlexCalculator with clear sightline: %s" % player.position)

	# Return to central aisle, walk north to study & submission row.
	await walk_key(KEY_D, 48)
	await walk_key(KEY_W, 48)
	await walk_key(KEY_A, 24)
	check(campus.nearby != null and campus.nearby.action_id == "library_study",
		"Library reaches StudyTable with clear sightline: %s" % player.position)

	await walk_key(KEY_D, 48)
	check(campus.nearby != null and campus.nearby.action_id == "submit_assignment",
		"Library reaches AssignmentDrop with clear sightline: %s" % player.position)

	await walk_key(KEY_A, 24)
	await walk_key(KEY_W, 45)
	check(campus.nearby != null and campus.nearby.action_id == "room_class" and campus.nearby.name == "Librarian",
		"Library central aisle reaches Librarian with clear sightline: %s" % player.position)

	await walk_key(KEY_S, 145)
	check(campus.nearby != null and campus.nearby.action_id == "leave_room",
		"Library central aisle returns to LeaveRoom: %s" % player.position)
