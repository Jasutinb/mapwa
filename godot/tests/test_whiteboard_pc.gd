extends "res://tests/support/whiteboard_test_base.gd"

func run() -> void:
	root.size = Vector2i(1280, 720)
	await test_whiteboards(false)
	finish()
