extends "res://tests/support/pause_test_base.gd"

func run() -> void:
	root.size = Vector2i(1280, 720)
	await test_frozen_world_and_resume()
	await test_controls_page()
	await test_modal_precedence()
	await test_travel_reconnection()
	await test_fresh_game()
	await test_mouse_buttons()
	finish()

func test_frozen_world_and_resume() -> void:
	await frozen_world_and_clean_resume(false)

func test_controls_page() -> void:
	await controls_page_and_buttons(false)

func test_modal_precedence() -> void:
	await existing_modals_keep_precedence(false)

func test_travel_reconnection() -> void:
	await pause_reconnects_after_travel(false)

func test_fresh_game() -> void:
	await fresh_game_clears_pause(false)

func click(button: Control) -> void:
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

func test_mouse_buttons() -> void:
	await reset_day()
	await menu(false)
	await click(game.pause_menu.controls_button)
	check(paused and game.pause_menu.showing_controls, "Mouse opens the controls page")
	await click(game.pause_menu.back_button)
	await click(game.pause_menu.resume_button)
	check(not paused and not game.pause_menu.visible, "Mouse Back and Resume restore exploration")
