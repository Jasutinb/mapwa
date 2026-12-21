extends "res://tests/support/pause_test_base.gd"
## Shared integration scenarios for Milestones A-E driven via desktop and touch inputs.

func arrive_admitted(use_touch: bool, with_id := true, money := 200) -> void:
	await reset_day()
	game.session.money = money
	if with_id:
		game.session.collect_student_id()
	await approach(Vector3(.8, .1, 10.5))
	await act(use_touch)
	await enter_campus(use_touch)
	controls.touch_visible = use_touch

func open_planner(use_touch: bool) -> void:
	if use_touch:
		touch(10, controls.planner_center(), true)
	else:
		key(KEY_P, true)
	await frames(3)
	if use_touch:
		touch(10, controls.planner_center(), false)
	else:
		key(KEY_P, false)
	await frames(2)

func select_planner_tab(index: int, use_touch: bool) -> void:
	if use_touch:
		await tap_panel(game.planner_panel.tabs.get_child(index))
	else:
		key(KEY_1 + index, true)
		await frames(2)
		key(KEY_1 + index, false)
		await frames(2)

func close_planner(use_touch: bool) -> void:
	if use_touch:
		await tap_panel(game.planner_panel.close_button)
	else:
		await cancel(false)
	await ticks(15)

func test_cafeteria_and_stats(use_touch: bool) -> void:
	await arrive_admitted(use_touch, true, 120)
	check(campus.hud.get_node("Presentation/DayStatus").text.contains("Stress 0/100") and campus.hud.get_node("Presentation/DayStatus").text.contains("Good Standing"), "HUD displays Stress and Academic Standing")
	# Enter Cafeteria from South Building arcade.
	await approach(Vector3(-18.0, .1, -1.8))
	await act(use_touch)
	check(game.session.location == "cafeteria" and player.position.distance_to(Vector3(0, 0, 6)) < .4, "Cafeteria portal spawns student inside the Cafeteria")
	check(controls.touch_visible == use_touch and not player.movement_locked, "Cafeteria arrival preserves input mode and unlocks movement")

	# Full energy rejects meal purchase without charging money.
	await approach(Vector3(0, .1, -3.5))
	await act(use_touch)
	check(game.session.money == 100 and game.session.energy == 100 and campus.hud.dialogue.text.contains("full"), "Cafeteria rejects meal purchase at full energy")
	await cancel(use_touch)

	# Tired student buys a meal for ₱50 (+40 energy, +5 finance XP).
	game.session.energy = 40
	await act(use_touch)
	check(game.session.energy == 80 and game.session.money == 50 and game.session.skills.get_xp("finance") == 5, "Cafeteria meal restores 40 energy, costs ₱50, and grants 5 finance XP")
	await cancel(use_touch)

	# Insufficient funds rejects meal purchase cleanly.
	game.session.money = 30
	await act(use_touch)
	check(game.session.energy == 80 and game.session.money == 30 and campus.hud.dialogue.text.contains("₱50"), "Insufficient funds rejects cafeteria meal without partial effects")
	await cancel(use_touch)

	# Leave Cafeteria back to CafeteriaReturn.
	await approach(Vector3(0, .1, 6.0))
	await act(use_touch)
	check(game.session.location == "campus" and player.position.distance_to(Vector3(-18.0, 0, -1.8)) < .5, "Leaving Cafeteria returns student to CafeteriaReturn on campus")

	# Low-energy stress + sleep stress recovery + Excellent Standing recognition bonus.
	game.session.collect_notebook()
	game.session.energy = 20
	await approach(Vector3(-6, .1, -10.1))
	await act(use_touch)
	check(game.session.energy == 10 and game.session.stats.stress == 5, "Studying down to low energy adds low-energy stress")
	await cancel(use_touch)

	game.session.stats.stress = 30
	game.session.stats.grade_standing = 95
	game.session.money = 100
	await approach(Vector3(-22, .1, 37))
	await act(use_touch)
	check(game.session.location == "home", "Walk home returns from campus with stats preserved")
	await approach(Vector3(-1.8, .1, -8.5))
	await act(use_touch)
	await act(use_touch)
	check(game.session.day == 2 and game.session.stats.stress == 10 and game.session.money == 150, "Sleep eases stress by 20 and pays the ₱50 Excellent Standing recognition bonus")
	await cancel(use_touch)

	# Direct launch of cafeteria.tscn without credentials redirects to campus gate.
	await reset_day()
	game.level.controls.clear_controls()
	game.free()
	game = load("res://scenes/cafeteria.tscn").instantiate()
	root.add_child(game)
	current_scene = game
	sync_level()
	controls.touch_visible = use_touch
	await ticks(20)
	check(game.session.location == "campus" and player.position.z > 29, "Direct Cafeteria launch without admission redirects to the outside campus gate")

