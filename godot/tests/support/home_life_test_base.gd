extends "res://tests/support/day_test_base.gd"
## Shared public-behavior checks for home and NPC life.

func test_mom_wanders_and_pauses(use_touch: bool) -> void:
	root.size = Vector2i(1280, 720)
	await reset_day("home")
	controls.touch_visible = use_touch
	var mom: Node3D = campus.world.get_node("Mom")
	var start := mom.global_position
	await ticks(240)
	check(mom.global_position.distance_to(start) > 0.25, "Mom walks between her living-room waypoints")
	check(mom.position.x >= -4.6 and mom.position.x <= -1.8 and mom.position.z >= -1.2 and mom.position.z <= 2.2, "Mom stays inside her reachable living-room patrol bounds")
	await approach(Vector3(-3.8, 0.1, 1.2))
	await ticks(3)
	var paused_position := mom.global_position
	await ticks(60)
	check(mom.global_position.distance_to(paused_position) < 0.03, "Mom pauses her patrol while the player is nearby")
	var model: Node3D = mom.get_node("Model")
	var direction := player.global_position - model.global_position
	var expected_yaw := atan2(direction.x, direction.z)
	check(absf(wrapf(model.rotation.y - expected_yaw, -PI, PI)) < 0.08, "Mom turns to face the nearby player")
	game.session.energy = 18
	game.session.stats.stress = 75
	game.session.stats.grade_standing = 45
	game.session.last_study_day = game.session.day
	game.session.inventory.add("student_id")
	game.session.inventory.add("notebook")
	await act(use_touch)
	check(model.get("gesture_kind") == "wave", "Mom greets the player with a short wave")
	var sendoff: String = campus.hud.dialogue.text
	check(game.session.money == 250, "Talking to Mom grants the daily allowance once")
	check(sendoff.contains("Monday") and sendoff.contains("studied"), "Mom's first-day send-off reflects the weekday and study progress")
	check(sendoff.contains("energy") and sendoff.contains("stress") and sendoff.contains("standing"), "Mom reacts to energy, stress, and academic standing")
	check(sendoff.contains("Student ID") and sendoff.contains("notebook"), "Mom acknowledges the ID and notebook in the student's backpack")
	await cancel(use_touch)
	await act(use_touch)
	check(game.session.money == 250 and campus.hud.dialogue.text.contains("already"), "A repeated conversation cannot duplicate allowance")

func test_home_exterior(use_touch: bool) -> void:
	root.size = Vector2i(1280, 720)
	await reset_day("home")
	controls.touch_visible = use_touch
	var world: Node3D = campus.world
	check(String(world.call("observation_at", Vector3(-5, 0.1, -8))).contains("Bedroom"), "Home observation identifies the bedroom")
	check(String(world.call("observation_at", Vector3(-3.8, 0.1, 1.2))).contains("Living Room"), "Home observation identifies the living room")
	check(String(world.call("observation_at", Vector3(0, 0.1, 9))).contains("Front Yard"), "Home observation identifies the front yard")
	check(String(world.call("observation_at", Vector3(0.8, 0.1, 12))).contains("Bus Stop"), "Home observation identifies the bus stop")
	check(world.get_node_or_null("BusShelterRoof") != null and world.get_node_or_null("PorchRoof") != null, "The home has a covered shelter and porch")
	check(world.get_node_or_null("YardFenceFrontLeft") != null and world.get_node_or_null("YardFenceFrontRight") != null, "The yard fence keeps a wide central entry gate")
	await approach(Vector3(4.1, 0.1, 9.5))
	await act(use_touch)
	check(player.get("sitting") == true and campus.dialogue_open, "The porch bench interaction seats the student")
	await cancel(use_touch)
	check(player.get("sitting") != true and not campus.dialogue_open, "The porch bench stands the student when dismissed")
	await approach(Vector3(0, 0.1, 4))
	await _walk_in_direction(use_touch, Vector2(0, 1), 150)
	check(player.global_position.z > 10.0 and player.global_position.x > -1.0 and player.global_position.x < 1.0, "The central home aisle reaches the bus stop without obstruction")
	check(String(world.call("observation_at", player.global_position)).contains("Bus Stop"), "Walking to the stop updates the home zone observation")
	await approach(Vector3(17.8, 0.1, 10))
	await _walk_in_direction(use_touch, Vector2(1, 0), 90)
	check(player.global_position.x < 19.0, "The outer yard boundary keeps the student inside the playable area")

