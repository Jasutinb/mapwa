extends "res://tests/support/day_test_base.gd"
## Shared public-behavior checks for reusable world actions.

func test_bench_sit_and_stand(use_touch: bool) -> void:
	root.size = Vector2i(1280, 720)
	await reset_scenario(Vector3(11, 0.1, 8))
	var original_position := player.global_position
	var camera_pivot: Node3D = player.get_node("CameraPivot")
	var original_orbit := camera_pivot.rotation.y
	if use_touch:
		touch(4, controls.interact_center(), true)
		await frames(3)
		touch(4, controls.interact_center(), false)
	else:
		key(KEY_E, true)
		await frames(3)
		key(KEY_E, false)
	await frames(1)
	var seated_model: Node3D = player.get_node("Model")
	check(player.get("sitting") == true and campus.dialogue_open, "Interacting at the courtyard bench visibly seats the student")
	check(seated_model.global_position.distance_to(original_position) > 0.5, "Sitting moves the model to the bench without moving the player body")
	var left_leg: Node3D = seated_model.get_node("LeftLeg")
	check(left_leg.rotation.x > 0.5, "Sitting bends the student's legs")
	if use_touch:
		touch(5, Vector2(850, 250), true)
		drag(5, Vector2(910, 270), Vector2(60, 20))
		await frames(2)
		touch(5, Vector2(910, 270), false)
	else:
		var right_button := InputEventMouseButton.new()
		right_button.button_index = MOUSE_BUTTON_RIGHT
		right_button.pressed = true
		Input.parse_input_event(right_button)
		var motion := InputEventMouseMotion.new()
		motion.relative = Vector2(60, 0)
		Input.parse_input_event(motion)
		await frames(2)
		right_button.pressed = false
		Input.parse_input_event(right_button)
	check(not is_equal_approx(camera_pivot.rotation.y, original_orbit), "Camera orbit remains active while seated dialogue is open")
	if use_touch:
		touch(4, controls.cancel_center(), true)
		await frames(3)
		touch(4, controls.cancel_center(), false)
	else:
		key(KEY_ESCAPE, true)
		await frames(3)
		key(KEY_ESCAPE, false)
	await ticks(2)
	check(player.get("sitting") != true and not campus.dialogue_open, "Canceling bench dialogue stands the student and closes the message")
	check(player.global_position.distance_to(original_position) < 0.01, "Standing restores the student to the pre-sit body position")

func test_lounge_airplane(use_touch: bool) -> void:
	root.size = Vector2i(1280, 720)
	await reset_scenario(Vector3(0, 0.1, -12))
	var airplane: Node3D = campus.world.find_child("FlightModel", true, false)
	check(airplane != null, "The lounge table has a visible paper airplane")
	if airplane == null:
		return
	var rest_position := airplane.global_position
	if use_touch:
		touch(4, controls.interact_center(), true)
		await frames(3)
		touch(4, controls.interact_center(), false)
	else:
		key(KEY_E, true)
		await frames(3)
		key(KEY_E, false)
	await ticks(24)
	check(airplane.global_position.distance_to(rest_position) > 1.0, "Interacting launches the airplane into its arcing lounge flight")
	if use_touch:
		touch(4, controls.cancel_center(), true)
		await frames(3)
		touch(4, controls.cancel_center(), false)
	else:
		key(KEY_ESCAPE, true)
		await frames(3)
		key(KEY_ESCAPE, false)
	await ticks(160)
	check(airplane.global_position.distance_to(rest_position) < 0.01, "The airplane returns to its authored rest pose for relaunch")

func test_classroom_lesson_glider(use_touch: bool) -> void:
	await reset_day("classroom", true)
	controls.touch_visible = use_touch
	var glider: Node3D = campus.world.get_node("LessonGlider")
	var rest_position := glider.global_position
	game.session.energy = 4
	await approach(Vector3(-1.2, 0.1, -5.4))
	await act(use_touch)
	check(game.session.last_class_day != game.session.day and glider.global_position.distance_to(rest_position) < 0.01, "Low-energy rejection neither completes the lesson nor launches the classroom glider")
	await cancel(use_touch)
	game.session.energy = 100
	await approach(Vector3(-1.2, 0.1, -5.4))
	await act(use_touch)
	check(game.session.last_class_day == game.session.day and campus.dialogue_open, "A successful lesson changes session progress while its result message is open")
	check(player.get("active_pose") == "lesson" and glider.global_position.distance_to(rest_position) > 0.1, "The successful lesson shows an attentive pose and launches the classroom glider")
	var professor_model: Node3D = campus.world.get_node("Professor/Model")
	var professor_to_player := player.global_position - professor_model.global_position
	var professor_yaw := atan2(professor_to_player.x, professor_to_player.z)
	check(professor_model.get("gesture_kind") == "teach", "The professor answers the successful lesson with a teaching gesture")
	check(absf(wrapf(professor_model.rotation.y - professor_yaw, -PI, PI)) < 0.3, "The professor turns to face the student")
	await ticks(160)
	check(glider.global_position.distance_to(rest_position) < 0.01, "The classroom glider returns to its professor-desk launch point")
	await cancel(use_touch)
	await approach(Vector3(-1.2, 0.1, -5.4))
	await act(use_touch)
	check(glider.global_position.distance_to(rest_position) < 0.01, "Repeating the completed daily lesson does not relaunch the glider")

func test_activity_poses(use_touch: bool) -> void:
	await _assert_activity_pose(use_touch, "campus", Vector3(-6, 0.1, -10.1), "study", "study")
	await _assert_activity_pose(use_touch, "programming_lab", Vector3(-2.2, 0.1, -1.5), "lab_programming", "practice")
	await _assert_activity_pose(use_touch, "electronics_lab", Vector3(-2.2, 0.1, -1.5), "lab_electronics", "practice")
	await _assert_activity_pose(use_touch, "cafeteria", Vector3(0, 0.1, -5.5), "buy_meal", "meal")

func _assert_activity_pose(use_touch: bool, location: String, approach_position: Vector3, action_id: String, expected_pose: String) -> void:
	await reset_day(location, true)
	controls.touch_visible = use_touch
	if action_id == "study":
		game.session.inventory.add("notebook")
	elif action_id == "buy_meal":
		game.session.energy = 60
		game.session.money = 100
	await approach(approach_position)
	await act(use_touch)
	check(player.get("active_pose") == expected_pose and campus.dialogue_open, "%s action visibly enters its activity pose while the result is open (pose=%s, energy=%d, money=%d, message=%s)" % [action_id, player.get("active_pose"), game.session.energy, game.session.money, campus.hud.dialogue.text])
	var notebook: Node3D = player.get_node("Model/Notebook")
	var meal_bowl: Node3D = player.get_node("Model/MealBowl")
	check(notebook.visible == (expected_pose in ["study", "practice", "lesson"]), "%s displays the notebook prop only for study-like poses" % action_id)
	check(meal_bowl.visible == (expected_pose == "meal"), "%s displays the meal prop only for the meal pose" % action_id)
	await cancel(use_touch)
	check(player.get("active_pose") == "" and not notebook.visible and not meal_bowl.visible, "%s clears its pose and props immediately on dismissal" % action_id)