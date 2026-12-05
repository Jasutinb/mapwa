extends "res://tests/support/classroom_test_base.gd"

func run() -> void:
	root.size = Vector2i(1280, 720)
	await lounge_to_lesson_and_back(false)
	await missing_admission_rejects_portal(false)
	await low_energy_rejects_lesson(false)
	await new_day_allows_another_lesson(false)
	await furniture_walls_and_recovery(false)
	await direct_entry_cannot_bypass_gate(false)
	finish()
