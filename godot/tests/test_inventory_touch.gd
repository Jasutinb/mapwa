extends "res://tests/support/inventory_test_base.gd"

func run() -> void:
	root.size = Vector2i(1280, 720)
	await test_bedroom_pickup_and_inspection()
	await test_modal_input_isolation()
	await test_notebook_action_and_retention()
	await test_full_bag_keeps_pickup()
	await test_dialogue_keeps_its_input()
	finish()

func test_bedroom_pickup_and_inspection() -> void:
	await bedroom_pickup_and_inspection(true)

func test_modal_input_isolation() -> void:
	await modal_input_isolation(true)

func test_notebook_action_and_retention() -> void:
	await notebook_action_and_retention(true)

func test_full_bag_keeps_pickup() -> void:
	await full_bag_keeps_pickup(true)

func test_dialogue_keeps_its_input() -> void:
	await dialogue_keeps_its_input(true)
