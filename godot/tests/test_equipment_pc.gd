extends "res://tests/support/equipment_test_base.gd"

func run() -> void:
	root.size = Vector2i(1280, 720)
	await bedroom_route_and_storage(false)
	await equipment_actions(false)
	await full_bag_recovery(false)
	await admission_and_credential_storage(false)
	await travel_sleep_and_rejection(false)
	finish()
