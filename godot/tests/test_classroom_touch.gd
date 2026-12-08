extends "res://tests/support/classroom_test_base.gd"

func run() -> void:
	root.size = Vector2i(1280, 720)
	await lounge_to_lesson_and_back(true)
	await missing_admission_rejects_portal(true)
	await low_energy_rejects_lesson(true)
	await new_day_allows_another_lesson(true)
	await furniture_walls_and_recovery(true)
	await direct_entry_cannot_bypass_gate(true)
	finish()
