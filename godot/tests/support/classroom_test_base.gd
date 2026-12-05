extends "res://tests/support/admission_test_base.gd"
## Fresh scenarios shared by PC/touch classroom suites; only run() orchestrates.

func arrive_for_class(use_touch: bool, with_id := true) -> void:
	await arrive(use_touch, with_id)
	controls.touch_visible = use_touch

func enter_room(use_touch: bool) -> void:
	await approach(Vector3(7, .1, -9.5))
	await act(use_touch)

func lounge_to_lesson_and_back(use_touch: bool) -> void:
	await arrive_for_class(use_touch)
	await approach(Vector3(0, .1, 2))
	await walk(Vector2(0, -1), 155, use_touch)
	await walk(Vector2(1, 0), 100, use_touch)
	check(campus.nearby != null and campus.nearby.display_name == "Enter Classroom 101", "A student physically reaches the classroom portal through the Main Building doorway: %s" % player.position)
	await act(use_touch)
	check(game.session.location == "classroom" and player.position.distance_to(Vector3(0, 0, 6)) < .3, "The portal spawns the student in Classroom 101's clear rear aisle")
	check(game.session.money == 20 and game.session.commuting_xp == 5 and game.session.inventory.has("student_id"), "Entering class preserves fare balance, commuting progress, and Student ID")
	check(controls.touch_visible == use_touch and not player.movement_locked, "Classroom arrival preserves the input mode and releases movement")
	await walk(Vector2(0, -1), 135, use_touch)
	check(campus.nearby != null and campus.nearby.display_name.contains("Professor"), "The clear central aisle physically connects the room entrance to the professor: %s" % player.position)
	await act(use_touch)
	check(game.session.academic_xp == 15 and game.session.energy == 95 and campus.dialogue_open, "Professor interaction completes today's hands-on lesson and shows its result")
	check(player.movement_locked, "Lesson dialogue pauses movement until dismissed")
	await cancel(use_touch)
	await act(use_touch)
	check(game.session.academic_xp == 15 and game.session.energy == 95, "Repeating the professor interaction cannot duplicate today's reward")
	await cancel(use_touch)
	await walk(Vector2(0, 1), 135, use_touch)
	check(campus.nearby != null and campus.nearby.display_name.contains("Return"), "Student physically walks back to the classroom exit")
	await act(use_touch)
	check(game.session.location == "campus" and player.position.distance_to(Vector3(7, 0, -9.5)) < .4, "Leaving class returns beside the same lounge portal")
	check(game.session.academic_xp == 15 and game.session.energy == 95 and game.session.money == 20, "Leaving retains attendance, energy, and money")
	check(campus.nearby != null and campus.nearby.display_name == "Enter Classroom 101", "Return spawn has an unobstructed sightline to the classroom portal")

func missing_admission_rejects_portal(use_touch: bool) -> void:
	await arrive_for_class(use_touch, false)
	await enter_room(use_touch)
	check(game.session.location == "campus" and campus.dialogue_open, "Even a forced approach to the lounge cannot use the classroom portal without admission")
	check(game.session.academic_xp == 0 and game.session.energy == 100 and game.session.money == 20, "Denied entry grants no academic progress and spends no energy or additional money")
	await cancel(use_touch)
	game.session.temporary_pass_day = game.session.day
	await act(use_touch)
	check(game.session.location == "classroom", "A current-day temporary pass also opens the classroom portal")

func low_energy_rejects_lesson(use_touch: bool) -> void:
	await arrive_for_class(use_touch)
	await enter_room(use_touch)
	game.session.energy = 4
	await approach(Vector3(0, .1, -3.5))
	await act(use_touch)
	check(game.session.academic_xp == 0 and game.session.energy == 4 and game.session.last_class_day == 0, "A tired student retains both energy and today's unclaimed lesson")
	check(campus.dialogue_open and campus.hud.dialogue.text.contains("tired"), "Professor explains why the tired student's lesson cannot proceed")
	await cancel(use_touch)
	await approach(Vector3(0, .1, 6))
	await act(use_touch)
	check(game.session.location == "campus" and game.session.energy == 4, "A tired student can always leave the classroom without spending energy")

func new_day_allows_another_lesson(use_touch: bool) -> void:
	await arrive_for_class(use_touch)
	await enter_room(use_touch)
	await approach(Vector3(0, .1, -3.5))
	await act(use_touch)
	await cancel(use_touch)
	await approach(Vector3(0, .1, 6))
	await act(use_touch)
	await approach(Vector3(-22, .1, 37))
	await act(use_touch)
	check(game.session.location == "home" and game.session.academic_xp == 15, "Free return home retains the classroom lesson reward")
	await approach(Vector3(-1.8, .1, -8.5))
	await act(use_touch)
	await act(use_touch)
	check(game.session.day == 2 and game.session.energy == 100 and game.session.last_class_day == 1, "Sleeping restores energy while preserving yesterday's attendance record")
	await cancel(use_touch)
	await approach(Vector3(.8, .1, 10.5))
	await act(use_touch)
	await enter_campus(use_touch)
	await enter_room(use_touch)
	await approach(Vector3(0, .1, -3.5))
	await act(use_touch)
	check(game.session.last_class_day == 2 and game.session.academic_xp == 30 and game.session.energy == 95, "A new day's professor interaction grants exactly one fresh lesson reward")

func furniture_walls_and_recovery(use_touch: bool) -> void:
	await arrive_for_class(use_touch)
	await enter_room(use_touch)
	await approach(Vector3(0, .1, -1.5))
	await walk(Vector2(1, 0), 100, use_touch)
	check(player.position.x > 2.5 and player.position.x < 2.85, "Classroom desks physically block walking through their surfaces: %s" % player.position)
	await approach(Vector3(7.5, .1, -3.5))
	await walk(Vector2(1, 0), 90, use_touch)
	check(player.position.x > 8.4 and player.position.x < 8.7, "Classroom perimeter collision keeps the student inside: %s" % player.position)
	await approach(Vector3(0, -10, 0))
	check(player.position.distance_to(Vector3(0, 0, 6)) < .4 and not player.movement_locked, "Falling resets the student to the classroom's own clear spawn")

func direct_entry_cannot_bypass_gate(use_touch: bool) -> void:
	await reset_day()
	game.level.controls.clear_controls()
	game.free()
	game = load("res://scenes/classroom.tscn").instantiate()
	root.add_child(game)
	current_scene = game
	sync_level()
	controls.touch_visible = use_touch
	await ticks(20)
	check(game.session.location == "campus" and player.position.z > 29, "Direct Classroom 101 startup redirects a fresh student to the outside campus gate")
	check(not game.session.can_enter_campus() and game.session.academic_xp == 0, "Direct classroom startup never grants credentials or attendance")
	await act(use_touch)
	check(campus.dialogue_open and campus.hud.dialogue.text.contains("Admin Office"), "Both input paths can ask the guard for admission guidance after direct classroom startup")
