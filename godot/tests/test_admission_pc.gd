extends "res://tests/support/admission_test_base.gd"

func run() -> void:
	root.size = Vector2i(1280, 720)
	await test_missing_id_blocks_entry()
	await test_bedroom_id_allows_entry()
	await test_admin_route_and_pass_allow_entry()
	await test_pass_expires_after_sleep()
	await test_admin_id_check_in_is_once_only()
	await test_full_bag_can_get_pass()
	finish()

func test_missing_id_blocks_entry() -> void:
	await missing_id_blocks_entry(false)

func test_bedroom_id_allows_entry() -> void:
	await bedroom_id_allows_entry(false)

func test_admin_route_and_pass_allow_entry() -> void:
	await admin_route_and_pass_allow_entry(false)

func test_pass_expires_after_sleep() -> void:
	await pass_expires_after_sleep(false)

func test_admin_id_check_in_is_once_only() -> void:
	await admin_id_check_in_is_once_only(false)

func test_full_bag_can_get_pass() -> void:
	await full_bag_can_get_pass(false)
