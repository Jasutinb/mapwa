extends "res://tests/support/student_life_test_base.gd"
## Shared desktop and touch integration scenarios for interactive 3D class whiteboards.

func _click_screen(point: Vector2) -> void:
	var down := InputEventMouseButton.new()
	down.button_index = MOUSE_BUTTON_LEFT
	down.position = point
	down.global_position = point
	down.pressed = true
	Input.parse_input_event(down)
	await frames(2)
	var up := InputEventMouseButton.new()
	up.button_index = MOUSE_BUTTON_LEFT
	up.position = point
	up.global_position = point
	up.pressed = false
	Input.parse_input_event(up)
	await frames(2)

func select_wb_choice(index: int, use_touch: bool) -> void:
	var wall_board: Node3D = campus.world.get_node("WhiteboardProp")
	if use_touch:
		var screen_pt: Vector2 = wall_board.choice_screen_center(index)
		touch(9, screen_pt, true)
		await frames(2)
		touch(9, screen_pt, false)
		await frames(2)
	else:
		key(KEY_1 + index, true)
		await frames(2)
		key(KEY_1 + index, false)
		await frames(2)

func submit_wb(use_touch: bool) -> void:
	if use_touch:
		await tap_panel(game.whiteboard_panel.check_button)
	else:
		key(KEY_E, true)
		await frames(2)
		key(KEY_E, false)
		await frames(2)

func next_wb_problem(use_touch: bool) -> void:
	if use_touch:
		await tap_panel(game.whiteboard_panel.next_button)
	else:
		key(KEY_N, true)
		await frames(2)
		key(KEY_N, false)
		await frames(2)

func switch_wb_course(tab_index: int, use_touch: bool) -> void:
	if use_touch:
		await tap_panel(game.whiteboard_panel.course_tabs.get_child(tab_index))
	else:
		key(KEY_TAB, true)
		await frames(2)
		key(KEY_TAB, false)
		await frames(2)

func close_wb(use_touch: bool) -> void:
	if use_touch:
		await tap_panel(game.whiteboard_panel.close_button)
	else:
		await cancel(false)
	await ticks(15)

func solve_active_whiteboard(use_touch: bool, course_id: String) -> void:
	var prob: Dictionary = game.session.whiteboard.current_problem(course_id, game.session.day)
	await select_wb_choice(int(prob["correct_index"]), use_touch)
	await submit_wb(use_touch)

