extends "res://tests/support/exploration_test_base.gd"
## Desktop movement and camera behavior.

func run() -> void:
	root.size = Vector2i(1280, 720)
	await reset_scenario()
	check(player.is_on_floor(), "Spawn settles on courtyard floor")

	var start: Vector3 = player.position
	key(KEY_W, true)
	await ticks(30)
	key(KEY_W, false)
	var walk_distance: float = start.z - player.position.z
	check(walk_distance > 1.5, "PC W moves forward")

	await reset_scenario()
	start = player.position
	key(KEY_UP, true)
	key(KEY_SHIFT, true)
	await ticks(30)
	key(KEY_UP, false)
	key(KEY_SHIFT, false)
	check(start.z - player.position.z > walk_distance * 1.4, "PC arrows and Shift sprint")

	await reset_scenario()
	key(KEY_W, true)
	key(KEY_D, true)
	await ticks(25)
	check(Vector2(player.velocity.x, player.velocity.z).length() <= player.walk_speed + 0.01, "Diagonal speed stays capped")
	key(KEY_W, false)
	key(KEY_D, false)

	await reset_scenario()
	key(KEY_SPACE, true)
	await ticks(8)
	key(KEY_SPACE, false)
	check(player.position.y > 0.35, "PC Space jumps")
	await ticks(55)
	check(player.is_on_floor(), "Jump lands on courtyard floor")

	var mouse := InputEventMouseButton.new()
	mouse.button_index = MOUSE_BUTTON_RIGHT
	mouse.pressed = true
	Input.parse_input_event(mouse)
	var motion := InputEventMouseMotion.new()
	motion.relative = Vector2(80, 25)
	Input.parse_input_event(motion)
	await ticks(2)
	check(player.camera_pivot.rotation.y < -0.1, "PC right-drag orbits camera")
	finish()
