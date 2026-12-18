extends "res://tests/support/home_life_test_base.gd"
## Desktop coverage for home and NPC life.

func run() -> void:
	await test_mom_wanders_and_pauses(false)
	await test_home_exterior(false)
	await test_bedroom_camera_comfort()
	await test_intramuros_bench_and_corridor(false)
	finish()