func test_bedroom_camera_comfort() -> void:
	await reset_day("home")
	var world: Node3D = campus.world
	var player_camera: Node3D = player.get_node("CameraPivot")
	var spring: SpringArm3D = player.get_node("CameraPivot/SpringArm") as SpringArm3D
	var authored_distance := float(player.get("authored_spring_length"))
	await approach(Vector3(-5, 0.1, -8))
	var bedroom_distance := float(world.call("preferred_camera_distance_at", player.global_position))
	await ticks(100)
	check(bedroom_distance > 0.0 and bedroom_distance < authored_distance, "Bedroom framing prefers a tighter camera distance (preferred=%.2f, authored=%.2f, current=%.2f)" % [bedroom_distance, authored_distance, spring.spring_length])
	check(spring.spring_length < authored_distance and spring.spring_length >= bedroom_distance - 0.08, "The camera eases to the bedroom comfort distance (preferred=%.2f, authored=%.2f, current=%.2f)" % [bedroom_distance, authored_distance, spring.spring_length])
	var normal_pivot_x := player_camera.position.x
	player.position = Vector3(-8, 0.1, -8)
	player.velocity = Vector3.ZERO
	player_camera.rotation.y = -PI / 2.0
	await ticks(15)
	var compressed_distance := spring.spring_length
	check(spring.get_hit_length() < compressed_distance and player_camera.position.x > normal_pivot_x, "A bedroom wall pulls the spring arm in and shifts the shoulder view")
	player.position = Vector3(-5, 0.1, -8)
	player_camera.rotation.y = 0.0
	player.velocity = Vector3.ZERO
	await ticks(100)
	check(spring.spring_length > compressed_distance + 0.4, "The camera eases back out after the bedroom wall clears")

func test_intramuros_bench_and_corridor(use_touch: bool) -> void:
	root.size = Vector2i(1280, 720)
	await reset_day("intramuros", true)
	controls.touch_visible = use_touch
	check(campus.world.get_node_or_null("VintageLampLantern0") != null, "Intramuros has heritage street lamps")
	check(campus.world.get_node_or_null("Heritage-1_0/VentanillaSill2_-3") != null, "Heritage windows have detailed ventanilla sills")
	check(campus.world.get_node_or_null("Heritage-1_0/JulietBalconyRail-3") != null, "Heritage upper windows have Juliet balcony rails")
	check(campus.world.get_node_or_null("Cathedral/CathedralButtress-1_0") != null, "The cathedral has exterior buttresses")
	check(campus.world.get_node_or_null("BusModel/Windshield") != null, "The parked bus has a visible windshield")
	await approach(Vector3(-5, 0.1, 24))
	await _walk_in_direction(use_touch, Vector2(1, 0), 90)
	check(player.global_position.x > 0.0 and absf(player.global_position.z - 24.0) < 0.4, "The Intramuros bus-to-campus street stays clear at z = 24")
	await approach(Vector3(9, 0.1, 14.0))
	var original_position := player.global_position
	await act(use_touch)
	var model: Node3D = player.get_node("Model")
	check(player.get("sitting") == true and model.global_position.distance_to(original_position) > 0.5, "The Intramuros plaza bench seats the student visibly")
	await cancel(use_touch)
	check(player.get("sitting") != true and player.global_position.distance_to(original_position) < 0.01, "The Intramuros bench restores the original body position")

func _walk_in_direction(use_touch: bool, direction: Vector2, tick_count: int) -> void:
	if use_touch:
		var center: Vector2 = controls.call("stick_center")
		var point: Vector2 = center + direction.normalized() * 58.0
		touch(6, point, true)
		await ticks(tick_count)
		touch(6, point, false)
	else:
		var code := KEY_D if direction.x > 0.0 else KEY_A if direction.x < 0.0 else KEY_S if direction.y > 0.0 else KEY_W
		key(code, true)
		await ticks(tick_count)
		key(code, false)