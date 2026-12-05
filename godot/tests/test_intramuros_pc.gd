extends "res://tests/support/intramuros_test_base.gd"

func run() -> void:
	root.size = Vector2i(1280, 720)
	await test_bus_arrival_and_campus_route()
	await test_campus_return_and_bus_home()
	await test_broke_return_and_notebook()
	await test_cathedral_and_optional_dialogue()
	await test_wall_walk_and_collision()
	await test_fall_recovery_and_inventory()
	finish()

func test_bus_arrival_and_campus_route() -> void:
	await bus_arrival_and_campus_route(false)

func test_campus_return_and_bus_home() -> void:
	await campus_return_and_bus_home(false)

func test_broke_return_and_notebook() -> void:
	await broke_return_and_notebook(false)

func test_cathedral_and_optional_dialogue() -> void:
	await cathedral_and_optional_dialogue(false)

func test_wall_walk_and_collision() -> void:
	await wall_walk_and_collision(false)

func test_fall_recovery_and_inventory() -> void:
	await fall_recovery_and_inventory(false)
