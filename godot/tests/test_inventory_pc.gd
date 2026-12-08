extends "res://tests/support/inventory_test_base.gd"

func run() -> void:
	root.size = Vector2i(1280, 720)
	await test_bedroom_pickup_and_inspection()
	await test_modal_input_isolation()
	await test_notebook_action_and_retention()
	await test_full_bag_keeps_pickup()
	await test_mouse_and_keyboard_alternatives()
	await test_dialogue_keeps_its_input()
	finish()

func test_bedroom_pickup_and_inspection() -> void:
	await bedroom_pickup_and_inspection(false)

func test_modal_input_isolation() -> void:
	await modal_input_isolation(false)

func test_notebook_action_and_retention() -> void:
	await notebook_action_and_retention(false)

func test_full_bag_keeps_pickup() -> void:
	await full_bag_keeps_pickup(false)

func click_button(button: Control) -> void:
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.position = button.get_global_rect().get_center()
	event.pressed = true
	Input.parse_input_event(event)
	await frames(2)
	event = event.duplicate()
	event.pressed = false
	Input.parse_input_event(event)
	await frames(2)

func test_mouse_and_keyboard_alternatives() -> void:
	await reset_day()
	game.session.collect_student_id()
	game.session.collect_notebook()
	await open_bag(false)
	key(KEY_RIGHT, true)
	await frames(2)
	key(KEY_RIGHT, false)
	check(game.inventory_panel.selected_slot == 1 and game.inventory_panel.use_button.text == "Study", "Arrow selection shows the notebook action")
	key(KEY_LEFT, true)
	await frames(2)
	key(KEY_LEFT, false)
	key(KEY_ENTER, true)
	await frames(2)
	key(KEY_ENTER, false)
	check(game.inventory_panel.feedback.text.contains("Student ID"), "Enter inspects the selected ID")
	await click_button(game.inventory_panel.slots.get_child(1))
	await click_button(game.inventory_panel.use_button)
	check(game.inventory_panel.selected_slot == 1 and game.inventory_panel.feedback.text.contains("campus"), "Mouse buttons select and use an item")
	await click_button(game.inventory_panel.close_button)
	check(not game.inventory_panel.visible and not player.movement_locked, "Mouse Close restores movement")
	await open_bag(false)
	await open_bag(false)
	check(not game.inventory_panel.visible, "I toggles the backpack closed")

func test_dialogue_keeps_its_input() -> void:
	await dialogue_keeps_its_input(false)
