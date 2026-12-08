extends "res://tests/support/day_test_base.gd"

func open_bag(use_touch: bool) -> void:
	if use_touch:
		touch(7, controls.inventory_center(), true)
	else:
		key(KEY_I, true)
	await frames(3)
	if use_touch:
		touch(7, controls.inventory_center(), false)
	else:
		key(KEY_I, false)
	await frames(2)

func select_slot(index: int, use_touch: bool) -> void:
	if use_touch:
		await tap_panel(game.inventory_panel.slots.get_child(index))
	else:
		key(KEY_1 + index, true)
		await frames(2)
		key(KEY_1 + index, false)

func tap_panel(control: Control) -> void:
	var point := control.get_global_rect().get_center()
	touch(8, point, true)
	await frames(2)
	touch(8, point, false)
	await frames(2)

func use_slot(use_touch: bool) -> void:
	if use_touch:
		await tap_panel(game.inventory_panel.use_button)
	else:
		key(KEY_E, true)
		await frames(2)
		key(KEY_E, false)

func close_bag(use_touch: bool) -> void:
	if use_touch:
		await tap_panel(game.inventory_panel.close_button)
	else:
		await cancel(false)
	await ticks(15)

func bedroom_pickup_and_inspection(use_touch: bool) -> void:
	await reset_day()
	await approach(Vector3(-7.1, .1, -7.5))
	await act(use_touch)
	check(game.session.inventory.has("student_id") and not campus.world.get_node("StudentID").visible, "Bedroom ID pickup adds the card and removes it from the room")
	await cancel(use_touch)
	await act(use_touch)
	check(game.session.inventory.size() == 1 and not campus.dialogue_open, "Collected ID cannot be picked up twice")
	await open_bag(use_touch)
	check(game.inventory_panel.visible and player.movement_locked, "Backpack opens through the player control and suspends movement")
	await select_slot(0, use_touch)
	await use_slot(use_touch)
	check(game.inventory_panel.feedback.text.contains("Student ID") and game.session.inventory.has("student_id"), "Inspect shows Student ID feedback without consuming the card")
	await select_slot(4, use_touch)
	await use_slot(use_touch)
	check(game.inventory_panel.use_button.disabled and game.inventory_panel.feedback.text.is_empty(), "Empty slots disable item use")
	await close_bag(use_touch)
	check(not game.inventory_panel.visible and not player.movement_locked, "Closing the backpack restores exploration")

func modal_input_isolation(use_touch: bool) -> void:
	await reset_day()
	await open_bag(use_touch)
	var start: Vector3 = player.position
	var yaw: float = player.camera_pivot.rotation.y
	if use_touch:
		touch(1, controls.stick_center() + Vector2(0, -65), true)
		touch(2, controls.jump_center(), true)
		drag(1, Vector2(900, 200), Vector2(150, 0))
	else:
		key(KEY_W, true)
		key(KEY_SPACE, true)
		var mouse := InputEventMouseButton.new()
		mouse.button_index = MOUSE_BUTTON_RIGHT
		mouse.pressed = true
		Input.parse_input_event(mouse)
		var motion := InputEventMouseMotion.new()
		motion.relative = Vector2(150, 0)
		Input.parse_input_event(motion)
	await ticks(20)
	check(player.position.distance_to(start) < .05 and is_equal_approx(player.camera_pivot.rotation.y, yaw), "Inventory input cannot move, jump or rotate the world camera")
	await close_bag(use_touch)
	await ticks(20)
	check(player.position.distance_to(start) < .05, "Closing clears held inputs without a queued jump or movement")
	if use_touch:
		touch(1, controls.stick_center() + Vector2(0, -65), true)
	else:
		key(KEY_W, true)
	await ticks(25)
	check(player.position.z < start.z - 1, "Fresh movement works after closing inventory")

func notebook_action_and_retention(use_touch: bool) -> void:
	await reset_day()
	game.session.collect_notebook()
	game.session.collect_student_id()
	await open_bag(use_touch)
	await select_slot(0, use_touch)
	await use_slot(use_touch)
	check(game.session.academic_xp == 0 and game.inventory_panel.feedback.text.contains("campus"), "Notebook use at home explains its location requirement")
	await close_bag(use_touch)
	game.session.money = 40
	await approach(Vector3(.8, .1, 10.5))
	await act(use_touch)
	await enter_campus(use_touch)
	await open_bag(use_touch)
	await select_slot(0, use_touch)
	await use_slot(use_touch)
	check(game.session.academic_xp == 10 and game.session.energy == 90, "Notebook Study action applies real session effects on campus")
	check(game.session.inventory.size() == 2, "Using the notebook preserves both carried items")
	await close_bag(use_touch)
	await return_bus_home(use_touch)
	check(game.session.inventory.has("student_id") and not campus.world.get_node("StudentID").visible, "Returning home preserves the ID and keeps its world pickup gone")
	await approach(Vector3(-1.8, .1, -8.5))
	await act(use_touch)
	await act(use_touch)
	check(game.session.day == 2 and game.session.inventory.size() == 2, "Inventory survives confirmed sleep")
	await reset_day()
	check(game.session.inventory.is_empty() and campus.world.get_node("StudentID").visible, "A fresh game resets inventory and restores the bedroom pickup")

func full_bag_keeps_pickup(use_touch: bool) -> void:
	await reset_day()
	for item in ["notebook", "wallet", "laptop", "calculator", "charger"]:
		game.session.inventory.add(item)
	await approach(Vector3(-7.1, .1, -7.5))
	await act(use_touch)
	check(not game.session.inventory.has("student_id") and campus.world.get_node("StudentID").visible and campus.hud.dialogue.text.contains("full"), "Full backpack rejects pickup with feedback and leaves the card in the room")
	await cancel(use_touch)
	game.session.inventory.remove("charger")
	await act(use_touch)
	check(game.session.inventory.has("student_id") and game.session.inventory.size() == 5, "Pickup succeeds when a slot becomes available")

func dialogue_keeps_its_input(use_touch: bool) -> void:
	await reset_day()
	await approach(Vector3(-1.8, .1, -8.5))
	await act(use_touch)
	await open_bag(use_touch)
	check(campus.confirmation_open and not game.inventory_panel.visible and game.session.day == 1, "Opening the backpack cannot interrupt or confirm sleep")
	await cancel(use_touch)
	await open_bag(use_touch)
	check(game.inventory_panel.visible and not campus.dialogue_open, "Backpack opens after cancelling the dialogue")