func test_campus_rooms(use_touch: bool) -> void:
	await arrive_admitted(use_touch, true, 120)

	# Programming Lab entry, practice (completes Hello World!), and exit.
	await approach(Vector3(18.0, .1, -1.8))
	await act(use_touch)
	check(game.session.location == "programming_lab" and game.session.quests.is_objective_done("hello_world", "enter_programming_lab"), "Entering Programming Lab spawns inside and marks Hello World lab objective")
	await approach(Vector3(-2.0, .1, -1.5))
	await act(use_touch)
	check(game.session.skills.get_xp("programming") == 20 and game.session.energy == 85 and game.session.quests.is_completed("hello_world"), "Programming Lab practice grants +15 programming XP and completes Hello World (+5 bonus)")
	await cancel(use_touch)
	await approach(Vector3(0, .1, 6.0))
	await act(use_touch)
	check(game.session.location == "campus" and player.position.distance_to(Vector3(18.0, 0, -1.8)) < .5, "Leaving Programming Lab returns to ProgrammingLabReturn")

	# Electronics Lab (North Building N305) entry, practice, and exit.
	await approach(Vector3(18.0, .1, 3.75))
	await act(use_touch)
	check(game.session.location == "electronics_lab", "Electronics Lab portal enters the Electronics Lab (N305)")
	await approach(Vector3(-2.0, .1, -1.5))
	await act(use_touch)
	check(game.session.skills.get_xp("electronics") == 15 and game.session.energy == 70, "Electronics Lab workbench grants +15 electronics XP and costs 15 energy")
	await cancel(use_touch)
	await approach(Vector3(0, .1, 6.0))
	await act(use_touch)
	check(game.session.location == "campus" and player.position.distance_to(Vector3(18.0, 0, 3.75)) < .5, "Leaving Electronics Lab returns to ElectronicsLabReturn on North Building arcade")

	# Chemistry Lab (North Building N401) entry, practice, and exit.
	await approach(Vector3(18.0, .1, -12.75))
	await act(use_touch)
	check(game.session.location == "chemistry_lab", "Chemistry Lab portal enters the Chemistry Lab (N401)")
	await approach(Vector3(-2.0, .1, -1.5))
	await act(use_touch)
	check(game.session.skills.get_xp("science") == 15 and game.session.energy == 55, "Chemistry Lab wet bench grants +15 science XP and costs 15 energy")
	await cancel(use_touch)
	await approach(Vector3(0, .1, 6.0))
	await act(use_touch)
	check(game.session.location == "campus" and player.position.distance_to(Vector3(18.0, 0, -12.75)) < .5, "Leaving Chemistry Lab returns to ChemistryLabReturn on North Building arcade")

	# Physics Lab (West Building W312) entry, practice, and exit.
	await approach(Vector3(12.0, .1, -34.2))
	await act(use_touch)
	check(game.session.location == "physics_lab", "Physics Lab portal enters the Physics Lab (W312)")
	await approach(Vector3(-2.0, .1, -1.5))
	await act(use_touch)
	check(game.session.skills.get_xp("science") == 30 and game.session.energy == 40, "Physics Lab apparatus bench grants +15 science XP and costs 15 energy")
	await cancel(use_touch)
	await approach(Vector3(0, .1, 6.0))
	await act(use_touch)
	check(game.session.location == "campus" and player.position.distance_to(Vector3(12.0, 0, -34.2)) < .5, "Leaving Physics Lab returns to PhysicsLabReturn at West Building")

	# Library entry, quiet study, and exit.
	await approach(Vector3(-18.0, .1, -12.75))
	await act(use_touch)
	check(game.session.location == "library", "Library portal enters the Library")
	await approach(Vector3(-2.0, .1, -1.5))
	await act(use_touch)
	check(game.session.skills.get_xp("academics") == 10 and game.session.skills.get_xp("discipline") == 5 and game.session.energy == 30, "Library study grants +10 academics XP and +5 discipline XP for 10 energy")
	await cancel(use_touch)
	await approach(Vector3(0, .1, 6.0))
	await act(use_touch)
	check(game.session.location == "campus" and player.position.distance_to(Vector3(-18.0, 0, -12.75)) < .5, "Leaving Library returns to LibraryReturn")

	# Admission rejection on campus portals without credentials.
	await arrive_admitted(use_touch, false, 60)
	await approach(Vector3(18.0, .1, -1.8))
	await act(use_touch)
	check(game.session.location == "campus" and campus.dialogue_open and campus.hud.dialogue.text.contains("Student ID"), "Unadmitted student is rejected at Programming Lab portal")
	await cancel(use_touch)

	# Direct scene entry guard for all campus interior rooms.
	for scene_path in ["res://scenes/programming_lab.tscn", "res://scenes/electronics_lab.tscn", "res://scenes/chemistry_lab.tscn", "res://scenes/physics_lab.tscn", "res://scenes/library.tscn"]:
		await reset_day()
		game.level.controls.clear_controls()
		game.free()
		game = load(scene_path).instantiate()
		root.add_child(game)
		current_scene = game
		sync_level()
		controls.touch_visible = use_touch
		await ticks(20)
		check(game.session.location == "campus" and player.position.z > 29, "Direct launch of %s redirects unadmitted student to campus gate" % scene_path)

