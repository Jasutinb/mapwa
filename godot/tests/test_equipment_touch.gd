extends "res://tests/support/equipment_test_base.gd"

func run() -> void:
	root.size = Vector2i(1280, 720)
	await bedroom_route_and_storage(true)
	await equipment_actions(true)
	await full_bag_recovery(true)
	await admission_and_credential_storage(true)
	await travel_sleep_and_rejection(true)
	finish()
