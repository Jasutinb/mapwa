extends "res://tests/support/student_life_test_base.gd"
## Shared desktop and touch integration scenarios for interactive class whiteboards.

func select_wb_choice(index: int, use_touch: bool) -> void:
	if use_touch:
		await tap_panel(game.whiteboard_panel.choices_box.get_child(index))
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
	await approach(Vector3(3.4, .1, -7.0))
	check(campus.nearby != null and campus.nearby.action_id == "whiteboard",
		"Classroom 101 front-east aisle reaches Whiteboard cleanly")
	await act(use_touch)
	check(game.whiteboard_panel.visible and controls.whiteboard_active and player.movement_locked,
		"Whiteboard modal opens via player interaction and locks movement")
	check(game.whiteboard_panel.course_tabs.visible and game.whiteboard_panel.course_tabs.get_child_count() == 3,
		"Classroom 101 whiteboard displays Academics, Math, and GED tabs")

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

	# Wrong answer -> hint, 0 XP.
	var acad_prob: Dictionary = game.session.whiteboard.current_problem("academics", game.session.day)
	var wrong_idx := posmod(int(acad_prob["correct_index"]) + 1, 4)
	await select_wb_choice(wrong_idx, use_touch)
	await submit_wb(use_touch)
	check(game.session.skills.get_xp("academics") == 0 and game.whiteboard_panel.feedback_label.text.contains("Hint:"),
		"Wrong answer shows hint and awards 0 XP")

	# Correct answer -> +5 academics XP at 0 energy, live 3D wall prop updates.
	await solve_active_whiteboard(use_touch, "academics")
	check(game.session.skills.get_xp("academics") == 5 and game.session.energy == 100 and game.whiteboard_panel.feedback_label.text.contains("+5 Academics XP"),
		"Correct Academics answer awards +5 academics XP at 0 energy cost")
	var wall_board: Node3D = campus.world.get_node("WhiteboardProp")
	check(wall_board.status_label.text.contains("Daily Academics board solved"),
		"3D WhiteboardProp updates live on classroom wall after solving")

	# Next problem -> Practice Mode (0 extra XP).
	await next_wb_problem(use_touch)
	await solve_active_whiteboard(use_touch, "academics")
	check(game.session.skills.get_xp("academics") == 5 and game.whiteboard_panel.feedback_label.text.contains("Practice mode"),
		"Second solve on same course/day runs in Practice Mode with 0 extra XP")

	# Switch to Math tab -> +5 math XP.
	await switch_wb_course(1, use_touch)
	check(game.whiteboard_panel.active_course == "math", "Switched Classroom 101 whiteboard to Math")
	await solve_active_whiteboard(use_touch, "math")
	check(game.session.skills.get_xp("math") == 5, "Math board problem awards +5 math XP")

	# Switch to GED tab -> +5 academics XP.
	await switch_wb_course(2, use_touch)
	check(game.whiteboard_panel.active_course == "ged", "Switched Classroom 101 whiteboard to GED")
	await solve_active_whiteboard(use_touch, "ged")
	check(game.session.skills.get_xp("academics") == 10, "GED board problem awards +5 academics XP")

	await close_wb(use_touch)
	check(not game.whiteboard_panel.visible and not controls.whiteboard_active and not player.movement_locked,
		"Closing whiteboard unlocks exploration cleanly")

	# Return to campus.
	await approach(Vector3(0, .1, 6.0))
	await act(use_touch)

	# 2. Programming Lab (North Building N302) -> +5 programming XP.
	await approach(Vector3(18.0, .1, -1.8))
	await act(use_touch)
	check(game.session.location == "programming_lab", "Entered Programming Lab (N302)")
	await approach(Vector3(3.4, .1, -7.0))
	await act(use_touch)
	check(game.whiteboard_panel.visible and not game.whiteboard_panel.course_tabs.visible,
		"Programming Lab whiteboard opens cleanly without multi-course tabs")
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
	check(game.whiteboard_panel.active_course == "math",
		"Day 2 (Tuesday) Classroom 101 whiteboard defaults to Math")
	await next_wb_problem(use_touch)
	await solve_active_whiteboard(use_touch, "math")
	check(game.session.skills.get_xp("math") == 10,
		"Day 2 restores the daily Math whiteboard bonus (+5 math XP)")
	await close_wb(use_touch)
