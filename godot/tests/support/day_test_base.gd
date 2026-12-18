extends "res://tests/support/exploration_test_base.gd"
## Fresh game/session fixture. Interaction tests use real events at authored targets.

var game: Node3D

func reset_day(start_location: String = "home", add_student_id := false) -> void:
	Input.flush_buffered_events()
	if is_instance_valid(game):
		game.level.controls.clear_controls()
		game.free()
	game = load("res://scenes/day_game.tscn").instantiate()
	game.starting_location = start_location
	if add_student_id:
		game.session.inventory.add("student_id")
	root.add_child(game)
	current_scene = game
	sync_level()
	await ticks(20)

func sync_level() -> void:
	campus = game.level
	player = campus.player
	controls = campus.controls

func approach(at: Vector3) -> void:
	player.position = at
	player.velocity = Vector3.ZERO
	await ticks(20)

func act(use_touch: bool) -> void:
	if use_touch:
		touch(4, controls.interact_center(), true)
	else:
		key(KEY_E, true)
	await frames(3)
	sync_level()
	if use_touch:
		touch(4, controls.interact_center(), false)
	else:
		key(KEY_E, false)
	await ticks(15)

func cancel(use_touch: bool) -> void:
	if use_touch:
		touch(5, controls.cancel_center(), true)
	else:
		key(KEY_ESCAPE, true)
	await frames(3)
	if use_touch:
		touch(5, controls.cancel_center(), false)
	else:
		key(KEY_ESCAPE, false)
	await ticks(15)

func enter_campus(use_touch: bool) -> void:
	await approach(Vector3(24.5, .1, 24))
	await act(use_touch)

func return_bus_home(use_touch: bool) -> void:
	await approach(Vector3(-22, .1, 33))
	await act(use_touch)
	await approach(Vector3(-24, .1, 24))
	await act(use_touch)

func complete_day(use_touch: bool) -> void:
	await reset_day()
	check(game.session.day == 1 and game.session.location == "home", "New game starts at home on day one")
	await approach(Vector3(-3.8, .1, 1.2))
	await act(use_touch)
	check(game.session.money == 250 and campus.dialogue_open, "Talking to Mom grants the daily allowance")
	await act(use_touch)
	await act(use_touch)
	check(game.session.money == 250, "Repeated Mom interaction cannot duplicate daily allowance")
	await act(use_touch)
	await approach(Vector3(4.5, .1, 1.1))
	await act(use_touch)
	check(game.session.inventory.items() == ["notebook"], "Desk pickup adds notebook to the backpack")
	check(campus.hud.get_node("Presentation/DayStatus").text.contains("Notebook"), "Backpack pickup is visible in the HUD")
	await act(use_touch)
	await act(use_touch)
	check(game.session.inventory.size() == 1, "Repeated pickup does not duplicate the notebook")
	await act(use_touch)
	await approach(Vector3(-7.1, .1, -7.5))
	await act(use_touch)
	check(game.session.inventory.has("student_id"), "Student collects the bedroom ID before leaving home")
	await cancel(use_touch)
	await approach(Vector3(.8, .1, 10.5))
	await act(use_touch)
	check(game.session.location == "intramuros" and game.session.money == 230, "Bus arrives in Intramuros and charges one fare")
	await enter_campus(use_touch)
	check(game.session.location == "campus" and game.session.money == 230, "Walking from Intramuros reaches campus without another fare")
	check(game.session.inventory.items() == ["notebook", "student_id"] and not player.movement_locked, "Travel preserves inventory and releases movement")
	if use_touch:
		check(controls.touch_visible, "Touch controls stay visible after travel")
	await approach(Vector3(-6, .1, -10.1))
	await act(use_touch)
	check(game.session.energy == 90 and game.session.academic_xp == 10, "Study costs ten energy and grants ten academic XP")
	check(campus.hud.get_node("Presentation/Objective").text.contains("bus stop"), "Studying updates the next-step guidance")
	await act(use_touch)
	await return_bus_home(use_touch)
	check(game.session.location == "home" and game.session.money == 210, "Return bus charges a fare and restores the home scene")
	check(game.session.energy == 90 and game.session.academic_xp == 10, "Study progress survives the return journey")
	await approach(Vector3(-1.8, .1, -8.5))
	await act(use_touch)
	check(campus.confirmation_open and game.session.day == 1, "Bed asks before advancing the day")
	await cancel(use_touch)
	check(not campus.dialogue_open and game.session.day == 1 and not player.movement_locked, "Cancel sleep returns to movement without changing the day")
	await act(use_touch)
	await act(use_touch)
	check(game.session.day == 2 and game.session.energy == 100, "Confirm sleep advances one day and restores energy")
	check(game.session.money == 210 and game.session.academic_xp == 10 and game.session.inventory.items() == ["notebook", "student_id"], "Sleep preserves money, XP, and inventory")
	check(game.session.health_xp == 10 and game.session.commuting_xp == 10, "Sleep and both bus journeys grant their Pygame skill rewards")
	await act(use_touch)
	check(game.session.day == 2, "Dismissing the wake-up message does not sleep again")
	await approach(Vector3(-3.8, .1, 1.2))
	await act(use_touch)
	check(game.session.money == 460, "Mom offers a fresh allowance on day two")
	await reset_day()
	check(game.session.money == 0 and game.session.day == 1 and game.session.inventory.is_empty(), "A separate game starts with fresh in-memory progress")

func rejected_actions(use_touch: bool) -> void:
	await reset_day()
	await approach(Vector3(.8, .1, 10.5))
	await act(use_touch)
	check(game.session.money == 0 and game.session.location == "home" and campus.hud.dialogue.text.contains("₱20"), "Insufficient fare leaves the player at home with clear feedback")
	await act(use_touch)
	game.session.money = 40
	game.session.collect_student_id()
	await act(use_touch)
	await enter_campus(use_touch)
	await approach(Vector3(-6, .1, -10.1))
	await act(use_touch)
	check(game.session.energy == 100 and game.session.academic_xp == 0 and campus.hud.dialogue.text.contains("notebook"), "Study without a notebook cannot award XP or spend energy")
	await act(use_touch)
	game.session.collect_notebook()
	game.session.energy = 5
	await act(use_touch)
	check(game.session.energy == 5 and game.session.academic_xp == 0 and campus.hud.dialogue.text.contains("tired"), "Insufficient energy rejects study without partial rewards")
	await cancel(use_touch)
	await return_bus_home(use_touch)
	check(game.session.location == "home" and game.session.money == 0, "An exact return fare still gets the player home")

	await reset_day()
	game.session.money = 20
	await approach(Vector3(.8, .1, 10.5))
	await act(use_touch)
	await approach(Vector3(-24, .1, 24))
	await act(use_touch)
	check(game.session.location == "intramuros" and game.session.money == 0 and campus.hud.dialogue.text.contains("Walk home"), "An unaffordable return bus explains the free walking route")
	await cancel(use_touch)
	await approach(Vector3(-19, .1, 35))
	await act(use_touch)
	check(game.session.location == "home" and game.session.money == 0 and game.session.commuting_xp == 5, "Walking gets a broke student home without charging or awarding bus XP")
