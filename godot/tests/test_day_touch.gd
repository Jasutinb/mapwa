extends "res://tests/support/day_test_base.gd"

func run() -> void:
	root.size = Vector2i(1280, 720)
	await complete_day(true)
	await rejected_actions(true)
	finish()
