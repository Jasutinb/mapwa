extends "res://tests/support/exploration_test_base.gd"
## Session-only exploration interactions across desktop and touch controls.

func run() -> void:
	root.size = Vector2i(1280, 720)
	await test_pc_conversation()
	await test_touch_bench()
	await test_noticeboard_approach()
	await test_rooftop_discovery()
	await test_noticeboard_blocked_by_wall()
	finish()

func test_pc_conversation() -> void:
	await reset_scenario(Vector3(-8.5, 0.1, 7))
	await frames(1)
	check(is_instance_valid(campus.nearby) and campus.nearby.display_name == "Mila", "Nearby student offers an interaction")
	key(KEY_E, true)
	await frames(2)
	key(KEY_E, false)
	check(campus.dialogue_open and player.movement_locked and campus.hud.dialogue.visible, "PC interaction opens a short conversation")
	key(KEY_E, true)
	await frames(2)
	key(KEY_E, false)
	await ticks(15)
	check(not campus.dialogue_open and not player.movement_locked, "PC interaction dismisses the conversation")

func test_touch_bench() -> void:
	await reset_scenario(Vector3(11, 0.1, 8))
	touch(4, controls.interact_center(), true)
	await frames(3)
	touch(4, controls.interact_center(), false)
	check(campus.dialogue_open and campus.hud.dialogue.text.contains("courtyard sounds"), "Touch TALK activates the nearby bench interaction")
	await ticks(15)
	touch(4, controls.interact_center(), true)
	await frames(3)
	touch(4, controls.interact_center(), false)
	check(not campus.dialogue_open, "Touch TALK dismisses the interaction")

func test_noticeboard_approach() -> void:
	await reset_scenario(Vector3(8.175, 0.1, -4.8))
	await frames(1)
	check(is_instance_valid(campus.nearby) and campus.nearby.display_name == "Read the noticeboard", "Lounge noticeboard is discoverable")

func test_rooftop_discovery() -> void:
	await reset_scenario(Vector3(3, 3.9, -12.5))
	await frames(1)
	check(is_instance_valid(campus.nearby) and campus.nearby.display_name == "Look at the rooftop doodle", "Rooftop discovery is reachable")

func test_noticeboard_blocked_by_wall() -> void:
	await reset_scenario(Vector3(8.175, 0.1, -6.7))
	await frames(1)
	check(not is_instance_valid(campus.nearby), "Noticeboard cannot be used through Main Building wall")