func test_academics_flow(use_touch: bool) -> void:
	await arrive_admitted(use_touch, true, 120)

	# Day 1 (Monday): Programming class in Programming Lab.
	await approach(Vector3(18.0, .1, -1.8))
	await act(use_touch)
	await approach(Vector3(0, .1, -4.0))
	await act(use_touch)
	check(game.session.skills.get_xp("programming") == 15 and game.session.stats.grade_standing == 76 and game.session.energy == 95, "Monday Programming class grants +15 programming XP, +1 standing, -5 energy")
	await cancel(use_touch)
	await act(use_touch)
	check(game.session.skills.get_xp("programming") == 15 and campus.hud.dialogue.text.contains("already attended"), "Scheduled class cannot be attended twice on the same day")
	await cancel(use_touch)
	await approach(Vector3(0, .1, 6.0))
	await act(use_touch)

	# Non-scheduled class on Monday in Electronics Lab (North Building N305) gives clear feedback.
	await approach(Vector3(18.0, .1, 3.75))
	await act(use_touch)
	await approach(Vector3(0, .1, -4.0))
	await act(use_touch)
	check(game.session.skills.get_xp("electronics") == 0 and campus.hud.dialogue.text.contains("No class"), "Room without a scheduled class today explains why none is available")
	await cancel(use_touch)
	await approach(Vector3(0, .1, 6.0))
	await act(use_touch)

	# Day 1: Submit Academics Reflection early at Library drop-box.
	await approach(Vector3(-18.0, .1, -12.75))
	await act(use_touch)
	await approach(Vector3(2.0, .1, -1.5))
	await act(use_touch)
	check(game.session.academic_xp == 20 and game.session.stats.grade_standing == 80 and game.session.energy == 85, "Early assignment submission awards +20 XP, +4 standing, and costs 10 energy")
	await cancel(use_touch)
	await approach(Vector3(0, .1, 6.0))
	await act(use_touch)

	# Day 5: Academics Midterm in Classroom 101 — cancel, fail underprepared, then pass prepared.
	game.session.day = 5
	game.session.energy = 100
	game.session.academic_xp = 10
	game.session.stats.grade_standing = 75
	game.session.stats.stress = 0
	await approach(Vector3(7.0, .1, -9.5))
	await act(use_touch)
	check(game.session.location == "classroom", "Entered Classroom 101 for Academics Midterm")
	await approach(Vector3(-5.5, .1, -5.6))
	await act(use_touch)
	check(campus.confirmation_open and campus.hud.dialogue.text.contains("underprepared") and campus.hud.get_node("Presentation/DialogueHelp").text.contains("Take exam"), "Underprepared exam shows readiness warning and Take exam confirmation")
	await cancel(use_touch)
	check(game.session.energy == 100 and game.session.stats.stress == 0 and not campus.dialogue_open, "Cancelling exam confirmation makes no state changes")
	await act(use_touch)
	await act(use_touch)
	check(game.session.energy == 80 and game.session.stats.grade_standing == 69 and game.session.stats.stress == 12 and campus.hud.dialogue.text.contains("Failed"), "Confirming underprepared exam fails with standing drop, stress gain, and energy cost")
	await cancel(use_touch)

	game.session.academic_xp = 35
	await act(use_touch)
	check(campus.confirmation_open and campus.hud.dialogue.text.contains("meet the recommended"), "Prepared exam shows positive readiness confirmation")
	await act(use_touch)
	check(game.session.academic_xp == 65 and game.session.stats.grade_standing == 74 and game.session.energy == 60 and campus.hud.dialogue.text.contains("Passed"), "Confirming prepared exam passes with +30 XP, +5 standing, and -20 energy")
	await cancel(use_touch)
	await approach(Vector3(0, .1, 6.0))
	await act(use_touch)

	# Overdue assignment penalty triggers on sleep past Day 4 (Programming Practice Sheet due Day 4).
	await approach(Vector3(-22, .1, 37))
	await act(use_touch)
	game.session.day = 4
	game.session.stats.stress = 0
	game.session.stats.grade_standing = 75
	await approach(Vector3(-1.8, .1, -8.5))
	await act(use_touch)
	await act(use_touch)
	check(game.session.day == 5 and game.session.stats.grade_standing == 70 and campus.hud.dialogue.text.contains("Missed"), "Sleeping past an assignment due date applies overdue standing penalty and wake-up notice")
	await cancel(use_touch)

