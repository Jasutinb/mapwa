extends "res://tests/support/inventory_test_base.gd"
## Every named admission scenario starts with a new game, session, and input state.

func arrive(use_touch: bool, with_id := false) -> void:
	await reset_day()
	game.session.money = 40
	if with_id:
		await approach(Vector3(-7.1, .1, -7.5))
		await act(use_touch)
		await cancel(use_touch)
	await approach(Vector3(.8, .1, 10.5))
	await act(use_touch)
	await enter_campus(use_touch)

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

func missing_id_blocks_entry(use_touch: bool) -> void:
	await arrive(use_touch)
	await act(use_touch)
	check(campus.dialogue_open and campus.hud.dialogue.text.contains("Admin Office"), "Guard explains the outside admin route when ID is missing")
	await cancel(use_touch)
	await walk(Vector2(0, -1), 85, use_touch)
	check(player.position.z > 28.4, "Locked gate physically blocks walking into campus: %s" % player.position)
	if use_touch:
		touch(2, controls.jump_center(), true)
	else:
		key(KEY_SPACE, true)
	await walk(Vector2(0, -1), 100, use_touch)
	check(player.position.z > 28.4, "Jumping cannot bypass the closed gate")
	if use_touch:
		touch(2, controls.jump_center(), false)
	else:
		key(KEY_SPACE, false)
	await approach(Vector3(-24, .1, 29.5))
	if use_touch:
		touch(2, controls.jump_center(), true)
	else:
		key(KEY_SPACE, true)
	await walk(Vector2(0, -1), 100, use_touch)
	check(player.position.z > 26.6, "Perimeter fence also blocks jumping around the gate")
	controls.clear_controls()
	game.session.collect_notebook()
	await open_bag(use_touch)
	await use_slot(use_touch)
	check(game.session.academic_xp == 0 and game.session.energy == 100 and game.inventory_panel.feedback.text.contains("entry"), "Notebook cannot award study progress before admission")

func bedroom_id_allows_entry(use_touch: bool) -> void:
	await arrive(use_touch, true)
	await act(use_touch)
	check(campus.hud.dialogue.text.contains("Student ID verified") and game.session.inventory.has("student_id"), "Guard verifies the bedroom ID without consuming it")
	await cancel(use_touch)
	await walk(Vector2(0, -1), 120, use_touch)
	check(player.position.z < 25, "Student carrying ID can walk through the open gate: %s" % player.position)
	check(game.session.temporary_pass_day == 0 and game.session.academic_xp == 0, "Normal ID entry grants no temporary pass or repeatable reward")

func admin_route_and_pass_allow_entry(use_touch: bool) -> void:
	await arrive(use_touch)
	await walk(Vector2(0, 1), 140, use_touch)
	await walk(Vector2(1, 0), 160, use_touch)
	await walk(Vector2(0, -1), 65, use_touch)
	check(campus.nearby != null and campus.nearby.display_name == "Admin attendant", "Student without ID can physically reach the admin desk from outside: %s" % player.position)
	await act(use_touch)
	check(game.session.temporary_pass_day == game.session.day and game.session.money == 20 and game.session.inventory.is_empty(), "Admin issues a free day pass without using an inventory slot")
	check(campus.hud.get_node("Presentation/DayStatus").text.contains("Pass: today"), "HUD shows the current-day temporary pass")
	await cancel(use_touch)
	await act(use_touch)
	check(campus.hud.dialogue.text.contains("already active") and game.session.academic_xp == 0, "Repeated pass requests do not grant academic XP")
	await cancel(use_touch)
	await walk(Vector2(0, 1), 65, use_touch)
	await walk(Vector2(-1, 0), 160, use_touch)
	await walk(Vector2(0, -1), 140, use_touch)
	await act(use_touch)
	check(campus.hud.dialogue.text.contains("Temporary campus pass verified"), "Guard recognizes the current-day pass")
	await cancel(use_touch)
	await walk(Vector2(0, -1), 100, use_touch)
	check(player.position.z < 26, "Temporary pass opens the physical gate: %s" % player.position)

func pass_expires_after_sleep(use_touch: bool) -> void:
	await arrive(use_touch)
	await approach(Vector3(-7, .1, 38))
	await act(use_touch)
	await cancel(use_touch)
	await approach(Vector3(-22, .1, 37))
	await act(use_touch)
	check(game.session.location == "home" and game.session.temporary_pass_day == 1, "Free return preserves today's pass until sleep")
	await approach(Vector3(-1.8, .1, -8.5))
	await act(use_touch)
	await act(use_touch)
	check(game.session.day == 2 and not game.session.can_enter_campus(), "Confirmed sleep expires the temporary pass")
	await cancel(use_touch)
	await approach(Vector3(.8, .1, 10.5))
	await act(use_touch)
	await enter_campus(use_touch)
	await act(use_touch)
	check(campus.hud.dialogue.text.contains("Admin Office") and game.session.money == 0, "Guard rejects yesterday's pass on the next arrival")
	await cancel(use_touch)
	await approach(Vector3(-22, .1, 37))
	await act(use_touch)
	check(game.session.location == "home" and game.session.money == 0, "Denied broke student can still walk home for free")

func admin_id_check_in_is_once_only(use_touch: bool) -> void:
	await arrive(use_touch, true)
	await approach(Vector3(-7, .1, 38))
	await act(use_touch)
	check(game.session.admin_checked_in and game.session.academic_xp == 5 and game.session.inventory.has("student_id"), "Admin check-in verifies the ID and awards five academic XP")
	await cancel(use_touch)
	await act(use_touch)
	check(game.session.academic_xp == 5 and campus.hud.dialogue.text.contains("already active"), "Repeated check-in cannot duplicate the enrollment reward")

func full_bag_can_get_pass(use_touch: bool) -> void:
	await arrive(use_touch)
	for item in ["notebook", "wallet", "laptop", "calculator", "charger"]:
		game.session.inventory.add(item)
	await approach(Vector3(-7, .1, 38))
	await act(use_touch)
	check(game.session.can_enter_campus() and game.session.inventory.size() == 5, "A full backpack does not prevent issuing the day pass")
	await cancel(use_touch)
	await reset_day()
	check(game.session.temporary_pass_day == 0 and not game.session.admin_checked_in, "A fresh game resets admission and enrollment state")
