extends SceneTree
class_name ExplorationTestBase
## Shared process-isolated fixture for Godot gameplay integration tests.

var failures := 0
var checks := 0
var campus: Node3D
var player: CharacterBody3D
var controls: Control

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	push_error("A gameplay test must implement run().")
	finish()

func check(condition: bool, description: String) -> void:
	checks += 1
	if condition:
		print("PASS: ", description)
	else:
		failures += 1
		push_error(description)

func ticks(count: int) -> void:
	for _i in range(count):
		await physics_frame

func frames(count: int = 1) -> void:
	for _i in range(count):
		await process_frame

func key(code: Key, pressed: bool) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = code
	event.pressed = pressed
	Input.parse_input_event(event)

func touch(index: int, at: Vector2, pressed: bool) -> void:
	var event := InputEventScreenTouch.new()
	event.index = index
	event.position = at
	event.pressed = pressed
	Input.parse_input_event(event)

func drag(index: int, at: Vector2, delta: Vector2) -> void:
	var event := InputEventScreenDrag.new()
	event.index = index
	event.position = at
	event.relative = delta
	Input.parse_input_event(event)

func reset_scenario(at := Vector3.INF) -> void:
	Input.flush_buffered_events()
	if is_instance_valid(controls):
		controls.clear_controls()
	if is_instance_valid(campus):
		campus.free()
	campus = load("res://scenes/campus_level.tscn").instantiate()
	root.add_child(campus)
	current_scene = campus
	player = campus.player
	controls = campus.controls
	controls.touch_visible = false
	if at != Vector3.INF:
		player.position = at
	await ticks(20)

func finish() -> void:
	print("Godot gameplay checks: ", failures, " failure(s)")
	if failures == 0:
		print("MAPWA_TEST_RESULT: PASS (", checks, " checks)")
	quit(1 if failures else 0)