func test_quests_and_alex(use_touch: bool) -> void:
	await arrive_admitted(use_touch, true, 120)

	# First conversation with Alex grants +10 social XP and starts Lost Calculator.
	await approach(Vector3(6.5, .1, 6.6))
	await act(use_touch)
	check(game.session.skills.get_xp("social") == 10 and game.session.quests.is_active("lost_calculator") and campus.hud.dialogue.text.contains("Lost Calculator"), "First talk with Alex awards +10 social XP and starts Lost Calculator quest")
	await cancel(use_touch)

	# Enter Library: AlexCalculator is visible, pickup puts it in backpack and hides world node.
	await approach(Vector3(-18.0, .1, -12.75))
	await act(use_touch)
	var calc: Node3D = campus.world.get_node("AlexCalculator")
	check(calc.visible, "Alex's Calculator is visible in the Library once Lost Calculator is active")
	await approach(Vector3(-5.0, .1, 2.7))
	await act(use_touch)
	check(game.session.inventory.has("alex_calculator") and not calc.visible and game.session.quests.is_objective_done("lost_calculator", "pick_up_calculator"), "Picking up Alex's Calculator adds item, hides world prop, and updates quest")
	await cancel(use_touch)
	await approach(Vector3(0, .1, 6.0))
	await act(use_touch)

	# Return calculator to Alex -> completes quest (+5 social XP) and unlocks daily side hustle.
	await approach(Vector3(6.5, .1, 6.6))
	await act(use_touch)
	check(not game.session.inventory.has("alex_calculator") and game.session.quests.is_completed("lost_calculator") and game.session.skills.get_xp("social") == 15, "Returning calculator completes Lost Calculator (+5 social XP) and removes quest item")
	await cancel(use_touch)

	# Debug Code side hustle: +₱80, +10 programming XP, +5 finance XP, -10 energy.
	var money_before: int = game.session.money
	await act(use_touch)
	check(game.session.money == money_before + 80 and game.session.skills.get_xp("programming") == 10 and game.session.skills.get_xp("finance") == 5 and game.session.energy == 90, "Side hustle pays ₱80, grants programming and finance XP, and costs 10 energy")
	await cancel(use_touch)

	# Repeating side hustle on same day rejects cleanly.
	await act(use_touch)
	check(game.session.money == money_before + 80 and game.session.energy == 90 and campus.hud.dialogue.text.contains("tomorrow"), "Side hustle is limited to once per day")
	await cancel(use_touch)

	# Low energy on next day rejects side hustle without partial rewards.
	game.session.day = 2
	game.session.energy = 5
	await act(use_touch)
	check(game.session.money == money_before + 80 and game.session.energy == 5 and campus.hud.dialogue.text.contains("tired"), "Low energy rejects side hustle without awarding money or XP")
	await cancel(use_touch)

