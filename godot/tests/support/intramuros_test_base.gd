extends "res://tests/support/admission_test_base.gd"
## Fresh district scenarios; input helpers are shared with the day/admission suites.

func arrive_in_town(use_touch: bool) -> void:
	await reset_day()
	game.session.money = 40
	game.session.collect_notebook()
	await approach(Vector3(.8, .1, 10.5))
	await act(use_touch)

func reset_town_visit() -> void:
	Input.flush_buffered_events()
	if is_instance_valid(game):
		game.level.controls.clear_controls()
		game.free()
	game = load("res://scenes/intramuros.tscn").instantiate()
	root.add_child(game)
	current_scene = game
	sync_level()
	await ticks(20)

func bus_arrival_and_campus_route(use_touch: bool) -> void:
	await arrive_in_town(use_touch)
	check(game.session.location == "intramuros" and game.session.money == 20 and game.session.commuting_xp == 5, "Bus arrives in Intramuros for one fare and one commuting reward")
	check(campus.hud.observation.text.contains("Intramuros") and player.position.distance_to(Vector3(-24, 0, 24)) < .1, "Town arrival settles at its own bus stop with a location label: %s" % player.position)
	check(game.session.inventory.has("notebook") and not game.session.can_enter_campus(), "Town exploration needs no ID and preserves carried items")
	await walk(Vector2(1, 0), 700, use_touch)
	check(campus.nearby != null and campus.nearby.action_id == "walk_campus", "Walking across the district reaches the campus approach: %s" % player.position)
	await act(use_touch)
	check(game.session.location == "campus" and game.session.money == 20 and game.session.commuting_xp == 5, "Campus walk changes location without another fare or XP reward")
	check(player.position.z > 28.4 and not game.session.can_enter_campus(), "District route arrives outside the campus gate without inventing credentials")
	await walk(Vector2(0, -1), 100, use_touch)
	check(player.position.z > 28.4, "Walking from the district cannot bypass campus admission")

func campus_return_and_bus_home(use_touch: bool) -> void:
	await arrive_in_town(use_touch)
	await enter_campus(use_touch)
	await approach(Vector3(-7, .1, 38))
	await act(use_touch)
	await cancel(use_touch)
	await approach(Vector3(-22, .1, 33))
	await act(use_touch)
	check(game.session.location == "intramuros" and player.position.x > 23, "Campus return arrives at the town's campus-side approach")
	check(game.session.temporary_pass_day == 1 and game.session.money == 20 and game.session.inventory.has("notebook"), "Walking back preserves pass, inventory, and money")
	await ticks(20)
	check(game.session.location == "intramuros" and not player.movement_locked, "Released interaction input does not bounce immediately back to campus")
	await walk(Vector2(-1, 0), 685, use_touch)
	check(campus.nearby != null and campus.nearby.action_id == "bus", "Walking back through town reaches the home bus: %s" % player.position)
	await act(use_touch)
	check(game.session.location == "home" and game.session.money == 0 and game.session.commuting_xp == 10, "Exact return fare gets home with two total bus rewards")

func broke_return_and_notebook(use_touch: bool) -> void:
	await reset_town_visit()
	game.session.collect_notebook()
	await open_bag(use_touch)
	await use_slot(use_touch)
	check(game.session.energy == 100 and game.session.academic_xp == 0 and game.inventory_panel.feedback.text.contains("campus"), "Notebook use in Intramuros cannot study or spend energy")
	await close_bag(use_touch)
	await act(use_touch)
	check(game.session.location == "intramuros" and campus.hud.dialogue.text.contains("Walk home"), "Insufficient town bus fare offers the free return")
	await cancel(use_touch)
	await walk(Vector2(1, 0), 72, use_touch)
	await walk(Vector2(0, 1), 156, use_touch)
	check(campus.nearby != null and campus.nearby.action_id == "walk_home", "Broke visitor can physically reach the free return marker")
	await act(use_touch)
	check(game.session.location == "home" and game.session.money == 0 and game.session.commuting_xp == 0, "Free town return costs no money and awards no commuting XP")

func cathedral_and_optional_dialogue(use_touch: bool) -> void:
	await reset_town_visit()
	await approach(Vector3(0, .1, 24))
	await walk(Vector2(0, -1), 220, use_touch)
	await walk(Vector2(1, 0), 72, use_touch)
	await walk(Vector2(0, -1), 165, use_touch)
	await walk(Vector2(-1, 0), 72, use_touch)
	check(campus.nearby != null and campus.nearby.display_name.contains("cathedral"), "Plaza route around the fountain reaches the cathedral forecourt: %s" % player.position)
	await act(use_touch)
	check(campus.dialogue_open and player.movement_locked and campus.hud.dialogue.text.contains("cathedral"), "Optional landmark dialogue works and locks movement")
	await cancel(use_touch)
	check(not player.movement_locked and game.session.inventory.is_empty() and game.session.academic_xp == 0, "Closing landmark dialogue restores movement without quest or reward effects")

func wall_walk_and_collision(use_touch: bool) -> void:
	await reset_town_visit()
	await walk(Vector2(-1, 0), 171, use_touch)
	await walk(Vector2(0, -1), 510, use_touch)
	check(player.position.y > 3 and player.position.z < -10, "Wall overlook is reachable by walking up the ramp without jumping: %s" % player.position)
	check(campus.hud.observation.text.contains("Wall overlook"), "Elevated route shows its own observation")
	await walk(Vector2(0, 1), 180, use_touch)
	await act(use_touch)
	check(campus.dialogue_open and campus.hud.dialogue.text.contains("old wall"), "Wall discovery is available without completing a conversation or owning ID")
	await cancel(use_touch)
	await walk(Vector2(0, 1), 315, use_touch)
	check(player.position.y < .2 and player.position.z > 17, "Wall ramp also returns safely to street level")
	await approach(Vector3(0, .1, -8))
	await walk(Vector2(0, -1), 95, use_touch)
	check(player.position.z > -11.1, "Cathedral shell blocks walking through the landmark")
	await approach(Vector3(38, .1, 24))
	await walk(Vector2(1, 0), 60, use_touch)
	check(player.position.x < 40, "Town boundary blocks walking out of the district")

func fall_recovery_and_inventory(use_touch: bool) -> void:
	await reset_town_visit()
	player.position.y = -10
	await ticks(20)
	check(player.position.distance_to(Vector3(-24, 0, 24)) < .5, "Falling out of town returns to the authored bus spawn")
	await open_bag(use_touch)
	var at: Vector3 = player.position
	await walk(Vector2(1, 0), 25, use_touch)
	check(game.inventory_panel.visible and player.position.distance_to(at) < .1, "Town backpack is available and blocks movement on both input paths")
	await close_bag(use_touch)
	await walk(Vector2(1, 0), 25, use_touch)
	check(player.position.x > at.x + 1, "Town exploration resumes after the backpack closes")
