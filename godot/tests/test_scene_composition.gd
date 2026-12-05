extends "res://tests/support/exploration_test_base.gd"
## Scene lifecycle, Inspector overrides, and input dependency composition.

func run() -> void:
	root.size = Vector2i(1280, 720)
	await reset_scenario()
	var student_scene: PackedScene = load("res://scenes/student.tscn")
	var standalone = student_scene.instantiate()
	check(standalone.has_node("Model/Backpack") and standalone.has_node("CameraPivot/SpringArm/Camera"), "Student model and camera exist before runtime initialization")
	standalone.position = Vector3(5, 0.1, 9)
	standalone.walk_speed = 2.0
	standalone.get_node("CameraPivot/SpringArm").spring_length = 3.0
	root.add_child(standalone)
	await ticks(3)
	check(not standalone.is_physics_processing(), "Standalone student waits safely for its input dependency")
	var local_input = load("res://scripts/exploration_input.gd").new()
	local_input.stick = Vector2(0, -1)
	standalone.configure(local_input, Vector3(5, 0.1, 9))
	await ticks(30)
	check(is_equal_approx(standalone.velocity.z, -2.0), "Inspector walk-speed override affects movement after delayed setup")
	check(is_equal_approx(standalone.spring.spring_length, 3.0), "Authored camera distance survives scene startup")
	standalone.configure(local_input, Vector3(5, 0.1, 9))
	standalone.yaw_sensitivity = 0.01
	local_input.camera_dragged.emit(Vector2(10, 0))
	check(is_equal_approx(standalone.camera_pivot.rotation.y, -0.1), "Inspector camera sensitivity works after repeated setup")
	check(is_zero_approx(player.camera_pivot.rotation.y), "Separate students keep independent camera transforms and input")
	var previous_yaw: float = standalone.camera_pivot.rotation.y
	standalone.configure(controls, Vector3(5, 0.1, 9))
	local_input.camera_dragged.emit(Vector2(10, 0))
	check(is_equal_approx(standalone.camera_pivot.rotation.y, previous_yaw), "Replacing input disconnects the previous camera signal")
	standalone.free()
	local_input.free()
	player.camera.current = true

	var second_campus = load("res://scenes/campus_level.tscn").instantiate()
	var edited_spawn: Marker3D = second_campus.get_node("World/Spawn")
	edited_spawn.position = Vector3(3, 0.1, 8)
	root.add_child(second_campus)
	check(second_campus.player.global_position.is_equal_approx(edited_spawn.global_position), "Campus startup honors the edited level spawn")
	second_campus.player.position.y = -10
	await ticks(20)
	check(second_campus.player.global_position.distance_to(edited_spawn.global_position) < 0.5, "Fall recovery honors the level-provided respawn")
	second_campus.free()
	player.camera.current = true
	controls.touch_visible = false
	check(campus.hud.hint.text == campus.hud.DESKTOP_HINT, "HUD restores desktop instructions when touch display is disabled")
	finish()
