extends "res://tests/support/student_life_test_base.gd"

func run() -> void:
	root.size = Vector2i(1280, 720)
	await test_cafeteria_and_stats(false)
	finish()
