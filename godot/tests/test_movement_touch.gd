extends "res://tests/support/exploration_test_base.gd"
## Touch movement, multitouch camera input, and focus recovery.

func run() -> void:
	root.size = Vector2i(1280, 720)
	await reset_scenario()
	var start: Vector3 = player.position
	touch(0, controls.stick_center() + Vector2(0, -65), true)
	await ticks(30)
	check(start.z - player.position.z > 1.5, "Touch stick moves forward")
	var touch_walk_distance := start.z - player.position.z
	check(campus.hud.hint.text == campus.hud.TOUCH_HINT, "Touch input updates HUD instructions")
	touch(0, controls.stick_center(), false)
	await ticks(20)
	check(Vector2(player.velocity.x, player.velocity.z).length() < 0.01, "Releasing touch stops movement")

	await reset_scenario()
	start = player.position
	touch(0, controls.stick_center() + Vector2(0, -65), true)
	touch(1, controls.run_center(), true)
	await ticks(30)
	check(start.z - player.position.z > touch_walk_distance * 1.4, "Touch stick and RUN sprint together")

	await reset_scenario()
	touch(2, controls.jump_center(), true)
	await ticks(8)
	check(player.position.y > 0.35, "Touch JUMP jumps")
	touch(2, controls.jump_center(), false)

	await reset_scenario()
	touch(0, controls.stick_center(), true)
	drag(0, controls.stick_center() + Vector2(65, 0), Vector2(65, 0))
	touch(3, Vector2(850, 250), true)
	drag(3, Vector2(930, 280), Vector2(80, 30))
	await ticks(2)
	check(controls.movement().x > 0.9 and player.camera_pivot.rotation.y < -0.1, "Separate touches move and orbit simultaneously")
	drag(3, Vector2(930, 300), Vector2(0, 100000))
	await ticks(1)
	check(player.spring.rotation.x >= -1.05, "Camera pitch cannot flip")
	controls.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	await ticks(20)
	check(controls.movement().is_zero_approx() and not controls.running() and not controls.mouse_orbit, "Losing focus releases all controls")
	finish()
