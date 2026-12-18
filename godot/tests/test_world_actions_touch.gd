extends "res://tests/support/world_actions_test_base.gd"
## Touch coverage for reusable world actions.

func run() -> void:
	await test_bench_sit_and_stand(true)
	await test_lounge_airplane(true)
	await test_classroom_lesson_glider(true)
	await test_activity_poses(true)
	finish()