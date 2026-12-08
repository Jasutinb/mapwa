extends "res://tests/support/inventory_test_base.gd"
## Each pause scenario starts with a new game and drives the actual input boundary.

func menu(use_touch: bool) -> void:
	if use_touch:
		touch(9, controls.menu_center(), true)
	else:
		key(KEY_ESCAPE, true)
	await frames(3)
	if use_touch:
		touch(9, controls.menu_center(), false)
	else:
		key(KEY_ESCAPE, false)
	await frames(2)

func resume(use_touch: bool) -> void:
	if use_touch:
		await tap_panel(game.pause_menu.resume_button)
	else:
		await menu(false)

func frozen_world_and_clean_resume(use_touch: bool) -> void:
	await reset_day()
	await approach(Vector3(0, .1, 3))
	game.session.collect_notebook()
	game.session.money = 125
	if use_touch:
		touch(1, controls.stick_center() + Vector2(0, -65), true)
		touch(2, controls.jump_center(), true)
	else:
		key(KEY_W, true)
		key(KEY_SPACE, true)
	await ticks(5)
	var yaw: float = player.camera_pivot.rotation.y
	var timer := Timer.new()
	game.add_child(timer)
	timer.start(2.0)
	await menu(use_touch)
	var before_pause: Vector3 = player.position
	var remaining := timer.time_left
	check(paused and game.pause_menu.visible and controls.pause_active, "Pause control opens the menu and pauses the SceneTree")
	if use_touch:
		touch(3, Vector2(900, 200), true)
		drag(3, Vector2(1050, 200), Vector2(150, 0))
		touch(4, controls.inventory_center(), true)
		touch(5, controls.interact_center(), true)
	else:
		key(KEY_I, true)
		key(KEY_E, true)
		var mouse := InputEventMouseButton.new()
		mouse.button_index = MOUSE_BUTTON_RIGHT
		mouse.pressed = true
		Input.parse_input_event(mouse)
		var motion := InputEventMouseMotion.new()
		motion.relative = Vector2(150, 0)
		Input.parse_input_event(motion)
	await ticks(20)
	check(player.position.is_equal_approx(before_pause) and is_equal_approx(timer.time_left, remaining), "Pause freezes the airborne student and world timers")
	check(is_equal_approx(player.camera_pivot.rotation.y, yaw) and not game.inventory_panel.visible and not campus.dialogue_open, "Paused input cannot orbit, open the bag, or interact with the world")
	check(game.session.money == 125 and game.session.inventory.has("notebook") and game.session.day == 1, "Pausing preserves the current day, money, and inventory")
	await resume(use_touch)
	check(not paused and not controls.pause_active and not game.pause_menu.visible, "Resume closes the menu and restarts the world")
	await ticks(40)
	check(absf(player.position.z - before_pause.z) < .05 and controls.stick == Vector2.ZERO and not controls.mouse_orbit and not controls.take_jump(), "Resume clears held movement, camera, and jump inputs")
	var at: Vector3 = player.position
	if use_touch:
		touch(1, controls.stick_center() + Vector2(0, -65), true)
	else:
		key(KEY_W, true)
	await ticks(20)
	check(player.position.z < at.z - .8 and timer.time_left < remaining, "Fresh movement and world timers work after resuming")

func controls_page_and_buttons(use_touch: bool) -> void:
	await reset_day()
	await menu(use_touch)
	if use_touch:
		await tap_panel(game.pause_menu.controls_button)
	else:
		key(KEY_DOWN, true)
		await frames(2)
		key(KEY_DOWN, false)
		key(KEY_ENTER, true)
		await frames(2)
		key(KEY_ENTER, false)
	check(paused and game.pause_menu.showing_controls, "Controls page opens while the world stays paused")
	check(game.pause_menu.instructions.text.contains("MENU" if use_touch else "WASD"), "Controls help describes the current input path")
	if use_touch:
		await tap_panel(game.pause_menu.back_button)
	else:
		await menu(false)
	check(paused and not game.pause_menu.showing_controls, "Back returns to the pause page without resuming")
	if use_touch:
		await tap_panel(game.pause_menu.resume_button)
	else:
		key(KEY_ENTER, true)
		await frames(2)
		key(KEY_ENTER, false)
	check(not paused and not game.pause_menu.visible, "Resume button restores exploration")

func existing_modals_keep_precedence(use_touch: bool) -> void:
	await reset_day()
	await approach(Vector3(-1.8, .1, -8.5))
	await act(use_touch)
	if use_touch:
		await menu(true)
		check(campus.confirmation_open and not paused, "MENU cannot stack over sleep confirmation")
	await cancel(use_touch)
	check(not campus.dialogue_open and not paused and game.session.day == 1, "Dialogue cancellation keeps its existing input and does not open pause")
	await open_bag(use_touch)
	if use_touch:
		await menu(true)
		check(game.inventory_panel.visible and not paused, "MENU cannot stack over the backpack")
	await close_bag(use_touch)
	check(not game.inventory_panel.visible and not paused, "Backpack closure returns to exploration without pausing")
	await menu(use_touch)
	check(paused and game.pause_menu.visible, "Pause becomes available after the existing modal closes")
	await resume(use_touch)

func pause_reconnects_after_travel(use_touch: bool) -> void:
	await reset_day()
	game.session.money = 40
	game.session.collect_student_id()
	await approach(Vector3(.8, .1, 10.5))
	await act(use_touch)
	await menu(use_touch)
	check(game.session.location == "intramuros" and paused, "Pause reconnects after the bus journey")
	if use_touch:
		check(controls.touch_visible, "Touch mode remains visible after travelling and pausing")
	await resume(use_touch)
	await enter_campus(use_touch)
	await menu(use_touch)
	check(game.session.location == "campus" and paused and game.session.money == 20 and game.session.inventory.has("student_id"), "Campus pause retains travel progress and credentials")
	await resume(use_touch)
	await return_bus_home(use_touch)
	await menu(use_touch)
	check(game.session.location == "home" and paused and game.session.money == 0, "Pause reconnects after the complete return journey")
	await resume(use_touch)

func fresh_game_clears_pause(use_touch: bool) -> void:
	await reset_day()
	await menu(use_touch)
	await reset_day()
	check(not paused and not game.pause_menu.visible and not controls.pause_active, "Replacing a paused game resets the tree and modal state")
	await menu(use_touch)
	check(paused and game.pause_menu.visible, "A fresh game's pause input is connected once")
	await resume(use_touch)