func test_student_planner(use_touch: bool) -> void:
	await arrive_admitted(use_touch, true, 140)
	check(campus.hud.hint.text.contains("PLAN planner" if use_touch else "P planner"), "HUD hint advertises the current input mode's Student Planner control")

	# Open planner and verify movement/camera isolation.
	await open_planner(use_touch)
	check(game.planner_panel.visible and controls.planner_active and player.movement_locked, "Planner opens through player control and locks movement")
	var start: Vector3 = player.position
	var yaw: float = player.camera_pivot.rotation.y
	if use_touch:
		touch(1, controls.stick_center() + Vector2(0, -65), true)
		drag(2, Vector2(900, 200), Vector2(150, 0))
		touch(3, controls.menu_center(), true)
		touch(4, controls.inventory_center(), true)
	else:
		key(KEY_W, true)
		key(KEY_I, true)
		var mouse := InputEventMouseButton.new()
		mouse.button_index = MOUSE_BUTTON_RIGHT
		mouse.pressed = true
		Input.parse_input_event(mouse)
		var motion := InputEventMouseMotion.new()
		motion.relative = Vector2(150, 0)
		Input.parse_input_event(motion)
	await ticks(15)
	check(player.position.distance_to(start) < .05 and is_equal_approx(player.camera_pivot.rotation.y, yaw), "Planner blocks movement and camera rotation")
	check(not paused and not game.inventory_panel.visible, "Pause and Backpack cannot stack on top of Student Planner")

	# Switch through all 4 tabs and verify live session content.
	check(game.planner_panel.body.text.contains("Monday") and game.planner_panel.body.text.contains("Programming Lab"), "Schedule tab renders today's weekday and weekly schedule")
	await select_planner_tab(1, use_touch)
	check(game.planner_panel.body.text.contains("Academics Reflection") and game.planner_panel.body.text.contains("Academics Midterm"), "Tasks tab renders assignments and exams")
	await select_planner_tab(2, use_touch)
	check(game.planner_panel.body.text.contains("First Day at Mapúa") and game.planner_panel.body.text.contains("Hello, World!"), "Quests tab renders active quests")
	await select_planner_tab(3, use_touch)
	check(game.planner_panel.body.text.contains("Good Standing") and game.planner_panel.body.text.contains("Commuting: 5 XP"), "Skills tab renders standing and live skill XP")

	await close_planner(use_touch)
	check(not game.planner_panel.visible and not controls.planner_active and not player.movement_locked, "Closing planner restores exploration")

	# Modal exclusivity: Planner cannot open while Dialogue or Backpack is open.
	await open_bag(use_touch)
	await open_planner(use_touch)
	check(game.inventory_panel.visible and not game.planner_panel.visible, "Planner cannot stack over the Backpack")
	await close_bag(use_touch)

	await approach(Vector3(6.5, .1, 6.6))
	await act(use_touch)
	await open_planner(use_touch)
	check(campus.dialogue_open and not game.planner_panel.visible, "Planner cannot stack over active dialogue")
	await cancel(use_touch)

	# Planner reconnects after entering an interior room and reflects live quest update.
	await approach(Vector3(18.0, .1, -1.8))
	await act(use_touch)
	await open_planner(use_touch)
	await select_planner_tab(2, use_touch)
	check(game.planner_panel.visible and game.planner_panel.body.text.contains("Lost Calculator"), "Planner reconnects after room travel and shows newly started quest")
	await close_planner(use_touch)