func test_whiteboards(use_touch: bool) -> void:
	await arrive_admitted(use_touch, true, 160)

	# 1. Classroom 101 (Main Building): Lecture Whiteboard (Academics, Math, GED)
	await approach(Vector3(7.0, .1, -9.5))
	await act(use_touch)
	check(game.session.location == "classroom", "Entered Classroom 101")

	var wall_board: Node3D = campus.world.get_node("WhiteboardProp")
	var acad_prob: Dictionary = game.session.whiteboard.current_problem("academics", game.session.day)
	check(wall_board.ambient_prompt_text() == String(acad_prob["prompt"]) and not wall_board.surface.focused,
		"Ambient 3D classroom whiteboard displays the live question prompt before opening")

	await approach(Vector3(3.4, .1, -7.0))
	check(campus.nearby != null and campus.nearby.action_id == "whiteboard",
		"Classroom 101 front-east aisle reaches Whiteboard cleanly")
	await act(use_touch)
	await frames(3)
	check(game.whiteboard_panel.visible and controls.whiteboard_active and player.movement_locked,
		"Whiteboard opens via player interaction and locks movement")
	check(wall_board.board_camera.current and not player.camera.current and wall_board.surface.focused and not campus.hud.get_node("Presentation").visible and not player.model.visible,
		"Opening whiteboard focuses 3D BoardCamera, shows choices on board, and hides HUD chrome & student model")
	check(game.whiteboard_panel.course_tabs.visible and game.whiteboard_panel.course_tabs.get_child_count() == 3,
		"Classroom 101 whiteboard displays Academics, Math, and GED pills above frame")

	# Movement, camera, and modal stacking isolation while Whiteboard is open.
	var start: Vector3 = player.position
	var yaw: float = player.camera_pivot.rotation.y
	if use_touch:
		touch(1, controls.stick_center() + Vector2(0, -65), true)
		drag(2, Vector2(900, 200), Vector2(150, 0))
		touch(3, controls.menu_center(), true)
		touch(4, controls.inventory_center(), true)
		touch(5, controls.planner_center(), true)
	else:
		key(KEY_W, true)
		key(KEY_I, true)
		key(KEY_P, true)
		var mouse := InputEventMouseButton.new()
		mouse.button_index = MOUSE_BUTTON_RIGHT
		mouse.pressed = true
		Input.parse_input_event(mouse)
		var motion := InputEventMouseMotion.new()
		motion.relative = Vector2(150, 0)
		Input.parse_input_event(motion)
	await ticks(15)
	check(player.position.distance_to(start) < .05 and is_equal_approx(player.camera_pivot.rotation.y, yaw),
		"Whiteboard blocks player movement and camera orbit")
	check(not paused and not game.inventory_panel.visible and not game.planner_panel.visible,
		"Pause, Backpack, and Student Planner cannot stack over Whiteboard")
	controls.clear_controls()

	# Initial open state: no choice pre-selected, Check disabled.
	check(game.whiteboard_panel.selected_choice == -1 and game.whiteboard_panel.check_button.disabled and game.whiteboard_panel.check_button.text == "Check" and game.whiteboard_panel.next_button.visible,
		"Whiteboard opens with no pre-selected choice and Check disabled")
	await submit_wb(use_touch)
	check(game.session.skills.get_xp("academics") == 0 and game.whiteboard_panel.selected_choice == -1,
		"Pressing Check before picking a choice does not submit")

	# Direct 3D board click verification on desktop (touch already taps projected 3D board coordinates).
	var wrong_idx := posmod(int(acad_prob["correct_index"]) + 1, 4)
	if not use_touch:
		await _click_screen(wall_board.choice_screen_center(wrong_idx))
	else:
		await select_wb_choice(wrong_idx, use_touch)
	check(game.whiteboard_panel.selected_choice == wrong_idx and not game.whiteboard_panel.check_button.disabled,
		"Picking a choice directly on the 3D whiteboard enables Check")
	await submit_wb(use_touch)
	var wrong_btn: Button = game.whiteboard_panel.choices_box.get_child(wrong_idx)
	check(game.session.skills.get_xp("academics") == 0 and game.whiteboard_panel.feedback_label.text.contains("Hint:"),
		"Wrong answer shows hint and awards 0 XP")
	check(wrong_btn.disabled and wrong_btn.text.contains("✗") and game.whiteboard_panel.selected_choice == -1 and game.whiteboard_panel.check_button.disabled,
		"Wrong answer marks and disables that choice and resets selection for retry")
	await select_wb_choice(wrong_idx, use_touch)
	check(game.whiteboard_panel.selected_choice == -1,
		"Eliminated wrong choice cannot be re-selected")

	# Correct answer -> +5 academics XP at 0 energy, choices locked, primary action promoted to Next.
	var correct_idx := int(acad_prob["correct_index"])
	await solve_active_whiteboard(use_touch, "academics")
	check(game.session.skills.get_xp("academics") == 5 and game.session.energy == 100 and game.whiteboard_panel.feedback_label.text.contains("+5 Academics XP"),
		"Correct Academics answer awards +5 academics XP at 0 energy cost")
	var all_locked := true
	for i in range(4):
		if not game.whiteboard_panel.choices_box.get_child(i).disabled:
			all_locked = false
	check(game.whiteboard_panel.answered_correct and all_locked and game.whiteboard_panel.choices_box.get_child(correct_idx).text.contains("✓"),
		"Correct answer locks all choices and highlights the right answer with ✓")
	check(game.whiteboard_panel.check_button.text == "Next" and not game.whiteboard_panel.check_button.disabled and not game.whiteboard_panel.next_button.visible,
		"Correct answer promotes primary button and E/Enter to Next")
	check(wall_board.is_ambient_solved(),
		"3D WhiteboardProp tracks daily solved status live")

	# Advance via promoted primary action (E on desktop / primary Next button on touch) -> Practice Mode (0 extra XP).
	await submit_wb(use_touch)
	check(not game.whiteboard_panel.answered_correct and game.whiteboard_panel.selected_choice == -1 and game.whiteboard_panel.check_button.text == "Check" and game.whiteboard_panel.check_button.disabled and game.whiteboard_panel.next_button.visible,
		"Promoted Next action advances cleanly and unlocks choices with no pre-selection")
	await solve_active_whiteboard(use_touch, "academics")
	check(game.session.skills.get_xp("academics") == 5 and game.whiteboard_panel.feedback_label.text.contains("Practice"),
		"Second solve on same course/day runs in Practice mode with 0 extra XP")

	# Switch to Math pill -> +5 math XP.
	await switch_wb_course(1, use_touch)
	check(game.whiteboard_panel.active_course == "math", "Switched Classroom 101 whiteboard to Math")
	await solve_active_whiteboard(use_touch, "math")
	check(game.session.skills.get_xp("math") == 5, "Math board problem awards +5 math XP")

	# Switch to GED pill -> +5 academics XP.
	await switch_wb_course(2, use_touch)
	check(game.whiteboard_panel.active_course == "ged", "Switched Classroom 101 whiteboard to GED")
	await solve_active_whiteboard(use_touch, "ged")
	check(game.session.skills.get_xp("academics") == 10, "GED board problem awards +5 academics XP")

	await close_wb(use_touch)
	check(not game.whiteboard_panel.visible and not controls.whiteboard_active and not player.movement_locked,
		"Closing whiteboard unlocks exploration cleanly")
	check(player.camera.current and not wall_board.board_camera.current and not wall_board.surface.focused and campus.hud.get_node("Presentation").visible and player.model.visible,
		"Closing whiteboard restores player camera, ambient 3D board, HUD chrome, and student model")

	# Return to campus.
	await approach(Vector3(0, .1, 6.0))
	await act(use_touch)

	# 2. Programming Lab (North Building N302) -> +5 programming XP.
	await approach(Vector3(18.0, .1, -1.8))
	await act(use_touch)
	check(game.session.location == "programming_lab", "Entered Programming Lab (N302)")
	await approach(Vector3(3.4, .1, -7.0))
	await act(use_touch)
	await frames(3)
	check(game.whiteboard_panel.visible and not game.whiteboard_panel.course_tabs.visible,
		"Programming Lab whiteboard opens cleanly without multi-course pills")
	await solve_active_whiteboard(use_touch, "programming")
	check(game.session.skills.get_xp("programming") == 5, "Programming Lab whiteboard awards +5 programming XP")
	await close_wb(use_touch)
	await approach(Vector3(0, .1, 6.0))
	await act(use_touch)

	# 3. Electronics Lab (North Building N305) -> +5 electronics XP.
	await approach(Vector3(18.0, .1, 3.75))
	await act(use_touch)
	check(game.session.location == "electronics_lab", "Entered Electronics Lab (N305)")
	await approach(Vector3(3.4, .1, -7.0))
	await act(use_touch)
	await frames(3)
	await solve_active_whiteboard(use_touch, "electronics")
	check(game.session.skills.get_xp("electronics") == 5, "Electronics Lab whiteboard awards +5 electronics XP")
	await close_wb(use_touch)
	await approach(Vector3(0, .1, 6.0))
	await act(use_touch)

	# 4. Chemistry Lab (North Building N401) -> +5 science XP.
	await approach(Vector3(18.0, .1, -12.75))
	await act(use_touch)
	check(game.session.location == "chemistry_lab", "Entered Chemistry Lab (N401)")
	await approach(Vector3(3.4, .1, -7.0))
	await act(use_touch)
	await frames(3)
	await solve_active_whiteboard(use_touch, "chemistry")
	check(game.session.skills.get_xp("science") == 5, "Chemistry Lab whiteboard awards +5 science XP")
	await close_wb(use_touch)
	await approach(Vector3(0, .1, 6.0))
	await act(use_touch)

	# 5. Physics Lab (West Building W312) -> +5 science XP (total 10 science XP).
	await approach(Vector3(12.0, .1, -34.2))
	await act(use_touch)
	check(game.session.location == "physics_lab", "Entered Physics Lab (W312)")
	await approach(Vector3(3.4, .1, -7.0))
	await act(use_touch)
	await frames(3)
	await solve_active_whiteboard(use_touch, "physics")
	check(game.session.skills.get_xp("science") == 10, "Physics Lab whiteboard awards +5 science XP")
	await close_wb(use_touch)
	await approach(Vector3(0, .1, 6.0))
	await act(use_touch)

	# 6. Library has no classroom whiteboard.
	await approach(Vector3(-18.0, .1, -12.75))
	await act(use_touch)
	check(game.session.location == "library" and campus.world.get_node_or_null("Whiteboard") == null,
		"Library stays a quiet study space with no classroom whiteboard")
	await approach(Vector3(0, .1, 6.0))
	await act(use_touch)

	# 7. Next day restores daily whiteboard bonus cleanly.
	await approach(Vector3(-22, .1, 37))
	await act(use_touch)
	await approach(Vector3(-1.8, .1, -8.5))
	await act(use_touch)
	await act(use_touch)
	await cancel(use_touch)
	check(game.session.day == 2, "Slept to Day 2 (Tuesday)")
	await approach(Vector3(.8, .1, 10.5))
	await act(use_touch)
	await enter_campus(use_touch)
	await approach(Vector3(7.0, .1, -9.5))
	await act(use_touch)
	await approach(Vector3(3.4, .1, -7.0))
	await act(use_touch)
	await frames(3)
	check(game.whiteboard_panel.active_course == "math",
		"Day 2 (Tuesday) Classroom 101 whiteboard defaults to Math")
	await next_wb_problem(use_touch)
	await solve_active_whiteboard(use_touch, "math")
	check(game.session.skills.get_xp("math") == 10,
		"Day 2 restores the daily Math whiteboard bonus (+5 math XP)")
	await close_wb(use_touch)
