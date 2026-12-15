extends "res://tests/support/world_actions_test_base.gd"
## Desktop coverage for reusable world actions.

func run() -> void:
	await test_bench_sit_and_stand(false)
	await test_lounge_airplane(false)
	await test_classroom_lesson_glider(false)
	await test_activity_poses(false)
	finish()