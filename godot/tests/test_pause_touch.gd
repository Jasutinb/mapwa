extends "res://tests/support/pause_test_base.gd"

func run() -> void:
	root.size = Vector2i(1280, 720)
	await test_frozen_world_and_resume()
	await test_controls_page()
	await test_modal_precedence()
	await test_travel_reconnection()
	await test_fresh_game()
	finish()

func test_frozen_world_and_resume() -> void:
	await frozen_world_and_clean_resume(true)

func test_controls_page() -> void:
	await controls_page_and_buttons(true)

func test_modal_precedence() -> void:
	await existing_modals_keep_precedence(true)

func test_travel_reconnection() -> void:
	await pause_reconnects_after_travel(true)

func test_fresh_game() -> void:
	await fresh_game_clears_pause(true)
