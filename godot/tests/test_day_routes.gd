extends "res://tests/support/day_test_base.gd"
## Validate the physical routes as well as the interaction-focused day suites.

func run() -> void:
	root.size = Vector2i(1280, 720)
	for use_touch in [false, true]:
		await test_home_route(use_touch)
		await test_arrival_to_study(use_touch)
	finish()

func walk(direction: Vector2, count: int, use_touch: bool) -> void:
	if use_touch:
		touch(1, controls.stick_center() + direction * 65, true)
	else:
		key(KEY_D if direction.x > 0 else KEY_A, direction.x != 0)
		key(KEY_S if direction.y > 0 else KEY_W, direction.y != 0)
	await ticks(count)
	if use_touch:
		touch(1, controls.stick_center(), false)
	else:
		for code in [KEY_A, KEY_D, KEY_W, KEY_S]:
			key(code, false)
	await ticks(12)

func test_home_route(use_touch: bool) -> void:
	await reset_day()
	await walk(Vector2(0, -1), 170, use_touch)
	await walk(Vector2(-1, 0), 28, use_touch)
	check(player.position.z < -7 and campus.nearby != null and campus.nearby.display_name == "Sleep until tomorrow", "Walking from home spawn reaches the bed through the bedroom doorway")
	await walk(Vector2(1, 0), 28, use_touch)
	await walk(Vector2(0, 1), 276, use_touch)
	check(player.position.z > 10 and campus.nearby != null and campus.nearby.display_name.contains("Bus to Intramuros"), "Walking from the bedroom through the front door reaches the bus")

func test_arrival_to_study(use_touch: bool) -> void:
	await reset_day()
	game.session.money = 250
	game.session.collect_notebook()
	game.session.collect_student_id()
	await approach(Vector3(.8, .1, 10.5))
	await act(use_touch)
	await enter_campus(use_touch)
	await walk(Vector2(0, -1), 325, use_touch)
	check(player.position.z < 12, "Bus arrival has a clear path past Research: %s" % player.position)
	await walk(Vector2(1, 0), 260, use_touch)
	check(absf(player.position.x) < 1, "Forecourt route reaches the lounge entrance: %s" % player.position)
	await walk(Vector2(0, -1), 275, use_touch)
	await walk(Vector2(-1, 0), 85, use_touch)
	check(player.position.z < -6 and campus.nearby != null and campus.nearby.display_name.contains("Study /"), "Bus arrival connects to the study desk through the forecourt and lounge doorway: %s" % player.position)
	await act(use_touch)
	check(game.session.academic_xp == 10, "Student can study after physically walking from the bus stop")
